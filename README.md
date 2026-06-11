# Clap Trading Workspace Launcher

This is a small Windows-friendly Python app that listens through your laptop microphone.

- **One clap** opens the `one_clap` workspace.
- **Two claps** opens the `two_claps` workspace.
- **Three claps** opens the `three_claps` workspace.
- URLs and apps are configured in `trading_workspace.json`.

## Setup

First install Python for Windows if you do not already have it:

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

Run it:

```powershell
py clap_trader.py
```

Or double-click:

```text
run_clap_trader.bat
```

If a game asks for Windows administrator approval, start the launcher with:

```text
run_clap_trader_admin.bat
```

You will click **Yes** once when starting the clap launcher. After that, three claps can start the game without a second game-time approval prompt.

## Customize Platforms

Edit `trading_workspace.json`.

Example app entry:

```json
"apps": [
  "C:\\Program Files\\Some Trading App\\TradingApp.exe"
]
```

Example app entry with a working directory:

```json
"apps": [
  {
    "path": "C:\\Games\\Assassin's Creed 3 - Remastered\\ACIII.exe",
    "working_directory": "C:\\Games\\Assassin's Creed 3 - Remastered"
  }
]
```

Example PowerShell command entry:

```json
"powershell_scripts": [
  "open_tradingview_debug.ps1"
]
```

The script opens the Claude desktop app without opening a browser. Selecting a pinned chat by title needs Claude desktop to expose a shortcut, protocol link, or automation hook. If you have a direct Claude app shortcut path, add it in `open_tradingview_debug.ps1`.

Example URL entry:

```json
"urls": [
  "https://www.tradingview.com/chart/",
  "https://kite.zerodha.com/"
]
```

## Tune Clap Detection

If claps are missed, lower `clap_threshold`, for example `0.45`.

If normal sounds trigger it, raise `clap_threshold`, for example `0.70`.

## Safety Note

This app only opens platforms. It does not place trades, click buy/sell buttons, or automate orders.
