#Requires -Version 5.1
<#
.SYNOPSIS
    Test runner for Windows System Cleanup
    
.DESCRIPTION
    Runs all tests for the cleanup scripts including unit tests,
    integration tests, and performance tests.
    
.PARAMETER Category
    Test category to run (Unit, Integration, Performance, All)
    
.PARAMETER Coverage
    Generate test coverage report
    
.PARAMETER OutputPath
    Output directory for test results
    
.EXAMPLE
    .\test.ps1
    Run all tests
    
.EXAMPLE
    .\test.ps1 -Category "Unit" -Coverage
    Run unit tests with coverage
#>

[CmdletBinding()]
param(
    [ValidateSet("Unit", "Integration", "Performance", "All")]
    [string]$Category = "All",
    
    [switch]$Coverage,
    
    [string]$OutputPath = ".\test-results"
)

Write-Host "=== Running Tests ===" -ForegroundColor Green
Write-Host "Category: $Category" -ForegroundColor Cyan
Write-Host "Coverage: $Coverage" -ForegroundColor Cyan
Write-Host "Output: $OutputPath" -ForegroundColor Cyan

# Create output directory
if (-not (Test-Path $OutputPath)) {
    New-Item -Path $OutputPath -ItemType Directory -Force | Out-Null
}

# Check if Pester is available
if (-not (Get-Module -Name Pester -ListAvailable)) {
    Write-Host "`n⚠ Pester not installed. Installing Pester..." -ForegroundColor Yellow
    try {
        Install-Module -Name Pester -Force -Scope CurrentUser
        Write-Host "✓ Pester installed successfully" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ Failed to install Pester: $($_.Exception.Message)" -ForegroundColor Red
        return
    }
}

# Import Pester
Import-Module Pester -Force

# Run tests based on category
$testResults = @()

switch ($Category) {
    "Unit" {
        Write-Host "`n1. Running Unit Tests..." -ForegroundColor Yellow
        $unitTests = Get-ChildItem -Path ".\tests\" -Filter "*Unit*" -Recurse
        if ($unitTests) {
            $unitResults = Invoke-Pester -Path $unitTests.FullName -PassThru -OutputFile "$OutputPath\unit-test-results.xml"
            $testResults += $unitResults
        } else {
            Write-Host "  ⚠ No unit tests found" -ForegroundColor Yellow
        }
    }
    
    "Integration" {
        Write-Host "`n2. Running Integration Tests..." -ForegroundColor Yellow
        $integrationTests = Get-ChildItem -Path ".\tests\" -Filter "*Integration*" -Recurse
        if ($integrationTests) {
            $integrationResults = Invoke-Pester -Path $integrationTests.FullName -PassThru -OutputFile "$OutputPath\integration-test-results.xml"
            $testResults += $integrationResults
        } else {
            Write-Host "  ⚠ No integration tests found" -ForegroundColor Yellow
        }
    }
    
    "Performance" {
        Write-Host "`n3. Running Performance Tests..." -ForegroundColor Yellow
        $performanceTests = Get-ChildItem -Path ".\tests\" -Filter "*Performance*" -Recurse
        if ($performanceTests) {
            $performanceResults = Invoke-Pester -Path $performanceTests.FullName -PassThru -OutputFile "$OutputPath\performance-test-results.xml"
            $testResults += $performanceResults
        } else {
            Write-Host "  ⚠ No performance tests found" -ForegroundColor Yellow
        }
    }
    
    "All" {
        Write-Host "`n1. Running All Tests..." -ForegroundColor Yellow
        $allTests = Get-ChildItem -Path ".\tests\" -Filter "*.ps1" -Recurse
        if ($allTests) {
            $allResults = Invoke-Pester -Path $allTests.FullName -PassThru -OutputFile "$OutputPath\all-test-results.xml"
            $testResults += $allResults
        } else {
            Write-Host "  ⚠ No tests found in .\tests\" -ForegroundColor Yellow
        }
    }
}

# Generate test report
Write-Host "`n4. Generating Test Report..." -ForegroundColor Yellow
$totalTests = ($testResults | Measure-Object -Property TotalCount -Sum).Sum
$totalPassed = ($testResults | Measure-Object -Property PassedCount -Sum).Sum
$totalFailed = ($testResults | Measure-Object -Property FailedCount -Sum).Sum

$testReport = @{
    TestDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Category = $Category
    TotalTests = $totalTests
    Passed = $totalPassed
    Failed = $totalFailed
    SuccessRate = if ($totalTests -gt 0) { [math]::Round(($totalPassed / $totalTests) * 100, 2) } else { 0 }
    Results = $testResults
}

$testReport | ConvertTo-Json -Depth 3 | Out-File -FilePath "$OutputPath\test-report.json" -Encoding UTF8

# Display results
Write-Host "`n=== Test Results ===" -ForegroundColor Green
Write-Host "Total Tests: $totalTests" -ForegroundColor White
Write-Host "Passed: $totalPassed" -ForegroundColor Green
Write-Host "Failed: $totalFailed" -ForegroundColor Red
Write-Host "Success Rate: $($testReport.SuccessRate)%" -ForegroundColor Cyan

if ($totalFailed -eq 0) {
    Write-Host "`n✓ All tests passed!" -ForegroundColor Green
} else {
    Write-Host "`n✗ Some tests failed. Check the test results for details." -ForegroundColor Red
}

# Generate coverage report if requested
if ($Coverage) {
    Write-Host "`n5. Generating Coverage Report..." -ForegroundColor Yellow
    try {
        if (Get-Module -Name PSCodeCoverage -ListAvailable) {
            $coverageResults = Invoke-Pester -Path ".\tests\" -CodeCoverage ".\src\*.ps1" -PassThru
            $coverageResults | Export-Coverage -Path "$OutputPath\coverage-report.xml"
            Write-Host "  ✓ Coverage report generated" -ForegroundColor Green
        } else {
            Write-Host "  ⚠ PSCodeCoverage not installed, skipping coverage report" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "  ✗ Failed to generate coverage report: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nTest results saved to: $OutputPath" -ForegroundColor Cyan
Write-Host "Test report: $OutputPath\test-report.json" -ForegroundColor Cyan
