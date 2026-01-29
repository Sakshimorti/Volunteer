from fastapi import FastAPI, HTTPException, Depends
from typing import List
from .models import VolunteerProfile, HelpRequest, MatchResponse, UserBase, TaskUpdate
from .matching_engine import match_volunteers
from .firebase_config import db, messaging
import uuid

from .routes import volunteer

app = FastAPI(title="VolunteerLink API")

app.include_router(volunteer.router)

@app.get("/")
async def root():
    return {"message": "Welcome to VolunteerLink API"}

@app.post("/auth/register")
async def register_user(user: UserBase):
    # In a real app, this would interface with Firebase Auth
    user_id = str(uuid.uuid4())
    db.collection("users").document(user_id).set(user.dict())
    return {"user_id": user_id, "message": "User registered successfully"}

@app.post("/organization/request/create")
async def create_request(request: HelpRequest):
    request_id = str(uuid.uuid4())
    request.request_id = request_id
    db.collection("requests").document(request_id).set(request.dict())
    
    # After creation, we could trigger matching and notifications
    return {"request_id": request_id, "message": "Help request created"}

@app.get("/match/{request_id}", response_model=List[MatchResponse])
async def get_matches(request_id: str):
    req_doc = db.collection("requests").document(request_id).get()
    if not req_doc.exists:
        raise HTTPException(status_code=404, detail="Request not found")
    
    request_data = HelpRequest(**req_doc.to_dict())
    
    # Fetch all volunteers (in a real app, you'd filter by location first)
    volunteers_ref = db.collection("users").where("role", "==", "volunteer").stream()
    volunteers = []
    for doc in volunteers_ref:
        volunteers.append(VolunteerProfile(**doc.to_dict(), user_id=doc.id))
    
    matches = match_volunteers(request_data, volunteers)
    return matches

@app.post("/task/accept")
async def accept_task(task: TaskUpdate):
    # Update request status and create a task record
    db.collection("requests").document(task.request_id).update({"status": "accepted"})
    task_id = str(uuid.uuid4())
    db.collection("tasks").document(task_id).set({
        "request_id": task.request_id,
        "volunteer_id": task.volunteer_id,
        "status": "accepted",
        "timestamp": firestore.SERVER_TIMESTAMP
    })
    return {"task_id": task_id, "message": "Task accepted"}

@app.post("/task/complete")
async def complete_task(task: TaskUpdate):
    db.collection("requests").document(task.request_id).update({"status": "completed"})
    # Update volunteer hours/impact metrics
    # ... logic to update impact_metrics collection ...
    return {"message": "Task marked as completed"}
