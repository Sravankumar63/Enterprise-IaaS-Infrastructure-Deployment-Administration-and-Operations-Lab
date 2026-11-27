# Configure Windows security auditing and PowerShell logging.
# Run from an elevated Windows PowerShell session.

$ErrorActionPreference = "Stop"

auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"Process Creation" /success:enable
auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable
auditpol /set /subcategory:"Audit Policy Change" /success:enable /failure:enable

$scriptBlockPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"
New-Item -Path $scriptBlockPath -Force | Out-Null
New-ItemProperty -Path $scriptBlockPath -Name "EnableScriptBlockLogging" -Value 1 -PropertyType DWORD -Force | Out-Null

$processAuditPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit"
New-Item -Path $processAuditPath -Force | Out-Null
New-ItemProperty -Path $processAuditPath -Name "ProcessCreationIncludeCmdLine_Enabled" -Value 1 -PropertyType DWORD -Force | Out-Null

Write-Host "Windows audit policy and PowerShell logging configuration completed."
Write-Host "Verify the effective settings and event collection before relying on them."
