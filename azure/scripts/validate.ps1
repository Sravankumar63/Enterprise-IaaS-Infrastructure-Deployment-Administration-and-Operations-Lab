# Local Azure Bicep/parameter-file validation only.
# This script does NOT create or deploy Azure resources.

$ErrorActionPreference = "Stop"

# PSScriptRoot is <repository>/azure/scripts.
$AzureRoot = Split-Path -Parent $PSScriptRoot
$BicepFile = Join-Path $AzureRoot "bicep\main.bicep"
$ArmFile = Join-Path $AzureRoot "bicep\main.json"
$ParameterFile = Join-Path $AzureRoot "parameters\main.parameters.json"

Write-Host "Starting Azure IaaS local validation..."

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI was not found. Install Azure CLI and run 'az bicep install'."
}

Write-Host "1/3 - Compiling Bicep..."
az bicep build --file $BicepFile
if ($LASTEXITCODE -ne 0) {
    throw "Bicep compilation failed."
}

Write-Host "2/3 - Validating generated ARM JSON..."
if (-not (Test-Path $ArmFile)) {
    throw "Generated ARM JSON file was not found: $ArmFile"
}
Get-Content $ArmFile -Raw | ConvertFrom-Json | Out-Null

Write-Host "3/3 - Validating deployment parameter JSON..."
Get-Content $ParameterFile -Raw | ConvertFrom-Json | Out-Null

Write-Host "PASS: All local validation checks completed."
Write-Host "NOTE: This validates files only; it does not deploy Azure resources."
