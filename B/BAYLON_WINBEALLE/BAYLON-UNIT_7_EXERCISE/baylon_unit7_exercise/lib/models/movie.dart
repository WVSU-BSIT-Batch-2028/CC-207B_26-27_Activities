/// One movie from an OMDb search.
class Movie {
  const Movie({
    required this.imdbId,
    required this.title,
    required this.year,
    this.posterUrl,
  });

  final String imdbId;
  final String title;
  final String year;
  final String? posterUrl;

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    imdbId: json['imdbID'] as String,
    title: json['Title'] as String,
    year: json['Year'] as String? ?? '',
    // OMDb sends the string "N/A" when there is no poster.
    posterUrl: _poster(json['Poster']),
  );

  static String? _poster(Object? value) {
    final text = value as String?;
    if (text == null || text.isEmpty || text == 'N/A') return null;
    return text;
  }
}
