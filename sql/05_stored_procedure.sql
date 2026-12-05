-- Procedura składowana (Stored Procedure) dla idempotentnego zapisu pomiaru.
-- W zakładach produkcyjnych aplikacje stanowiskowe często wywołują procedurę zamiast bezpośredniego INSERT.
-- Uruchom: sqlcmd -S localhost -U sa -C -i sql/05_stored_procedure.sql
USE IlStation;
GO
CREATE OR ALTER PROCEDURE dbo.usp_SaveMeasurementRun
    @run_id          UNIQUEIDENTIFIER,
    @sample_id       NVARCHAR(20),
    @channel         TINYINT,
    @wavelength_nm   SMALLINT,
    @p_ref_dbm       DECIMAL(9,4),
    @p_meas_dbm      DECIMAL(9,4),
    @il_db           DECIMAL(9,4),
    @limit_db        DECIMAL(9,4),
    @verdict         VARCHAR(5),
    @reason          VARCHAR(30),
    @measured_at_utc DATETIME2(3),
    @retest_of       UNIQUEIDENTIFIER,
    @rule_version    VARCHAR(20),
    @sw_version      VARCHAR(20),
    @station_id      VARCHAR(10),
    @outcome         VARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.measurement_run WITH (UPDLOCK, HOLDLOCK) WHERE run_id = @run_id)
        BEGIN
            SET @outcome = CASE WHEN EXISTS (
                    SELECT 1
                    FROM dbo.measurement_run
                    WHERE run_id        = @run_id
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
END;
GO
