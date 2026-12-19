#!/usr/bin/env bash
# Confirms the severity override reaches the check runner.
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
LINT="$ROOT_DIR/bin/lint-shell"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

printf '#!/usr/bin/env bash\necho ok\n' > "$tmp/clean.sh"

"$LINT" --severity error "$tmp/clean.sh" >/dev/null 2>&1
status=$?
if [ "$status" -ne 0 ]; then
    printf 'expected clean file to pass at error severity, got %d\n' "$status" >&2
    exit 1
fi

"$LINT" --severity warning "$tmp/clean.sh" >/dev/null 2>&1
status=$?
if [ "$status" -ne 0 ]; then
    printf 'expected clean file to pass at warning severity, got %d\n' "$status" >&2
    exit 1
fi

printf 'severity override ok\n'
