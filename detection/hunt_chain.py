#!/usr/bin/env python3
"""Offline triage heuristic for Sysmon Event ID 1 JSON exports.

This is not a CVE signature, exploit detector, or EDR replacement.
It flags process relationships worth analyst review.
"""
from __future__ import annotations
import argparse
import json
from pathlib import Path
from typing import Any

SUSPICIOUS_CHILDREN = (
    "powershell.exe", "pwsh.exe", "cmd.exe", "wscript.exe",
    "cscript.exe", "rundll32.exe", "regsvr32.exe", "mshta.exe",
)
BROWSER_NAMES = ("chrome.exe", "msedge.exe", "brave.exe", "browser.exe")

def _records(data: Any) -> list[dict]:
    if isinstance(data, dict):
        return [data]
    if isinstance(data, list):
        return [x for x in data if isinstance(x, dict)]
    raise ValueError("Input must be a JSON object or array of objects")

def analyze(events: list[dict]) -> list[dict]:
    findings = []
    for event in events:
        image = str(event.get("Image", "")).lower().replace("/", "\\")
        parent = str(event.get("ParentImage", "")).lower().replace("/", "\\")
        child_name = image.rsplit("\\", 1)[-1]
        parent_name = parent.rsplit("\\", 1)[-1]
        if any(parent_name == b for b in BROWSER_NAMES) and child_name in SUSPICIOUS_CHILDREN:
            findings.append({
                "severity": "medium",
                "rule": "BROWSER_SPAWNS_SCRIPT_OR_LOLBIN",
                "reason": "A browser process is the parent of a scripting or dual-use Windows utility.",
                "image": event.get("Image", ""),
                "parent_image": event.get("ParentImage", ""),
                "time_created": event.get("TimeCreated", ""),
                "analyst_action": "Validate the user action, command line, signer, file path and surrounding endpoint telemetry."
            })
    return findings

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Sysmon Event ID 1 JSON export")
    parser.add_argument("--output", type=Path, help="Optional findings JSON output")
    args = parser.parse_args()
    try:
        data = json.loads(args.input.read_text(encoding="utf-8-sig"))
        findings = analyze(_records(data))
    except (OSError, json.JSONDecodeError, ValueError) as exc:
        parser.error(str(exc))
    result = {
        "input_file": args.input.name,
        "finding_count": len(findings),
        "findings": findings,
        "limitations": [
            "Heuristic only; not a CVE-specific signature.",
            "A browser spawning a utility can be legitimate and requires investigation.",
            "No process-access, memory, network or kernel telemetry is analyzed.",
            "Synthetic input must never be represented as real endpoint evidence."
        ]
    }
    rendered = json.dumps(result, indent=2)
    if args.output:
        args.output.write_text(rendered + "\\n", encoding="utf-8")
    print(rendered)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
