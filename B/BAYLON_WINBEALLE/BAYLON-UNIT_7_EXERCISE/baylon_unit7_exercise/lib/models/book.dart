/// One book from an Open Library search.
class Book {
  const Book({
    required this.workId,
    required this.title,
    required this.authors,
    this.year,
    this.coverId,
  });

  /// Only the id part of Open Library's "key" ("/works/OL27482W" -> "OL27482W").
  final String workId;
  final String title;
  final List<String> authors;
  final int? year;
  final int? coverId;

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    workId: (json['key'] as String).split('/').last,
    title: json['title'] as String,
    // author_name is missing for some books, and it is a list.
    authors: [...?(json['author_name'] as List<dynamic>?)?.cast<String>()],
    year: json['first_publish_year'] as int?,
    coverId: json['cover_i'] as int?,
  );

  /// null when the book has no cover, so the tile shows an icon instead.
  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  String get firstAuthor => authors.isEmpty ? 'Unknown author' : authors.first;
}
