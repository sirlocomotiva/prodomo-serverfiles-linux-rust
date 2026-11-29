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
# - godot-<name>: each `tests/test_<name>.gd`. pm2v1_vectors pins the PM2V1 golden bytes the
#   server also pins and needs the native library built in `godot_client/bin`; the others read
#   the converted assets (`godot_client/convert_assets.sh`) and are reported as not run without
#   them. module_calls proves every call a ported file makes to a module resolves.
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

# A script run resolves a `class_name` only from the class cache that an import pass writes;
# without it, every file that names a class added since the last editor run fails to parse.
perl -e 'alarm shift; exec @ARGV or die "exec: $!"' "$limit" \
    "$godot" --headless --path "$project" --import > "$out/godot-import.log" 2>&1
say "godot-import: rc=$?"

run godot-scripts res://tests/check_scripts.gd
say "godot-scripts: $(command grep -a '^scripts:' "$out/godot-scripts.log" || echo 'no count')"
command grep -a '^BROKEN ' "$out/godot-scripts.log" | while read -r _ path; do
    say "godot-scripts: BROKEN $path"
done
# Allow only the single intentional negative-control parse test in check_scripts.gd:27.
scripts_errs=$(command grep -a -n 'SCRIPT ERROR:' "$out/godot-scripts.log" | wc -l | tr -d ' ')
if [ "${scripts_errs:-0}" -gt 1 ]; then
    say "godot-scripts: UNEXPECTED SCRIPT ERRORS ($scripts_errs)"
    failed=1
fi
# Every `tests/test_*.gd` runs as `godot-<name>`. test_pm2v1_vectors needs the native library;
# the others read the converted assets. test_live_rust_server sends hand-built records to a server
# on fixed ports; it is not a gate (ADR-0009: a row is proven by playing through the client).
# test_net_intro runs its live part only when PRODOMO_NET_INTRO_* name a server.
for path in "$project"/tests/test_*.gd; do
    base=$(basename "$path" .gd)
    name=godot-${base#test_}
    case $base in
        test_live_rust_server) continue ;;
        test_pm2v1_vectors)
            if [ ! -d "$project/bin" ]; then
                say "$name: not run (the native library is not built in godot_client/bin)"
                continue
            fi ;;
        *)
            if [ ! -d "$project/assets" ]; then
                say "$name: not run (no converted assets in godot_client/assets)"
                continue
            fi ;;
    esac
    run "$name" "res://tests/$base.gd"
    result_line=$(command grep -a 'RESULT:' "$out/$name.log" | tail -n 1 | sed 's/^ *//')
    say "$name: ${result_line:-MISSING RESULT}"
    if [ -z "$result_line" ] || ! printf '%s\n' "$result_line" | command grep -aqE 'RESULT: (0 failed|.* 0 FAILED)'; then
        failed=1
    fi
    unexpected_fails=$(command grep -a '\[FAIL\]\|^FAIL' "$out/$name.log" | sed 's/^ *//' || true)
    if [ "$name" = "godot-module_constants" ]; then
        unexpected_fails=$(printf '%s\n' "$unexpected_fails" | command grep -av '^FAIL control: a wrong expectation is reported: got 1, expected 0$' || true)
    fi
    if [ -n "$unexpected_fails" ]; then
        failed=1
    fi
    command grep -a '\[FAIL\]\|^FAIL' "$out/$name.log" | sed 's/^ *//' | head -n 20 | while read -r line; do
        say "$name: $line"
    done
    # Fail on any runtime/parse SCRIPT ERROR (except test_ui_module.gd's 1 intentional negative-control compile check).
    allowed_script_errs=0
    if [ "$name" = "godot-ui_module" ]; then
        allowed_script_errs=1
    fi
    script_err_count=$(command grep -a -c 'SCRIPT ERROR:' "$out/$name.log" || true)
    if [ "${script_err_count:-0}" -gt "$allowed_script_errs" ]; then
        say "$name: SCRIPT ERRORS=$script_err_count (allowed $allowed_script_errs)"
        command grep -a -A 2 'SCRIPT ERROR:' "$out/$name.log" | head -n 15 | while read -r line; do
            say "$name: $line"
        done
        failed=1
    fi
done
if [ -f "$out/godot-module_calls.log" ]; then
    say "godot-module_calls: $(command grep -a '^module calls:' "$out/godot-module_calls.log")"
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
