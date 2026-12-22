import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:unit6_org_fair/data/media_apis.dart';
import 'package:unit6_org_fair/data/orgs.dart';
import 'package:unit6_org_fair/data/pick_source.dart';
import 'package:unit6_org_fair/main.dart';
import 'package:unit6_org_fair/models/book.dart';
import 'package:unit6_org_fair/models/movie.dart';
import 'package:unit6_org_fair/models/pick.dart';
import 'package:unit6_org_fair/screens/my_picks_screen.dart';

class _MutablePickSource implements PickSource {
  String note = 'Original note';

  @override
  Future<List<Pick>> fetchPicks() async => [
    Pick(
      id: '1',
      title: 'Test pick',
      kind: PickKind.book,
      externalId: 'OL123W',
      note: note,
    ),
  ];
}

void main() {
  testWidgets('My Picks reloads updated notes on pull-to-refresh', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final source = _MutablePickSource();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MyPicksScreen(source: source)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Original note'), findsOneWidget);

    source.note = 'Updated note';
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pumpAndSettle();

    expect(find.text('Updated note'), findsOneWidget);
    expect(find.text('Original note'), findsNothing);
  });

  testWidgets('Shelf has My Picks, Books, and Movies tabs', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OrgFairApp(repository: OrgRepository(delay: Duration.zero)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shelf'));
    await tester.pumpAndSettle();

    expect(find.text('My Picks'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);

    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    expect(find.text('Search books'), findsOneWidget);

    await tester.tap(find.text('Movies'));
    await tester.pumpAndSettle();
    expect(find.textContaining('OMDb API key is missing'), findsOneWidget);

    await tester.tap(find.text('My Picks'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Contentful is not configured'), findsOneWidget);
  });

  group('media models', () {
    test('Book handles missing optional search fields', () {
      final book = Book.fromJson({'key': '/works/OL123W', 'title': 'A Book'});

      expect(book.workId, 'OL123W');
      expect(book.author, isNull);
      expect(book.firstPublishYear, isNull);
      expect(book.coverId, isNull);
    });

    test('BookWork supports both description response shapes', () {
      expect(
        BookWork.fromJson({
          'title': 'One',
          'description': 'Plain description',
          'covers': [42],
        }),
        isA<BookWork>()
            .having(
              (work) => work.description,
              'description',
              'Plain description',
            )
            .having((work) => work.coverId, 'coverId', 42),
      );
      expect(
        BookWork.fromJson({
          'title': 'Two',
          'description': {'value': 'Nested description'},
        }).description,
        'Nested description',
      );
    });

    test('Movie treats N/A poster as absent', () {
      final movie = Movie.fromJson({
        'imdbID': 'tt123',
        'Title': 'A Movie',
        'Year': '2025',
        'Poster': 'N/A',
      });
      expect(movie.posterUrl, isNull);
    });

    test('Pick parses Strapi v4 records', () {
      final pick = Pick.fromJson({
        'id': 7,
        'attributes': {
          'title': 'A Pick',
          'kind': 'book',
          'externalId': 'OL123W',
          'note': 'Read this',
        },
      });
      expect(pick.id, '7');
      expect(pick.kind, PickKind.book);
      expect(pick.note, 'Read this');
    });
  });

  group('API clients', () {
    test(
      'Open Library searches with fields and limit and parses docs',
      () async {
        late Uri requestedUri;
        final api = OpenLibraryApi(
          client: MockClient((request) async {
            requestedUri = request.url;
            return http.Response(
              jsonEncode({
                'docs': [
                  {
                    'key': '/works/OL123W',
                    'title': 'A Book',
                    'author_name': ['An Author'],
                    'first_publish_year': 2020,
                    'cover_i': 8,
                  },
                ],
              }),
              200,
            );
          }),
        );

        final books = await api.search('some book');

        expect(requestedUri.host, 'openlibrary.org');
        expect(requestedUri.path, '/search.json');
        expect(requestedUri.queryParameters['limit'], '20');
        expect(
          requestedUri.queryParameters['fields'],
          'key,title,author_name,first_publish_year,cover_i',
        );
        expect(books.single.workId, 'OL123W');
        expect(books.single.author, 'An Author');
      },
    );

    test('OMDb not-found search is an empty result', () async {
      final api = OmdbApi(
        key: 'test',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'Response': 'False', 'Error': 'Movie not found!'}),
            200,
          ),
        ),
      );
      expect(await api.search('missing film'), isEmpty);
    });

    test('OMDb other API errors are surfaced', () async {
      final api = OmdbApi(
        key: 'invalid',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'Response': 'False', 'Error': 'Invalid API key!'}),
            200,
          ),
        ),
      );
      await expectLater(api.search('a film'), throwsA(isA<ApiException>()));
    });

    test('Contentful source reads localized pick entries', () async {
      late Uri requestedUri;
      late http.Request requested;
      final source = ContentfulPickSource(
        spaceId: 'space123',
        environment: 'master',
        deliveryToken: 'delivery-token',
        client: MockClient((request) async {
          requested = request;
          requestedUri = request.url;
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'sys': {'id': 'entry123'},
                  'fields': {
                    'title': {'en-US': 'A Pick'},
                    'kind': {'en-US': 'movie'},
                    'externalId': {'en-US': 'tt123'},
                    'note': {'en-US': 'A note'},
                  },
                },
              ],
            }),
            200,
          );
        }),
      );

      final picks = await source.fetchPicks();

      expect(requestedUri.host, 'cdn.contentful.com');
      expect(requestedUri.path, '/spaces/space123/environments/master/entries');
      expect(requestedUri.queryParameters['content_type'], 'pick');
      expect(requested.headers['Authorization'], 'Bearer delivery-token');
      expect(picks.single.id, 'entry123');
      expect(picks.single.externalId, 'tt123');
      expect(picks.single.kind, PickKind.movie);
      expect(picks.single.note, 'A note');
    });
  });
}
