/// Discover session ops — Phase 2 contracts for live FUNET navigation/filters.
///
/// No Flutter widgets here. No reasoning — UI execution only.
library;

/// Ops that Discover Action Layer results may trigger on the FUNET body.
abstract class DiscoverSessionOps {
  Future<bool> openTrends({String? query});

  Future<bool> openRankings({String? ranking, String? period});

  Future<bool> openDiscoverSettings();

  Future<bool> openContent({String? contentId});

  Future<bool> applyCategoryFilter(String category);

  Future<bool> removeCategoryFilter(String category);

  Future<Map<String, dynamic>> readPreferences();

  Future<bool> updatePreferences(Map<String, dynamic> updates);
}

/// Host for the live FUNET ops adapter (wired from Discover UI).
abstract final class DiscoverSessionOpsHost {
  static DiscoverSessionOps? live;
}

class NoopDiscoverSessionOps implements DiscoverSessionOps {
  @override
  Future<bool> openTrends({String? query}) async => false;

  @override
  Future<bool> openRankings({String? ranking, String? period}) async => false;

  @override
  Future<bool> openDiscoverSettings() async => false;

  @override
  Future<bool> openContent({String? contentId}) async => false;

  @override
  Future<bool> applyCategoryFilter(String category) async => false;

  @override
  Future<bool> removeCategoryFilter(String category) async => false;

  @override
  Future<Map<String, dynamic>> readPreferences() async => const {};

  @override
  Future<bool> updatePreferences(Map<String, dynamic> updates) async => false;
}

/// In-memory ops for unit tests — records calls, no Flutter.
class RecordingDiscoverSessionOps implements DiscoverSessionOps {
  final List<String> calls = [];
  Map<String, dynamic> preferences = {};
  String? activeCategory;
  String? activeRanking;
  String? activeContentId;

  @override
  Future<bool> openTrends({String? query}) async {
    calls.add('openTrends:${query ?? ''}');
    return true;
  }

  @override
  Future<bool> openRankings({String? ranking, String? period}) async {
    activeRanking = ranking;
    calls.add('openRankings:${ranking ?? ''}:${period ?? ''}');
    return true;
  }

  @override
  Future<bool> openDiscoverSettings() async {
    calls.add('openDiscoverSettings');
    return true;
  }

  @override
  Future<bool> openContent({String? contentId}) async {
    activeContentId = contentId;
    calls.add('openContent:${contentId ?? ''}');
    return true;
  }

  @override
  Future<bool> applyCategoryFilter(String category) async {
    activeCategory = category;
    calls.add('applyCategory:$category');
    return true;
  }

  @override
  Future<bool> removeCategoryFilter(String category) async {
    if (activeCategory == category) activeCategory = null;
    calls.add('removeCategory:$category');
    return true;
  }

  @override
  Future<Map<String, dynamic>> readPreferences() async =>
      Map<String, dynamic>.from(preferences);

  @override
  Future<bool> updatePreferences(Map<String, dynamic> updates) async {
    preferences.addAll(updates);
    calls.add('updatePreferences');
    return true;
  }
}
