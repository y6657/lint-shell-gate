#!/usr/bin/env bash
# Self-contained checks for the lint gate. No network access.
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
LINT="$ROOT_DIR/bin/lint-shell"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0

ok() {
    pass=$((pass + 1))
    printf 'ok - %s\n' "$1"
}

not_ok() {
    fail=$((fail + 1))
    printf 'not ok - %s\n' "$1"
}

expect_status() {
    local want=$1
    local got=$2
    local name=$3
    if [ "$want" -eq "$got" ]; then
        ok "$name"
    else
        not_ok "$name (want $want got $got)"
    fi
}

printf '#!/usr/bin/env bash\necho hi\n' > "$tmp/good.sh"
printf '#!/usr/bin/env bash\nif then\n' > "$tmp/bad.sh"

"$LINT" "$tmp/good.sh" >/dev/null 2>&1
expect_status 0 $? "clean file passes"

"$LINT" "$tmp/bad.sh" >/dev/null 2>&1
expect_status 1 $? "broken syntax fails"

"$LINT" --help >/dev/null 2>&1
expect_status 0 $? "help exits zero"

"$LINT" --nope >/dev/null 2>&1
expect_status 2 $? "unknown option exits two"

mkdir -p "$tmp/empty"
"$LINT" "$tmp/empty" >/dev/null 2>&1
expect_status 1 $? "empty tree reports nothing found"

"$LINT" -v "$tmp/good.sh" >/dev/null 2>&1
expect_status 0 $? "verbose mode still passes"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
