# YourBus (bus_timetable)

A modern, fast, and user-friendly Flutter application for tracking bus timetables, searching routes, and managing favorite stops. 

*Note: This app was built from personal experience, and we got selected for the startup summit in NIT Hamirpur among the top 15 teams!*

## Features

- **Route Search**: Find available buses between locations with an intuitive UI.
- **Favorites & Saved Routes**: Quickly access your frequently used bus routes and stops.
- **Dark Mode by Default**: Sleek and modern design leveraging a custom dark theme.
- **Firebase Integration**: Real-time data fetching and synchronization using Cloud Firestore.
- **CSV Support**: Bulk data uploading capabilities for seamless route updates.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Language**: Dart
- **Backend & Database**: Firebase (Cloud Firestore)
- **Styling**: Google Fonts, Cupertino Icons
- **Data Handling**: `csv` package for bulk uploads

## Project Structure

- `lib/models/`: Data models for buses, routes, etc.
- `lib/screens/`: UI screens (Splash, Main, Results, Route Search, Saved, Profile, Favorites)
- `lib/services/`: Core logic and external integrations (Firebase Service)
- `lib/scripts/`: Utilities for bulk uploading and data seeding (`bulk_upload.dart`, `seed_data.dart`, etc.)
- `lib/theme/`: Custom app theme and UI styling

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version ^3.10.8)
- Firebase project setup with Firestore enabled

### Installation

1. Clone the repository:
   ```bash
   git clone <your-repo-link>
   cd bus_timetable
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Setup Firebase:
   Ensure `firebase_options.dart` and `firebase.json` are configured correctly with your Firebase project details.

4. Run the app:
   ```bash
   flutter run
   ```

## Scripts & Database Management

This project includes scripts for database seeding and cleanup. They are located in `lib/scripts/`:
- `bulk_upload.dart`
- `seed_data.dart`
- `cleanup_duplicates.dart`

*(Ensure you review these scripts and configure your database rules before executing them in a production environment).*
