#!/usr/bin/env bash
# Availability probes for the optional tooling used by the gate.

have_shellcheck() {
    command -v shellcheck >/dev/null 2>&1
}

shellcheck_version() {
    if ! have_shellcheck; then
        printf 'unavailable\n'
        return 1
    fi
    shellcheck --version | awk '/^version:/ { print $2; exit }'
}

have_bash() {
    command -v bash >/dev/null 2>&1
}

have_sh() {
    command -v sh >/dev/null 2>&1
}

syntax_checker_for() {
    local file=$1
    case "$file" in
        *.bash)
            printf 'bash\n'
            ;;
        *)
            if have_sh; then
                printf 'sh\n'
            else
                printf 'bash\n'
            fi
            ;;
    esac
}
