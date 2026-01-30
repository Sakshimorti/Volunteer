import firebase_admin
from firebase_admin import credentials, firestore, auth, messaging
import os
from datetime import datetime
import uuid

# --- Mock DB Implementation (In-Memory) ---
class MockDocument:
    def __init__(self, data=None, doc_id=None):
        self._data = data
        self.id = doc_id or str(uuid.uuid4())
        self.exists = data is not None

    def to_dict(self):
        return self._data
        
    def set(self, data):
        self._data = data
        self.exists = True
        
    def get(self):
        return self

class MockCollection:
    def __init__(self):
        self.docs = {}

    def document(self, doc_id=None):
        if not doc_id:
            doc_id = str(uuid.uuid4())
        if doc_id not in self.docs:
            self.docs[doc_id] = MockDocument(doc_id=doc_id)
        return self.docs[doc_id]
        
    def where(self, field, op, value):
        # Basic filtering logic
        results = []
        for doc in self.docs.values():
            if doc.exists and doc._data.get(field) == value:
                results.append(doc)
        return MockStream(results)

    def stream(self):
        return [doc for doc in self.docs.values() if doc.exists]

class MockStream:
    def __init__(self, items):
        self.items = items
    def __iter__(self):
        return iter(self.items)
    def stream(self):
         return iter(self.items)

class MockFirestore:
    def __init__(self):
        self.collections = {}
        self._seed_data()
        
    def collection(self, name):
        if name not in self.collections:
            self.collections[name] = MockCollection()
        return self.collections[name]

    def _seed_data(self):
        print("SEEDING MOCK DB...")
        # 1. Seed Demo Volunteer
        users = self.collection("users")
        users.document("vol1").set({
            "user_id": "vol1",
            "name": "Demo Volunteer",
            "email": "demo@volunteer.link",
            "role": "volunteer",
            "skills": ["First Aid", "Teaching", "Cooking"],
            "availability": [
                {"day": "Monday", "start": "09:00", "end": "17:00"},
                {"day": "Saturday", "start": "10:00", "end": "14:00"}
            ],
            "lat": 16.7050,
            "lng": 74.2433,
            "total_hours": 12,
            "tasks_completed": 5
        })

        # 2. Seed Help Requests
        reqs = self.collection("requests")
        requests_data = [
            {
                "org_id": "org1",
                "required_skills": ["Cooking", "Food Safety"],
                "urgency": "High",
                "location": {"lat": 16.7090, "lng": 74.2400},
                "date_time": datetime.now(),
                "description": "Urgent: Cook needed for community kitchen serving 50 people.",
                "status": "open"
            },
            {
                "org_id": "org2",
                "required_skills": ["Teaching", "Math"],
                "urgency": "Medium",
                "location": {"lat": 16.7000, "lng": 74.2500},
                "date_time": datetime.now(),
                "description": "Math tutor needed for weekend classes.",
                "status": "open"
            },
            {
                "org_id": "org1",
                "required_skills": ["First Aid"],
                "urgency": "High",
                "location": {"lat": 16.7100, "lng": 74.2450},
                "date_time": datetime.now(),
                "description": "Medical support volunteer needed for local marathon.",
                "status": "open"
            }
        ]
        
        for r in requests_data:
            doc_ref = reqs.document()
            r['request_id'] = doc_ref.id
            doc_ref.set(r)
        print("MOCK DB READY.")

# --- Initialization Logic ---

db = None
messaging = None

# Always try Mock DB first for demo purposes
# To use real Firebase, set FIREBASE_SERVICE_ACCOUNT_PATH environment variable
cred_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", "serviceAccountKey.json")

if os.path.exists(cred_path):
    try:
        if not firebase_admin._apps:
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
        db = firestore.client()
        print("✓ Connected to Real Firestore.")
    except Exception as e:
        print(f"✗ Firestore Error: {e}")
        print("→ Falling back to Mock Database.")
        db = MockFirestore()
else:
    print("✗ No serviceAccountKey.json found.")
    print("→ Using In-Memory Mock Database.")
    db = MockFirestore()

try:
    from firebase_admin import messaging as fcm
    messaging = fcm
except Exception:
    pass
