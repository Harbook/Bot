# Harbook Bot Architecture

## Overview

Harbook Bot is a centralized automation system built on GitHub's reusable workflows and composite actions architecture. This document describes the system's design, components, and data flow.

## Design Principles

1. **Centralization**: All automation logic lives in one repository
2. **Reusability**: Workflows are called, not duplicated
3. **Extensibility**: Adding new languages or tools requires minimal changes
4. **Security**: Least-privilege permissions by default
5. **Observability**: Comprehensive logging and reporting
6. **Cost Efficiency**: Zero paid dependencies, 100% open source

## System Components

```
┌─────────────────────────────────────────────────────────────┐
│                    Harbook Bot System                        │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────┐      ┌──────────────────┐            │
│  │  GitHub App      │      │  Reusable        │            │
│  │  (Identity)      │◄────►│  Workflows       │            │
│  │  harbook-bot     │      │  (Logic Layer)   │            │
│  └──────────────────┘      └──────────────────┘            │
│           │                         │                        │
│           ▼                         ▼                        │
│  ┌──────────────────┐      ┌──────────────────┐            │
│  │  Composite       │      │  Configuration   │            │
│  │  Actions         │      │  Files           │            │
│  │  (Building       │      │  (Rules &        │            │
│  │   Blocks)        │      │   Policies)      │            │
│  └──────────────────┘      └──────────────────┘            │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│              Calling Repositories                            │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │PdfService│  │ Frontend │  │  Backend │  │   ...    │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. GitHub App (Identity Layer)

The GitHub App provides the bot's identity across all repositories.

**Responsibilities:**
- Authentication and authorization
- Token generation for API calls
- Identity in commits and PRs
- Permission management

**Key Files:**
- App ID: stored in `HARBOOK_APP_ID` secret
- Private Key: stored in `HARBOOK_APP_PRIVATE_KEY` secret
- Logo: Harbook brand logo
- Permissions: Minimal required (Contents, PRs, Checks, Workflows)

### 2. Reusable Workflows (Logic Layer)

Workflows define the automation logic and are called by repositories.

**Available Workflows:**

| Workflow | Purpose | Trigger |
|----------|---------|---------|
| `code-quality.yml` | Linting and formatting | PR/Push |
| `security-scan.yml` | Vulnerability scanning | PR/Push |
| `auto-fix.yml` | Automated fixes | PR/Push |
| `test-runner.yml` | Test execution | PR/Push |
| `documentation.yml` | Docs generation | Push to main |
| `release.yml` | Release automation | Tag push |
| `dependency-update.yml` | Dependency updates | Schedule |
| `infrastructure-scan.yml` | IaC scanning | PR/Push |

**Workflow Pattern:**
```yaml
on:
  workflow_call:
    inputs:
      # Configuration inputs
    secrets:
      # Required secrets
jobs:
  job-name:
    steps:
      - uses: composite-action
      - run: command
```

### 3. Composite Actions (Building Blocks)

Composite actions encapsulate reusable logic within workflows.

**Available Actions:**

| Action | Purpose |
|--------|---------|
| `generate-bot-token` | Create installation token |
| `setup-python-env` | Python environment setup |
| `setup-node-env` | Node.js environment setup |
| `setup-java-env` | Java environment setup |
| `setup-dotnet-env` | .NET environment setup |
| `setup-go-env` | Go environment setup |
| `setup-rust-env` | Rust environment setup |
| `setup-php-env` | PHP environment setup |
| `setup-ruby-env` | Ruby environment setup |
| `notify` | Send notifications |

**Action Pattern:**
```yaml
name: 'Action Name'
description: 'Description'
inputs:
  input-name:
    description: 'Input description'
    required: true
outputs:
  output-name:
    description: 'Output description'
    value: ${{ steps.step-id.outputs.output }}
runs:
  using: 'composite'
  steps:
    - id: step-id
      shell: bash
      run: command
```

### 4. Configuration Files (Rules Layer)

Configuration files define the rules and policies applied across repositories.

**Configuration Files:**

| File | Purpose |
|------|---------|
| `ruff.toml` | Python linting rules |
| `eslint.config.js` | JavaScript/TypeScript rules |
| `prettier.config.js` | Code formatting rules |
| `commitlint.config.js` | Commit message rules |
| `trivy.yaml` | Security scanning rules |
| `security-rules.yaml` | Custom security policies |
| `renovate.json` | Dependency update rules |
| `.editorconfig` | Editor settings |

## Data Flow

### Pull Request Flow

```
1. Developer opens PR
         │
         ▼
2. GitHub triggers workflow_call
         │
         ▼
3. Harbook Bot receives event
         │
         ├─► code-quality.yml
         │        │
         │        ├─► setup-{lang}-env
         │        ├─► Run linter
         │        └─► Report results
         │
         ├─► security-scan.yml
         │        │
         │        ├─► Run Trivy
         │        ├─► Run Hadolint
         │        └─► Report findings
         │
         ├─► auto-fix.yml
         │        │
         │        ├─► Detect issues
         │        ├─► Apply fixes
         │        └─► Create fix PR
         │
         └─► test-runner.yml
                  │
                  ├─► setup-{lang}-env
                  ├─► Run tests
                  └─► Report coverage
```

### Auto-Fix Flow

```
1. PR has linting issues
         │
         ▼
2. auto-fix.yml detects issues
         │
         ▼
3. Generate bot token
         │
         ▼
4. Apply fixes (ruff, eslint, etc.)
         │
         ▼
5. Check if changes exist
         │
         ├─► No changes: Exit
         │
         └─► Changes exist:
                  │
                  ▼
            6. Create new branch
                  │
                  ▼
            7. Commit changes as Harbook Bot
                  │
                  ▼
            8. Open PR with fixes
                  │
                  ▼
            9. Notify team (optional)
```

## Security Model

### Authentication

- GitHub App uses JWT for authentication
- Installation tokens are short-lived (1 hour)
- Private key stored in repository secrets
- No long-lived credentials

### Authorization

- Minimal permissions by default
- Each workflow declares required permissions
- No admin or organization-level access
- Repository-level access only

### Secret Management

- All secrets stored in GitHub Secrets
- No secrets in code or logs
- Regular rotation recommended
- Scoped to specific repositories

## Extensibility

### Adding a New Language

See [ADDING_NEW_LANGUAGE.md](ADDING_NEW_LANGUAGE.md) for detailed instructions.

**Quick Overview:**
1. Create composite action: `.github/actions/setup-{lang}-env/action.yml`
2. Update workflows to support new language
3. Add configuration file: `config/{lang}-config.*`
4. Update documentation
5. Add example project

### Adding a New Tool

1. Add tool installation to relevant composite action
2. Create new workflow or update existing one
3. Add configuration file
4. Update documentation

## Monitoring and Observability

### Workflow Runs

All workflow runs are visible in:
- Repository Actions tab
- Harbook Bot repository Actions tab
- GitHub API

### Metrics

Track these metrics:
- Workflow success/failure rate
- Average execution time
- Auto-fix PR creation rate
- Security findings count
- Test coverage trends

### Alerts

Configure alerts for:
- Workflow failures
- Security findings
- Dependency vulnerabilities
- Test failures

## Performance Considerations

### Caching

- pip cache for Python
- npm/yarn/pnpm cache for Node.js
- Maven/Gradle cache for Java
- Cargo cache for Rust
- Go module cache

### Concurrency

```yaml
concurrency:
  group: workflow-${{ github.ref }}
  cancel-in-progress: true
```

### Parallel Jobs

Workflows run jobs in parallel when possible:
- Code quality and security scan run simultaneously
- Tests run in parallel with other checks

## Cost Analysis

### GitHub Actions Minutes

- Public repositories: Free
- Private repositories: 2,000 minutes/month (Free plan)

### Optimization Strategies

1. Use caching to reduce build time
2. Run only necessary checks
3. Use `paths` filter for targeted workflows
4. Cancel redundant runs

### Estimated Costs

For a typical repository:
- Code quality: ~2 minutes
- Security scan: ~3 minutes
- Auto-fix: ~2 minutes
- Tests: ~3 minutes
- **Total per PR**: ~10 minutes

For 100 PRs/month: ~1,000 minutes (within free tier)

## Future Enhancements

### Planned Features

1. **Matrix Testing**: Test across multiple language versions
2. **Custom Rules Engine**: Allow repositories to define custom rules
3. **Dashboard**: Centralized view of all repository health
4. **Slack/Discord Integration**: Real-time notifications
5. **Metrics Export**: Export metrics to Prometheus/Grafana

### Roadmap

- Q1 2026: Matrix testing support
- Q2 2026: Custom rules engine
- Q3 2026: Dashboard and metrics
- Q4 2026: Advanced notifications

## References

- [GitHub Reusable Workflows](https://docs.github.com/en/actions/using-workflows/reusing-workflows)
- [GitHub Composite Actions](https://docs.github.com/en/actions/creating-actions/creating-a-composite-action)
- [GitHub Apps](https://docs.github.com/en/apps/creating-github-apps)
- [GitHub Actions Best Practices](https://docs.github.com/en/actions/learn-github-actions/usage-limits-billing-and-administration)