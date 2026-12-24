import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';
import 'api_exception.dart';

const omdbKey = String.fromEnvironment('OMDB_KEY');

class OmdbApi {
  Future<List<Movie>> search(String query) async {
    final uri = Uri.https('www.omdbapi.com', '/', {
      'apikey': omdbKey,
      's': query,
      'type': 'movie',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200 && response.statusCode != 401) {
      throw ApiException('The server answered ${response.statusCode}.');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['Response'] == 'False') {
      final error = json['Error'] as String? ?? 'OMDb error';
      if (error == 'Movie not found!') return const [];
      throw ApiException(error);
    }
    final items = json['Search'] as List<dynamic>;
    return [
      for (final item in items) Movie.fromJson(item as Map<String, dynamic>),
    ];
  }
}
