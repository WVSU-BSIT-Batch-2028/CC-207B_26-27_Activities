# Unit 7 CICT Org Fair

Flutter reads fair events from a local Strapi 5 instance. The event collection contains eight published events across CSC, ITSO, Robotics and Pixel, plus one unpublished draft. Photo Walk is marked cancelled. Hour of Code takes place at WVSU Gym.

## Start Strapi

Use Node.js 24 LTS and npm. In the project folder, run:

```powershell
cd strapi
npm ci
node setup-env.cjs
npm run develop
```

Open `http://127.0.0.1:1337/admin` and create a local admin account when prompted. Under **Content Manager → Fair Event**, you can edit and publish entries. The first start seeds the demo records into SQLite. Later starts preserve your edits. The public route is `http://127.0.0.1:1337/api/fair-events` and returns published entries. In the course demo the server binds to the local machine.

## Start Flutter

Open a second terminal in the project folder and run:

```powershell
flutter pub get
Copy-Item cms.example.json cms.json
flutter run -d chrome --dart-define-from-file=cms.json
```

Open **What's On** for the events feed. Run `flutter run -d chrome` without the define file to use the built-in records. Leave `cms.json` and the Strapi `.env` out of Git.

## Verify

```powershell
flutter test test/events_test.dart test/strapi_source_test.dart
flutter test
```

With the live feed loaded, stop Strapi and tap **Refresh**. The last successful response stays visible with the offline banner. Restart Strapi and tap **Retry**. The app keeps the saved copy in memory for the current session.
