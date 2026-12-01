# Workflows Reference

Complete reference for all Harbook Bot reusable workflows.

## Overview

Harbook Bot provides 8 reusable workflows that can be called from any repository in the Harbook organization.

| Workflow | Purpose | Typical Duration |
|----------|---------|------------------|
| `code-quality.yml` | Linting and formatting | 2-3 minutes |
| `security-scan.yml` | Vulnerability scanning | 3-5 minutes |
| `auto-fix.yml` | Automated fixes | 2-3 minutes |
| `test-runner.yml` | Test execution | 3-10 minutes |
| `documentation.yml` | Documentation generation | 2-5 minutes |
| `release.yml` | Release automation | 5-15 minutes |
| `dependency-update.yml` | Dependency updates | 3-10 minutes |
| `infrastructure-scan.yml` | IaC scanning | 2-5 minutes |

---

## 1. Code Quality Workflow

**File**: `.github/workflows/code-quality.yml`

**Purpose**: Run language-specific linting and formatting checks.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `language` | string | No | `python` | Programming language |
| `python-version` | string | No | `3.12` | Python version |
| `node-version` | string | No | `20` | Node.js version |
| `ruff-config-path` | string | No | `config/ruff.toml` | Ruff config path |

### Supported Languages

- **Python**: Ruff (linting + formatting)
- **JavaScript**: ESLint + Prettier
- **TypeScript**: ESLint + Prettier + TypeScript compiler
- **Go**: gofmt + golangci-lint
- **Rust**: cargo fmt + clippy
- **Java**: Checkstyle + google-java-format
- **C#**: dotnet format + StyleCop
- **PHP**: PHP-CS-Fixer + PHPStan
- **Ruby**: RuboCop

### Example Usage

```yaml
jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
      python-version: "3.12"
    secrets:
      HARBOOK_APP_ID: ${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}
```

### Exit Codes

| Code | Meaning |
|------|---------|
| 0 | All checks passed |
| 1 | Linting errors found |
| 2 | Formatting errors found |
| 3 | Setup failed |

---

## 2. Security Scan Workflow

**File**: `.github/workflows/security-scan.yml`

**Purpose**: Comprehensive security analysis including vulnerabilities, misconfigurations, and secrets.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `dockerfile-path` | string | No | `Dockerfile` | Path to Dockerfile |
| `scan-image` | boolean | No | `true` | Build and scan Docker image |
| `image-name` | string | No | `app` | Docker image name |
| `severity` | string | No | `HIGH,CRITICAL` | Severity levels to check |
| `ignore-unfixed` | boolean | No | `true` | Ignore unfixed vulnerabilities |
| `exit-code` | string | No | `1` | Exit code on findings |

### Scanners Used

1. **Trivy**:
   - File system scan (vulnerabilities, secrets, misconfigurations)
   - Docker image scan (OS packages, language packages)

2. **Hadolint**:
   - Dockerfile best practices
   - Security misconfigurations

### Example Usage

```yaml
jobs:
  security-scan:
    uses: Harbook/Harbook-Bot/.github/workflows/security-scan.yml@main
    with:
      dockerfile-path: "Dockerfile"
      scan-image: true
      image-name: "my-app"
      severity: "HIGH,CRITICAL"
```

### Output

- **Table format**: Human-readable findings
- **SARIF format**: Machine-readable (for GitHub Security tab)
- **Exit code**: 1 if findings above threshold

---

## 3. Auto Fix Workflow

**File**: `.github/workflows/auto-fix.yml`

**Purpose**: Automatically fix linting and formatting issues, create PR with fixes.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `language` | string | No | `python` | Programming language |
| `branch-prefix` | string | No | `harbook-bot/auto-fix` | Branch name prefix |
| `labels` | string | No | `automated pr, code quality` | PR labels |
| `python-version` | string | No | `3.12` | Python version |
| `node-version` | string | No | `20` | Node.js version |

### Auto-Fix Capabilities

| Language | Tools | Fixes |
|----------|-------|-------|
| Python | Ruff | Import sorting, formatting, linting |
| JavaScript | ESLint + Prettier | Formatting, linting |
| TypeScript | ESLint + Prettier | Formatting, linting |
| Go | gofmt | Formatting |
| Rust | cargo fmt | Formatting |
| Java | google-java-format | Formatting |
| C# | dotnet format | Formatting |
| PHP | PHP-CS-Fixer | Formatting, linting |
| Ruby | RuboCop | Formatting, linting |

### Example Usage

```yaml
jobs:
  auto-fix:
    uses: Harbook/Harbook-Bot/.github/workflows/auto-fix.yml@main
    with:
      language: python
      branch-prefix: "harbook-bot/auto-fix"
      labels: "automated pr, code quality"
    secrets:
      HARBOOK_APP_ID: ${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}
```

### PR Creation

- **Author**: Harbook Bot
- **Committer**: Harbook Bot
- **Branch**: `harbook-bot/auto-fix-{run_id}`
- **Title**: `🤖 [Harbook Bot] Auto-fix code quality issues`
- **Labels**: As specified in inputs

---

## 4. Test Runner Workflow

**File**: `.github/workflows/test-runner.yml`

**Purpose**: Execute test suites and report results.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `language` | string | No | `python` | Programming language |
| `test-command` | string | No | `pytest -v` | Command to run tests |
| `coverage` | boolean | No | `false` | Enable coverage reporting |
| `python-version` | string | No | `3.12` | Python version |
| `node-version` | string | No | `20` | Node.js version |

### Supported Test Frameworks

| Language | Framework | Coverage Tool |
|----------|-----------|---------------|
| Python | Pytest | pytest-cov |
| JavaScript | Jest, Vitest | c8, istanbul |
| TypeScript | Jest, Vitest | c8, istanbul |
| Go | go test | go tool cover |
| Rust | cargo test | cargo-tarpaulin |
| Java | JUnit | JaCoCo |
| C# | xUnit, NUnit | coverlet |
| PHP | PHPUnit | PCOV, Xdebug |
| Ruby | RSpec | SimpleCov |

### Example Usage

```yaml
jobs:
  tests:
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: python
      test-command: "pytest -v tests/"
      coverage: true
```

### Artifacts

- **Coverage reports**: HTML and XML formats
- **Test results**: JUnit XML format
- **Logs**: Full test output

---

## 5. Documentation Workflow

**File**: `.github/workflows/documentation.yml`

**Purpose**: Generate and deploy documentation.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `generator` | string | No | `mkdocs` | Documentation generator |
| `output-dir` | string | No | `site` | Output directory |
| `deploy-github-pages` | boolean | No | `false` | Deploy to GitHub Pages |
| `python-version` | string | No | `3.12` | Python version |
| `node-version` | string | No | `20` | Node.js version |

### Supported Generators

| Generator | Language | Features |
|-----------|----------|----------|
| MkDocs | Python | Material theme, auto-docs |
| Sphinx | Python | Auto-docs, cross-references |
| TypeDoc | TypeScript | API documentation |
| Javadoc | Java | Standard Java docs |

### Example Usage

```yaml
jobs:
  docs:
    uses: Harbook/Harbook-Bot/.github/workflows/documentation.yml@main
    with:
      generator: mkdocs
      deploy-github-pages: true
```

---

## 6. Release Workflow

**File**: `.github/workflows/release.yml`

**Purpose**: Automate release process including versioning, changelog, and publishing.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `release-type` | string | No | `auto` | Release type (major, minor, patch, auto) |
| `package-manager` | string | No | `npm` | Package manager |
| `generate-changelog` | boolean | No | `true` | Generate changelog |
| `create-github-release` | boolean | No | `true` | Create GitHub release |

### Supported Package Managers

| Manager | Platform | Publishing |
|---------|----------|------------|
| npm | Node.js | npmjs.com |
| pypi | Python | pypi.org |
| cargo | Rust | crates.io |
| gem | Ruby | rubygems.org |
| maven | Java | Maven Central |
| gradle | Java | Maven Central |

### Required Secrets

| Secret | Purpose |
|--------|---------|
| `PYPI_TOKEN` | PyPI authentication |
| `NPM_TOKEN` | npm authentication |
| `CARGO_TOKEN` | crates.io authentication |
| `RUBYGEMS_TOKEN` | RubyGems authentication |

### Example Usage

```yaml
jobs:
  release:
    uses: Harbook/Harbook-Bot/.github/workflows/release.yml@main
    with:
      package-manager: pypi
      generate-changelog: true
    secrets:
      HARBOOK_APP_ID: ${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}
      PYPI_TOKEN: ${{ secrets.PYPI_TOKEN }}
```

---

## 7. Dependency Update Workflow

**File**: `.github/workflows/dependency-update.yml`

**Purpose**: Update dependencies and create PRs with updates.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `package-manager` | string | No | `npm` | Package manager |
| `update-strategy` | string | No | `minor` | Update strategy |
| `schedule` | string | No | `weekly` | Update schedule |

### Update Strategies

| Strategy | Description |
|----------|-------------|
| `patch` | Only patch updates (1.0.0 → 1.0.1) |
| `minor` | Minor and patch updates (1.0.0 → 1.1.0) |
| `major` | All updates including major (1.0.0 → 2.0.0) |
| `all` | Update all dependencies |

### Example Usage

```yaml
jobs:
  update-deps:
    uses: Harbook/Harbook-Bot/.github/workflows/dependency-update.yml@main
    with:
      package-manager: npm
      update-strategy: minor
```

---

## 8. Infrastructure Scan Workflow

**File**: `.github/workflows/infrastructure-scan.yml`

**Purpose**: Scan infrastructure-as-code for security issues.

### Inputs

| Input | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `terraform-enabled` | boolean | No | `false` | Scan Terraform files |
| `kubernetes-enabled` | boolean | No | `false` | Scan Kubernetes manifests |
| `cloudformation-enabled` | boolean | No | `false` | Scan CloudFormation templates |
| `helm-enabled` | boolean | No | `false` | Scan Helm charts |
| `severity` | string | No | `HIGH,CRITICAL` | Severity levels |

### Scanners Used

| IaC Type | Scanner | Purpose |
|----------|---------|---------|
| Terraform | tfsec, checkov | Security best practices |
| Kubernetes | kube-score, Polaris | Pod security, best practices |
| CloudFormation | cfn-lint, checkov | Template validation |
| Helm | helm lint, kube-score | Chart validation |

### Example Usage

```yaml
jobs:
  infra-scan:
    uses: Harbook/Harbook-Bot/.github/workflows/infrastructure-scan.yml@main
    with:
      terraform-enabled: true
      kubernetes-enabled: true
```

---

## Combining Workflows

### Complete CI/CD Pipeline

```yaml
name: Complete Pipeline

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
    secrets: inherit

  security-scan:
    uses: Harbook/Harbook-Bot/.github/workflows/security-scan.yml@main
    with:
      scan-image: true

  auto-fix:
    uses: Harbook/Harbook-Bot/.github/workflows/auto-fix.yml@main
    with:
      language: python
    secrets: inherit

  tests:
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: python
      coverage: true

  docs:
    needs: [code-quality, tests]
    if: github.ref == 'refs/heads/main'
    uses: Harbook/Harbook-Bot/.github/workflows/documentation.yml@main
    with:
      generator: mkdocs
      deploy-github-pages: true

  release:
    needs: [code-quality, security-scan, tests]
    if: startsWith(github.ref, 'refs/tags/v')
    uses: Harbook/Harbook-Bot/.github/workflows/release.yml@main
    with:
      package-manager: pypi
    secrets: inherit
```

### Conditional Execution

```yaml
jobs:
  code-quality:
    if: github.event_name == 'pull_request'
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
    secrets: inherit

  release:
    if: startsWith(github.ref, 'refs/tags/v')
    uses: Harbook/Harbook-Bot/.github/workflows/release.yml@main
    with:
      package-manager: pypi
    secrets: inherit
```

### Matrix Strategy

```yaml
jobs:
  test:
    strategy:
      matrix:
        language: [python, javascript, go]
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: ${{ matrix.language }}
```

---

## Best Practices

### 1. Use `secrets: inherit`

Instead of manually passing secrets:
```yaml
# Good
jobs:
  workflow:
    uses: org/repo/.github/workflows/workflow.yml@main
    secrets: inherit

# Avoid
jobs:
  workflow:
    uses: org/repo/.github/workflows/workflow.yml@main
    secrets:
      SECRET_1: ${{ secrets.SECRET_1 }}
      SECRET_2: ${{ secrets.SECRET_2 }}
```

### 2. Pin Workflow Versions

```yaml
# Good - Pin to specific version
uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@v1.2.3

# Acceptable - Pin to branch
uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main

# Avoid - No version
uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml
```

### 3. Use Concurrency Control

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

### 4. Set Timeouts

```yaml
jobs:
  test:
    timeout-minutes: 30
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: python
```

---

## Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues and solutions.