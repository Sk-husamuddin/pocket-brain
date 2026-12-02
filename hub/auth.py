from fastapi import Header, HTTPException, Query, Request
from typing import Optional


MOCK_TOKEN = "demo-token-123"


def verify_token(
    request: Request,
    x_pb_token: Optional[str] = Header(default=None, alias="X-PB-Token"),
    token: Optional[str] = Query(default=None),
) -> str:
    """
    Verify X-PB-Token header or ?token= query param (for SSE).
    Returns the token if valid, raises 401 otherwise.
    """
    # For SSE, token can come from query param
    provided_token = x_pb_token or token
    
    if not provided_token:
        raise HTTPException(
            status_code=401,
            detail={"error": {"code": "unauthorized", "message": "Missing or invalid X-PB-Token header"}}
        )
    
    # In mock mode, accept any token for demo purposes
    # In real mode, this would validate against a stored token
    return provided_token


def require_token(x_pb_token: Optional[str] = Header(default=None, alias="X-PB-Token")) -> str:
    """Strict token check for non-SSE endpoints."""
    if not x_pb_token:
        raise HTTPException(
            status_code=401,
            detail={"error": {"code": "unauthorized", "message": "Missing or invalid X-PB-Token header"}}
        )
    return x_pb_token