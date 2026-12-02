from datetime import datetime
from typing import Any, Optional, Literal
from uuid import UUID
from pydantic import BaseModel, Field, ConfigDict
from enum import Enum


class EntryType(str, Enum):
    TODO = "todo"
    IDEA = "idea"
    SCHEDULE = "schedule"
    TABLET = "tablet"
    KHATA = "khata"
    MATH = "math"
    PLACE = "place"
    THING = "thing"
    OTHER = "other"
    UNSURE = "unsure"


class EntrySource(str, Enum):
    PHOTO = "photo"
    VOICE = "voice"
    TEXT = "text"


class EntryStatus(str, Enum):
    SAVED = "saved"
    NEEDS_CONFIRM = "needs_confirm"
    DISCARDED = "discarded"


class RiskTier(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"


class Mode(str, Enum):
    HUB = "hub"
    MOCK = "mock"
    CLOUD = "cloud"


class TraceMode(str, Enum):
    ON_DEVICE = "on_device"
    HUB = "hub"
    CLOUD = "cloud"


class TraceStage(str, Enum):
    PREPROCESS = "preprocess"
    OCR = "ocr"
    ROUTE = "route"
    EXTRACT = "extract"
    VALIDATE = "validate"
    DECIDE = "decide"
    ACT = "act"


class TraceStepStatus(str, Enum):
    DONE = "done"
    RUNNING = "running"
    FLAGGED = "flagged"
    SKIPPED = "skipped"


class DecisionAction(str, Enum):
    AUTO_SAVED = "auto_saved"
    ASKED = "asked"
    SENT_TO_ASSIST = "sent_to_assist"


class ClaimMode(str, Enum):
    OFFLINE = "offline"
    ONLINE = "online"
    BOTH = "both"


class ClaimStatus(str, Enum):
    PASS = "pass"
    FAIL = "fail"
    NOT_RUN = "not_run"


class GraphGroup(str, Enum):
    IDEAS = "ideas"
    TASKS = "tasks"
    PEOPLE = "people"
    THINGS = "things"


class EdgeKind(str, Enum):
    RELATED = "related"
    SAME_PERSON = "same_person"
    SIMILAR_TEXT = "similar_text"


class LinkKind(str, Enum):
    RELATED = "related"
    SAME_PERSON = "same_person"
    SIMILAR_TEXT = "similar_text"


class ConfirmAction(str, Enum):
    CONFIRM = "confirm"
    DISCARD = "discard"


class SumChoice(str, Enum):
    WRITTEN = "written"
    COMPUTED = "computed"


class HealthResponse(BaseModel):
    ok: bool
    mode: Mode


class Features(BaseModel):
    ocr_on_device: bool
    agent_loop: bool
    math_invariants: bool
    cloud_assist: bool
    where_am_i: bool
    khata: bool
    vault_sync: bool
    speech_transcribe: bool
    pokedex: bool
    stage_images: bool


class Capabilities(BaseModel):
    contract: Literal["v0"]
    mode: Mode
    server_time: datetime
    features: Features


class Flag(BaseModel):
    model_config = ConfigDict(extra="allow")
    code: str


class Link(BaseModel):
    target_id: UUID
    kind: LinkKind
    weight: float = Field(ge=0, le=1)


class Entry(BaseModel):
    model_config = ConfigDict(extra="allow")
    id: UUID
    type: EntryType
    title: str
    body: str
    fields: dict[str, Any] = Field(default_factory=dict)
    tags: list[str] = Field(default_factory=list)
    source: EntrySource
    status: EntryStatus
    risk_tier: RiskTier
    confidence: Optional[float] = Field(default=None, ge=0, le=1)
    flags: list[Flag] = Field(default_factory=list)
    due_at: Optional[datetime] = None
    done: bool = False
    crop_ref: Optional[str] = None
    created_at: datetime
    updated_at: datetime
    revision: int = Field(ge=1)
    links: list[Link] = Field(default_factory=list)


class EntriesResponse(BaseModel):
    items: list[Entry]
    next_cursor: Optional[str] = None
    server_time: datetime


class ConfirmRequest(BaseModel):
    action: ConfirmAction
    edits: Optional[dict[str, Any]] = None
    choose: Optional[dict[str, SumChoice]] = None
    acknowledged_crop: bool = False


class GraphNode(BaseModel):
    id: UUID
    entry_id: UUID
    label: str
    type: EntryType
    group: GraphGroup
    weight: int
    stale: bool
    created_at: datetime


class GraphEdge(BaseModel):
    source: UUID
    target: UUID
    kind: EdgeKind
    weight: float = Field(ge=0, le=1)


class GraphResponse(BaseModel):
    nodes: list[GraphNode]
    edges: list[GraphEdge]
    total: int
    capped: bool


class TraceStep(BaseModel):
    stage: TraceStage
    status: TraceStepStatus
    ms: int
    confidence: Optional[float] = Field(default=None, ge=0, le=1)
    summary: str
    output: dict[str, Any] = Field(default_factory=dict)
    image_ref: Optional[str] = None


class TraceDecision(BaseModel):
    action: DecisionAction
    reason_codes: list[str] = Field(default_factory=list)
    explanation: str


class Trace(BaseModel):
    run_id: UUID
    entry_id: UUID
    started_at: datetime
    mode: TraceMode
    total_ms: int
    steps: list[TraceStep]
    decision: TraceDecision


class RunSummary(BaseModel):
    run_id: UUID
    entry_id: UUID
    title: str
    started_at: datetime
    total_ms: int
    decision_action: DecisionAction
    flagged: bool


class RunsResponse(BaseModel):
    items: list[RunSummary]


class Claim(BaseModel):
    id: str
    claim: str
    mode: ClaimMode
    status: ClaimStatus
    test_ref: str
    last_pass_at: Optional[datetime] = None
    evidence: Optional[dict[str, Any]] = None


class ClaimsResponse(BaseModel):
    as_of: datetime
    items: list[Claim]


class MetricsResponse(BaseModel):
    as_of: datetime
    device: str
    n_traces: int
    measured: bool
    zero_tap_rate: Optional[float] = None
    clarifications_per_entry: Optional[float] = None
    clashes_caught: Optional[int] = None
    silent_failures: Optional[int] = None
    suggestions_accepted_rate: Optional[float] = None
    latency_ms: dict[str, Optional[int]] = Field(default_factory=dict)


class SyncStatusResponse(BaseModel):
    mode: Mode
    outbox_waiting: int
    last_sync_at: Optional[datetime] = None
    vault_hash: Optional[str] = None
    cloud: dict[str, bool] = Field(default_factory=dict)


class AssistRequest(BaseModel):
    line: str
    context: Optional[str] = None


class AssistResponse(BaseModel):
    suggestion: dict[str, Any]
    confidence: float = Field(ge=0, le=1)


class ErrorDetail(BaseModel):
    field: str
    issue: str


class ErrorResponse(BaseModel):
    error: dict[str, Any]


class SyncNowResponse(BaseModel):
    ok: bool
    message: str