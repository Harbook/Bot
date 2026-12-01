"""Tests for the FastAPI application."""

import pytest
from fastapi.testclient import TestClient

from src.main import app


@pytest.fixture
def client() -> TestClient:
    """Create a test client."""
    return TestClient(app)


def test_root(client: TestClient) -> None:
    """Test root endpoint."""
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_health_check(client: TestClient) -> None:
    """Test health check endpoint."""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "version" in data
    assert "items_count" in data


def test_create_item(client: TestClient) -> None:
    """Test creating a new item."""
    item_data = {
        "name": "Test Item",
        "description": "Test description",
        "price": 49.99,
    }
    response = client.post("/items/", json=item_data)
    assert response.status_code == 201
    data = response.json()
    assert data["name"] == "Test Item"
    assert data["price"] == 49.99
    assert "id" in data


def test_get_item(client: TestClient) -> None:
    """Test getting an item by ID."""
    # Create an item first
    item_data = {
        "name": "Test Item",
        "description": "Test description",
        "price": 49.99,
    }
    create_response = client.post("/items/", json=item_data)
    item_id = create_response.json()["id"]

    # Get the item
    response = client.get(f"/items/{item_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["id"] == item_id
    assert data["name"] == "Test Item"


def test_get_item_not_found(client: TestClient) -> None:
    """Test getting a non-existent item."""
    response = client.get("/items/99999")
    assert response.status_code == 404
    assert response.json()["detail"] == "Item not found"