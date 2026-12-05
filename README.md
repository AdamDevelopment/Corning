# msi-il-lab: pakiet startowy (bez rozwiązań) — wersja zaktualizowana (5.12.2026)

Syntetyczne stanowisko kontroli tłumienia wtrąceniowego (IL). Działa bez aparatury.
Instrukcje, diagramy i zaktualizowany harmonogram (5.12.2026–10.01.2027) są w przewodniku „Przewodnik nauki MSI Software Engineer”. Klucz odpowiedzi to osobny katalog/ZIP (`msi-il-lab-KLUCZ`).

## Zawartość
| Katalog | Co jest | Kiedy |
|---|---|---|
| `data/` | `readings.csv` (17 rekordów), `expected_results.csv`, `day1_*.txt` | od soboty 5.12 |
| `python/` | `contract.py` (gotowy), szkielety `parser`/`evaluate`/`batch`/`framing`/`client`, testy odbiorcze | tydz. 0–2 |
| `sim/` | `il_simulator.py`: symulator TCP z błędami (bez zależności) | tydz. 2–4 |
| `csharp/acceptance/` | testy odbiorcze do skopiowania do własnego projektu xUnit | tydz. 1–3 |
| `sql/` | `01_schema`, `02_seed`, `03_exercises` (S1–S10), `04_idempotent_insert`, `05_stored_procedure`; `sqlite/` wariant przejściowy | tydz. 1–4 |
| `legacy/` | `src/`: cudzy kod z błędem `BUG-DEMO-42`; testy tworzysz obok w `Legacy.Tests/` | grind 29.12 |
| `worksample/` | `src/`: próbka pracy 90 min (`REQ-031`, `BUG-DEMO-57`); testy w `WorkSample.Tests/` | tydz. 5 (7.01) |

## Start (macOS, Apple Silicon)
```bash
cd msi-il-lab/python
python3 -m venv .venv && source .venv/bin/activate
pip install pytest
python -m pytest -q          # na starcie testy odbiorcze NIE przechodzą: to Twoje zadanie

python3 ../sim/il_simulator.py --port 5025   # osobny terminal, Ctrl+C kończy
```
SQL Server:
```bash
sqlcmd -S localhost -U sa -C -i sql/01_schema.sql
sqlcmd -S localhost -U sa -C -i sql/02_seed.sql
sqlcmd -S localhost -U sa -C -i sql/05_stored_procedure.sql
```
Wariant przejściowy (SQLite, wbudowany w macOS):
```bash
sqlite3 il_station.db < sql/sqlite/schema_seed.sql
```

Kod C# tworzysz sam poleceniami `dotnet new` z przewodnika (weekend startowy 5–6.12 oraz tydzień 1).
