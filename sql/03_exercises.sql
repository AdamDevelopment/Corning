-- Ćwiczenia S1-S9 (T-SQL). Najpierw: 01_schema.sql, 02_seed.sql. Odpowiedzi S1-S5 dotyczą stanu zaraz po seedzie.
-- Oczekiwane wyniki są w przewodniku; rozwiązania w kluczu (03_exercises_solutions.sql).
USE IlStation;
GO
-- [S1] Historia próbki SN-000103 od najstarszego pomiaru (run_id, verdict, il_db, measured_at_utc, retest_of).

-- [S2] JOIN measurement_run + sample + product_limit; zwróć wiersze, w których werdykt NIE zgadza się z limitem.

-- [S3] Ostatni wynik każdej próbki (ROW_NUMBER), potem tylko próbki z ostatnim wynikiem innym niż PASS.

-- [S4] Próbki produktu LC-SM-DEMO bez żadnego pomiaru: raz przez NOT EXISTS, raz przez LEFT JOIN.

-- [S5] Jednym zapytaniem (z wykluczeniem unieważnionych: invalidated_utc IS NULL):
--      PASS/wszystkie próby, FPY (pierwsza próba PASS/testowane próbki), ostatnia PASS/testowane.

-- [S6] Przez sys.sp_executesql z parametrami: dodaj próbkę SN-000130 i jej pomiar (Pref -3.2000, Pmeas -3.4400).

-- [S7] Uruchom 04_idempotent_insert.sql dwa razy, potem ze zmienionym @il_db. Zapisz trzy wyniki i COUNT(*) dla run_id.

-- [S8] W transakcji z XACT_ABORT i TRY/CATCH unieważnij pomiar run_id A0000000-0000-0000-0000-000000000004
--      (invalidated_utc, invalidated_reason). Gdy @@ROWCOUNT <> 1: THROW i ROLLBACK. Uruchom dwa razy.

-- [S9] Self-JOIN po retest_of: pomiar pierwotny i jego retest w jednym wierszu.

-- [S10] Procedura składowana dbo.usp_SaveMeasurementRun (z pliku 05_stored_procedure.sql):
--       wywołaj z parametrem @outcome OUTPUT dla tego samego @run_id 2x, potem ze zmienionym @reason/@il_db.
