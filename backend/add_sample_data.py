# backend/add_sample_data.py
import asyncio
import sys
import os
from datetime import datetime, timedelta
import random

# Add the backend directory to the Python path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings

async def add_sample_data():
    """Add sample trip and food data for the dashboard"""
    
    # Connect to MongoDB
    client = AsyncIOMotorClient(settings.MONGODB_URL)
    db = client[settings.DATABASE_NAME]
    trips_collection = db.trips
    food_collection = db.food_consumption
    users_collection = db.users
    
    # Sample user IDs (create some sample users first)
    sample_users = []
    user_types = ['tourist', 'local', 'business']
    
    for i in range(20):
        user_data = {
            "user_id": f"user_{i+1:03d}",
            "email": f"user{i+1}@example.com",
            "full_name": f"User {i+1}",
            "user_type": random.choice(user_types),
            "preferred_language": random.choice(['english', 'malayalam', 'hindi']),
            "is_active": True,
            "created_at": datetime.utcnow() - timedelta(days=random.randint(1, 90)),
            "last_activity": datetime.utcnow() - timedelta(hours=random.randint(1, 72)),
            "gamification_score": random.randint(0, 1000),
            "badges_earned": []
        }
        sample_users.append(user_data)
    
    # Insert users if they don't exist
    try:
        for user in sample_users:
            existing = await users_collection.find_one({"user_id": user["user_id"]})
            if not existing:
                await users_collection.insert_one(user)
        print("Sample users created!")
    except Exception as e:
        print(f"Error creating users: {e}")
    
    # Sample trip data
    transport_modes = ['bus', 'car', 'auto', 'walk', 'bike', 'train']
    kerala_locations = [
        [9.9312, 76.2673],  # Kochi
        [11.2588, 75.7804], # Kozhikode
        [8.5241, 76.9366],  # Thiruvananthapuram
        [10.7905, 76.6552], # Palakkad
        [9.5916, 76.5222],  # Kottayam
        [10.0889, 76.2992], # Ernakulam
        [11.8745, 75.3704], # Wayanad
        [9.2648, 76.8109]   # Alappuzha
    ]
    
    trip_data = []
    for i in range(500):  # Create 500 sample trips
        user_id = f"user_{random.randint(1, 20):03d}"
        start_location = random.choice(kerala_locations)
        end_location = random.choice(kerala_locations)
        mode = random.choice(transport_modes)
        
        # Create realistic trip chain
        distance_km = random.uniform(1, 50)
        cost = {
            'bus': random.uniform(10, 80),
            'car': random.uniform(50, 300),
            'auto': random.uniform(30, 150),
            'walk': 0,
            'bike': random.uniform(5, 25),
            'train': random.uniform(15, 100)
        }[mode]
        
        trip = {
            "trip_id": f"trip_{i+1:05d}",
            "user_id": user_id,
            "created_at": datetime.utcnow() - timedelta(days=random.randint(0, 30)),
            "start_location": {
                "latitude": start_location[0],
                "longitude": start_location[1],
                "address": "Kerala, India"
            },
            "end_location": {
                "latitude": end_location[0],
                "longitude": end_location[1],
                "address": "Kerala, India"
            },
            "trip_chain": [{
                "segment_id": f"segment_{i+1}",
                "mode": mode,
                "start_time": datetime.utcnow() - timedelta(hours=random.randint(1, 720)),
                "end_time": datetime.utcnow() - timedelta(hours=random.randint(0, 720)),
                "distance_km": distance_km,
                "cost": cost,
                "start_location": start_location,
                "end_location": end_location
            }],
            "total_distance_km": distance_km,
            "total_duration_minutes": random.randint(10, 240),
            "total_cost": cost,
            "data_quality_score": random.uniform(0.6, 1.0),
            "purpose": random.choice(['work', 'shopping', 'leisure', 'education', 'medical']),
            "weather_conditions": random.choice(['sunny', 'rainy', 'cloudy']),
            "gamification_points": random.randint(5, 50)
        }
        trip_data.append(trip)
    
    # Insert trip data
    try:
        # Check if trips already exist
        existing_trips = await trips_collection.count_documents({})
        if existing_trips < 100:  # Only add if we don't have many trips
            await trips_collection.insert_many(trip_data)
            print(f"Added {len(trip_data)} sample trips!")
        else:
            print("Sample trips already exist!")
    except Exception as e:
        print(f"Error creating trips: {e}")
    
    # Sample food data
    kerala_dishes = [
        'Sadya', 'Fish Curry', 'Appam', 'Puttu', 'Idiyappam', 
        'Karimeen Fry', 'Beef Roast', 'Chicken Curry', 'Sambar', 'Rasam'
    ]
    
    food_data = []
    for i in range(200):  # Create 200 food entries
        user_id = f"user_{random.randint(1, 20):03d}"
        
        food_entry = {
            "entry_id": f"food_{i+1:05d}",
            "user_id": user_id,
            "created_at": datetime.utcnow() - timedelta(days=random.randint(0, 30)),
            "dish_name": random.choice(kerala_dishes),
            "restaurant_name": f"Restaurant {random.randint(1, 50)}",
            "location": {
                "latitude": random.choice(kerala_locations)[0],
                "longitude": random.choice(kerala_locations)[1],
                "address": "Kerala, India"
            },
            "cost": random.uniform(50, 500),
            "rating": random.randint(3, 5),
            "cultural_significance": random.choice(['traditional', 'modern', 'fusion']),
            "ingredients": [],
            "photo_url": None
        }
        food_data.append(food_entry)
    
    # Insert food data
    try:
        existing_food = await food_collection.count_documents({})
        if existing_food < 50:  # Only add if we don't have many food entries
            await food_collection.insert_many(food_data)
            print(f"Added {len(food_data)} sample food entries!")
        else:
            print("Sample food entries already exist!")
    except Exception as e:
        print(f"Error creating food entries: {e}")
    
    client.close()
    print("Sample data creation completed!")

if __name__ == "__main__":
    asyncio.run(add_sample_data())
