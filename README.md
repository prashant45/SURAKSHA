🚨 SurakshaApp — Personal Safety & Emergency Alert System
🧭 About the Project

SurakshaApp is a smart personal safety application designed to help users send emergency alerts instantly to their trusted contacts.
The app combines live location tracking, automated SOS messaging, WhatsApp integration, and a loud siren alarm — ensuring that help is always just one tap away.

It’s built with Flutter + Firebase and supports both Android and iOS.

🛡️ Key Features
🧠 Smart Emergency SOS

Instantly send SOS alerts to up to 5 emergency contacts.

Sends both SMS and WhatsApp messages automatically.

Message includes real-time Google Maps location link.

🛰️ Live Location Tracking

Fetches precise GPS coordinates (latitude & longitude).

Continuously updates the location while SOS is active.

Supports Firebase Firestore for live updates (optional).

🔊 Siren Alert System

Plays a loud emergency siren sound to attract attention.

Flashes screen light to alert nearby people visually.

📞 Direct Emergency Call

Instantly call the National Emergency Number (112) with one tap.

📍 Automatic Location Updates

Periodically updates the user’s live coordinates while SOS mode is active.

🧰 Offline Support

If no internet is available, logs SOS attempts locally for syncing later.

🛠️ Tech Stack
Category	Technology
Frontend	Flutter (Dart)
Backend (optional)	Firebase Firestore
Location Services	Geolocator Package
Messaging	Android Native SMS API (via MethodChannel)
Storage	SharedPreferences
Audio	Audioplayers
Permissions	Permission Handler
Connectivity Check	Connectivity Plus

🧩 Folder Structure
suraksha_app/
│
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   └── contacts_screen.dart
│
├── android/
│   ├── app/
│   │   ├── src/main/AndroidManifest.xml
│   │   ├── kotlin/com/suraksha_app/MainActivity.kt
│   │   └── google-services.json (Firebase config)
│
├── assets/
│   └── 70938__guitarguy1985__police2.wav
│
├── pubspec.yaml
└── README.md

⚙️ Setup Instructions
1️⃣ Clone the Repository
git clone https://github.com/YOUR_USERNAME/SurakshaApp.git
cd SurakshaApp

2️⃣ Install Dependencies
flutter pub get

3️⃣ Connect Firebase

Go to Firebase Console

Create a new project named suraksha_app

Add an Android app using package name:

com.suraksha_app


Download the google-services.json file and place it inside:

android/app/

4️⃣ Run the App
flutter run

📱 Permissions Used

The app requires the following permissions:

Permission	Purpose
ACCESS_FINE_LOCATION	To fetch user’s live location
SEND_SMS	To send SOS text messages
CALL_PHONE	To dial emergency number (112)
INTERNET	To send WhatsApp and Firebase updates
RECORD_AUDIO	(optional) To capture evidence (planned feature)
🔒 Privacy and Safety

All data, including contacts and messages, are stored locally on the user’s device.
Live location data (if enabled) is uploaded securely to Firebase Firestore.

📸 Screenshots (Add these later)
Home Screen	Contact Screen	SOS Active

	
	
🚀 Future Improvements

🧭 Real-time location sharing with map view

🎙️ Automatic audio recording evidence

🧍 User authentication with Firebase Auth

🚗 Safe route tracking and geofencing alerts

🧑‍💻 Developed By

Sandeep Kumar T
🖥️ Computer Science & Engineering
📍 India

“Your safety, one tap away — SurakshaApp.”
