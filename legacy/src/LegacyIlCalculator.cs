// LegacyIlCalculator.cs - fragment "odziedziczonego" kodu (fikcyjny, do ćwiczenia).
// Zgłoszenie BUG-DEMO-42: patrz README w tym katalogu. NIE poprawiaj, zanim nie napiszesz testu,
// który odtwarza problem.
namespace Legacy;

public class LegacyIlCalculator
{
    public const double LimitDb = 0.3;

    /// <param name="response">Rekord z przyrządu, np. "SN-000103;1;1310;-3.2000;-3.5004;dBm;2026-11-23T08:01:02.410Z"</param>
    public string Judge(string response, double pRefDbm)
    {
        double pMeas;
        try
        {
            pMeas = double.Parse(response.Split(';')[4]);
        }
        catch
        {
            pMeas = 0;
        }
        double il = Math.Round(pRefDbm - pMeas, 3);
        return il > LimitDb ? "FAIL" : "PASS";
    }
}
