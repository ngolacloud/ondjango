#!/usr/bin/env python3
"""Two replicas over one PostgreSQL, through the failures a database store must survive.

    DATABASE_URL=<empty, migrated database> python3 postgres_e2e.py [ayize]

40 clients place 200 orders, repeating each one until it is accepted. Meanwhile one
replica is killed without warning and every database connection is cut, twice. Then:
one order per Idempotency-Key, each one reserved once, and all of it still there after a
restart. A replica whose database is gone must say so and recover by itself. Takes about
45 s: the events the dead replica had taken wait for their lease.
"""
import concurrent.futures as futures
import contextlib
import json
import os
import signal
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

AYIZE = sys.argv[1] if len(sys.argv) > 1 else "ayize"
URL = os.environ["DATABASE_URL"]
HERE = os.path.dirname(os.path.abspath(__file__))
PORTS = (8194, 8195)
METRICS = 8196
ORDERS, STOCK = 200, 1000


def start(port, **settings):
    # Every client here has the same address, so they would share one budget.
    env = {"ONDJANGO_RATE_LIMIT_MAX_REQUESTS": "0", "ONDJANGO_SHUTDOWN_DRAIN_SECS": "1", "ONDJANGO_CHECK_ANSWERS": "on",
           "ONDJANGO_TOKENS": open(os.path.join(HERE, "test_tokens.json")).read(),
           **os.environ, "SHOP_API_ADDR": f"127.0.0.1:{port}", **settings}
    log = open(os.path.join(os.environ.get("TMPDIR", "/tmp"), f"ondjango-e2e-{port}.log"), "a")
    child = subprocess.Popen([AYIZE, "run"], cwd=HERE, env=env, stdout=log, stderr=log)
    for _ in range(200):
        if call(port, "GET", "/health/live")[0] == 200:
            return child
        if child.poll() is not None:
            sys.exit(f"replica {port} did not start: see {log.name}")
        time.sleep(0.05)
    sys.exit(f"replica {port} does not answer")


def call(port, method, path, body=None, key=None):
    headers = {"Authorization": "Bearer shop-token", "Content-Type": "application/json"}
    if key:
        headers["Idempotency-Key"] = key
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", method=method, headers=headers,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=15) as res:
            return res.status, json.loads(res.read() or b"null")
    except urllib.error.HTTPError as e:
        return e.code, None
    except OSError:
        return 0, None


def psql(sql, url=URL):
    return subprocess.run(["psql", url, "-Atqc", sql], check=True, capture_output=True, text=True).stdout.strip()


def place(i):
    body = {"customer": f"c{i}", "lines": [{"product_id": "7", "qty": 1 + i % 3}]}
    failures = 0
    for attempt in range(200):
        # Every order goes to both replicas in turn, so the key is what makes it one.
        status, order = call(PORTS[(i + attempt) % 2], "POST", "/v1/orders/place", body, key=f"k{i}")
        if status == 200:
            return order["id"], failures
        if status not in (0, 500):
            sys.exit(f"order {i}: unexpected status {status}")
        failures += 1
        time.sleep(0.05)
    sys.exit(f"order {i} was never accepted")


def metric(line):
    """Whether the replica on PORTS[0] shows `line`, a whole series and its value."""
    with urllib.request.urlopen(f"http://127.0.0.1:{METRICS}/metrics", timeout=5) as res:
        return line in res.read().decode().splitlines()


def shows(line):
    deadline = time.time() + 25
    while not metric(line):
        assert time.time() < deadline, f"/metrics never showed {line}"
        time.sleep(0.2)


def reaches(status, path="/health/ready"):
    deadline = time.time() + 15
    while call(PORTS[0], "GET", path)[0] != status:
        assert time.time() < deadline, f"{path} never answered {status}"
        time.sleep(0.1)


@contextlib.contextmanager
def no_database():
    parts = urllib.parse.urlsplit(URL)
    name, admin = parts.path[1:], parts._replace(path="/postgres").geturl()
    psql(f'ALTER DATABASE "{name}" ALLOW_CONNECTIONS false', admin)
    try:
        psql(f"SELECT count(pg_terminate_backend(pid)) FROM pg_stat_activity WHERE datname = '{name}'", admin)
        yield
    finally:
        psql(f'ALTER DATABASE "{name}" ALLOW_CONNECTIONS true', admin)


def lose_the_database():
    with no_database():
        reaches(503)
        assert call(PORTS[0], "GET", "/health/live")[0] == 200, "alive without a database"
        # A failed handler is where a counter is most easily lost.
        failed = [call(PORTS[0], "GET", "/v1/orders")[0] for _ in range(3)]
        assert failed == [500] * 3, failed
        assert metric('seiva_http_requests_total{method="GET",route="/v1/orders",status="5xx"} 3'), "500s not counted"
        assert metric("seiva_http_requests_in_flight 0"), "a failed request is still in flight"
        shows("ondjango_store_up 0")
    reaches(200)
    shows("ondjango_store_up 1")
    print("database lost: not ready, still alive, and ready again when it came back")


def share_the_limit():
    """400 requests at once, half to each replica: exactly LIMIT get through."""
    limit, wrong_path = 60, "/nowhere"  # a 404 needs no database, only the limiter
    children[:] = [start(p, ONDJANGO_RATE_LIMIT_MAX_REQUESTS=str(limit), ONDJANGO_RATE_LIMIT_SHARED="true") for p in PORTS]

    def flood():
        with futures.ThreadPoolExecutor(40) as pool:
            got = list(pool.map(lambda i: call(PORTS[i % 2], "GET", wrong_path)[0], range(400)))
        assert set(got) == {404, 429}, set(got)
        return got.count(404)

    served = flood()
    assert served == limit, f"{served} requests got through a limit of {limit}"
    # Without the database each replica is on its own, and quick about it. Fresh
    # replicas, because these two remember that the client is over the limit.
    for i, port in enumerate(PORTS):
        children[i].kill()
        children[i].wait()
        children[i] = start(port, ONDJANGO_RATE_LIMIT_MAX_REQUESTS=str(limit), ONDJANGO_RATE_LIMIT_SHARED="true")
    began = time.time()
    with no_database():
        served = flood()
    assert served == 2 * limit, f"{served} requests got through two limits of {limit}"
    assert time.time() - began < 10, "a lost database held the requests up"
    print(f"one limit for two replicas: {limit} of 400; without the database, {limit} each")


def available():
    return call(PORTS[0], "POST", "/v1/inventories/available", {"id": 7})[1]["available"]


children = [start(PORTS[0], ONDJANGO_METRICS_ADDR=f"127.0.0.1:{METRICS}"), start(PORTS[1])]
try:
    assert call(PORTS[0], "POST", "/v1/inventories/receive", {"product_id": "7", "qty": STOCK})[0] == 200
    with futures.ThreadPoolExecutor(40) as pool:
        work = [pool.submit(place, i) for i in range(ORDERS)]
        done = lambda n: next((True for _ in iter(lambda: time.sleep(0.005), 1) if sum(w.done() for w in work) >= n))
        cut = ("SELECT count(pg_terminate_backend(pid)) FROM pg_stat_activity "
               "WHERE datname = current_database() AND pid <> pg_backend_pid()")
        done(40)
        print("connections cut:", psql(cut))
        done(80)
        children[1].send_signal(signal.SIGKILL)
        children[1].wait()
        print("replica killed, outbox:", psql("SELECT count(*) FROM ondjango.outbox"))
        done(120)
        print("connections cut:", psql(cut))
        results = [w.result() for w in work]
    print("requests that had to be repeated:", sum(f for _, f in results))
    children[1] = start(PORTS[1])

    ids = {i for i, _ in results}
    listed = {o["id"] for o in call(PORTS[1], "GET", "/v1/orders")[1]}
    assert len(ids) == ORDERS, f"{len(ids)} orders for {ORDERS} keys"
    assert listed == ids, f"{len(listed)} orders stored for {ORDERS} keys"

    deadline = time.time() + 60
    while psql("SELECT count(*) FROM ondjango.outbox") != "0":
        assert time.time() < deadline, "the outbox did not drain"
        time.sleep(0.2)
    want = STOCK - sum(1 + i % 3 for i in range(ORDERS))
    assert psql("SELECT count(*) FROM ondjango.dead_letters") == "0", "dead letters"
    assert available() == want, f"stock {available()}, expected {want}"

    lose_the_database()
    assert available() == want, "the stock outlived the loss of the database"

    for child in children:
        child.terminate()
    reaches(503)
    codes = [child.wait(timeout=20) for child in children]
    assert codes == [0, 0], f"a clean stop, not {codes}"
    children = [start(p) for p in PORTS]
    assert available() == want, "the stock outlived a restart"
    for child in children:
        child.kill()
        child.wait()
    share_the_limit()
    print(f"ok: {ORDERS} orders, each placed and reserved once, and kept")
finally:
    for child in children:
        child.kill()
