-- Stanowisko IL: schemat szkoleniowy (SQL Server 2022, T-SQL)
-- Uruchom: sqlcmd -S localhost -U sa -C -i sql/01_schema.sql
-- UWAGA: skrypt usuwa i tworzy tabele od nowa w bazie IlStation.
IF DB_ID(N'IlStation') IS NULL
    CREATE DATABASE IlStation;
GO
USE IlStation;
GO
DROP TABLE IF EXISTS dbo.measurement_run;
DROP TABLE IF EXISTS dbo.sample;
DROP TABLE IF EXISTS dbo.product_limit;
GO
CREATE TABLE dbo.product_limit (
    product        VARCHAR(20)   NOT NULL,
    wavelength_nm  SMALLINT      NOT NULL,
    limit_db       DECIMAL(9,4)  NOT NULL,
    rule_version   VARCHAR(20)   NOT NULL,
    CONSTRAINT PK_product_limit PRIMARY KEY (product, wavelength_nm)
);

CREATE TABLE dbo.sample (
    sample_id    NVARCHAR(20)  NOT NULL CONSTRAINT PK_sample PRIMARY KEY,
    product      VARCHAR(20)   NOT NULL,
    created_utc  DATETIME2(3)  NOT NULL CONSTRAINT DF_sample_created DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.measurement_run (
    run_id              UNIQUEIDENTIFIER NOT NULL CONSTRAINT PK_measurement_run PRIMARY KEY,
    sample_id           NVARCHAR(20)     NOT NULL CONSTRAINT FK_run_sample REFERENCES dbo.sample(sample_id),
    channel             TINYINT          NOT NULL,
    wavelength_nm       SMALLINT         NOT NULL,
    p_ref_dbm           DECIMAL(9,4)     NULL,
    p_meas_dbm          DECIMAL(9,4)     NULL,
    il_db               DECIMAL(9,4)     NULL,
    limit_db            DECIMAL(9,4)     NOT NULL,
    verdict             VARCHAR(5)       NOT NULL,
    reason              VARCHAR(30)      NULL,
    measured_at_utc     DATETIME2(3)     NULL,
    recorded_at_utc     DATETIME2(3)     NOT NULL CONSTRAINT DF_run_recorded DEFAULT SYSUTCDATETIME(),
    retest_of           UNIQUEIDENTIFIER NULL CONSTRAINT FK_run_retest REFERENCES dbo.measurement_run(run_id),
    rule_version        VARCHAR(20)      NOT NULL,
    sw_version          VARCHAR(20)      NOT NULL,
    station_id          VARCHAR(10)      NOT NULL,
    invalidated_utc     DATETIME2(3)     NULL,
    invalidated_reason  NVARCHAR(200)    NULL,
    CONSTRAINT CK_run_verdict CHECK (verdict IN ('PASS', 'FAIL', 'ERROR')),
    -- ERROR nie ma wartości IL; PASS/FAIL muszą ją mieć
    CONSTRAINT CK_run_il_vs_verdict CHECK (
        (verdict = 'ERROR' AND il_db IS NULL AND reason IS NOT NULL)
        OR (verdict IN ('PASS', 'FAIL') AND il_db IS NOT NULL)),
    CONSTRAINT CK_run_invalidation CHECK (
        (invalidated_utc IS NULL AND invalidated_reason IS NULL)
        OR (invalidated_utc IS NOT NULL AND invalidated_reason IS NOT NULL))
);

CREATE INDEX IX_run_sample_recorded
    ON dbo.measurement_run (sample_id, recorded_at_utc DESC)
    INCLUDE (verdict, il_db);
GO
