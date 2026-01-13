"""
Test suite for the FastAPI application
"""
import pytest
from fastapi.testclient import TestClient
from app.main import app, items_db

client = TestClient(app)

@pytest.fixture(autouse=True)
def clear_db():
    """Clear database before each test"""
    items_db.clear()
    yield
    items_db.clear()

def test_health_check():
    """Test health endpoint"""
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"

def test_get_items_empty():
    """Test getting items when database is empty"""
    response = client.get("/items")
    assert response.status_code == 200
    assert response.json() == []

def test_create_item():
    """Test creating a new item"""
    item_data = {
        "name": "Laptop",
        "description": "High-performance laptop",
        "price": 999.99
    }
    response = client.post("/items", json=item_data)
    assert response.status_code == 201
    data = response.json()
    assert data["name"] == "Laptop"
    assert data["price"] == 999.99
    assert "id" in data

def test_create_item_validation():
    """Test item validation"""
    # Invalid price
    response = client.post("/items", json={
        "name": "Test",
        "description": "Test item",
        "price": -10
    })
    assert response.status_code == 422
    
    # Empty name
    response = client.post("/items", json={
        "name": "",
        "description": "Test",
        "price": 10
    })
    assert response.status_code == 422

def test_metrics_endpoint():
    """Test metrics endpoint"""
    response = client.get("/metrics")
    assert response.status_code == 200
    assert "api_requests_total" in response.text

def test_trace_id_header():
    """Test that trace ID is added to response headers"""
    response = client.get("/health")
    assert "X-Trace-ID" in response.headers
