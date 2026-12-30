#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
stack test "$@" --lock-file error-on-write --rerun-tests --ghc-options="-Wall -Wcompat -Werror"
git diff --exit-code -- sec-edgar-demo.cabal stack.yaml.lock
binary=$(stack exec "$@" --lock-file error-on-write -- which sec-edgar-demo)
stack exec "$@" --lock-file error-on-write -- bash ci/terminal-smoke.sh --self-test
stack exec "$@" --lock-file error-on-write -- bash ci/terminal-smoke.sh "$binary"

archive_dir=$(mktemp -d)
trap 'rm -rf -- "$archive_dir"' EXIT
stack sdist "$@" --lock-file error-on-write --tar-dir "$archive_dir"
archives=("$archive_dir"/sec-edgar-demo-*.tar.gz)
test "${#archives[@]}" -eq 1
archive=${archives[0]}
package_dir=$(basename "$archive" .tar.gz)
tar -xOzf "$archive" "$package_dir/fixtures/submissions.json" | cmp fixtures/submissions.json -
sha256sum "$archive"
