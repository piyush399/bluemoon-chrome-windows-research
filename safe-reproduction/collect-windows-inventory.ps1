[CmdletBinding()]
param(
    [string]$OutputPath = ".\evidence\windows-inventory.json"
)

$ErrorActionPreference = "Continue"
$timestamp = (Get-Date).ToUniversalTime().ToString("o")
$os = Get-CimInstance Win32_OperatingSystem
$cv = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
$hotfixes = @()
try {
    $hotfixes = @(Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 30 HotFixID, InstalledOn)
} catch {
    $hotfixes = @()
}

$browserResults = @()
$browserPaths = @(
    "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)
foreach ($path in $browserPaths) {
    if (Test-Path $path) {
        $item = Get-Item $path
        $browserResults += [pscustomobject]@{
            Product = if ($path -match "msedge") { "Microsoft Edge" } else { "Google Chrome" }
            Version = $item.VersionInfo.ProductVersion
            Path = $path
        }
    }
}

$result = [pscustomobject]@{
    CollectionTimeUtc = $timestamp
    OperatingSystem = [pscustomobject]@{
        Caption = $os.Caption
        Version = $os.Version
        BuildNumber = $os.BuildNumber
        DisplayVersion = $cv.DisplayVersion
        UBR = $cv.UBR
    }
    RecentHotfixes = $hotfixes
    Browsers = $browserResults
    SafetyNote = "Read-only inventory. This output does not determine exploitability or patch compliance."
}

$parent = Split-Path -Parent $OutputPath
if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
$result | ConvertTo-Json -Depth 6 | Set-Content -Path $OutputPath -Encoding UTF8
Write-Host "Read-only inventory saved to $OutputPath"
