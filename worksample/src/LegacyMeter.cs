// LegacyMeter.cs - klient przyrządu z "istniejącego projektu" (fikcyjny, do próbki pracy).
using System.Net.Sockets;
using System.Text;

namespace WorkSample;

public sealed class LegacyMeter : IDisposable
{
    private readonly TcpClient _tcp;
    private readonly NetworkStream _stream;
    private readonly StringBuilder _pending = new();

    public LegacyMeter(string host, int port, int timeoutMs)
    {
        _tcp = new TcpClient(host, port);
        _stream = _tcp.GetStream();
        _stream.ReadTimeout = timeoutMs;
    }

    public string Query(string command)
    {
        byte[] cmd = Encoding.ASCII.GetBytes(command + "\n");
        _stream.Write(cmd);
        var buf = new byte[1024];
        while (true)
        {
            string text = _pending.ToString();
            int nl = text.IndexOf('\n');
            if (nl >= 0)
            {
                _pending.Remove(0, nl + 1);
                return text[..nl].TrimEnd('\r');
            }
            int n;
            try
            {
                n = _stream.Read(buf);
            }
            catch (IOException e)
            {
                throw new TimeoutException($"No response to '{command}'", e);
            }
            if (n == 0) throw new IOException("Connection closed");
            _pending.Append(Encoding.ASCII.GetString(buf, 0, n));
        }
    }

    public void Dispose() => _tcp.Dispose();
}
