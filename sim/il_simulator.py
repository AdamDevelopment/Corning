"""Symulator stanowiska IL po TCP (bez aparatury).

Uruchom:  python3 sim/il_simulator.py --port 5025
Protokół: komendy ASCII zakończone LF.
  *IDN?                      -> SIM,IL-STATION,0001,1.0
  MEAS:IL? <sample>,<ch>,<wl> -> rekord kontraktu (pola rozdzielone ';')
  inne                       -> ERR;-113;Undefined header
Scenariusze błędów wybiera numer próbki (patrz FAULTS).
Komendy na jednym połączeniu są obsługiwane po kolei, jak w prawdziwym przyrządzie.
"""
from __future__ import annotations

import argparse
import asyncio
from datetime import datetime, timezone

# sample_id -> (p_ref, p_meas, unit)
SAMPLES = {
    "SN-000101": ("-3.2000", "-3.4500", "dBm"),   # 0.2500 PASS
    "SN-000102": ("-3.2000", "-3.5000", "dBm"),   # 0.3000 PASS (na granicy)
    "SN-000103": ("-3.2000", "-3.5004", "dBm"),   # 0.3004 FAIL
    "SN-000105": ("-3.2000", "NaN", "dBm"),       # ERROR NOT_FINITE
    "SN-000106": ("-3.2000", "-3.4100", "mW"),    # ERROR BAD_UNIT
    "SN-000201": ("-3.2000", "-3.4200", "dBm"),   # odpowiedź w dwóch kawałkach
    "SN-000203": ("-3.2000", "-3.4300", "dBm"),   # odpowiedź po 2 s (za późno)
}
FAULTS = {
    "SN-000201": "split",       # częściowy odczyt: 2 zapisy z przerwą 0,3 s
    "SN-000203": "late",        # opóźnienie 2,0 s, dłuższe niż timeout klienta 1,0 s
    "SN-000204": "close",       # rozłączenie bez odpowiedzi
    "SN-000205": "partial",     # część rekordu bez LF, potem rozłączenie
    "SN-000206": "too_long",    # 300 bajtów bez LF
}
IDN = "SIM,IL-STATION,0001,1.0"


def utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"


def record(sample: str, ch: str, wl: str) -> str:
    p_ref, p_meas, unit = SAMPLES[sample]
    return ";".join([sample, ch, wl, p_ref, p_meas, unit, utc_now()])


async def handle(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
    peer = writer.get_extra_info("peername")
    try:
        while line := await reader.readline():
            cmd = line.decode("ascii", "replace").strip()
            print(f"{utc_now()} {peer} <- {cmd!r}", flush=True)
            if cmd.upper() == "*IDN?":
                writer.write((IDN + "\n").encode())
            elif cmd.upper().startswith("MEAS:IL? "):
                args = cmd[9:].split(",")
                if len(args) != 3:
                    writer.write(b"ERR;-109;Missing parameter\n")
                    await writer.drain()
                    continue
                sample, ch, wl = (a.strip() for a in args)
                fault = FAULTS.get(sample)
                if fault == "close":
                    break
                if fault == "partial":
                    writer.write(f"{sample};{ch};{wl};-3.2".encode())
                    await writer.drain()
                    break
                if fault == "too_long":
                    writer.write(b"X" * 300)
                    await writer.drain()
                    continue
                if sample not in SAMPLES:
                    writer.write(b"ERR;-222;Unknown sample\n")
                    await writer.drain()
                    continue
                data = (record(sample, ch, wl) + "\n").encode()
                if fault == "split":
                    writer.write(data[:12])
                    await writer.drain()
                    await asyncio.sleep(0.3)
                    writer.write(data[12:])
                elif fault == "late":
                    await asyncio.sleep(2.0)
                    writer.write(data)
                else:
                    writer.write(data)
            else:
                writer.write(b"ERR;-113;Undefined header\n")
            await writer.drain()
    except (ConnectionResetError, BrokenPipeError):
        pass                                   # klient zamknął połączenie po timeoutcie
    finally:
        writer.close()
        print(f"{utc_now()} {peer} closed", flush=True)


async def main(host: str, port: int) -> None:
    server = await asyncio.start_server(handle, host, port)
    print(f"IL simulator listening on {host}:{port}", flush=True)
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=5025)
    a = ap.parse_args()
    try:
        asyncio.run(main(a.host, a.port))
    except KeyboardInterrupt:
        pass
