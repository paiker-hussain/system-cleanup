# 📚 API Documentation

## Core Functions

### SystemCleanup.ps1

#### Parameters
| Parameter | Type | Description | Default |
|-----------|------|-------------|---------|
| `ConfigFile` | string | Path to configuration file | null |
| `Categories` | string[] | Specific cleanup categories | @() |
| `Silent` | switch | Run in silent mode | false |
| `LogFile` | string | Path to log file | "logs\cleanup-{date}.log" |

#### Examples
```powershell
# Basic usage
.\SystemCleanup.ps1

# With configuration
.\SystemCleanup.ps1 -ConfigFile ".\config\custom-config.json"

# Specific categories
.\SystemCleanup.ps1 -Categories @("TempFiles", "BrowserCache")

# Silent mode
.\SystemCleanup.ps1 -Silent -LogFile "C:\Logs\cleanup.log"
```

### QuickCleanup.ps1

#### Parameters
| Parameter | Type | Description | Default |
|-----------|------|-------------|---------|
| None | - | Simple cleanup with no parameters | - |

#### Examples
```powershell
# Quick cleanup
.\QuickCleanup.ps1
```

### Setup-CleanupScripts.ps1

#### Parameters
| Parameter | Type | Description | Default |
|-----------|------|-------------|---------|
| `InstallScheduledTask` | switch | Create scheduled task | false |
| `Frequency` | string | Task frequency (Daily/Weekly/Monthly) | "Weekly" |
| `Day` | string | Day of week for weekly task | "Monday" |
| `Time` | string | Time to run task (HH:MM) | "09:00" |

#### Examples
```powershell
# Basic setup
.\Setup-CleanupScripts.ps1

# With scheduled task
.\Setup-CleanupScripts.ps1 -InstallScheduledTask -Frequency Weekly -Day Monday -Time "09:00"
```

## Configuration Schema

### cleanup-config.json
```json
{
  "cleanup": {
    "tempFiles": true,
    "pythonCache": true,
    "browserCache": true,
    "windowsUpdates": true,
    "systemLogs": true,
    "recycleBin": true
  },
  "browsers": {
    "chrome": true,
    "firefox": true,
    "edge": true,
    "safari": false
  },
  "logging": {
    "enabled": true,
    "logFile": "logs\\cleanup-{date}.log",
    "verbose": true,
    "maxLogSize": "10MB"
  },
  "safety": {
    "dryRun": false,
    "backupBeforeCleanup": false,
    "confirmBeforeCleanup": false
  }
}
```

## Return Values

### SystemCleanup.ps1
- **Exit Code 0**: Success
- **Exit Code 1**: Error occurred
- **Return Value**: Estimated space freed (GB)

### QuickCleanup.ps1
- **Exit Code 0**: Success
- **Exit Code 1**: Error occurred
- **Return Value**: Estimated space freed (GB)

## Error Handling

### Common Error Codes
| Code | Description | Solution |
|------|-------------|----------|
| 1 | General error | Check logs for details |
| 2 | Permission denied | Run as Administrator |
| 3 | Configuration error | Validate config file |
| 4 | Path not found | Check file paths |

### Error Examples
```powershell
try {
    .\SystemCleanup.ps1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Cleanup failed with exit code $LASTEXITCODE"
    }
}
catch {
    Write-Error "Script execution failed: $($_.Exception.Message)"
}
```

## Logging

### Log Levels
- **Info**: General information
- **Warning**: Non-critical issues
- **Error**: Errors that don't stop execution
- **Success**: Successful operations

### Log Format
```
[2025-01-08 14:30:15] [Info] Starting cleanup process...
[2025-01-08 14:30:16] [Success] Temporary files cleaned
[2025-01-08 14:30:17] [Warning] Python not available
[2025-01-08 14:30:18] [Error] Failed to clean browser cache
```

## Performance

### Execution Time
- **QuickCleanup**: 1-3 minutes
- **SystemCleanup**: 2-5 minutes
- **CrossPlatform**: 3-7 minutes

### Resource Usage
- **Memory**: < 100MB
- **CPU**: Low (background)
- **Disk I/O**: Moderate during cleanup

## Security

### Safe Operations
- Only removes safe-to-delete files
- Preserves system integrity
- No personal data touched
- Detailed audit trail

### Permission Requirements
- **Standard User**: Basic cleanup
- **Administrator**: Full cleanup
- **System**: Windows Update cache

## Troubleshooting

### Common Issues
1. **PowerShell Execution Policy**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

2. **Permission Denied**
   ```powershell
   # Run as Administrator
   Start-Process PowerShell -Verb RunAs
   ```

3. **Configuration Errors**
   ```powershell
   # Validate configuration
   .\scripts\validate-config.ps1 -ConfigFile ".\config\cleanup-config.json"
   ```

### Debug Mode
```powershell
# Enable debug logging
$env:CLEANUP_DEBUG = "true"
.\SystemCleanup.ps1 -Verbose
```

## Integration

### PowerShell Modules
```powershell
# Import as module
Import-Module .\src\SystemCleanup.ps1

# Use functions directly
Clear-TemporaryFiles
Clear-BrowserCaches
```

### Scheduled Tasks
```powershell
# Create scheduled task
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File .\src\SystemCleanup.ps1"
$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 9am
Register-ScheduledTask -TaskName "System Cleanup" -Action $action -Trigger $trigger
```

### Group Policy
```powershell
# Deploy via Group Policy
.\scripts\deploy-gpo.ps1 -Target "OU=Computers,DC=company,DC=com"
```

## Examples

### Basic Usage
```powershell
# Simple cleanup
.\src\QuickCleanup.ps1

# Full cleanup with logging
.\src\SystemCleanup.ps1 -LogFile "C:\Logs\cleanup.log"
```

### Advanced Usage
```powershell
# Custom configuration
.\src\SystemCleanup.ps1 -ConfigFile ".\config\enterprise-config.json"

# Specific categories only
.\src\SystemCleanup.ps1 -Categories @("TempFiles", "PythonCache")

# Silent mode
.\src\SystemCleanup.ps1 -Silent
```

### Enterprise Deployment
```powershell
# Setup for enterprise
.\src\Setup-CleanupScripts.ps1 -InstallScheduledTask -Frequency Weekly

# Deploy to multiple machines
.\scripts\deploy-enterprise.ps1 -ComputerList "server1,server2,server3"
```

## Best Practices

### Configuration Management
- Use version control for configuration files
- Test configurations in non-production environments
- Document custom configurations

### Monitoring
- Set up log monitoring
- Monitor disk space before/after cleanup
- Track cleanup performance metrics

### Security
- Run with minimum required permissions
- Audit cleanup operations
- Backup critical data before cleanup

### Maintenance
- Update scripts regularly
- Monitor for new cleanup opportunities
- Review and update configurations
