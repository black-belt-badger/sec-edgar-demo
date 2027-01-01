# Verify the installed library sources

Could the right version number conceal the wrong source?

[DEMO-15.r1](../developer/DEMO-15.r1.md) · [DEMO-16.r1](../developer/DEMO-16.r1.md) · [DEMO-17.r1](../developer/DEMO-17.r1.md) · [DEMO-18.r1](../developer/DEMO-18.r1.md)

## What to expect

Yes. The installer checks the Demo library and executable against one local archive. It requires the signed Hackage origins of API and Client 0.1.3.0 at revision zero, including the Client internal unit. The reviewed installation used index state `2026-12-30T20:45:55Z`. Its SHA-256 values were

- API · source `9172111b064d5c3c762634e81c3ddc06e2256e19f08bc7ac5cfc6b5515eb9a82` · Cabal `f65f88349bc7a2f006f07ff681bc24d4bab33d33086d3d25cf5d5ae58db6953e`
- CLIENT · source `91575975116c94880572a82ab9cc03131cf081ea0981c133db71397dc0624ea5` · Cabal `e992b3d81964a436f91d8b42432d81aa86b577d0cc66b88534caf614e9295828`

Match these against `stack.yaml.lock`, the source table in `CONTRIBUTING.md` and the actual installation plan. The local controls below use a synthetic plan. They check the selection and dependency rules without installing. Prepare the separate `ci/install/stack.yaml` dependencies first. The excerpt is from the earlier rehearsal. Require a fresh result for the current tool pin.

## Reproduce from the archive root

Read offline with no tools. To run the example, use the provided source tree with GHC 9.10.3, Stack 3.11.1 and the locked LTS 24.67 dependencies already prepared. The first dependency build may need network access. The replay uses local inputs.

```sh
bash ci/verify-install.sh --check-origins
```

From `ci/VerifyInstall.hs` in this archive

```haskell
selectDescriptor :: [String] -> Maybe String
selectDescriptor [record] = Just record
selectDescriptor (_ : _ : _) = Nothing
selectDescriptor [] = Nothing
```

### Recorded result

```text
O00 selected revision zero
O01 selected revision zero
O02 missing rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.0 in Stack lock, no installed receipt
O03 duplicate rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.0 in Stack lock, no installed receipt
O04 wrong only rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.0 in Stack lock, no installed receipt
O05 accepted intact origins and dependencies
O06 rejected with canonical path mismatch, no installed receipt
O07 rejected with source digest mismatch, no installed receipt
O08 rejected with descriptor digest mismatch, no installed receipt
O09 rejected with Missing dependency Client -> internal, no installed receipt
O10 rejected with Missing dependency internal -> API, no installed receipt
O11 rejected with Missing dependency Demo library -> API, no installed receipt
O12 rejected with Missing dependency Demo executable -> library, no installed receipt
O13 rejected with Missing dependency Demo executable -> API, no installed receipt
O14 rejected with Missing dependency Demo executable -> Client, no installed receipt
```

## What could change the result?

One matching revision zero can coexist with revision one. A missing, duplicate or wrong-only match fails. Even intact digests cannot compensate for a missing dependency. These controls issue no installed receipt. Actual installation needs a clean checkout, signed index preparation and the [separate rehearsal](../../CONTRIBUTING.md#installed-archive-rehearsal). Compare `.ci/installed.json` with the reviewed archive before relying on an installed result.

Archive inputs include `stack.yaml.lock`, `ci/VerifyInstall.hs`, `ci/install/stack.yaml`, `ci/install/stack.yaml.lock`.

[All tasks](index.md) · [Owner index](../developer/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
