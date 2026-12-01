# Adding a New Language to Harbook Bot

This guide explains how to add support for a new programming language to Harbook Bot.

## Prerequisites

Before adding a new language, ensure you have:

- [ ] Understanding of the language's ecosystem
- [ ] Knowledge of common linting/formatting tools
- [ ] Familiarity with testing frameworks
- [ ] Access to test the changes

## Step-by-Step Guide

### Step 1: Create Composite Action

Create a new composite action for environment setup.

**File**: `.github/actions/setup-{language}-env/action.yml`

**Template**:
```yaml
name: 'Setup {Language} Environment'
description: 'Sets up {Language} with caching and common dependencies'

inputs:
  {language}-version:
    description: '{Language} version'
    required: false
    default: '{default-version}'

runs:
  using: 'composite'
  steps:
    - name: Set up {Language}
      uses: {official-action}@{version}
      with:
        {language}-version: ${{ inputs.{language}-version }}

    - name: Verify installation
      shell: bash
      run: {verification-command}

    - name: Install common tools
      shell: bash
      run: |
        # Install linting, formatting, and testing tools
        {tool-installation-commands}
```

**Example (Kotlin)**:
```yaml
name: 'Setup Kotlin Environment'
description: 'Sets up Kotlin with Gradle caching'

inputs:
  kotlin-version:
    description: 'Kotlin version'
    required: false
    default: '1.9.22'
  java-version:
    description: 'Java version'
    required: false
    default: '21'

runs:
  using: 'composite'
  steps:
    - name: Set up JDK
      uses: actions/setup-java@v4
      with:
        java-version: ${{ inputs.java-version }}
        distribution: 'temurin'

    - name: Set up Gradle
      uses: gradle/actions/setup-gradle@v3

    - name: Verify installation
      shell: bash
      run: |
        java -version
        gradle -version

    - name: Install common tools
      shell: bash
      run: |
        # ktlint and detekt are typically added via Gradle
        echo "Kotlin tools configured via Gradle"
```

### Step 2: Update Code Quality Workflow

Add support for the new language in `code-quality.yml`.

**Changes Required**:

1. Add input parameter (if needed):
```yaml
inputs:
  {language}-version:
    description: '{Language} version'
    required: false
    type: string
    default: '{default-version}'
```

2. Add setup step:
```yaml
- name: Set up {Language}
  if: inputs.language == '{language}'
  uses: Harbook/Harbook-Bot/.github/actions/setup-{language}-env@main
  with:
    {language}-version: ${{ inputs.{language}-version }}
```

3. Add linting step:
```yaml
- name: Run {Language} Linter
  if: inputs.language == '{language}'
  run: {lint-command}
```

4. Add formatting check:
```yaml
- name: Run {Language} Formatter Check
  if: inputs.language == '{language}'
  run: {format-check-command}
```

### Step 3: Update Auto-Fix Workflow

Add auto-fix support in `auto-fix.yml`.

**Changes Required**:

1. Add check step:
```yaml
- name: Check for {Language} Issues
  if: inputs.language == '{language}'
  id: {language}-check
  run: |
    if {check-command}; then
      echo "has_issues=false" >> $GITHUB_OUTPUT
    else
      echo "has_issues=true" >> $GITHUB_OUTPUT
    fi
  continue-on-error: true
```

2. Add fix step:
```yaml
- name: Run {Language} Auto Fix
  if: inputs.language == '{language}' && steps.{language}-check.outputs.has_issues == 'true'
  run: {fix-command}
```

3. Update PR creation condition:
```yaml
- name: Create Auto-Fix Pull Request
  if: |
    ... existing conditions ...
    (inputs.language == '{language}' && steps.{language}-check.outputs.has_issues == 'true')
```

### Step 4: Update Test Runner Workflow

Add test execution support in `test-runner.yml`.

**Changes Required**:

1. Add setup step:
```yaml
- name: Set up {Language}
  if: inputs.language == '{language}'
  uses: Harbook/Harbook-Bot/.github/actions/setup-{language}-env@main
  with:
    {language}-version: ${{ inputs.{language}-version }}
```

2. Add test execution:
```yaml
- name: Run {Language} Tests
  if: inputs.language == '{language}'
  run: ${{ inputs.test-command }}
```

3. Add coverage support (optional):
```yaml
- name: Run {Language} Tests with Coverage
  if: inputs.language == '{language}' && inputs.coverage
  run: {coverage-command}

- name: Upload Coverage Report
  if: inputs.language == '{language}' && inputs.coverage
  uses: actions/upload-artifact@v4
  with:
    name: {language}-coverage-report
    path: {coverage-path}
```

### Step 5: Create Configuration File

Create a configuration file for the language's tools.

**Location**: `config/{language}-config.{extension}`

**Example (Kotlin - ktlint)**:
```yaml
# .editorconfig for Kotlin
root = true

[*.kt]
indent_size = 4
continuation_indent_size = 4
insert_final_newline = true
max_line_length = 120

[*.kts]
indent_size = 4
```

### Step 6: Update Documentation

Update the following documentation files:

1. **README.md**: Add language to supported languages list
2. **USAGE.md**: Add language-specific examples
3. **ARCHITECTURE.md**: Update component list
4. **ADDING_NEW_LANGUAGE.md**: Reference this example

### Step 7: Create Example Project

Create a complete example project in `examples/{language}-{framework}/`.

**Structure**:
```
examples/{language}-{framework}/
├── README.md
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── src/
│   └── main.{extension}
├── tests/
│   └── main.test.{extension}
└── {config-files}
```

### Step 8: Update Setup Script

Update `scripts/setup-repo.sh` to support the new language.

**Changes Required**:

1. Add to language validation:
```bash
case $LANGUAGE in
    python|javascript|typescript|go|rust|java|csharp|php|ruby|{new-language})
        log_success "Language validated: $LANGUAGE"
        ;;
```

2. Add configuration copying:
```bash
case $LANGUAGE in
    ...
    {new-language})
        if [[ ! -f {config-file} ]]; then
            curl -s "https://raw.githubusercontent.com/${ORG}/Harbook-Bot/main/config/{config-file}" -o {config-file}
            log_success "Copied {config-file}"
        fi
        ;;
```

### Step 9: Test the Implementation

Test all workflows with the new language:

1. **Code Quality**:
   - [ ] Linting works
   - [ ] Formatting check works
   - [ ] Errors are reported correctly

2. **Auto-Fix**:
   - [ ] Issues are detected
   - [ ] Fixes are applied correctly
   - [ ] PR is created with correct identity

3. **Test Runner**:
   - [ ] Tests execute successfully
   - [ ] Coverage is reported (if enabled)
   - [ ] Failures are reported correctly

4. **Security Scan**:
   - [ ] Dependencies are scanned
   - [ ] Vulnerabilities are reported

### Step 10: Create Pull Request

Create a PR with all changes:

**PR Title**: `feat: add support for {Language}`

**PR Description**:
```markdown
## Summary
Adds support for {Language} to Harbook Bot.

## Changes
- Added composite action: `setup-{language}-env`
- Updated workflows: `code-quality.yml`, `auto-fix.yml`, `test-runner.yml`
- Added configuration: `config/{language}-config.{ext}`
- Added example: `examples/{language}-{framework}/`
- Updated documentation

## Testing
- [ ] Code quality workflow tested
- [ ] Auto-fix workflow tested
- [ ] Test runner workflow tested
- [ ] Example project validated

## Checklist
- [ ] Composite action created
- [ ] Workflows updated
- [ ] Configuration file added
- [ ] Documentation updated
- [ ] Example project created
- [ ] Setup script updated
- [ ] All tests passing
```

## Checklist for Adding a New Language

Use this checklist to ensure completeness:

- [ ] Composite action created (`.github/actions/setup-{lang}-env/action.yml`)
- [ ] `code-quality.yml` updated
- [ ] `auto-fix.yml` updated
- [ ] `test-runner.yml` updated
- [ ] Configuration file created (`config/{lang}-config.*`)
- [ ] README.md updated
- [ ] USAGE.md updated
- [ ] ARCHITECTURE.md updated
- [ ] Example project created (`examples/{lang}-{framework}/`)
- [ ] Setup script updated (`scripts/setup-repo.sh`)
- [ ] All workflows tested
- [ ] Documentation reviewed
- [ ] PR created with proper description

## Common Patterns by Language

### Python
- **Linter**: Ruff
- **Formatter**: Ruff
- **Tester**: Pytest
- **Type Checker**: Mypy
- **Package Manager**: pip

### JavaScript/TypeScript
- **Linter**: ESLint
- **Formatter**: Prettier
- **Tester**: Jest/Vitest
- **Type Checker**: TypeScript
- **Package Manager**: npm/yarn/pnpm

### Go
- **Linter**: golangci-lint
- **Formatter**: gofmt
- **Tester**: go test
- **Package Manager**: go modules

### Rust
- **Linter**: clippy
- **Formatter**: rustfmt
- **Tester**: cargo test
- **Package Manager**: cargo

### Java
- **Linter**: Checkstyle
- **Formatter**: google-java-format
- **Tester**: JUnit
- **Build Tool**: Maven/Gradle

### C#
- **Linter**: StyleCop
- **Formatter**: dotnet format
- **Tester**: xUnit/NUnit
- **Build Tool**: dotnet CLI

### PHP
- **Linter**: PHPStan
- **Formatter**: PHP-CS-Fixer
- **Tester**: PHPUnit
- **Package Manager**: Composer

### Ruby
- **Linter**: RuboCop
- **Formatter**: RuboCop
- **Tester**: RSpec
- **Package Manager**: Bundler

## Troubleshooting

### Issue: Workflow fails with "action not found"
**Solution**: Ensure the composite action path is correct and the action is in the `main` branch.

### Issue: Language-specific tools not installing
**Solution**: Check the composite action's installation commands and verify tool names.

### Issue: Configuration not being applied
**Solution**: Ensure the configuration file path is correct and the tool supports the configuration format.

### Issue: Tests not running
**Solution**: Verify the test command and ensure test files exist in the expected location.

## References

- [Creating Composite Actions](https://docs.github.com/en/actions/creating-actions/creating-a-composite-action)
- [Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)
- [GitHub Actions Marketplace](https://github.com/marketplace?type=actions)