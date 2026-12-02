import asyncio
import json
import time
from collections import deque
from typing import AsyncGenerator
from uuid import uuid4
from datetime import datetime, timezone

from sse_starlette.sse import EventSourceResponse

from fixtures import get_entries, get_runs


# Ring buffer for Last-Event-ID replay (last 200 events)
EVENT_BUFFER: deque[dict] = deque(maxlen=200)
EVENT_COUNTER = 0


def add_event(event_type: str, data: dict) -> dict:
    """Add event to buffer and return event dict with id."""
    global EVENT_COUNTER
    EVENT_COUNTER += 1
    event = {
        "id": str(EVENT_COUNTER),
        "event": event_type,
        "data": json.dumps(data, default=str),
    }
    EVENT_BUFFER.append(event)
    return event


async def event_generator() -> AsyncGenerator[dict, None]:
    """
    Generate scripted events every 5 seconds:
    - entry.created (cycles through entries)
    - run.step (simulates pipeline steps)
    - run.completed (simulates run completion)
    """
    entries = get_entries()
    runs = get_runs()
    entry_idx = 0
    run_idx = 0
    step_idx = 0
    
    # Pipeline steps for simulation
    pipeline_steps = [
        ("preprocess", "done", 18, 0.99, "Deskewed 14.2 degrees", {"image_ref": "cleaned.jpg"}),
        ("ocr", "done", 35, 0.95, "Extracted 4 lines", {"lines": 4}),
        ("route", "done", 8, 0.92, "Classified as tablet (0.94)", {"type": "tablet", "prob": 0.94}),
        ("extract", "done", 12, 0.96, "Drug: Azithromycin, Dose: 500mg", {"drug": "Azithromycin", "dose": "500 mg"}),
        ("validate", "flagged", 8, 1.0, "High risk tier: tablet", {"rule": "risk_tier_high"}),
        ("decide", "done", 5, 1.0, "Needs confirmation", {"action": "asked"}),
        ("act", "skipped", 0, None, "Awaiting user confirmation", {}),
    ]
    
    # Send initial ping
    yield {"event": "ping", "data": "", "id": str(EVENT_COUNTER + 1)}
    
    while True:
        await asyncio.sleep(5)
        
        # Cycle through event types
        event_cycle = EVENT_COUNTER % 3
        
        if event_cycle == 0:
            # entry.created
            entry = entries[entry_idx % len(entries)]
            entry_idx += 1
            event = add_event("entry.created", entry)
            yield event
            
        elif event_cycle == 1:
            # run.step
            run = runs[run_idx % len(runs)]
            step_data = pipeline_steps[step_idx % len(pipeline_steps)]
            step_idx += 1
            
            step = {
                "stage": step_data[0],
                "status": step_data[1],
                "ms": step_data[2],
                "confidence": step_data[3],
                "summary": step_data[4],
                "output": step_data[5],
                "image_ref": step_data[5].get("image_ref") if step_data[5] else None,
            }
            
            event = add_event("run.step", {
                "run_id": run["run_id"],
                "entry_id": run["entry_id"],
                "step": step,
            })
            yield event
            
        else:
            # run.completed
            run = runs[run_idx % len(runs)]
            run_idx += 1
            
            event = add_event("run.completed", {
                "run_id": run["run_id"],
                "entry_id": run["entry_id"],
                "decision": {
                    "action": run["decision_action"],
                    "reason_codes": ["risk_tier_high"] if run["flagged"] else [],
                    "explanation": "Saved nothing automatically: tablet line and a wrong sum." if run["flagged"] else "Low risk, confident, no flags.",
                },
            })
            yield event


async def replay_events(last_event_id: str | None) -> list[dict]:
    """Replay events from buffer after last_event_id."""
    if not last_event_id:
        return []
    
    try:
        last_id = int(last_event_id)
    except ValueError:
        return []
    
    replay = []
    for event in EVENT_BUFFER:
        if int(event["id"]) > last_id:
            replay.append(event)
    return replay