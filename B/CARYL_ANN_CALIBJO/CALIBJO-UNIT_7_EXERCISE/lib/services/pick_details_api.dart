import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pick.dart';
import 'api_exception.dart';
import 'omdb_api.dart';

class PickDetails {
  const PickDetails({required this.summary, this.imageUrl, this.year});

  final String summary;
  final String? imageUrl;
  final String? year;
}

class PickDetailsApi {
  Future<PickDetails> fetch(Pick pick) =>
      pick.isMovie ? _movie(pick.externalId) : _book(pick.externalId);

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw ApiException('The server answered ${response.statusCode}.');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<PickDetails> _book(String id) async {
    final json = await _get(Uri.https('openlibrary.org', '/works/$id.json'));
    final description = switch (json['description']) {
      final String text => text,
      {'value': final String text} => text,
      _ => 'No description yet.',
    };
    final covers = (json['covers'] as List<dynamic>? ?? [])
        .whereType<int>()
        .where((cover) => cover > 0);
    return PickDetails(
      summary: description,
      year: json['first_publish_date'] as String?,
      imageUrl: covers.isEmpty
          ? null
          : 'https://covers.openlibrary.org/b/id/${covers.first}-M.jpg',
    );
  }

  Future<PickDetails> _movie(String id) async {
    final json = await _get(
      Uri.https('www.omdbapi.com', '/', {
        'apikey': omdbKey,
        'i': id,
        'plot': 'short',
      }),
    );
    if (json['Response'] == 'False') {
      throw ApiException(json['Error'] as String? ?? 'OMDb error');
    }
    final poster = json['Poster'] as String?;
    return PickDetails(
      summary: json['Plot'] as String? ?? 'No description yet.',
      year: json['Year'] as String?,
      imageUrl: poster == 'N/A' ? null : poster,
    );
  }
}
