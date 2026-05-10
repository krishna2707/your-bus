# Beginner's Guide to Firebase Setup

Since you are new to Firebase, follow these simple steps to get your database ready for the YourBus app.

## Step 1: Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **"Add project"**.
3. Give your project a name (e.g., `Bus-Time-Table`).
4. You can disable Google Analytics for now to keep it simple.
5. Click **"Create project"**.

---

## Step 2: Enable Cloud Firestore (The Database)
1. In your Firebase project dashboard, click on **"Firestore Database"** in the left sidebar.
2. Click **"Create database"**.
3. Select **"Start in test mode"** (this allows you to read/write data easily during development).
4. Choose a location (choose the one closest to you, like `asia-south1` for India).
5. Click **"Enable"**.

---

## Step 3: Link your App to Firebase
To connect your Flutter code to your new project, you need the **FlutterFire CLI**.

1. Open your terminal in VS Code.
2. Install the tool (if not already installed):
   ```bash
   dart pub global activate flutterfire_cli
   ```
3. Run the configuration command:
   ```bash
   flutterfire configure
   ```
4. Follow the prompts:
   - Select your project from the list.
   - Select the platforms (Android, iOS, Web, Windows).
   - This will create a file called `lib/firebase_options.dart` in your project.

---

## Step 4: Add the Data Automatically
Now that the app is linked, you can use the script I wrote to add the first few buses.

1. Open your terminal in VS Code.
2. Navigate into the project folder:
   ```bash
   cd bus_timetable
   ```
3. Run the seeding script:
   ```bash
   # Use -d chrome to run it in your browser (easiest way)
   flutter run lib/scripts/seed_data.dart -d chrome
   ```
4. Wait for it to finish. You should see "Data seeding completed successfully!".
5. Go back to your **Firebase Console → Firestore Database**, and you will see "states", "cities", and "routes" folders filled with data!

---

## Step 5: Run your App
Now run your main app to see the results:
```bash
flutter run -d chrome
```
Navigate to "Haryana" -> Any City -> "Search Buses", and you should see the buses from the database!
