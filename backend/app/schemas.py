from datetime import datetime
from typing import Literal, Optional

from pydantic import BaseModel, ConfigDict, Field, field_validator, field_serializer


Priority = Literal["Low", "Medium", "High", "Critical"]
Status = Literal["Open", "In Progress", "Resolved"]


class IncidentCreate(BaseModel):
    title: str
    description: str
    category: Literal["Network", "Hardware", "Software", "Server", "Login", "Other"]
    priority: Priority


class IncidentUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    priority: Optional[Priority] = None
    status: Optional[Status] = None

    @field_validator("status")
    @classmethod
    def normalize_status(cls, value):
        if value is None:
            return value
        return {
            "Open": "open",
            "In Progress": "in_progress",
            "Resolved": "resolved",
        }[value]


class IncidentResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    description: str
    category: str
    priority: str = Field(validation_alias="severity")
    status: str
    created_at: datetime

    @field_serializer("priority")
    def display_priority(self, value):
        return value.capitalize()

    @field_serializer("status")
    def display_status(self, value):
        return {
            "open": "Open",
            "in_progress": "In Progress",
            "resolved": "Resolved",
        }.get(value, value)
