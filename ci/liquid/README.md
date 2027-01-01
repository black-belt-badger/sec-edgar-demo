# Liquid Haskell maintainer profile

The [BBB #66 pilot](https://github.com/black-belt-badger/black-belt-badger/issues/66)
continues with the original Demo 0.1.1.1 browser. This checkout-only profile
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
two published EDGAR archives at 0.1.3.1 and each verification tool's existing
Git revision. The check confirms the EDGAR archive digests in Cabal's plan.
Repeat preparation if inputs change. The installed-archive rehearsal separately
checks signed Hackage origins and revision-zero descriptors against the Stack lock.

## Review a run

Expect seven authored Haskell sources and seven receipts across six contexts.
Six paths ship. Five contexts use the built Cabal component units. The
installation driver uses a direct compiler invocation. The checkout-only
`exe:check-demo-cli` builds `ci/quint/app/Main.hs` with its own Hpack
descriptor.
Hpack generates the root and Quint descriptors from their respective
`package.yaml` files. The terminal tool has its own Cabal descriptor.
Keep the root package free of the compiler plugin and model tools.

The [Liquid project](cabal.project) builds `check-demo-cli` with `quint-tlc`
from `fea52dc0411eb53ff1543d8d27f0826af2f0e34f`. The runner's Liquid
receipt records plugin activation.
For model results and counterexamples, run `bash ci/check-quint.sh`
with the [Stack plan](../quint/stack.yaml). It uses `quint-tlc` from
`11232715bd78db23b829c31a31bfcd56319689dd`. Both builds report
`0.1.0.0`, but their source trees differ.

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
  tests still present. Inspect `runner.diff` for omission of just the Quint
  receipt and `leak.log` for the separate simulated archive inclusion.
  Compare `listed` against the actual Cabal tarball’s `members`. The Python
  inventory also checks Git and both Cabal and Stack distributions.
- In the browser's executable context, plain GHC must accept both copied
  `classifyArgs` mutations. Liquid Haskell must reject each changed equation
  with a type mismatch. Inspect `counterexamples.tsv` for the mutated source
  hashes, equations and log paths. The controls send empty argv to usage and
  allow trailing arguments in live mode.
- In the Demo library context, plain GHC must accept both copied
  `filingDetails` mutations. Liquid Haskell must reject the changed list
  expression for merging the accession and document into a single row and for
  duplicating the document row.
- In the direct installation driver context, plain GHC must accept both
  copied `selectDescriptor` mutations. Liquid Haskell must reject the
  equations that reject a singleton or select the first of multiple records.
  The same `counterexamples.tsv` records all six controls.
- [assignments.tsv](assignments.tsv) records the reviewed area, owner and
  case. Compare against source and the actual witnesses before updating
  assignments. The preflight compares these fields in both directions
  with multiplicity to detect swapped owners or lost cases.
- The [behavior inventory](behaviors.tsv) links the browser and its tooling to
  the ordinary offline witnesses. Use the existing checks for terminal
  lifecycle, installed data, archive identity and public CLI behavior.

## Pass 2 · Browser argument arity

`Main.classifyArgs` is the pure decision used by `main` before dispatch.
The refinement uses the argument list length and a measure on the resulting
mode. It checks that recorded mode occurs exactly for empty argv. Whenever
the decision selects help or summary it requires one argument, and selecting
live requires two. Usage is permitted for a nonempty argument list.

Exact flag spelling, CIK validation, diagnostic order and
stream contents are witnessed by running the executable. The terminal and
installed archive checks exercise malformed argument lists, live input
rejection, missing or corrupt fixture data, output errors and navigation.
The refinement concerns the pure decision. Fixture resolution, credential
lookup, transport, terminal behavior and output handling are runtime paths.

## Pass 2 · Filing selection and terminal lifecycle

`Demo.Filings.filingDetails` supplies exactly three rows for a selected filing.
The third row remains present when the primary URL is unavailable. Liquid
checks the row count in the library context. Hspec compares the heading,
accession and URL of both recorded filings and the missing-URL fallback.

The production PTY smoke waits for the full initial detail URL, then follows
the second document after Down and the first after Up. It checks q and Esc
in separate sessions. The lifecycle self-test exercises EOF with a discarded
transcript prefix, early nonzero exit, controlled shutdown and child reaping
and descriptor cleanup after both callback failure and a read timeout. These
witnesses use Linux PTYs. Selection identity and keyboard behavior depend on
the Brick event and rendering path. The no-selection message is a separate
renderer branch, and the row-count contract gives no coverage of that branch
or of navigation at the list ends.

## Pass 2 · Installed data and dependency provenance

`Main.descriptorPin` filters the archived Stack lock entries by package,
version, original revision zero and the completed descriptor prefix.
`Main.selectDescriptor` then returns a record exactly when the filtered list
has length one. Liquid checks this decision by measuring whether its result
is present. The rehearsal checks the selected digest and size syntax and
exercises the original diagnostic for missing, duplicate and wrong-revision
records. The ordinary controls also check that a valid record can be selected
when a different revision appears alongside it.

The refinement covers presence after filtering. Record identity, lock
parsing, revision matching and descriptor syntax rely on the Haskell
implementation and ordinary controls. The installed archive rehearsal
runs the [origin controls](../quint/README.md#installed-origins) on its
actual plan and checks the staged archive path and digest, secure Hackage origin
fields, descriptor digests, dependency edges and installed unit receipts.
It records a normalized plan and checks the installed binary and fixture
through offline CLI and PTY runs, including malformed and missing fixture
cases. A replay of a recorded plan exercises plan validation with the supplied
inputs. A fresh installation supplies evidence for the solver, file locations
and installed runtime outcomes.

## Profile limits

The profile uses `--fast`, which disables polymorphic type application
inference, and `--no-annotations`, which avoids generated HTML.
The [exclusion list](exclusions.tsv) records any bindings outside the check.
Only the private staged copies receive exclusion annotations. A receipt
records execution in that context. A zero count gives no constraint evidence,
and a positive count does not establish a behavioral requirement.

Stack archive recompilation, the fresh Cabal installation, the opt-in LTS 25.3
plan, and other compiler versions rely on the existing CI and archive checks.
They are distinct from activation in this GHC 9.10.3 profile. Live SEC traffic,
third-party dependencies and shell scripts are outside activation.
