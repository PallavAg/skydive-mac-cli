#!/bin/sh
# Offline. None of these inputs starts a Skydive task.
set -eu
bin=${1:-./build/skydive-mac-cli}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unset SKY_TIMEOUT
"$bin" --help | grep -q -- '--panel'
"$bin" --version | grep -Eq '^skydive-mac-cli [0-9]+\.[0-9]+\.[0-9]+$'
"$bin" --json --version >"$tmp/version"
test "$(plutil -extract ok raw "$tmp/version")" = true
count=0
invalid() {
    rc=0
    "$bin" --json "$@" >"$tmp/out" 2>"$tmp/err" || rc=$?
    test "$rc" -eq 64
    test "$(plutil -extract ok raw "$tmp/out")" = false
    test "$(plutil -extract code raw "$tmp/out")" = 64
    test "$(plutil -extract submitted raw "$tmp/out")" = false
    test "$(plutil -extract kind raw "$tmp/out")" = usage
    test "$(plutil -extract retryable raw "$tmp/out")" = false
    test "$(wc -l < "$tmp/out")" -eq 1
    test ! -s "$tmp/err"
    count=$((count+1))
}
invalid
invalid ""
invalid "  "
invalid --timeout
invalid --timeout -5 test
invalid --timeout nan test
invalid --timeout inf test
invalid --timeout 0 test
invalid --check --demo
invalid --setup --check
invalid --setup --no-launch
invalid --setup foo
invalid setup foo
invalid setup --demo
invalid --project --check
invalid --check extra
invalid --demo extra
invalid --unknown
invalid a b
invalid - </dev/null
printf 'bad\033[31mtext' >"$tmp/input"
invalid - <"$tmp/input"
printf '\377' >"$tmp/input"
invalid - <"$tmp/input"
dd if=/dev/zero of="$tmp/input" bs=65537 count=1 2>/dev/null
invalid - <"$tmp/input"
echo "Passed help, version, JSON version and $count input checks."
