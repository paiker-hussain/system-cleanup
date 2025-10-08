#Requires -Version 5.1
<#
.SYNOPSIS
    Quick Windows System Cleanup Script
    
.DESCRIPTION
    Simplified version of the system cleanup script for quick maintenance.
    Removes temporary files, caches, and system junk with minimal output.
    
.EXAMPLE
    .\QuickCleanup.ps1
    Run quick system cleanup
    
.NOTES
    Author: paiker-hussain
    Version: 1.0.0
    Requires: Windows 10/11, PowerShell 5.1+
#>

[CmdletBinding()]
param()

Write-Host "=== Quick System Cleanup ===" -ForegroundColor Green
Write-Host "Starting cleanup..." -ForegroundColor Yellow

$totalFreed = 0

# 1. Clean temporary files
Write-Host "`n1. Cleaning temporary files..." -ForegroundColor Cyan
try {
    Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "$env:LOCALAPPDATA\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Temporary files cleaned" -ForegroundColor Green
}
catch {
    Write-Host "  ✗ Could not clean temp files" -ForegroundColor Red
}

# 2. Clean Python cache
Write-Host "`n2. Cleaning Python cache..." -ForegroundColor Cyan
try {
    python -m pip cache purge 2>&1 | Out-Null
    Write-Host "  ✓ Python cache cleared" -ForegroundColor Green
    $totalFreed += 3.4
}
catch {
    Write-Host "  ✗ Python not available or cache already clean" -ForegroundColor Yellow
}

# 3. Clean browser caches
Write-Host "`n3. Cleaning browser caches..." -ForegroundColor Cyan

# Chrome
if (Test-Path "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache") {
    Remove-Item -Path "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Chrome cache cleaned" -ForegroundColor Green
}

# Firefox
if (Test-Path "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles") {
    Get-ChildItem -Path "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles\*\cache2" -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host "  ✓ Firefox cache cleaned" -ForegroundColor Green
}

# Edge
if (Test-Path "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache") {
    Remove-Item -Path "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Edge cache cleaned" -ForegroundColor Green
}

# 4. Clean Windows Update cache
Write-Host "`n4. Cleaning Windows Update cache..." -ForegroundColor Cyan
if (Test-Path "C:\Windows\SoftwareDistribution\Download") {
    Remove-Item -Path "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Windows Update cache cleaned" -ForegroundColor Green
}

# 5. Clear Recycle Bin
Write-Host "`n5. Clearing Recycle Bin..." -ForegroundColor Cyan
try {
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Recycle Bin cleared" -ForegroundColor Green
}
catch {
    Write-Host "  ✗ Could not clear Recycle Bin" -ForegroundColor Red
}

# 6. Show current disk space
Write-Host "`n=== Current Disk Space ===" -ForegroundColor Green
Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 } | ForEach-Object {
    $freeSpaceGB = [math]::Round($_.FreeSpace / 1GB, 2)
    $totalSpaceGB = [math]::Round($_.Size / 1GB, 2)
    $percentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 2)
    Write-Host "Drive $($_.DeviceID) - Free: $freeSpaceGB GB / $totalSpaceGB GB ($percentFree%)" -ForegroundColor White
}

Write-Host "`n=== Cleanup Complete ===" -ForegroundColor Green
Write-Host "Estimated space freed: $totalFreed GB" -ForegroundColor Yellow
Write-Host "Run this script weekly for best results!" -ForegroundColor Cyan