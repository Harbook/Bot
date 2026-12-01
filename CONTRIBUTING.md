# Contributing to Harbook Bot

Thank you for your interest in contributing to Harbook Bot! This document provides guidelines and instructions for contributing.

## Code of Conduct

By participating in this project, you agree to abide by our Code of Conduct.

## How to Contribute

### Reporting Bugs

- Use the [Bug Report template](.github/ISSUE_TEMPLATE/bug-report.yml)
- Provide detailed information about the issue
- Include steps to reproduce
- Add relevant logs and screenshots

### Suggesting Features

- Use the [Feature Request template](.github/ISSUE_TEMPLATE/feature-request.yml)
- Explain the problem and proposed solution
- Describe use cases

### Submitting Pull Requests

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Make your changes
4. Test your changes thoroughly
5. Commit with conventional commit messages:
   - `feat:` for new features
   - `fix:` for bug fixes
   - `docs:` for documentation
   - `chore:` for maintenance
   - `test:` for tests
6. Push to your fork: `git push origin feature/amazing-feature`
7. Open a Pull Request

## Development Setup

### Prerequisites

- GitHub account
- Git installed locally
- Familiarity with GitHub Actions

### Local Development

1. Clone your fork:
   ```bash
   git clone https://github.com/YOUR-USERNAME/Harbook-Bot.git
   cd Harbook-Bot
   ```

2. Create a branch:
   ```bash
   git checkout -b feature/your-feature
   ```

3. Make changes and test locally

4. Commit and push:
   ```bash
   git add .
   git commit -m "feat: add amazing feature"
   git push origin feature/your-feature
   ```

## Testing

### Workflow Testing

Test workflows locally using [act](https://github.com/nektos/act):

```bash
# Install act
brew install act

# Run workflow locally
act -j job-name
```

### Validation

Before submitting:

- [ ] Workflows pass all checks
- [ ] Documentation is updated
- [ ] No sensitive data is committed
- [ ] Code follows project conventions

## Style Guidelines

### Workflow Files

- Use descriptive names for jobs and steps
- Add comments for complex logic
- Follow YAML best practices
- Use consistent indentation (2 spaces)

### Documentation

- Write in clear, concise English
- Use proper Markdown formatting
- Include examples where helpful
- Keep documentation up-to-date

## Review Process

1. Automated checks run on PR submission
2. Maintainers review the code
3. Address feedback
4. Once approved, maintainers merge the PR

## Getting Help

- Check existing [issues](https://github.com/Harbook/Harbook-Bot/issues)
- Read the [documentation](USAGE.md)
- Contact the Harbook engineering team

## License

By contributing, you agree that your contributions will be licensed under the project's license.