class Book {
  const Book({
    required this.workId,
    required this.title,
    this.author,
    this.firstPublishYear,
    this.coverId,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final key = json['key'] as String? ?? '';
    return Book(
      workId: key.split('/').where((part) => part.isNotEmpty).lastOrNull ?? key,
      title: json['title'] as String? ?? 'Untitled',
      author: (json['author_name'] as List<dynamic>?)?.firstOrNull as String?,
      firstPublishYear: json['first_publish_year'] as int?,
      coverId: json['cover_i'] as int?,
    );
  }

  final String workId;
  final String title;
  final String? author;
  final int? firstPublishYear;
  final int? coverId;
}

class BookWork {
  const BookWork({
    required this.title,
    required this.description,
    this.coverId,
  });

  factory BookWork.fromJson(Map<String, dynamic> json) {
    final description = switch (json['description']) {
      String value => value,
      {'value': final String value} => value,
      _ => '',
    };
    final covers = json['covers'] as List<dynamic>?;
    return BookWork(
      title: json['title'] as String? ?? 'Untitled',
      description: description,
      coverId: covers?.whereType<int>().firstOrNull,
    );
  }

  final String title;
  final String description;
  final int? coverId;
}
