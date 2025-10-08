#Requires -Version 5.1
<#
.SYNOPSIS
    Build script for Windows System Cleanup
    
.DESCRIPTION
    Builds and packages the cleanup scripts for distribution.
    Creates release packages, validates code quality, and generates documentation.
    
.PARAMETER Configuration
    Build configuration (Debug, Release, Enterprise)
    
.PARAMETER Version
    Version number for the build
    
.PARAMETER OutputPath
    Output directory for build artifacts
    
.EXAMPLE
    .\build.ps1
    Build with default settings
    
.EXAMPLE
    .\build.ps1 -Configuration "Release" -Version "1.1.0"
    Build release version 1.1.0
#>

[CmdletBinding()]
param(
    [ValidateSet("Debug", "Release", "Enterprise")]
    [string]$Configuration = "Release",
    
    [string]$Version = "1.0.0",
    
    [string]$OutputPath = ".\dist"
)

Write-Host "=== Building Windows System Cleanup ===" -ForegroundColor Green
Write-Host "Configuration: $Configuration" -ForegroundColor Cyan
Write-Host "Version: $Version" -ForegroundColor Cyan
Write-Host "Output: $OutputPath" -ForegroundColor Cyan

# Create output directory
if (-not (Test-Path $OutputPath)) {
    New-Item -Path $OutputPath -ItemType Directory -Force | Out-Null
}

# Clean previous build
Write-Host "`n1. Cleaning previous build..." -ForegroundColor Yellow
if (Test-Path $OutputPath) {
    Remove-Item -Path "$OutputPath\*" -Recurse -Force -ErrorAction SilentlyContinue
}

# Validate code quality
Write-Host "`n2. Running code quality checks..." -ForegroundColor Yellow
try {
    if (Get-Module -Name PSScriptAnalyzer -ListAvailable) {
        $results = Invoke-ScriptAnalyzer -Path ".\src\" -Recurse
        if ($results) {
            Write-Host "  ⚠ Code quality issues found:" -ForegroundColor Yellow
            $results | ForEach-Object { Write-Host "    - $($_.Message)" -ForegroundColor Red }
        } else {
            Write-Host "  ✓ Code quality checks passed" -ForegroundColor Green
        }
    } else {
        Write-Host "  ⚠ PSScriptAnalyzer not installed, skipping code quality checks" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "  ✗ Code quality checks failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Run tests
Write-Host "`n3. Running tests..." -ForegroundColor Yellow
try {
    if (Get-Module -Name Pester -ListAvailable) {
        $testResults = Invoke-Pester -Path ".\tests\" -PassThru
        if ($testResults.FailedCount -eq 0) {
            Write-Host "  ✓ All tests passed" -ForegroundColor Green
        } else {
            Write-Host "  ✗ $($testResults.FailedCount) tests failed" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠ Pester not installed, skipping tests" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "  ✗ Tests failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Copy source files
Write-Host "`n4. Copying source files..." -ForegroundColor Yellow
$sourceFiles = @(
    "src\SystemCleanup.ps1",
    "src\QuickCleanup.ps1",
    "src\Setup-CleanupScripts.ps1",
    "config\cleanup-config.json",
    "README.md",
    "LICENSE"
)

foreach ($file in $sourceFiles) {
    if (Test-Path $file) {
        $destination = Join-Path $OutputPath (Split-Path $file -Leaf)
        Copy-Item -Path $file -Destination $destination -Force
        Write-Host "  ✓ Copied $file" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ File not found: $file" -ForegroundColor Yellow
    }
}

# Create package structure
Write-Host "`n5. Creating package structure..." -ForegroundColor Yellow
$packageDirs = @("config", "logs", "backup", "reports")
foreach ($dir in $packageDirs) {
    $packageDir = Join-Path $OutputPath $dir
    New-Item -Path $packageDir -ItemType Directory -Force | Out-Null
    Write-Host "  ✓ Created $dir" -ForegroundColor Green
}

# Generate version file
Write-Host "`n6. Generating version information..." -ForegroundColor Yellow
$versionInfo = @{
    Version = $Version
    BuildDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Configuration = $Configuration
    PowerShellVersion = $PSVersionTable.PSVersion.ToString()
    OS = [System.Environment]::OSVersion.VersionString
} | ConvertTo-Json -Depth 2

$versionInfo | Out-File -FilePath "$OutputPath\version.json" -Encoding UTF8
Write-Host "  ✓ Version information generated" -ForegroundColor Green

# Create installation script
Write-Host "`n7. Creating installation script..." -ForegroundColor Yellow
$installScript = @"
#Requires -Version 5.1
<#
.SYNOPSIS
    Installation script for Windows System Cleanup v$Version
#>

Write-Host "Installing Windows System Cleanup v$Version..." -ForegroundColor Green

# Create installation directory
`$installDir = "C:\Program Files\Windows System Cleanup"
if (-not (Test-Path `$installDir)) {
    New-Item -Path `$installDir -ItemType Directory -Force | Out-Null
}

# Copy files
Copy-Item -Path ".\*" -Destination `$installDir -Recurse -Force

# Set execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

Write-Host "Installation completed!" -ForegroundColor Green
Write-Host "Run: `$installDir\SystemCleanup.ps1" -ForegroundColor Cyan
"@

$installScript | Out-File -FilePath "$OutputPath\install.ps1" -Encoding UTF8
Write-Host "  ✓ Installation script created" -ForegroundColor Green

# Create ZIP package
Write-Host "`n8. Creating distribution package..." -ForegroundColor Yellow
$zipPath = "$OutputPath\Windows-System-Cleanup-v$Version.zip"
try {
    if (Get-Command Compress-Archive -ErrorAction SilentlyContinue) {
        Compress-Archive -Path "$OutputPath\*" -DestinationPath $zipPath -Force
        Write-Host "  ✓ Package created: $zipPath" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Compress-Archive not available, skipping ZIP creation" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "  ✗ Failed to create package: $($_.Exception.Message)" -ForegroundColor Red
}

# Generate build report
Write-Host "`n9. Generating build report..." -ForegroundColor Yellow
$buildReport = @{
    BuildDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Version = $Version
    Configuration = $Configuration
    OutputPath = $OutputPath
    Files = Get-ChildItem -Path $OutputPath -Recurse | Select-Object Name, Length, LastWriteTime
} | ConvertTo-Json -Depth 3

$buildReport | Out-File -FilePath "$OutputPath\build-report.json" -Encoding UTF8
Write-Host "  ✓ Build report generated" -ForegroundColor Green

Write-Host "`n=== Build Completed ===" -ForegroundColor Green
Write-Host "Output directory: $OutputPath" -ForegroundColor Cyan
Write-Host "Package: $zipPath" -ForegroundColor Cyan
Write-Host "Build report: $OutputPath\build-report.json" -ForegroundColor Cyan
