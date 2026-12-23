# CICT Org Fair — Unit 7 Shelf

The app adds a Shelf tab with Open Library book search, OMDb movie search, and
Contentful-backed picks.

## Run

1. Get an OMDb API key from [omdbapi.com/apikey.aspx](https://www.omdbapi.com/apikey.aspx).
2. Set up Contentful as described below.
3. Run from this project directory, replacing the example values:

   ```sh
   flutter pub get
   flutter run --dart-define=OMDB_KEY=your-key --dart-define=CONTENTFUL_SPACE_ID=your-space-id --dart-define=CONTENTFUL_DELIVERY_TOKEN=your-delivery-token
   ```

The Content Delivery API token is read-only, but can access published content
in your space. Do not commit it to source control. For an Android emulator,
hosted API calls work directly over the internet; use the emulator's networking
only if you are accessing a local service.

## Contentful setup

1. Create a free account at [contentful.com](https://www.contentful.com/sign-up/).
2. Create a space. In **Settings → General settings**, copy the **Space ID**.
3. Go to **Content model → Add content type**. Name it **Pick** and set its
   **Content type ID** to exactly `pick`.
4. Add fields with these field IDs (IDs must match exactly):

   | Name | Field ID | Type |
   |---|---|---|
   | Title | `title` | Short text |
   | Kind | `kind` | Short text |
   | External ID | `externalId` | Short text |
   | Note | `note` | Long text |

5. In **Settings → API keys**, create an API key and copy its **Content
   Delivery API - access token**. The app only needs read access.
6. Publish the content type, then create and publish four Pick entries: two
   books and two movies. Set `kind` to `book` or `movie`, use work/IMDb IDs
   copied from the search tabs, and write a short note for each.
7. Start the app using your Space ID and Delivery API access token in the
   `--dart-define` arguments above. Open **Shelf → My Picks** to see published
   entries; pull down to refresh after editing a note.

The app calls Contentful's Delivery API at
`https://cdn.contentful.com/spaces/{space-id}/environments/master/entries?content_type=pick`.
