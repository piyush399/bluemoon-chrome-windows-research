# BlueMoon Chrome-to-Windows Exploit-Chain Research

**Candidate:** Piyush Tayal  
**Assessment:** Web3Task – Round 2 Cybersecurity Research  
**Research baseline:** 4 December 2026  
**Status:** Public-source research and candidate-side read-only inventory; no exploit reproduction  
**Handling:** Defensive research; no weaponized code or live exploitation

---

## 1. Executive Summary

Public threat research by Proofpoint describes BlueMoon as an exploit kit chaining two Chromium V8 vulnerabilities with a Windows local privilege-escalation vulnerability:

1. **CVE-2026-85046** – V8 type-confusion vulnerability.
2. **CVE-2026-87491** – V8 out-of-bounds write; described by Proofpoint as the V8 sandbox-escape stage.
3. **CVE-2026-85880** – Windows Advanced Local Procedure Call (ALPC) heap-based buffer overflow leading to local privilege escalation.

Google's 8 September 2026 Chrome Stable update states that an exploit for CVE-2026-87491 exists in the wild. Proofpoint reports that BlueMoon's Windows LPE component targeted a selected set of older Windows builds, including Windows 11 build 22000 (Windows 11 21H2). This does **not** mean every Windows 11 release is affected.

The candidate's reported inventory from 3 December 2026 recorded Windows 11 Home Single Language build 26300 (26H2), UBR 10075, and Chrome 158.0.8127.37. Those version observations do not prove that the machine is vulnerable, compromised, or fully patched. No exploit, sandbox escape, kernel escalation or real incident telemetry analysis was performed.

## 2. Scope and Methodology

### In scope
- Public vendor and government advisories.
- Public threat-research reporting.
- High-level vulnerability and security-boundary analysis.
- Read-only local version inventory.
- Offline heuristic testing with synthetic Sysmon-like records.
- Defensive detection, patch validation and incident-response recommendations.

### Out of scope
- Exploiting a live browser or operating system.
- Reproducing a V8 sandbox escape or kernel privilege escalation.
- Shellcode, reflective loading, process injection or payload execution.
- Credential access, persistence or unauthorized access.
- Testing systems without explicit authorization.

### Evidence labels
- **Publicly reported:** Explicitly supported by a cited public source.
- **Independently observed:** Candidate-collected output from the candidate's own device.
- **Synthetic:** Test-only data generated for this repository.
- **Inference:** Reasonable interpretation that is not directly established by a source.
- **Pending:** Evidence not yet collected or verified.

## 3. Vulnerability Analysis

### 3.1 CVE-2026-85046 – V8 Type Confusion

**Component:** Chromium V8 JavaScript engine  
**Weakness classification reported in this research:** CWE-843 – Access of Resource Using Incompatible Type  
**Reported chain role:** Initial browser-side vulnerability.

Type confusion occurs when software handles a value or memory object using an incompatible type assumption. In a JavaScript engine, incorrect type assumptions can lead to unsafe memory operations.

Proofpoint identifies CVE-2026-85046 as a V8 type-confusion vulnerability used in the BlueMoon browser exploit chain. The exact vulnerable source code path, trigger and exploit primitive should not be inferred from the high-level classification alone.

**Impact (high-level):** Potential memory corruption or unsafe memory access in the browser process, contributing to a larger exploit chain.

**Boundary involved:** Browser renderer / V8 execution environment.

**Confidence:** High for the reported type-confusion classification and chain role in Proofpoint; implementation details remain source-limited.

### 3.2 CVE-2026-87491 – V8 Out-of-Bounds Write

**Component:** Chromium V8  
**Weakness:** CWE-787 – Out-of-bounds Write  
**Reported chain role:** V8 sandbox-escape stage in Proofpoint's BlueMoon analysis.

An out-of-bounds write occurs when a program writes beyond the intended bounds of a memory object. Google’s 8 September 2026 Stable Channel update lists CVE-2026-87491 as an out-of-bounds write in V8 and explicitly states that an exploit exists in the wild. The Canadian Centre for Cyber Security advisory AV26-904 reports affected Chrome versions prior to 153.0.8010.37 on Windows/Mac and prior to 153.0.8010.36 on Linux.

Proofpoint describes the BlueMoon chain's use of V8/WebAssembly metadata corruption at this stage. This report does not reproduce or expand those exploit mechanics.

**Impact (high-level):** Arbitrary code execution inside the browser sandbox is described in the vendor vulnerability record; Proofpoint describes its role in crossing the V8 sandbox boundary in the observed chain.

**Boundary involved:** V8 sandbox.

**Confidence:** High for the out-of-bounds-write classification and in-the-wild status (Google); high for the reported BlueMoon chain role (Proofpoint).

### 3.3 CVE-2026-85880 – Windows ALPC Local Privilege Escalation

**Component:** Windows Advanced Local Procedure Call (ALPC)  
**Weakness:** NVD describes a heap-based buffer overflow.  
**Impact:** Local elevation of privilege.

NVD describes CVE-2026-85880 as a heap-based buffer overflow in Windows ALPC that allows an authorized attacker to elevate privileges locally. Proofpoint identifies it as the Windows kernel LPE stage in the BlueMoon chain.

Proofpoint lists the following Windows builds as targets checked by the BlueMoon LPE component:

| Build | Windows release identified by Proofpoint |
|---|---|
| 17763 | Windows 10 1809 / Windows Server 2019 |
| 19041–19045 | Windows 10 2004 through 22H2 |
| 20348 | Windows Server 2022 |
| 22000 | Windows 11 21H2 initial release |

This table describes the build targeting reported for the BlueMoon component. It is not a complete Microsoft affected/fixed product matrix and must not be used as a substitute for Microsoft Security Response Center guidance.

**Boundary involved:** Windows user-mode to kernel-mode privilege boundary.

**Confidence:** High for the vulnerability description (NVD) and the build list as reported by Proofpoint. Exact affected/fixed applicability must be checked against Microsoft's advisory.

### 3.4 High-Level Prerequisites and Conditions

| Stage | High-level condition | Confidence / limitation |
|---|---|---|
| CVE-2026-85046 | The browser processes attacker-controlled content while running an affected browser/V8 build. | Medium; exact trigger details are not included here |
| CVE-2026-87491 | The browser-side exploit reaches the V8 vulnerability and the relevant sandbox boundary is present. | High for reported chain role; internal prerequisites are not independently reproduced |
| CVE-2026-85880 | Attacker code has a local low-privilege execution context and the Windows build is in the component's supported/affected scope and unpatched. | High for local LPE role; exact patch applicability requires Microsoft verification |

These are conceptual conditions, not operational instructions. The public reporting does not establish that all versions or all devices are affected.

## 4. Exploit-Chain and Security-Boundary Analysis

The diagram in `diagrams/chain.mmd` represents the reported progression at a conceptual level.

| Stage | Security boundary | Evidence status |
|---|---|---|
| Web content enters browser | Untrusted input to browser renderer | General browser architecture |
| V8 type confusion | Renderer/V8 memory-safety boundary | Publicly reported CVE and chain role |
| V8 out-of-bounds write | V8 sandbox boundary | Google advisory and Proofpoint chain analysis |
| Windows ALPC LPE | User-mode to kernel-mode boundary | NVD and Proofpoint |
| Higher-privilege impact | OS privilege boundary | Reported impact; not reproduced by candidate |

Chrome Site Isolation, renderer sandboxing and broker architecture are defense-in-depth controls. They reduce the impact of renderer compromise but do not guarantee that every vulnerability is contained. A sandbox escape and a separate OS LPE can undermine different layers. The report does not claim that a specific broker operation or internal process transition was independently observed on the candidate device.

## 5. Candidate-Side System Inventory

A read-only PowerShell inventory was run on the candidate's Windows system on **3 December 2026**. The following values are based on the candidate-provided command output.

### 5.1 Observed system details

| Field | Observed value |
|---|---|
| Operating system | Windows 11 Home Single Language |
| Version | 10.0.26300 |
| Build | 26300 |
| Display version | 26H2 |
| UBR | 10075 |
| Chrome | 158.0.8127.37 |
| Collection date | 3 December 2026 |

The computer name and other device identifiers are excluded from this report.

### 5.2 Recent hotfix entries returned by inventory

| Hotfix ID | Reported installation date |
|---|---|
| KB5132057 | 25 November 2026 |
| KB5137006 | 25 November 2026 |
| KB5132056 | 24 November 2026 |
| KB5121794 | 13 October 2026 |
| KB5054156 | 18 October 2025 |

These are observations from the inventory command, not proof that the listed CVEs are remediated. `Get-HotFix` may not represent every update mechanism or servicing detail. Confirm security status with Windows Update history and Microsoft's product-specific advisory.

### 5.3 Interpretation

- The reported Chrome version 158.0.8127.37 is later than the Chrome 153.0.8010.36/.37 release identified by Google as addressing CVE-2026-87491. This is a version comparison, not a complete security audit.
- The reported Windows build 26300 is not among the older build numbers listed in Proofpoint's description of the BlueMoon LPE component. This does not independently prove that the system is safe or unaffected by other vulnerabilities.
- No exploitability test was performed. No compromise is established.

## 6. Safe Reproduction and Validation

The assignment's reproduction objective is addressed through safe validation only. The candidate did not execute an exploit.

| Activity | Status | Evidence / limitation |
|---|---|---|
| Read-only Windows inventory | Collected | Candidate-provided output, 3 Dec 2026 |
| Chrome version inventory | Collected | Version 158.0.8127.37 |
| Hotfix inventory | Collected | IDs listed in Section 5; not a complete patch audit |
| Sysmon availability | Pending | Must be checked on the candidate system |
| Sysmon Event ID 1 export | Pending | Only if Sysmon is already installed and configured |
| Offline heuristic | Implemented | `detection/hunt_chain.py` |
| Synthetic unit tests | Included | Run with Python unittest; fixture is not real telemetry |
| Live exploit reproduction | Not performed | Explicit safety boundary |

### Safe validation commands

```powershell
# Read-only inventory
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\safe-reproduction\collect-windows-inventory.ps1 -OutputPath .\evidence\windows-inventory.json

# Check whether Sysmon is already present; this command makes no changes
Get-Service -Name Sysmon* -ErrorAction SilentlyContinue

# Export only if Sysmon is already installed and configured
.\safe-reproduction\export-sysmon-process-events.ps1 -Hours 24 -OutputPath .\evidence\sysmon-process-events.json
```

Do not install Sysmon, change logging policy or run exploit code solely to complete this research. If the service or event log is absent, report the limitation as pending/unavailable.

## 7. Defensive Detection and Monitoring

### 7.1 Useful telemetry

| Source | Potential defensive value | Limitation |
|---|---|---|
| Sysmon Event ID 1 | Process creation, image, command line and parent process | Does not prove exploitation |
| Sysmon Event ID 7 | Image-load context | Can be high-volume; configuration dependent |
| Sysmon Event ID 10 | Process access relationships | Requires suitable Sysmon configuration |
| Sysmon Event ID 11 | File creation | Not specific to this chain |
| Windows Security process-creation events | Process execution context | Audit policy and command-line logging dependent |
| Defender/EDR alerts | Correlated endpoint behavior | Product/configuration dependent |
| DNS, proxy and firewall logs | Network destination context | Encrypted traffic and retention limitations |

### 7.2 Detection hypothesis

A browser process spawning a scripting engine or dual-use Windows utility may warrant review. The repository's offline detector flags selected parent-child relationships such as Chrome/Edge spawning PowerShell, CMD, WScript, CScript, Rundll32, Regsvr32 or Mshta.

This is deliberately a **medium-priority triage heuristic**, not a confirmed BlueMoon signature. Such process relationships can be legitimate. Analysts should validate command line, signer, file path, user activity, parent process, network activity and related endpoint alerts before escalating.

### 7.3 False positives and blind spots

- Browser-launched utilities may result from legitimate downloads, support workflows, developer tools or enterprise automation.
- The heuristic may miss attacks that do not create a suspicious child process.
- Process creation alone does not reveal memory corruption, sandbox escape or kernel exploitation.
- The detector does not inspect Event ID 7/10/11, memory, network traffic or kernel telemetry.
- Synthetic fixture findings are test results only, not proof of an incident.

## 8. Mitigation and Patch Validation

### Browser
- Keep Chrome/Chromium-based browsers on a supported, patched stable channel.
- Verify the actual installed version in the browser's About page and confirm relaunch/update completion.
- Retain renderer sandboxing and Site Isolation; do not disable security controls for testing.
- Restrict unnecessary extensions and permissions.
- Apply enterprise browser update policy and monitor compliance.

### Windows
- Apply Microsoft security updates for the exact supported Windows edition/build.
- Use Microsoft Security Response Center's CVE-specific affected-product and fixed-build information.
- Use least-privilege accounts and supported endpoint protection.
- Keep Defender/EDR and attack-surface reduction controls enabled where appropriate.
- Do not infer patch state from OS build number or `Get-HotFix` output alone.

### Validation
1. Record product edition, version, build and update identifiers.
2. Compare them with the vendor's affected/fixed matrix.
3. Confirm update installation and required restart.
4. Re-check versions after update.
5. Preserve the before/after evidence and timestamps.
6. Do not use exploit execution as a patch-validation method.

## 9. Incident Response

If suspicious browser-to-utility process activity or privilege-escalation alerts are observed:

1. Preserve endpoint, browser, identity and network logs.
2. Follow organizational containment policy; isolate the endpoint when warranted.
3. Record timestamps and maintain evidence integrity.
4. Review browser and Windows patch status against vendor advisories.
5. Examine process trees, command lines, file paths, signatures and related alerts.
6. Hunt for related activity across other endpoints.
7. Remediate or rebuild according to incident-response policy if compromise is confirmed.
8. Document findings, scope, containment and recovery validation.

## 10. Limitations and Candidate Work Remaining

- The research is based on public reporting; some implementation details are not public or independently validated.
- The complete exploit chain was not reproduced.
- Candidate inventory does not establish exploitability, full patch compliance or compromise.
- Sysmon availability and real process telemetry remain pending.
- The detector is a simple offline heuristic and requires tuning and analyst validation.
- The candidate should retain actual test output and only add real Sysmon data if it already exists and is authorized for collection.

## 11. Conclusion

BlueMoon illustrates how multiple vulnerabilities can be chained across browser and operating-system security boundaries. Defensive priorities are timely browser and Windows patching, layered isolation, least privilege, endpoint telemetry, and disciplined incident response.

This project combines public-source vulnerability research, candidate-side version inventory, a conceptual chain diagram, a safe read-only collection workflow, and an offline detection heuristic tested with synthetic data. It does not claim to reproduce or validate the exploit chain.

## 12. References

1. Proofpoint, “Once in a BlueMoon: Multiple State-Aligned Threat Actors Rapidly Adopt Novel Exploit Chain Using Chrome and Windows Zero-Days” (September 2026):  
   https://www.proofpoint.com/us/blog/threat-insight/once-bluemoon-multiple-state-aligned-threat-actors-rapidly-adopt-novel-exploit
2. Google Chrome Releases, “Stable Channel Update for Desktop” (8 September 2026):  
   https://chromereleases.googleblog.com/2026/09/stable-channel-update-for-desktop_0808145027.html
3. Canadian Centre for Cyber Security, “Google security advisory (AV26-904)” (9 September 2026):  
   https://www.cyber.gc.ca/en/alerts-advisories/google-security-advisory-av26-904
4. NIST National Vulnerability Database, CVE-2026-85880:  
   https://nvd.nist.gov/vuln/detail/cve-2026-85880
5. Microsoft Security Response Center, CVE-2026-85880:  
   https://msrc.microsoft.com/update-guide/vulnerability/CVE-2026-85880
6. CERT-In, CIVN-2026-0450, Multiple Vulnerabilities in Google Chrome for Desktop (9 September 2026):  
   https://www.cert-in.org.in/s2cMainServlet?VLCODE=CIVN-2026-0450&pageid=PUBVLNOTES01
7. BleepingComputer, “New 'BlueMoon' kit exploited Windows and Chrome zero-day flaws”:  
   https://www.bleepingcomputer.com/news/security/new-bluemoon-kit-exploited-windows-and-chrome-zero-day-flaws/
8. Web3Task, BlueMoon Cybersecurity Research assignment (candidate-provided brief).

---

**Final status:** Public-source report and defensive tooling scaffold prepared. Candidate-side inventory collected. Real Sysmon evidence and final local test execution must be confirmed by the candidate before submission.
