#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
plan=(--stack-yaml ci/install/stack.yaml --lock-file error-on-write --system-ghc --no-install-ghc)
stack "${plan[@]}" build --no-copy-bins cabal-origin yaml
exec stack "${plan[@]}" exec -- runghc -package=aeson -package=cabal-origin -package=yaml \
  -Wall -Wcompat -Werror ci/VerifyInstall.hs "$@"
