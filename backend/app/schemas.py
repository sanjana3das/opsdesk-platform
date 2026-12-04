from pydantic import BaseModel, ConfigDict
from typing import Literal, Optional


class IncidentCreate(BaseModel):
    title: str
    description: str
    severity: Literal["low", "medium", "high", "critical"]


class IncidentUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    severity: Optional[
        Literal["low", "medium", "high", "critical"]
    ] = None
    status: Optional[
        Literal["open", "in_progress", "resolved"]
    ] = None


class IncidentResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    description: str
    severity: str
    status: str
