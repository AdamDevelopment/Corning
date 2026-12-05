using IlStation.Core;

namespace IlStation.Core.Tests;

/// <summary>Test odbiorczy: wynik C# musi być identyczny z expected_results.csv (z prototypu w Pythonie).</summary>
public class AcceptanceTests
{
    [Fact]
    public void GoldenFileMatchesPythonExpectedResults()
    {
        string data = FindDataDir();
        var expected = File.ReadAllLines(Path.Combine(data, "expected_results.csv"));
        var actual = Evaluator.ProcessLines(File.ReadAllLines(Path.Combine(data, "readings.csv"))).ToArray();
        Assert.Equal(expected, actual);
    }

    private static string FindDataDir()
    {
        var dir = new DirectoryInfo(AppContext.BaseDirectory);
        while (dir is not null && !File.Exists(Path.Combine(dir.FullName, "data", "readings.csv")))
            dir = dir.Parent;
        return Path.Combine(dir?.FullName ?? throw new DirectoryNotFoundException("data/"), "data");
    }
}
