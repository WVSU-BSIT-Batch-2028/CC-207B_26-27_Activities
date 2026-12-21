# CC 207B Unit 7 Exercise

My Profile now has a **Shelf** destination with three tabs. **My Picks** reads your published recommendations from Strapi 5. **Books** searches Open Library. **Movies** searches OMDb. The copy button on a search result copies the ID to paste into Strapi.

## Set up Strapi

The [Unit 7 Assignment backend](../ALEJANDRO-ASSIGNMENT_7/strapi) also serves this exercise. From the exercise folder, start it in a separate terminal.

```powershell
cd ../ALEJANDRO-ASSIGNMENT_7/strapi
npm ci
node setup-env.cjs
npm run develop
```

The first startup seeds and publishes the four picks below. The seed skips any existing pick with the same kind and external ID. The app reads published entries from `http://localhost:1337/api/picks`.

| Title | Kind | External ID |
| --- | --- | --- |
| The Hobbit | `book` | `OL27482W` |
| Pride and Prejudice | `book` | `OL66554W` |
| Beetlejuice (1988) | `movie` | `tt0094721` |
| Interstellar | `movie` | `tt0816692` |

To edit or add recommendations, open `http://localhost:1337/admin` and go to **Content Manager → Pick**. Each record has a title, kind, external ID, and recommendation note. Publish your changes, then refresh **My Picks**.

## Run the app

[Request and activate a free OMDb API key](https://www.omdbapi.com/apikey.aspx). Substitute your activated key for `your-key` in the local command. Keep the key out of GitHub and screenshots.

```powershell
flutter pub get
flutter run -d chrome --dart-define=CMS_URL=http://localhost:1337 --dart-define=OMDB_KEY=your-key
```

For an Android emulator, use `flutter devices` to find its device ID, replace `chrome` with that ID, and use `http://10.0.2.2:1337` as the CMS URL. The Android debug build allows local HTTP.

## Verify and capture evidence

- Search a book and a movie with three or more characters. Check the result list and copy-button feedback.
- Open **My Picks** and confirm that all four published records appear. Tap a book and a movie to check that each detail screen shows your recommendation and the API summary.
- Edit one note in Strapi and publish the change. Pull down on **My Picks** to confirm that the new note appears.
- Add screenshots of the running app to **Evidences** in the exercise document. Useful views include the published picks, a pick detail, book search, and movie search.

The local Flutter project is named `alejandro_unit7_exercise`. Follow the class repository's submission conventions when you upload. The Unit 6 submission used `A/MARK_HENRY_ALEJANDRO/ALEJANDRO-EXERCISE_6`; the corresponding Unit 7 folder would be `A/MARK_HENRY_ALEJANDRO/ALEJANDRO-EXERCISE_7`.

[Class submission repository](https://github.com/WVSU-BSIT-Batch-2028/CC-207B_26-27_Activities)
