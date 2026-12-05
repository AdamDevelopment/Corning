"""Tydzień 2: ocena PASS/FAIL/ERROR według IL-RULE-1."""
from __future__ import annotations

from dataclasses import dataclass
from decimal import Decimal

from . import contract as c
from .parser import Reading


@dataclass(frozen=True)
class Evaluation:
    verdict: str                  # "PASS" | "FAIL" | "ERROR"
    il_db: Decimal | None
    reason: str | None

    @property
    def il_display(self) -> str:
        return "" if self.il_db is None else format_display(self.il_db)


def insertion_loss_db(p_ref_dbm: Decimal, p_meas_dbm: Decimal) -> Decimal:
    raise NotImplementedError


def format_display(il_db: Decimal) -> str:
    """3 miejsca po przecinku, ROUND_HALF_UP, tylko do wyświetlania."""
    raise NotImplementedError


def evaluate(reading: Reading, limit_db: Decimal = c.LIMIT_DB) -> Evaluation:
    raise NotImplementedError


def evaluate_line(line: str, limit_db: Decimal = c.LIMIT_DB) -> tuple[str, Evaluation]:
    """Zwróć (sample_id z tekstu, ocena). ReadingError -> Evaluation('ERROR', None, reason)."""
    raise NotImplementedError
