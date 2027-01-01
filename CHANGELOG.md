# Changelog

## Unreleased

- Add an offline reading guide and a declaration index to the source archive. Record the source checks for the installed browser.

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
