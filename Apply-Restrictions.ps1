# ============================================
# Remote User Restriction Deployment Script
# ============================================
# Usage: irm https://your-url/Apply-Restrictions.ps1 | iex

param(
    [switch]$Revert
)

# Check for admin rights
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    $scriptPath = $MyInvocation.MyCommand.Path
    if ($Revert) {
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm https://raw.githubusercontent.com/SadeeshaRamadbk/user-restrictions/refs/heads/main/Apply-Restrictions.ps1 | iex -Revert`"" -Verb RunAs
    } else {
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm https://raw.githubusercontent.com/SadeeshaRamadbk/user-restrictions/refs/heads/main/Apply-Restrictions.ps1 | iex`"" -Verb RunAs
    }
    exit
}

# ============================================
# APPLY RESTRICTIONS
# ============================================
function Apply-Restrictions {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Applying User Restrictions & Proxy" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan

    # 1. Disable Control Panel
    Write-Host "[1/5] Disabling Control Panel..." -ForegroundColor Yellow
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Force | Out-Null
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "NoControlPanel" -Type DWord -Value 1
    Write-Host "      ✓ Control Panel disabled" -ForegroundColor Green

    # 2. Disable Internet Options
    Write-Host "[2/5] Disabling Internet Options..." -ForegroundColor Yellow
    New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Restrictions" -Force | Out-Null
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Restrictions" -Name "NoBrowserOptions" -Type DWord -Value 1
    Write-Host "      ✓ Internet Options disabled" -ForegroundColor Green

    # 3. Lock Proxy Settings
    Write-Host "[3/5] Locking Proxy Settings..." -ForegroundColor Yellow
    New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Control Panel" -Force | Out-Null
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Control Panel" -Name "Proxy" -Type DWord -Value 1
    Write-Host "      ✓ Proxy settings locked" -ForegroundColor Green

    # 4. Apply Proxy
    Write-Host "[4/5] Applying Proxy Configuration..." -ForegroundColor Yellow
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
    Set-ItemProperty -Path $regPath -Name ProxyEnable -Type DWord -Value 1
    Set-ItemProperty -Path $regPath -Name ProxyServer -Type String -Value "192.168.0.1:3128"
    Write-Host "      ✓ Proxy configured (192.168.0.1:3128)" -ForegroundColor Green

    # 5. Force Group Policy Update
    Write-Host "[5/5] Updating Group Policy..." -ForegroundColor Yellow
    gpupdate /force | Out-Null
    Write-Host "      ✓ Policy updated" -ForegroundColor Green

    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "✓ RESTRICTIONS APPLIED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
}

# ============================================
# REVERT RESTRICTIONS
# ============================================
function Revert-Restrictions {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Reverting User Restrictions & Proxy" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan

    # 1. Enable Control Panel
    Write-Host "[1/5] Enabling Control Panel..." -ForegroundColor Yellow
    $cpPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
    if (Test-Path $cpPath) {
        Remove-ItemProperty -Path $cpPath -Name "NoControlPanel" -ErrorAction SilentlyContinue
    }
    Write-Host "      ✓ Control Panel enabled" -ForegroundColor Green

    # 2. Enable Internet Options
    Write-Host "[2/5] Enabling Internet Options..." -ForegroundColor Yellow
    $ieRestrictPath = "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Restrictions"
    if (Test-Path $ieRestrictPath) {
        Remove-ItemProperty -Path $ieRestrictPath -Name "NoBrowserOptions" -ErrorAction SilentlyContinue
    }
    Write-Host "      ✓ Internet Options enabled" -ForegroundColor Green

    # 3. Unlock Proxy Settings
    Write-Host "[3/5] Unlocking Proxy Settings..." -ForegroundColor Yellow
    $proxyLockPath = "HKLM:\SOFTWARE\Policies\Microsoft\Internet Explorer\Control Panel"
    if (Test-Path $proxyLockPath) {
        Remove-ItemProperty -Path $proxyLockPath -Name "Proxy" -ErrorAction SilentlyContinue
    }
    Write-Host "      ✓ Proxy settings unlocked" -ForegroundColor Green

    # 4. Remove Proxy
    Write-Host "[4/5] Removing Proxy Configuration..." -ForegroundColor Yellow
    $regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
    Set-ItemProperty -Path $regPath -Name ProxyEnable -Type DWord -Value 0
    Remove-ItemProperty -Path $regPath -Name ProxyServer -ErrorAction SilentlyContinue
    Write-Host "      ✓ Proxy removed" -ForegroundColor Green

    # 5. Force Group Policy Update
    Write-Host "[5/5] Updating Group Policy..." -ForegroundColor Yellow
    gpupdate /force | Out-Null
    Write-Host "      ✓ Policy updated" -ForegroundColor Green

    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "✓ RESTRICTIONS REVERTED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
}

# ============================================
# MAIN EXECUTION
# ============================================
if ($Revert) {
    Revert-Restrictions
} else {
    Apply-Restrictions
}

Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
