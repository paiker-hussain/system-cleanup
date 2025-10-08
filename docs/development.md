# 🛠️ Development Guide

## Development Environment Setup

### Prerequisites
- **PowerShell 5.1+** or **PowerShell Core 7+**
- **Git** for version control
- **Visual Studio Code** with PowerShell extension (recommended)
- **PSScriptAnalyzer** for code quality
- **Pester** for testing

### Initial Setup
```powershell
# Clone the repository
git clone https://github.com/yourusername/windows-cleanup.git
cd windows-cleanup

# Install development dependencies
.\scripts\setup-dev.ps1

# Verify installation
.\scripts\verify-setup.ps1
```

## Project Architecture

### Core Components
```
src/
├── SystemCleanup.ps1           # Main cleanup engine
├── QuickCleanup.ps1            # Simplified version
├── CrossPlatform-Cleanup.ps1   # Cross-platform support
└── Setup-CleanupScripts.ps1    # Installation automation
```

### Configuration System
```
config/
├── cleanup-config.json         # Default configuration
├── enterprise-config.json      # Enterprise settings
└── minimal-config.json         # Minimal cleanup
```

### Testing Framework
```
tests/
├── Test-CleanupScripts.ps1     # Unit tests
├── Test-Configuration.ps1       # Config validation
├── Test-CrossPlatform.ps1      # Cross-platform tests
└── Test-Performance.ps1         # Performance tests
```

## Development Workflow

### 1. Feature Development
```powershell
# Create feature branch
git checkout -b feature/new-cleanup-category

# Make changes
# ... edit files ...

# Run tests
.\scripts\test.ps1

# Commit changes
git add .
git commit -m "feat: add new cleanup category"

# Push and create PR
git push origin feature/new-cleanup-category
```

### 2. Bug Fixes
```powershell
# Create bugfix branch
git checkout -b bugfix/fix-cleanup-issue

# Fix the issue
# ... make changes ...

# Test the fix
.\scripts\test.ps1 -Category "BugFix"

# Commit and push
git commit -m "fix: resolve cleanup issue"
git push origin bugfix/fix-cleanup-issue
```

### 3. Code Quality
```powershell
# Run code analysis
Invoke-ScriptAnalyzer -Path .\src\ -Recurse

# Run tests
Invoke-Pester -Path .\tests\

# Generate documentation
.\scripts\generate-docs.ps1
```

## Coding Standards

### PowerShell Best Practices
- Use **PascalCase** for functions and variables
- Use **camelCase** for parameters
- Include **comment-based help** for all functions
- Use **parameter validation**
- Implement **error handling**

### Example Function
```powershell
function Remove-DirectoryContents {
    <#
    .SYNOPSIS
        Safely removes directory contents
    
    .DESCRIPTION
        Removes all files and folders from a directory with proper error handling
    
    .PARAMETER Path
        Path to the directory to clean
    
    .PARAMETER Description
        Human-readable description for logging
    
    .EXAMPLE
        Remove-DirectoryContents -Path "C:\Temp" -Description "Temporary Files"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateScript({Test-Path $_})]
        [string]$Path,
        
        [Parameter(Mandatory = $true)]
        [string]$Description
    )
    
    try {
        # Implementation here
        Write-Log "Cleaning $Description..." "Info"
        # ... cleanup logic ...
        Write-Log "Successfully cleaned $Description" "Success"
    }
    catch {
        Write-Log "Failed to clean $Description`: $($_.Exception.Message)" "Error"
        throw
    }
}
```

## Testing Strategy

### Unit Tests
```powershell
# Test individual functions
Describe "Remove-DirectoryContents" {
    It "Should remove directory contents" {
        # Arrange
        $testPath = "C:\Test\Temp"
        New-Item -Path $testPath -ItemType Directory -Force
        
        # Act
        Remove-DirectoryContents -Path $testPath -Description "Test"
        
        # Assert
        (Get-ChildItem -Path $testPath).Count | Should -Be 0
    }
}
```

### Integration Tests
```powershell
# Test complete workflows
Describe "SystemCleanup Integration" {
    It "Should complete full cleanup without errors" {
        # Arrange
        $config = Get-Content ".\config\cleanup-config.json" | ConvertFrom-Json
        
        # Act
        $result = .\src\SystemCleanup.ps1 -ConfigFile ".\config\cleanup-config.json"
        
        # Assert
        $result | Should -Not -BeNullOrEmpty
        $LASTEXITCODE | Should -Be 0
    }
}
```

### Performance Tests
```powershell
# Test performance characteristics
Describe "Performance Tests" {
    It "Should complete cleanup within time limit" {
        # Arrange
        $timeout = 300 # 5 minutes
        
        # Act
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        .\src\SystemCleanup.ps1 -Silent
        $stopwatch.Stop()
        
        # Assert
        $stopwatch.Elapsed.TotalSeconds | Should -BeLessThan $timeout
    }
}
```

## Cross-Platform Development

### Platform Detection
```powershell
function Get-Platform {
    $platform = [System.Environment]::OSVersion.Platform
    switch ($platform) {
        "Win32NT" { return "Windows" }
        "Unix" { 
            if ($IsMacOS) { return "macOS" }
            else { return "Linux" }
        }
        default { return "Unknown" }
    }
}
```

### Platform-Specific Paths
```powershell
function Get-PlatformPaths {
    $platform = Get-Platform
    switch ($platform) {
        "Windows" {
            return @{
                Temp = @("$env:TEMP", "$env:LOCALAPPDATA\Temp")
                Cache = @("$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache")
            }
        }
        "macOS" {
            return @{
                Temp = @("/tmp", "~/Library/Caches")
                Cache = @("~/Library/Caches/Google/Chrome/Default")
            }
        }
        "Linux" {
            return @{
                Temp = @("/tmp", "/var/tmp")
                Cache = @("~/.cache/google-chrome/Default")
            }
        }
    }
}
```

## Deployment

### Local Deployment
```powershell
# Build and package
.\scripts\build.ps1

# Deploy locally
.\scripts\deploy.ps1 -Target "Local"
```

### Enterprise Deployment
```powershell
# Build for enterprise
.\scripts\build.ps1 -Configuration "Enterprise"

# Deploy via Group Policy
.\scripts\deploy.ps1 -Target "Enterprise" -Method "GroupPolicy"
```

## Monitoring and Logging

### Structured Logging
```powershell
function Write-StructuredLog {
    param(
        [string]$Message,
        [string]$Level,
        [hashtable]$Properties = @{}
    )
    
    $logEntry = @{
        Timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ"
        Level = $Level
        Message = $Message
        Properties = $Properties
    } | ConvertTo-Json -Compress
    
    Add-Content -Path $LogFile -Value $logEntry
}
```

### Performance Monitoring
```powershell
function Measure-CleanupPerformance {
    param([scriptblock]$CleanupAction)
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $memoryBefore = [System.GC]::GetTotalMemory($false)
    
    try {
        & $CleanupAction
    }
    finally {
        $stopwatch.Stop()
        $memoryAfter = [System.GC]::GetTotalMemory($false)
        
        Write-StructuredLog -Message "Cleanup completed" -Level "Info" -Properties @{
            Duration = $stopwatch.Elapsed.TotalSeconds
            MemoryUsed = $memoryAfter - $memoryBefore
        }
    }
}
```

## Troubleshooting

### Common Issues
1. **Permission Denied**: Run as Administrator
2. **Path Not Found**: Check file paths in configuration
3. **PowerShell Execution Policy**: Set to RemoteSigned
4. **Memory Issues**: Monitor memory usage during cleanup

### Debug Mode
```powershell
# Enable debug logging
$env:CLEANUP_DEBUG = "true"
.\src\SystemCleanup.ps1 -Verbose
```

### Log Analysis
```powershell
# Analyze cleanup logs
.\scripts\analyze-logs.ps1 -LogFile "logs\cleanup-*.log"

# Generate cleanup report
.\scripts\generate-report.ps1 -Output "reports\cleanup-report.html"
```

## Contributing

### Pull Request Process
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Update documentation
7. Submit a pull request

### Code Review Checklist
- [ ] Code follows PowerShell best practices
- [ ] Functions have proper comment-based help
- [ ] Error handling is implemented
- [ ] Tests are included
- [ ] Documentation is updated
- [ ] No breaking changes without version bump

## Release Process

### Version Management
```powershell
# Update version in all files
.\scripts\update-version.ps1 -Version "1.1.0"

# Create release notes
.\scripts\generate-release-notes.ps1 -Version "1.1.0"

# Build release package
.\scripts\build-release.ps1 -Version "1.1.0"
```

### Release Checklist
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Version numbers updated
- [ ] Release notes generated
- [ ] Package built and tested
- [ ] GitHub release created
