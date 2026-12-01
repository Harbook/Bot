# Rust Actix Web Example

Example project demonstrating Harbook Bot integration with a Rust Actix Web application.

## Project Structure

```
rust-actix/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── src/
│   └── main.rs
├── Cargo.toml
├── Dockerfile
└── README.md
```

## Features

- Actix Web framework
- Serde JSON serialization
- cargo fmt + clippy
- Multi-stage Docker build
- Harbook Bot integration

## Getting Started

### Prerequisites

- Rust 1.75+ (stable toolchain)

### Installation

```bash
cargo build
```

### Running the Application

```bash
cargo run
```

Visit: http://localhost:8080

### Running Tests

```bash
cargo test
```

### Code Quality

```bash
# Format code
cargo fmt

# Run linter
cargo clippy -- -D warnings
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (cargo fmt + clippy)
- ✅ Security scanning (Trivy)
- ✅ Auto-fix for formatting issues
- ✅ Test execution (cargo test)
- ✅ Docker image scanning

## API Endpoints

- `GET /` - Health check
- `GET /health` - Detailed health check
- `GET /api/tasks` - List all tasks
- `POST /api/tasks` - Create a new task