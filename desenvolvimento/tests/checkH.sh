#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
export XDG_DATA_HOME="$sandbox" TEST_PORT=8897
unset JADE_DEPLOY JADE_BACKUP_DIR JADE_TEST_PORT JADE_VISITORS
cleanup() {
    if [ -n "${server_pid:-}" ]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi
    rm -rf "$sandbox"
}
trap cleanup EXIT
check() {
    timeout 100 godot --headless "$@" >"$sandbox/result" 2>&1 || { cat "$sandbox/result"; exit 1; }
    cat "$sandbox/result"
    grep -q 'PASS' "$sandbox/result"
    if grep -q 'ERROR:' "$sandbox/result"; then exit 1; fi
}
godot --headless --editor --import --quit >"$sandbox/import" 2>&1
if grep 'ERROR:' "$sandbox/import"; then exit 1; fi
for suite in legacy life ascension spirits8 rhythm11 atlas12 pathsB guardsB rewardsB realmsC chronicleC duelistD livingE guildsF bazaar8 orders8 justiceG; do check -s "tests/$suite.gd"; done
check tests/scenesB.tscn
check tests/visionsC.tscn
check tests/showD.tscn
check tests/showE.tscn
check tests/integrationA.tscn
python3 tests/bargainF.py
python3 tests/standingsF.py
python3 tests/networkG.py
python3 tests/recoveryG.py
python3 tests/sharedE.py
python3 tests/tameE.py
if [ "$#" -eq 2 ]; then python3 tests/migrateH.py "$1" "$2"; fi
sed "s/else 8855/else $TEST_PORT/" servidor/server.gd >"$sandbox/testserver.gd"
godot --headless -s "$sandbox/testserver.gd" >"$sandbox/server" 2>&1 &
server_pid=$!
sleep 2
kill -0 "$server_pid"
grep -q 'ARENA READY' "$sandbox/server"
check tests/playD.tscn -- test11
export XDG_DATA_HOME="$sandbox/new-player"
check tests/playE.tscn -- test11
export XDG_DATA_HOME="$sandbox/guild-player"
check tests/playF.tscn -- test11
export XDG_DATA_HOME="$sandbox/social-player"
check tests/playG.tscn -- test11
export XDG_DATA_HOME="$sandbox/story-player"
check tests/playH.tscn -- test11
if grep 'ERROR:' "$sandbox/server"; then exit 1; fi
