# BlueMoon Chrome-to-Windows Exploit-Chain Research

**Candidate:** Piyush Tayal  
**Assessment:** Web3Task Round 2 – Cybersecurity Technical Assignment  
**Status:** Research and defensive tooling package; no exploit reproduction performed  
**Safety:** Non-weaponized, read-only and offline analysis only

## Project contents

| Path | Purpose |
|---|---|
| `docs/research-report.md` | Research report, evidence labels, boundaries and limitations |
| `docs/evidence-register.md` | Traceable register of public, observed and synthetic evidence |
| `diagrams/chain.mmd` | Conceptual chain diagram; not an exploit implementation |
| `safe-reproduction/collect-windows-inventory.ps1` | Read-only OS, hotfix and browser inventory |
| `safe-reproduction/export-sysmon-process-events.ps1` | Reads existing Sysmon Event ID 1 logs only |
| `detection/hunt_chain.py` | Offline heuristic for exported Sysmon JSON |
| `fixtures/synthetic-sysmon-events.json` | Clearly synthetic parser/detection test data |
| `tests/` | Unit tests for the offline detector |
| `evidence/` | Location for redacted candidate-generated evidence |
| `test-results/` | Test execution record |

## Run on Windows

Open PowerShell in the repository folder. The inventory script does not need administrator rights for the basic queries.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\safe-reproduction\collect-windows-inventory.ps1 -OutputPath .\evidence\windows-inventory.json
```

If Sysmon is already installed **and configured**, export the last 24 hours of existing Process Create events:

```powershell
.\safe-reproduction\export-sysmon-process-events.ps1 -Hours 24 -OutputPath .\evidence\sysmon-process-events.json
```

If Sysmon is absent or the log is unavailable, leave the evidence status as pending. This project does not install Sysmon or change audit policy.

Run the offline detector:

```powershell
python .\detection\hunt_chain.py .\fixtures\synthetic-sysmon-events.json --output .\evidence\synthetic-hunt-findings.json
```

Run tests:

```powershell
python -m unittest discover -s tests -v
```

## Evidence handling

- **Publicly reported:** Supported by an identified public source.
- **Independently observed:** Collected on the candidate's own system; include timestamp and collection method.
- **Synthetic:** Generated solely for testing code; never describe it as endpoint telemetry.
- **Inference / hypothesis:** Interpretation not directly established by the sources.

Before submission, include only redacted evidence. Do not upload computer names, usernames, serial numbers, tokens, private IPs, personal paths or other unnecessary identifiers.

## Important limitations

- No live browser exploit, V8 sandbox escape, kernel exploit, shellcode, process injection or privilege escalation is included or performed.
- The inventory script records versions; it does not prove exploitability or patch compliance.
- The detector is a triage heuristic, not a CVE signature or an EDR replacement.
- The synthetic fixture is not real incident evidence.
- The report's public-source findings and candidate-side observations are kept separate.

## Submission checklist

- [x] Research report and evidence register included.
- [x] Candidate-provided Windows inventory details documented in the report; raw inventory is intentionally not bundled because it can contain device identifiers.
- [x] Offline unit tests executed during package validation on 4 December 2026: 5 passed.
- [x] Synthetic detector executed during package validation: 2 findings from synthetic input.
- [ ] Candidate: rerun the inventory script if a fresh snapshot is required, then review/redact the JSON before adding it.
- [ ] Candidate: check whether Sysmon is already installed/configured; export only if it is. Otherwise leave OBS-02 pending.
- [ ] Candidate: verify current Chrome and Windows patch status against vendor advisories and record the verification date.
- [ ] Candidate: export the report as PDF if the assignment requires PDF.
- [ ] Candidate: submit the repository and report in the format requested by Web3Task.

The checked test items above refer to validation performed while preparing this package, not to exploit reproduction or validation on the candidate's Windows device. The remaining candidate actions are intentionally left unchecked.
