import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/movie.dart';
import 'api.dart';

/// OMDb (movies). Needs a free key, passed in with --dart-define=OMDB_KEY=...
class OmdbApi {
  OmdbApi(this.client, {this.apiKey = omdbKey});

  final http.Client client;
  final String apiKey;

  static const name = 'OMDb';

  Future<List<Movie>> search(String query) async {
    final uri = Uri.https('www.omdbapi.com', '/', {
      'apikey': apiKey,
      's': query,
      'type': 'movie',
    });
    final response = await _get(uri);
    final json = _checkResponse(response);
    final results = (json['Search'] as List?) ?? [];
    return results
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// The details of one movie, for a pick's detail screen.
  Future<MovieDetails> details(String imdbId) async {
    final uri = Uri.https('www.omdbapi.com', '/', {
      'apikey': apiKey,
      'i': imdbId,
      'plot': 'short',
    });
    final response = await _get(uri);
    final json = _checkResponse(response);
    final poster = json['Poster'] as String?;
    return MovieDetails(
      title: json['Title'] as String? ?? 'Untitled',
      year: json['Year'] as String? ?? '',
      plot: json['Plot'] as String? ?? 'No summary yet.',
      imageUrl: (poster == null || poster == 'N/A') ? null : poster,
    );
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await client.get(uri).timeout(const Duration(seconds: 10));
    } on http.ClientException {
      throw const ApiException(
        'No connection. Check your internet and try again.',
      );
    }
  }

  /// OMDb says "not found" with status 200, so the body has to be checked
  /// as well as the status code.
  Map<String, dynamic> _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      decodeOrThrow(response, name);
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['Response'] == 'False') {
      final error = json['Error'] as String? ?? 'OMDb error';
      // "not found" is an empty result, not something that went wrong.
      if (error == 'Movie not found!') return const {'Search': []};
      throw ApiException(error); // e.g. "Invalid API key!"
    }
    return json;
  }
}

/// What the detail screen needs about a movie.
class MovieDetails {
  const MovieDetails({
    required this.title,
    required this.year,
    required this.plot,
    this.imageUrl,
  });

  final String title;
  final String year;
  final String plot;
  final String? imageUrl;
}
