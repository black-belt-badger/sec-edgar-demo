#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
revision=$(git rev-parse HEAD)
changes=$(git --no-optional-locks status --porcelain --untracked-files=normal)
printf 'Revision %s%s\n' "$revision" "${changes:+ (modified)}"
if [[ -v EXPECTED_SHA ]] && [[ "$revision" != "$EXPECTED_SHA" || -n "$changes" ]]; then
  echo "Expected a clean checkout of the requested revision" >&2
  exit 1
fi

exec stack --stack-yaml ci/quint/stack.yaml --lock-file error-on-write \
  --system-ghc --no-install-ghc run check-demo-cli -- "$@"
