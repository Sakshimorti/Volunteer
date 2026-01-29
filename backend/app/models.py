from pydantic import BaseModel, EmailStr
from typing import List, Optional, Dict
from datetime import datetime

class UserBase(BaseModel):
    name: str
    email: EmailStr
    role: str # "volunteer" or "organization"

class VolunteerProfile(BaseModel):
    user_id: str
    name: str
    email: str
    skills: List[str]
    availability: List[Dict[str, str]] # e.g., [{"day": "Monday", "start": "09:00", "end": "12:00"}]
    lat: float
    lng: float

class OrganizationProfile(BaseModel):
    org_id: str
    org_name: str
    contact_info: str
    location: str
    org_type: str

class HelpRequest(BaseModel):
    request_id: Optional[str] = None
    org_id: str
    required_skills: List[str]
    urgency: str # "Low", "Medium", "High"
    location: Dict[str, float] # {"lat": 0.0, "lng": 0.0}
    date_time: datetime
    description: str
    status: str = "open" # "open", "matched", "accepted", "completed"

class MatchResponse(BaseModel):
    volunteer_id: str
    volunteer_name: str
    score: float
    explanation: str

class TaskUpdate(BaseModel):
    request_id: str
    volunteer_id: str
    status: str
