# Setup-Simulation.ps1
# Prepares the VM environment for RansSim-Pro v2.0

$TargetDir = ".\TestFiles"
if (-not (Test-Path $TargetDir)) {
    New-Item -Path $TargetDir -ItemType Directory -Force
}

Write-Host "[Setup] Generating high-potency test environment..." -ForegroundColor Cyan

# Create diverse file types for encryption stress test
$Extensions = ".txt", ".docx", ".pdf", ".xlsx", ".jpg"
for ($i = 1; $i -le 20; $i++) {
    $ext = $Extensions[($i % $Extensions.Count)]
    $file = Join-Path $TargetDir "Document_$i$ext"
    "This is a dummy sensitive document number $i for security validation purposes." | Out-File $file
}

# Simulate vulnerable environment (Dummy DB Services)
Write-Host "[Setup] Simulating Database Services (SQL, Oracle)..." -ForegroundColor Yellow
# In a real test, you might actually install these or use 'sc.exe create' to make dummy services
# sc.exe create SQLServerSim binPath= "C:\Windows\System32\svchost.exe"

Write-Host "[Setup] Environment Ready. Target: $TargetDir" -ForegroundColor Green
Write-Host "[Setup] WARNING: Use only in isolated VM." -ForegroundColor Red
