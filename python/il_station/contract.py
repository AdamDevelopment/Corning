"""Kontrakt danych stanowiska IL (wersja szkoleniowa, reguła RULE_VERSION)."""
from decimal import Decimal

DELIMITER = ";"
HEADER = ("sample_id", "channel", "wavelength_nm", "p_ref_dbm",
          "p_meas_dbm", "unit", "timestamp_utc")
FIELD_COUNT = len(HEADER)

VALID_CHANNELS = range(1, 5)          # 1..4
VALID_WAVELENGTHS_NM = {1310, 1550}
UNIT = "dBm"                          # dokładnie tak, wielkość liter ma znaczenie
POWER_MIN_DBM = Decimal("-100")       # zakres fikcyjnego miernika
POWER_MAX_DBM = Decimal("30")

LIMIT_DB = Decimal("0.3000")          # limit szkoleniowy, nie limit produktu
IL_QUANT = Decimal("0.0001")          # pełna precyzja zapisu
DISPLAY_QUANT = Decimal("0.001")      # tylko do wyświetlania, ROUND_HALF_UP
RULE_VERSION = "IL-RULE-1"

# Kody powodów ERROR, w kolejności sprawdzania (pierwszy błąd wygrywa)
REASONS = (
    "FIELD_COUNT", "BAD_SAMPLE_ID", "BAD_CHANNEL", "BAD_WAVELENGTH", "BAD_UNIT",
    "NOT_FINITE", "BAD_NUMBER_FORMAT", "OUT_OF_RANGE", "BAD_TIMESTAMP", "NEGATIVE_IL",
)
