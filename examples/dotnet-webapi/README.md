# .NET WebAPI Example

Example project demonstrating Harbook Bot integration with a .NET 8 WebAPI application.

## Project Structure

```
dotnet-webapi/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── Program.cs
├── dotnet-webapi.csproj
├── Dockerfile
└── README.md
```

## Features

- ASP.NET Core Minimal API
- .NET 8
- xUnit tests
- Multi-stage Docker build
- Harbook Bot integration

## Getting Started

### Prerequisites

- .NET 8 SDK

### Installation

```bash
dotnet restore
```

### Running the Application

```bash
dotnet run
```

Visit: http://localhost:5000

### Running Tests

```bash
dotnet test
```

### Code Quality

```bash
# Format code
dotnet format

# Verify formatting
dotnet format --verify-no-changes
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (dotnet format)
- ✅ Security scanning (Trivy)
- ✅ Test execution (xUnit)
- ✅ Docker image scanning

## API Endpoints

- `GET /` - Health check
- `GET /health` - Detailed health check
- `GET /api/notes` - List all notes
- `POST /api/notes` - Create a new note