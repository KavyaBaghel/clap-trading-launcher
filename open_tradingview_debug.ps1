function Test-PortOpen {
    param(
        [string]$HostName = "127.0.0.1",
        [int]$Port
    )

    $client = $null
    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $connect = $client.BeginConnect($HostName, $Port, $null, $null)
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

function Open-Ollama {
    Write-Host "Opening Ollama..."

    if (Test-PortOpen -Port 11434) {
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
        Start-Process -FilePath $ollamaShortcut
        Start-Sleep -Seconds 2
        return
    }

    $ollamaCandidates = @(
        "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe",
        "$env:LOCALAPPDATA\Microsoft\WindowsApps\ollama.exe",
        "$env:PROGRAMFILES\Ollama\ollama.exe",
        "${env:PROGRAMFILES(X86)}\Ollama\ollama.exe"
    )

    $ollamaPath = $ollamaCandidates |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($ollamaPath) {
        Start-Process -FilePath $ollamaPath -ArgumentList "serve" -WindowStyle Hidden
        Start-Sleep -Seconds 2
    }
    else {
        Write-Host "Ollama was not found in common install locations."
    }
}

function Open-TradingViewDebug {
    Write-Host "Starting TradingView with remote debugging on port 9222..."

    $runningPath = Get-Process -Name "TradingView" -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and (Test-Path $_.Path) } |
        Select-Object -ExpandProperty Path -First 1

    $candidatePaths = @()
    if ($runningPath) { $candidatePaths += $runningPath }

    $latestWindowsAppPath = Get-ChildItem -Path "$env:PROGRAMFILES\WindowsApps" -Directory -Filter "TradingView.Desktop_*" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        ForEach-Object { Join-Path $_.FullName "TradingView.exe" } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1

    if ($latestWindowsAppPath) { $candidatePaths += $latestWindowsAppPath }

    $candidatePaths += @(
        "$env:LOCALAPPDATA\Programs\TradingView\TradingView.exe",
        "$env:PROGRAMFILES\TradingView\TradingView.exe",
        "${env:PROGRAMFILES(X86)}\TradingView\TradingView.exe"
    )

    $tradingViewPath = $candidatePaths |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($tradingViewPath) {
        Start-Process -FilePath $tradingViewPath -ArgumentList "--remote-debugging-port=9222"
        Start-Sleep -Seconds 2
        return
    }

    Write-Host "Could not find TradingView.exe. Trying Windows app launch fallback..."
    try {
        Start-Process "shell:AppsFolder\TradingView.Desktop_n534cwy3pjxzj!App"
    }
    catch {
        Write-Host "Could not open TradingView automatically."
    }
}

function Open-ClaudeDesktop {
    Write-Host "Opening Claude desktop app..."

    $claudeExeCandidates = @(
        "$env:LOCALAPPDATA\Programs\Claude\Claude.exe",
        "$env:LOCALAPPDATA\Claude\Claude.exe",
        "$env:PROGRAMFILES\Claude\Claude.exe",
        "${env:PROGRAMFILES(X86)}\Claude\Claude.exe"
    )

    foreach ($candidate in $claudeExeCandidates) {
        if (Test-Path $candidate) {
            Start-Process -FilePath $candidate
            return
        }
    }

    try {
        Start-Process "claude://"
    }
    catch {
        Write-Host "Could not open Claude desktop app automatically."
    }
}

function Open-ZenBrowser {
    param(
        [string]$Url = ""
    )

    Write-Host "Opening Zen Browser..."

    $zenCandidates = @(
        "$env:PROGRAMFILES\Zen Browser\zen.exe",
        "${env:PROGRAMFILES(X86)}\Zen Browser\zen.exe",
        "$env:LOCALAPPDATA\Programs\Zen Browser\zen.exe"
    )

    $zenPath = $zenCandidates |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($zenPath) {
        if ($Url) {
            Start-Process -FilePath $zenPath -ArgumentList $Url
        }
        else {
            Start-Process -FilePath $zenPath
        }
        return
    }

    Write-Host "Zen Browser was not found in common install locations."
}

function Open-FundingPips {
    Write-Host "Opening FundingPips in Zen Browser..."

    $fundingPipsUrls = @(
        "https://platform.fundingpips.com/",
        "https://app.fundingpips.com/"
    )

    Open-ZenBrowser -Url $fundingPipsUrls[0]
}

function Open-Journall {
    Write-Host "Opening Journall..."

    $journalRoot = "C:\Users\cnjac\Documents\Codex\2026-05-16\files-mentioned-by-the-user-krishnas\KrishnasTradingJournalApp"
    $launcherCandidates = @(
        (Join-Path $journalRoot "OPEN_APP_HERE.bat"),
        (Join-Path $journalRoot "Journall App.vbs"),
        (Join-Path $journalRoot "Journall App.bat")
    )

    $launcher = $launcherCandidates |
        Where-Object { $_ -and (Test-Path $_) } |
        Select-Object -First 1

    if ($launcher) {
        Start-Process -FilePath $launcher -WorkingDirectory $journalRoot
        Start-Sleep -Seconds 2
        return
    }

    Write-Host "Journall launcher was not found."
}

function Open-SpotifyWorryUltraSlowed {
    Write-Host "Opening Spotify and searching Worry - ultra slowed..."

    $spotifyUri = "spotify:search:worry%20ultra%20slowed"

    try {
        Start-Process $spotifyUri
        Start-Sleep -Seconds 5

        $wshell = New-Object -ComObject WScript.Shell
        if ($wshell.AppActivate("Spotify")) {
            Start-Sleep -Milliseconds 500
            $wshell.SendKeys("{ENTER}")
            Start-Sleep -Milliseconds 700
            $wshell.SendKeys(" ")
        }
        else {
            Write-Host "Spotify opened, but the window was not focused for auto-play."
        }
    }
    catch {
        Write-Host "Could not open Spotify automatically."
    }
}

Open-TradingViewDebug
Open-FundingPips
Open-Journall
Open-SpotifyWorryUltraSlowed

Write-Host ""
Write-Host "Trading workspace launched: TradingView, FundingPips in Zen, Journall, and Spotify."
