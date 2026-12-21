import 'package:http/http.dart' as http;

import '../../models/pick.dart';
import '../api.dart';
import '../pick_source.dart';

/// Contentful (hosted headless CMS), Content Delivery API.
///
/// Content model: "Pick" with the API identifier pick.
/// Fields (field ID: type): title: Short text, kind: Short text
/// (book or movie), externalId: Short text, note: Long text.
///
/// Contentful answers:
/// { "sys": { "type": "Array" }, "total": 4, "items": [
///     { "sys": { "id": "3xYz...", "type": "Entry" },
///       "fields": { "title": "The Hobbit", "kind": "book",
///                   "externalId": "OL27482W", "note": "..." } } ] }
/// A field left empty is not sent at all, so fields['note'] can be null.
class ContentfulPickSource implements PickSource {
  ContentfulPickSource(
    this.client, {
    required this.spaceId,
    required this.token,
    this.environment = 'master',
  });

  final http.Client client;
  final String spaceId;

  /// The Content Delivery API access token (read-only, published entries).
  /// Never the Content Management token.
  final String token;
  final String environment;

  @override
  String get name => 'Contentful';

  @override
  Future<List<Pick>> fetchPicks() async {
    final uri = Uri.https(
      'cdn.contentful.com',
      '/spaces/$spaceId/environments/$environment/entries',
      {'content_type': 'pick', 'order': 'fields.title', 'limit': '100'},
    );
    final headers = <String, String>{'Authorization': 'Bearer $token'};
    final json = await getJson(client, uri, api: name, headers: headers);

    final data = json as Map<String, dynamic>;
    final items = (data['items'] as List?) ?? [];
    return items.map((item) {
      final f = (item['fields'] as Map<String, dynamic>?) ?? {};
      return Pick(
        id: item['sys']['id'] as String,
        title: f['title'] as String? ?? 'Untitled',
        // Anything that is not exactly "movie" is treated as a book.
        kind: (f['kind'] as String?) == 'movie'
            ? PickKind.movie
            : PickKind.book,
        externalId: f['externalId'] as String? ?? '',
        note: f['note'] as String? ?? '',
      );
    }).toList();
  }
}
