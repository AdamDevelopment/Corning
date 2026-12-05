"""Tydzień 2: parser rekordu. Napisz sam; kontrakt w contract.py i w przewodniku (sekcja Projekt przewodni)."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from decimal import Decimal


class ReadingError(ValueError):
    """Odczyt niewiarygodny (to nie jest FAIL produktu). Atrybut .reason = kod z contract.REASONS."""

    def __init__(self, reason: str, detail: str = "") -> None:
        super().__init__(f"{reason}: {detail}" if detail else reason)
        self.reason = reason


@dataclass(frozen=True)
class Reading:
    sample_id: str
    channel: int
    wavelength_nm: int
    p_ref_dbm: Decimal
    p_meas_dbm: Decimal
    measured_at_utc: datetime


def split_record(line: str) -> list[str]:
    """Podziel linię po ';' i usuń białe znaki z pól."""
    raise NotImplementedError


def parse_fields(fields: list[str]) -> Reading:
    """Zwróć Reading albo rzuć ReadingError z pierwszym błędem w kolejności contract.REASONS."""
    raise NotImplementedError


def parse_line(line: str) -> Reading:
    return parse_fields(split_record(line))
