#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
unset STACK_YAML GHC_PACKAGE_PATH TAR_OPTIONS GZIP
export GHC_ENVIRONMENT=-

base=${PYTHON_GUARD_BASE:-}
if [[ -z $base ]]; then
  if [[ ${GITHUB_ACTIONS:-} == true ]]; then
    printf '%s\n' 'Expected PYTHON_GUARD_BASE to identify the comparison commit' >&2
    exit 1
  fi
  base=$(git --no-replace-objects rev-parse HEAD)
fi

# Bootstrap only against the reviewed pre-guard main revision and empty policy.
if [[ $base == 95d1744c17cc2dcc783aa4a14134a235d15be7e2 ]]; then
  git --no-replace-objects cat-file -e "$base^{commit}"
  blob=$(git --no-replace-objects rev-parse --verify :.python-guard.jsonl)
  if [[ $blob != 98630340a9977cbe14087ffae0882685c7f7ec1a ]]; then
    printf '%s\n' 'Initial Python policy differs from the reviewed empty baseline' >&2
    exit 1
  fi
  mode=(validate "$root")
else
  mode=(check "$root" "$base")
fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/cabal" "$work/stack"
stack --system-ghc --no-install-ghc --lock-file error-on-write \
  sdist --tar-dir "$work/stack"
git diff --exit-code -- sec-edgar-demo.cabal
cabal sdist --output-directory="$work/cabal"
shopt -s nullglob
cabal_archives=("$work/cabal"/sec-edgar-demo-*.tar.gz)
stack_archives=("$work/stack"/sec-edgar-demo-*.tar.gz)
if (( ${#cabal_archives[@]} != 1 || ${#stack_archives[@]} != 1 )); then
  printf '%s\n' 'Expected one source distribution from each of Cabal and Stack' >&2
  exit 1
fi
sha256sum "${cabal_archives[0]}" "${stack_archives[0]}"

plan=(--stack-yaml ci/python-guard/stack.yaml --system-ghc --no-install-ghc --lock-file error-on-write)
snapshot=$(stack "${plan[@]}" path --snapshot-install-root)
guard="$snapshot/bin/python-guard"
if [[ ! -x $guard ]]; then
  stack "${plan[@]}" build --no-copy-bins python-guard
fi
printf 'Checking Python inventory against %s\n' "$base"
"$guard" "${mode[@]}" --archive cabal "${cabal_archives[0]}" --archive stack "${stack_archives[0]}"
