from app.matching_engine import match_volunteers
from app.models import VolunteerProfile, HelpRequest
from datetime import datetime

# Mock Data
request = HelpRequest(
    org_id="org1",
    required_skills=["teaching", "coding"],
    urgency="High",
    location={"lat": 12.9716, "lng": 77.5946}, # Bangalore
    date_time=datetime.now(),
    description="Need help teaching Python to kids."
)

volunteers = [
    VolunteerProfile(
        user_id="vol1",
        name="Alice",
        email="alice@example.com",
        skills=["teaching", "coding", "python"],
        availability=[{"day": "Monday", "start": "09:00", "end": "12:00"}],
        lat=12.9720, # Very close
        lng=77.5950
    ),
    VolunteerProfile(
        user_id="vol2",
        name="Bob",
        email="bob@example.com",
        skills=["teaching"],
        availability=[{"day": "Monday", "start": "09:00", "end": "12:00"}],
        lat=13.0827, # Chennai (Far)
        lng=80.2707
    )
]

matches = match_volunteers(request, volunteers)

print("Matches found:")
for match in matches:
    print(f"Volunteer: {match['volunteer_id']}, Score: {match['score']}")
    print(f"Explanation: {match['explanation']}")
    print("-" * 20)
