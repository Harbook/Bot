# Troubleshooting Guide

This guide helps you diagnose and fix common issues with Harbook Bot.

## Quick Diagnostic Checklist

Before diving into specific issues, run through this checklist:

- [ ] GitHub App is installed on the repository
- [ ] `HARBOOK_APP_ID` secret is configured
- [ ] `HARBOOK_APP_PRIVATE_KEY` secret is configured
- [ ] Repository has required files (Dockerfile, tests, etc.)
- [ ] Workflow file syntax is correct
- [ ] Required permissions are granted

## Common Issues

### Issue 1: "Resource not accessible by integration"

**Symptoms**:
```
Error: Resource not accessible by integration
```

**Cause**: GitHub App lacks required permissions.

**Solution**:
1. Go to GitHub App settings: `https://github.com/organizations/Harbook/settings/apps/harbook-bot`
2. Navigate to **Permissions**
3. Ensure these permissions are set to **Read and write**:
   - Contents
   - Pull requests
   - Checks
   - Workflows
4. Save changes
5. Reinstall the app on affected repositories

---

### Issue 2: "Secret not found: HARBOOK_APP_ID"

**Symptoms**:
```
Error: Input required and not supplied: app-id
```

**Cause**: Repository secrets are not configured.

**Solution**:
1. Go to repository settings: `https://github.com/{org}/{repo}/settings/secrets/actions`
2. Click **New repository secret**
3. Add `HARBOOK_APP_ID` with value: `6000940`
4. Add `HARBOOK_APP_PRIVATE_KEY` with contents of `.pem` file
5. Save both secrets

---

### Issue 3: Auto-fix PR not created

**Symptoms**:
- Workflow runs successfully
- No auto-fix PR appears

**Possible Causes & Solutions**:

**Cause 1: No issues detected**
- Check workflow logs for "has_issues=false"
- Verify code actually has linting issues
- Test locally: `ruff check .` (Python) or `npm run lint` (Node.js)

**Cause 2: Permission denied**
- Ensure `contents: write` and `pull-requests: write` permissions
- Check workflow file:
  ```yaml
  permissions:
    contents: write
    pull-requests: write
  ```

**Cause 3: Branch already exists**
- Delete existing branch: `harbook-bot/auto-fix-*`
- Workflow uses unique branch names with run ID

---

### Issue 4: Security scan fails with "vulnerabilities found"

**Symptoms**:
```
Error: Process completed with exit code 1.
```

**Cause**: Trivy detected HIGH or CRITICAL vulnerabilities.

**Solution**:

**Option 1: Fix vulnerabilities**
1. Review Trivy output in workflow logs
2. Update vulnerable dependencies:
   ```bash
   # Python
   pip install --upgrade {package}
   
   # Node.js
   npm update {package}
   ```
3. Rebuild Docker image with updated base:
   ```dockerfile
   FROM python:3.12-slim  # Use latest patch version
   ```

**Option 2: Ignore specific vulnerabilities**
Create `.trivyignore` file:
```
CVE-2024-12345
CVE-2024-67890
```

**Option 3: Adjust severity threshold**
In workflow file:
```yaml
with:
  severity: CRITICAL  # Only fail on CRITICAL, not HIGH
```

---

### Issue 5: Tests fail but workflow passes

**Symptoms**:
- Tests show failures
- Workflow shows green checkmark

**Cause**: Test step has `continue-on-error: true` or uses `|| true`.

**Solution**:
Remove error suppression:
```yaml
# Bad
- name: Run tests
  run: pytest || true

# Good
- name: Run tests
  run: pytest
```

---

### Issue 6: Workflow runs but doesn't trigger on PR

**Symptoms**:
- Workflow runs on push to main
- Doesn't run on pull requests

**Cause**: Incorrect trigger configuration.

**Solution**:
Ensure workflow has PR trigger:
```yaml
on:
  pull_request:
    branches: [main]
  push:
    branches: [main]
```

---

### Issue 7: "Permission denied" when creating PR

**Symptoms**:
```
Error: HttpError: Resource not accessible by integration
```

**Cause**: Bot token lacks permission to create PRs.

**Solution**:
1. Verify GitHub App permissions include:
   - Pull requests: **Read and write**
   - Contents: **Read and write**
2. Regenerate installation token:
   ```yaml
   - name: Generate Token
     uses: actions/create-github-app-token@v1
     with:
       app-id: ${{ secrets.HARBOOK_APP_ID }}
       private-key: ${{ secrets.HARBOOK_APP_PRIVATE_KEY }}
   ```

---

### Issue 8: Docker build fails in security scan

**Symptoms**:
```
Error: buildx failed with: ERROR: failed to solve: ...
```

**Cause**: Dockerfile has errors or missing dependencies.

**Solution**:
1. Test Docker build locally:
   ```bash
   docker build -t test-image .
   ```
2. Fix Dockerfile issues:
   - Ensure all COPY paths exist
   - Verify base image is valid
   - Check RUN commands succeed
3. Add `.dockerignore` to exclude unnecessary files:
   ```
   node_modules
   .git
   __pycache__
   *.pyc
   ```

---

### Issue 9: Workflow takes too long

**Symptoms**:
- Workflow runs for 10+ minutes
- Timeout errors

**Possible Causes & Solutions**:

**Cause 1: No caching**
Add caching to composite actions:
```yaml
- uses: actions/setup-python@v5
  with:
    cache: 'pip'
```

**Cause 2: Redundant jobs**
Use concurrency control:
```yaml
concurrency:
  group: workflow-${{ github.ref }}
  cancel-in-progress: true
```

**Cause 3: Large dependency installation**
- Use `npm ci` instead of `npm install`
- Use `pip install --no-cache-dir` in Docker
- Pre-build base images with dependencies

---

### Issue 10: "Workflow not found" when calling reusable workflow

**Symptoms**:
```
Error: workflow not found: Harbook/Harbook-Bot/.github/workflows/code-quality.yml@main
```

**Possible Causes & Solutions**:

**Cause 1: Repository is private**
Reusable workflows must be in public repositories or same organization.

**Solution**: Ensure both repositories are in the same organization (Harbook).

**Cause 2: Branch doesn't exist**
The `main` branch must exist in Harbook-Bot repository.

**Solution**: Verify branch exists:
```bash
git ls-remote https://github.com/Harbook/Harbook-Bot.git
```

**Cause 3: Workflow file doesn't have `workflow_call` trigger**
Reusable workflows must have:
```yaml
on:
  workflow_call:
    inputs:
      # ...
```

---

## Debugging Techniques

### Enable Debug Logging

Add to workflow:
```yaml
env:
  ACTIONS_STEP_DEBUG: true
  ACTIONS_RUNNER_DEBUG: true
```

### Test Locally

Use [act](https://github.com/nektos/act) to run workflows locally:
```bash
# Install act
brew install act

# Run specific job
act -j code-quality

# Run with secrets
act -j security-scan --secret-file .env
```

### Check Workflow Syntax

Use actionlint:
```bash
# Install
brew install actionlint

# Run
actionlint .github/workflows/*.yml
```

### Inspect Token Permissions

Add debug step:
```yaml
- name: Debug Token
  run: |
    echo "Token length: ${#TOKEN}"
    echo "Token prefix: ${TOKEN:0:10}"
  env:
    TOKEN: ${{ steps.generate-token.outputs.token }}
```

## Getting Help

### Internal Resources

1. **Documentation**: Check [ARCHITECTURE.md](ARCHITECTURE.md)
2. **Examples**: Review [examples/](../examples/) directory
3. **Team**: Contact @Harbook/platform-team

### External Resources

1. **GitHub Docs**: https://docs.github.com/en/actions
2. **Community**: https://github.community/
3. **Stack Overflow**: Tag: `github-actions`

### Reporting Issues

When reporting an issue, include:

1. **Workflow logs** (redact secrets)
2. **Repository name**
3. **Workflow file** (complete content)
4. **Error message** (exact text)
5. **Steps to reproduce**

**Issue Template**:
```markdown
## Issue Description
[Clear description of the problem]

## Repository
[Repository name]

## Workflow File
[Complete workflow YAML]

## Error Message
[Exact error from logs]

## Steps to Reproduce
1. [Step 1]
2. [Step 2]

## Expected Behavior
[What should happen]

## Actual Behavior
[What actually happens]

## Environment
- OS: [e.g., Ubuntu 22.04]
- Language: [e.g., Python 3.12]
- Workflow trigger: [e.g., pull_request]
```

## Preventive Measures

### Pre-Commit Checks

Add pre-commit hooks:
```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/rhysd/actionlint
    rev: v1.6.27
    hooks:
      - id: actionlint
```

### CI Validation

Add workflow validation:
```yaml
- name: Validate Workflows
  run: |
    actionlint .github/workflows/*.yml
```

### Regular Maintenance

1. **Weekly**: Review workflow run success rate
2. **Monthly**: Update dependencies
3. **Quarterly**: Review permissions and secrets
4. **Annually**: Audit all configurations

## Summary

Most issues with Harbook Bot fall into these categories:

1. **Permissions** (40%): GitHub App or workflow permissions
2. **Secrets** (25%): Missing or incorrect secrets
3. **Configuration** (20%): Incorrect workflow syntax or inputs
4. **Dependencies** (10%): Outdated or vulnerable dependencies
5. **Other** (5%): Network issues, GitHub outages

Always start with the Quick Diagnostic Checklist, then check the specific issue sections above.