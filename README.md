# EchoBoard – Homework 02

## Project Overview

EchoBoard is a message board application developed using Flutter and Firebase for the Mobile App Development course. The application allows users to register, sign in, post messages, and manage their own messages. Cloud Firestore provides real-time updates and secure cloud storage.

## Student Information

- **Name:** Greena Nisheethkumar Patel
- **Repository:** https://github.com/greena-19/echo_board

## Features

- Splash screen with Firebase initialization
- User registration and login
- Input validation and error handling
- Firebase Authentication
- Firestore user profile storage
- Create, read, update, and delete messages
- Real-time message updates using Firestore streams
- Owner-only message editing and deletion
- Duplicate submission prevention
- Empty-board state
- Message timestamps
- Secure Firestore rules
- Schema migration from version 1 to version 2

## Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Emulator Suite
- Node.js
- Firebase Admin SDK
- Git and GitHub

## Application Architecture

The application separates the user interface, data models, and Firebase operations to make the code easier to maintain and test.

- `lib/models/` – User and message data models
- `lib/screens/` – Splash, authentication, and message board screens
- `lib/services/` – Authentication and Firestore operations
- `lib/widgets/` – Reusable UI components
- `lib/utils/` – Validation and Firebase configuration
- `test/` – Flutter unit tests
- `integration_test/` – Integration testing
- `rules-tests/` – Firestore security rules tests
- `migration/` – Schema migration scripts

## Authentication Flow

When the application starts, the splash screen initializes Firebase. The authentication gate checks whether a user is signed in and displays either the login screen or the message board.

New users register using their first name, last name, email, and password. Firebase Authentication creates the account, and a corresponding user profile is stored in Firestore.

## Firestore Data Model

### Users Collection

Path: `users/{uid}`

| Field | Description |
|---|---|
| uid | Unique Firebase user ID |
| firstName | User's first name |
| lastName | User's last name |
| role | Default member role |
| registrationDateTime | Server-generated registration timestamp |

### Messages Collection

Path: `messages/{messageId}`

| Field | Description |
|---|---|
| text | Message content |
| authorUid | ID of the message owner |
| authorName | Display name of the author |
| createdAt | Message creation timestamp |
| editedAt | Last modification timestamp |
| schemaVersion | Current document schema version |

User profiles and messages are stored in separate collections to maintain privacy and simplify access control. Passwords are managed by Firebase Authentication rather than stored in Firestore or custom local storage.

## Security Rules

Firestore security rules enforce the following restrictions:

- Only authenticated users can read messages.
- Users can access their own private user profiles.
- Users cannot create messages using another user's UID.
- Only message owners can edit or delete their messages.
- Message content must be valid and cannot exceed 500 characters.
- Ownership and creation metadata cannot be modified during message updates.

Security is enforced at the database level rather than relying only on UI restrictions.

## Graduate Choice Spices

### Spice 1 – Emulator Explorer

The Firebase Emulator Suite was configured to test authentication and Firestore operations in an isolated local environment.

### Spice 2 – Rules Unit Tester

Automated security rules tests were implemented to verify authorized operations and reject unauthorized requests. All six implemented rules tests passed.

### Spice 4 – Idempotent Alchemist

Unique message IDs and Firestore transactions were used to prevent duplicate message creation. An integration test submitted the same message twice and verified that only one document was created.

### Spice 5 – Schema Shape-shifter

Migration scripts were developed to convert legacy version 1 message documents into version 2 while preserving existing message content, ownership, and timestamps. The migration was executed successfully, and a second execution confirmed that already migrated documents were not modified again.

## Main Spice – Release Readiness

The Android release APK was successfully generated using Flutter's release build command.

The full Android release installation and smoke test were not performed. The release APK build is complete, but release-device verification remains outstanding.

## Setup Instructions

### Prerequisites

- Flutter SDK
- Android Studio or Xcode
- Firebase CLI
- FlutterFire CLI
- Node.js
- Java for Firebase emulators

### Clone the Repository

```bash
git clone https://github.com/greena-19/echo_board.git
cd echo_board
flutter pub get
```

### Firebase Configuration

Create or select a Firebase project, enable Email/Password Authentication, and configure Cloud Firestore.

```bash
firebase login
flutterfire configure
firebase deploy --only firestore:rules
```

Deploy rules only to a Firebase project that you own or are authorized to manage.

### Run the Application

```bash
flutter run
```

### Run with Firebase Emulators

Start the Firebase emulators:

```bash
firebase emulators:start --only auth,firestore
```

In a separate terminal:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

Emulator ports:

- Authentication: 9099
- Firestore: 8081
- Emulator UI: 4000

## Testing

### Flutter Analysis and Unit Tests

```bash
flutter analyze
flutter test test/
```

### Firestore Rules Tests

With the Firestore emulator running:

```bash
cd rules-tests
npm install
node --test firestore.test.cjs
cd ..
```

### Idempotency Integration Test

With the emulators running and the required local test account configured:

```bash
flutter test integration_test/idempotency_test.dart --dart-define=USE_FIREBASE_EMULATORS=true
```

### Schema Migration

With the Firestore emulator running:

```bash
cd migration
npm install
node seed_v1.cjs
node migrate_v2.cjs
cd ..
```

## Test Results

| Test | Result |
|---|---|
| Firebase initialization | Passed |
| Registration and login | Passed |
| Firestore user record | Passed |
| Message creation | Passed |
| Message reading | Passed |
| Message editing | Passed |
| Message deletion | Passed |
| Input validation | Passed |
| Empty-board state | Passed |
| Firestore security rules tests | 6 tests passed |
| Duplicate submission integration test | Passed |
| Schema migration | Passed |
| Flutter unit tests | 6 tests passed |
| Flutter static analysis | No issues found |
| Android release APK build | Successful |
| Second-device live update verification | Not verified |
| Android release smoke test | Not performed |

## Build Android APK

```bash
flutter build apk --release
```

Generated APK location:

`build/app/outputs/flutter-apk/app-release.apk`

The APK is provided separately as part of the assignment submission.

## Screenshots and Evidence

Screenshots and supporting testing evidence are maintained separately in the `Homework2` folder. They include application screens, Firebase records, security rules testing, duplicate submission testing, schema migration, and release APK build evidence.

The reflection and evidence document is provided separately.

## AI Assistance

ChatGPT was used to assist with implementation guidance, debugging, testing, and documentation. Implemented functionality was checked through application behavior, Flutter tests, and Firebase emulator testing.

## Future Improvements

- Message pagination for larger datasets
- Improved offline synchronization
- Better accessibility
- Additional integration tests
- Improved error recovery
- Complete Android release-device verification

## Conclusion

This project helped me understand how Firebase Authentication, Cloud Firestore, real-time streams, and security rules work together in a Flutter application. It also provided practical experience with automated security testing, duplicate submission prevention, and database schema migration.