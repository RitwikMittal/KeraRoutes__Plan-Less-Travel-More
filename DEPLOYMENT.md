# Firebase Deployment Guide for KeraRoutes

## Prerequisites
1. Install Firebase CLI: `npm install -g firebase-tools`
2. Login to Firebase: `firebase login`

## 1. Web App Deployment (Research Dashboard)

### Deploy Research Dashboard
```bash
cd research_dashboard
npm run build
firebase init hosting
# Select your Firebase project
# Set public directory to: build
firebase deploy
```

## 2. Flutter Web App Deployment

### Build and Deploy Flutter Web
```bash
cd mobile_app
flutter build web
cd ..
firebase init hosting
# Create a new site or use existing
# Set public directory to: mobile_app/build/web
firebase deploy --only hosting
```

## 3. Backend API Deployment

### Option A: Firebase Functions
```bash
cd backend
# Convert FastAPI to Firebase Functions (requires restructuring)
firebase init functions
```

### Option B: Google Cloud Run (Recommended)
```bash
# Create Dockerfile in backend/
FROM python:3.9-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]

# Deploy
gcloud run deploy keraroutes-api --source . --platform managed --region asia-south1
```

## 4. Mobile App Distribution

### Android APK for Testing
```bash
cd mobile_app
flutter build apk --release
# Share APK file or use Firebase App Distribution
```

### Production Release
```bash
# Android (Google Play)
flutter build appbundle --release

# iOS (App Store) - requires macOS
flutter build ios --release
```

## 5. Environment Configuration

### Production Firebase Config
- Update `mobile_app/lib/firebase_options.dart` with production keys
- Set environment variables for backend API URLs
- Configure CORS for production domains

## 6. Database Setup
- MongoDB Atlas for production database
- Update connection strings in backend
- Set up proper authentication and security rules

## 7. Domain and SSL
- Configure custom domain in Firebase Hosting
- SSL certificates are automatically managed by Firebase
