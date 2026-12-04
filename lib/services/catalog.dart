import 'package:flutter/foundation.dart';
import '../config.dart';
import '../models/mock_data.dart';
import 'jamendo_api.dart';

/// Catálogo de músicas (Jamendo). Sem client_id, devolve as faixas de demo.
class Catalog extends ChangeNotifier {
  Catalog._();
  static final Catalog instance = Catalog._();

  final JamendoApi _api = JamendoApi();

  List<Track> trending = const [];
  bool loadingTrending = false;
  String? trendingError;

  final Map<String, Future<List<Track>>> _tagCache = {};

  Future<List<Track>> _run(
    Future<List<Track>> Function() real,
    List<Track> Function() fallback,
  ) async {
    if (!hasJamendoKey) return fallback();
    return real();
  }

  Future<void> loadTrending({bool force = false}) async {
    if (loadingTrending) return;
    if (!force && trending.isNotEmpty) return;

    loadingTrending = true;
    trendingError = null;
    notifyListeners();
    try {
      trending = await _run(() => _api.trending(limit: 20), () => AuralyxMockData.tracks);
    } catch (_) {
      trendingError = 'Could not load music. Check your connection.';
    }
    loadingTrending = false;
    notifyListeners();
  }

  Future<List<Track>> tracksForTag(String tag) {
    final cached = _tagCache[tag];
    if (cached != null) return cached;

    final future = _run(() => _api.byTag(tag), () => AuralyxMockData.tracks);
    _tagCache[tag] = future;
    future.catchError((_) {
      _tagCache.remove(tag); // permite tentar de novo
      return <Track>[];
    });
    return future;
  }

  Future<List<Track>> search(String query) {
    final q = query.toLowerCase();
    return _run(
      () => _api.search(query),
      () => AuralyxMockData.tracks
          .where((t) => t.title.toLowerCase().contains(q) || t.artist.toLowerCase().contains(q))
          .toList(),
    );
  }

  Future<List<Track>> tracksByArtist(String name) {
    return _run(
      () => _api.byArtist(name),
      () => AuralyxMockData.tracks.where((t) => t.artist == name).toList(),
    );
  }
}
