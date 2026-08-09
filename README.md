# CozyCare — Flutter app (parent flow, phase 1)

This is real, runnable Flutter source — but it needs your own Firebase
project connected before `flutter run` will work. I can't do that step
for you (it needs your Google account), but it's about 10 minutes.

## What's built so far

- Parent-side flow: Home, Browse/Search, Sitter profile, Booking, Confirmation, Bookings list
- Firebase Auth (email/password) with sign up as Parent or Sitter
- Firestore data layer (`FirestoreService`) for sitters and bookings
- Design system matching the brand brief (colors, Fraunces + Nunito type)

## Not built yet (next phases)

- Sitter-side screens (availability calendar, accept/decline requests, earnings)
- Admin dashboard (Flutter version — you already have a web prototype of this)
- Real chat/messaging
- Stripe Connect payment integration — see the comment block in
  `lib/screens/parent/booking_screen.dart` for exactly what's needed
- Background check integration (Checkr or similar)
- Push notifications wiring (package is included, not yet connected)

## Setup

1. **Install Flutter** (if you haven't): https://docs.flutter.dev/get-started/install

2. **Create a Firebase project**: https://console.firebase.google.com
   - Enable **Authentication** → Email/Password sign-in method
   - Create a **Firestore Database** (start in test mode for development)

3. **Connect this project to Firebase**:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart`. Then uncomment the two
   related lines in `lib/main.dart`.

4. **Install dependencies and run**:
   ```
   flutter pub get
   flutter run
   ```

5. **Seed some test sitters** so Home/Browse aren't empty — easiest way
   is adding a few documents directly in the Firebase console under a
   `sitters` collection, matching the shape in `lib/models/sitter.dart`,
   with `approved: true` and `availableNow: true`.

## Firestore security rules (starting point)

Test mode leaves your database open to anyone — replace it before any
real user data goes in. A reasonable starting point:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /sitters/{sitterId} {
      allow read: if resource.data.approved == true;
      allow write: if request.auth != null && request.auth.uid == sitterId;
    }
    match /bookings/{bookingId} {
      allow read, write: if request.auth != null &&
        (request.auth.uid == resource.data.parentId || request.auth.uid == resource.data.sitterId);
    }
  }
}
```
Admin-only actions (approving sitters, refunds) should go through Cloud
Functions with an admin custom claim, not direct client writes.
