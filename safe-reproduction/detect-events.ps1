$events = Import-Csv ".\safe-reproduction\test-data\synthetic-events.csv"

$results = foreach ($event in $events) {
    $status = "Normal"

    if ($event.Parent -eq "chrome.exe" -and $event.Child -eq "powershell.exe") {
        $status = "Suspicious"
    }

    [PSCustomObject]@{
        Parent = $event.Parent
        Child  = $event.Child
        Result = $status
    }
}

$results | Export-Csv ".\evidence\detection-results.csv" -NoTypeInformation -Force
$results | Format-Table -AutoSize