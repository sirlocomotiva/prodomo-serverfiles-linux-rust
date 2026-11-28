#!/usr/bin/env bash
# Runs the Godot client's gates (ADR-0009) and appends them to a gate receipt.
#
#   tools/godot_gates.sh <output-dir>
#
# `tools/gates.sh` calls it; it also runs alone, on a machine with Godot but no Rust toolchain.
# Godot is `$GODOT`, else the macOS application, else `godot` on the PATH. Without one, the
# gates are reported as not run, as the database tests are without DATABASE_URL.
#
# - godot-scripts: every project script compiles (`tests/check_scripts.gd`).
# - godot-pm2v1: `tests/test_pm2v1_vectors.gd`, the PM2V1 golden bytes the server also pins;
#   it needs the native library built in `godot_client/bin`.
# - godot-port: `tests/test_metin2_port.gd`, which needs the converted assets
#   (`godot_client/convert_assets.sh`); without them it is reported as not run.
# - godot-left: the runs left no file in `godot_client/` that Git would see.
#
# Each run is stopped after GODOT_GATE_SECS seconds (default 900): a script error can leave
# Godot's main loop running with nothing to quit it.
set -u

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out=${1:?usage: tools/godot_gates.sh <output-dir>}
mkdir -p "$out"
out=$(cd "$out" && pwd)
summary=$out/summary.txt
limit=${GODOT_GATE_SECS:-900}
failed=0

say() {
    printf '%s\n' "$*" | tee -a "$summary"
}

godot=${GODOT:-}
if [ -z "$godot" ] && [ -x /Applications/Godot.app/Contents/MacOS/Godot ]; then
    godot=/Applications/Godot.app/Contents/MacOS/Godot
fi
if [ -z "$godot" ]; then
    godot=$(command -v godot || true)
fi
if [ -z "$godot" ]; then
    say "godot: not run (no Godot binary; set GODOT)"
    exit 0
fi
say "godot: $("$godot" --version 2>/dev/null | head -n 1)"

project=$root/godot_client
untracked() {
    git -C "$root" status --porcelain --untracked-files=all -- godot_client | sort
}
before=$(untracked)

# run <name> <script>: runs a headless test script into <name>.log under the time limit.
run() {
    local name=$1 script=$2 start rc
    start=$(date +%s)
    perl -e 'alarm shift; exec @ARGV or die "exec: $!"' "$limit" \
        "$godot" --headless --path "$project" --script "$script" > "$out/$name.log" 2>&1
    rc=$?
    if [ "$rc" -eq 142 ]; then
        say "$name: rc=$rc secs=$(($(date +%s) - start)) (stopped after ${limit}s)"
    else
        say "$name: rc=$rc secs=$(($(date +%s) - start))"
    fi
    if [ "$rc" -ne 0 ]; then
        failed=1
    fi
}

run godot-scripts res://tests/check_scripts.gd
say "godot-scripts: $(command grep -a '^scripts:' "$out/godot-scripts.log" || echo 'no count')"
command grep -a '^BROKEN ' "$out/godot-scripts.log" | while read -r _ path; do
    say "godot-scripts: BROKEN $path"
done

if [ -d "$project/bin" ]; then
    run godot-pm2v1 res://tests/test_pm2v1_vectors.gd
    say "godot-pm2v1: $(command grep -a '^RESULT:' "$out/godot-pm2v1.log" || echo 'no result')"
else
    say "godot-pm2v1: not run (the native library is not built in godot_client/bin)"
fi

if [ -d "$project/assets" ]; then
    run godot-port res://tests/test_metin2_port.gd
    say "godot-port: $(command grep -a 'RESULT:' "$out/godot-port.log" | tail -n 1 | sed 's/^ *//')"
    command grep -a '\[FAIL\]' "$out/godot-port.log" | sed 's/^ *//' | while read -r line; do
        say "godot-port: $line"
    done
else
    say "godot-port: not run (no converted assets in godot_client/assets)"
fi

after=$(untracked)
new=$(comm -13 <(printf '%s\n' "$before") <(printf '%s\n' "$after") | sed '/^$/d')
count=0
if [ -n "$new" ]; then
    count=$(printf '%s\n' "$new" | wc -l | tr -d ' ')
    failed=1
fi
say "godot-left: $count"
printf '%s\n' "$new" | sed '/^$/d' | head -n 5 | while read -r line; do
    say "godot-left: LEFT $line"
done

exit "$failed"
