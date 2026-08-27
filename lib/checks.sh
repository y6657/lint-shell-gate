#!/usr/bin/env bash
# Individual check runners. Each returns 0 on success and 1 on failure.

run_syntax_check() {
    local file=$1
    local checker
    checker=$(syntax_checker_for "$file")
    if "$checker" -n "$file" 2>/dev/null; then
        return 0
    fi
    printf 'syntax: %s failed %s -n\n' "$file" "$checker" >&2
    "$checker" -n "$file" >&2 || true
    return 1
}

run_shellcheck_check() {
    local file=$1
    local severity=$2
    if ! have_shellcheck; then
        return 0
    fi
    if shellcheck -S "$severity" "$file"; then
        return 0
    fi
    printf 'shellcheck: %s reported issues at severity %s\n' "$file" "$severity" >&2
    return 1
}

check_file() {
    local file=$1
    local severity=$2
    local status=0
    run_syntax_check "$file" || status=1
    run_shellcheck_check "$file" "$severity" || status=1
    return "$status"
}
