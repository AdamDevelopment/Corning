"""Tydzień 4: testy odbiorcze klienta. Testy integracyjne z symulatorem uruchamianym jako osobny proces."""
import socket
import subprocess
import sys
import time
from pathlib import Path

import pytest

from il_station.client import InstrumentClient

SIM = Path(__file__).resolve().parents[2] / "sim" / "il_simulator.py"
PORT = 5077


@pytest.fixture(scope="module")
def simulator():
    proc = subprocess.Popen([sys.executable, str(SIM), "--port", str(PORT)],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(50):                      # czekaj, aż port zacznie słuchać
        try:
            socket.create_connection(("127.0.0.1", PORT), 0.1).close()
            break
        except OSError:
            time.sleep(0.1)
    yield
    proc.terminate()
    proc.wait(5)


def test_valid_and_boundary(simulator):
    with InstrumentClient(port=PORT) as c:
        assert c.measure("SN-000101", 1, 1310).verdict == "PASS"
        ev = c.measure("SN-000103", 1, 1310)
        assert (ev.verdict, ev.il_display) == ("FAIL", "0.300")


def test_partial_read_is_reassembled(simulator):
    with InstrumentClient(port=PORT) as c:
        assert c.measure("SN-000201", 1, 1310).verdict == "PASS"


def test_late_response_does_not_leak_into_next_measurement(simulator):
    with InstrumentClient(port=PORT, timeout_s=1.0) as c:
        assert c.measure("SN-000203", 1, 1310).reason == "TIMEOUT"
        time.sleep(1.5)                      # spóźniona odpowiedź już "przyszła"
        ev = c.measure("SN-000101", 1, 1310)
        assert (ev.verdict, ev.il_db is not None) == ("PASS", True)


@pytest.mark.parametrize("sample, reason", [
    ("SN-000105", "NOT_FINITE"),
    ("SN-000106", "BAD_UNIT"),
    ("SN-000204", "DISCONNECTED"),
    ("SN-000205", "DISCONNECTED"),
    ("SN-000206", "FRAME_TOO_LONG"),
    ("SN-999999", "INSTRUMENT_ERROR"),
])
def test_faults_give_error(simulator, sample, reason):
    with InstrumentClient(port=PORT) as c:
        ev = c.measure(sample, 1, 1310)
        assert (ev.verdict, ev.reason) == ("ERROR", reason)
