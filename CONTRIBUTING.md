# Contributing to sec-edgar-demo

The [README](README.md) describes the shipped browser. [Issue #2](https://github.com/black-belt-badger/sec-edgar-demo/issues/2) verifies that browser with the intended EDGAR library inputs. The [filing finder and resumable archive proposal](https://github.com/black-belt-badger/sec-edgar-demo/issues/1) can use this dependency and verification baseline as its requirements evolve.

## Haskell contributor defaults

- Use GHC 9.10.3 by default and put the selected compiler first on `PATH` when using `--system-ghc`. The demo verifies GHC 9.10.2 and 9.10.3 on Linux. Use Stack 3.11.1 with bundled Hpack 0.39.6 and LTS 24.67. Use cabal-install 3.16.1.0 to generate the independent Cabal source archive. The verifier uses Bash, Git, Python 3 with a Unix PTY, tar, gzip, `cmp` and `sha256sum`. On Debian and Ubuntu, install the standard C build tools, `libgmp-dev` and `zlib1g-dev` for dependency builds.
- Treat `package.yaml` as canonical and commit the generated Cabal file. Use explicit package bounds and commit the Stack plan and its generated lock. Regenerate the lock through Stack when the plan changes. For unpublished dependencies, prefer public HTTPS URLs with full commit IDs. Builds may use a shared Stack cache. Keep credentials, sibling checkouts and build output out of source inputs.
- Run the same verifier locally and in CI with warnings as errors, discovered Hspec tests and offline consumer checks. Keep CI permissions read-only where possible, pin actions to commits and key the build cache by compiler and dependency inputs. Review CI for the exact proposed commit before merging.
- Start from the owning issue and acceptance criteria. Keep [agent instructions](AGENTS.md) short and link to user, contributor and requirements documentation. Keep test fixtures attributable and free of private contact information. Use recorded inputs or injected transports for automated tests, and record commands, versions, archive digests and outstanding checks in the PR.

## Verify the browser and release inputs

From a clean checkout, run `bash ci/verify.sh`. For the CI matrix, put each compiler on `PATH` in turn and run the matching command.

```bash
bash ci/verify.sh --system-ghc --compiler ghc-9.10.2
bash ci/verify.sh --system-ghc --compiler ghc-9.10.3
```

The verifier checks the generated files, runs Hspec and uses a PTY to check selection in both directions and both quit keys. It exercises missing and invalid live configuration before any SEC request. It also checks the source archive’s fixture against the checkout and prints the archive SHA-256.

Stack resolves the two released packages from Hackage. The lock records the
package descriptions and Pantry trees for those versions.

| Package | Version | Published source SHA-256 |
| --- | --- | --- |
| [sec-edgar-api](https://hackage.haskell.org/package/sec-edgar-api-0.1.0.0) | `0.1.0.0` | `7a48265db0a9e1fa432a58925b8cb22d69418c79848a031af5cd3854f4d9904f` |
| [sec-edgar-client](https://hackage.haskell.org/package/sec-edgar-client-0.1.0.0) | `0.1.0.0` | `5afaf652d9fdf69831f6c9ba45e579044671cf1d38e7723d6c74c7b685ab3976` |

For source archive review, set `review_dir` to a new scratch directory outside the checkout. The fixture at `fixtures/submissions.json` has SHA-256 `f589e86103ddca761d0dec406f40eb94744719b45a3d12d59472f8febbb7b74f`. With GHC 9.10.3 on `PATH`, run the following from the checkout.

```bash
cabal sdist --output-directory="$review_dir"
archive="$review_dir/sec-edgar-demo-0.1.0.0.tar.gz"
sha256sum "$archive"
tar -tzf "$archive"
tar -xOzf "$archive" sec-edgar-demo-0.1.0.0/fixtures/submissions.json \
  | cmp fixtures/submissions.json -
tar -xzf "$archive" -C "$review_dir"
(
  cd "$review_dir/sec-edgar-demo-0.1.0.0"
  stack test --system-ghc --lock-file error-on-write --ghc-options='-Wall -Wcompat -Werror'
  binary=$(stack exec --system-ghc --lock-file error-on-write -- which sec-edgar-demo)
  cd "$review_dir"
  python3 sec-edgar-demo-0.1.0.0/ci/terminal_smoke.py "$binary"
)
```

For candidate verification, repeat the tests and smoke test from the
unpacked Cabal archive using Cabal’s signed public index.

```bash
(
  cd "$review_dir/sec-edgar-demo-0.1.0.0"
  cabal update
  cabal test all --enable-tests --test-show-details=direct
  cabal build exe:sec-edgar-demo
  binary=$(cabal list-bin exe:sec-edgar-demo)
  cd "$review_dir"
  sec_edgar_demo_datadir="$review_dir/sec-edgar-demo-0.1.0.0" \
    python3 sec-edgar-demo-0.1.0.0/ci/terminal_smoke.py "$binary"
)
```

Record the Cabal plan and confirm that both EDGAR sources came from the
public index at version 0.1.0.0. Use the fixture in the candidate archive.
Verify both compiler jobs on the pull request without repository secrets.
