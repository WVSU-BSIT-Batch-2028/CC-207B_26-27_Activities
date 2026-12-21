import 'package:http/http.dart' as http;

import '../models/book.dart';
import 'api.dart';

/// Open Library (books). A free public API: no key needed.
class OpenLibraryApi {
  OpenLibraryApi(this.client);

  final http.Client client;

  static const name = 'Open Library';

  /// Searches books by title or author.
  /// Uri.https encodes the spaces in the query, so "the hobbit" is safe.
  Future<List<Book>> search(String query) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'fields': 'key,title,author_name,first_publish_year,cover_i',
      'limit': '20',
    });
    final json = await getJson(client, uri, api: name);
    final data = json as Map<String, dynamic>;
    final docs = (data['docs'] as List?) ?? [];
    return docs
        .map((doc) => Book.fromJson(doc as Map<String, dynamic>))
        .toList();
  }

  /// The details of one work, for a pick's detail screen.
  Future<BookDetails> details(String workId) async {
    final uri = Uri.https('openlibrary.org', '/works/$workId.json');
    final json = await getJson(client, uri, api: name);
    final data = json as Map<String, dynamic>;

    // Open Library sends the description in two shapes, so a switch
    // handles both (and the missing case).
    final description = switch (data['description']) {
      final String text => text, // "description": "..."
      {'value': final String text} => text, // {"type": ..., "value": "..."}
      _ => 'No description yet.',
    };

    final covers = (data['covers'] as List?)?.cast<int>() ?? const <int>[];
    return BookDetails(
      title: data['title'] as String? ?? 'Untitled',
      description: description,
      imageUrl: covers.isEmpty
          ? null
          : 'https://covers.openlibrary.org/b/id/${covers.first}-L.jpg',
    );
  }
}

/// What the detail screen needs about a book.
class BookDetails {
  const BookDetails({
    required this.title,
    required this.description,
    this.imageUrl,
  });

  final String title;
  final String description;
  final String? imageUrl;
}
