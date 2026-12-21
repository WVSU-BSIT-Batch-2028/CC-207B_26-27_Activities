import '../models/pick.dart';

/// The screens only know this interface, never a particular CMS. Moving to
/// another CMS means writing one new class and changing one line in main.
abstract interface class PickSource {
  /// Shown on the My Picks tab, e.g. 'Contentful'.
  String get name;

  Future<List<Pick>> fetchPicks();
}
