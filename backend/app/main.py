from fastapi import FastAPI

from app.database import Base, engine
from app.routers import incidents

app = FastAPI(
    title="OpsDesk API",
    description="IT Incident Management Platform",
    version="1.0.0"
)


@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)


app.include_router(incidents.router)


@app.get("/")
def root():
    return {
        "message": "Welcome to OpsDesk API",
        "status": "running"
    }


@app.get("/api/health")
def health():
    return {
        "status": "healthy",
        "service": "opsdesk-backend"
    }
