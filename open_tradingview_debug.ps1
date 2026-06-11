function Open-OBSRecording {
    $obsPath = "C:\Program Files\obs-studio\bin\64bit\obs64.exe"
    $obsDir = "C:\Program Files\obs-studio\bin\64bit"

    Write-Host "Opening OBS Studio and starting recording..."

    if (-not (Test-Path $obsPath)) {
        Write-Host "Could not find OBS Studio at:"
        Write-Host $obsPath
        return
    }

    $existingObs = Get-Process -Name "obs64" -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1

    if ($existingObs) {
        Write-Host "OBS is already open. If it is not recording, click Start Recording in OBS."
        return
    }

    Start-Process -FilePath $obsPath -WorkingDirectory $obsDir -ArgumentList "--startrecording"
    Start-Sleep -Seconds 5
}

function Open-Ollama {
    Write-Host "Opening Ollama..."

    function Test-OllamaServer {
        $client = $null
        try {
            $client = [System.Net.Sockets.TcpClient]::new()
            $connect = $client.BeginConnect("127.0.0.1", 11434, $null, $null)
            if (-not $connect.AsyncWaitHandle.WaitOne(500)) { return $false }
            $client.EndConnect($connect)
            return $true
        }
        catch {
            return $false
        }
        finally {
            if ($client) { $client.Close() }
        }
    }

    if (Test-OllamaServer) {
        Write-Host "Ollama is already running on port 11434."
        return
    }

    $ollamaShortcutCandidates = @(
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Ollama.lnk",
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Ollama\Ollama.lnk",
        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\Ollama.lnk"
    )

    $ollamaShortcut = $ollamaShortcutCandidates |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($ollamaShortcut) {
        Write-Host "Starting Ollama from shortcut:"
        Write-Host $ollamaShortcut
        Start-Process -FilePath $ollamaShortcut

        for ($i = 0; $i -lt 20; $i++) {
            Start-Sleep -Milliseconds 500
            if (Test-OllamaServer) {
                Write-Host "Ollama server is ready on port 11434."
                return
            }
        }
    }

    $ollamaCandidates = @(
        "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe",
        "$env:LOCALAPPDATA\Programs\Ollama\ollama app.exe",
        "$env:LOCALAPPDATA\Ollama\ollama.exe",
        "$env:LOCALAPPDATA\Ollama\ollama app.exe",
        "$env:LOCALAPPDATA\Microsoft\WindowsApps\ollama.exe",
        "$env:PROGRAMFILES\Ollama\ollama.exe",
        "$env:PROGRAMFILES\Ollama\ollama app.exe",
        "${env:PROGRAMFILES(X86)}\Ollama\ollama.exe"
    )

    $ollamaPath = $ollamaCandidates |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if (-not $ollamaPath) {
        Write-Host "Could not find Ollama in common install locations or Start Menu shortcuts."
        Write-Host "If Ollama is installed somewhere else, send me that path and I will add it."
        return
    }

    Write-Host "Starting Ollama:"
    Write-Host $ollamaPath
    if ([System.IO.Path]::GetFileName($ollamaPath) -ieq "ollama.exe") {
        Start-Process -FilePath $ollamaPath -ArgumentList "serve" -WindowStyle Hidden
    }
    else {
        Start-Process -FilePath $ollamaPath
    }

    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-OllamaServer) {
            Write-Host "Ollama server is ready on port 11434."
            return
        }
    }

    Write-Host "Ollama was started, but port 11434 was not ready yet."
}

Open-OBSRecording
Open-Ollama

function Open-TradingViewDebug {
    Write-Host "Starting TradingView with remote debugging on port 9222..."

    $runningPath = Get-Process -Name "TradingView" -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and (Test-Path $_.Path) } |
        Select-Object -ExpandProperty Path -First 1

    $candidatePaths = @()
    if ($runningPath) {
        $candidatePaths += $runningPath
    }

    $latestWindowsAppPath = Get-ChildItem -Path "C:\Program Files\WindowsApps" -Directory -Filter "TradingView.Desktop_*" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        ForEach-Object { Join-Path $_.FullName "TradingView.exe" } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1

    if ($latestWindowsAppPath) {
        $candidatePaths += $latestWindowsAppPath
    }

    $candidatePaths += @(
        "C:\Program Files\WindowsApps\TradingView.Desktop_3.2.0.7916_x64__n534cwy3pjxzj\TradingView.exe",
        "C:\Program Files\WindowsApps\TradingView.Desktop_3.1.0.7818_x64__n534cwy3pjxzj\TradingView.exe",
        "$env:LOCALAPPDATA\Programs\TradingView\TradingView.exe",
        "$env:PROGRAMFILES\TradingView\TradingView.exe"
    )

    $tradingViewPath = $candidatePaths |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($tradingViewPath) {
        Write-Host "& `"$tradingViewPath`" --remote-debugging-port=9222"
        Start-Process -FilePath $tradingViewPath -ArgumentList "--remote-debugging-port=9222"
        Start-Sleep -Seconds 2
        Write-Host "TradingView command finished."
        Write-Host ""
        return
    }

    Write-Host "Could not find TradingView.exe. Trying Windows app launch fallback..."
    try {
        Start-Process "shell:AppsFolder\TradingView.Desktop_n534cwy3pjxzj!App"
        Write-Host "TradingView fallback launched, but remote debugging arguments could not be passed."
    }
    catch {
        Write-Host "Could not open TradingView automatically:"
        Write-Host $_.Exception.Message
    }
    Write-Host ""
}

Open-TradingViewDebug

function Open-ClaudeDesktop {
    Write-Host "Opening Claude desktop app..."

    $claudeExeCandidates = @(
        "$env:LOCALAPPDATA\Programs\Claude\Claude.exe",
        "$env:LOCALAPPDATA\Claude\Claude.exe",
        "$env:LOCALAPPDATA\AnthropicClaude\Claude.exe",
        "$env:PROGRAMFILES\Claude\Claude.exe",
        "${env:PROGRAMFILES(X86)}\Claude\Claude.exe"
    )

    foreach ($candidate in $claudeExeCandidates) {
        if (Test-Path $candidate) {
            Write-Host "Found Claude at: $candidate"
            Start-Process $candidate
            return
        }
    }

    try {
        Write-Host "Trying Claude app protocol: claude://"
        Start-Process "claude://"
        return
    }
    catch {
        Write-Host "Could not open Claude desktop app automatically."
        Write-Host "Open Claude manually once, then send me its shortcut path and I will add it here."
    }
}

function Open-ClaudePinnedChat {
    $chatName = "trading rulebook and risk managment"
    $shell = New-Object -ComObject WScript.Shell

    Write-Host "Waiting for Claude to become ready..."
    Start-Sleep -Seconds 6

    $activated = $false
    foreach ($windowTitle in @("Claude", "Claude Desktop")) {
        if ($shell.AppActivate($windowTitle)) {
            $activated = $true
            break
        }
    }

    if (-not $activated) {
        Write-Host "Could not focus Claude automatically."
        Write-Host "Claude may still be starting. Click this pinned chat manually:"
        Write-Host $chatName
        return
    }

    Write-Host "Opening existing pinned Claude chat:"
    Write-Host $chatName

    Add-Type @"
using System;
using System.Runtime.InteropServices;

public class Win32Clicker {
    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int X, int Y);

    [DllImport("user32.dll")]
    public static extern void mouse_event(uint dwFlags, uint dx, uint dy, uint dwData, UIntPtr dwExtraInfo);

    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

    public const uint MOUSEEVENTF_LEFTDOWN = 0x0002;
    public const uint MOUSEEVENTF_LEFTUP = 0x0004;
    public const uint KEYEVENTF_KEYUP = 0x0002;
    public const byte VK_CONTROL = 0x11;
    public const byte VK_RETURN = 0x0D;
    public const byte VK_V = 0x56;
}

public struct RECT {
    public int Left;
    public int Top;
    public int Right;
    public int Bottom;
}
"@

    $claudeWindow = Get-Process |
        Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -match "Claude" } |
        Select-Object -First 1

    if (-not $claudeWindow) {
        Write-Host "Could not find Claude window position."
        Write-Host "Click this pinned chat manually:"
        Write-Host $chatName
        return
    }

    $rect = New-Object RECT
    [Win32Clicker]::GetWindowRect($claudeWindow.MainWindowHandle, [ref]$rect) | Out-Null

    # This clicks the first pinned chat row in Claude's left sidebar.
    # It matches the layout shown in your screenshot.
    $clickX = $rect.Left + 105
    $clickY = $rect.Top + 266

    Start-Sleep -Milliseconds 700
    [Win32Clicker]::SetCursorPos($clickX, $clickY) | Out-Null
    Start-Sleep -Milliseconds 150
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 80
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTUP, 0, 0, 0, [UIntPtr]::Zero)

    Start-Sleep -Seconds 4
    Write-Host "Typing message into the existing chat..."

    # This clicks the message input box near the bottom of the Claude window.
    $shell.AppActivate($claudeWindow.MainWindowTitle) | Out-Null
    Start-Sleep -Milliseconds 500

    $messageX = $rect.Left + [Math]::Round(($rect.Right - $rect.Left) * 0.58)
    $messageY = $rect.Bottom - 88

    [Win32Clicker]::SetCursorPos($messageX, $messageY) | Out-Null
    Start-Sleep -Milliseconds 250
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 100
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTUP, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 350
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 100
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTUP, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 700

    Set-Clipboard -Value "redraw? if needed redraw now "
    Start-Sleep -Milliseconds 300
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_CONTROL, 0, 0, [UIntPtr]::Zero)
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_V, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 80
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_V, 0, [Win32Clicker]::KEYEVENTF_KEYUP, [UIntPtr]::Zero)
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_CONTROL, 0, [Win32Clicker]::KEYEVENTF_KEYUP, [UIntPtr]::Zero)

    Start-Sleep -Milliseconds 800
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_RETURN, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 80
    [Win32Clicker]::keybd_event([Win32Clicker]::VK_RETURN, 0, [Win32Clicker]::KEYEVENTF_KEYUP, [UIntPtr]::Zero)
}

function Open-TradingJournal {
    $journalLauncher = "C:\Users\cnjac\Documents\Codex\2026-05-16\files-mentioned-by-the-user-krishnas\KrishnasTradingJournalApp\launch-app.ps1"

    Write-Host "Opening Krishna Trading Journal App on Today's Summary..."
    Write-Host $journalLauncher

    if (Test-Path $journalLauncher) {
        $arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$journalLauncher`" -Tab tradingpage"
        Start-Process -FilePath "powershell.exe" -ArgumentList $arguments
    }
    else {
        Write-Host "Could not find Trading Journal launcher:"
        Write-Host $journalLauncher
    }
}

function Open-FundingPipsInZen {
    $zenPath = "C:\Program Files\Zen Browser\zen.exe"

    Write-Host "Opening or focusing Zen Browser..."

    $existingZen = Get-Process -Name "zen" -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1

    if (-not $existingZen) {
        if (Test-Path $zenPath) {
            Start-Process -FilePath $zenPath
        }
        else {
            Write-Host "Could not find Zen Browser at:"
            Write-Host $zenPath
            return
        }
    }
    else {
        Write-Host "Zen is already open. Focusing existing window."
    }

    Start-Sleep -Seconds 3

    if (-not ("Win32Clicker" -as [type])) {
        Add-Type @"
using System;
using System.Runtime.InteropServices;

public class Win32Clicker {
    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int X, int Y);

    [DllImport("user32.dll")]
    public static extern void mouse_event(uint dwFlags, uint dx, uint dy, uint dwData, UIntPtr dwExtraInfo);

    public const uint MOUSEEVENTF_LEFTDOWN = 0x0002;
    public const uint MOUSEEVENTF_LEFTUP = 0x0004;
}

public struct RECT {
    public int Left;
    public int Top;
    public int Right;
    public int Bottom;
}
"@
    }

    $shell = New-Object -ComObject WScript.Shell
    $zenWindow = $null

    for ($i = 0; $i -lt 16; $i++) {
        $zenWindow = Get-Process -Name "zen" -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowHandle -ne 0 } |
            Select-Object -First 1

        if ($zenWindow) {
            $shell.AppActivate($zenWindow.MainWindowTitle) | Out-Null
            break
        }

        Start-Sleep -Milliseconds 500
    }

    if (-not $zenWindow) {
        Write-Host "Could not find Zen window position."
        Write-Host "Open FundingPips from Essential #8 manually."
        return
    }

    Start-Sleep -Seconds 2
    $rect = New-Object RECT
    [Win32Clicker]::GetWindowRect($zenWindow.MainWindowHandle, [ref]$rect) | Out-Null

    # Clicks the 8th top Essential option in Zen.
    # Screenshot layout: 3 columns; row 3, column 2 is FundingPips.
    $clickX = $rect.Left + 100
    $clickY = $rect.Top + 220

    Write-Host "Clicking Zen top Essential #8 for FundingPips..."
    [Win32Clicker]::SetCursorPos($clickX, $clickY) | Out-Null
    Start-Sleep -Milliseconds 250
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 120
    [Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTUP, 0, 0, 0, [UIntPtr]::Zero)
}

Start-Sleep -Seconds 2
Open-ClaudeDesktop
Open-ClaudePinnedChat
Start-Sleep -Seconds 1
Open-TradingJournal
Start-Sleep -Seconds 1
Open-FundingPipsInZen

Write-Host ""
Write-Host "Claude desktop opened. Tried to click existing pinned chat named:"
Write-Host "trading rulebook and risk managment"
Write-Host "Typed message:"
Write-Host "redraw? if needed redraw now "
Write-Host "Sent message to Claude."
Write-Host "Opened Krishna Trading Journal App on Today's Summary."
Write-Host "Opened or focused Zen and clicked FundingPips top Essential #8."
