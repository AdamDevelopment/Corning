"""Testy odbiorcze (kryteria projektu). Własne testy jednostkowe pisz w osobnych plikach."""
from pathlib import Path

from il_station.batch import process_file

DATA = Path(__file__).resolve().parents[2] / "data"


def test_golden_file_matches_expected_results():
    expected = (DATA / "expected_results.csv").read_text(encoding="utf-8").splitlines()
    assert process_file(DATA / "readings.csv") == expected
