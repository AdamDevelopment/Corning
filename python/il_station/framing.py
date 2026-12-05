"""Tydzień 4: ramkowanie strumienia TCP."""
from __future__ import annotations


class FrameError(Exception):
    def __init__(self, reason: str) -> None:
        super().__init__(reason)
        self.reason = reason          # "FRAME_TOO_LONG" | "BAD_FRAME"


class LineFramer:
    def __init__(self, max_len: int = 256) -> None:
        self.max_len = max_len

    @property
    def pending(self) -> int:
        raise NotImplementedError

    def feed(self, data: bytes) -> list[str]:
        """Dołóż bajty do bufora, zwróć pełne linie (bez LF i CR), resztę zachowaj."""
        raise NotImplementedError
