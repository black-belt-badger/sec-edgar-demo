#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
stack test "$@" --lock-file error-on-write --ghc-options="-Wall -Wcompat -Werror"
git diff --exit-code -- sec-edgar-demo.cabal stack.yaml.lock
binary=$(stack exec "$@" -- which sec-edgar-demo)
python3 ci/terminal_smoke.py "$binary"
if env -u SEC_USER_AGENT "$binary" --live 829224; then
  echo "Live mode accepted a missing user agent" >&2
  exit 1
fi
stack sdist "$@" --lock-file error-on-write
