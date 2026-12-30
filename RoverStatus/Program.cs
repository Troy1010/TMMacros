using System.Diagnostics;
using System.Net.WebSockets;
using System.Text;
using System.Text.Json;

namespace RoverStatus;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new StatusForm());
    }
}

internal sealed class StatusForm : Form
{
    private readonly Label _status = new()
    {
        AutoSize = false,
        Dock = DockStyle.Fill,
        Font = new Font("Segoe UI", 18, FontStyle.Bold),
        Text = "Checking Rover…",
        TextAlign = ContentAlignment.MiddleCenter
    };

    private readonly Label _details = new()
    {
        AutoSize = false,
        Dock = DockStyle.Fill,
        Font = new Font("Segoe UI", 10),
        Text = "Opening your Rover status page.",
        TextAlign = ContentAlignment.MiddleCenter
    };

    private readonly Button _checkAgain = new()
    {
        AutoSize = true,
        Anchor = AnchorStyles.None,
        Text = "Check again"
    };

    public StatusForm()
    {
        Text = "Daily Status — Rover";
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(440, 210);
        MinimumSize = new Size(440, 210);

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 3,
            Padding = new Padding(18)
        };
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 50));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 35));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 15));
        layout.Controls.Add(_status, 0, 0);
        layout.Controls.Add(_details, 0, 1);
        layout.Controls.Add(_checkAgain, 0, 2);
        Controls.Add(layout);

        _checkAgain.Click += async (_, _) => await CheckRoverAsync();
        Shown += async (_, _) => await CheckRoverAsync();
    }

    private async Task CheckRoverAsync()
    {
        _checkAgain.Enabled = false;
        _status.Text = "Checking Rover…";
        _status.ForeColor = SystemColors.ControlText;
        _details.Text = "Reading the unread notification count.";

        try
        {
            var result = await RoverClient.ReadUnreadNotificationCountAsync();
            if (result is null)
            {
                _status.Text = "Can't read Rover status";
                _details.Text = "Sign in to Rover in the opened Chrome app, then choose Check again.";
                return;
            }

            var hasNotifications = result.Value > 0;
            _status.Text = hasNotifications ? "YES — new Rover notifications" : "NO — no new Rover notifications";
            _status.ForeColor = hasNotifications ? Color.DarkOrange : Color.ForestGreen;
            _details.Text = $"Rover reports {result.Value} unread notification{(result.Value == 1 ? "" : "s")}.";
        }
        catch (Exception ex)
        {
            _status.Text = "Rover check failed";
            _details.Text = ex.Message;
            _status.ForeColor = Color.Firebrick;
        }
        finally
        {
            _checkAgain.Enabled = true;
        }
    }
}

internal static class RoverClient
{
    private const int DebuggingPort = 9237;
    private static readonly HttpClient Http = new() { Timeout = TimeSpan.FromSeconds(2) };

    public static async Task<int?> ReadUnreadNotificationCountAsync()
    {
        var versionUrl = $"http://127.0.0.1:{DebuggingPort}/json/version";
        if (!await IsChromeDebuggingAvailableAsync(versionUrl))
            LaunchRoverChrome();

        var target = await WaitForRoverTargetAsync();
        if (target is null)
            return null;

        using var socket = new ClientWebSocket();
        await socket.ConnectAsync(new Uri(target), CancellationToken.None);

        const string expression = """
            (() => {
              const label = [...document.querySelectorAll('button,[role="button"]')]
                .map(element => element.getAttribute('aria-label') || element.innerText || '')
                .find(value => value.includes('Notifications Center'));
              if (!label) return null;
              const match = label.match(/(\d+)\s+unread notifications?/i);
              return match ? Number(match[1]) : null;
            })()
            """;

        var command = JsonSerializer.Serialize(new
        {
            id = 1,
            method = "Runtime.evaluate",
            @params = new { expression, returnByValue = true, awaitPromise = true }
        });
        await SendAsync(socket, command);

        using var response = await ReceiveResponseAsync(socket, 1, TimeSpan.FromSeconds(10));
        if (response is null)
            return null;

        if (!response.RootElement.GetProperty("result").GetProperty("result")
            .TryGetProperty("value", out var value))
            return null;
        return value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out var count)
            ? count
            : null;
    }

    private static async Task<bool> IsChromeDebuggingAvailableAsync(string versionUrl)
    {
        try
        {
            using var response = await Http.GetAsync(versionUrl);
            return response.IsSuccessStatusCode;
        }
        catch (HttpRequestException)
        {
            return false;
        }
        catch (TaskCanceledException)
        {
            return false;
        }
    }

    private static void LaunchRoverChrome()
    {
        var chromePath = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
            "Google", "Chrome", "Application", "chrome.exe");
        if (!File.Exists(chromePath))
            throw new FileNotFoundException("Google Chrome was not found.", chromePath);

        var profilePath = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "TMMacros", "RoverStatus", "ChromeProfile");
        Directory.CreateDirectory(profilePath);

        var start = new ProcessStartInfo(chromePath)
        {
            UseShellExecute = false,
            WorkingDirectory = Path.GetDirectoryName(chromePath)!
        };
        start.ArgumentList.Add($"--remote-debugging-port={DebuggingPort}");
        start.ArgumentList.Add($"--user-data-dir={profilePath}");
        start.ArgumentList.Add("--app=https://www.rover.com/");
        Process.Start(start);
    }

    private static async Task<string?> WaitForRoverTargetAsync()
    {
        var targetsUrl = $"http://127.0.0.1:{DebuggingPort}/json/list";
        var until = DateTime.UtcNow.AddSeconds(35);
        while (DateTime.UtcNow < until)
        {
            try
            {
                using var response = await Http.GetAsync(targetsUrl);
                response.EnsureSuccessStatusCode();
                await using var stream = await response.Content.ReadAsStreamAsync();
                using var json = await JsonDocument.ParseAsync(stream);

                foreach (var target in json.RootElement.EnumerateArray())
                {
                    var url = target.GetProperty("url").GetString() ?? "";
                    if (url.StartsWith("https://www.rover.com", StringComparison.OrdinalIgnoreCase)
                        && target.TryGetProperty("webSocketDebuggerUrl", out var socketUrl))
                    {
                        return socketUrl.GetString();
                    }
                }
            }
            catch (HttpRequestException)
            {
                // Chrome may still be starting up.
            }
            catch (TaskCanceledException)
            {
                // Chrome may still be starting up.
            }

            await Task.Delay(300);
        }

        return null;
    }

    private static async Task SendAsync(ClientWebSocket socket, string message)
    {
        var bytes = Encoding.UTF8.GetBytes(message);
        await socket.SendAsync(bytes, WebSocketMessageType.Text, true, CancellationToken.None);
    }

    private static async Task<JsonDocument?> ReceiveResponseAsync(
        ClientWebSocket socket,
        int expectedId,
        TimeSpan timeout)
    {
        using var timeoutSource = new CancellationTokenSource(timeout);
        var buffer = new byte[8192];
        using var message = new MemoryStream();

        while (true)
        {
            var result = await socket.ReceiveAsync(buffer, timeoutSource.Token);
            if (result.MessageType == WebSocketMessageType.Close)
                return null;

            message.Write(buffer, 0, result.Count);
            if (!result.EndOfMessage)
                continue;

            using var json = JsonDocument.Parse(message.ToArray());
            message.SetLength(0);
            if (!json.RootElement.TryGetProperty("id", out var id)
                || id.GetInt32() != expectedId)
                continue;

            return JsonDocument.Parse(json.RootElement.GetRawText());
        }
    }
}
