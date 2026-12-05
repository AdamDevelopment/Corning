-- Dane startowe z oczekiwanymi wynikami ćwiczeń (identyczne w wariancie SQLite)
USE IlStation;
GO
INSERT dbo.product_limit (product, wavelength_nm, limit_db, rule_version) VALUES
    ('LC-SM-DEMO', 1310, 0.3000, 'IL-RULE-1'),
    ('LC-SM-DEMO', 1550, 0.3000, 'IL-RULE-1');

INSERT dbo.sample (sample_id, product, created_utc) VALUES
    (N'SN-000101', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000102', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000103', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000104', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000105', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000106', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000108', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000115', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000120', 'LC-SM-DEMO', '2026-11-23T07:00:00'),
    (N'SN-000201', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    (N'SN-000203', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    (N'SN-000204', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    (N'SN-000205', 'SIM-FAULT',  '2026-11-23T07:00:00'),
    (N'SN-000206', 'SIM-FAULT',  '2026-11-23T07:00:00');

INSERT dbo.measurement_run
    (run_id, sample_id, channel, wavelength_nm, p_ref_dbm, p_meas_dbm, il_db, limit_db,
     verdict, reason, measured_at_utc, recorded_at_utc, retest_of, rule_version, sw_version, station_id)
VALUES
    ('A0000000-0000-0000-0000-000000000001', N'SN-000101', 1, 1310, -3.2000, -3.4500, 0.2500, 0.3000, 'PASS',  NULL, '2026-11-23T08:00:01.120', '2026-11-23T08:00:02.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000002', N'SN-000102', 1, 1310, -3.2000, -3.5000, 0.3000, 0.3000, 'PASS',  NULL, '2026-11-23T08:00:31.004', '2026-11-23T08:00:32.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000003', N'SN-000103', 1, 1310, -3.2000, -3.5004, 0.3004, 0.3000, 'FAIL',  NULL, '2026-11-23T08:01:02.410', '2026-11-23T08:01:03.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000004', N'SN-000104', 2, 1550, -3.1000, -3.3505, 0.2505, 0.3000, 'PASS',  NULL, '2026-11-23T08:01:40.000', '2026-11-23T08:01:41.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000005', N'SN-000105', 1, 1310, NULL,    NULL,    NULL,   0.3000, 'ERROR', 'NOT_FINITE', NULL,      '2026-11-23T08:02:11.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000006', N'SN-000106', 1, 1310, NULL,    NULL,    NULL,   0.3000, 'ERROR', 'BAD_UNIT',   NULL,      '2026-11-23T08:02:45.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000008', N'SN-000108', 2, 1550, -3.0000, -3.9000, 0.9000, 0.3000, 'FAIL',  NULL, '2026-11-23T08:03:50.900', '2026-11-23T08:03:51.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01'),
    ('A0000000-0000-0000-0000-000000000015', N'SN-000115', 1, 1310, -3.2000, -3.4999, 0.2999, 0.3000, 'PASS',  NULL, '2026-11-23T08:07:50.000', '2026-11-23T08:07:51.000', NULL, 'IL-RULE-1', '0.1.0', 'ST01');

-- Fizyczne retesty: nowe run_id, powiązanie przez retest_of
INSERT dbo.measurement_run
    (run_id, sample_id, channel, wavelength_nm, p_ref_dbm, p_meas_dbm, il_db, limit_db,
     verdict, reason, measured_at_utc, recorded_at_utc, retest_of, rule_version, sw_version, station_id)
VALUES
    ('B0000000-0000-0000-0000-000000000003', N'SN-000103', 1, 1310, -3.2000, -3.4800, 0.2800, 0.3000, 'PASS', NULL, '2026-11-23T08:10:00.000', '2026-11-23T08:10:01.000', 'A0000000-0000-0000-0000-000000000003', 'IL-RULE-1', '0.1.0', 'ST01'),
    ('B0000000-0000-0000-0000-000000000005', N'SN-000105', 1, 1310, -3.2000, -3.4600, 0.2600, 0.3000, 'PASS', NULL, '2026-11-23T08:12:00.000', '2026-11-23T08:12:01.000', 'A0000000-0000-0000-0000-000000000005', 'IL-RULE-1', '0.1.0', 'ST01');
GO
SELECT COUNT(*) AS runs FROM dbo.measurement_run;   -- oczekiwane: 10
GO
