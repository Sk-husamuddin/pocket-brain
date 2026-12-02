import pytest
import pytest_asyncio
from httpx import AsyncClient, ASGITransport
from datetime import datetime, timezone
import sys
from pathlib import Path

# Add hub to path
sys.path.insert(0, str(Path(__file__).parent))

from main import app


@pytest.fixture(scope="session")
def base_url():
    return "http://test"


@pytest.fixture(scope="session")
def mock_token():
    return "demo-token-123"


@pytest_asyncio.fixture(scope="function")
async def client(mock_token):
    """Async test client with auth header."""
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        ac.headers["X-PB-Token"] = mock_token
        yield ac


@pytest_asyncio.fixture(scope="function")
async def unauth_client():
    """Async test client without auth."""
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac


# Entry fixtures
@pytest.fixture
def sample_entry():
    return {
        "id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
        "type": "todo",
        "title": "Buy groceries",
        "body": "Milk, eggs, bread, fruits",
        "fields": {},
        "tags": ["shopping", "home"],
        "source": "text",
        "status": "saved",
        "risk_tier": "low",
        "confidence": 0.95,
        "flags": [],
        "due_at": "2026-12-03T10:00:00Z",
        "done": False,
        "crop_ref": None,
        "created_at": "2026-12-02T18:00:00Z",
        "updated_at": "2026-12-02T18:00:00Z",
        "revision": 1,
        "links": [],
    }


@pytest.fixture
def tablet_entry():
    return {
        "id": "d4e5f6a7-b8c9-0123-def0-456789012345",
        "type": "tablet",
        "title": "Azithromycin 500mg",
        "body": "Take once daily for 5 days",
        "fields": {
            "drug": "Azithromycin",
            "dose": "500 mg",
            "times": ["08:00"],
            "days": 5,
        },
        "tags": ["medication", "antibiotic"],
        "source": "photo",
        "status": "needs_confirm",
        "risk_tier": "high",
        "confidence": 0.94,
        "flags": [{"code": "risk_tier_high", "reason": "Tablet entries are always high risk"}],
        "due_at": "2026-12-03T08:00:00Z",
        "done": False,
        "crop_ref": "crop_azithro.jpg",
        "created_at": "2026-12-02T18:00:00Z",
        "updated_at": "2026-12-02T18:00:00Z",
        "revision": 1,
        "links": [],
    }


@pytest.fixture
def math_entry():
    return {
        "id": "b8c9d0e1-f2a3-4567-0123-890123456789",
        "type": "math",
        "title": "Grocery bill",
        "body": "Items: 50 + 60 + 45 + 35 + 40",
        "fields": {
            "expression": "50 + 60 + 45 + 35 + 40",
            "written_total": 230,
            "computed_total": 225,
        },
        "tags": ["math", "shopping"],
        "source": "photo",
        "status": "needs_confirm",
        "risk_tier": "high",
        "confidence": 0.97,
        "flags": [
            {"code": "sum_mismatch", "written": 230, "computed": 225},
            {"code": "risk_tier_high", "reason": "Math with sum mismatch is high risk"},
        ],
        "due_at": None,
        "done": False,
        "crop_ref": "crop_math.jpg",
        "created_at": "2026-12-02T16:30:00Z",
        "updated_at": "2026-12-02T16:30:00Z",
        "revision": 1,
        "links": [],
    }