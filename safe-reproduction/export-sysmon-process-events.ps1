[CmdletBinding()]
param(
    [ValidateRange(1, 168)][int]$Hours = 24,
    [string]$OutputPath = ".\evidence\sysmon-process-events.json"
)

$ErrorActionPreference = "Stop"
$logName = "Microsoft-Windows-Sysmon/Operational"
try {
    $log = Get-WinEvent -ListLog $logName -ErrorAction Stop
} catch {
    Write-Error "Sysmon Operational log is unavailable. No installation or configuration changes were made."
    exit 2
}
if (-not $log.IsEnabled) {
    Write-Error "Sysmon Operational log is disabled. No changes were made."
    exit 3
}

$start = (Get-Date).AddHours(-$Hours)
$events = @(Get-WinEvent -FilterHashtable @{ LogName = $logName; Id = 1; StartTime = $start } -ErrorAction SilentlyContinue)
$rows = foreach ($event in $events) {
    [xml]$xml = $event.ToXml()
    $data = @{}
    foreach ($node in $xml.Event.EventData.Data) { $data[$node.Name] = [string]$node.'#text' }
    [pscustomobject]@{
        EventId = 1
        TimeCreated = $event.TimeCreated.ToUniversalTime().ToString("o")
        Image = $data["Image"]
        CommandLine = $data["CommandLine"]
        ParentImage = $data["ParentImage"]
        ParentCommandLine = $data["ParentCommandLine"]
        User = $data["User"]
        ProcessGuid = $data["ProcessGuid"]
        ParentProcessGuid = $data["ParentProcessGuid"]
    }
}
$parent = Split-Path -Parent $OutputPath
if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
$rows | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputPath -Encoding UTF8
Write-Host "Exported $($rows.Count) existing Sysmon Event ID 1 records to $OutputPath"
Write-Warning "Review and redact usernames, paths, command lines and other identifiers before sharing."
