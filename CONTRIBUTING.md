# 🤝 Contributing to Windows System Cleanup

Thank you for your interest in contributing to Windows System Cleanup! This document provides guidelines and information for contributors.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Contributing Guidelines](#contributing-guidelines)
- [Pull Request Process](#pull-request-process)
- [Code Standards](#code-standards)
- [Testing](#testing)
- [Documentation](#documentation)
- [Release Process](#release-process)

## 📜 Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](https://www.contributor-covenant.org/version/2/1/code_of_conduct/). By participating, you agree to uphold this code.

### Our Pledge
- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on what's best for the community
- Show empathy towards other community members

## 🚀 Getting Started

### Prerequisites
- **PowerShell 5.1+** or **PowerShell Core 7+**
- **Git** for version control
- **Visual Studio Code** with PowerShell extension (recommended)
- **Windows 10/11** for testing

### Fork and Clone
```powershell
# Fork the repository on GitHub, then clone your fork
git clone https://github.com/YOUR_USERNAME/windows-cleanup.git
cd windows-cleanup

# Add upstream remote
git remote add upstream https://github.com/yourusername/windows-cleanup.git
```

## 🛠️ Development Setup

### 1. Install Development Dependencies
```powershell
# Install PSScriptAnalyzer for code quality
Install-Module -Name PSScriptAnalyzer -Force -Scope CurrentUser

# Install Pester for testing
Install-Module -Name Pester -Force -Scope CurrentUser

# Install PSCodeCoverage for test coverage
Install-Module -Name PSCodeCoverage -Force -Scope CurrentUser
```

### 2. Verify Setup
```powershell
# Run setup verification
.\scripts\verify-setup.ps1

# Run tests to ensure everything works
.\scripts\test.ps1
```

### 3. Development Environment
```powershell
# Create development branch
git checkout -b feature/your-feature-name

# Make your changes
# ... edit files ...

# Run tests
.\scripts\test.ps1

# Run code quality checks
Invoke-ScriptAnalyzer -Path .\src\ -Recurse
```

## 📝 Contributing Guidelines

### Types of Contributions
- **Bug Fixes** - Fix existing issues
- **New Features** - Add new cleanup capabilities
- **Documentation** - Improve documentation
- **Tests** - Add or improve tests
- **Performance** - Optimize existing code
- **Cross-Platform** - Add macOS/Linux support

### Contribution Process
1. **Check Issues** - Look for existing issues or create new ones
2. **Fork Repository** - Create your own fork
3. **Create Branch** - Use descriptive branch names
4. **Make Changes** - Follow coding standards
5. **Test Changes** - Ensure all tests pass
6. **Submit PR** - Create pull request with description

### Branch Naming
- `feature/description` - New features
- `bugfix/description` - Bug fixes
- `docs/description` - Documentation updates
- `test/description` - Test improvements
- `refactor/description` - Code refactoring

## 🔄 Pull Request Process

### Before Submitting
- [ ] Code follows PowerShell best practices
- [ ] All tests pass
- [ ] Code is properly documented
- [ ] No breaking changes (or clearly documented)
- [ ] Updated documentation if needed
- [ ] Added tests for new functionality

### PR Template
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement
- [ ] Code refactoring

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes
```

### Review Process
1. **Automated Checks** - CI/CD pipeline runs tests
2. **Code Review** - Maintainers review code
3. **Testing** - Manual testing if needed
4. **Approval** - Maintainer approves changes
5. **Merge** - Changes merged to main branch

## 📏 Code Standards

### PowerShell Best Practices
```powershell
# Use PascalCase for functions and variables
function Remove-DirectoryContents {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateScript({Test-Path $_})]
        [string]$Path
    )
    
    try {
        # Implementation
    }
    catch {
        Write-Error "Failed: $($_.Exception.Message)"
        throw
    }
}
```

### Code Quality Rules
- **Comment-based help** for all functions
- **Parameter validation** for all parameters
- **Error handling** with try-catch blocks
- **Consistent naming** conventions
- **No hardcoded values** - use configuration
- **Logging** for important operations

### File Organization
```
src/
├── SystemCleanup.ps1           # Main cleanup script
├── QuickCleanup.ps1            # Simple cleanup script
├── CrossPlatform-Cleanup.ps1   # Cross-platform version
└── Setup-CleanupScripts.ps1    # Setup automation
```

## 🧪 Testing

### Test Categories
- **Unit Tests** - Test individual functions
- **Integration Tests** - Test complete workflows
- **Performance Tests** - Test performance characteristics
- **Cross-Platform Tests** - Test platform compatibility

### Running Tests
```powershell
# Run all tests
.\scripts\test.ps1

# Run specific test category
.\scripts\test.ps1 -Category "Unit"

# Run with coverage
.\scripts\test.ps1 -Coverage
```

### Writing Tests
```powershell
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

## 📚 Documentation

### Documentation Types
- **README.md** - Main project documentation
- **API.md** - API reference
- **development.md** - Development guide
- **troubleshooting.md** - Troubleshooting guide
- **deployment.md** - Deployment guide

### Documentation Standards
- Use clear, concise language
- Include code examples
- Update with code changes
- Follow markdown best practices
- Include screenshots for GUI features

### Updating Documentation
```powershell
# Generate documentation
.\scripts\generate-docs.ps1

# Validate documentation
.\scripts\validate-docs.ps1
```

## 🚀 Release Process

### Version Numbering
- **Major** (1.0.0) - Breaking changes
- **Minor** (1.1.0) - New features
- **Patch** (1.0.1) - Bug fixes

### Release Checklist
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Version numbers updated
- [ ] Changelog updated
- [ ] Release notes generated
- [ ] Package built and tested

### Release Steps
```powershell
# Update version
.\scripts\update-version.ps1 -Version "1.1.0"

# Generate release notes
.\scripts\generate-release-notes.ps1 -Version "1.1.0"

# Build release
.\scripts\build.ps1 -Configuration "Release" -Version "1.1.0"
```

## 🐛 Bug Reports

### Before Reporting
1. Check existing issues
2. Search closed issues
3. Test with latest version
4. Check documentation

### Bug Report Template
```markdown
## Bug Description
Brief description of the bug

## Steps to Reproduce
1. Step one
2. Step two
3. Step three

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Environment
- OS: Windows 10/11
- PowerShell Version: 5.1/7.x
- Script Version: 1.0.0

## Additional Information
Any other relevant information
```

## 💡 Feature Requests

### Feature Request Template
```markdown
## Feature Description
Brief description of the feature

## Use Case
Why is this feature needed?

## Proposed Solution
How should this feature work?

## Alternatives
Other ways to solve this problem

## Additional Information
Any other relevant information
```

## 🏷️ Labels

### Issue Labels
- `bug` - Bug reports
- `enhancement` - Feature requests
- `documentation` - Documentation issues
- `good first issue` - Good for newcomers
- `help wanted` - Community help needed
- `priority: high` - High priority
- `priority: medium` - Medium priority
- `priority: low` - Low priority

### PR Labels
- `ready for review` - Ready for maintainer review
- `needs testing` - Requires manual testing
- `breaking change` - Contains breaking changes
- `documentation` - Documentation changes
- `tests` - Test changes

## 📞 Getting Help

### Community Support
- **GitHub Discussions** - General questions
- **GitHub Issues** - Bug reports and feature requests
- **Email** - support@windows-cleanup.com

### Development Help
- **Development Guide** - [docs/development.md](docs/development.md)
- **API Documentation** - [docs/API.md](docs/API.md)
- **Code Examples** - Check existing code

## 🙏 Recognition

### Contributors
We recognize all contributors who help improve this project:
- Code contributors
- Documentation contributors
- Test contributors
- Bug reporters
- Feature requesters

### Hall of Fame
- **Core Contributors** - Regular contributors
- **Bug Hunters** - Found and reported bugs
- **Documentation Heroes** - Improved documentation
- **Test Champions** - Added comprehensive tests

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as the project (MIT License).

---

**Thank you for contributing to Windows System Cleanup! 🎉**
