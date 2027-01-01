module DemoOrigins {
  type State = { id: int, verdict: str }
  var s: State

  // Lock entries for one package and version. Revision one has a different
  // descriptor. Other package filtering and byte syntax stay in the verifier.
  pure val locks = [[0], [1, 0], [], [0, 0], [1]]
  pure def selectRevision(records: List[int], fault: str): str = {
    val matches = records.foldl([], (xs, rev) =>
      if (rev == 0 or fault == "any-revision") xs.append(rev) else xs)
    if (fault == "singleton-lock" and records.length() != 1) "no unique match"
    else if (matches == []) {
      if (fault == "assume-zero") "revision zero"
      else if (fault == "fallback" and records != []) "revision one"
      else "no unique match"
    } else if (matches.length() > 1 and fault != "choose-first" and fault != "any-revision") "no unique match"
    else if (matches[0] == 0) "revision zero" else "revision one"
  }

  // All five units remain present. Each edge represents direct membership
  // in the parent component's dependency set, independent of reachability.
  pure val required = Set("client-internal", "internal-api", "library-api",
    "browser-library", "browser-api", "browser-client")
  pure val omitted = ["", "", "", "", "client-internal", "internal-api",
    "library-api", "browser-library", "browser-api", "browser-client"]
  pure def checkPlan(i: int, fault: str): str = {
    val path = if (i == 1) "alternate" else "staged"
    val source = if (i == 2) "substitute" else "archive"
    val descriptor = if (i == 3) "substitute" else "locked"
    val dependencies = required.exclude(Set(omitted[i]))
    if (path != "staged" and fault != "path") "archive path"
    else if (source != "archive" and fault != "source") "source digest"
    else if (descriptor != "locked" and fault != "descriptor") "descriptor digest"
    else if (required.forall(edge => dependencies.contains(edge) or edge == fault)) "accepted plan"
    else omitted[i]
  }

  pure val expected = [
    "revision zero", "revision zero", "no unique match", "no unique match", "no unique match",
    "accepted plan", "archive path", "source digest", "descriptor digest",
    "client-internal", "internal-api", "library-api", "browser-library", "browser-api", "browser-client",
  ]
  pure def start(id: int): State = { id: id, verdict: "pending" }
  action init = s' = start(0)
  action advance(fault: str): bool = any {
    all { s.verdict == "pending",
      s' = s.with("verdict", if (s.id < locks.length()) selectRevision(locks[s.id], fault)
        else checkPlan(s.id - locks.length(), fault)) },
    all { s.verdict != "pending", s.id + 1 < expected.length(), s' = start(s.id + 1) },
  }
  action step = advance("none")
  action singletonLock = advance("singleton-lock")
  action assumeZero = advance("assume-zero")
  action chooseFirst = advance("choose-first")
  action anyRevision = advance("any-revision")
  action fallbackRevision = advance("fallback")
  action acceptPath = advance("path")
  action acceptSource = advance("source")
  action acceptDescriptor = advance("descriptor")
  action skipClientInternal = advance("client-internal")
  action skipInternalApi = advance("internal-api")
  action skipLibraryApi = advance("library-api")
  action skipBrowserLibrary = advance("browser-library")
  action skipBrowserApi = advance("browser-api")
  action skipBrowserClient = advance("browser-client")

  val exactOrigins = s.verdict == "pending" or s.verdict == expected[s.id]
  val noCompleteReplay = s.verdict == "pending" or s.id + 1 != expected.length()
}
