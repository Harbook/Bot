# Usage Guide

## Integration Steps

### Step 1: Ensure Secrets are Configured

Each repository that calls Harbook Bot workflows must have these secrets:

1. `HARBOOK_APP_ID` - The GitHub App ID (6000940)
2. `HARBOOK_APP_PRIVATE_KEY` - The private key (.pem file contents)

### Step 2: Create Caller Workflow

In your repository, create `.github/workflows/harbook-bot.yml`:

```yaml
name: Harbook Bot Integration

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  # Call Code Quality workflow
  code-quality:
    uses: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
    with:
      language: python  # or: javascript, typescript, go, rust
    secrets:
      HARBOOK_APP_ID: ${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  # Call Security Scan workflow
  security-scan:
    uses: Harbook/Harbook-Bot/.github/workflows/security-scan.yml@main
    with:
      dockerfile-path: Dockerfile
      scan-image: true

  # Call Auto Fix workflow (optional)
  auto-fix:
    uses: Harbook/Harbook-Bot/.github/workflows/auto-fix.yml@main
    with:
      language: python
    secrets:
      HARBOOK_APP_ID: ${{ secrets.HARBOOK_APP_ID }}
      HARBOOK_APP_PRIVATE_KEY: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}

  # Call Test Runner workflow
  tests:
    uses: Harbook/Harbook-Bot/.github/workflows/test-runner.yml@main
    with:
      language: python
      test-command: pytest -v tests/
```

### Step 3: Customize (Optional)

You can override default configurations by:

1. **Using custom config files in your repo**:
   ```yaml
   with:
     ruff-config-path: ./pyproject.toml
   ```

2. **Passing custom inputs**:
   ```yaml
   with:
     severity: HIGH,CRITICAL,MEDIUM
     exit-code: "1"
   ```

## Available Inputs

### code-quality.yml
| Input | Description | Default |
|-------|-------------|---------|
| `language` | Programming language | `python` |
| `python-version` | Python version | `3.12` |
| `node-version` | Node.js version | `20` |
| `ruff-config-path` | Path to ruff config | `config/ruff.toml` |

### security-scan.yml
| Input | Description | Default |
|-------|-------------|---------|
| `dockerfile-path` | Path to Dockerfile | `Dockerfile` |
| `scan-image` | Build and scan Docker image | `true` |
| `image-name` | Docker image name | `app` |
| `severity` | Severity levels to check | `HIGH,CRITICAL` |
| `ignore-unfixed` | Ignore unfixed vulnerabilities | `true` |

### auto-fix.yml
| Input | Description | Default |
|-------|-------------|---------|
| `language` | Programming language | `python` |
| `branch-prefix` | Prefix for fix branches | `harbook-bot/auto-fix` |
| `labels` | PR labels | `automated pr, code quality` |

### test-runner.yml
| Input | Description | Default |
|-------|-------------|---------|
| `language` | Programming language | `python` |
| `test-command` | Command to run tests | `pytest -v` |
| `coverage` | Enable coverage reporting | `false` |

## Examples

See the `examples/` directory for complete workflow examples.

## Troubleshooting

### Issue: Workflow fails with "secret not found"
**Solution**: Ensure `HARBOOK_APP_ID` and `HARBOOK_APP_PRIVATE_KEY` are configured in your repository settings.

### Issue: Auto-fix PR not created
**Solution**: Check that the workflow has `contents: write` and `pull-requests: write` permissions.

### Issue: Security scan finds vulnerabilities
**Solution**: Review the Trivy output and update dependencies or fix misconfigurations.