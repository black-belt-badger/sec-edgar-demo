# Contributing to sec-edgar-demo

For the offline guide, see [reader tasks](derived/user/index.md),
[claims and declarations](derived/developer/index.md) and the
[requirements table](design/requirements/requirements.tsv).
The source guide at `design/requirements/README.md` is checkout only.

For a suspected security issue, [contact the maintainer privately](SECURITY.md) before posting logs or opening a public issue.

Start with the [working agreement](.agents/workflow-v1.md), the [browser guide](README.md) and the owning issue. Describe the caller, a successful example, a counterexample, scope and stopping point. Verify the numbered branch under GitHub Development before editing. See the [reviewer brief](.agents/agents/haskell-reviewer.md) for CLI, library and packaging checks and [human decisions and agent reviews](AGENTS.md#human-decisions-and-agent-reviews) for approval authority and delegation.

## Prerequisites

Use Stack 3.11.1 with bundled Hpack 0.39.6, LTS 24.67 and GHC 9.10.3 by default. CI also checks GHC 9.10.2 and 9.12.5 on Linux. For the independent installation use cabal-install 3.16.1.0 with GHC 9.10.3 on `PATH`. Install Bash, Git, tar, gzip, `cmp` and `sha256sum`. The terminal test uses Linux real PTYs and the `pidfd_open` header available on Ubuntu 24.04. On Debian and Ubuntu, install the standard C build tools, `libgmp-dev` and `zlib1g-dev`.

Treat `package.yaml` as canonical. Commit the generated Cabal file, explicit bounds, Stack plan and generated lock. Regenerate the lock through Stack when the plan changes. For unpublished dependencies, prefer public HTTPS URLs with full commit IDs. Keep credentials, sibling checkouts and build output out of source inputs. Attribute fixtures and keep contact details out of tests and logs.

## Everyday checks

Run from the checkout root. A shared Stack cache is fine.

```bash
bash ci/verify.sh
```

This checks generated files, warnings as errors, discovered Hspec tests and the checkout executable. The smoke test checks `--help` and captures `--summary` without a terminal or SEC credentials. It requires both recorded rows in order and empty stderr. The separate [terminal verifier](ci/terminal/stack.yaml) uses the pinned `interactive-process` library for deadlines, process cleanup and separate redirected streams. It checks usage for malformed argument lists, including trailing arguments after a live CIK. It verifies the invalid CIK diagnostic for `--live --help` and the missing and blank user agent diagnostics for a numeric CIK. It opens a local 30×120 PTY for the recorded Starbucks sample, selects the other filing and returns, and quits with q and Esc. It checks failed writes to a full device and a closed pipe and exercises missing markers, early exit, controlled shutdown and timeout cleanup. The verifier also compares the Stack archive fixture with the checkout and prints the archive SHA-256. Keep automated tests offline once dependencies are available.

The checkout-only Liquid Haskell profile in `ci/liquid/README.md` checks the
pure classifier's argument arity, the exact number of detail rows for a
selected filing and the installed rehearsal's singleton descriptor decision.
Use Hspec to check the actual detail content and the
terminal smoke for selection and observable I/O. The lifecycle self-test
checks bounded EOF diagnostics and verifies child and descriptor cleanup
after a read timeout and a deliberate callback failure.

To reproduce the LTS 24.67 Linux `verify` jobs, put each matching compiler first on `PATH` in turn.

```bash
bash ci/verify.sh --system-ghc --compiler ghc-9.10.2
bash ci/verify.sh --system-ghc --compiler ghc-9.10.3
```

For the locked [LTS 25.3 plan](ci/stack/9.12.5.yaml), put GHC 9.12.5 first
on `PATH` and run the same tests and terminal smoke check explicitly.

```bash
bash ci/verify.sh --archive-install
```

The opt-in plan uses Brick 3.1, Vty 6.7 and the indexed SEC/EDGAR API and
Client 0.1.3.1 at revision zero. The archive install check also extracts
the generated Stack source archive, builds its Haddock, and runs its
installed summary and terminal checks from an empty directory.

## Check the Quint models

Run `bash ci/check-quint.sh` from the checkout with Stack 3.11.1, GHC 9.10.3
and Java 21. The checkout guide at `ci/quint/README.md` records the model bounds,
CLI witnesses and exact-revision check. Run
`bash ci/check-quint.sh --navigation-terminal` for filing selection and the
Linux PTY harness model. Run `bash ci/check-quint.sh --origins` for the
installed-origin decisions and `bash ci/verify-install.sh --check-origins`
for the matching offline checks without installing. The real offline witnesses run through
`ci/verify.sh` and the installed rehearsal.

## Check the Python inventory

With GHC 9.10.3 and cabal-install 3.16.1.0 on `PATH`, run this check from a
clean checkout or stage all intended changes first.

```bash
bash ci/python-guard.sh
```

The checkout guard pinned in `ci/python-guard/stack.yaml` checks the Git index and freshly
built Cabal and Stack source distributions against the
empty checkout baseline in `.python-guard.jsonl`. The check prints each archive's digest
and the counts for all three inputs. Package commands read the working tree,
so keep it in sync with the index when checking a change.

The GHC 9.10.3 CI job compares PRs with the PR base, pushes with the previous
main tip, and manual runs with fetched main. Locally the check uses HEAD
unless `PYTHON_GUARD_BASE` names a fetched full commit ID. Initial adoption
requires the reviewed empty baseline when comparing with the pre-guard tip.

## Installed archive rehearsal

Run the same command as the Linux `installed` job from a clean Git checkout. Allow space for a fresh Cabal store and access to Hackage for the build.

```bash
bash ci/verify-install.sh
```

The Haskell driver builds with the pinned Stack plan at `ci/install/stack.yaml`. It creates one Cabal source archive and installs it through a temporary project with its own home, configuration, signed index and store. It verifies both Demo units against the same archive path and digest, checks their dependency edges and installed receipts, and verifies that the staged executable matches the planned binary. The solver uses the signed Hackage index at `2027-01-01T13:59:34Z`, which includes both 0.1.3.1 releases. Both EDGAR libraries must match their published sources and the revision-zero package descriptions in `stack.yaml.lock`. Review the index state, source digests and lock together when changing dependencies.

| Package | Version | Published source SHA-256 |
| --- | --- | --- |
| [sec-edgar-api](https://hackage.haskell.org/package/sec-edgar-api-0.1.3.1) | `0.1.3.1` | `d6a1bf163d3430dd5fe39fbec6607d1d80c35ef74b18656a2bd2be2be541e581` |
| [sec-edgar-client](https://hackage.haskell.org/package/sec-edgar-client-0.1.3.1) | `0.1.3.1` | `990e813646382276412ec39bb467580c5c330236224c20ad11718ade6146abbf` |

Before invoking Cabal installation, the driver checks the archived lock and
runs offline controls that reject missing, duplicate and wrong-revision
descriptor records. A valid revision-zero record still succeeds alongside
a different revision. The checker also rejects a substituted archive path,
a changed source digest and a changed package description in the recorded
plan. Each required dependency is removed separately while the units
and digests remain present. The checker requires the diagnostic naming
that dependency and no installed success receipt. The fresh rehearsal
adds evidence for the actual Cabal plan, installed
receipts, executable and data.

Eight further controls run outside Quint. The installer substitutes the
API source, the Client repository and the source and descriptor digests
of the whole Client package. It also changes the source and descriptor on
each Client library separately. The plan parser rejects conflicting origins
for a single package version before the published digest check.

The archived Haskell terminal smoke test runs its lifecycle self-test, then runs the installed executable through pipes and a PTY from an empty directory with no `sec_edgar_demo_datadir` override. The check compares the installed fixture to the archive, then corrupts and removes only the disposable installed copies. Empty recent rows must give an empty successful summary. Both the summary and the browser must reject malformed JSON and report a missing installed file. Each failure must exit 1 with a diagnostic on stderr and empty stdout. With the fixture still missing, help must succeed and the overlong live invocation must report usage. No test needs SEC access.

On success, `.ci/installed.json` records the tested commit, archive SHA-256, index state, Cabal plan, binary and fixture digests and executable outcomes. CI saves it as `installed-rehearsal`. Match compiler and installation jobs to the PR head. Check the Quint jobs on both that head and the proposed merge, each with its own `EXPECTED_SHA`. CI also runs on pushes to main and manual dispatch. Keep permissions read-only, actions pinned and cache keys tied to compiler and dependency inputs.

Date results on the PR. Include the base and head, commands, tool versions, digests, selected revisions, CI run and attempt, failures and remaining gaps. If a result is uncertain, check the remote refs, existing PR and runs before retrying.

## Release-only checks

For an authorized release, repeat the rehearsal on the intended revision. Build the candidate with `cabal sdist` and compare its SHA-256 to the installed report. Inspect the file list, licence, package metadata, fixture provenance and public README links. Compare the Cabal and Stack archive contents. In a clean unpacking of the candidate run the following with GHC 9.10.3.

```bash
stack test --system-ghc --lock-file error-on-write --ghc-options='-Wall -Wcompat -Werror'
cabal update
cabal test all --enable-tests --test-show-details=direct
```

Review the dependency plan and generated documentation. Confirm the landed commit and push checks on main. Candidate upload and publication each require an explicit owner decision. Record hosted artifact digests and outstanding downstream checks separately.
