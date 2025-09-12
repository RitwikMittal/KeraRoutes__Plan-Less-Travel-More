# backend/fix_researcher_account.py
import asyncio
import sys
import os
from datetime import datetime

# Add the backend directory to the Python path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings
from app.core.security import get_password_hash

async def fix_researcher_account():
    """Fix the researcher account to have proper password hash"""
    
    # Connect to MongoDB
    client = AsyncIOMotorClient(settings.MONGODB_URL)
    db = client[settings.DATABASE_NAME]
    users_collection = db.users
    
    # Find and update the researcher account
    researcher_email = "researcher@natpac.gov.in"
    researcher = await users_collection.find_one({"email": researcher_email})
    
    if researcher:
        # Update with hashed password
        hashed_password = get_password_hash("researcher123")
        
        update_result = await users_collection.update_one(
            {"email": researcher_email},
            {
                "$set": {
                    "hashed_password": hashed_password,
                    "user_type": "researcher",
                    "role": "researcher",
                    "updated_at": datetime.utcnow()
                }
            }
        )
        
        if update_result.modified_count > 0:
            print(f"Successfully updated researcher account: {researcher_email}")
            print("✅ Added hashed_password field")
            print("✅ Set user_type to 'researcher'")
            print("✅ Set role to 'researcher'")
        else:
            print("No changes were made to the researcher account")
    else:
        print(f"Researcher account not found: {researcher_email}")
        
        # Create a new one with proper structure
        researcher_data = {
            "user_id": "researcher_001",
            "email": "researcher@natpac.gov.in",
            "hashed_password": get_password_hash("researcher123"),
            "full_name": "NATPAC Researcher",
            "user_type": "researcher",
            "role": "researcher",
            "is_active": True,
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow(),
            "last_activity": datetime.utcnow(),
            "permissions": ["view_analytics", "export_data", "manage_research"]
        }
        
        result = await users_collection.insert_one(researcher_data)
        print(f"Created new researcher account: {researcher_email}")
        print(f"User ID: {researcher_data['user_id']}")
    
    client.close()
    print("Researcher account fix completed!")

if __name__ == "__main__":
    asyncio.run(fix_researcher_account())
