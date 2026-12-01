# Go Gin Example

Example project demonstrating Harbook Bot integration with a Go Gin application.

## Project Structure

```
go-gin/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── main.go
├── main_test.go
├── go.mod
├── Dockerfile
└── README.md
```

## Features

- Gin HTTP framework
- Standard Go testing
- gofmt + golangci-lint
- Multi-stage Docker build
- Harbook Bot integration

## Getting Started

### Prerequisites

- Go 1.22+

### Installation

```bash
go mod download
```

### Running the Application

```bash
go run main.go
```

Visit: http://localhost:8080

### Running Tests

```bash
go test -v ./...
```

### Code Quality

```bash
# Format code
gofmt -w .

# Run linter
golangci-lint run
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (gofmt + golangci-lint)
- ✅ Security scanning (Trivy)
- ✅ Auto-fix for formatting issues
- ✅ Test execution (go test)
- ✅ Docker image scanning

## API Endpoints

- `GET /` - Health check
- `GET /api/books` - List all books
- `GET /api/books/:id` - Get book by ID
- `POST /api/books` - Create a new book