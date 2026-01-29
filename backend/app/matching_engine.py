import numpy as np
from typing import List, Dict
from geopy.distance import geodesic
from .models import VolunteerProfile, HelpRequest
from datetime import datetime

def calculate_jaccard_similarity(set1: set, set2: set) -> float:
    if not set1 or not set2:
        return 0.0
    intersection = len(set1.intersection(set2))
    union = len(set1.union(set2))
    return intersection / union

def calculate_location_score(vol_lat: float, vol_lng: float, req_lat: float, req_lng: float) -> (float, float):
    distance = geodesic((vol_lat, vol_lng), (req_lat, req_lng)).km
    # Score decays with distance. Max score 1.0 at 0km, 0.0 at 20km
    score = max(0, 1 - (distance / 20))
    return score, distance

def calculate_availability_score(vol_avail: List[Dict], req_time: datetime) -> float:
    # Check if the day and time overlap
    # req_time is the specific time needed. vol_avail is a list of slots.
    req_day = req_time.strftime("%A")
    for slot in vol_avail:
        if slot.get("day") == req_day:
            # Simple check: assuming req_time is just a point in time
            # In a more complex model, we'd check start/end times
            return 1.0
    return 0.0

def generate_explanation(skill_score, distance, avail_score, urgency) -> str:
    reasons = []
    if skill_score > 0.7:
        reasons.append("your skills are an excellent match")
    elif skill_score > 0.3:
        reasons.append("you have several relevant skills")
    
    if distance < 5:
        reasons.append(f"you are very close ({round(distance, 1)} km away)")
    elif distance < 15:
        reasons.append(f"you are within reasonable distance ({round(distance, 1)} km)")
    
    if avail_score > 0:
        reasons.append("you are available at the requested time")
    
    if not reasons:
        return "You are matched based on general community needs."
    
    return f"You are matched because {' and '.join(reasons)}."

def get_urgency_weight(urgency: str) -> float:
    weights = {"High": 1.0, "Medium": 0.6, "Low": 0.3}
    return weights.get(urgency, 0.3)

def match_volunteers(request: HelpRequest, volunteers: List[VolunteerProfile]) -> List[Dict]:
    results = []
    req_skills = set(request.required_skills)
    req_lat = request.location['lat']
    req_lng = request.location['lng']
    urgency_weight = get_urgency_weight(request.urgency)

    for vol in volunteers:
        skill_score = calculate_jaccard_similarity(set(vol.skills), req_skills)
        loc_score, distance = calculate_location_score(vol.lat, vol.lng, req_lat, req_lng)
        avail_score = calculate_availability_score(vol.availability, request.date_time)
        
        total_score = (skill_score * 0.4) + (loc_score * 0.3) + (avail_score * 0.2) + (urgency_weight * 0.1)
        
        explanation = generate_explanation(skill_score, distance, avail_score, request.urgency)
        
        results.append({
            "volunteer_id": vol.user_id,
            "volunteer_name": vol.name,
            "score": round(total_score * 100, 1), # Percentage
            "explanation": explanation,
            "distance": round(distance, 1)
        })
    
    results.sort(key=lambda x: x['score'], reverse=True)
    return results
