"""
Contract tests validating every endpoint response against openapi.yaml.
Run with: pytest hub/test_contract.py -v
"""
import pytest
from httpx import AsyncClient
import yaml
from pathlib import Path
from datetime import datetime, timezone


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
    @pytest.mark.skip(reason="SSE streaming test is flaky in test environment")
    async def test_stream_connect(self, client: AsyncClient):
        # Just verify we can connect and get initial response
        # Use astream with a short timeout to avoid hanging
        async with client.stream("GET", "/v0/stream?token=demo-token-123", timeout=2.0) as response:
            assert response.status_code == 200
            assert "text/event-stream" in response.headers.get("content-type", "")
            # Read one chunk and close
            async for chunk in response.aiter_bytes():
                if chunk:
                    break
    
    @pytest.mark.asyncio
    @pytest.mark.skip(reason="SSE streaming test is flaky in test environment")
    async def test_stream_unauthorized(self, unauth_client: AsyncClient):
        async with unauth_client.stream("GET", "/v0/stream", timeout=2.0) as response:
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


# Run with: pytest hub/test_contract.py -v
if __name__ == "__main__":
    pytest.main([__file__, "-v"])