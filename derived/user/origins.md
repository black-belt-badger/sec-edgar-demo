# Verify the installed library sources

Could the right version number conceal the wrong source?

[DEMO-15.r1](../developer/DEMO-15.r1.md) · [DEMO-16.r1](../developer/DEMO-16.r1.md) · [DEMO-17.r1](../developer/DEMO-17.r1.md) · [DEMO-18.r1](../developer/DEMO-18.r1.md)

## What to expect

Yes. The installer checks the Demo library and executable against one local archive. It requires the signed Hackage origins of API and Client 0.1.3.1 at revision zero, including the Client internal unit. The installer pins index state `2027-01-01T13:59:34Z`. Use these SHA-256 values

- API · source `d6a1bf163d3430dd5fe39fbec6607d1d80c35ef74b18656a2bd2be2be541e581` · Cabal `385692664dddb99d732fa39ebd38e8cb4c55b677f68614195b955f47a0d73cb0`
- CLIENT · source `990e813646382276412ec39bb467580c5c330236224c20ad11718ade6146abbf` · Cabal `adf70cb561e5451a8abfa1af5bff36fc48bbf738f2bbec1833686934b1b46eaa`

Match these against `stack.yaml.lock`, the source table in `CONTRIBUTING.md` and the actual installation plan. The local controls below use a synthetic plan. They check the selection and dependency rules without installing. Prepare the separate `ci/install/stack.yaml` dependencies first. The first fifteen cases mirror the bounded model. The remaining eight controls test the repository and digests on this plan. A change to only one Client unit conflicts with its sibling before digest comparison.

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
O02 missing rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.1 in Stack lock, no installed receipt
O03 duplicate rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.1 in Stack lock, no installed receipt
O04 wrong only rejected with Expected one revision-zero Cabal descriptor for sec-edgar-api-0.1.3.1 in Stack lock, no installed receipt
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
API source rejected with source digest mismatch, no installed receipt
Client repository rejected with expected secure Hackage origin, no installed receipt
Client source rejected with source digest mismatch, no installed receipt
public source rejected with conflicting origins or revisions for ("sec-edgar-client","0.1.3.1"), no installed receipt
internal source rejected with conflicting origins or revisions for ("sec-edgar-client","0.1.3.1"), no installed receipt
Client descriptor rejected with descriptor digest mismatch, no installed receipt
public descriptor rejected with conflicting origins or revisions for ("sec-edgar-client","0.1.3.1"), no installed receipt
internal descriptor rejected with conflicting origins or revisions for ("sec-edgar-client","0.1.3.1"), no installed receipt
```

## What could change the result?

One matching revision zero can coexist with revision one. A missing, duplicate or wrong-only match fails. Even intact digests cannot compensate for a missing dependency. These controls issue no installed receipt. Actual installation needs a clean checkout, signed index preparation and the [separate rehearsal](../../CONTRIBUTING.md#installed-archive-rehearsal). Compare `.ci/installed.json` with the reviewed archive before relying on an installed result.

Archive inputs include `stack.yaml.lock`, `ci/VerifyInstall.hs`, `ci/install/stack.yaml`, `ci/install/stack.yaml.lock`.

[All tasks](index.md) · [Owner index](../developer/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.1` source archive.
