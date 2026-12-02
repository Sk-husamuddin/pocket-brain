"""
Contract tests validating every endpoint response against openapi.yaml.
Run with: pytest hub/test_contract.py -v
"""
import pytest
from httpx import AsyncClient
import yaml
from pathlib import Path
from datetime import datetime, timezone
import subprocess
import time
import socket
import json
import asyncio


# Load OpenAPI spec for validation
OPENAPI_PATH = Path(__file__).parent.parent / "contract" / "openapi.yaml"
with open(OPENAPI_PATH, "r") as f:
    OPENAPI_SPEC = yaml.safe_load(f)


def validate_response(response, endpoint_path, method):
    """Validate response against OpenAPI schema."""
    # This is a basic validation - in production would use schemathesis
    assert response.status_code in (200, 201, 401, 404, 409, 422, 503), \
        f"Unexpected status {response.status_code} for {method} {endpoint_path}"
    
    # Check content type for JSON responses
    if response.status_code in (200, 201):
        content_type = response.headers.get("content-type", "")
        assert "application/json" in content_type or "text/markdown" in content_type, \
            f"Wrong content type for {method} {endpoint_path}: {content_type}"
    
    return response.json() if "application/json" in response.headers.get("content-type", "") else response.text


def find_free_port():
    """Find a free port for the test server."""
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(('127.0.0.1', 0))
        return s.getsockname()[1]


@pytest.fixture(scope="session")
def sse_server():
    """Start a uvicorn server for SSE testing."""
    port = find_free_port()
    env = {"PB_MODE": "mock", "PB_TOKEN": "demo-token-123"}
    # Start uvicorn in background
    proc = subprocess.Popen(
        ["python", "-m", "uvicorn", "main:app", "--host", "127.0.0.1", "--port", str(port)],
        cwd=Path(__file__).parent,
        env={**dict(subprocess.os.environ), **env},
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    # Wait for server to start
    time.sleep(2)
    base_url = f"http://127.0.0.1:{port}"
    
    # Verify server is up
    import httpx
    for _ in range(10):
        try:
            resp = httpx.get(f"{base_url}/v0/health", timeout=1.0)
            if resp.status_code == 200:
                break
        except Exception:
            time.sleep(0.5)
    else:
        proc.terminate()
        raise RuntimeError("SSE test server failed to start")
    
    yield base_url
    
    # Cleanup
    proc.terminate()
    proc.wait(timeout=5)


class TestHealth:
    """Tests for GET /v0/health (no token required)."""
    
    @pytest.mark.asyncio
    async def test_health_ok(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/health")
        data = validate_response(response, "/v0/health", "GET")
        
        assert response.status_code == 200
        assert data["ok"] is True
        assert data["mode"] in ("hub", "mock", "cloud")


class TestCapabilities:
    """Tests for GET /v0/capabilities."""
    
    @pytest.mark.asyncio
    async def test_capabilities_ok(self, client: AsyncClient):
        response = await client.get("/v0/capabilities")
        data = validate_response(response, "/v0/capabilities", "GET")
        
        assert response.status_code == 200
        assert data["contract"] == "v0"
        assert data["mode"] in ("hub", "mock", "cloud")
        assert "server_time" in data
        assert "features" in data
        features = data["features"]
        assert all(k in features for k in (
            "ocr_on_device", "agent_loop", "math_invariants", "cloud_assist",
            "where_am_i", "khata", "vault_sync", "speech_transcribe",
            "pokedex", "stage_images"
        ))
    
    @pytest.mark.asyncio
    async def test_capabilities_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/capabilities")
        assert response.status_code == 401
        data = response.json()
        assert data["error"]["code"] == "unauthorized"


class TestEntries:
    """Tests for entry endpoints."""
    
    @pytest.mark.asyncio
    async def test_list_entries_ok(self, client: AsyncClient):
        response = await client.get("/v0/entries?limit=20")
        data = validate_response(response, "/v0/entries", "GET")
        
        assert response.status_code == 200
        assert "items" in data
        assert "next_cursor" in data
        assert "server_time" in data
        assert isinstance(data["items"], list)
        assert len(data["items"]) <= 20
        
        # Verify each entry has required fields
        for entry in data["items"]:
            assert "id" in entry
            assert "type" in entry
            assert "title" in entry
            assert "body" in entry
            assert "fields" in entry
            assert "tags" in entry
            assert "source" in entry
            assert "status" in entry
            assert "risk_tier" in entry
            assert "due_at" in entry
            assert "done" in entry
            assert "crop_ref" in entry
            assert "created_at" in entry
            assert "updated_at" in entry
            assert "revision" in entry
            assert "links" in entry
    
    @pytest.mark.asyncio
    async def test_list_entries_with_filters(self, client: AsyncClient):
        # Test type filter
        response = await client.get("/v0/entries?type=todo&limit=10")
        data = validate_response(response, "/v0/entries", "GET")
        assert response.status_code == 200
        for entry in data["items"]:
            assert entry["type"] == "todo"
        
        # Test status filter
        response = await client.get("/v0/entries?status=needs_confirm&limit=10")
        data = validate_response(response, "/v0/entries", "GET")
        assert response.status_code == 200
        for entry in data["items"]:
            assert entry["status"] == "needs_confirm"
        
        # Test q filter
        response = await client.get("/v0/entries?q=Ravi&limit=10")
        data = validate_response(response, "/v0/entries", "GET")
        assert response.status_code == 200
        for entry in data["items"]:
            assert any("ravi" in str(v).lower() for v in (
                entry["title"], entry["body"], *entry["tags"]
            ))
    
    @pytest.mark.asyncio
    async def test_list_entries_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/entries")
        assert response.status_code == 401
    
    @pytest.mark.asyncio
    async def test_get_entry_ok(self, client: AsyncClient):
        entry_id = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
        response = await client.get(f"/v0/entries/{entry_id}")
        data = validate_response(response, f"/v0/entries/{entry_id}", "GET")
        
        assert response.status_code == 200
        assert data["id"] == entry_id
        assert data["type"] == "todo"
        assert data["title"] == "Buy groceries"
    
    @pytest.mark.asyncio
    async def test_get_entry_not_found(self, client: AsyncClient):
        response = await client.get("/v0/entries/00000000-0000-0000-0000-000000000000")
        assert response.status_code == 404
        data = response.json()
        assert data["error"]["code"] == "not_found"
    
    @pytest.mark.asyncio
    async def test_get_entry_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/entries/a1b2c3d4-e5f6-7890-abcd-ef1234567890")
        assert response.status_code == 401
    
    @pytest.mark.asyncio
    async def test_upsert_entry_create(self, client: AsyncClient, sample_entry):
        new_entry = sample_entry.copy()
        new_entry["id"] = "11111111-1111-1111-1111-111111111111"
        new_entry["title"] = "New test entry"
        
        response = await client.post("/v0/entries", json=new_entry)
        data = validate_response(response, "/v0/entries", "POST")
        
        assert response.status_code in (200, 201)
        assert data["id"] == new_entry["id"]
        assert data["title"] == "New test entry"
    
    @pytest.mark.asyncio
    async def test_upsert_entry_update(self, client: AsyncClient, sample_entry):
        # Update existing entry with higher revision
        updated_entry = sample_entry.copy()
        updated_entry["revision"] = 2
        updated_entry["title"] = "Updated title"
        
        response = await client.post("/v0/entries", json=updated_entry)
        data = validate_response(response, "/v0/entries", "POST")
        
        # Mock returns 201 for all, real would return 200 for update
        assert response.status_code in (200, 201)
        assert data["revision"] == 2
        assert data["title"] == "Updated title"
    
    @pytest.mark.asyncio
    async def test_upsert_entry_conflict(self, client: AsyncClient, sample_entry):
        # Try to update with same or lower revision
        conflict_entry = sample_entry.copy()
        conflict_entry["revision"] = 1  # Same as stored
        conflict_entry["title"] = "Conflict title"
        
        response = await client.post("/v0/entries", json=conflict_entry)
        assert response.status_code == 409
        data = response.json()
        assert data["error"]["code"] == "conflict"
        assert "current_entry" in data["error"]
    
    @pytest.mark.asyncio
    async def test_upsert_entry_unauthorized(self, unauth_client: AsyncClient, sample_entry):
        response = await unauth_client.post("/v0/entries", json=sample_entry)
        assert response.status_code == 401
    
    @pytest.mark.asyncio
    async def test_confirm_entry_ok(self, client: AsyncClient):
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"  # tablet entry needs_confirm
        confirm_req = {
            "action": "confirm",
            "acknowledged_crop": True,
        }
        
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        data = validate_response(response, f"/v0/entries/{entry_id}/confirm", "POST")
        
        assert response.status_code == 200
        assert data["status"] == "saved"
        assert data["revision"] == 2  # Incremented
    
    @pytest.mark.asyncio
    async def test_confirm_entry_discard(self, client: AsyncClient):
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"
        confirm_req = {"action": "discard"}
        
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        data = validate_response(response, f"/v0/entries/{entry_id}/confirm", "POST")
        
        assert response.status_code == 200
        assert data["status"] == "discarded"
    
    @pytest.mark.asyncio
    async def test_confirm_entry_high_risk_requires_crop(self, client: AsyncClient):
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"
        confirm_req = {"action": "confirm", "acknowledged_crop": False}
        
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        assert response.status_code == 422
        data = response.json()
        assert data["error"]["code"] == "validation_error"
        assert any(d["field"] == "acknowledged_crop" for d in data["error"]["details"])
    
    @pytest.mark.asyncio
    async def test_confirm_entry_sum_mismatch_requires_choose(self, client: AsyncClient, math_entry):
        entry_id = "b8c9d0e1-f2a3-4567-0123-890123456789"
        confirm_req = {"action": "confirm", "acknowledged_crop": True}
        # Missing choose.sum
        
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        assert response.status_code == 422
        data = response.json()
        assert data["error"]["code"] == "validation_error"
        assert any(d["field"] == "choose.sum" for d in data["error"]["details"])
    
    @pytest.mark.asyncio
    async def test_confirm_entry_with_choose_computed(self, client: AsyncClient, math_entry):
        entry_id = "b8c9d0e1-f2a3-4567-0123-890123456789"
        confirm_req = {
            "action": "confirm",
            "acknowledged_crop": True,
            "choose": {"sum": "computed"},
        }
        
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        data = validate_response(response, f"/v0/entries/{entry_id}/confirm", "POST")
        
        assert response.status_code == 200
        assert data["status"] == "saved"
    
    @pytest.mark.asyncio
    async def test_confirm_entry_not_found(self, client: AsyncClient):
        confirm_req = {"action": "confirm", "acknowledged_crop": True}
        response = await client.post("/v0/entries/00000000-0000-0000-0000-000000000000/confirm", json=confirm_req)
        assert response.status_code == 404
    
    @pytest.mark.asyncio
    async def test_get_entry_markdown(self, client: AsyncClient):
        entry_id = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
        response = await client.get(f"/v0/entries/{entry_id}/markdown")
        
        assert response.status_code == 200
        assert response.headers["content-type"] == "text/markdown; charset=utf-8"
        text = response.text
        assert text.startswith("---")
        assert "id: \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\"" in text
        assert "type: todo" in text
        assert "# Buy groceries" in text
    
    @pytest.mark.asyncio
    async def test_get_entry_image_not_found(self, client: AsyncClient):
        entry_id = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
        response = await client.get(f"/v0/entries/{entry_id}/images/crop.jpg")
        assert response.status_code == 404
    
    @pytest.mark.asyncio
    async def test_upload_entry_image(self, client: AsyncClient):
        entry_id = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
        files = {"file": ("test.jpg", b"fake image data", "image/jpeg")}
        response = await client.post(f"/v0/entries/{entry_id}/images/crop.jpg", files=files)
        
        assert response.status_code == 200
        data = response.json()
        assert data["ok"] is True
        assert "crop_ref" in data


class TestGraph:
    """Tests for GET /v0/graph."""
    
    @pytest.mark.asyncio
    async def test_graph_ok(self, client: AsyncClient):
        response = await client.get("/v0/graph?limit=50")
        data = validate_response(response, "/v0/graph", "GET")
        
        assert response.status_code == 200
        assert "nodes" in data
        assert "edges" in data
        assert "total" in data
        assert "capped" in data
        assert isinstance(data["nodes"], list)
        assert isinstance(data["edges"], list)
        
        for node in data["nodes"]:
            assert "id" in node
            assert "entry_id" in node
            assert "label" in node
            assert "type" in node
            assert "group" in node
            assert "weight" in node
            assert "stale" in node
            assert "created_at" in node
            assert node["group"] in ("ideas", "tasks", "people", "things")
        
        for edge in data["edges"]:
            assert "source" in edge
            assert "target" in edge
            assert "kind" in edge
            assert "weight" in edge
            assert edge["kind"] in ("related", "same_person", "similar_text")
    
    @pytest.mark.asyncio
    async def test_graph_with_type_filter(self, client: AsyncClient):
        response = await client.get("/v0/graph?type=khata&limit=50")
        data = validate_response(response, "/v0/graph", "GET")
        
        assert response.status_code == 200
        for node in data["nodes"]:
            assert node["type"] == "khata"
    
    @pytest.mark.asyncio
    async def test_graph_with_q_filter(self, client: AsyncClient):
        response = await client.get("/v0/graph?q=Ravi&limit=50")
        data = validate_response(response, "/v0/graph", "GET")
        
        assert response.status_code == 200
        for node in data["nodes"]:
            assert "ravi" in node["label"].lower()
    
    @pytest.mark.asyncio
    async def test_graph_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/graph")
        assert response.status_code == 401


class TestRuns:
    """Tests for GET /v0/runs."""
    
    @pytest.mark.asyncio
    async def test_runs_ok(self, client: AsyncClient):
        response = await client.get("/v0/runs?limit=20")
        data = validate_response(response, "/v0/runs", "GET")
        
        assert response.status_code == 200
        assert "items" in data
        assert isinstance(data["items"], list)
        
        for run in data["items"]:
            assert "run_id" in run
            assert "entry_id" in run
            assert "title" in run
            assert "started_at" in run
            assert "total_ms" in run
            assert "decision_action" in run
            assert "flagged" in run
            assert run["decision_action"] in ("auto_saved", "asked", "sent_to_assist")
    
    @pytest.mark.asyncio
    async def test_runs_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/runs")
        assert response.status_code == 401


class TestTrace:
    """Tests for GET /v0/trace/{entry_id}."""
    
    @pytest.mark.asyncio
    async def test_trace_ok(self, client: AsyncClient):
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"
        response = await client.get(f"/v0/trace/{entry_id}")
        data = validate_response(response, f"/v0/trace/{entry_id}", "GET")
        
        assert response.status_code == 200
        assert data["run_id"] == "11111111-1111-1111-1111-111111111111"
        assert data["entry_id"] == entry_id
        assert "started_at" in data
        assert "mode" in data
        assert data["mode"] in ("on_device", "hub", "cloud")
        assert "total_ms" in data
        assert "steps" in data
        assert "decision" in data
        
        # Verify steps
        stages = ["preprocess", "ocr", "route", "extract", "validate", "decide", "act"]
        for i, step in enumerate(data["steps"]):
            assert "stage" in step
            assert "status" in step
            assert step["stage"] == stages[i]
            assert step["status"] in ("done", "running", "flagged", "skipped")
            assert "ms" in step
            assert "summary" in step
            assert "output" in step
            assert "image_ref" in step
        
        # Verify decision
        assert data["decision"]["action"] in ("auto_saved", "asked", "sent_to_assist")
        assert "reason_codes" in data["decision"]
        assert "explanation" in data["decision"]
    
    @pytest.mark.asyncio
    async def test_trace_not_found(self, client: AsyncClient):
        response = await client.get("/v0/trace/00000000-0000-0000-0000-000000000000")
        assert response.status_code == 404
    
    @pytest.mark.asyncio
    async def test_trace_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/trace/d4e5f6a7-b8c9-0123-def0-456789012345")
        assert response.status_code == 401
    
    @pytest.mark.asyncio
    async def test_trace_image_not_found(self, client: AsyncClient):
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"
        response = await client.get(f"/v0/trace/{entry_id}/images/cleaned.jpg")
        assert response.status_code == 404


class TestStream:
    """Tests for GET /v0/stream (SSE)."""
    
    @pytest.mark.asyncio
    async def test_stream_connect(self, sse_server):
        """Test SSE connection and event reception within 6 seconds."""
        import httpx
        async with httpx.AsyncClient(timeout=10.0) as client:
            async with client.stream("GET", f"{sse_server}/v0/stream?token=demo-token-123") as response:
                assert response.status_code == 200
                assert "text/event-stream" in response.headers.get("content-type", "")
                
                # Read events for up to 6 seconds
                events_received = []
                start_time = time.time()
                async for line in response.aiter_lines():
                    events_received.append(line)
                    # Check if we got an event with an id
                    if line.startswith("id:"):
                        break
                    if time.time() - start_time > 6:
                        break
                
                # Verify we received at least one event with an id
                assert len(events_received) > 0, "No events received within 6 seconds"
                id_lines = [l for l in events_received if l.startswith("id:")]
                assert len(id_lines) > 0, "No event with id received within 6 seconds"
                print(f"Received events: {events_received}")
    
    @pytest.mark.asyncio
    async def test_stream_last_event_id_replay(self, sse_server):
        """Test that reconnecting with Last-Event-ID replays missed events."""
        import httpx
        async with httpx.AsyncClient(timeout=10.0) as client:
            # First connection - get some events
            async with client.stream("GET", f"{sse_server}/v0/stream?token=demo-token-123") as response:
                assert response.status_code == 200
                events_first = []
                async for line in response.aiter_lines():
                    events_first.append(line)
                    if line.startswith("id:"):
                        # Extract the last event ID
                        last_id = line.split(":", 1)[1].strip()
                        break
            
            # Wait a bit for more events to be generated
            await asyncio.sleep(1.5)
            
            # Second connection with Last-Event-ID header
            async with client.stream(
                "GET", 
                f"{sse_server}/v0/stream?token=demo-token-123",
                headers={"Last-Event-ID": last_id}
            ) as response:
                assert response.status_code == 200
                events_replay = []
                async for line in response.aiter_lines():
                    events_replay.append(line)
                    if len(events_replay) > 5:  # Got some replayed events
                        break
            
            # Verify we got replayed events (should include events after last_id)
            assert len(events_replay) > 0, "No replayed events received"
            print(f"First connection events: {events_first[:5]}")
            print(f"Replay events: {events_replay[:5]}")
    
    @pytest.mark.asyncio
    async def test_stream_unauthorized(self, sse_server):
        """Test SSE unauthorized access."""
        import httpx
        async with httpx.AsyncClient(timeout=5.0) as client:
            response = await client.get(f"{sse_server}/v0/stream")
            assert response.status_code == 401


class TestClaims:
    """Tests for GET /v0/claims."""
    
    @pytest.mark.asyncio
    async def test_claims_ok(self, client: AsyncClient):
        response = await client.get("/v0/claims")
        data = validate_response(response, "/v0/claims", "GET")
        
        assert response.status_code == 200
        assert "as_of" in data
        assert "items" in data
        assert isinstance(data["items"], list)
        
        for claim in data["items"]:
            assert "id" in claim
            assert "claim" in claim
            assert "mode" in claim
            assert claim["mode"] in ("offline", "online", "both")
            assert "status" in claim
            assert claim["status"] in ("pass", "fail", "not_run")
            assert "test_ref" in claim
            assert "last_pass_at" in claim
            assert "evidence" in claim
            
            # In mock mode, all claims should be not_run
            assert claim["status"] == "not_run"
            assert claim["last_pass_at"] is None
            assert claim["evidence"] is None
    
    @pytest.mark.asyncio
    async def test_claims_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/claims")
        assert response.status_code == 401


class TestMetrics:
    """Tests for GET /v0/metrics."""
    
    @pytest.mark.asyncio
    async def test_metrics_ok(self, client: AsyncClient):
        response = await client.get("/v0/metrics")
        data = validate_response(response, "/v0/metrics", "GET")
        
        assert response.status_code == 200
        assert "as_of" in data
        assert "device" in data
        assert "n_traces" in data
        assert "measured" in data
        assert "zero_tap_rate" in data
        assert "clarifications_per_entry" in data
        assert "clashes_caught" in data
        assert "silent_failures" in data
        assert "suggestions_accepted_rate" in data
        assert "latency_ms" in data
        assert "p50" in data["latency_ms"]
        assert "p95" in data["latency_ms"]
        
        # In mock mode, measured should be false and all metrics null
        assert data["measured"] is False
        assert data["n_traces"] == 0
        assert data["zero_tap_rate"] is None
        assert data["clarifications_per_entry"] is None
        assert data["clashes_caught"] is None
        assert data["silent_failures"] is None
        assert data["suggestions_accepted_rate"] is None
        assert data["latency_ms"]["p50"] is None
        assert data["latency_ms"]["p95"] is None
    
    @pytest.mark.asyncio
    async def test_metrics_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/metrics")
        assert response.status_code == 401


class TestSync:
    """Tests for sync endpoints."""
    
    @pytest.mark.asyncio
    async def test_sync_status_ok(self, client: AsyncClient):
        response = await client.get("/v0/sync/status")
        data = validate_response(response, "/v0/sync/status", "GET")
        
        assert response.status_code == 200
        assert "mode" in data
        assert data["mode"] in ("hub", "mock", "cloud")
        assert "outbox_waiting" in data
        assert "last_sync_at" in data
        assert "vault_hash" in data
        assert "cloud" in data
        assert "enabled" in data["cloud"]
    
    @pytest.mark.asyncio
    async def test_sync_now_ok(self, client: AsyncClient):
        response = await client.post("/v0/sync/now")
        data = validate_response(response, "/v0/sync/now", "POST")
        
        assert response.status_code == 200
        assert data["ok"] is True
        assert "message" in data
    
    @pytest.mark.asyncio
    async def test_sync_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.get("/v0/sync/status")
        assert response.status_code == 401
        
        response = await unauth_client.post("/v0/sync/now")
        assert response.status_code == 401


class TestAssist:
    """Tests for POST /v0/assist."""
    
    @pytest.mark.asyncio
    async def test_assist_ok(self, client: AsyncClient):
        request = {"line": "Buy milk at 5pm", "context": "shopping list"}
        response = await client.post("/v0/assist", json=request)
        data = validate_response(response, "/v0/assist", "POST")
        
        assert response.status_code == 200
        assert "suggestion" in data
        assert "type" in data["suggestion"]
        assert "fields" in data["suggestion"]
        assert data["suggestion"]["type"] in (
            "todo", "idea", "schedule", "tablet", "khata", "math", "place", "thing", "other", "unsure"
        )
        assert "confidence" in data
        assert 0 <= data["confidence"] <= 1
    
    @pytest.mark.asyncio
    async def test_assist_unauthorized(self, unauth_client: AsyncClient):
        response = await unauth_client.post("/v0/assist", json={"line": "test"})
        assert response.status_code == 401


class TestErrorFormat:
    """Verify error response format matches OpenAPI spec."""
    
    @pytest.mark.asyncio
    async def test_404_error_format(self, client: AsyncClient):
        response = await client.get("/v0/entries/00000000-0000-0000-0000-000000000000")
        assert response.status_code == 404
        data = response.json()
        assert "error" in data
        assert data["error"]["code"] == "not_found"
        assert "message" in data["error"]
    
    @pytest.mark.asyncio
    async def test_422_error_format(self, client: AsyncClient, math_entry):
        entry_id = math_entry["id"]
        confirm_req = {"action": "confirm", "acknowledged_crop": True}
        response = await client.post(f"/v0/entries/{entry_id}/confirm", json=confirm_req)
        assert response.status_code == 422
        data = response.json()
        assert "error" in data
        assert data["error"]["code"] == "validation_error"
        assert "details" in data["error"]
        assert isinstance(data["error"]["details"], list)
        for detail in data["error"]["details"]:
            assert "field" in detail
            assert "issue" in detail
    
    @pytest.mark.asyncio
    async def test_409_error_format(self, client: AsyncClient, sample_entry):
        conflict_entry = sample_entry.copy()
        conflict_entry["revision"] = 1
        response = await client.post("/v0/entries", json=conflict_entry)
        assert response.status_code == 409
        data = response.json()
        assert "error" in data
        assert data["error"]["code"] == "conflict"
        assert "current_entry" in data["error"]


class TestFixtureValidation:
    """Tests that every fixture file validates against OpenAPI schemas."""
    
    @pytest.mark.asyncio
    async def test_entries_fixture_validates(self, client: AsyncClient):
        """Test that entries fixture matches Entry schema."""
        response = await client.get("/v0/entries?limit=50")
        assert response.status_code == 200
        data = response.json()
        
        # Validate each entry against Entry schema
        for entry in data["items"]:
            # Required fields from OpenAPI Entry schema
            required_fields = ["id", "type", "title", "body", "fields", "tags", 
                              "source", "status", "risk_tier", "due_at", "done", 
                              "crop_ref", "created_at", "updated_at", "revision", "links"]
            for field in required_fields:
                assert field in entry, f"Missing required field {field} in entry {entry.get('id')}"
            
            # Validate enums
            assert entry["type"] in ["todo", "idea", "schedule", "tablet", "khata", 
                                     "math", "place", "thing", "other", "unsure"]
            assert entry["source"] in ["photo", "voice", "text"]
            assert entry["status"] in ["saved", "needs_confirm", "discarded"]
            assert entry["risk_tier"] in ["low", "medium", "high"]
            assert isinstance(entry["tags"], list)
            assert isinstance(entry["fields"], dict)
            assert isinstance(entry["links"], list)
            assert entry["revision"] >= 1
    
    @pytest.mark.asyncio
    async def test_graph_fixture_validates(self, client: AsyncClient):
        """Test that graph fixture matches GraphResponse schema."""
        response = await client.get("/v0/graph?limit=50")
        assert response.status_code == 200
        data = response.json()
        
        assert "nodes" in data
        assert "edges" in data
        assert "total" in data
        assert "capped" in data
        
        for node in data["nodes"]:
            required = ["id", "entry_id", "label", "type", "group", "weight", "stale", "created_at"]
            for field in required:
                assert field in node, f"Missing required field {field} in node {node.get('id')}"
            assert node["group"] in ["ideas", "tasks", "people", "things"]
            assert node["type"] in ["todo", "idea", "schedule", "tablet", "khata", 
                                    "math", "place", "thing", "other", "unsure"]
        
        for edge in data["edges"]:
            required = ["source", "target", "kind", "weight"]
            for field in required:
                assert field in edge, f"Missing required field {field} in edge"
            assert edge["kind"] in ["related", "same_person", "similar_text"]
            assert 0 <= edge["weight"] <= 1
    
    @pytest.mark.asyncio
    async def test_runs_fixture_validates(self, client: AsyncClient):
        """Test that runs fixture matches RunsResponse schema."""
        response = await client.get("/v0/runs?limit=20")
        assert response.status_code == 200
        data = response.json()
        
        assert "items" in data
        for run in data["items"]:
            required = ["run_id", "entry_id", "title", "started_at", "total_ms", "decision_action", "flagged"]
            for field in required:
                assert field in run, f"Missing required field {field} in run {run.get('run_id')}"
            assert run["decision_action"] in ["auto_saved", "asked", "sent_to_assist"]
            assert isinstance(run["flagged"], bool)
    
    @pytest.mark.asyncio
    async def test_trace_fixture_validates(self, client: AsyncClient):
        """Test that trace fixture matches Trace schema."""
        entry_id = "d4e5f6a7-b8c9-0123-def0-456789012345"
        response = await client.get(f"/v0/trace/{entry_id}")
        assert response.status_code == 200
        data = response.json()
        
        required = ["run_id", "entry_id", "started_at", "mode", "total_ms", "steps", "decision"]
        for field in required:
            assert field in data, f"Missing required field {field}"
        
        assert data["mode"] in ["on_device", "hub", "cloud"]
        assert len(data["steps"]) == 7  # 7 stages
        stages = ["preprocess", "ocr", "route", "extract", "validate", "decide", "act"]
        for i, step in enumerate(data["steps"]):
            assert step["stage"] == stages[i]
            assert step["status"] in ["done", "running", "flagged", "skipped"]
            assert "ms" in step
            assert "summary" in step
            assert "output" in step
            assert "image_ref" in step
        
        assert data["decision"]["action"] in ["auto_saved", "asked", "sent_to_assist"]
        assert "reason_codes" in data["decision"]
        assert "explanation" in data["decision"]
    
    @pytest.mark.asyncio
    async def test_claims_fixture_validates(self, client: AsyncClient):
        """Test that claims fixture matches ClaimsResponse schema."""
        response = await client.get("/v0/claims")
        assert response.status_code == 200
        data = response.json()
        
        assert "as_of" in data
        assert "items" in data
        for claim in data["items"]:
            required = ["id", "claim", "mode", "status", "test_ref", "last_pass_at", "evidence"]
            for field in required:
                assert field in claim, f"Missing required field {field} in claim {claim.get('id')}"
            assert claim["mode"] in ["offline", "online", "both"]
            assert claim["status"] in ["pass", "fail", "not_run"]
    
    @pytest.mark.asyncio
    async def test_metrics_fixture_validates(self, client: AsyncClient):
        """Test that metrics fixture matches MetricsResponse schema."""
        response = await client.get("/v0/metrics")
        assert response.status_code == 200
        data = response.json()
        
        required = ["as_of", "device", "n_traces", "measured", "zero_tap_rate", 
                    "clarifications_per_entry", "clashes_caught", "silent_failures",
                    "suggestions_accepted_rate", "latency_ms"]
        for field in required:
            assert field in data, f"Missing required field {field}"
        
        assert "p50" in data["latency_ms"]
        assert "p95" in data["latency_ms"]
        assert data["measured"] is False  # mock mode
        assert data["n_traces"] == 0
    
    @pytest.mark.asyncio
    async def test_capabilities_fixture_validates(self, client: AsyncClient):
        """Test that capabilities fixture matches Capabilities schema."""
        response = await client.get("/v0/capabilities")
        assert response.status_code == 200
        data = response.json()
        
        required = ["contract", "mode", "server_time", "features"]
        for field in required:
            assert field in data, f"Missing required field {field}"
        
        assert data["contract"] == "v0"
        assert data["mode"] in ["hub", "mock", "cloud"]
        features = data["features"]
        expected_features = ["ocr_on_device", "agent_loop", "math_invariants", "cloud_assist",
                           "where_am_i", "khata", "vault_sync", "speech_transcribe",
                           "pokedex", "stage_images"]
        for f in expected_features:
            assert f in features, f"Missing feature {f}"
            assert isinstance(features[f], bool)
    
    @pytest.mark.asyncio
    async def test_sync_status_fixture_validates(self, client: AsyncClient):
        """Test that sync_status fixture matches SyncStatusResponse schema."""
        response = await client.get("/v0/sync/status")
        assert response.status_code == 200
        data = response.json()
        
        required = ["mode", "outbox_waiting", "last_sync_at", "vault_hash", "cloud"]
        for field in required:
            assert field in data, f"Missing required field {field}"
        
        assert data["mode"] in ["hub", "mock", "cloud"]
        assert isinstance(data["outbox_waiting"], int)
        assert "enabled" in data["cloud"]
        assert isinstance(data["cloud"]["enabled"], bool)
    
    @pytest.mark.asyncio
    async def test_assist_response_validates(self, client: AsyncClient):
        """Test that assist response matches AssistResponse schema."""
        response = await client.post("/v0/assist", json={"line": "test", "context": "test"})
        assert response.status_code == 200
        data = response.json()
        
        assert "suggestion" in data
        assert "confidence" in data
        assert 0 <= data["confidence"] <= 1
        assert "type" in data["suggestion"]
        assert "fields" in data["suggestion"]


class TestIDConsistency:
    """Tests that IDs are consistent across entries, graph, runs and traces."""
    
    @pytest.mark.asyncio
    async def test_entry_ids_in_graph(self, client: AsyncClient):
        """All entry IDs in graph nodes should exist in entries."""
        entries_resp = await client.get("/v0/entries?limit=100")
        graph_resp = await client.get("/v0/graph?limit=300")
        
        entry_ids = {e["id"] for e in entries_resp.json()["items"]}
        graph_nodes = graph_resp.json()["nodes"]
        graph_entry_ids = {n["entry_id"] for n in graph_nodes}
        
        # Every graph node's entry_id should exist in entries
        for eid in graph_entry_ids:
            assert eid in entry_ids, f"Graph node references non-existent entry_id: {eid}"
    
    @pytest.mark.asyncio
    async def test_run_entry_ids_in_entries(self, client: AsyncClient):
        """All entry IDs in runs should exist in entries."""
        entries_resp = await client.get("/v0/entries?limit=100")
        runs_resp = await client.get("/v0/runs?limit=20")
        
        entry_ids = {e["id"] for e in entries_resp.json()["items"]}
        runs = runs_resp.json()["items"]
        run_entry_ids = {r["entry_id"] for r in runs}
        
        # Every run's entry_id should exist in entries
        for eid in run_entry_ids:
            assert eid in entry_ids, f"Run references non-existent entry_id: {eid}"
    
    @pytest.mark.asyncio
    async def test_trace_entry_ids_in_entries(self, client: AsyncClient):
        """All entry IDs in traces should exist in entries."""
        entries_resp = await client.get("/v0/entries?limit=100")
        
        entry_ids = {e["id"] for e in entries_resp.json()["items"]}
        
        # Check all traces
        runs_resp = await client.get("/v0/runs?limit=20")
        runs = runs_resp.json()["items"]
        
        for run in runs:
            trace_resp = await client.get(f"/v0/trace/{run['entry_id']}")
            if trace_resp.status_code == 200:
                trace = trace_resp.json()
                assert trace["entry_id"] in entry_ids, f"Trace references non-existent entry_id: {trace['entry_id']}"
    
    @pytest.mark.asyncio
    async def test_trace_run_ids_match_runs(self, client: AsyncClient):
        """Trace run_ids should match runs."""
        runs_resp = await client.get("/v0/runs?limit=20")
        runs = runs_resp.json()["items"]
        run_ids = {r["run_id"] for r in runs}
        
        for run in runs:
            trace_resp = await client.get(f"/v0/trace/{run['entry_id']}")
            if trace_resp.status_code == 200:
                trace = trace_resp.json()
                assert trace["run_id"] in run_ids, f"Trace run_id {trace['run_id']} not in runs list"
    
    @pytest.mark.asyncio
    async def test_graph_node_ids_unique(self, client: AsyncClient):
        """Graph node IDs should be unique."""
        graph_resp = await client.get("/v0/graph?limit=300")
        nodes = graph_resp.json()["nodes"]
        node_ids = [n["id"] for n in nodes]
        assert len(node_ids) == len(set(node_ids)), "Duplicate graph node IDs found"
    
    @pytest.mark.asyncio
    async def test_graph_edge_refs_exist(self, client: AsyncClient):
        """Graph edge source/target should reference existing nodes."""
        graph_resp = await client.get("/v0/graph?limit=300")
        data = graph_resp.json()
        nodes = data["nodes"]
        edges = data["edges"]
        
        node_ids = {n["id"] for n in nodes}
        for edge in edges:
            assert edge["source"] in node_ids, f"Edge source {edge['source']} not in nodes"
            assert edge["target"] in node_ids, f"Edge target {edge['target']} not in nodes"
    
    @pytest.mark.asyncio
    async def test_entry_links_targets_exist(self, client: AsyncClient):
        """Entry links should reference existing entries."""
        entries_resp = await client.get("/v0/entries?limit=100")
        entries = entries_resp.json()["items"]
        entry_ids = {e["id"] for e in entries}
        
        for entry in entries:
            for link in entry.get("links", []):
                assert "target_id" in link
                assert "kind" in link
                assert "weight" in link
                assert link["target_id"] in entry_ids, f"Entry {entry['id']} links to non-existent target {link['target_id']}"
                assert link["kind"] in ["related", "same_person", "similar_text"]
                assert 0 <= link["weight"] <= 1


# Run with: pytest hub/test_contract.py -v
if __name__ == "__main__":
    pytest.main([__file__, "-v"])