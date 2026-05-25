# Digital Books

Flutter оқу жобасы. Бұл қосымша Яндекс компаниясымен байланысы жоқ.

## Marking scheme coverage

- Screen layout: bottom navigation, catalog, search, reader, profile.
- Colors and typography: clean book-app style with consistent cards, covers, buttons.
- Authentication: Firebase Auth email/password login and registration.
- CRUD: add book, read library stream, update progress/bookmark, delete book.
- Firebase backend: Cloud Firestore stores user library and profile stats.
- Routing: bottom navigation and detail/reader page routes.
- State management: `StreamBuilder` loading/error/empty states and real-time updates.
- QA: empty input, short password, auth/network errors handled with snackbars.
- Demo: use the same account on two phones; library/progress syncs live.

## Firebase setup

1. Create Firebase project.
2. Enable Email/Password in Firebase Authentication.
3. Enable Cloud Firestore.
4. Put Android `google-services.json` into `android/app/`.
5. Publish rules from `firestore.rules`.

## Run

```bash
flutter pub get
flutter run
```
