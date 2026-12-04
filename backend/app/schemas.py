from pydantic import BaseModel
from typing import Literal


class IncidentCreate(BaseModel):
    title: str
    description: str
    severity: Literal["low", "medium", "high", "critical"]


class IncidentResponse(BaseModel):
    id: int
    title: str
    description: str
    severity: str
    status: str
