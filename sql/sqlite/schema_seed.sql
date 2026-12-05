-- WARIANT PRZEJŚCIOWY (SQLite): ten sam model i dane co 01_schema.sql + 02_seed.sql.
-- Uruchom: sqlite3 il_station.db < sql/sqlite/schema_seed.sql
-- Po odzyskaniu dostępu do SQL Server powtórz w T-SQL: S6 (sp_executesql), S7 (UPDLOCK/HOLDLOCK),
-- S8 (XACT_ABORT, TRY/CATCH, THROW, @@ROWCOUNT) oraz typy DECIMAL/DATETIME2/UNIQUEIDENTIFIER.
PRAGMA foreign_keys = ON;
DROP TABLE IF EXISTS measurement_run;
DROP TABLE IF EXISTS sample;
DROP TABLE IF EXISTS product_limit;
CREATE TABLE product_limit (
    product TEXT NOT NULL, wavelength_nm INTEGER NOT NULL, limit_db TEXT NOT NULL, rule_version TEXT NOT NULL,
    PRIMARY KEY (product, wavelength_nm));
CREATE TABLE sample (
    sample_id TEXT NOT NULL PRIMARY KEY, product TEXT NOT NULL,
    created_utc TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')));
CREATE TABLE measurement_run (
    run_id TEXT NOT NULL PRIMARY KEY,
    sample_id TEXT NOT NULL REFERENCES sample(sample_id),
    channel INTEGER NOT NULL, wavelength_nm INTEGER NOT NULL,
    p_ref_dbm TEXT, p_meas_dbm TEXT, il_db TEXT,        -- TEXT: dokładne wartości dziesiętne
    limit_db TEXT NOT NULL,
    verdict TEXT NOT NULL CHECK (verdict IN ('PASS','FAIL','ERROR')),
    reason TEXT, measured_at_utc TEXT,
    recorded_at_utc TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
    retest_of TEXT REFERENCES measurement_run(run_id),
    rule_version TEXT NOT NULL, sw_version TEXT NOT NULL, station_id TEXT NOT NULL,
    invalidated_utc TEXT, invalidated_reason TEXT,
    CHECK ((verdict = 'ERROR' AND il_db IS NULL AND reason IS NOT NULL)
        OR (verdict IN ('PASS','FAIL') AND il_db IS NOT NULL)));
CREATE INDEX IX_run_sample_recorded ON measurement_run (sample_id, recorded_at_utc DESC);
INSERT INTO product_limit (product, wavelength_nm, limit_db, rule_version) VALUES
    ('LC-SM-DEMO', 1310, '0.3000', 'IL-RULE-1'),
    ('LC-SM-DEMO', 1550, '0.3000', 'IL-RULE-1');

INSERT INTO sample (sample_id, product, created_utc) VALUES
    ('SN-000101', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000102', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000103', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000104', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000105', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000106', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000108', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000115', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000120', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    ('SN-000201', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    ('SN-000203', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    ('SN-000204', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    ('SN-000205', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    ('SN-000206', 'SIM-FAULT',  '2026-11-23T07:00:00');

INSERT INTO measurement_run
    (run_id, sample_id, channel, wavelength_nm, p_ref_dbm, p_meas_dbm, il_db, limit_db,
     verdict, reason, measured_at_utc, recorded_at_utc, retest_of, rule_version, sw_version, station_id)
VALUES
    ('A0000000-0000-0000-0000-000000000001', 'SN-000101', 1, 1310, '-3.2000', '-3.4500', '0.2500', '0.3000', 'PASS',  NULL, '2026-11-23T08:00:01.120', '2026-11-23T08:00:02.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000002', 'SN-000102', 1, 1310, '-3.2000', '-3.5000', '0.3000', '0.3000', 'PASS',  NULL, '2026-11-23T08:00:31.004', '2026-11-23T08:00:32.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000003', 'SN-000103', 1, 1310, '-3.2000', '-3.5004', '0.3004', '0.3000', 'FAIL',  NULL, '2026-11-23T08:01:02.410', '2026-11-23T08:01:03.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000004', 'SN-000104', 2, 1550, '-3.1000', '-3.3505', '0.2505', '0.3000', 'PASS',  NULL, '2026-11-23T08:01:40.000', '2026-11-23T08:01:41.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000005', 'SN-000105', 1, 1310, NULL,    NULL,    NULL,   '0.3000', 'ERROR', 'NOT_FINITE', NULL,      '2026-11-23T08:02:11.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000006', 'SN-000106', 1, 1310, NULL,    NULL,    NULL,   '0.3000', 'ERROR', 'BAD_UNIT',   NULL,      '2026-11-23T08:02:45.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000008', 'SN-000108', 2, 1550, '-3.0000', '-3.9000', '0.9000', '0.3000', 'FAIL',  NULL, '2026-11-23T08:03:50.900', '2026-11-23T08:03:51.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000015', 'SN-000115', 1, 1310, '-3.2000', '-3.4999', '0.2999', '0.3000', 'PASS',  NULL, '2026-11-23T08:07:50.000', '2026-11-23T08:07:51.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01');

-- Fizyczne retesty: nowe run_id, powiązanie przez retest_of
INSERT INTO measurement_run
    (run_id, sample_id, channel, wavelength_nm, p_ref_dbm, p_meas_dbm, il_db, limit_db,
     verdict, reason, measured_at_utc, recorded_at_utc, retest_of, rule_version, sw_version, station_id)
VALUES
    ('B0000000-0000-0000-0000-000000000003', 'SN-000103', 1, 1310, '-3.2000', '-3.4800', '0.2800', '0.3000', 'PASS', NULL, '2026-11-23T08:10:00.000', '2026-11-23T08:10:01.000', 'A0000000-0000-0000-0000-000000000003', 'IL-RULE-1', '0.1.0', 'ST01'),
    ('B0000000-0000-0000-0000-000000000005', 'SN-000105', 1, 1310, '-3.2000', '-3.4600', '0.2600', '0.3000', 'PASS', NULL, '2026-11-23T08:12:00.000', '2026-11-23T08:12:01.000', 'A0000000-0000-0000-0000-000000000005', 'IL-RULE-1', '0.1.0', 'ST01');
