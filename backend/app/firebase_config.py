import firebase_admin
from firebase_admin import credentials, firestore, auth, messaging
import os

# Initialize Firebase Admin SDK
# Note: In a real environment, you'd provide the path to serviceAccountKey.json
# For this demo, we'll look for an environment variable or a local file.

def init_firebase():
    if not firebase_admin._apps:
        cred_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", "serviceAccountKey.json")
        if os.path.exists(cred_path):
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
        else:
            try:
                firebase_admin.initialize_app()
            except Exception as e:
                print(f"Warning: Firebase could not be initialized: {e}")

init_firebase()

try:
    db = firestore.client()
except Exception:
    print("Warning: Firestore client could not be initialized. Database operations will fail.")
    db = None

try:
    # messaging is imported but might not be initialized
    from firebase_admin import messaging as fcm
    messaging = fcm
except Exception:
    messaging = None
