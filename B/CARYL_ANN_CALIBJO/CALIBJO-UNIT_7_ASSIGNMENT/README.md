# Unit 7 Assignment: CICT Org Fair part 3

    Name: Caryl Ann Calibjo
    Section: BSIT 3-B
    CMS used: Contentful (Content Delivery API)

## How to run

    Create a file named cms.json next to pubspec.yaml. It is not in this repo, because it holds a token.

    { "CMS": "contentful", "CMS_SPACE": "YOUR-SPACE-ID", "CMS_TOKEN": "YOUR-DELIVERY-TOKEN" }

    Then run: flutter run --dart-define-from-file=cms.json

    Without cms.json, the app uses the built-in sample events.

## E1. Moving from one CMS to another

    To move the app from one CMS to another, I change only the source class that the app creates. For example, I use StrapiEventSource instead of ContentfulEventSource. I also change the values in cms.json. Everything else stays the same: the screens, the FairEvent model, the repository and the EventSource interface. This works because the screens only know the EventSource interface. They only call fetchEvents(). They never care where the events come from.

## E2. Is CMS_TOKEN a secret?

    No. These values are put into the app when it is built, so they travel inside the app file or the website code. Anyone who has the app can find them. The .gitignore file keeps cms.json out of GitHub, but it does not hide the token inside a built app. A token that only reads published content is safe to put here. In Contentful, that is the Content Delivery token. It can read the published events and nothing else. A token that can change or delete content is never safe here. Examples are the Content Management token, a Strapi admin or write token, and any key that can write. The Preview token is also not for a public app, because it can read unpublished drafts. Those tokens must stay on a server that I control.

## E3. Comparing the CMS files

    When I compare the Contentful file with the Strapi file, the shape of the class is the same. Both implement EventSource, build a URL, prepare headers, call getJson() and turn the answer into a List<FairEvent>. The URL and the headers differ in small ways. Contentful uses a cdn.contentful.com address with the space id, and it always sends a Bearer token. Strapi uses my own server address with /api/fair-events, and it sends the token only when the token is not empty, because the Public role can read without one. The parsing differs the most. Contentful puts the list under items, the id under item['sys']['id'] and the values under item['fields'], and it leaves empty fields out. Strapi puts the list under data, uses documentId as the id, puts the values straight inside each item, and sends empty fields as null. The URL and the header are only values I swap. The parsing must follow whatever JSON shape the CMS decides to send. So I have to read that shape first, and I cannot reuse the parsing code from one CMS in another.

## E4. Who fixes each error

    A 401 error is fixed by the developer. The token is wrong or missing, or the read permission is off. The user cannot fix it. A 404 error is also fixed by the developer. The URL, the space or the content type name is wrong. A 500 error is fixed by the people who run the CMS. Their server broke, and nobody on the app side can repair it. The user can only wait and try again. The only errors users can fix themselves are their own problems, like having no internet.

## E5. Showing the saved copy offline

    This is a feature, not a bug. When the internet drops, the app still shows the events from the last good load, and a banner tells the user the list may be old. That is better than an empty screen. But the saved copy lives only in memory, in the \_lastGood variable. If the user closes the app and opens it again with no internet, the variable is empty. The repository then has nothing to return, so the error goes through and the user sees the error message with a Retry button. To fix this, the app would have to save the events on the phone's storage, for example with a file or the shared_preferences package.

## E6. Why the request starts in initState

    If I wrote future: widget.repository.load() inside build(), the app would send a new request every time build() runs. Flutter runs build() many times: when the screen turns, when the keyboard opens, when a parent rebuilds, or when setState is called. So the app could send many requests for no reason, and the FutureBuilder would start over each time and flash the loading spinner. With initState, the request starts once, when the screen is first created. After that, it starts again only when the user taps refresh or pulls down to refresh.

## E7. Why \_refresh must wait for the answer

    RefreshIndicator hides its spinner as soon as the Future it receives completes. If \_refresh returned right away, before the CMS answered, the spinner would disappear at once. The user would see the old list and no sign that anything was loading. Then the list would suddenly change when the answer arrived. Because \_refresh awaits the new load, the spinner stays until the new events are ready.

## E8. The Z and toLocal()

    The Z at the end of the time means UTC, the world's standard time with zero offset. The CMS sends times in UTC, so 2026-11-08T05:00:00.000Z is 5:00 AM UTC. toLocal() changes the time into the phone's own time zone. Iloilo is 8 hours ahead of UTC, so a student there sees 1:00 PM. Without toLocal(), the app would show the raw UTC time, 5:00 AM, which is 8 hours too early.
