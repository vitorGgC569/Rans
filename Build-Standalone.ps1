# Build-Standalone.ps1
# Concatenates RansSim-Pro modules into a single file for professional delivery

$OutputFile = "RansSim-Pro-Standalone.ps1"
$ModulesDir = ".\Modules"

Write-Host "[Build] Creating Standalone Payload..." -ForegroundColor Cyan

$StandaloneContent = @"
<#
.SYNOPSIS
    RansSim-Pro v2.0 - Standalone Lethal Payload
    Professional adversary emulation framework merged for single-file delivery.
#>

"@

# 1. Append Modules
Get-ChildItem -Path $ModulesDir -Filter "*.psm1" | ForEach-Object {
    Write-Host "[Build] Merging module: $($_.Name)" -ForegroundColor Gray
    $content = Get-Content $_.FullName
    # Remove 'Export-ModuleMember' as it's not needed in a single script
    $content = $content -replace "Export-ModuleMember.*", ""
    $StandaloneContent += "`n# --- Module: $($_.Name) ---`n" + ($content -join "`n") + "`n"
}

# 2. Append Main Orchestrator Logic
Write-Host "[Build] Merging Main Orchestrator..." -ForegroundColor Gray
$MainContent = Get-Content ".\RansSim-Pro.ps1"
# Remove Import-Module calls as they are now inlined
$MainContent = $MainContent -replace "Import-Module.*", "# Module inlined by build"

$StandaloneContent += "`n# --- Main Orchestrator ---`n" + ($MainContent -join "`n")

# 3. Write Output
$StandaloneContent | Out-File $OutputFile -Encoding UTF8
Write-Host "[Build] SUCCESS! Standalone payload created: $OutputFile" -ForegroundColor Green
Write-Host "[Build] Users can now execute this single file to trigger the full kill chain." -ForegroundColor Yellow
