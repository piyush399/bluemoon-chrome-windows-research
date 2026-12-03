# BlueMoon Chrome-to-Windows Exploit-Chain Research

**Candidate:** Piyush Tayal  
**Assessment:** Web3Task Round 2 – Cybersecurity Technical Assignment  
**Research status:** Initial research scaffold; candidate-side reproduction pending  
**Safety:** Defensive, non-weaponized research only

## Scope
This repository studies the publicly reported BlueMoon chain involving:
- CVE-2026-85046 – V8 type confusion
- CVE-2026-87491 – V8 flaw reported as a sandbox escape in the observed chain
- CVE-2026-85880 – Windows ALPC/WNF kernel local privilege escalation

It intentionally excludes exploit code, shellcode, reflective loaders, process injection, credential access, persistence, payload execution, and live sandbox/kernel exploitation.

## Repository map
- `docs/research-report.md` – source-backed technical report and confidence labels
- `diagrams/chain.mmd` – annotated Mermaid chain diagram
- `safe-reproduction/` – read-only Windows inventory and safe validation procedure
- `detection/` – offline heuristic for Sysmon Event ID 1 JSON exports
- `fixtures/` – synthetic test data (not real incident evidence)
- `evidence/` – place for candidate-generated, redacted command output

## Start on Windows 11
1. Open PowerShell (standard user is sufficient for the inventory script).
2. Run:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\safe-reproduction\collect-windows-inventory.ps1 -OutputPath .\evidence\windows-inventory.json
   ```
3. Review the generated JSON. It records local OS/browser version details only; it does not test exploitability.
4. If Sysmon is already installed and configured, export recent Process Create events:
   ```powershell
   .\safe-reproduction\export-sysmon-process-events.ps1 -Hours 24 -OutputPath .\evidence\sysmon-process-events.json
   ```
   This reads existing Sysmon Operational logs; it does not install Sysmon or change audit policy.
5. Run the offline heuristic against the exported JSON:
   ```powershell
   python .\detection\hunt_chain.py .\evidence\sysmon-process-events.json --output .\evidence\hunt-findings.json
   ```
6. Run tests:
   ```powershell
   python -m unittest discover -s tests -v
   ```

## Evidence discipline
Every result must be labelled as one of:
- **Publicly reported:** supported by a cited public source.
- **Independently observed:** collected by the candidate on the candidate's own Windows 11 machine; include timestamp, command, tool version, and redacted output.
- **Synthetic:** generated fixture used to test parsing/detection logic.
- **Inference / hypothesis:** plausible interpretation not established by the cited evidence.

Do not describe synthetic fixtures as real telemetry or claim that an inventory script reproduced a CVE. OS build alone does not establish patch status; verify installed updates and vendor advisories.

## Primary references
- Proofpoint, *Once in a BlueMoon*: https://www.proofpoint.com/us/blog/threat-insight/once-bluemoon-multiple-state-aligned-threat-actors-rapidly-adopt-novel-exploit
- Google Chrome Stable Channel Update, 8 September 2026: https://chromereleases.googleblog.com/2026/09/stable-channel-update-for-desktop_0808145027.html
- Canadian Centre for Cyber Security advisory AV26-904: https://www.cyber.gc.ca/en/alerts-advisories/google-security-advisory-av26-904
- Red Hat CVE-2026-85046: https://access.redhat.com/security/cve/cve-2026-85046
- Red Hat CVE-2026-87491: https://access.redhat.com/security/cve/cve-2026-87491
- BleepingComputer overview: https://www.bleepingcomputer.com/news/security/new-bluemoon-kit-exploited-windows-and-chrome-zero-day-flaws/
- Research reference repository supplied in the assignment: https://github.com/AmpedWasTaken/BlueMoon-Windows-Exploit-Chain

## Candidate completion checklist
- [ ] Run Windows inventory on own Windows 11 system
- [ ] Record Chrome/Edge versions and installed Windows update identifiers
- [ ] Confirm current vendor patch guidance for installed versions
- [ ] Export Sysmon events only if Sysmon already exists and logs are available
- [ ] Run unit tests and preserve output
- [ ] Add redacted genuine evidence; never add personal identifiers or secrets
- [ ] Review report claims and confidence labels
- [ ] Add candidate name/date and submit PDF + repository archive
