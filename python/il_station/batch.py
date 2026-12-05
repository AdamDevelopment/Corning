"""Tydzień 2: python -m il_station.batch ../data/readings.csv  ->  format expected_results.csv"""
from __future__ import annotations

import sys
from pathlib import Path

OUT_HEADER = "line_no;sample_id;verdict;il_db;il_display;reason"


def process_file(path: Path) -> list[str]:
    """Sprawdź nagłówek, pomiń puste linie, zwróć listę wierszy wyniku (z nagłówkiem OUT_HEADER)."""
    raise NotImplementedError


if __name__ == "__main__":
    for row in process_file(Path(sys.argv[1])):
        print(row)
