# Task 4 — Detection and Mitigation Strategy

## 1. Objective

The objective of this task is to develop a defensive detection and mitigation strategy for suspicious browser-related activity and potential exploitation attempts.

This task focuses on:
- Windows process and security event monitoring.
- Suspicious parent-child process relationships.
- Detection logic and alert investigation.
- False-positive handling.
- Incident response and containment.
- Patch management and security validation.

This is a defensive detection plan. No exploit, sandbox escape, kernel privilege escalation, or malicious payload was executed.

## 2. Telemetry Collection

Effective detection requires collecting endpoint and operating-system telemetry.

### 2.1 Windows Security Event Logs

**Event ID 4688 — Process Creation**

Windows Security Event ID 4688 is generated when a new process starts.

Useful fields include:
- New Process Name
- Creator Process Name
- Process ID
- Creator Process ID
- Process Command Line
- Subject / Account Information
- Token Elevation Type

The command-line field requires the appropriate process-creation auditing policy to be enabled.

**Defensive use:** Investigate unexpected processes, suspicious command-line arguments, and unusual parent-child relationships.

### 2.2 Sysmon Telemetry

Sysmon provides detailed endpoint activity in Windows Event Logs.

Relevant event IDs:

| Event ID | Event | Defensive purpose |
|---|---|---|
| 1 | Process Creation | Identify unusual process relationships |
| 3 | Network Connection | Investigate unexpected network activity |
| 7 | Image Load | Review unusual DLL or module loads |
| 10 | Process Access | Investigate suspicious process access |
| 11 | File Creation | Identify unexpected file creation |
| 12–14 | Registry Events | Monitor registry modifications |
| 22 | DNS Query | Investigate unusual DNS activity |

Sysmon events should be correlated rather than treated as independent proof of malicious activity.

### 2.3 Additional Telemetry

Other useful sources include:
- Microsoft Defender or another EDR platform.
- Windows Defender detection history.
- Application crash and reliability logs.
- Browser security and crash reports.
- SIEM alerts and endpoint investigation records.

## 3. Detection Strategy

The detection strategy focuses on unusual activity involving browser processes and their descendants.

### 3.1 Suspicious Parent-Child Process Relationships

A browser process unexpectedly launching a scripting engine or command-line utility may deserve investigation.

Examples of processes to review:
- powershell.exe
- cmd.exe
- wscript.exe
- cscript.exe
- mshta.exe

**Detection idea:**

```text
IF
    Parent process belongs to a browser
AND
    Child process is an unexpected scripting or command-line tool
THEN
    Generate a suspicious-process alert
    Collect process details
    Investigate the process tree
```

This is a heuristic, not proof of exploitation. Browser extensions, enterprise management software, installers, and legitimate workflows can create unusual process relationships.

### 3.2 Unusual Command-Line Activity

Review command-line arguments for:
- Unexpected script execution.
- Encoded or obfuscated command content.
- Unusual execution from temporary or user-writable directories.
- Unexpected administrative tools launched by browser-related processes.

Command-line patterns should be evaluated in context and should not independently confirm malicious activity.

### 3.3 File and Registry Activity

Correlate suspicious process execution with:
- Executable files created in unusual directories.
- Unexpected DLL or module loads.
- Unusual registry modifications.
- Changes to startup or persistence-related locations.

A process event followed by unexpected file or registry activity may increase investigation priority.

### 3.4 Network Activity

Review:
- Unexpected outbound connections.
- Rare or previously unseen destinations.
- DNS requests associated with suspicious processes.
- Unusual network activity shortly after suspicious process execution.

Network indicators should be correlated with endpoint activity and threat intelligence.

## 4. Detection Logic and Alert Prioritization

The following is a conceptual detection model:

| Condition | Suggested priority | Reason |
|---|---|---|
| Browser launches an unexpected scripting process | Medium | Unusual process relationship |
| Suspicious command line plus unusual parent process | High | Multiple suspicious indicators |
| Suspicious process followed by unexpected file creation | High | Correlated endpoint behavior |
| Suspicious process followed by unusual network activity | High | Multiple related indicators |
| Confirmed malicious activity from EDR or investigation | Critical | Requires incident response |

Final alert severity should depend on the endpoint context, asset importance, user activity, and supporting evidence.

### Example SIEM Pseudocode

```text
SELECT process_creation_events

WHERE parent_process IN browser_processes
AND child_process IN scripting_tools

GROUP BY host, user, parent_process, child_process

IF additional suspicious_behavior_exists:
    raise_alert("Investigate browser-related process activity")
ELSE:
    retain_for_hunting()
```

This is illustrative pseudocode, not a tested production SIEM query.

## 5. False-Positive Handling

Not every unusual browser process relationship is malicious.

Possible legitimate causes include:
- Browser extensions.
- Enterprise endpoint-management tools.
- Software installers and updaters.
- Developer tools and automation.
- Authorized administrative scripts.

To reduce false positives:

1. Verify the executable path and digital signature.
2. Review the parent and child process tree.
3. Check the user account and logged-in session.
4. Compare activity with approved software and business workflows.
5. Correlate with EDR, file, network, and registry telemetry.
6. Tune detection rules using confirmed benign activity.

Avoid permanent allowlisting based only on a process name. Validate the executable path, publisher, command line, and expected behavior.

## 6. Incident Response and Containment

When suspicious browser-related activity is identified, follow a structured incident-response process.

### Step 1 — Initial Triage

- Identify the affected endpoint.
- Record the alert timestamp.
- Identify the logged-in user.
- Review the process tree and command line.
- Check related EDR and Windows events.

### Step 2 — Evidence Preservation

Collect relevant evidence:
- Windows Security logs.
- Sysmon operational logs.
- Process information and hashes.
- Relevant file and registry activity.
- Network connection details.
- EDR investigation records.

Preserve timestamps and document evidence collection actions.

### Step 3 — Containment

If investigation confirms a credible threat:

- Isolate the endpoint using the approved EDR or incident-response process.
- Prevent further suspicious execution.
- Restrict affected accounts or credentials when compromise is suspected.
- Coordinate containment with the security team.
- Preserve forensic evidence before destructive remediation where possible.

### Step 4 — Eradication and Recovery

- Remove confirmed malicious files and persistence mechanisms.
- Apply applicable operating-system and browser security updates.
- Restore systems from trusted sources if required.
- Reset affected credentials when compromise is confirmed.
- Monitor the endpoint after recovery.

### Step 5 — Documentation

Record:
- Incident timeline.
- Affected systems and accounts.
- Indicators and supporting evidence.
- Actions taken.
- Root cause, if established.
- Recovery and verification results.

## 7. Mitigation Recommendations

### 7.1 Browser Security

- Keep Google Chrome updated to a supported security release.
- Enable automatic security updates where appropriate.
- Use supported browser security features.
- Restrict unnecessary or untrusted extensions.
- Apply enterprise browser security policies.

### 7.2 Windows Security

- Install applicable Windows security updates.
- Keep Microsoft Defender or the organization's EDR solution active.
- Use least-privilege accounts.
- Avoid unnecessary local administrator access.
- Enable appropriate application-control policies.
- Maintain firewall and endpoint protection controls.

### 7.3 Logging and Monitoring

- Enable Audit Process Creation.
- Enable command-line logging where appropriate.
- Deploy and configure Sysmon according to organizational requirements.
- Forward relevant events to a SIEM.
- Protect log retention and access.
- Monitor endpoint alerts and investigate correlated activity.

### 7.4 Patch Management

Maintain an inventory of affected software and operating-system versions.

For every relevant vulnerability:
1. Review the official vendor security advisory.
2. Confirm the affected and fixed versions.
3. Determine whether the installed system is affected.
4. Prioritize security updates according to risk.
5. Deploy updates through an approved change-management process.
6. Verify the installed version after patching.

Do not assume that a patch for one component fixes vulnerabilities in another component.

## 8. Detection Validation and Regression Testing

Detection rules should be validated using safe and controlled test data.

The Task 2 project contains a synthetic CSV dataset and a PowerShell detection script.

The existing synthetic test cases include:

| Parent process | Child process | Expected result |
|---|---|---|
| chrome.exe | powershell.exe | Suspicious |
| chrome.exe | chrome.exe | Normal |
| explorer.exe | notepad.exe | Normal |

### Validation Procedure

1. Run the existing detection script against the synthetic dataset.
2. Confirm that the suspicious test record is identified.
3. Confirm that the normal test records are not incorrectly flagged.
4. Review the generated detection-results.csv.
5. Record the results and any limitations.
6. Repeat the test after changing detection logic to check for regressions.

**Important limitation:** These tests validate a simple offline detection rule. They do not validate real Windows telemetry collection, actual Chrome exploitation, or detection of a complete exploit chain.

Additional testing in an authorized lab should use benign process simulations and approved test events only.

## 9. Detection Limitations

The proposed strategy has several limitations:

- Parent-child process relationships alone cannot confirm exploitation.
- Some legitimate applications may produce similar activity.
- Missing or incomplete logging can reduce detection visibility.
- Command-line logging may expose sensitive information and requires suitable access controls.
- Sysmon requires appropriate configuration and event collection.
- No single event proves that a browser sandbox or Windows security boundary has been bypassed.
- The synthetic Task 2 dataset does not represent actual attacker telemetry.

Detection rules should be tuned and reviewed continuously.

## 10. Conclusion

This task presents a defensive monitoring and mitigation strategy for suspicious browser-related activity.

Windows Event ID 4688, Sysmon, EDR telemetry, and SIEM correlation can help security teams investigate unusual process behavior and related endpoint activity.

A layered approach combining monitoring, patch management, least privilege, incident response, and regression testing can reduce security risk.

The proposed detection logic is a starting point for defensive monitoring and requires validation in an authorized environment before production deployment.

## 11. References

1. Microsoft Learn — Event 4688: A new process has been created  
   https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/event-4688

2. Microsoft Learn — Audit Process Creation  
   https://learn.microsoft.com/en-us/windows/security/threat-protection/auditing/audit-process-creation

3. Microsoft Sysinternals — Sysmon  
   https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon

4. Microsoft Learn — Sysmon Events  
   https://learn.microsoft.com/en-us/windows/security/operating-system-security/sysmon/sysmon-events

5. Microsoft Learn — Read and Tune Sysmon Events  
   https://learn.microsoft.com/en-us/windows/security/operating-system-security/sysmon/read-tune-sysmon-events

6. Microsoft Learn — Sysmon Configuration Files  
   https://learn.microsoft.com/en-us/windows/security/operating-system-security/sysmon/sysmon-configuration-files

**Research limitation:** This report describes a proposed defensive strategy. The detection rules and response procedures have not been validated against a real BlueMoon exploit chain.
