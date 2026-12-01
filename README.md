# Harbook Engineering Bot

Centralized automation system for all Harbook repositories.

## Overview

Harbook Bot provides reusable GitHub Actions workflows for:
- Code quality checks (Ruff, ESLint, TypeScript)
- Security scanning (Trivy, Hadolint)
- Auto-fix capabilities (formatting, linting fixes)
- Test execution (Pytest, Vitest, Jest)

## Architecture

```
Harbook-Bot/ (this repo)
├── Reusable Workflows (centralized logic)
├── Configuration Files (standardized rules)
└── Documentation

Other Repositories
├── .github/workflows/harbook-bot.yml
└── Calls reusable workflows from Harbook-Bot
```

## Available Workflows

### 1. Code Quality (`code-quality.yml`)
Runs language-specific linting and formatting checks:
- **Python**: Ruff (linting + formatting)
- **JavaScript/TypeScript**: ESLint + Prettier
- **Go**: gofmt + golangci-lint
- **Rust**: cargo fmt + clippy

### 2. Security Scan (`security-scan.yml`)
Comprehensive security analysis:
- **Trivy**: Vulnerabilities, misconfigurations, secrets
- **Hadolint**: Dockerfile best practices
- **Dependency check**: Known vulnerable packages

### 3. Auto Fix (`auto-fix.yml`)
Automated code fixes:
- Detects linting/formatting issues
- Creates a new branch with fixes
- Opens a Pull Request as Harbook Bot

### 4. Test Runner (`test-runner.yml`)
Executes test suites:
- **Python**: Pytest
- **JavaScript**: Vitest / Jest
- **Go**: go test
- **Rust**: cargo test

## Usage

See [USAGE.md](USAGE.md) for detailed integration instructions.

## Configuration

All configuration files are in the `config/` directory:
- `ruff.toml` - Python linting rules
- `trivy.yaml` - Security scanning configuration
- `security-rules.yaml` - Custom security policies

## Maintenance

Updates to this repository automatically apply to all calling repositories.

## Support

For issues or questions, contact the Harbook engineering team.