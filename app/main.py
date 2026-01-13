"""
FastAPI Backend Service with Observability
A simple REST API demonstrating DevOps best practices
"""
import logging
import json
import time
import uuid
from datetime import datetime
from typing import List, Optional
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse, PlainTextResponse
from pydantic import BaseModel, Field, validator
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

# Configure structured JSON logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Prometheus metrics
REQUEST_COUNT = Counter('api_requests_total', 'Total API requests', ['method', 'endpoint', 'status'])
REQUEST_DURATION = Histogram('api_request_duration_seconds', 'Request duration', ['method', 'endpoint'])

app = FastAPI(title="DevOps Demo API", version="1.0.0")

# In-memory data store
items_db = []

class Item(BaseModel):
    """Item model with validation"""
    id: Optional[str] = None
    name: str = Field(..., min_length=1, max_length=100)
    description: str = Field(..., max_length=500)
    price: float = Field(..., gt=0, description="Price must be positive")
    
    @validator('name')
    def name_must_not_be_empty(cls, v):
        if not v.strip():
            raise ValueError('Name cannot be empty')
        return v.strip()

@app.middleware("http")
async def logging_middleware(request: Request, call_next):
    """Middleware for logging and tracing"""
    trace_id = str(uuid.uuid4())
    request.state.trace_id = trace_id
    start_time = time.time()
    
    # Log request
    logger.info(json.dumps({
        "timestamp": datetime.utcnow().isoformat(),
        "trace_id": trace_id,
        "event": "request_started",
        "method": request.method,
        "path": request.url.path,
        "client": request.client.host if request.client else "unknown"
    }))
    
    try:
        response = await call_next(request)
        duration = time.time() - start_time
        
        # Record metrics
        REQUEST_COUNT.labels(method=request.method, endpoint=request.url.path, status=response.status_code).inc()
        REQUEST_DURATION.labels(method=request.method, endpoint=request.url.path).observe(duration)
        
        # Log response
        logger.info(json.dumps({
            "timestamp": datetime.utcnow().isoformat(),
            "trace_id": trace_id,
            "event": "request_completed",
            "method": request.method,
            "path": request.url.path,
            "status": response.status_code,
            "duration_seconds": round(duration, 4)
        }))
        
        response.headers["X-Trace-ID"] = trace_id
        return response
    except Exception as e:
        logger.error(json.dumps({
            "timestamp": datetime.utcnow().isoformat(),
            "trace_id": trace_id,
            "event": "request_failed",
            "error": str(e),
            "method": request.method,
            "path": request.url.path
        }))
        raise

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "timestamp": datetime.utcnow().isoformat()}

@app.get("/items", response_model=List[Item])
async def get_items():
    """Get all items"""
    return items_db

@app.post("/items", response_model=Item, status_code=201)
async def create_item(item: Item):
    """Create a new item"""
    item.id = str(uuid.uuid4())
    items_db.append(item)
    logger.info(json.dumps({
        "event": "item_created",
        "item_id": item.id,
        "item_name": item.name
    }))
    return item

@app.get("/metrics")
async def metrics():
    """Prometheus metrics endpoint"""
    return PlainTextResponse(generate_latest(), media_type=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
