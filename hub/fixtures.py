import json
from pathlib import Path
from typing import Any
from datetime import datetime


FIXTURES_DIR = Path(__file__).parent.parent / "contract" / "fixtures"


def load_json(filename: str) -> Any:
    path = FIXTURES_DIR / filename
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def load_all() -> dict[str, Any]:
    return {
        "entries": load_json("entries.json"),
        "graph": load_json("graph.json"),
        "runs": load_json("runs.json"),
        "traces": load_json("traces.json"),
        "claims": load_json("claims.json"),
        "metrics": load_json("metrics.json"),
        "capabilities": load_json("capabilities.json"),
        "sync_status": load_json("sync_status.json"),
    }


FIXTURES = load_all()


def get_entries() -> list[dict]:
    return FIXTURES["entries"]


def get_entry(entry_id: str) -> dict | None:
    for entry in FIXTURES["entries"]:
        if entry["id"] == entry_id:
            return entry
    return None


def get_graph() -> dict:
    return FIXTURES["graph"]


def get_runs(limit: int = 20) -> list[dict]:
    return FIXTURES["runs"][:limit]


def get_trace(entry_id: str) -> dict | None:
    for run_id, trace in FIXTURES["traces"].items():
        if trace["entry_id"] == entry_id:
            return trace
    return None


def get_claims() -> dict:
    return FIXTURES["claims"]


def get_metrics() -> dict:
    return FIXTURES["metrics"]


def get_capabilities() -> dict:
    caps = FIXTURES["capabilities"].copy()
    caps["server_time"] = datetime.utcnow().isoformat() + "Z"
    return caps


def get_sync_status() -> dict:
    return FIXTURES["sync_status"]


def filter_entries(
    since: str | None = None,
    type_: str | None = None,
    status: str | None = None,
    q: str | None = None,
    limit: int = 50,
    cursor: str | None = None,
) -> tuple[list[dict], str | None]:
    entries = FIXTURES["entries"]
    
    if since:
        since_dt = datetime.fromisoformat(since.replace("Z", "+00:00"))
        entries = [e for e in entries if datetime.fromisoformat(e["updated_at"].replace("Z", "+00:00")) > since_dt]
    
    if type_:
        entries = [e for e in entries if e["type"] == type_]
    
    if status:
        entries = [e for e in entries if e["status"] == status]
    
    if q:
        q_lower = q.lower()
        entries = [
            e for e in entries
            if q_lower in e["title"].lower()
            or q_lower in e["body"].lower()
            or any(q_lower in tag.lower() for tag in e["tags"])
        ]
    
    # Simple cursor handling (offset-based for mock)
    offset = int(cursor) if cursor and cursor.isdigit() else 0
    paginated = entries[offset:offset + limit]
    next_cursor = str(offset + limit) if offset + limit < len(entries) else None
    
    return paginated, next_cursor