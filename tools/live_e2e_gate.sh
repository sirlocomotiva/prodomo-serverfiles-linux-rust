#!/usr/bin/env bash
# Live End-to-End Rust Server + Headless Godot Client Gate (ADR-0009, ADR-0010, ADR-0011).
#
# Starts the real Rust `prodomo` binary against a scratch PostgreSQL 18 database on
# 127.0.0.1:55432, creates isolated test accounts, runs all three live headless Godot
# integration suites (test_net_intro PM2V1+TEA, test_intro clicks/keys, test_live_e2e full
# main.tscn -> GameWindow + live chat echo), enforces 0 failures & 0 SCRIPT ERRORs, and
# cleans up container, scratch database, and temp directory on exit.
#
# Usage: tools/live_e2e_gate.sh [output-dir]
set -u

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out=${1:-"$root/.tmp/live-e2e-$$"}
mkdir -p "$out"
out=$(cd "$out" && pwd)

godot=${GODOT:-}
if [ -z "$godot" ] && [ -x /Applications/Godot.app/Contents/MacOS/Godot ]; then
    godot=/Applications/Godot.app/Contents/MacOS/Godot
elif [ -z "$godot" ]; then
    godot=$(command -v godot || true)
fi
if [ -z "$godot" ]; then
    echo "live-e2e: ERROR no Godot binary found" >&2
    exit 1
fi

pg_container=${PRODOMO_PG_CONTAINER:-prodomo-pg18}
pg_port=${PRODOMO_PG_PORT:-55432}
pg_user=${PRODOMO_PG_USER:-prodomo}
pg_pass=${PRODOMO_PG_PASS:-prodomo-test}
scratch_db="prodomo_test_e2e_$$_$(date +%s)"
srv_name="prodomo-live-e2e-$$"
work_dir="$out/server"
mkdir -p "$work_dir"

auth_port=31001
ch1_port=31003
ch1_port2=31005
ch99_port=31019

cleanup() {
    podman stop -t 5 "$srv_name" >/dev/null 2>&1 || true
    podman rm -f "$srv_name" >/dev/null 2>&1 || true
    podman exec "$pg_container" psql -U "$pg_user" -d postgres -v ON_ERROR_STOP=1 \
        -c "DROP DATABASE IF EXISTS \"$scratch_db\" WITH (FORCE);" >/dev/null 2>&1 || true
    rm -rf "$work_dir"
}
trap cleanup EXIT INT TERM

echo "==> [1/5] Creating scratch PostgreSQL 18 database $scratch_db on $pg_container"
if ! podman exec "$pg_container" psql -U "$pg_user" -d postgres -v ON_ERROR_STOP=1 \
    -c "CREATE DATABASE \"$scratch_db\";" >/dev/null; then
    echo "live-e2e: ERROR failed to create scratch DB on $pg_container" >&2
    exit 1
fi
sed \
    -e "s|^game_data = .*|game_data = \"/src/legacy/gamedata\"|" \
    -e "s|^game_tables = .*|game_tables = \"/src/legacy/sql/gamedata\"|" \
    -e "s|^url = .*|url = \"postgres://${pg_user}:${pg_pass}@host.containers.internal:${pg_port}/${scratch_db}\"|" \
    -e "s|^port = 30001|port = ${auth_port}|" \
    -e "s|^ports = \[30003, 30005\]|ports = [${ch1_port}, ${ch1_port2}]|" \
    -e "s|^ports = \[30019\]|ports = [${ch99_port}]|" \
    "$root/config/prodomo.toml.example" > "$work_dir/prodomo.toml"
echo "==> [2/5] Ensuring prodomo binary is built and creating 3 scratch accounts"
podman run --rm \
    -v "$root:/src:ro" \
    -v "$work_dir:/work:ro" \
    -v prodomo-cargo-registry:/usr/local/cargo/registry \
    -v prodomo-target:/target \
    -v prodomo-rustup:/usr/local/rustup \
    -e CARGO_TARGET_DIR=/target \
    -w /src \
    docker.io/library/rust:1.100.0-bookworm \
    sh -c '
        set -e
        cargo build --bin prodomo --locked --offline
        for acct in e2enet e2eintro e2efull; do
            printf "ProdomoLive1234\n" | /target/debug/prodomo --config /work/prodomo.toml account create "$acct" >/dev/null
        done
    ' > "$out/setup.log" 2>&1
if [ $? -ne 0 ]; then
    echo "live-e2e: ERROR failed to build prodomo or create scratch accounts" >&2
    cat "$out/setup.log" >&2
    exit 1
fi

echo "==> [3/5] Starting live Rust prodomo server ($srv_name on 127.0.0.1:${auth_port}/${ch1_port})"
podman run -d --name "$srv_name" \
    -v "$root:/src:ro" \
    -v "$work_dir:/work" \
    -v prodomo-target:/target:ro \
    -p "127.0.0.1:${auth_port}:${auth_port}" \
    -p "127.0.0.1:${ch1_port}:${ch1_port}" \
    -p "127.0.0.1:${ch1_port2}:${ch1_port2}" \
    -p "127.0.0.1:${ch99_port}:${ch99_port}" \
    -w /work \
    docker.io/library/rust:1.100.0-bookworm \
    /target/debug/prodomo --config /work/prodomo.toml serve >/dev/null
ready=0
for _i in $(seq 1 90); do
    if podman logs "$srv_name" 2>&1 | grep -q "Accepting clients"; then
        ready=1
        break
    fi
    if ! podman ps --filter "name=^${srv_name}$" --format '{{.Names}}' | grep -q "^${srv_name}$"; then
        echo "live-e2e: ERROR server exited early" >&2
        podman logs "$srv_name" >&2
        exit 1
    fi
    sleep 1
done
if [ "$ready" -ne 1 ]; then
    echo "live-e2e: ERROR server did not become ready within 90s" >&2
    podman logs "$srv_name" | tail -n 40 >&2
    exit 1
fi

echo "==> [4/5] Running live headless Godot suites against real Rust prodomo server"
"$godot" --headless --path "$root/godot_client" --import > "$out/godot-import.log" 2>&1 || true

failed=0
run_live() {
    local name=$1 script=$2 start rc res errs not_run
    shift 2
    start=$(date +%s)
    env "$@" perl -e 'alarm 180; exec @ARGV or die "exec: $!"' \
        "$godot" --headless --path "$root/godot_client" --script "$script" > "$out/$name.log" 2>&1
    rc=$?
    res=$(command grep -a 'RESULT:' "$out/$name.log" | tail -n 1 | sed 's/^ *//')
    errs=$(command grep -a -c 'SCRIPT ERROR:' "$out/$name.log" || true)
    not_run=$(command grep -a -c '\[NOT RUN\]' "$out/$name.log" || true)
    echo "  $name: rc=$rc secs=$(($(date +%s) - start)) script_errors=${errs:-0} | ${res:-MISSING}"
    if [ "$rc" -ne 0 ] || [ "${errs:-0}" -ne 0 ] || [ "${not_run:-0}" -ne 0 ] \
        || ! printf '%s\n' "$res" | grep -qE '^RESULT: 0 failed$'; then
        failed=1
        command grep -a -E '\[FAIL\]|^FAIL|SCRIPT ERROR:|\[NOT RUN\]' "$out/$name.log" | head -n 20
    fi
}

run_live live-net_intro res://tests/test_net_intro.gd \
    PRODOMO_NET_INTRO_HOST=127.0.0.1 \
    PRODOMO_NET_INTRO_AUTH_PORT="$auth_port" \
    PRODOMO_NET_INTRO_CHANNEL_PORT="$ch1_port" \
    PRODOMO_NET_INTRO_LOGIN=e2enet \
    PRODOMO_NET_INTRO_PASSWORD='ProdomoLive1234'

run_live live-intro res://tests/test_intro.gd \
    PRODOMO_INTRO_HOST=127.0.0.1 \
    PRODOMO_INTRO_AUTH_PORT="$auth_port" \
    PRODOMO_INTRO_CHANNEL_PORT="$ch1_port" \
    PRODOMO_INTRO_LOGIN=e2eintro \
    PRODOMO_INTRO_PASSWORD='ProdomoLive1234'

run_live live-e2e_full res://tests/test_live_e2e.gd \
    PRODOMO_LIVE_HOST=127.0.0.1 \
    PRODOMO_LIVE_AUTH_PORT="$auth_port" \
    PRODOMO_LIVE_CHANNEL_PORT="$ch1_port" \
    PRODOMO_LIVE_LOGIN=e2efull \
    PRODOMO_LIVE_PASSWORD='ProdomoLive1234'
podman logs "$srv_name" > "$out/prodomo-server.log" 2>&1 || true

echo "==> [5/5] Stopping server, dropping scratch DB, and verifying hygiene"
cleanup
trap - EXIT INT TERM

left_dbs=$(podman exec "$pg_container" psql -U "$pg_user" -d postgres -tAc \
    "SELECT count(*) FROM pg_database WHERE datname = '$scratch_db';" | tr -d ' ')
echo "live-e2e hygiene: left_scratch_dbs=${left_dbs:-?} failed=$failed"
if [ "${left_dbs:-1}" != "0" ]; then
    failed=1
fi
exit "$failed"
