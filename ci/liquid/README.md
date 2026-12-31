# Pass 1 · Liquid Haskell activation

The [BBB #66 pilot](https://github.com/black-belt-badger/black-belt-badger/issues/66)
continues with the original Demo 0.1.1.0 browser. This checkout-only profile
follows [API #80](https://github.com/black-belt-badger/sec-edgar-api/pull/80)
and [Client #66](https://github.com/black-belt-badger/sec-edgar-client/pull/66).
The default development and verification plan uses LTS 24.67. The profile
uses its Brick 2.9 and Vty 6.4 versions.

## Run the maintainer profile

Use Linux x86-64, GHC 9.10.3, cabal-install 3.16.1.0, GNU coreutils, Bash, Git,
jq, the C build tools and development headers in the [contributor guide](../../CONTRIBUTING.md#prerequisites),
and Z3 4.13.3. On Debian 13 you can provision the solver without modifying
system packages.

```sh
solver_dir=$(mktemp -d)
curl -fsSL https://deb.debian.org/debian/pool/main/z/z3/z3_4.13.3-1_amd64.deb -o "$solver_dir/z3.deb"
echo "4330fbffdcb23b708fa3008cde5ba00f63fe0a75bd67ac469ce16f2bd4213a1d  $solver_dir/z3.deb" | sha256sum -c - &&
  dpkg-deb -x "$solver_dir/z3.deb" "$solver_dir"
export PATH="$solver_dir/usr/bin:$PATH"
```

From a clean checkout, prepare the frozen profile and run the offline check.

```sh
cabal update
ci/check-liquid --prepare
ci/check-liquid
```

Preparation can download dependencies. The [project](cabal.project) and
[freeze](cabal.project.freeze) pin the checker and its dependencies, the
two published EDGAR archives at 0.1.3.0 and each verification tool's existing
Git revision. The check confirms the EDGAR archive digests in Cabal's plan.
Repeat preparation if inputs change. The installed-archive rehearsal separately
checks signed Hackage origins and revision-zero descriptors against the Stack lock.

## Review a run

Expect six authored Haskell sources and six receipts across five contexts.
All six paths belong to the source distribution. Four contexts use the built
Cabal component units. The installation driver uses a direct compiler invocation.
The evidence directory holds the revision, plan, source hashes and compiler logs.
Its paths are local. Retain the directory and inspect it before accepting a pass.

- Compare [modules.tsv](modules.tsv), `tracked`, `shipped` and `built`.
  Generated Paths modules and the Hspec preprocessor are dependencies. Their
  source or generated output hashes are recorded separately. The terminal C
  helpers are outside Haskell activation and execute in the ordinary PTY check.
- `declarations.tsv` and `exports.tsv` index signatures, types and export
  routes. Check the original and checked source digests, unit IDs and full
  compiler logs alongside each receipt.
- Plain GHC must accept zero. Liquid Haskell must reject the false positive
  refinement at `passOnePositive` and accept one with a constraint. Removing
  the browser executable must fail the inventory check with the library and
  tests still present.
- The [behavior inventory](behaviors.tsv) links the browser and its tooling to
  the ordinary offline witnesses. Use the existing checks for terminal
  lifecycle, installed data, archive identity and public CLI behavior.

## Limits

The profile uses `--fast`, which disables polymorphic type application
inference, and `--no-annotations`, which avoids generated HTML.
The [exclusion list](exclusions.tsv) records any bindings outside the check.
Only the private staged copies receive exclusion annotations. A receipt
records execution in that context. A zero count gives no constraint evidence,
and a positive count does not establish a behavioral requirement.

Stack archive recompilation, the fresh Cabal installation, the opt-in LTS 25.3
plan, and other compiler versions rely on the existing CI and archive checks.
They are distinct from activation in this GHC 9.10.3 profile. Live SEC traffic,
third-party dependencies and shell scripts are outside activation. Review the
remaining gaps before starting meaningful refinements.
