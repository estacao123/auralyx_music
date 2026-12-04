import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/mock_data.dart';

/// Cliente mínimo da API v3.0 do Jamendo (música livre).
/// Docs: https://developer.jamendo.com/v3.0/tracks
class JamendoApi {
  static const _host = 'api.jamendo.com';

  Future<List<Track>> trending({int limit = 20}) =>
      _tracks({'order': 'popularity_week', 'limit': '$limit'});

  Future<List<Track>> search(String query, {int limit = 20}) =>
      _tracks({'search': query, 'limit': '$limit'});

  Future<List<Track>> byTag(String tag, {int limit = 20}) =>
      _tracks({'tags': tag, 'order': 'popularity_month', 'limit': '$limit'});

  Future<List<Track>> byArtist(String name, {int limit = 10}) =>
      _tracks({'artist_name': name, 'order': 'popularity_total', 'limit': '$limit'});

  Future<List<Track>> _tracks(Map<String, String> query) async {
    final uri = Uri.https(_host, '/v3.0/tracks/', {
      'client_id': jamendoClientId,
      'format': 'json',
      'imagesize': '300',
      'audioformat': 'mp32',
      ...query,
    });

    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Jamendo HTTP ${res.statusCode}');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final headers = body['headers'] as Map<String, dynamic>?;
    if (headers != null && headers['status'] != 'success') {
      throw Exception(headers['error_message'] ?? 'Jamendo error');
    }

    final results = (body['results'] as List<dynamic>?) ?? const [];
    return results
        .map((e) => Track.fromJamendo(e as Map<String, dynamic>))
        .where((t) => t.audioUrl != null && t.audioUrl!.isNotEmpty)
        .toList();
  }
}
