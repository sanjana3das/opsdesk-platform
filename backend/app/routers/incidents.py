from fastapi import APIRouter
from app.schemas import IncidentCreate, IncidentResponse

router = APIRouter(
    prefix="/api/incidents",
    tags=["Incidents"]
)

incidents_db = []
next_id = 1


@router.get("/", response_model=list[IncidentResponse])
def get_incidents():
    return incidents_db


@router.post("/", response_model=IncidentResponse, status_code=201)
def create_incident(incident: IncidentCreate):
    global next_id

    new_incident = IncidentResponse(
        id=next_id,
        title=incident.title,
        description=incident.description,
        severity=incident.severity,
        status="open"
    )

    incidents_db.append(new_incident)
    next_id += 1

    return new_incident
