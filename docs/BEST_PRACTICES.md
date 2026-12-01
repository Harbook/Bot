# Best Practices

This guide covers best practices for using Harbook Bot effectively.

## Workflow Design

### 1. Keep Workflows Focused

**Good**: Single responsibility per workflow
```yaml
# code-quality.yml - Only linting and formatting
jobs:
  lint:
    steps:
      - run: ruff check .
      - run: ruff format --check .
```

**Bad**: Multiple responsibilities
```yaml
# Don't do this
jobs:
  everything:
    steps:
      - run: ruff check .
      - run: pytest
      - run: trivy fs .
      - run: docker build .
```

### 2. Use Meaningful Names

**Good**:
```yaml
jobs:
  code-quality-check:
    name: "Code Quality - Python"
    
  security-vulnerability-scan:
    name: "Security Scan - Trivy"
```

**Bad**:
```yaml
jobs:
  job1:
    name: "Job 1"
```

### 3. Add Descriptive Comments

```yaml
# This job runs Python linting and formatting checks
# It uses Ruff for fast, reliable code quality analysis
jobs:
  code-quality:
    steps:
      # Checkout code first
      - uses: actions/checkout@v4
      
      # Setup Python with caching for faster builds
      - uses: actions/setup-python@v5
        with:
          cache: 'pip'
```

## Security

### 1. Minimal Permissions

```yaml
# Good - Only what's needed
permissions:
  contents: read
  pull-requests: write

# Bad - Over-permissioned
permissions: write-all
```

### 2. Never Log Secrets

```yaml
# Bad - Exposes secret
- run: echo "Token is ${{ secrets.TOKEN }}"

# Good - Masked automatically
- run: echo "Token is $TOKEN"
  env:
    TOKEN: ${{ secrets.TOKEN }}
```

### 3. Use Short-Lived Tokens

```yaml
# Good - Token expires in 1 hour
- uses: actions/create-github-app-token@v1
  with:
    app-id: ${{ secrets.APP_ID }}
    private-key: ${{ secrets.PRIVATE_KEY }}

# Bad - Long-lived personal access token
- uses: some-action
  with:
    token: ${{ secrets.PAT }}  # Never expires
```

## Performance

### 1. Enable Caching

```yaml
# Python
- uses: actions/setup-python@v5
  with:
    cache: 'pip'

# Node.js
- uses: actions/setup-node@v4
  with:
    cache: 'npm'

# Go
- uses: actions/setup-go@v5
  with:
    cache: true
```

### 2. Use Concurrency Control

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

### 3. Run Jobs in Parallel

```yaml
# Good - Parallel execution
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - run: ruff check .
  
  test:
    runs-on: ubuntu-latest
    steps:
      - run: pytest

# Bad - Sequential when not needed
jobs:
  lint-and-test:
    runs-on: ubuntu-latest
    steps:
      - run: ruff check .
      - run: pytest
```

### 4. Use Path Filters

```yaml
on:
  push:
    paths:
      - 'src/**'
      - 'tests/**'
      - '.github/workflows/**'
```

## Maintainability

### 1. Use Reusable Workflows

```yaml
# Good - Centralized logic
jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python

# Bad - Duplicated logic
jobs:
  code-quality:
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
      - run: pip install ruff
      - run: ruff check .
```

### 2. Use Composite Actions

```yaml
# Good - Reusable setup
- uses: Harbook/Harbook-Bot/.github/actions/setup-python-env@main
  with:
    python-version: "3.12"

# Bad - Repeated setup
- uses: actions/setup-python@v5
  with:
    python-version: "3.12"
- run: pip install --upgrade pip
- run: pip install -r requirements.txt
- run: pip install ruff pytest
```

### 3. Document Inputs and Outputs

```yaml
on:
  workflow_call:
    inputs:
      language:
        description: 'Programming language to check'
        required: true
        type: string
        default: 'python'
    outputs:
      result:
        description: 'Check result (pass/fail)'
        value: ${{ jobs.check.outputs.result }}
```

## Testing

### 1. Test Locally First

```bash
# Use act to test workflows locally
act -j code-quality

# Test with specific event
act pull_request -j security-scan
```

### 2. Use Test Repositories

Create test repositories for:
- New workflow features
- Configuration changes
- Breaking changes

### 3. Validate Workflow Syntax

```bash
# Install actionlint
brew install actionlint

# Validate all workflows
actionlint .github/workflows/*.yml
```

## Error Handling

### 1. Use continue-on-error Appropriately

```yaml
# Good - Continue on non-critical errors
- name: Run optional checks
  run: optional-check.sh
  continue-on-error: true

# Bad - Hide critical errors
- name: Run tests
  run: pytest
  continue-on-error: true  # Don't do this!
```

### 2. Set Timeouts

```yaml
jobs:
  test:
    timeout-minutes: 30
    steps:
      - run: pytest
```

### 3. Handle Failures Gracefully

```yaml
steps:
  - name: Run tests
    id: tests
    run: pytest
    continue-on-error: true
  
  - name: Notify on failure
    if: steps.tests.outcome == 'failure'
    run: |
      echo "Tests failed, sending notification"
      # Send notification
```

## Documentation

### 1. Keep README Updated

```markdown
## Usage

```yaml
jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
    secrets: inherit
```
```

### 2. Document Breaking Changes

```markdown
## Changelog

### v2.0.0 (Breaking)
- Changed `language` input to required
- Removed support for Python 3.8
- Updated Ruff to v0.2.0

### Migration Guide
1. Update workflow files to include `language` input
2. Upgrade to Python 3.9+
3. Review Ruff configuration
```

### 3. Provide Examples

```markdown
## Examples

### Basic Usage
```yaml
jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
    secrets: inherit
```

### Advanced Usage
```yaml
jobs:
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python
      python-version: "3.12"
      ruff-config-path: "custom-ruff.toml"
    secrets: inherit
```
```

## Monitoring

### 1. Track Workflow Metrics

Monitor:
- Success/failure rate
- Average duration
- Resource usage
- Cost per run

### 2. Set Up Alerts

```yaml
# Notify on failure
- name: Notify on failure
  if: failure()
  uses: Harbook/Harbook-Bot/.github/actions/notify@main
  with:
    channel: slack
    status: failure
    title: "Workflow Failed"
    webhook-url: ${{ secrets.SLACK_WEBHOOK }}
```

### 3. Regular Reviews

- **Weekly**: Review failed workflows
- **Monthly**: Update dependencies
- **Quarterly**: Audit permissions and secrets
- **Annually**: Review security policies

## Collaboration

### 1. Use CODEOWNERS

```
# .github/CODEOWNERS
* @Harbook/engineering
/.github/workflows/ @Harbook/platform-team
/config/ @Harbook/platform-team
```

### 2. Require Reviews

```yaml
# Branch protection rules
- Require pull request reviews
- Require status checks to pass
- Require branches to be up to date
```

### 3. Document Decisions

Use ADRs (Architecture Decision Records):
```markdown
# ADR-001: Use Reusable Workflows

## Status
Accepted

## Context
We need to standardize CI/CD across repositories.

## Decision
Use GitHub reusable workflows instead of copying workflow files.

## Consequences
- Pros: Centralized updates, less duplication
- Cons: Dependency on central repository
```

## Common Pitfalls

### 1. Over-Engineering

**Bad**: Complex workflow for simple task
```yaml
jobs:
  complex-setup:
    steps:
      - run: setup1.sh
      - run: setup2.sh
      - run: setup3.sh
      - run: setup4.sh
      - run: setup5.sh
      - run: actual-task.sh
```

**Good**: Simple and direct
```yaml
jobs:
  simple-task:
    steps:
      - uses: actions/setup-python@v5
      - run: pytest
```

### 2. Ignoring Security

**Bad**: Using `write-all` permissions
```yaml
permissions: write-all
```

**Good**: Minimal permissions
```yaml
permissions:
  contents: read
```

### 3. Not Testing Changes

**Bad**: Push directly to main
```bash
git push origin main
```

**Good**: Test in PR
```bash
git checkout -b feature/test-workflow
git push origin feature/test-workflow
# Create PR and review
```

## Summary

### Top 10 Best Practices

1. ✅ Use minimal permissions
2. ✅ Enable caching
3. ✅ Use reusable workflows
4. ✅ Add concurrency control
5. ✅ Test locally before pushing
6. ✅ Document inputs and outputs
7. ✅ Set timeouts
8. ✅ Use meaningful names
9. ✅ Keep workflows focused
10. ✅ Regular security audits

### Quick Checklist

Before merging workflow changes:

- [ ] Permissions are minimal
- [ ] Caching is enabled
- [ ] Concurrency control is set
- [ ] Timeouts are configured
- [ ] Tests pass locally
- [ ] Documentation is updated
- [ ] Examples are provided
- [ ] Breaking changes are documented
- [ ] Security review completed
- [ ] Performance impact assessed