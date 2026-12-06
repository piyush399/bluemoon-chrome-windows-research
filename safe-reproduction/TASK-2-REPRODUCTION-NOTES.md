\# Task 2 — Safe Reproduction and Debugging



\## 1. Objective

To create a safe, offline defensive validation test using synthetic process events.



\## 2. Environment

\- Operating System: Windows 11 Home Single Language

\- Windows Version: 10.0.26300

\- Build Number: 26300

\- Architecture: 64-bit

\- Google Chrome: 158.0.8127.108

\- Test Environment: Local Windows system



\## 3. Test Setup

A synthetic CSV file was created containing three parent-child process events:

\- chrome.exe → powershell.exe

\- chrome.exe → chrome.exe

\- explorer.exe → notepad.exe



No real process execution or exploitation was performed using these test records.



\## 4. Reproduction Steps

1\. Created synthetic-events.csv.

2\. Imported the CSV using PowerShell Import-Csv.

3\. Created detect-events.ps1 to evaluate parent-child process relationships.

4\. Executed the script using PowerShell.

5\. Exported the detection results to evidence/detection-results.csv.



\## 5. Observed Results

\- chrome.exe → powershell.exe: Suspicious

\- chrome.exe → chrome.exe: Normal

\- explorer.exe → notepad.exe: Normal



\## 6. Evidence Collected

\- evidence/environment.txt

\- safe-reproduction/test-data/synthetic-events.csv

\- evidence/detection-results.csv

\- safe-reproduction/detect-events.ps1



\## 7. What the Evidence Proves

The test demonstrates that a basic offline heuristic can identify a predefined suspicious parent-child process combination in synthetic data and export the results.



\## 8. Limitations

\- The events are synthetic, not collected from live Windows telemetry.

\- The test does not reproduce a Chrome vulnerability or sandbox escape.

\- No kernel privilege escalation or payload execution was attempted.

\- The detection logic is a basic demonstration and may produce false positives or miss other suspicious behavior.

\- The test does not prove that the system is vulnerable or compromised.



\## 9. Conclusion

A safe offline validation test was implemented and executed successfully. The results demonstrate basic process-relationship detection using synthetic data while respecting the assignment's safety restrictions.

