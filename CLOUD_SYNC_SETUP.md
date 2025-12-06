# Cloud Sync Setup Guide

This guide explains how to enable cloud sync for multi-device data sharing.

## Overview

The app supports **cloud synchronization** using Firebase, allowing:
- ✅ Access data from multiple devices (parent phone, child phone, tablet, etc.)
- ✅ Automatic sync after every data change
- ✅ Manual sync buttons in Settings
- ✅ Offline-first architecture (works without internet)

## Current Status

- **Local Storage**: ✅ Fully working (uses SharedPreferences)
- **Cloud Sync**: 🔒 **Currently DISABLED** (commented out)
- **Firebase Dependencies**: 💤 Commented out in `pubspec.yaml`

⚠️ **Note**: Cloud sync code is ready but disabled. Follow this guide when you're ready to enable it.

## How to Enable Cloud Sync

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Name it (e.g., "Child Activity App")
4. Follow the setup wizard

### Step 2: Add Firebase to Your Flutter App

#### For Android:
1. In Firebase Console, add Android app
2. Enter package name: `com.example.child_activity_app`
3. Download `google-services.json`
4. Place it in `android/app/` folder
5. Add to `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```
6. Add to `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

#### For iOS:
1. In Firebase Console, add iOS app
2. Enter bundle ID: `com.example.childActivityApp`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` folder

### Step 3: Uncomment Firebase Code

1. In `pubspec.yaml`, uncomment Firebase dependencies:
```yaml
dependencies:
  # Uncomment these lines:
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
```

2. Run `flutter pub get`

3. In `lib/services/cloud_sync_service.dart`, uncomment:
   - Import statements at the top
   - Firebase initialization code
   - All Firebase method implementations

### Step 4: Initialize Firebase in App

Add to `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization failed: $e');
  }
  
  runApp(const MyApp());
}
```

### Step 5: Set Up Firestore Rules

In Firebase Console > Firestore Database > Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /parents/{parentId} {
      allow read, write: if true; // For testing - tighten security later
      
      match /{document=**} {
        allow read, write: if true;
      }
    }
  }
}
```

### Step 6: Rebuild App

Run:
```bash
flutter clean
flutter pub get
flutter run
```

## How It Works

### Automatic Sync
Data syncs automatically after:
- Adding/deleting children
- Creating/editing/deleting tasks
- Completing/uncompleting tasks
- Resetting points

### Manual Sync
In Settings screen:
- **Sync to Cloud**: Upload local data to cloud
- **Sync from Cloud**: Download cloud data to device

### Multi-Device Usage

**Parent's Phone:**
1. Login with parent account
2. Manage children, tasks, points
3. Data auto-syncs to cloud

**Child's Phone:**
1. Open app and tap "Child Login"
2. Select their name
3. View their tasks and complete them
4. Points sync across all devices!

## Data Structure

```
Firestore:
└── parents/{parentId}
    ├── name, email, lastSyncTime
    ├── children/{childId}
    │   └── name, age, dateAdded
    ├── tasks/{taskId}
    │   └── title, category, points, days, completionStatus
    └── activityLogs/{logId}
        └── action, timestamp, points
```

## Without Firebase Setup

If Firebase is not configured:
- ✅ App works normally with local storage
- ⚠️ Cloud sync buttons disabled
- ℹ️ Shows "Cloud sync requires Firebase setup" message
- ✅ Data stays on device only

## Troubleshooting

### "Firebase not configured"
- Check if `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in correct location
- Run `flutter clean` and `flutter pub get`
- Rebuild the app

### Sync Fails
- Check internet connection
- Verify Firestore rules allow read/write
- Check Firebase Console for errors

### Data Not Syncing Between Devices
- Ensure same parent account on both devices
- Manually tap "Sync from Cloud" to pull latest data
- Check last sync time in Settings

## Benefits

✅ **Multi-Device**: Use app from multiple phones/tablets  
✅ **Real-Time**: Changes sync immediately  
✅ **Backup**: Data stored in cloud  
✅ **Offline**: Works without internet, syncs when back online  
✅ **Secure**: Firebase authentication & security rules  

## Cost

- Firebase Firestore free tier: 50K reads/20K writes per day
- More than enough for family use!
- No credit card required for free tier

## Need Help?

Contact support or check Firebase documentation:
- [Firebase Setup Guide](https://firebase.google.com/docs/flutter/setup)
- [Firestore Get Started](https://firebase.google.com/docs/firestore/quickstart)
