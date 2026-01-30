from app.firebase_config import db
from datetime import datetime
import uuid

def seed_data():
    print("Seeding data...")

    # 1. Create Demo Volunteer (vol1)
    vol_ref = db.collection("users").document("vol1")
    vol_ref.set({
        "user_id": "vol1",
        "name": "Demo Volunteer",
        "email": "demo@volunteer.link",
        "role": "volunteer",
        "skills": ["First Aid", "Teaching", "Cooking"],
        "availability": [
            {"day": "Monday", "start": "09:00", "end": "17:00"},
            {"day": "Saturday", "start": "10:00", "end": "14:00"}
        ],
        "lat": 16.7050,  # Example: Kolhapur coordinates
        "lng": 74.2433,
        "total_hours": 12,
        "tasks_completed": 5
    })
    print("Created volunteer: vol1")

    # 2. Create detailed Help Requests
    requests = [
        {
            "org_id": "org1",
            "required_skills": ["Cooking", "Food Safety"],
            "urgency": "High",
            "location": {"lat": 16.7090, "lng": 74.2400}, # Nearby
            "date_time": datetime.now(),
            "description": "Urgent: Cook needed for community kitchen serving 50 people.",
            "status": "open"
        },
        {
            "org_id": "org2",
            "required_skills": ["Teaching", "Math"],
            "urgency": "Medium",
            "location": {"lat": 16.7000, "lng": 74.2500}, # A bit further
            "date_time": datetime.now(),
            "description": "Math tutor needed for weekend classes for underprivileged kids.",
            "status": "open"
        },
        {
            "org_id": "org1",
            "required_skills": ["First Aid"],
            "urgency": "High",
            "location": {"lat": 16.7100, "lng": 74.2450},
            "date_time": datetime.now(),
            "description": "Medical support volunteer needed for local marathon event.",
            "status": "open"
        }
    ]

    for req in requests:
        req_ref = db.collection("requests").document()
        req['request_id'] = req_ref.id
        req_ref.set(req)
        print(f"Created request: {req['description'][:30]}...")

    print("Seeding complete!")

if __name__ == "__main__":
    seed_data()
