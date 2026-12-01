# Changelog

All notable changes to Harbook Bot will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-01

### Added

#### Core Infrastructure
- **GitHub App identity**: Harbook Bot (App ID: 6000940)
  - Custom logo with Harbook branding
  - Scoped permissions: Contents, Pull Requests, Checks, Workflows
  - Webhook disabled (using GitHub Actions instead)
  - Installation restricted to Harbook organization only

#### Reusable Workflows (8)
- `code-quality.yml` - Multi-language linting and formatting checks
  - Python: Ruff
  - JavaScript/TypeScript: ESLint + Prettier
  - Go: gofmt + golangci-lint
  - Rust: cargo fmt + clippy
  - Java: Checkstyle + google-java-format
  - C#: dotnet format
  - PHP: PHP-CS-Fixer + PHPStan
  - Ruby: RuboCop
- `security-scan.yml` - Comprehensive security analysis
  - Trivy: vulnerabilities, misconfigurations, secrets
  - Hadolint: Dockerfile best practices
- `auto-fix.yml` - Automated code fixes with PR creation
  - Detects linting/formatting issues
  - Creates fix branch as Harbook Bot
  - Opens PR with proper identity
- `test-runner.yml` - Test execution with coverage reporting
  - Python: Pytest + pytest-cov
  - JavaScript: Jest/Vitest + c8
  - Go: go test + coverage
  - Rust: cargo test + tarpaulin
  - Java: JUnit + JaCoCo
  - C#: xUnit + coverlet
- `documentation.yml` - Documentation generation
  - MkDocs, Sphinx, TypeDoc, Javadoc support
  - Optional GitHub Pages deployment
- `release.yml` - Release automation
  - Semantic versioning
  - Changelog generation with git-cliff
  - Multi-platform publishing (npm, PyPI, crates.io, RubyGems)
- `dependency-update.yml` - Automated dependency updates
  - npm, pip, cargo, gem, composer support
  - Configurable update strategies
- `infrastructure-scan.yml` - IaC security scanning
  - Terraform: tfsec + checkov
  - Kubernetes: kube-score + Polaris
  - CloudFormation: cfn-lint + checkov
  - Helm: helm lint + kube-score

#### Composite Actions (10)
- `generate-bot-token` - GitHub App token generation
- `setup-python-env` - Python environment with caching
- `setup-node-env` - Node.js environment with npm/yarn/pnpm detection
- `setup-java-env` - Java with Maven/Gradle caching
- `setup-dotnet-env` - .NET SDK setup
- `setup-go-env` - Go with module caching
- `setup-rust-env` - Rust with cargo caching
- `setup-php-env` - PHP with Composer caching
- `setup-ruby-env` - Ruby with Bundler caching
- `notify` - Multi-channel notifications (Slack, Discord, Email)

#### Configuration Files (8)
- `config/ruff.toml` - Python linting rules
- `config/eslint.config.js` - JavaScript/TypeScript rules
- `config/prettier.config.js` - Code formatting rules
- `config/commitlint.config.js` - Conventional commit enforcement
- `config/trivy.yaml` - Security scanning configuration
- `config/security-rules.yaml` - Custom security policies
- `config/renovate.json` - Dependency update automation
- `.editorconfig` - Editor consistency settings

#### Documentation (6 files)
- `docs/ARCHITECTURE.md` - System design and data flow
- `docs/ADDING_NEW_LANGUAGE.md` - Guide for extending language support
- `docs/TROUBLESHOOTING.md` - Common issues and solutions
- `docs/SECURITY_MODEL.md` - Security architecture and practices
- `docs/WORKFLOWS_REFERENCE.md` - Complete workflow API reference
- `docs/BEST_PRACTICES.md` - Usage guidelines and recommendations

#### Templates
- `templates/repo-template/` - Complete repository starter template
  - README.md, LICENSE, .gitignore, .dockerignore
  - Dockerfile with security best practices
  - Makefile with common targets
  - Pre-configured Harbook Bot workflow

#### Examples (7 projects)
- `examples/python-fastapi/` - Python FastAPI REST API
- `examples/node-express/` - Node.js Express REST API
- `examples/go-gin/` - Go Gin REST API
- `examples/rust-actix/` - Rust Actix Web REST API
- `examples/java-spring/` - Java Spring Boot REST API
- `examples/dotnet-webapi/` - .NET 8 Minimal API
- `examples/monorepo/` - Multi-language monorepo with path filtering

#### Testing
- `tests/fixtures/python-sample/` - Python fixture with intentional issues
- `tests/fixtures/node-sample/` - JavaScript fixture with intentional issues
- `tests/integration/workflow-validation.yml` - Self-validation workflow

#### Scripts
- `scripts/setup-repo.sh` - Interactive repository setup
- `scripts/validate-workflows.sh` - Workflow and config validation
- `scripts/migrate-repo.sh` - Migration from standalone CI

#### Governance
- `CODEOWNERS` - Code ownership definitions
- `CONTRIBUTING.md` - Contribution guidelines
- `SECURITY.md` - Security policy and vulnerability reporting
- `.github/PULL_REQUEST_TEMPLATE/` - PR template
- `.github/ISSUE_TEMPLATE/` - Issue templates (bug, feature)
- `CHANGELOG.md` - This file

### Security
- GitHub App authentication with short-lived tokens (1 hour expiry)
- No long-lived credentials stored anywhere
- Private key stored in repository secrets only
- Minimal permissions: no admin, no organization-level access
- No AI/LLM integration: 100% deterministic tools
- Zero external API costs

### Design Decisions
- **No Webhook**: Using GitHub Actions triggers instead of webhook servers
- **No AI**: Using static analysis tools (Ruff, Trivy, Semgrep) instead of LLMs
- **No auto-merge**: Bot creates PRs but never merges to main
- **English only**: All code comments, PR descriptions, and logs in English
- **Private repository**: Reusable workflows only accessible within Harbook organization

---

## [Unreleased]

### Planned
- Matrix testing across multiple language versions
- Custom rules engine for repository-specific policies
- Centralized dashboard for repository health metrics
- Prometheus/Grafana metrics export
- Slack/Discord real-time notifications
- Kotlin support
- Swift support