# Node.js Express Example

Example project demonstrating Harbook Bot integration with a Node.js Express application.

## Project Structure

```
node-express/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── src/
│   └── index.js
├── tests/
│   └── index.test.js
├── Dockerfile
├── package.json
└── README.md
```

## Features

- Express REST API
- Jest test suite
- ESLint + Prettier configuration
- Docker containerization
- Harbook Bot integration

## Getting Started

### Prerequisites

- Node.js 20+
- npm or yarn

### Installation

```bash
npm install
```

### Running the Application

```bash
npm start
```

Visit: http://localhost:3000

### Running Tests

```bash
npm test
```

### Code Quality

```bash
# Lint code
npm run lint

# Format code
npm run format

# Check formatting
npm run format:check

# Type check (if TypeScript)
npm run type-check
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (ESLint + Prettier)
- ✅ Security scanning (Trivy)
- ✅ Auto-fix for linting issues
- ✅ Test execution (Jest)
- ✅ Docker image scanning

### Workflow Configuration

See `.github/workflows/harbook-bot.yml` for the complete workflow configuration.

## API Endpoints

- `GET /` - Health check
- `GET /api/users` - List all users
- `GET /api/users/:id` - Get user by ID
- `POST /api/users` - Create a new user