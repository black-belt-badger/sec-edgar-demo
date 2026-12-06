"""Exercise the installed offline program through a real pseudo-terminal."""
import fcntl
import os
import pty
import select
import struct
import subprocess
import sys
import termios
import time

master, slave = pty.openpty()
fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 120, 0, 0))
env = dict(os.environ, TERM="xterm-256color")
env.pop("SEC_USER_AGENT", None)
process = subprocess.Popen([sys.argv[1]], stdin=slave, stdout=slave, stderr=slave, env=env)
os.close(slave)

def wait_for(marker):
    output = bytearray()
    deadline = time.monotonic() + 15
    while marker not in output:
        remaining = deadline - time.monotonic()
        if remaining <= 0 or not select.select([master], [], [], remaining)[0]:
            raise RuntimeError(f"Terminal did not show {marker!r}: {output[-1800:]!r}")
        output.extend(os.read(master, 8192))

try:
    wait_for(b"sbux-20250928.htm")
    os.write(master, b"\x1b[B")
    wait_for(b"20240929")
    os.write(master, b"q")
    if process.wait(timeout=5) != 0:
        raise RuntimeError("Terminal exited unsuccessfully")
finally:
    if process.poll() is None:
        process.kill()
        process.wait()
    os.close(master)
