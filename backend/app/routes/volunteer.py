from fastapi import APIRouter, HTTPException, Depends
from typing import List, Dict
from ..models import VolunteerProfile, HelpRequest, MatchResponse, TaskUpdate
from ..matching_engine import match_volunteers
from ..firebase_config import db
import uuid
from datetime import datetime

router = APIRouter(prefix="/volunteer", tags=["volunteer"])

@router.post("/profile")
async def create_or_update_profile(profile: VolunteerProfile):
    db.collection("users").document(profile.user_id).set(profile.dict())
    return {"message": "Profile updated successfully"}

@router.get("/profile/{user_id}", response_model=VolunteerProfile)
async def get_profile(user_id: str):
    doc = db.collection("users").document(user_id).get()
    if not doc.exists:
        raise HTTPException(status_code=404, detail="Volunteer not found")
    return VolunteerProfile(**doc.to_dict())

@router.get("/dashboard/{user_id}")
async def get_dashboard(user_id: str):
    # Fetch impact metrics and active tasks
    user_doc = db.collection("users").document(user_id).get()
    if not user_doc.exists:
        raise HTTPException(status_code=404, detail="User not found")
    
    user_data = user_doc.to_dict()
    
    # Active tasks (accepted but not completed)
    tasks_ref = db.collection("tasks").where("volunteer_id", "==", user_id).where("status", "==", "accepted").stream()
    active_tasks = [task.to_dict() for task in tasks_ref]
    
    return {
        "name": user_data.get("name"),
        "total_hours": user_data.get("total_hours", 0),
        "tasks_completed": user_data.get("tasks_completed", 0),
        "active_tasks_count": len(active_tasks)
    }

@router.get("/requests/nearby/{user_id}")
async def get_nearby_requests(user_id: str):
    user_doc = db.collection("users").document(user_id).get()
    if not user_doc.exists:
        raise HTTPException(status_code=404, detail="User not found")
    
    volunteer = VolunteerProfile(**user_doc.to_dict())
    
    # Fetch all open requests
    requests_ref = db.collection("requests").where("status", "==", "open").stream()
    open_requests = [HelpRequest(**doc.to_dict(), request_id=doc.id) for doc in requests_ref]
    
    # Run matching for each request relative to this volunteer
    matches = []
    for req in open_requests:
        # We use the same match_volunteers but just for this one user
        match_data = match_volunteers(req, [volunteer])[0]
        matches.append({
            "request_id": req.request_id,
            "org_id": req.org_id,
            "description": req.description,
            "urgency": req.urgency,
            "score": match_data["score"],
            "explanation": match_data["explanation"],
            "distance": match_data["distance"]
        })
    
    # Sort by score
    matches.sort(key=lambda x: x['score'], reverse=True)
    return matches

@router.get("/impact/{user_id}")
async def get_impact(user_id: str):
    # Fetch task history and calculate stats
    tasks_ref = db.collection("tasks").where("volunteer_id", "==", user_id).stream()
    history = [task.to_dict() for task in tasks_ref]
    
    return {
        "history": history,
        "total_completed": len([t for t in history if t['status'] == 'completed'])
    }
