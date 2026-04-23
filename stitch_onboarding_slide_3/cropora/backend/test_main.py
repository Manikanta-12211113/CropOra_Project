import pytest
from fastapi.testclient import TestClient
from main import app
from database import Base, engine
import models

# Create tables in the test database
Base.metadata.create_all(bind=engine)

client = TestClient(app)

def test_read_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "Welcome to CropOra API!"}

def test_register_user():
    response = client.post(
        "/register",
        json={
            "name": "Pytest User",
            "email": "pytest@cropora.com",
            "phone": "12345",
            "password": "testpassword",
            "role": "farmer"
        }
    )
    # 201 Created on success, 400 Bad Request if already exists
    assert response.status_code in (201, 400)
    if response.status_code == 201:
        data = response.json()
        assert data["email"] == "pytest@cropora.com"

def test_login_user():
    # Login with the user we just ensured exists
    response = client.post(
        "/login",
        data={
            "username": "pytest@cropora.com",
            "password": "testpassword"
        }
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"

def test_analyze_soil_without_auth():
    response = client.post(
        "/analyze",
        json={
            "nitrogen": 45, "phosphorus": 30, "potassium": 82,
            "ph": 6.8, "temperature": 24.5, "humidity": 65, "rainfall": 205
        }
    )
    assert response.status_code == 401 # Unauthorized

@pytest.fixture
def auth_token():
    response = client.post(
        "/login",
        data={"username": "pytest@cropora.com", "password": "testpassword"}
    )
    return response.json()["access_token"]

def test_analyze_soil_with_auth(auth_token):
    response = client.post(
        "/analyze",
        json={
            "nitrogen": 45, "phosphorus": 30, "potassium": 82,
            "ph": 6.8, "temperature": 24.5, "humidity": 65, "rainfall": 205
        },
        headers={"Authorization": f"Bearer {auth_token}"}
    )
    assert response.status_code == 200
    data = response.json()
    assert "crop" in data
    assert "fertilizer" in data
