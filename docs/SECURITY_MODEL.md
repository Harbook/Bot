# Security Model

This document describes the security architecture and practices of Harbook Bot.

## Security Principles

1. **Least Privilege**: Minimum required permissions
2. **Defense in Depth**: Multiple security layers
3. **Zero Trust**: Verify everything, trust nothing
4. **Secure by Default**: Safe configurations out of the box
5. **Transparency**: All actions are auditable
6. **Automation**: Security checks are automated

## Authentication & Authorization

### GitHub App Authentication

Harbook Bot uses GitHub App authentication, which provides:

- **Short-lived tokens**: Installation tokens expire after 1 hour
- **Scoped permissions**: Only access to authorized repositories
- **Audit trail**: All actions are logged
- **No user credentials**: Bot acts independently of user accounts

**Authentication Flow**:
```
1. Workflow starts
      │
      ▼
2. Read App ID and Private Key from secrets
      │
      ▼
3. Generate JWT (JSON Web Token)
      │
      ▼
4. Exchange JWT for installation token
      │
      ▼
5. Use installation token for API calls
      │
      ▼
6. Token expires after 1 hour
```

### Permission Model

**GitHub App Permissions**:

| Permission | Access | Justification |
|------------|--------|---------------|
| Contents | Read & Write | Create branches, commit fixes |
| Pull requests | Read & Write | Create PRs, comment on PRs |
| Checks | Read & Write | Report scan results |
| Workflows | Read & Write | Update workflow files (if needed) |
| Metadata | Read | Access repository metadata |

**What the bot CANNOT do**:
- ❌ Delete repositories
- ❌ Modify repository settings
- ❌ Manage organization settings
- ❌ Access other organizations
- ❌ Modify user accounts
- ❌ Bypass branch protection rules

## Secret Management

### Secret Storage

All secrets are stored in GitHub Secrets:

- **Repository-level**: Specific to each repository
- **Organization-level**: Shared across repositories (if needed)
- **Environment-level**: Specific to deployment environments

**Required Secrets**:

| Secret | Purpose | Rotation |
|--------|---------|----------|
| `HARBOOK_APP_ID` | GitHub App identifier | Never changes |
| `HARBOOK_APP_PRIVATE_KEY` | Authentication key | Annual rotation recommended |

### Secret Protection

**GitHub's Built-in Protection**:
- Secrets are encrypted at rest
- Secrets are not logged in workflow runs
- Secrets are masked in logs (shown as `***`)
- Secrets are only available to authorized workflows

**Best Practices**:

1. **Never commit secrets**:
   ```bash
   # Bad
   echo "token: ${{ secrets.TOKEN }}" >> config.yaml
   
   # Good
   echo "token: $TOKEN" >> config.yaml
   env:
     TOKEN: ${{ secrets.TOKEN }}
   ```

2. **Use environment secrets for deployments**:
   ```yaml
   jobs:
     deploy:
       environment: production
       steps:
         - run: deploy.sh
           env:
             API_KEY: ${{ secrets.PROD_API_KEY }}
   ```

3. **Rotate secrets regularly**:
   ```bash
   # Generate new private key
   # Update GitHub App settings
   # Update repository secrets
   ```

## Security Scanning

### Vulnerability Scanning

**Tools Used**:

1. **Trivy**: Comprehensive vulnerability scanner
   - OS packages
   - Language-specific packages
   - IaC configurations
   - Docker images
   - Secrets detection

2. **Hadolint**: Dockerfile linter
   - Best practices
   - Security misconfigurations
   - Performance issues

**Scan Coverage**:

```
Repository
├── Source Code
│   └── Trivy (vuln, secret, misconfig)
│
├── Dependencies
│   └── Trivy (library vulnerabilities)
│
├── Docker Image
│   └── Trivy (OS + library vulns)
│
└── Dockerfile
    └── Hadolint (best practices)
```

**Severity Levels**:

| Severity | Action |
|----------|--------|
| CRITICAL | Block merge, immediate fix required |
| HIGH | Block merge, fix before next release |
| MEDIUM | Warning, fix in next sprint |
| LOW | Informational, fix when convenient |

### Secret Detection

**Patterns Detected**:

- AWS Access Keys
- GitHub Tokens
- Private Keys
- API Keys
- Database Credentials
- Generic Secrets

**False Positive Reduction**:

Create `.trivyignore` file:
```
# Ignore test credentials
CVE-2024-12345

# Ignore example keys
aws_access_key_id = AKIAEXAMPLE123456789
```

### Dependency Auditing

**Automated Checks**:

1. **Known vulnerabilities**: CVE database
2. **License compliance**: Allowed licenses only
3. **Outdated dependencies**: Version checks
4. **Transitive dependencies**: Full dependency tree

**Allowed Licenses**:
- MIT
- Apache-2.0
- BSD-2-Clause
- BSD-3-Clause
- ISC
- Python-2.0
- Unlicense

**Blocked Licenses**:
- GPL (copyleft restrictions)
- AGPL (network copyleft)
- Proprietary (requires review)

## Code Security

### Static Analysis

**Tools**:

1. **Ruff** (Python): Fast linter and formatter
2. **ESLint** (JavaScript/TypeScript): Code quality
3. **Semgrep** (Multi-language): Pattern-based analysis

**Security Rules**:

- SQL injection prevention
- XSS prevention
- Hardcoded credentials detection
- Insecure deserialization
- Path traversal
- Command injection

### Dynamic Analysis

**Runtime Checks**:

- Container security (non-root user)
- Network policies
- Resource limits
- Health checks

## Infrastructure Security

### Docker Security

**Best Practices Enforced**:

1. **Non-root user**:
   ```dockerfile
   RUN adduser --disabled-password --gecos "" appuser
   USER appuser
   ```

2. **Specific versions**:
   ```dockerfile
   # Bad
   FROM python:latest
   
   # Good
   FROM python:3.12.1-slim
   ```

3. **Minimal base images**:
   ```dockerfile
   # Bad
   FROM ubuntu:22.04
   
   # Good
   FROM python:3.12-slim
   ```

4. **Layer optimization**:
   ```dockerfile
   # Combine RUN commands
   RUN apt-get update && \
       apt-get install -y --no-install-recommends \
       package1 \
       package2 && \
       rm -rf /var/lib/apt/lists/*
   ```

### Kubernetes Security

**Policies Enforced**:

1. **Pod Security Standards**:
   - Restricted profile
   - No privileged containers
   - Read-only root filesystem

2. **Network Policies**:
   - Default deny ingress
   - Explicit allow rules
   - Namespace isolation

3. **Resource Limits**:
   ```yaml
   resources:
     limits:
       cpu: "500m"
       memory: "512Mi"
     requests:
       cpu: "100m"
       memory: "128Mi"
   ```

## Compliance

### Regulatory Frameworks

**Supported Frameworks**:

1. **SOC 2**: Security, availability, processing integrity
2. **ISO 27001**: Information security management
3. **GDPR**: Data protection (EU)
4. **HIPAA**: Health information (US healthcare)
5. **PCI DSS**: Payment card industry

**Compliance Checks**:

- Data encryption at rest and in transit
- Access control and authentication
- Audit logging and monitoring
- Incident response procedures
- Regular security assessments

### Audit Logging

**What is Logged**:

1. **Workflow runs**: All executions
2. **API calls**: GitHub API interactions
3. **Secret access**: When secrets are used
4. **Permission changes**: App permission updates
5. **Security findings**: Scan results

**Log Retention**:

- GitHub Actions logs: 90 days
- Audit logs: 1 year (organization plan dependent)
- Security findings: Until resolved

## Incident Response

### Security Incident Types

1. **Secret Leak**: Credentials exposed in code or logs
2. **Vulnerability Discovery**: New CVE affecting dependencies
3. **Unauthorized Access**: Suspicious bot activity
4. **Supply Chain Attack**: Compromised dependency

### Response Procedures

**Secret Leak**:

```
1. Immediate (0-15 minutes):
   - Revoke compromised secret
   - Rotate all related credentials
   - Identify exposure scope

2. Short-term (15-60 minutes):
   - Remove secret from code/logs
   - Update GitHub Secrets
   - Notify affected teams

3. Medium-term (1-24 hours):
   - Audit all workflows using secret
   - Verify no unauthorized access
   - Update documentation

4. Long-term (1-7 days):
   - Post-mortem analysis
   - Update security policies
   - Implement preventive measures
```

**Vulnerability Discovery**:

```
1. Assess severity (CVSS score)
2. Check if affected (dependency scan)
3. Apply patch or workaround
4. Test fix in staging
5. Deploy to production
6. Verify resolution
7. Document lessons learned
```

### Communication Plan

**Internal**:
- Security team: Immediate notification
- Engineering team: Within 1 hour
- Management: Within 4 hours
- All employees: Within 24 hours (if customer impact)

**External**:
- Customers: Within 72 hours (if data breach)
- Regulators: As required by law
- Public: Security advisory on GitHub

## Security Best Practices

### For Repository Owners

1. **Enable branch protection**:
   - Require PR reviews
   - Require status checks
   - Restrict force pushes

2. **Regular secret rotation**:
   - Rotate private key annually
   - Rotate API keys quarterly
   - Use short-lived tokens

3. **Monitor workflow runs**:
   - Review failed runs
   - Check for unusual patterns
   - Audit permission usage

4. **Keep dependencies updated**:
   - Use automated dependency updates
   - Review major version upgrades
   - Test before merging

### For Developers

1. **Never commit secrets**:
   - Use environment variables
   - Use GitHub Secrets
   - Use secret management tools

2. **Validate inputs**:
   - Sanitize user input
   - Use parameterized queries
   - Validate file paths

3. **Follow security guidelines**:
   - Read SECURITY.md
   - Follow coding standards
   - Use security linters

4. **Report vulnerabilities**:
   - Use private security advisories
   - Do not disclose publicly
   - Provide reproduction steps

## Security Metrics

### Key Metrics

1. **Vulnerability Density**: Vulnerabilities per 1000 lines of code
2. **Mean Time to Remediate**: Average time to fix vulnerabilities
3. **Secret Leak Count**: Number of secret leaks detected
4. **Dependency Freshness**: Average age of dependencies
5. **Security Scan Coverage**: Percentage of code scanned

### Targets

| Metric | Target | Current |
|--------|--------|---------|
| Critical vulnerabilities | 0 | TBD |
| Mean time to remediate (critical) | < 24 hours | TBD |
| Secret leaks | 0 | TBD |
| Dependency age | < 90 days | TBD |
| Scan coverage | 100% | TBD |

## Continuous Improvement

### Security Reviews

- **Weekly**: Review security findings
- **Monthly**: Update security policies
- **Quarterly**: Security audit
- **Annually**: Penetration testing

### Training

- **Onboarding**: Security best practices
- **Annual**: Security awareness training
- **As-needed**: Security incident training

### Tools Updates

- **Monthly**: Update security tools
- **Quarterly**: Evaluate new tools
- **Annually**: Security tool audit

## References

- [GitHub Security Best Practices](https://docs.github.com/en/code-security/getting-started/security-best-practices)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)