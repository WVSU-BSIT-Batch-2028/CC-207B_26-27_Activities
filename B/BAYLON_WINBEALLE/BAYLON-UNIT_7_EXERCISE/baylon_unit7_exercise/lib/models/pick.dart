/// What kind of thing a pick points at.
enum PickKind { book, movie }

/// One recommendation written in the CMS. It only stores the id and the
/// note; the cover, year and summary come from the API when it is opened.
class Pick {
  const Pick({
    required this.id,
    required this.title,
    required this.kind,
    required this.externalId,
    required this.note,
  });

  final String id;
  final String title;
  final PickKind kind;

  /// An Open Library work id ("OL27482W") or an IMDb id ("tt0816692").
  final String externalId;
  final String note;

  bool get isBook => kind == PickKind.book;
}
