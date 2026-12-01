# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |

## Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability, please follow these steps:

### Private Reporting

**DO NOT** open a public issue for security vulnerabilities.

Instead, use GitHub's private reporting feature:

1. Go to [Security Advisories](https://github.com/Harbook/Harbook-Bot/security/advisories/new)
2. Click "Report a vulnerability"
3. Fill out the form with details

### What to Include

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 48 hours
- **Status Update**: Within 7 days
- **Resolution**: Depends on severity and complexity

### Disclosure Policy

- We follow responsible disclosure practices
- We will work with you to understand and address the issue
- We will credit reporters (unless they prefer anonymity)
- We will publish a security advisory after a fix is available

## Security Best Practices

### For Users

1. **Keep Secrets Secure**
   - Never commit `.pem` files or private keys
   - Use GitHub Secrets for sensitive data
   - Rotate keys regularly

2. **Review Permissions**
   - Grant minimum required permissions
   - Regularly audit access
   - Use organization-level controls

3. **Monitor Activity**
   - Review workflow runs
   - Check for unusual patterns
   - Monitor bot activity

### For Contributors

1. **Code Review**
   - All changes require review
   - Security-sensitive changes need extra scrutiny
   - No direct pushes to main

2. **Dependencies**
   - Keep dependencies updated
   - Review new dependencies carefully
   - Use trusted sources only

3. **Testing**
   - Test security implications
   - Use security scanning tools
   - Validate inputs and outputs

## Security Features

Harbook Bot includes several security features:

- **Secret Scanning**: Detects leaked credentials
- **Vulnerability Scanning**: Identifies known vulnerabilities
- **Misconfiguration Detection**: Finds insecure configurations
- **Dependency Auditing**: Checks for vulnerable dependencies
- **License Compliance**: Ensures license compatibility

## Contact

For security concerns, contact: security@harbook.com

For general questions: engineering@harbook.com