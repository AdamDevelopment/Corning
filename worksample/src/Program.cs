using WorkSample;

// Odtworzenie: python3 ../../sim/il_simulator.py --port 5025, potem dotnet run w worksample/src
using var meter = new LegacyMeter("127.0.0.1", 5025, timeoutMs: 1000);
var runner = new StationRunner(meter);
foreach (var sample in args.Length > 0 ? args : ["SN-000203", "SN-000101"])
{
    var r = runner.Measure(sample, 1, 1310);
    Console.WriteLine($"{r.SampleId}: {r.Verdict} IL={r.IlDb} {r.Reason}");
    Thread.Sleep(1500);
}
