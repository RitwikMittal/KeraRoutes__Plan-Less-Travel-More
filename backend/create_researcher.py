# backend/create_researcher.py
import asyncio
import sys
import os

# Add the backend directory to the Python path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings
from app.core.security import get_password_hash
from datetime import datetime

async def create_researcher_account():
    """Create a researcher account for the dashboard"""
    
    # Connect to MongoDB
    client = AsyncIOMotorClient(settings.MONGODB_URL)
    db = client[settings.DATABASE_NAME]
    users_collection = db.users
    
    # Check if researcher already exists
    existing_researcher = await users_collection.find_one({"email": "researcher@natpac.gov.in"})
    
    if existing_researcher:
        print("Researcher account already exists!")
        return
    
    # Create researcher account
    researcher_data = {
        "user_id": "researcher_001",
        "email": "researcher@natpac.gov.in",
        "full_name": "NATPAC Researcher",
        "password_hash": get_password_hash("researcher123"),
        "user_type": "researcher",
        "preferred_language": "english",
        "is_active": True,
        "created_at": datetime.utcnow(),
        "last_activity": datetime.utcnow(),
        "gamification_score": 0,
        "badges_earned": []
    }
    
    try:
        result = await users_collection.insert_one(researcher_data)
        print(f"Researcher account created successfully!")
        print(f"Email: researcher@natpac.gov.in")
        print(f"Password: researcher123")
        print(f"User ID: {result.inserted_id}")
    except Exception as e:
        print(f"Error creating researcher account: {e}")
    finally:
        client.close()

if __name__ == "__main__":
    asyncio.run(create_researcher_account())
