# Harbook Bot - Makefile Template
# Usage: make [target]

.PHONY: help install test lint format clean docker-build docker-run

# Variables
PYTHON := python3
PIP := pip3
DOCKER := docker
IMAGE_NAME := $(shell basename $(CURDIR))
IMAGE_TAG := latest

# Default target
help:
	@echo "Available targets:"
	@echo "  install      - Install dependencies"
	@echo "  test         - Run tests"
	@echo "  lint         - Run linters"
	@echo "  format       - Format code"
	@echo "  clean        - Clean build artifacts"
	@echo "  docker-build - Build Docker image"
	@echo "  docker-run   - Run Docker container"
	@echo "  docker-push  - Push Docker image"

# Install dependencies
install:
	$(PIP) install --upgrade pip
	$(PIP) install -r requirements.txt
	$(PIP) install -r requirements-dev.txt

# Run tests
test:
	$(PYTHON) -m pytest -v --cov=src --cov-report=html

# Run linters
lint:
	$(PYTHON) -m ruff check .
	$(PYTHON) -m ruff format --check .

# Format code
format:
	$(PYTHON) -m ruff check --fix .
	$(PYTHON) -m ruff format .

# Clean build artifacts
clean:
	rm -rf build/ dist/ *.egg-info/
	rm -rf .pytest_cache/ htmlcov/ .coverage
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete

# Build Docker image
docker-build:
	$(DOCKER) build -t $(IMAGE_NAME):$(IMAGE_TAG) .

# Run Docker container
docker-run:
	$(DOCKER) run -p 8000:8000 $(IMAGE_NAME):$(IMAGE_TAG)

# Push Docker image
docker-push:
	$(DOCKER) push $(IMAGE_NAME):$(IMAGE_TAG)

# Development server
dev:
	$(PYTHON) main.py

# Security scan
security:
	trivy fs --severity HIGH,CRITICAL .
	trivy image $(IMAGE_NAME):$(IMAGE_TAG)