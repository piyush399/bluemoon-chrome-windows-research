# Evidence Register

| ID | Evidence | Classification | Status | Notes |
|---|---|---|---|---|
| PUB-01 | Proofpoint BlueMoon threat research | Publicly reported | Reviewed | Describes the three-stage chain and selected older Windows builds |
| PUB-02 | Google Chrome Stable Channel Update, 8 Sep 2026 | Vendor advisory | Reviewed | Confirms CVE-2026-87491 exploitation in the wild; fixed Chrome versions stated by Google |
| PUB-03 | Canadian Centre for Cyber Security AV26-904 | Government advisory | Reviewed | Repeats affected Chrome versions and in-the-wild statement |
| PUB-04 | NVD CVE-2026-85880 | Vulnerability database | Reviewed | Describes Windows ALPC heap-based buffer overflow and local privilege escalation |
| PUB-05 | CERT-In CIVN-2026-0450 | National advisory | Reviewed | India-relevant Chrome security advisory |
| OBS-01 | Candidate Windows inventory | Independently observed | Collected (3 Dec 2026) | User-reported inventory output: Windows 11 Home Single Language, build 26300, 26H2, UBR 10075; Chrome 158.0.8127.37. Raw machine identifiers intentionally excluded |
| OBS-02 | Sysmon Event ID 1 export | Independently observed | Pending | Do not mark collected unless Sysmon is already installed/configured and export succeeds |
| SYN-01 | `fixtures/synthetic-sysmon-events.json` | Synthetic | Included | Test-only events; not endpoint telemetry |
| TEST-01 | Offline detector unit tests | Test evidence | Executed during package validation (4 Dec 2026) | 5 tests passed in the package-preparation environment; candidate should rerun locally before submission |

## Evidence limitations

- TEST-01 is software test evidence from the package-preparation environment; it is not evidence of exploit reproduction or a test run on the candidate Windows endpoint.

- OBS-01 proves only the values returned by the inventory commands at collection time. It does not prove that the device is vulnerable or fully patched.
- Chrome 158.0.8127.37 is later than the Chrome 153.0.8010.36/.37 fixed release cited for CVE-2026-87491. This is a version comparison only; confirm the current installed channel and update state in Chrome's About page.
- The reported BlueMoon Windows LPE targeting list includes build 22000, but this does not imply build 26300 is affected.
- OBS-02 remains pending until real logs are exported from an already configured Sysmon installation.
