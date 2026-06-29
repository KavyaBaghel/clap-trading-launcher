# Clap Trading Workspace Launcher

A Windows-friendly Python and PowerShell launcher that listens for clap gestures and opens a focused trading workspace.

The public version is intentionally scoped to:

- TradingView
- Zen Browser with FundingPips
- Journall
- Spotify

It does not place trades, click buy/sell buttons, automate orders, or store trading credentials.

## How It Works

- **One clap** opens the `one_clap` trading workspace.
- **Two claps** opens the `two_claps` trading workspace.
- Other clap counts are ignored unless you add them to `trading_workspace.json`.
- Workspace actions are configured in `trading_workspace.json`.

## Setup

Install Python for Windows if you do not already have it:

- Download Python from `https://www.python.org/downloads/windows/`
- During install, enable **Add python.exe to PATH**

Install dependencies:

```powershell
py -m pip install -r requirements.txt
```

Or double-click:

```text
install_dependencies.bat
```

Run the launcher:

```powershell
py clap_trader.py
```

Or double-click:

```text
run_clap_trader.bat
```

## Configuration

Edit `trading_workspace.json` to change which scripts, apps, or URLs are opened for each clap gesture.

Example PowerShell script entry:

```json
"powershell_scripts": [
  "open_tradingview_debug.ps1"
]
```

Example URL entry:

```json
"urls": [
  "https://www.tradingview.com/chart/"
]
```

## Included Workspace Script

`open_tradingview_debug.ps1` attempts to open:

- TradingView with remote debugging enabled on port `9222`
- FundingPips in Zen Browser
- Journall from the local app folder
- Spotify search for `worry ultra slowed`

The script searches common Windows install locations and falls back gracefully if an app is not found.

## Tune Clap Detection

If claps are missed, lower `clap_threshold`, for example:

```json
"clap_threshold": 0.45
```

If normal sounds trigger it, raise `clap_threshold`, for example:

```json
"clap_threshold": 0.70
```

## Safety Note

This app only opens local applications and configured URLs. It does not execute trades, automate broker actions, or handle private account credentials.
