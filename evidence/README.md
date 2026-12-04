# Evidence Folder

Place redacted candidate-generated evidence here only.

Recommended:
- `windows-inventory.json` – inspect and redact device identifiers before sharing.
- `sysmon-process-events.json` – only if Sysmon was already installed/configured and the export is authorized.
- `synthetic-hunt-findings.json` – generated from the repository's synthetic fixture; label it synthetic.

Never commit computer names, usernames, serial numbers, tokens, secrets, personal file paths or unrelated personal information.
