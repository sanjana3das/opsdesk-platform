from sqlalchemy import Column, Integer, String, Text, DateTime, func, text

from app.database import Base


class Incident(Base):
    __tablename__ = "incidents"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(150), nullable=False)
    description = Column(Text, nullable=False)
    category = Column(String(30), nullable=False, server_default=text("'Other'"))
    severity = Column(String(20), nullable=False)
    status = Column(String(20), nullable=False, default="open")
    created_at = Column(DateTime, server_default=func.now())
