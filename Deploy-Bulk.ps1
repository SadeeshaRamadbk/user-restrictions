# ============================================
# Bulk Deployment Script
# ============================================
# Deploy restrictions to multiple computers remotely

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("Apply", "Revert")]
    [string]$Action,
    
    [Parameter(Mandatory=$false)]
    [string[]]$ComputerNames,
    
    [Parameter(Mandatory=$false)]
    [string]$ComputerListFile,
    
    [string]$ScriptUrl = "https://raw.githubusercontent.com/YOUR-USERNAME/YOUR-REPO/main/Apply-Restrictions.ps1"
)

# ============================================
# CONFIGURATION
# ============================================
$ErrorActionPreference = "Continue"
$SuccessCount = 0
$FailCount = 0
$Results = @()

# ============================================
# LOAD COMPUTER LIST
# ============================================
if ($ComputerListFile -and (Test-Path $ComputerListFile)) {
    $ComputerNames = Get-Content $ComputerListFile
    Write-Host "Loaded $($ComputerNames.Count) computers from file" -ForegroundColor Cyan
} elseif (-not $ComputerNames) {
    Write-Host "ERROR: Please provide either -ComputerNames or -ComputerListFile" -ForegroundColor Red
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Yellow
    Write-Host "  .\Deploy-Bulk.ps1 -Action Apply -ComputerNames PC-001,PC-002,PC-003" -ForegroundColor Gray
    Write-Host "  .\Deploy-Bulk.ps1 -Action Revert -ComputerListFile computers.txt" -ForegroundColor Gray
    exit
}

# ============================================
# DISPLAY SUMMARY
# ============================================
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "BULK DEPLOYMENT - $Action Restrictions" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Target Computers: $($ComputerNames.Count)" -ForegroundColor White
Write-Host "Script URL: $ScriptUrl" -ForegroundColor White
Write-Host "========================================`n" -ForegroundColor Cyan

$confirm = Read-Host "Continue? (Y/N)"
if ($confirm -ne "Y") {
    Write-Host "Cancelled by user" -ForegroundColor Yellow
    exit
}

# ============================================
# DEPLOYMENT LOOP
# ============================================
$total = $ComputerNames.Count
$current = 0

foreach ($computer in $ComputerNames) {
    $current++
    Write-Host "`n[$current/$total] Processing: $computer" -ForegroundColor Cyan
    Write-Host ("=" * 50) -ForegroundColor Gray
    
    # Test connectivity
    Write-Host "  → Testing connectivity..." -NoNewline
    $pingResult = Test-Connection -ComputerName $computer -Count 1 -Quiet
    
    if (-not $pingResult) {
        Write-Host " OFFLINE" -ForegroundColor Red
        $FailCount++
        $Results += [PSCustomObject]@{
            Computer = $computer
            Status = "Failed"
            Error = "Computer offline/unreachable"
        }
        continue
    }
    Write-Host " OK" -ForegroundColor Green
    
    # Execute script
    Write-Host "  → Executing script..." -NoNewline
    try {
        $scriptBlock = if ($Action -eq "Apply") {
            { irm $using:ScriptUrl | iex }
        } else {
            { irm $using:ScriptUrl | iex -Revert }
        }
        
        $result = Invoke-Command -ComputerName $computer -ScriptBlock $scriptBlock -ErrorAction Stop
        
        Write-Host " SUCCESS" -ForegroundColor Green
        $SuccessCount++
        $Results += [PSCustomObject]@{
            Computer = $computer
            Status = "Success"
            Error = ""
        }
        
    } catch {
        Write-Host " FAILED" -ForegroundColor Red
        Write-Host "     Error: $($_.Exception.Message)" -ForegroundColor Red
        $FailCount++
        $Results += [PSCustomObject]@{
            Computer = $computer
            Status = "Failed"
            Error = $_.Exception.Message
        }
    }
    
    Start-Sleep -Milliseconds 500
}

# ============================================
# SUMMARY REPORT
# ============================================
Write-Host "`n`n" -NoNewline
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DEPLOYMENT COMPLETE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Total Computers: $total" -ForegroundColor White
Write-Host "Successful: $SuccessCount" -ForegroundColor Green
Write-Host "Failed: $FailCount" -ForegroundColor Red
Write-Host "========================================`n" -ForegroundColor Cyan

# Display detailed results
Write-Host "Detailed Results:" -ForegroundColor Yellow
$Results | Format-Table -AutoSize

# Export results
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$reportPath = ".\DeploymentReport_$timestamp.csv"
$Results | Export-Csv -Path $reportPath -NoTypeInformation
Write-Host "Report saved to: $reportPath" -ForegroundColor Green

# Show failures in detail
if ($FailCount -gt 0) {
    Write-Host "`nFailed Computers:" -ForegroundColor Red
    $Results | Where-Object { $_.Status -eq "Failed" } | Format-Table -AutoSize
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
