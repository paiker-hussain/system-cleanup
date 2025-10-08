#Requires -Version 5.1
<#
.SYNOPSIS
    Setup script for Windows System Cleanup
    
.DESCRIPTION
    Initializes the cleanup environment, creates necessary directories,
    and optionally sets up scheduled tasks.
    
.PARAMETER InstallScheduledTask
    Create a scheduled task for automatic cleanup
    
.PARAMETER Frequency
    Frequency for scheduled task (Daily, Weekly, Monthly)
    
.PARAMETER Day
    Day of week for weekly task (Monday, Tuesday, etc.)
    
.PARAMETER Time
    Time to run the task (HH:MM format)
    
.EXAMPLE
    .\Setup-CleanupScripts.ps1
    Basic setup without scheduled task
    
.EXAMPLE
    .\Setup-CleanupScripts.ps1 -InstallScheduledTask -Frequency Weekly -Day Monday -Time "09:00"
    Setup with weekly scheduled task
#>

[CmdletBinding()]
param(
    [switch]$InstallScheduledTask,
    [ValidateSet("Daily", "Weekly", "Monthly")]
    [string]$Frequency = "Weekly",
    [ValidateSet("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")]
    [string]$Day = "Monday",
    [string]$Time = "09:00"
)

# Create necessary directories
$directories = @(
    "logs",
    "config",
    "backup"
)

Write-Host "Setting up Windows System Cleanup..." -ForegroundColor Green

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
        Write-Host "✓ Created directory: $dir" -ForegroundColor Green
    } else {
        Write-Host "✓ Directory exists: $dir" -ForegroundColor Yellow
    }
}

# Set execution policy if needed
try {
    $currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
    if ($currentPolicy -eq "Restricted") {
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        Write-Host "✓ Execution policy updated" -ForegroundColor Green
    }
}
catch {
    Write-Host "⚠ Could not update execution policy" -ForegroundColor Yellow
}

# Create scheduled task if requested
if ($InstallScheduledTask) {
    $taskName = "Windows System Cleanup"
    $scriptPath = Join-Path $PSScriptRoot "SystemCleanup.ps1"
    
    try {
        # Remove existing task if it exists
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
        
        # Create new task
        $action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-ExecutionPolicy Bypass -File `"$scriptPath`""
        
        $trigger = switch ($Frequency) {
            "Daily" { New-ScheduledTaskTrigger -Daily -At $Time }
            "Weekly" { 
                $dayOfWeek = [System.DayOfWeek]::$Day
                New-ScheduledTaskTrigger -Weekly -DaysOfWeek $dayOfWeek -At $Time 
            }
            "Monthly" { New-ScheduledTaskTrigger -Monthly -At $Time }
        }
        
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Description "Automated Windows system cleanup"
        
        Write-Host "✓ Scheduled task created: $taskName" -ForegroundColor Green
        Write-Host "  Frequency: $Frequency" -ForegroundColor Cyan
        Write-Host "  Day: $Day" -ForegroundColor Cyan
        Write-Host "  Time: $Time" -ForegroundColor Cyan
    }
    catch {
        Write-Host "✗ Failed to create scheduled task: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nSetup completed successfully!" -ForegroundColor Green
Write-Host "You can now run: .\src\SystemCleanup.ps1" -ForegroundColor Cyan
