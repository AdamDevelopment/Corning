# BUG-DEMO-42 (fikcyjne zgłoszenie)

**Title:** ST03 reports PASS for samples that fail on ST01
**Env:** ST01 Windows en-US, ST03 Windows pl-PL (nowy obraz systemu), SW 0.0.9, IL-RULE-1, limit 0.3000 dB
**Observed:**
1. ST03: każda próbka dostaje PASS, także SN-000108 (IL 0,9000 dB na ST01).
2. ST01: SN-000103 (IL 0,3004 dB) dostaje PASS, choć powinna dostać FAIL.
3. Raport z innego zakładu (de-DE): wszystkie próbki FAIL, w logu IL ok. 35 000 dB.
**Expected:** werdykt zgodny z IL-RULE-1 na każdym stanowisku; błąd odczytu = ERROR, nie PASS.

Zadanie: odtwórz każdy objaw testem, popraw minimalnie, dopisz testy regresji, napisz commit message po angielsku.
