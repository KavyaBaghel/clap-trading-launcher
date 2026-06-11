from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
import webbrowser
from dataclasses import dataclass
from pathlib import Path
from typing import Any


CONFIG_PATH = Path(__file__).with_name("trading_workspace.json")


@dataclass(frozen=True)
class AudioConfig:
    sample_rate: int
    block_ms: int
    clap_threshold: float
    min_seconds_between_claps: float
    gesture_window_seconds: float
    cooldown_seconds: float


def load_config(path: Path) -> dict[str, Any]:
    if not path.exists():
        raise FileNotFoundError(f"Config file not found: {path}")

    with path.open("r", encoding="utf-8") as file:
        config = json.load(file)

    if "gestures" not in config:
        raise ValueError("Config is missing the 'gestures' section.")

    return config


def get_audio_config(config: dict[str, Any]) -> AudioConfig:
    audio = config.get("audio", {})
    return AudioConfig(
        sample_rate=int(audio.get("sample_rate", 16000)),
        block_ms=int(audio.get("block_ms", 40)),
        clap_threshold=float(audio.get("clap_threshold", 0.55)),
        min_seconds_between_claps=float(audio.get("min_seconds_between_claps", 0.18)),
        gesture_window_seconds=float(audio.get("gesture_window_seconds", 0.85)),
        cooldown_seconds=float(audio.get("cooldown_seconds", 3.0)),
    )


def open_workspace(config: dict[str, Any], gesture_key: str) -> None:
    gesture = config["gestures"].get(gesture_key)
    if not gesture:
        print(f"No config found for gesture: {gesture_key}")
        return

    print(f"Opening: {gesture.get('name', gesture_key)}")

    for url in gesture.get("urls", []):
        print(f"  URL: {url}")
        webbrowser.open_new_tab(url)
        time.sleep(0.15)

    for app in gesture.get("apps", []):
        if isinstance(app, dict):
            app_path = Path(str(app.get("path", ""))).expanduser()
            working_directory = app.get("working_directory")
            cwd = str(Path(working_directory).expanduser()) if working_directory else None
        else:
            app_path = Path(str(app)).expanduser()
            cwd = None

        print(f"  APP: {app_path}")
        try:
            subprocess.Popen([str(app_path)], cwd=cwd, shell=False)
        except OSError as exc:
            print(f"  Could not open app: {exc}")

    for command in gesture.get("powershell_commands", []):
        print(f"  POWERSHELL: {command}")
        try:
            subprocess.Popen(["powershell.exe", "-NoExit", "-Command", command], shell=False)
        except OSError as exc:
            print(f"  Could not open PowerShell command: {exc}")

    for script in gesture.get("powershell_scripts", []):
        script_path = Path(script)
        if not script_path.is_absolute():
            script_path = CONFIG_PATH.parent / script_path

        print(f"  POWERSHELL SCRIPT: {script_path}")
        try:
            subprocess.Popen(
                [
                    "powershell.exe",
                    "-NoExit",
                    "-ExecutionPolicy",
                    "Bypass",
                    "-File",
                    str(script_path),
                ],
                shell=False,
            )
        except OSError as exc:
            print(f"  Could not open PowerShell script: {exc}")


def classify_gesture(clap_count: int) -> str | None:
    if clap_count == 1:
        return "one_clap"
    if clap_count == 2:
        return "two_claps"
    if clap_count == 3:
        return "three_claps"
    if clap_count > 3:
        print(f"Too many claps detected ({clap_count}); ignoring gesture.")
    return None


def listen_for_claps(config: dict[str, Any]) -> None:
    try:
        import numpy as np
        import sounddevice as sd
    except ImportError as exc:
        print("Missing dependency:", exc.name)
        print("Install dependencies with: py -m pip install -r requirements.txt")
        raise SystemExit(1) from exc

    audio = get_audio_config(config)
    block_size = int(audio.sample_rate * audio.block_ms / 1000)
    clap_times: list[float] = []
    last_clap_at = 0.0
    cooldown_until = 0.0

    print("Listening for claps...")
    print("One/two claps open the trading workspace. Other clap counts are ignored unless configured.")
    print("Press Ctrl+C to stop.")

    def on_audio(indata: np.ndarray, frames: int, callback_time: Any, status: sd.CallbackFlags) -> None:
        nonlocal clap_times, last_clap_at, cooldown_until

        if status:
            print(f"Audio warning: {status}", file=sys.stderr)

        now = time.monotonic()
        if now < cooldown_until:
            return

        samples = indata[:, 0] if indata.ndim > 1 else indata
        peak = float(np.max(np.abs(samples)))

        if peak >= audio.clap_threshold and now - last_clap_at >= audio.min_seconds_between_claps:
            clap_times.append(now)
            last_clap_at = now
            print(f"Clap detected ({len(clap_times)})")

        if clap_times and now - clap_times[-1] > audio.gesture_window_seconds:
            gesture_key = classify_gesture(len(clap_times))
            print(f"Gesture resolved: {len(clap_times)} clap(s) -> {gesture_key or 'ignored'}")
            clap_times = []

            if gesture_key:
                open_workspace(config, gesture_key)
                cooldown_until = time.monotonic() + audio.cooldown_seconds

    with sd.InputStream(
        channels=1,
        samplerate=audio.sample_rate,
        blocksize=block_size,
        callback=on_audio,
    ):
        while True:
            time.sleep(0.25)


def main() -> None:
    parser = argparse.ArgumentParser(description="Open trading workspaces and apps using clap gestures.")
    parser.add_argument("--config", type=Path, default=CONFIG_PATH, help="Path to trading workspace JSON config.")
    parser.add_argument("--test-one", action="store_true", help="Open the one-clap workspace without using the mic.")
    parser.add_argument("--test-two", action="store_true", help="Open the two-clap workspace without using the mic.")
    parser.add_argument("--test-three", action="store_true", help="Open the three-clap workspace without using the mic.")
    args = parser.parse_args()

    config = load_config(args.config)

    if args.test_one:
        open_workspace(config, "one_clap")
        return

    if args.test_two:
        open_workspace(config, "two_claps")
        return

    if args.test_three:
        open_workspace(config, "three_claps")
        return

    try:
        listen_for_claps(config)
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    main()
