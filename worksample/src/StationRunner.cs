// StationRunner.cs - sekwencja pomiaru z "istniejącego projektu" (fikcyjny).
using System.Globalization;

namespace WorkSample;

public sealed record RunResult(string SampleId, string Verdict, decimal? IlDb, string? Reason);

public sealed class StationRunner(LegacyMeter meter)
{
    public const decimal LimitDb = 0.3000m;

    public RunResult Measure(string sampleId, int channel, int wavelengthNm)
    {
        string line;
        try
        {
            line = meter.Query($"MEAS:IL? {sampleId},{channel},{wavelengthNm}");
        }
        catch (TimeoutException)
        {
            return new RunResult(sampleId, "ERROR", null, "TIMEOUT");
        }
        string[] f = line.Split(';');
        decimal pRef = decimal.Parse(f[3], CultureInfo.InvariantCulture);
        decimal pMeas = decimal.Parse(f[4], CultureInfo.InvariantCulture);
        decimal il = pRef - pMeas;
        return new RunResult(sampleId, il <= LimitDb ? "PASS" : "FAIL", il, null);
    }
}
