-- Idempotentny zapis jednego wyniku (zgodny z SqlResultRepository.cs).
-- Działa zarówno na SQL Server 2019, jak i 2022+ (porównanie NULL-safe bez wymogu compat level 160).
-- Uruchom 3 razy:
--   1) INSERTED
--   2) DUPLICATE_SAME
--   3) po zmianie @il_db na 0.2600 (albo @reason przy ERROR) -> CONFLICT
-- UWAGA: sample_id musi istnieć w dbo.sample (klucz obcy FK_run_sample).
USE IlStation;
GO
DECLARE @run_id          UNIQUEIDENTIFIER = 'C0000000-0000-0000-0000-000000000001',
        @sample_id       NVARCHAR(20)     = N'SN-000201',
        @channel         TINYINT          = 1,
        @wavelength_nm   SMALLINT         = 1310,
        @p_ref_dbm       DECIMAL(9,4)     = -3.2000,
        @p_meas_dbm      DECIMAL(9,4)     = -3.4200,
        @il_db           DECIMAL(9,4)     = 0.2200,
        @limit_db        DECIMAL(9,4)     = 0.3000,
        @verdict         VARCHAR(5)       = 'PASS',
        @reason          VARCHAR(30)      = NULL,
        @measured_at_utc DATETIME2(3)     = '2026-11-23T09:00:00.000',
        @retest_of       UNIQUEIDENTIFIER = NULL,
        @rule_version    VARCHAR(20)      = 'IL-RULE-1',
        @sw_version      VARCHAR(20)      = '0.1.0',
        @station_id      VARCHAR(10)      = 'ST01';

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @outcome VARCHAR(20);

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.measurement_run WITH (UPDLOCK, HOLDLOCK) WHERE run_id = @run_id)
    BEGIN
        -- Porównanie WSZYSTKICH kolumn merytorycznych (w tym kolumn NULL-owalnych: p_ref, p_meas, il_db, reason, retest_of).
        -- Na SQL Server 2022+ (compat >= 160) można zapisać krócej: col IS NOT DISTINCT FROM @col.
        SET @outcome = CASE WHEN EXISTS (
                SELECT 1
                FROM dbo.measurement_run
                WHERE run_id = @run_id
                  AND sample_id     = @sample_id
                  AND channel       = @channel
                  AND wavelength_nm = @wavelength_nm
                  AND limit_db      = @limit_db
                  AND verdict       = @verdict
                  AND rule_version  = @rule_version
                  AND sw_version    = @sw_version
                  AND station_id    = @station_id
                  AND (p_ref_dbm  = @p_ref_dbm  OR (p_ref_dbm  IS NULL AND @p_ref_dbm  IS NULL))
                  AND (p_meas_dbm = @p_meas_dbm OR (p_meas_dbm IS NULL AND @p_meas_dbm IS NULL))
                  AND (il_db      = @il_db      OR (il_db      IS NULL AND @il_db      IS NULL))
                  AND (reason     = @reason     OR (reason     IS NULL AND @reason     IS NULL))
                  AND (retest_of  = @retest_of  OR (retest_of  IS NULL AND @retest_of  IS NULL))
            )
            THEN 'DUPLICATE_SAME'
            ELSE 'CONFLICT'
        END;
    END
    ELSE
    BEGIN
        INSERT dbo.measurement_run
            (run_id, sample_id, channel, wavelength_nm, p_ref_dbm, p_meas_dbm, il_db, limit_db,
             verdict, reason, measured_at_utc, retest_of, rule_version, sw_version, station_id)
        VALUES
            (@run_id, @sample_id, @channel, @wavelength_nm, @p_ref_dbm, @p_meas_dbm, @il_db, @limit_db,
             @verdict, @reason, @measured_at_utc, @retest_of, @rule_version, @sw_version, @station_id);
        SET @outcome = 'INSERTED';
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT @outcome AS outcome,
       (SELECT COUNT(*) FROM dbo.measurement_run WHERE run_id = @run_id) AS rows_for_run_id;
GO
