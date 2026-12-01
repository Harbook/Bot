# Monorepo Example

Example demonstrating Harbook Bot integration with a multi-language monorepo.

## Project Structure

```
monorepo/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── services/
│   ├── api/           (Python FastAPI)
│   ├── frontend/      (Node.js React)
│   └── worker/        (Go)
├── packages/
│   └── shared/        (Shared utilities)
└── README.md
```

## Strategy

In a monorepo, you have two options:

### Option 1: Single Workflow with Matrix

Use a matrix strategy to run checks for each language:

```yaml
strategy:
  matrix:
    include:
      - service: api
        language: python
      - service: frontend
        language: javascript
      - service: worker
        language: go
```

### Option 2: Path-Based Triggers

Only run workflows when relevant paths change:

```yaml
on:
  pull_request:
    paths:
      - 'services/api/**'
      - 'packages/shared/**'
```

## Harbook Bot Integration

This monorepo uses path-based filtering to run only the relevant checks for changed services.

## Services

| Service | Language | Port | Description |
|---------|----------|------|-------------|
| api | Python | 8000 | REST API backend |
| frontend | Node.js | 3000 | React frontend |
| worker | Go | 9000 | Background job processor |