class Pick {
  const Pick({
    required this.title,
    required this.kind,
    required this.externalId,
    required this.note,
  });

  final String title;
  final String kind;
  final String externalId;
  final String note;

  bool get isMovie => kind == 'movie';

  factory Pick.fromJson(Map<String, dynamic> fields) => Pick(
    title: fields['title'] as String? ?? '',
    kind: (fields['kind'] as String? ?? '').trim().toLowerCase(),
    externalId: (fields['externalId'] as String? ?? '').trim(),
    note: fields['note'] as String? ?? '',
  );
}
