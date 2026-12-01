# Harbook Bot Tests

This directory contains tests for the Harbook Bot itself.

## Structure

```
tests/
├── README.md
├── fixtures/
│   ├── python-sample/
│   │   └── main.py
│   └── node-sample/
│       └── index.js
└── integration/
    └── workflow-validation.yml
```

## Purpose

These tests verify that:

1. **Fixtures** provide known-bad code samples that should trigger auto-fix
2. **Integration workflows** validate that Harbook Bot workflows execute correctly
3. **Configuration files** are valid and parseable

## Running Tests

### Validate Workflow Syntax

```bash
# Install actionlint
brew install actionlint

# Validate all workflows
actionlint .github/workflows/*.yml
```

### Test Auto-Fix Fixtures

The fixtures in this directory contain intentional code quality issues.
They are used to verify that the auto-fix workflow correctly detects and fixes problems.

**Python fixture** (`fixtures/python-sample/main.py`):
- Missing imports sorting
- Unused variables
- Incorrect formatting

**Node.js fixture** (`fixtures/node-sample/index.js`):
- Missing semicolons
- Unused variables
- Incorrect formatting

### Integration Tests

The integration workflow (`integration/workflow-validation.yml`) runs automatically
on every push to the Harbook Bot repository to verify that all workflows are valid.

## Adding New Tests

1. Create a new fixture in `fixtures/` with intentional issues
2. Document the expected issues in this README
3. Verify that the auto-fix workflow detects and fixes them
4. Add integration test cases if needed