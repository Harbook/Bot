# Java Spring Boot Example

Example project demonstrating Harbook Bot integration with a Java Spring Boot application.

## Project Structure

```
java-spring/
├── .github/
│   └── workflows/
│       └── harbook-bot.yml
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/harbook/example/
│   │   │       └── Application.java
│   │   └── resources/
│   │       └── application.properties
│   └── test/
│       └── java/
│           └── com/harbook/example/
│               └── ApplicationTest.java
├── pom.xml
├── Dockerfile
└── README.md
```

## Features

- Spring Boot REST API
- Maven build system
- JUnit 5 tests
- Multi-stage Docker build
- Harbook Bot integration

## Getting Started

### Prerequisites

- Java 21+
- Maven 3.9+

### Installation

```bash
mvn clean install
```

### Running the Application

```bash
mvn spring-boot:run
```

Visit: http://localhost:8080

### Running Tests

```bash
mvn test
```

### Code Quality

```bash
# Run Checkstyle
mvn checkstyle:check

# Format code
mvn spotless:apply
```

## Harbook Bot Integration

This project uses Harbook Bot for:

- ✅ Code quality checks (Checkstyle + google-java-format)
- ✅ Security scanning (Trivy)
- ✅ Test execution (JUnit 5)
- ✅ Docker image scanning

## API Endpoints

- `GET /` - Health check
- `GET /health` - Detailed health check
- `GET /api/products` - List all products
- `GET /api/products/{id}` - Get product by ID
- `POST /api/products` - Create a new product