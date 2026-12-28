"""Rehearse the Cabal source distribution in a fresh store and empty terminal cwd."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile


ROOT = Path(__file__).resolve().parents[1]
DEMO = "sec-edgar-demo"
INDEX_STATE = "2026-12-23T20:56:35Z"
SOURCES = {
    "sec-edgar-api": "7a48265db0a9e1fa432a58925b8cb22d69418c79848a031af5cd3854f4d9904f",
    "sec-edgar-client": "5afaf652d9fdf69831f6c9ba45e579044671cf1d38e7723d6c74c7b685ab3976",
}


def clean_revision():
    if subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT):
        sys.exit("Run the installed rehearsal from a clean Git checkout")
    return subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()


def check_plan(plan, digest, lock):
    units = plan["install-plan"]
    demo = [u for u in units if u["pkg-name"] == DEMO]
    if not {"lib", f"exe:{DEMO}"} <= {u["component-name"] for u in demo}:
        sys.exit("Missing Demo library or executable in the install plan")
    for unit in demo:
        if unit["pkg-src"]["type"] != "local-tar" or unit["pkg-src-sha256"] != digest:
            sys.exit("Cabal did not install the exact local source archive")

    for name, source_hash in SOURCES.items():
        selected = [u for u in units if u["pkg-name"] == name]
        if not any(u["component-name"] == "lib" for u in selected):
            sys.exit(f"Missing {name} library in the install plan")
        for unit in selected:
            src = unit["pkg-src"]
            if (src["type"] != "repo-tar" or src["repo"]["type"] != "secure-repo"
                    or src["repo"]["uri"] != "https://hackage.haskell.org/"
                    or unit["pkg-src-sha256"] != source_hash):
                sys.exit(f"Unexpected source for {name}")
        # Hackage can revise the Cabal description without changing the source tar.
        revisions = {(u["pkg-version"], u["pkg-cabal-sha256"]) for u in selected}
        if len(revisions) != 1:
            sys.exit(f"Conflicting revisions for {name}")
        version, cabal_hash = revisions.pop()
        package = f"{name}-{version}"
        if (f"hackage: {package}@rev:0\n" not in lock
                or f"hackage: {package}@sha256:{cabal_hash}," not in lock):
            sys.exit(f"Unexpected Cabal revision for {package} ({cabal_hash})")
        print(f"{package}@rev:0  Cabal SHA-256 {cabal_hash}")


def smoke(work, fixture, script):
    binary = work / "bin" / DEMO
    store = work / "cabal/store"
    installed = list(store.glob(f"ghc-*/{DEMO}-*/share/**/fixtures/submissions.json"))
    if not installed or any(path.read_bytes() != fixture for path in installed):
        sys.exit("The installed fixture does not match the archive")

    empty = work / "empty"
    empty.mkdir()
    env = {"HOME": str(work / "home"), "LANG": "C.UTF-8"}
    subprocess.run([sys.executable, "-I", "-", binary], input=script, cwd=empty, env=env, check=True)

    def run_offline(*args):
        return subprocess.run([binary, *args], cwd=empty, env=env, stdin=subprocess.DEVNULL,
                              capture_output=True, start_new_session=True, timeout=5)

    # Cabal can install the data for more than one component in this disposable store.
    for path in installed:
        path.write_bytes(b"{")
    result = run_offline("--summary")
    if result.returncode != 1 or result.stdout or b"InvalidJson" not in result.stderr:
        sys.exit("Expected --summary to reject the malformed installed fixture")
    print("Malformed installed sample rejected by --summary (empty stdout, exit 1)")

    for path in installed:
        path.unlink()
    for args in ([], ["--summary"]):
        result = run_offline(*args)
        if (result.returncode != 1 or result.stdout or b"does not exist" not in result.stderr
                or not any(bytes(path) in result.stderr for path in installed)):
            sys.exit(f"Expected a visible missing-file error for {DEMO} {' '.join(args)}")
    print("Browser and --summary reported missing fixtures/submissions.json on stderr (exit 1)")


def rehearse(work, revision):
    home = work / "home"
    home.mkdir()
    cabal = work / "cabal"
    cabal.mkdir()
    (cabal / "config").write_text(
        "repository hackage.haskell.org\n  url: https://hackage.haskell.org/\n  secure: True\n"
    )
    env = {"PATH": os.environ["PATH"], "HOME": str(home), "CABAL_DIR": str(cabal),
           "LANG": "C.UTF-8", "TMPDIR": str(work)}
    subprocess.run(["cabal", "check"], cwd=ROOT, env=env, check=True)
    subprocess.run(["cabal", "sdist", "--ignore-project", "-v0", f"--output-directory={work}",
                    f"--builddir={work / 'sdist'}"], cwd=ROOT, env=env, check=True)
    archive, = work.glob(f"{DEMO}-*.tar.gz")
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print(f"Revision {revision}\n{archive.name} SHA-256 {digest}\nIndex state {INDEX_STATE}", flush=True)
    package = archive.name.removesuffix(".tar.gz")
    with tarfile.open(archive) as source:
        fixture = source.extractfile(f"{package}/fixtures/submissions.json").read()
        script = source.extractfile(f"{package}/ci/terminal_smoke.py").read()
        lock = source.extractfile(f"{package}/stack.yaml.lock").read().decode()
    if fixture != (ROOT / "fixtures/submissions.json").read_bytes():
        sys.exit("The source archive changed the fixture")

    (work / "cabal.project").write_text(f"packages: ./{archive.name}\n")
    subprocess.run(["cabal", "update"], cwd=work, env=env, check=True)
    # An explicit build directory retains the install solver's final plan.
    subprocess.run(["cabal", "install", f"exe:{DEMO}", "-j4", f"--index-state={INDEX_STATE}",
                    f"--builddir={work / 'build'}", "--install-method=copy",
                    f"--installdir={work / 'bin'}"], cwd=work, env=env, check=True)
    plan = json.loads((work / "build/cache/plan.json").read_text().replace(str(work), "<work>"))
    check_plan(plan, digest, lock)
    smoke(work, fixture, script)
    return {"revision": revision, "archive": archive.name, "sha256": digest,
            "index-state": INDEX_STATE, "plan": plan, "terminal": "passed",
            "summary": "both recorded rows in source order, redirected stdout, exit 0",
            "invalid-fixture": "--summary reported invalid JSON on stderr, exit 1",
            "missing-fixture": "browser and --summary reported missing file on stderr, exit 1"}


if __name__ == "__main__":
    head = clean_revision()
    with tempfile.TemporaryDirectory(prefix="sec-edgar-demo-") as directory:
        report = rehearse(Path(directory).resolve(), head)
    if clean_revision() != head:
        sys.exit("Checkout changed during rehearsal")
    output = ROOT / ".ci/installed.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report, indent=2) + "\n")
    print("Installed rehearsal passed. Evidence written to .ci/installed.json")
