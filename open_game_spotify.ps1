$gamePath = "C:\Games\Assassin's Creed 3 - Remastered\ACIII.exe"
$gameDir = "C:\Games\Assassin's Creed 3 - Remastered"

Write-Host "Opening Spotify..."
try {
    Start-Process "spotify:"
}
catch {
    Write-Host "Could not open Spotify using spotify: protocol."
    Write-Host "Open Spotify manually once, then try again."
    exit 1
}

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

    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    public const uint MOUSEEVENTF_LEFTDOWN = 0x0002;
    public const uint MOUSEEVENTF_LEFTUP = 0x0004;
    public const uint KEYEVENTF_KEYUP = 0x0002;
    public const uint SWP_SHOWWINDOW = 0x0040;
    public const int SW_RESTORE = 9;
    public const byte VK_SPACE = 0x20;
}

public struct RECT {
    public int Left;
    public int Top;
    public int Right;
    public int Bottom;
}
"@

Add-Type -AssemblyName System.Windows.Forms

function Move-WindowToScreen {
    param(
        [IntPtr]$Handle,
        [System.Windows.Forms.Screen]$Screen,
        [int]$Width = 1100,
        [int]$Height = 760
    )

    if ($Handle -eq [IntPtr]::Zero -or -not $Screen) {
        return
    }

    $bounds = $Screen.WorkingArea
    $targetWidth = [Math]::Min($Width, [Math]::Max(640, $bounds.Width - 80))
    $targetHeight = [Math]::Min($Height, [Math]::Max(480, $bounds.Height - 80))
    $x = $bounds.Left + 40
    $y = $bounds.Top + 40

    [Win32Clicker]::ShowWindow($Handle, [Win32Clicker]::SW_RESTORE) | Out-Null
    Start-Sleep -Milliseconds 300
    [Win32Clicker]::SetWindowPos($Handle, [IntPtr]::Zero, $x, $y, $targetWidth, $targetHeight, [Win32Clicker]::SWP_SHOWWINDOW) | Out-Null
}

$shell = New-Object -ComObject WScript.Shell
$spotifyWindow = $null

Write-Host "Waiting for Spotify window..."
for ($i = 0; $i -lt 24; $i++) {
    $spotifyWindow = Get-Process |
        Where-Object { $_.MainWindowHandle -ne 0 -and ($_.ProcessName -match "Spotify" -or $_.MainWindowTitle -match "Spotify") } |
        Select-Object -First 1

    if ($spotifyWindow) {
        $shell.AppActivate($spotifyWindow.MainWindowTitle) | Out-Null
        break
    }

    Start-Sleep -Milliseconds 500
}

if (-not $spotifyWindow) {
    Write-Host "Could not find Spotify window."
    Write-Host "Open Spotify manually and select Cigarettes After Sex."
    exit 1
}

Start-Sleep -Seconds 3

$screens = [System.Windows.Forms.Screen]::AllScreens
$secondaryScreen = $screens | Where-Object { -not $_.Primary } | Select-Object -First 1

if ($secondaryScreen) {
    Write-Host "Moving Spotify to the other display..."
    Move-WindowToScreen -Handle $spotifyWindow.MainWindowHandle -Screen $secondaryScreen
    Start-Sleep -Seconds 1
    $shell.AppActivate($spotifyWindow.MainWindowTitle) | Out-Null
}
else {
    Write-Host "Only one display detected. Keeping Spotify on the current display."
}

$rect = New-Object RECT
[Win32Clicker]::GetWindowRect($spotifyWindow.MainWindowHandle, [ref]$rect) | Out-Null

# Clicks the Cigarettes After Sex item shown near the top-left of your Spotify Library.
$libraryItemX = $rect.Left + 150
$libraryItemY = $rect.Top + 132

Write-Host "Opening Cigarettes After Sex from Spotify Library..."
[Win32Clicker]::SetCursorPos($libraryItemX, $libraryItemY) | Out-Null
Start-Sleep -Milliseconds 150
[Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 80
[Win32Clicker]::mouse_event([Win32Clicker]::MOUSEEVENTF_LEFTUP, 0, 0, 0, [UIntPtr]::Zero)

Start-Sleep -Seconds 2

# Press Space to start playback after the library item opens.
Write-Host "Starting playback..."
[Win32Clicker]::keybd_event([Win32Clicker]::VK_SPACE, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 80
[Win32Clicker]::keybd_event([Win32Clicker]::VK_SPACE, 0, [Win32Clicker]::KEYEVENTF_KEYUP, [UIntPtr]::Zero)

Start-Sleep -Seconds 2

Write-Host "Starting Assassin's Creed III Remastered on the main display..."
Write-Host "If Windows asks 'Do you want to allow this app to make changes?', click Yes on the main screen."

if (Test-Path $gamePath) {
    $gameProcess = Start-Process -FilePath $gamePath -WorkingDirectory $gameDir -PassThru
    Write-Host "Waiting 20 seconds for the Windows permission prompt and game startup..."
    Start-Sleep -Seconds 20
}
else {
    Write-Host "Could not find game:"
    Write-Host $gamePath
    exit 1
}

$primaryScreen = [System.Windows.Forms.Screen]::PrimaryScreen
for ($i = 0; $i -lt 30; $i++) {
    $gameProcess.Refresh()
    if ($gameProcess.MainWindowHandle -ne 0) {
        Move-WindowToScreen -Handle $gameProcess.MainWindowHandle -Screen $primaryScreen -Width 1280 -Height 800
        break
    }
    Start-Sleep -Milliseconds 500
}

Write-Host "Spotify started first on the other display. Game started after on the main display."
