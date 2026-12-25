#!/usr/bin/env python3
"""`dev.sh`, against the service it starts. Its tokens go to a temporary directory."""
import hashlib
import os
import re
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ADDR = "127.0.0.1:8198"


def check(ok, what):
    if not ok:
        sys.exit(f"FAIL development token: {what}")


def dev(directory, *args, **env):
    env = {**{k: v for k, v in os.environ.items() if k != "ONDJANGO_TOKENS"}, "ONDJANGO_DEV_DIR": directory, **env}
    return subprocess.run([f"{HERE}/dev.sh", *args], env=env, capture_output=True, text=True)


def status(token):
    req = urllib.request.Request(f"http://{ADDR}/v1/orders", headers={"Authorization": f"Bearer {token}"})
    try:
        return urllib.request.urlopen(req, timeout=5).status
    except urllib.error.HTTPError as e:
        return e.code
    except OSError:
        return 0


with tempfile.TemporaryDirectory() as tmp:
    a, b = f"{tmp}/a", f"{tmp}/b"
    env = {**os.environ, "ONDJANGO_DEV_DIR": a}
    env.pop("ONDJANGO_TOKENS", None)
    # Eight at once, on first use: all must get the same one. A slow `od` makes them all
    # find no token, and then each writes its own after the one before has read.
    os.mkdir(f"{tmp}/bin")
    with open(f"{tmp}/bin/od", "w") as f:
        f.write(f'#!/bin/sh\nsleep $SLOW\nexec {shutil.which("od")} "$@"\n')
    os.chmod(f"{tmp}/bin/od", 0o755)
    slow = {**env, "PATH": f"{tmp}/bin:{env['PATH']}"}
    many = [subprocess.Popen([f"{HERE}/dev.sh", "token"], env={**slow, "SLOW": str(1 + n / 5)}, stdout=subprocess.PIPE, text=True) for n in range(8)]
    seen = {p.communicate()[0] for p in many}
    check(len(seen) == 1 and re.fullmatch(r"[0-9a-f]{64}\n", next(iter(seen))), "one token, alone on the output")
    mine, other = next(iter(seen)).strip(), dev(b, "token").stdout.strip()
    check(mine != other and len(other) == 64, "another copy has another token")
    check(os.listdir(a) == ["token"], "nothing else is left behind")
    check(stat.S_IMODE(os.stat(f"{a}/token").st_mode) == 0o600 and stat.S_IMODE(os.stat(a).st_mode) == 0o700, "only its owner reads it")
    os.chmod(f"{b}/token", 0o644)
    r = dev(b, "token")
    check(r.returncode == 1 and not r.stdout and other not in r.stderr, "one that others can read is refused")
    r = dev(a, "token", ONDJANGO_TOKENS="[]")
    check(r.returncode == 1 and not r.stdout, "with tokens of your own there is no other")
    check(subprocess.run(["git", "check-ignore", "-q", ".dev/token"], cwd=HERE).returncode == 0, "git does not see it")

    log = open(f"{tmp}/log", "w+")
    env.update(SHOP_API_ADDR=ADDR, ONDJANGO_SHUTDOWN_DRAIN_SECS="0")
    check(status(mine) == 0, f"{ADDR} is already in use")
    child = subprocess.Popen([f"{HERE}/dev.sh", "start"], env=env, stdout=log, stderr=log)
    try:
        for _ in range(200):
            if status(mine) or child.poll() is not None:
                break
            time.sleep(0.05)
        got = {"mine": status(mine), "another copy's": status(other), "shop-token": status("shop-token")}
        check(got == {"mine": 200, "another copy's": 401, "shop-token": 401}, f"who gets in: {got}")
        shown = subprocess.run(["ps", "-Eww", "-p", str(child.pid)] if sys.platform == "darwin" else ["cat", f"/proc/{child.pid}/environ"], capture_output=True, text=True).stdout
        check(hashlib.sha256(mine.encode()).hexdigest() in shown, "the environment of the service cannot be read, so nothing is proved")
        check(mine not in shown, "the service has the token, not only its hash")
    finally:
        child.send_signal(signal.SIGTERM)
        child.wait(10)
    log.seek(0)
    check(mine not in log.read(), "the token is in the log")
print("ok: a token of one's own, for its owner only")
