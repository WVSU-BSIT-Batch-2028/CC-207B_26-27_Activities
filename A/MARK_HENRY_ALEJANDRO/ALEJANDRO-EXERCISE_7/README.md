# CC 207B Unit 7 Exercise

My Profile now has a **Shelf** destination with three tabs. **My Picks** reads your published recommendations from Strapi 5. **Books** searches Open Library. **Movies** searches OMDb. The copy button on a search result copies the ID to paste into Strapi.

## Set up Strapi

1. Start the Strapi 5 backend from your Unit 7 assignment in development mode with `npm run develop`. Open `http://localhost:1337/admin`.
2. In **Content-Type Builder**, create a collection type named **Pick** with **Draft & Publish** enabled. Use the plural API ID `picks`. Add the fields below and save.

   | Field | Strapi type |
   | --- | --- |
   | `title` | Text, short |
   | `kind` | Enumeration with `book` and `movie` |
   | `externalId` | Text, short |
   | `note` | Text, long |

3. In **Settings → Users & Permissions plugin → Roles → Public → Pick**, enable `find` and save. The app reads only the collection endpoint. After you publish an entry, `http://localhost:1337/api/picks` should return it in the `data` array.
4. In **Content Manager → Pick**, create and **publish** two books and two movies. Copy their IDs from search results and write a short note in your own words about why you recommend each one.

   | Title to search | Kind | Example external ID |
   | --- | --- | --- |
   | The Hobbit | `book` | `OL27482W` |
   | Pride and Prejudice | `book` | `OL66554W` |
   | Interstellar | `movie` | `tt0816692` |
   | Inception | `movie` | `tt1375666` |

[Strapi REST API documentation](https://docs.strapi.io/cms/api/rest)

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
