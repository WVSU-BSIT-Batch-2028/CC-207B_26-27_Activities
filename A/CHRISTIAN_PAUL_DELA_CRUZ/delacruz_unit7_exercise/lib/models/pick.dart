enum PickKind {
  book,
  movie;

  static PickKind parse(Object? value) => switch (value) {
    'book' => PickKind.book,
    'movie' => PickKind.movie,
    _ => throw FormatException('Unknown pick kind: $value'),
  };
}

class Pick {
  const Pick({
    required this.id,
    required this.title,
    required this.kind,
    required this.externalId,
    required this.note,
  });

  factory Pick.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'];
    final fields = attributes is Map<String, dynamic> ? attributes : json;
    return Pick(
      id: json['documentId'] as String? ?? json['id']?.toString() ?? '',
      title: _requiredString(fields, 'title'),
      kind: PickKind.parse(fields['kind']),
      externalId: _requiredString(fields, 'externalId'),
      note: fields['note'] as String? ?? '',
    );
  }

  static String _requiredString(Map<String, dynamic> fields, String key) {
    final value = fields[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Pick is missing a valid "$key" field.');
  }

  final String id;
  final String title;
  final PickKind kind;
  final String externalId;
  final String note;
}
