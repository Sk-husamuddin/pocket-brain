import os
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from typing import Optional
from uuid import UUID, uuid4

from fastapi import FastAPI, Header, HTTPException, Query, Request, UploadFile, File, Depends, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import PlainTextResponse, JSONResponse
from pydantic import BaseModel
from sse_starlette.sse import EventSourceResponse

from models import (
    Entry, EntryType, EntrySource, EntryStatus, RiskTier,
    EntriesResponse, ConfirmRequest, GraphResponse, RunsResponse,
    Trace, RunSummary, ClaimsResponse, MetricsResponse,
    SyncStatusResponse, AssistRequest, AssistResponse,
    Capabilities, HealthResponse, Features, Mode,
    ConfirmAction, SumChoice,
)
from fixtures import (
    get_entries, get_entry, get_graph, get_runs, get_trace,
    get_claims, get_metrics, get_capabilities, get_sync_status,
    filter_entries,
)
from stream import event_generator, replay_events, add_event
from auth import verify_token, require_token


# Mock token for demo
MOCK_TOKEN = os.getenv("PB_TOKEN", "demo-token-123")
PB_MODE = os.getenv("PB_MODE", "mock")


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    print(f"Starting Pocket Brain Hub in {PB_MODE} mode")
    yield
    # Shutdown
    print("Shutting down Pocket Brain Hub")


app = FastAPI(
    title="Pocket Brain API",
    version="v0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS - allow any origin in demo mode
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Health check (no token required)
@app.get("/v0/health", response_model=HealthResponse, tags=["Health"])
async def health():
    return HealthResponse(ok=True, mode=Mode(PB_MODE))


# Capabilities
@app.get("/v0/capabilities", response_model=Capabilities, tags=["Capabilities"])
async def capabilities(token: str = Depends(require_token)):
    caps = get_capabilities()
    caps["mode"] = PB_MODE
    return Capabilities(**caps)


# List entries
@app.get("/v0/entries", response_model=EntriesResponse, tags=["Entries"])
async def list_entries(
    request: Request,
    since: Optional[str] = Query(None),
    type: Optional[EntryType] = Query(None, alias="type"),
    status: Optional[EntryStatus] = Query(None),
    q: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    cursor: Optional[str] = Query(None),
    token: str = Depends(require_token),
):
    items, next_cursor = filter_entries(since, type, status, q, limit, cursor)
    return EntriesResponse(
        items=[Entry(**e) for e in items],
        next_cursor=next_cursor,
        server_time=datetime.now(timezone.utc),
    )


# Get single entry
@app.get("/v0/entries/{id}", response_model=Entry, tags=["Entries"])
async def get_entry_endpoint(id: UUID, token: str = Depends(require_token)):
    entry = get_entry(str(id))
    if not entry:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Entry not found"}}
        )
    return Entry(**entry)


# Upsert entry (create or update)
@app.post("/v0/entries", response_model=Entry, status_code=201, tags=["Entries"])
async def upsert_entry(entry: Entry, token: str = Depends(require_token)):
    # Check for existing entry with same id
    existing = get_entry(str(entry.id))
    if existing:
        # If revision is not higher, return 409 conflict
        if entry.revision <= existing["revision"]:
            raise HTTPException(
                status_code=409,
                detail={
                    "error": {
                        "code": "conflict",
                        "message": "Revision conflict",
                        "details": [
                            {"field": "revision", "issue": f"provided revision {entry.revision} is not higher than stored revision {existing['revision']}"}
                        ],
                        "current_entry": existing,
                    }
                }
            )
        # Update existing entry (in mock, just return updated entry with incremented revision)
        existing_copy = existing.copy()
        existing_copy.update(entry.model_dump())
        existing_copy["revision"] = entry.revision
        existing_copy["updated_at"] = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
        return Entry(**existing_copy)
    
    # New entry
    return entry


# Confirm entry
@app.post("/v0/entries/{id}/confirm", response_model=Entry, tags=["Entries"])
async def confirm_entry(
    id: UUID,
    confirm_req: ConfirmRequest,
    token: str = Depends(require_token),
):
    entry = get_entry(str(id))
    if not entry:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Entry not found"}}
        )
    
    # Validate high-risk entry requires acknowledged_crop
    if entry["risk_tier"] == "high" and confirm_req.action == ConfirmAction.CONFIRM:
        if not confirm_req.acknowledged_crop:
            raise HTTPException(
                status_code=422,
                detail={"error": {"code": "validation_error", "message": "High-risk entry requires acknowledged_crop=true", "details": [{"field": "acknowledged_crop", "issue": "must be true for high-risk entries"}]}}
            )
    
    # Validate sum_mismatch requires choose.sum
    has_sum_mismatch = any(f.get("code") == "sum_mismatch" for f in entry.get("flags", []))
    if has_sum_mismatch and confirm_req.action == ConfirmAction.CONFIRM:
        if not confirm_req.choose or not confirm_req.choose.get("sum"):
            raise HTTPException(
                status_code=422,
                detail={"error": {"code": "validation_error", "message": "Sum mismatch requires choose.sum", "details": [{"field": "choose.sum", "issue": "required when entry has sum_mismatch flag"}]}}
            )
    
    # Create a copy to avoid modifying the fixture
    entry_copy = entry.copy()
    
    # Apply edits
    if confirm_req.edits:
        if "title" in confirm_req.edits:
            entry_copy["title"] = confirm_req.edits["title"]
        if "fields" in confirm_req.edits:
            entry_copy["fields"] = entry_copy.get("fields", {}).copy()
            entry_copy["fields"].update(confirm_req.edits["fields"])
    
    # Update status and revision
    entry_copy["status"] = EntryStatus.SAVED if confirm_req.action == ConfirmAction.CONFIRM else EntryStatus.DISCARDED
    entry_copy["revision"] = entry_copy.get("revision", 1) + 1
    entry_copy["updated_at"] = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
    
    # Emit event
    add_event("entry.updated", entry_copy)
    
    return Entry(**entry_copy)


# Get entry markdown
@app.get("/v0/entries/{id}/markdown", tags=["Entries"])
async def get_entry_markdown(id: UUID, token: str = Depends(require_token)):
    entry = get_entry(str(id))
    if not entry:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Entry not found"}}
        )
    
    # Build YAML front matter
    yaml_fields = [
        f'id: "{entry["id"]}"',
        f'type: {entry["type"]}',
        f'title: "{entry["title"]}"',
        f'body: "{entry["body"]}"',
        f'tags: {entry["tags"]}',
        f'source: {entry["source"]}',
        f'status: {entry["status"]}',
        f'risk_tier: {entry["risk_tier"]}',
    ]
    
    if entry["confidence"] is not None:
        yaml_fields.append(f'confidence: {entry["confidence"]}')
    
    if entry["due_at"]:
        yaml_fields.append(f'due_at: "{entry["due_at"]}"')
    
    yaml_fields.extend([
        f'done: {str(entry["done"]).lower()}',
        f'crop_ref: {entry["crop_ref"] or "null"}',
        f'created_at: "{entry["created_at"]}"',
        f'updated_at: "{entry["updated_at"]}"',
        f'revision: {entry["revision"]}',
    ])
    
    front_matter = "---\n" + "\n".join(yaml_fields) + "\n---\n"
    body = f"# {entry['title']}\n{entry['body']}\n"
    
    return Response(content=front_matter + body, media_type="text/markdown")


# Get entry image
@app.get("/v0/entries/{id}/images/{name}", tags=["Entries"])
async def get_entry_image(id: UUID, name: str, token: str = Depends(require_token)):
    entry = get_entry(str(id))
    if not entry:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Entry not found"}}
        )
    
    # In mock mode, return 404 for images (placeholder shown by web)
    raise HTTPException(
        status_code=404,
        detail={"error": {"code": "not_found", "message": "Image not found"}}
    )


# Upload entry image
@app.post("/v0/entries/{id}/images/{name}", tags=["Entries"])
async def upload_entry_image(
    id: UUID,
    name: str,
    file: UploadFile = File(...),
    token: str = Depends(require_token),
):
    entry = get_entry(str(id))
    if not entry:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Entry not found"}}
        )
    
    # In mock mode, just acknowledge
    crop_ref = f"{name}_{uuid4().hex[:8]}.jpg"
    return {"ok": True, "crop_ref": crop_ref}


# Graph
@app.get("/v0/graph", response_model=GraphResponse, tags=["Graph"])
async def graph(
    type: Optional[EntryType] = Query(None),
    q: Optional[str] = Query(None),
    limit: int = Query(300, ge=1, le=300),
    token: str = Depends(require_token),
):
    graph_data = get_graph()
    nodes = graph_data["nodes"]
    edges = graph_data["edges"]
    
    if type:
        nodes = [n for n in nodes if n["type"] == type.value]
        node_ids = {n["id"] for n in nodes}
        edges = [e for e in edges if e["source"] in node_ids and e["target"] in node_ids]
    
    if q:
        q_lower = q.lower()
        nodes = [n for n in nodes if q_lower in n["label"].lower()]
        node_ids = {n["id"] for n in nodes}
        edges = [e for e in edges if e["source"] in node_ids and e["target"] in node_ids]
    
    nodes = nodes[:limit]
    node_ids = {n["id"] for n in nodes}
    edges = [e for e in edges if e["source"] in node_ids and e["target"] in node_ids]
    
    return GraphResponse(
        nodes=nodes,
        edges=edges,
        total=graph_data["total"],
        capped=graph_data["capped"],
    )


# Runs
@app.get("/v0/runs", response_model=RunsResponse, tags=["Runs"])
async def runs(limit: int = Query(20, ge=1, le=100), token: str = Depends(require_token)):
    runs_data = get_runs(limit)
    return RunsResponse(items=[RunSummary(**r) for r in runs_data])


# Trace
@app.get("/v0/trace/{entry_id}", response_model=Trace, tags=["Trace"])
async def trace(entry_id: UUID, token: str = Depends(require_token)):
    trace_data = get_trace(str(entry_id))
    if not trace_data:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Trace not found"}}
        )
    return Trace(**trace_data)


# Trace image
@app.get("/v0/trace/{entry_id}/images/{name}", tags=["Trace"])
async def trace_image(entry_id: UUID, name: str, token: str = Depends(require_token)):
    trace_data = get_trace(str(entry_id))
    if not trace_data:
        raise HTTPException(
            status_code=404,
            detail={"error": {"code": "not_found", "message": "Trace not found"}}
        )
    
    # In mock mode, return 404
    raise HTTPException(
        status_code=404,
        detail={"error": {"code": "not_found", "message": "Image not found"}}
    )


# Stream (SSE)
@app.get("/v0/stream", tags=["Stream"])
async def stream(
    request: Request,
    token: str = Depends(verify_token),
    last_event_id: Optional[str] = Header(default=None, alias="Last-Event-ID"),
):
    # Replay missed events
    replay = await replay_events(last_event_id)
    
    async def event_publisher():
        # Send replayed events first
        for event in replay:
            yield event
        
        # Then stream new events
        async for event in event_generator():
            if await request.is_disconnected():
                break
            yield event
    
    return EventSourceResponse(event_publisher())


# Claims
@app.get("/v0/claims", response_model=ClaimsResponse, tags=["Claims"])
async def claims(token: str = Depends(require_token)):
    claims_data = get_claims()
    return ClaimsResponse(**claims_data)


# Metrics
@app.get("/v0/metrics", response_model=MetricsResponse, tags=["Metrics"])
async def metrics(token: str = Depends(require_token)):
    metrics_data = get_metrics()
    return MetricsResponse(**metrics_data)


# Sync status
@app.get("/v0/sync/status", response_model=SyncStatusResponse, tags=["Sync"])
async def sync_status(token: str = Depends(require_token)):
    sync_data = get_sync_status()
    sync_data["mode"] = PB_MODE
    return SyncStatusResponse(**sync_data)


# Sync now
@app.post("/v0/sync/now", tags=["Sync"])
async def sync_now(token: str = Depends(require_token)):
    if PB_MODE == "mock":
        return {"ok": True, "message": "Sync initiated (mock mode)"}
    # In real mode, would trigger sync
    return {"ok": True, "message": "Sync initiated"}


# Assist
@app.post("/v0/assist", response_model=AssistResponse, tags=["Assist"])
async def assist(request: AssistRequest, token: str = Depends(require_token)):
    # Mock assist response
    line_lower = request.line.lower()
    
    if "milk" in line_lower or "buy" in line_lower:
        suggestion = {
            "type": "todo",
            "fields": {
                "title": "Buy milk",
            }
        }
        confidence = 0.88
    elif "meeting" in line_lower or "standup" in line_lower:
        suggestion = {
            "type": "schedule",
            "fields": {
                "title": "Team standup",
                "due_at": "2026-12-03T09:00:00Z",
            }
        }
        confidence = 0.92
    elif "azithromycin" in line_lower or "paracetamol" in line_lower:
        suggestion = {
            "type": "tablet",
            "fields": {
                "drug": "Azithromycin",
                "dose": "500 mg",
            }
        }
        confidence = 0.94
    elif "ravi" in line_lower and ("lent" in line_lower or "repaid" in line_lower or "owes" in line_lower):
        suggestion = {
            "type": "khata",
            "fields": {
                "person": "Ravi",
                "amount": 4200,
                "direction": "lent",
            }
        }
        confidence = 0.95
    elif any(op in line_lower for op in ["+", "-", "*", "/", "plus", "minus", "times", "divided"]):
        suggestion = {
            "type": "math",
            "fields": {
                "expression": request.line,
            }
        }
        confidence = 0.90
    elif "mall" in line_lower or "place" in line_lower or "address" in line_lower:
        suggestion = {
            "type": "place",
            "fields": {
                "address": "Vijayawada",
            }
        }
        confidence = 0.85
    else:
        suggestion = {
            "type": "idea",
            "fields": {
                "title": request.line[:50],
            }
        }
        confidence = 0.75
    
    return AssistResponse(suggestion=suggestion, confidence=confidence)


# Error handlers
@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    if isinstance(exc.detail, dict) and "error" in exc.detail:
        return JSONResponse(status_code=exc.status_code, content=exc.detail)
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": {"code": "validation_error", "message": str(exc.detail)}}
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)