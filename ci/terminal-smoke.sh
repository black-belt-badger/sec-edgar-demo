#!/usr/bin/env bash
set -euo pipefail

tool=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/terminal" && pwd -P)
compiler=$(ghc --numeric-version)
plan=(--stack-yaml "$tool/stack.yaml" --compiler "ghc-$compiler"
      --system-ghc --no-install-ghc --lock-file error-on-write)
stack "${plan[@]}" build sec-edgar-terminal-smoke
installed=$(stack "${plan[@]}" path --local-install-root)
exec "$installed/bin/sec-edgar-terminal-smoke" "$@"
