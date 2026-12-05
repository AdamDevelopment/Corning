# Próbka pracy (90 min): REQ-031 i zgłoszenie BUG-DEMO-57 (fikcyjne)

## REQ-031 (fragment specyfikacji)
"Jeżeli przyrząd nie odpowie w ustalonym czasie, wynik próbki to ERROR z powodem TIMEOUT.
Kolejne pomiary nie mogą wykorzystać odpowiedzi należącej do innej próbki. Każdy zapisany
wynik musi dotyczyć próbki, kanału i długości fali, o które pytało stanowisko."

## BUG-DEMO-57
**Title:** Occasional PASS with IL of the previous sample after instrument timeout (ST01, SW 0.3.2)
**Steps:** 1) Measure SN-000203 (instrument answers after ~2 s). 2) Measure SN-000101.
**Expected:** SN-000203 = ERROR TIMEOUT; SN-000101 = PASS, IL 0.2500 dB.
**Actual:** SN-000101 = PASS, IL 0.2300 dB (wartość należąca do SN-000203).
**Frequency:** ok. 1 na kilkaset testów, po wolnych odpowiedziach przyrządu.
