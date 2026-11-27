# Collect Windows event, inventory and firewall reports documented by the lab.
# Run from elevated Windows PowerShell on the Windows 10 Pro endpoint.

$ErrorActionPreference = "Continue"
$ReportPath = "C:\InfraOps\reports"
New-Item -ItemType Directory -Path $ReportPath -Force | Out-Null
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$SecurityEvents = 4624,4625,4634,4688,4720,4726,4719

Get-WinEvent -FilterHashtable @{
    LogName = 'Security'
    Id = $SecurityEvents
    StartTime = (Get-Date).AddHours(-24)
} -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, ProviderName, LevelDisplayName, Message |
    Export-Csv "$ReportPath\windows_security_$Timestamp.csv" -NoTypeInformation

Get-WinEvent -FilterHashtable @{
    LogName = 'Microsoft-Windows-PowerShell/Operational'
    Id = 4104
    StartTime = (Get-Date).AddHours(-24)
} -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, ProviderName, Message |
    Export-Csv "$ReportPath\powershell_events_$Timestamp.csv" -NoTypeInformation

$inventoryFile = "$ReportPath\windows_inventory_$Timestamp.txt"
@(
    "WINDOWS INFRASTRUCTURE INVENTORY"
    "Generated: $(Get-Date)"
    ""
    "Operating system:"
    (Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture | Format-List | Out-String)
    "Processor:"
    (Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors | Format-List | Out-String)
    "Memory:"
    (Get-CimInstance Win32_ComputerSystem | Select-Object TotalPhysicalMemory | Format-List | Out-String)
    "Volumes:"
    (Get-Volume | Format-Table DriveLetter, FileSystemLabel, Size, SizeRemaining -AutoSize | Out-String)
    "Network:"
    (Get-NetIPConfiguration | Format-List | Out-String)
    "Running services:"
    (Get-Service | Where-Object {$_.Status -eq "Running"} | Select-Object Name, DisplayName, Status | Format-Table -AutoSize | Out-String)
) | Set-Content -Path $inventoryFile

Get-NetFirewallProfile |
    Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction |
    Format-Table -AutoSize |
    Out-String |
    Set-Content "$ReportPath\windows_firewall_$Timestamp.txt"

Write-Host "Windows security event collection completed."
Write-Host "Reports saved in: $ReportPath"
Write-Host "Transfer them to Ubuntu using SCP after confirming SSH connectivity."
