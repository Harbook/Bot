# Python FastAPI Example

Example project demonstrating Harbook Bot integration with a Python FastAPI application.

## Features

- FastAPI web application
- Pydantic models
- Pytest tests
- Docker containerization
- Harbook Bot integration

## Getting Started

### Prerequisites

- Python 3.12+
- Docker (optional)

### Installation

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
pip install -r requirements-dev.txt
```

### Running the Application

```bash
uvicorn src.main:app --reload
```

Visit: http://localhost:8000

### Running Tests

```bash
pytest -v
```

### Code Quality

```bash
# Check code
ruff check .

# Format code
ruff format .
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (Ruff)
- ✅ Security scanning (Trivy)
- ✅ Auto-fix for linting issues
- ✅ Test execution (Pytest)
- ✅ Docker image scanning

### Workflow Configuration

See `.github/workflows/harbook-bot.yml` for the complete workflow configuration.

## API Endpoints

- `GET /` - Health check
- `GET /items/{item_id}` - Get item by ID
- `POST /items/` - Create new item

## Documentation

Interactive API documentation available at:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc