#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
archive_install=false
if [[ ${1:-} == --archive-install ]]; then
  if [[ $# -ne 1 ]]; then
    printf '%s\n' 'Usage: bash ci/verify.sh --archive-install' >&2
    exit 2
  fi
  archive_install=true
  # The same relative path selects the packaged plan after extraction.
  set -- --stack-yaml ci/stack/9.12.5.yaml --system-ghc --no-install-ghc
fi
stack test "$@" --lock-file error-on-write --rerun-tests --ghc-options="-Wall -Wcompat -Werror"
git diff --exit-code -- sec-edgar-demo.cabal stack.yaml.lock ci/stack/9.12.5.yaml.lock ci/terminal/stack.yaml.lock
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

if "$archive_install"; then
  tool_cache=$(stack "$@" --lock-file error-on-write path --stack-root)
  tar -xzf "$archive" -C "$archive_dir"
  mkdir "$archive_dir/bin" "$archive_dir/empty"
  (
    cd "$archive_dir/$package_dir"
    stack build "$@" --lock-file error-on-write --copy-bins --haddock --no-haddock-deps \
      --local-bin-path "$archive_dir/bin"
  )
  (
    cd "$archive_dir/empty"
    env -i HOME="$PWD" PATH="$PATH" LANG=C.UTF-8 STACK_ROOT="$tool_cache" \
      bash "$archive_dir/$package_dir/ci/terminal-smoke.sh" "$archive_dir/bin/sec-edgar-demo"
  )
fi
