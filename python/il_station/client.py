"""Tydzień 4: synchroniczny klient symulatora (prototyp). Wymagania w przewodniku, tydzień 4."""
from __future__ import annotations

from .evaluate import Evaluation


class InstrumentError(Exception):
    def __init__(self, reason: str, detail: str = "") -> None:
        super().__init__(f"{reason}: {detail}" if detail else reason)
        self.reason = reason


class InstrumentClient:
    def __init__(self, host: str = "127.0.0.1", port: int = 5025, timeout_s: float = 1.0) -> None:
        raise NotImplementedError

    def close(self) -> None:
        raise NotImplementedError

    def __enter__(self) -> "InstrumentClient":
        return self

    def __exit__(self, *exc: object) -> None:
        self.close()

    def query(self, command: str) -> str:
        """Wyślij komendę + LF, zwróć jedną pełną linię. TIMEOUT / DISCONNECTED / FRAME_TOO_LONG."""
        raise NotImplementedError

    def measure(self, sample_id: str, channel: int, wavelength_nm: int) -> Evaluation:
        raise NotImplementedError
