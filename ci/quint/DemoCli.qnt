module DemoCli {
  type Input = { argv: List[str], fixture: str, agent: str, sink: str }
  pure def input(argv: List[str], fixture: str): Input =
    { argv: argv, fixture: fixture, agent: "missing", sink: "pipe" }
  pure val summary = input(["--summary"], "recorded")
  pure val help = input(["--help"], "missing")
  pure val live = input(["--live", "829224"], "missing")

  // The supported universe is this list, traversed once in order.
  pure val cases = [
    input([], "recorded"),                               // D00
    input([], "empty"),                                  // D01
    input([], "malformed"),                              // D02
    input([], "missing"),                                // D03
    summary,                                             // D04
    summary.with("fixture", "empty"),                    // D05
    summary.with("fixture", "malformed"),                // D06
    summary.with("fixture", "missing"),                  // D07
    help,                                                // D08
    input(["--unknown"], "missing"),                     // D09
    input(["--unknown", "829224"], "missing"),           // D10
    input(["--summary", "--live"], "missing"),           // D11
    input(["--help", "--summary"], "missing"),           // D12
    input(["--live"], "missing"),                        // D13
    input(["--live", "829224", "extra"], "missing"),     // D14
    input(["--live", "invalid"], "missing"),             // D15
    input(["--live", "--help"], "missing"),              // D16
    live,                                                // D17
    live.with("agent", "blank"),                         // D18
    live.with("agent", "configured"),                    // D19 (abstract only)
    summary.with("sink", "full"),                        // D20
    summary.with("sink", "closed"),                      // D21
    help.with("sink", "full"),                           // D22
    help.with("sink", "closed"),                         // D23
  ]

  type Observation = { effects: List[str], exit: int, channel: str, values: List[str] }
  type State = { id: int, phase: str, mode: str, rows: List[str], obs: Observation }
  var s: State

  pure def observation(effects: List[str], exit: int, channel: str, values: List[str]): Observation =
    { effects: effects, exit: exit, channel: channel, values: values }
  // -1 means no process exit is claimed at a modeled boundary.
  pure def start(id: int): State =
    { id: id, phase: "dispatch", mode: "", rows: [], obs: observation([], -1, "none", []) }
  pure def effect(st: State, label: str): State =
    st.with("obs", st.obs.with("effects", st.obs.effects.append(label)))
  pure def finish(st: State, exit: int, channel: str, values: List[str]): State =
    st.with("phase", "done").with("obs", observation(st.obs.effects, exit, channel, values))
  pure def reject(st: State, diagnostic: str): State = finish(st, 1, "stderr", [diagnostic])

  pure def classify(argv: List[str], fault: str): str =
    if (argv == []) "recorded"
    else if (argv == ["--help"]) "help"
    else if (argv == ["--summary"]) "summary"
    else if (argv.length() == 2 and (argv.head() == "--live" or fault == "wrongFlag")) "live"
    else if (fault == "extraArg" and argv.length() > 2 and argv.head() == "--live") "live"
    else "usage"

  pure def dispatch(st: State, argv: List[str], fault: str): State = {
    val mode = classify(argv, fault)
    val routed = st.with("mode", mode)
    if (mode == "usage") reject(routed, "usage")
    else if (mode == "live") routed.with("phase", if (fault == "agentFirst") "agent" else "cik")
    else if (mode == "help" and fault != "helpReads") routed.with("phase", "write")
    else routed.with("phase", "read")
  }

  pure def decode(st: State, fixture: str, fault: str): State = {
    val decoded = effect(st, "decode")
    if (fixture == "malformed" and fault != "acceptMalformed") reject(decoded, "InvalidJson")
    else {
      val rows = if (fixture != "recorded") []
        else if (fault == "sortRows" and st.mode == "summary") [
          "10-K 2024-11-20 0000829224-24-000057", "10-K 2025-11-14 0000829224-25-000114"
        ] else [
          "10-K 2025-11-14 0000829224-25-000114", "10-K 2024-11-20 0000829224-24-000057"
        ]
      if (st.mode == "recorded") finish(decoded, -1, "browser", rows)
      else decoded.with("rows", rows).with("phase", "write")
    }
  }

  pure def write(st: State, sink: str, fault: str): State = {
    val written = effect(st, "write")
    if (sink != "pipe" and fault == "swallowWrite") finish(written, 0, "none", [])
    else if (sink == "full") reject(written, "space left on device")
    else if (sink == "closed") reject(written, "broken pipe")
    else finish(written, 0, "stdout", if (st.mode == "help") ["usage"] else st.rows)
  }

  pure def send(st: State): State =
    finish(effect(st, "send"), -1, "boundary", ["unexercised offline"])

  pure def advance(st: State, fault: str): State = {
    val c = cases[st.id]
    if (st.phase == "dispatch") dispatch(st, c.argv, fault)
    else if (st.phase == "read") {
      val read = effect(st, "read-fixture")
      if (c.fixture != "missing") read.with("phase", "decode")
      else if (fault == "acceptMissing" and st.mode == "recorded") finish(read, -1, "browser", [])
      else reject(read, "fixtures/submissions.json: does not exist")
    }
    else if (st.phase == "decode") decode(st, c.fixture, fault)
    else if (st.phase == "write") write(st, c.sink, fault)
    // Only 829224 represents a valid CIK in this finite universe.
    else if (st.phase == "cik") {
      val parsed = effect(st, "parse-cik")
      if (c.argv[1] != "829224") reject(parsed, "Expected a numeric CIK")
      else parsed.with("phase", if (fault == "earlySend") "send" else "agent")
    }
    else if (st.phase == "agent") {
      val lookedUp = effect(st, "lookup-user-agent")
      if (c.agent == "missing") reject(lookedUp, "Set SEC_USER_AGENT")
      else lookedUp.with("phase", "configure")
    }
    else if (st.phase == "configure") {
      val configured = effect(st, "configure-client")
      if (c.agent == "blank") reject(configured, "Invalid SEC client configuration")
      else configured.with("phase", "send")
    }
    else if (st.phase == "send") send(st)
    else st
  }

  action init = s' = start(0)
  action move(fault: str): bool = any {
    all { s.phase != "done", s' = advance(s, fault) },
    all { s.phase == "done", s.id + 1 < cases.length(), s' = start(s.id + 1) },
  }
  action step = move("none")
  action wrongFlagStep = move("wrongFlag")
  action extraArgStep = move("extraArg")
  action agentFirstStep = move("agentFirst")
  action earlySendStep = move("earlySend")
  action helpReadsStep = move("helpReads")
  action sortRowsStep = move("sortRows")
  action acceptMalformedStep = move("acceptMalformed")
  action acceptMissingStep = move("acceptMissing")
  action swallowWriteStep = move("swallowWrite")

  // Independent terminal oracle, indexed by case rather than evaluated from argv or inputs.
  pure val sourceOrder = [
    "10-K 2025-11-14 0000829224-25-000114", "10-K 2024-11-20 0000829224-24-000057"
  ]
  pure val usageError = observation([], 1, "stderr", ["usage"])
  pure val invalidCik = observation(["parse-cik"], 1, "stderr", ["Expected a numeric CIK"])
  pure val expected = [
    observation(["read-fixture", "decode"], -1, "browser", sourceOrder),
    observation(["read-fixture", "decode"], -1, "browser", []),
    observation(["read-fixture", "decode"], 1, "stderr", ["InvalidJson"]),
    observation(["read-fixture"], 1, "stderr", ["fixtures/submissions.json: does not exist"]),
    observation(["read-fixture", "decode", "write"], 0, "stdout", sourceOrder),
    observation(["read-fixture", "decode", "write"], 0, "stdout", []),
    observation(["read-fixture", "decode"], 1, "stderr", ["InvalidJson"]),
    observation(["read-fixture"], 1, "stderr", ["fixtures/submissions.json: does not exist"]),
    observation(["write"], 0, "stdout", ["usage"]),
    usageError, usageError, usageError, usageError, usageError, usageError,
    invalidCik, invalidCik,
    observation(["parse-cik", "lookup-user-agent"], 1, "stderr", ["Set SEC_USER_AGENT"]),
    observation(["parse-cik", "lookup-user-agent", "configure-client"], 1, "stderr",
      ["Invalid SEC client configuration"]),
    observation(["parse-cik", "lookup-user-agent", "configure-client", "send"], -1, "boundary",
      ["unexercised offline"]),
    observation(["read-fixture", "decode", "write"], 1, "stderr", ["space left on device"]),
    observation(["read-fixture", "decode", "write"], 1, "stderr", ["broken pipe"]),
    observation(["write"], 1, "stderr", ["space left on device"]),
    observation(["write"], 1, "stderr", ["broken pipe"]),
  ]

  val exactObservations = s.phase != "done" or s.obs == expected[s.id]
  val effectPrefixes = s.obs.effects == expected[s.id].effects.slice(0, s.obs.effects.length())
    and s.obs.effects.length() <= expected[s.id].effects.length()
  val protectedSend = not(s.obs.effects.foldl(false, (sent, e) => sent or e == "send")) or
    (s.id == 19 and s.phase == "done" and
      s.obs.effects == ["parse-cik", "lookup-user-agent", "configure-client", "send"])
  val noEarlyResult = s.phase == "done" or s.obs.channel == "none"
  val completeReplay = s.phase == "done" and s.id == 23
  val noCompleteReplay = not(completeReplay)
}
