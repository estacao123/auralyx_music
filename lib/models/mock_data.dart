class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final int seconds;
  final String plays;
  final String? audioUrl;
  final String? imageUrl;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.seconds,
    this.album = '',
    this.plays = '',
    this.audioUrl,
    this.imageUrl,
  });

  /// Converte um item da API do Jamendo (/v3.0/tracks) em Track.
  factory Track.fromJamendo(Map<String, dynamic> j) {
    final img = (j['image'] ?? j['album_image'])?.toString();
    return Track(
      id: 'j${j['id']}',
      title: (j['name'] ?? 'Unknown').toString(),
      artist: (j['artist_name'] ?? 'Unknown artist').toString(),
      album: (j['album_name'] ?? '').toString(),
      seconds: int.tryParse('${j['duration']}') ?? 0,
      audioUrl: j['audio']?.toString(),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
    );
  }

  String get duration => formatDuration(seconds);
}

class Playlist {
  final String id;
  final String title;
  final String creator;
  final String info;
  final List<Track> tracks;

  /// Quando preenchido, as faixas são buscadas na API por essa tag/gênero.
  final String? tag;

  const Playlist({
    required this.id,
    required this.title,
    required this.creator,
    required this.info,
    this.tracks = const [],
    this.tag,
  });
}

String formatDuration(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

class AuralyxMockData {
  AuralyxMockData._();

  static const String userName = 'Mateus Castro';

  // Faixas de exemplo (modo demo, sem áudio).
  static const Track t1 = Track(id: 't1', title: 'Neon Nocturne', artist: 'The Synthetic Dreamer', seconds: 222);
  static const Track t2 = Track(id: 't2', title: 'Cybernetic Pulse', artist: 'The Synthetic Dreamer', seconds: 255);
  static const Track t3 = Track(id: 't3', title: 'Starlight Horizon', artist: 'Lost Ray', seconds: 208);
  static const Track t4 = Track(id: 't4', title: 'Subzero', artist: 'Deep Tech Collective', seconds: 242);
  static const Track t5 = Track(id: 't5', title: 'Ghost Notes', artist: 'Acoustic Soul', seconds: 195);

  static const List<Track> tracks = [t1, t2, t3, t4, t5];

  // Playlists: as faixas vêm da API do Jamendo pela tag.
  static const Playlist midnightSessions = Playlist(
    id: 'p1',
    title: 'Midnight Sessions',
    creator: userName,
    info: 'Ambient & chill',
    tag: 'ambient',
  );

  static const List<Playlist> libraryPlaylists = [
    midnightSessions,
    Playlist(
      id: 'p2',
      title: 'Midnight Theory',
      creator: 'Auralyx',
      info: 'Electronic',
      tag: 'electronic',
    ),
    Playlist(
      id: 'p3',
      title: 'Neon Drive',
      creator: 'Auralyx',
      info: 'House & dance',
      tag: 'house',
    ),
    Playlist(
      id: 'p4',
      title: 'Deep Focus',
      creator: userName,
      info: 'Lounge & focus',
      tag: 'lounge',
    ),
    Playlist(
      id: 'p5',
      title: 'Chill Frequencies',
      creator: 'Auralyx',
      info: 'Chillout',
      tag: 'chillout',
    ),
    Playlist(
      id: 'p6',
      title: 'Late Night Code',
      creator: userName,
      info: 'Techno',
      tag: 'techno',
    ),
  ];
}
