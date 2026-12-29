"""Run from any directory with Python 3.9+ and Godot on PATH."""
import os
from pathlib import Path
import subprocess
import sys
import uuid

ROOT = Path(__file__).resolve().parents[1]
ENGINE = os.environ.get("GODOT", "godot")
VERSION = "4.7.2.stable.official.ed1daf0bf"


def run(*args: str) -> str:
    result = subprocess.run(
        [ENGINE, *args], cwd=ROOT, timeout=120, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    print(result.stdout, end="")
    # Some script/resource errors leave Godot's process status at zero.
    if result.returncode or "ERROR:" in result.stdout:
        sys.exit(result.returncode or 1)
    return result.stdout


if __name__ == "__main__":
    if VERSION not in run("--version").splitlines():
        sys.exit(f"Expected Godot {VERSION}")
    base = ("--headless", "--path", ".")
    run(*base, "--import")
    run(*base, "--quit-after", "3", "--", "--no-save")
    output = run(*base, "--script", "res://tests/run_tests.gd")
    if "PASS: main scene initialized" not in output.splitlines():
        sys.exit("Scene test did not finish")
    token = "test_" + uuid.uuid4().hex
    for phase in ("write", "read"):
        output = run(*base, "--script", "res://tests/restart.gd", "--", phase, token)
        if f"PASS: restart {phase}" not in output.splitlines():
            sys.exit("Restart test did not finish")
