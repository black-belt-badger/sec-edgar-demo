module DemoNavigationTerminal {
  type Filing = { row: str, heading: str, accessionLine: str, url: str }
  type Frame = { row: str, lines: List[str] }
  type Observation = {
    events: List[str], frames: List[Frame], marker: str, recent: List[str],
    outcome: str, exit: int, child: str, owns: List[str]
  }
  type State = { id: int, phase: str, cursor: int, keyIndex: int, obs: Observation }
  var s: State

  pure val newer: Filing = {
    row: "2025", heading: "10-K filed 2025-11-14", accessionLine: "Accession 0000829224-25-000114",
    url: "https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"
  }
  pure val older: Filing = {
    row: "2024", heading: "10-K filed 2024-11-20", accessionLine: "Accession 0000829224-24-000057",
    url: "https://www.sec.gov/Archives/edgar/data/829224/000082922424000057/sbux-20240929.htm"
  }
  pure val navigation = [
    { rows: [newer, older], keys: ["Down", "Up", "q", "Down"] }, // N00
    { rows: [newer, older], keys: ["Esc", "Down"] },           // N01
    { rows: [], keys: ["q"] },                                // N02
    { rows: [newer.with("url", "")], keys: ["q"] },             // N03
  ]
  pure val peers = ["missing", "early", "finish", "callback", "timeout"] // P00–P04
  pure val navigationCount = navigation.length()
  pure val caseCount = navigationCount + peers.length()
  pure val blank: Observation = {
    events: [], frames: [], marker: "", recent: [], outcome: "", exit: -1,
    child: "none", owns: []
  }

  pure def start(id: int): State =
    { id: id, phase: "start", cursor: -1, keyIndex: 0, obs: blank }

  pure def event(st: State, label: str): State =
    st.with("obs", st.obs.with("events", st.obs.events.append(label)))

  pure def draw(st: State, rows: List[Filing], fault: str): State = {
    val frame = if (rows == []) { row: "none", lines: ["No recent filings."] }
      else {
        val filing = rows[st.cursor]
        val url = if (fault == "staleDocument" and st.cursor == 1) rows[0].url else filing.url
        val document = if (url == "") "Primary document unavailable" else url
        val heading = [filing.heading, filing.accessionLine]
        val lines = if (fault == "missingLine") heading
          else if (fault == "fourthLine") heading.concat([document, document])
          else heading.append(document)
        { row: filing.row, lines: lines }
      }
    st.with("obs", st.obs.with("frames", st.obs.frames.append(frame)))
  }

  pure def navigate(st: State, fault: str): State = {
    val input = navigation[st.id]
    if (st.phase == "start") {
      val opened = event(st, "draw").with("cursor", if (input.rows == []) -1 else 0)
      draw(opened, input.rows, fault).with("phase", "key")
    }
    else if (st.keyIndex == input.keys.length()) st.with("phase", "done")
    else {
      val key = input.keys[st.keyIndex]
      val keyed = event(st, key).with("keyIndex", st.keyIndex + 1)
      if (key == "q" or key == "Esc") {
        if (fault == "ignoredQuit") keyed
        else keyed.with("phase", "done").with("obs", keyed.obs.with("outcome", key).with("exit", 0))
      } else {
        val cursor = st.cursor + (if (key == "Down") 1 else -1)
        draw(keyed.with("cursor", cursor), input.rows, fault)
      }
    }
  }

  pure def transcript(peer: str, fault: str): List[str] = {
    val chunks = if (peer == "early") ["early diagnostic"]
      else ["discarded prefix", "oversized filler", "different screen"]
    chunks.foldl([], (recent, chunk) =>
      if (chunk != "oversized filler") recent.append(chunk)
      else if (fault == "unboundedEof") recent else [])
  }

  // PTY ownership is nested. Input and the parent slave close after the
  // handshake. The helper stops the group before launching the reaper.
  // Joining the reaper and closing the inner descriptors share a boundary.
  pure def harness(st: State, fault: str): State = {
    val peer = peers[st.id - navigationCount]
    if (st.phase == "start") {
      val opened = event(st, "open")
      opened.with("phase", "handshake").with("obs", opened.obs.with("child", "alive")
        .with("owns", ["master", "slave", "input", "readers", "watcher"]))
    } else if (st.phase == "handshake") {
      val ready = event(st, "handshake")
      ready.with("phase", "seek").with("obs", ready.obs.with("owns", ["master", "readers", "watcher"]))
    } else if (st.phase == "seek") {
      val seeking = event(st, "seek")
      val marker = if (peer == "missing" or peer == "early") "missing-marker" else "ready"
      seeking.with("phase", "read").with("obs", seeking.obs.with("marker", marker))
    } else if (st.phase == "read") {
      if (st.obs.marker == "missing-marker") {
        // Only significant tokens are kept. The 4096-byte filler in the
        // real peer displaces the prefix from the 1800-byte diagnostic tail.
        val ended = event(st, "EOF")
        val code = if (peer == "early" and fault != "lostExit") 17 else 0
        ended.with("phase", "stop").with("obs", ended.obs.with("recent", transcript(peer, fault))
          .with("outcome", "Terminal ended before").with("exit", code).with("child", "exited"))
      } else {
        val ready = if (fault == "skipReady") st else event(st, "ready")
        ready.with("phase", "dialogue")
      }
    } else if (st.phase == "dialogue") {
      if (peer == "finish") event(st, "quit").with("phase", "drain")
      else if (peer == "callback") {
        val aborted = event(st, "callback failed")
        aborted.with("phase", "stop")
          .with("obs", aborted.obs.with("outcome", "intentional callback failure"))
      } else {
        val blocked = event(st, "seek never-shown")
        blocked.with("phase", "blocked").with("obs", blocked.obs.with("marker", "never-shown"))
      }
    } else if (st.phase == "drain") {
      val stopped = event(st, "stopped")
      stopped.with("phase", "stop").with("obs", stopped.obs.with("recent", ["stopped"])
        .with("outcome", "ok").with("exit", 0).with("child", "exited"))
    } else if (st.phase == "blocked") {
      val aborted = event(st, "timeout")
      aborted.with("phase", "stop").with("obs", aborted.obs.with("outcome",
        if (fault == "lostTimeout") "intentional callback failure" else "ChildTimeout"))
    } else if (st.phase == "stop") event(st, "stop group").with("phase", "join")
    else if (st.phase == "join") {
      val joined = event(st, "join helper")
      val child = if (peer == "timeout" and fault == "blockedPeer") "alive" else "reaped"
      val owns = if (peer == "callback" and fault == "callbackLeak") ["master", "readers"] else ["master"]
      joined.with("phase", "release").with("obs", joined.obs.with("child", child).with("owns", owns))
    } else {
      val released = event(st, "release PTY")
      released.with("phase", "done").with("obs", released.obs.with("owns", st.obs.owns.tail()))
    }
  }

  action init = s' = start(0)
  action move(fault: str): bool = any {
    all { s.phase != "done",
          s' = if (s.id < navigationCount) navigate(s, fault) else harness(s, fault) },
    all { s.phase == "done", s.id + 1 < caseCount, s' = start(s.id + 1) },
  }
  action step = move("none")
  action staleDocumentStep = move("staleDocument")
  action missingLineStep = move("missingLine")
  action fourthLineStep = move("fourthLine")
  action ignoredQuitStep = move("ignoredQuit")
  action unboundedEofStep = move("unboundedEof")
  action lostExitStep = move("lostExit")
  action skipReadyStep = move("skipReady")
  action callbackLeakStep = move("callbackLeak")
  action blockedPeerStep = move("blockedPeer")
  action lostTimeoutStep = move("lostTimeout")

  // The oracle specifies complete observations by case. It does not call
  // draw, navigation, harness or form any expected line from a Filing.
  pure val first = { row: "2025", lines: [
    "10-K filed 2025-11-14", "Accession 0000829224-25-000114",
    "https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"
  ] }
  pure val second = { row: "2024", lines: [
    "10-K filed 2024-11-20", "Accession 0000829224-24-000057",
    "https://www.sec.gov/Archives/edgar/data/829224/000082922424000057/sbux-20240929.htm"
  ] }
  pure def browser(pressed: List[str], frames: List[Frame], quit: str): Observation =
    blank.with("events", ["draw"].concat(pressed)).with("frames", frames).with("outcome", quit).with("exit", 0)

  pure def terminal(dialogue: List[str], marker: str, recent: List[str], outcome: str, code: int): Observation =
    blank.with("events", ["open", "handshake", "seek"].concat(dialogue)
      .concat(["stop group", "join helper", "release PTY"]))
      .with("marker", marker).with("recent", recent).with("outcome", outcome)
      .with("exit", code).with("child", "reaped")

  pure val expected = [
    browser(["Down", "Up", "q"], [first, second, first], "q"),
    browser(["Esc"], [first], "Esc"),
    browser(["q"], [{ row: "none", lines: ["No recent filings."] }], "q"),
    browser(["q"], [{ row: "2025", lines: [
      "10-K filed 2025-11-14", "Accession 0000829224-25-000114", "Primary document unavailable"
    ] }], "q"),
    terminal(["EOF"], "missing-marker", ["different screen"], "Terminal ended before", 0),
    terminal(["EOF"], "missing-marker", ["early diagnostic"], "Terminal ended before", 17),
    terminal(["ready", "quit", "stopped"], "ready", ["stopped"], "ok", 0),
    terminal(["ready", "callback failed"], "ready", [], "intentional callback failure", -1),
    terminal(["ready", "seek never-shown", "timeout"], "never-shown", [], "ChildTimeout", -1),
  ]

  val exactObservations = s.phase != "done" or s.obs == expected[s.id]
  val eventPrefixes = s.obs.events.length() <= expected[s.id].events.length()
    and s.obs.events == expected[s.id].events.slice(0, s.obs.events.length())
  val cleanupOrder = s.id < navigationCount or s.phase != "release"
    or (s.obs.child == "reaped" and s.obs.owns == ["master"])
  val completeReplay = s.phase == "done" and s.id + 1 == caseCount
  val noCompleteReplay = not(completeReplay)
}
