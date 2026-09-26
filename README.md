# lint-shell-gate

Local shell lint gate for git hooks and CI. It walks the tree, runs a syntax
check on every shell file, and adds shellcheck at error severity when the tool
is on the path.

```sh
bin/lint-shell --verbose
```

Run it from a pre-commit hook before staging shell edits; a non-zero exit stops
the commit. Self tests live in `tests/run-tests.sh` and need no network access.
