using IlStation.Core;

namespace IlStation.Core.Tests;

/// <summary>Wymaga uruchomionego symulatora: python3 sim/il_simulator.py --port 5025.
/// Bez symulatora testy kończą się wynikiem ERROR(CONNECTION_FAILED) i nie przechodzą.</summary>
[Trait("Category", "Integration")]
public class SimulatorIntegrationTests
{
    private static TcpInstrumentClient Client() => new("127.0.0.1", 5025, TimeSpan.FromSeconds(1));

    private static Task<MeasurementRecord> Measure(IInstrumentClient c, string sample) =>
        Station.MeasureAsync(c, sample, 1, 1310, "ST01", null, CancellationToken.None);

    [Fact]
    public async Task ValidBoundaryAndSplitResponse()
    {
        await using var c = Client();
        Assert.Equal(Verdict.Pass, (await Measure(c, "SN-000101")).Verdict);
        var fail = await Measure(c, "SN-000103");
        Assert.Equal((Verdict.Fail, 0.3004m), (fail.Verdict, fail.IlDb!.Value));
        Assert.Equal(Verdict.Pass, (await Measure(c, "SN-000201")).Verdict);
    }

    [Fact]
    public async Task LateResponseDoesNotLeakIntoNextMeasurement()
    {
        await using var c = Client();
        Assert.Equal("TIMEOUT", (await Measure(c, "SN-000203")).Reason);
        await Task.Delay(1500);
        var next = await Measure(c, "SN-000101");
        Assert.Equal(Verdict.Pass, next.Verdict);
        Assert.Equal(0.2500m, next.IlDb);
    }

    [Theory]
    [InlineData("SN-000105", "NOT_FINITE")]
    [InlineData("SN-000204", "DISCONNECTED")]
    [InlineData("SN-000205", "DISCONNECTED")]
    [InlineData("SN-000206", "FRAME_TOO_LONG")]
    [InlineData("SN-999999", "INSTRUMENT_ERROR")]
    public async Task FaultsGiveError(string sample, string reason)
    {
        await using var c = Client();
        var r = await Measure(c, sample);
        Assert.Equal((Verdict.Error, reason), (r.Verdict, r.Reason));
        Assert.Null(r.IlDb);
    }
}
