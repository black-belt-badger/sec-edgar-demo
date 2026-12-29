"""Exercise the offline program through pipes and a real pseudo-terminal."""
import fcntl
import os
import pty
import select
import struct
import subprocess
import sys
import termios
import time


def redirected(binary, *args):
    return subprocess.run([binary, *args], env={"LANG": "C.UTF-8"},
                          stdin=subprocess.DEVNULL, capture_output=True,
                          start_new_session=True, timeout=5)


def check_summary(binary):
    help_text = redirected(binary, "--help")
    if help_text.returncode != 0 or b"--summary" not in help_text.stdout:
        raise RuntimeError("Expected --help to describe --summary")
    expected = (b"10-K 2025-11-14 0000829224-25-000114\n"
                b"10-K 2024-11-20 0000829224-24-000057\n")
    result = redirected(binary, "--summary")
    if result.returncode != 0 or result.stdout != expected or result.stderr:
        raise RuntimeError(f"Expected both recorded filings on stdout, got exit {result.returncode} "
                           f"and stdout {result.stdout!r}")
    print("Redirected --summary passed (both filings in SEC order, empty stderr)")


def check_output_failure(binary):
    # Linux /dev/full accepts the open but rejects a buffered write at flush.
    if not os.path.exists("/dev/full"):
        if sys.platform.startswith("linux"):
            raise RuntimeError("Missing /dev/full for the output failure check")
        return
    for option in ("--summary", "--help"):
        with open("/dev/full", "wb") as full:
            result = subprocess.run([binary, option], env={"LANG": "C.UTF-8"},
                                    stdin=subprocess.DEVNULL, stdout=full,
                                    stderr=subprocess.PIPE, timeout=5)
        if result.returncode != 1 or b"space left on device" not in result.stderr.lower():
            raise RuntimeError(f"Expected {option} to report an output failure, got {result!r}")
        reader, writer = os.pipe()
        os.close(reader)
        with os.fdopen(writer, "wb") as sink:
            result = subprocess.run([binary, option], env={"LANG": "C.UTF-8"},
                                    stdin=subprocess.DEVNULL, stdout=sink,
                                    stderr=subprocess.PIPE, timeout=5)
        if result.returncode != 1 or b"broken pipe" not in result.stderr.lower():
            raise RuntimeError(f"Expected {option} to report a closed pipe, got {result!r}")
    print("Redirected --summary and --help reported a full device and a closed pipe")


def wait_for(master, marker):

    output = bytearray()
    deadline = time.monotonic() + 15
    while marker not in output:
        remaining = deadline - time.monotonic()
        if remaining <= 0 or not select.select([master], [], [], remaining)[0]:
            raise RuntimeError(f"Terminal did not show {marker!r}: {output[-1800:]!r}")
        output.extend(os.read(master, 8192))


def check_terminal(binary, env, steps, quit_key):
    master, slave = pty.openpty()
    try:
        try:
            fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 120, 0, 0))
            process = subprocess.Popen([binary], stdin=slave, stdout=slave, stderr=slave, env=env)
        finally:
            os.close(slave)

        try:
            wait_for(master, b"sbux-20250928.htm")
            for key, document in steps:
                os.write(master, key)
                wait_for(master, document)
            os.write(master, quit_key)
            if process.wait(timeout=5) != 0:
                raise RuntimeError(f"Terminal exited unsuccessfully after {quit_key!r}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()
    finally:
        os.close(master)


def check_live_config(binary, env, cik, diagnostic):
    result = subprocess.run([binary, "--live", cik], env=env, capture_output=True, timeout=5)
    if result.returncode != 1 or diagnostic not in result.stderr:
        raise RuntimeError(f"Expected {diagnostic!r}, got exit {result.returncode} and stderr {result.stderr!r}")


def main(binary):
    check_summary(binary)
    check_output_failure(binary)
    env = dict(os.environ, TERM="xterm-256color")
    env.pop("SEC_USER_AGENT", None)
    check_terminal(binary, env, [(b"\x1b[B", b"sbux-20240929.htm"), (b"\x1b[A", b"sbux-20250928.htm")], b"q")
    check_terminal(binary, env, [], b"\x1b")
    check_live_config(binary, env, "invalid", b"Expected a numeric CIK")
    check_live_config(binary, env, "829224", b"Set SEC_USER_AGENT")
    check_live_config(binary, dict(env, SEC_USER_AGENT=" "), "829224", b"Invalid SEC client configuration")
    print("Terminal smoke passed (navigation, q/Esc and live-mode configuration)")


if __name__ == "__main__":
    main(sys.argv[1])
