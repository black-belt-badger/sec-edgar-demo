# Changelog

## 0.1.1.1

- Require API 0.1.2 or newer for correct legacy ownership links. Compared with
  [0.1.1.0 revision 3](https://hackage.haskell.org/package/sec-edgar-demo-0.1.1.0/revision/3.cabal),
  the Client minimum stays at 0.1.1 and both upper bounds stay below 0.1.4.
  If you pinned API 0.1.1.0, update that pin. The four public functions and
  the browser commands are unchanged.
- Pin [API 0.1.3.1](https://hackage.haskell.org/package/sec-edgar-api-0.1.3.1)
  and [Client 0.1.3.1](https://hackage.haskell.org/package/sec-edgar-client-0.1.3.1)
  at revision zero for Stack and the installed rehearsal. Keep LTS 24.67 as the default.
- In the source archive, follow `derived/user/index.md` for offline tasks and
  `derived/developer/index.md` for the declaration index. Online, see the
  [offline guide](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/derived/user/index.md) and
  [declaration index](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/derived/developer/index.md).
- The installed checks
  test the source and descriptor of each library unit and all six direct dependencies.

## 0.1.1.0

- Run `sec-edgar-demo --summary` to print the two recorded filings in SEC
  order, one per line, without a terminal, network access or identification.
- Report failed output from `--summary` and `--help` with a diagnostic and
  a nonzero exit status, including a full device or closed pipe.
- Use [sec-edgar-api 0.1.1.0](https://hackage.haskell.org/package/sec-edgar-api-0.1.1.0)
  and [sec-edgar-client 0.1.1.0](https://hackage.haskell.org/package/sec-edgar-client-0.1.1.0).
  The browser still shows recent filings. It does not fetch historical files.

## 0.1.0.0

- Browse two recorded Starbucks filings offline or request recent
  submissions for one CIK using an identifying SEC User-Agent.
