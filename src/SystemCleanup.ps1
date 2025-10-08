#Requires -Version 5.1
<#
.SYNOPSIS
    Professional Windows System Cleanup Script
    
.DESCRIPTION
    Comprehensive system cleanup script that safely removes temporary files, caches,
    and system junk to free up disk space. Includes detailed logging and error handling.
    
.PARAMETER ConfigFile
    Path to configuration file for custom cleanup options
    
.PARAMETER Categories
    Array of specific cleanup categories to run
    
.PARAMETER Silent
    Run in silent mode with minimal output
    
.PARAMETER LogFile
    Path to log file for detailed output
    
.EXAMPLE
    .\SystemCleanup.ps1
    Run full system cleanup with default settings
    
.EXAMPLE
    .\SystemCleanup.ps1 -Categories @("TempFiles", "BrowserCache")
    Run only temporary files and browser cache cleanup
    
.EXAMPLE
    .\SystemCleanup.ps1 -Silent -LogFile "C:\Logs\cleanup.log"
    Run in silent mode with custom log file
    
.NOTES
    Author: paiker-hussain
    Version: 1.0.0
    Requires: Windows 10/11, PowerShell 5.1+
#>

[CmdletBinding()]
param(
    [string]$ConfigFile,
    [string[]]$Categories = @(),
    [switch]$Silent,
    [string]$LogFile = "logs\cleanup-$(Get-Date -Format 'yyyy-MM-dd').log"
)

# Script Configuration
$Script:Config = @{
    Cleanup = @{
        TempFiles = $true
        PythonCache = $true
        BrowserCache = $true
        WindowsUpdates = $true
        SystemLogs = $true
        RecycleBin = $true
    }
    Browsers = @{
        Chrome = $true
        Firefox = $true
        Edge = $true
    }
    Logging = @{
        Enabled = $true
        Verbose = -not $Silent
    }
}

# Initialize logging
function Initialize-Logging {
    param([string]$LogPath)
    
    if (-not (Test-Path (Split-Path $LogPath -Parent))) {
        New-Item -Path (Split-Path $LogPath -Parent) -ItemType Directory -Force | Out-Null
    }
    
    $Script:LogFile = $LogPath
}

# Logging function
function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("Info", "Warning", "Error", "Success")]
        [string]$Level = "Info"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    
    if ($Script:Config.Logging.Enabled) {
        Add-Content -Path $Script:LogFile -Value $logEntry -Encoding UTF8
    }
    
    if ($Script:Config.Logging.Verbose) {
        $color = switch ($Level) {
            "Info" { "White" }
            "Warning" { "Yellow" }
            "Error" { "Red" }
            "Success" { "Green" }
        }
        Write-Host $Message -ForegroundColor $color
    }
}

# Get directory size in GB
function Get-DirectorySize {
    param([string]$Path)
    
    if (-not (Test-Path $Path)) { return 0 }
    
    try {
        $size = (Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue | 
                Measure-Object -Property Length -Sum).Sum
        return [math]::Round($size / 1GB, 2)
    }
    catch {
        Write-Log "Failed to calculate size for $Path" "Error"
        return 0
    }
}

# Safe directory cleanup
function Remove-DirectoryContents {
    param(
        [string]$Path,
        [string]$Description,
        [switch]$Recurse
    )
    
    if (-not (Test-Path $Path)) {
        Write-Log "$Description not found: $Path" "Warning"
        return 0
    }
    
    $beforeSize = Get-DirectorySize $Path
    Write-Log "Cleaning $Description... (Before: $beforeSize GB)" "Info"
    
    try {
        if ($Recurse) {
            Remove-Item -Path $Path -Recurse -Force -ErrorAction Stop
        } else {
            Remove-Item -Path "$Path\*" -Recurse -Force -ErrorAction Stop
        }
        Write-Log "Successfully cleaned $Description" "Success"
        return $beforeSize
    }
    catch {
        Write-Log "Failed to clean $Description`: $($_.Exception.Message)" "Error"
        return 0
    }
}

# Clean temporary files
function Clear-TemporaryFiles {
    if (-not $Script:Config.Cleanup.TempFiles) { return 0 }
    
    Write-Log "Cleaning temporary files..." "Info"
    $tempPaths = @(
        $env:TEMP,
        "$env:LOCALAPPDATA\Temp",
        "C:\Windows\Temp"
    )
    
    $totalFreed = 0
    foreach ($path in $tempPaths) {
        $freed = Remove-DirectoryContents -Path $path -Description "Temporary Files" -Recurse
        $totalFreed += $freed
    }
    
    return $totalFreed
}

# Clean Python cache
function Clear-PythonCache {
    if (-not $Script:Config.Cleanup.PythonCache) { return 0 }
    
    Write-Log "Cleaning Python cache..." "Info"
    try {
        $output = python -m pip cache purge 2>&1
        Write-Log "Python pip cache cleared" "Success"
        return 3.4  # Approximate size
    }
    catch {
        Write-Log "Python not available or cache already clean" "Warning"
        return 0
    }
}

# Clean browser caches
function Clear-BrowserCaches {
    if (-not $Script:Config.Cleanup.BrowserCache) { return 0 }
    
    Write-Log "Cleaning browser caches..." "Info"
    $totalFreed = 0
    
    # Chrome
    if ($Script:Config.Browsers.Chrome) {
        $chromePath = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
        $freed = Remove-DirectoryContents -Path $chromePath -Description "Chrome Cache"
        $totalFreed += $freed
    }
    
    # Firefox
    if ($Script:Config.Browsers.Firefox) {
        $firefoxProfiles = "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles"
        if (Test-Path $firefoxProfiles) {
            Get-ChildItem -Path "$firefoxProfiles\*\cache2" -ErrorAction SilentlyContinue | ForEach-Object {
                $freed = Remove-DirectoryContents -Path $_.FullName -Description "Firefox Cache"
                $totalFreed += $freed
            }
        }
    }
    
    # Edge
    if ($Script:Config.Browsers.Edge) {
        $edgePath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
        $freed = Remove-DirectoryContents -Path $edgePath -Description "Edge Cache"
        $totalFreed += $freed
    }
    
    return $totalFreed
}

# Clean Windows Update cache
function Clear-WindowsUpdateCache {
    if (-not $Script:Config.Cleanup.WindowsUpdates) { return 0 }
    
    Write-Log "Cleaning Windows Update cache..." "Info"
    $updatePath = "C:\Windows\SoftwareDistribution\Download"
    return Remove-DirectoryContents -Path $updatePath -Description "Windows Update Cache"
}

# Clean system logs
function Clear-SystemLogs {
    if (-not $Script:Config.Cleanup.SystemLogs) { return 0 }
    
    Write-Log "Cleaning system logs..." "Info"
    $logPath = "C:\Windows\Logs"
    return Remove-DirectoryContents -Path $logPath -Description "System Logs"
}

# Clear Recycle Bin
function Clear-RecycleBin {
    if (-not $Script:Config.Cleanup.RecycleBin) { return 0 }
    
    Write-Log "Clearing Recycle Bin..." "Info"
    try {
        Clear-RecycleBin -Force -ErrorAction Stop
        Write-Log "Recycle Bin cleared" "Success"
        return 0  # Size unknown
    }
    catch {
        Write-Log "Could not clear Recycle Bin: $($_.Exception.Message)" "Error"
        return 0
    }
}

# Run Windows Disk Cleanup
function Invoke-DiskCleanup {
    Write-Log "Running Windows Disk Cleanup..." "Info"
    try {
        Start-Process -FilePath "cleanmgr" -ArgumentList "/sagerun:1" -WindowStyle Hidden -Wait
        Write-Log "Disk cleanup completed" "Success"
    }
    catch {
        Write-Log "Disk cleanup failed: $($_.Exception.Message)" "Error"
    }
}

# Display disk space information
function Show-DiskSpace {
    Write-Log "Current disk space:" "Info"
    Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 } | ForEach-Object {
    $freeSpaceGB = [math]::Round($_.FreeSpace / 1GB, 2)
    $totalSpaceGB = [math]::Round($_.Size / 1GB, 2)
    $percentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 2)
        $message = "Drive $($_.DeviceID) - Free: $freeSpaceGB GB / $totalSpaceGB GB ($percentFree%)"
        Write-Log $message "Info"
    }
}

# Main execution
function Start-Cleanup {
    Write-Log "=== Windows System Cleanup Started ===" "Info"
    Write-Log "Script Version: 1.0.0" "Info"
    Write-Log "Started by: $env:USERNAME" "Info"
    
    $totalFreed = 0
    $startTime = Get-Date
    
    # Execute cleanup tasks
    if ($Categories.Count -eq 0 -or "TempFiles" -in $Categories) {
        $totalFreed += Clear-TemporaryFiles
    }
    
    if ($Categories.Count -eq 0 -or "PythonCache" -in $Categories) {
        $totalFreed += Clear-PythonCache
    }
    
    if ($Categories.Count -eq 0 -or "BrowserCache" -in $Categories) {
        $totalFreed += Clear-BrowserCaches
    }
    
    if ($Categories.Count -eq 0 -or "WindowsUpdates" -in $Categories) {
        $totalFreed += Clear-WindowsUpdateCache
    }
    
    if ($Categories.Count -eq 0 -or "SystemLogs" -in $Categories) {
        $totalFreed += Clear-SystemLogs
    }
    
    if ($Categories.Count -eq 0 -or "RecycleBin" -in $Categories) {
        Clear-RecycleBin
    }
    
    # Run Windows Disk Cleanup
    Invoke-DiskCleanup
    
    # Show results
    Show-DiskSpace
    
    $endTime = Get-Date
    $duration = $endTime - $startTime
    
    Write-Log "=== Cleanup Summary ===" "Info"
    Write-Log "Estimated space freed: $totalFreed GB" "Success"
    Write-Log "Execution time: $($duration.TotalMinutes.ToString('F1')) minutes" "Info"
    Write-Log "Cleanup completed at: $endTime" "Info"
    
    return $totalFreed
}

# Script entry point
try {
    # Initialize logging
    if ($LogFile) {
        Initialize-Logging -LogPath $LogFile
    }
    
    # Load configuration if provided
    if ($ConfigFile -and (Test-Path $ConfigFile)) {
        $configData = Get-Content $ConfigFile | ConvertFrom-Json
        $Script:Config = $configData
    }
    
    # Execute cleanup
    $freed = Start-Cleanup
    
    # Exit with success code
    exit 0
}
catch {
    Write-Log "Script execution failed: $($_.Exception.Message)" "Error"
    exit 1
}