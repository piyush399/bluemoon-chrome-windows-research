import json
import unittest
from pathlib import Path
from detection.hunt_chain import analyze, _records

ROOT = Path(__file__).resolve().parents[1]

class HuntChainTests(unittest.TestCase):
    def test_flags_browser_to_powershell(self):
        event = {"Image": r"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe",
                 "ParentImage": r"C:\Program Files\Google\Chrome\Application\chrome.exe"}
        findings = analyze([event])
        self.assertEqual(len(findings), 1)
        self.assertEqual(findings[0]["rule"], "BROWSER_SPAWNS_SCRIPT_OR_LOLBIN")

    def test_flags_edge_to_cmd(self):
        event = {"Image": r"C:\Windows\System32\cmd.exe",
                 "ParentImage": r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"}
        self.assertEqual(len(analyze([event])), 1)

    def test_does_not_flag_normal_parent(self):
        event = {"Image": r"C:\Windows\System32\notepad.exe",
                 "ParentImage": r"C:\Windows\explorer.exe"}
        self.assertEqual(analyze([event]), [])

    def test_accepts_synthetic_fixture(self):
        fixture = ROOT / "fixtures" / "synthetic-sysmon-events.json"
        events = _records(json.loads(fixture.read_text(encoding="utf-8")))
        self.assertEqual(len(events), 3)
        self.assertEqual(len(analyze(events)), 2)

    def test_rejects_invalid_top_level(self):
        with self.assertRaises(ValueError):
            _records("not a list")

if __name__ == "__main__":
    unittest.main()
