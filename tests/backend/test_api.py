import pytest
from httpx import AsyncClient, ASGITransport
from app.main import app


@pytest.fixture
async def client():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac


@pytest.mark.asyncio
async def test_health_check(client: AsyncClient):
    response = await client.get("/api/v1/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "online"
    assert "version" in data


@pytest.mark.asyncio
async def test_root(client: AsyncClient):
    response = await client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert data["name"] == "JARVIS OS"
    assert data["status"] == "online"


@pytest.mark.asyncio
async def test_create_user(client: AsyncClient):
    response = await client.post("/api/v1/users", json={
        "username": "test_user",
        "display_name": "Test User",
    })
    assert response.status_code == 200
    data = response.json()
    assert data["username"] == "test_user"
    assert "id" in data


@pytest.mark.asyncio
async def test_get_conversations(client: AsyncClient):
    response = await client.get("/api/v1/conversations")
    assert response.status_code == 200


@pytest.mark.asyncio
async def test_get_tools(client: AsyncClient):
    response = await client.get("/api/v1/tools")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
