import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'mock_data.dart';

/// Player do app. Toca áudio de verdade (just_audio) quando a faixa tem
/// `audioUrl`; faixas de demonstração (sem URL) são apenas simuladas.
class PlayerState extends ChangeNotifier {
  PlayerState() {
    _audio = ja.AudioPlayer();
    _subs.add(_audio.positionStream.listen(_onPosition));
    _subs.add(_audio.playerStateStream.listen(_onState));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  late final ja.AudioPlayer _audio;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _timer;

  List<Track> _queue = AuralyxMockData.tracks;
  int _index = 0;
  int _position = 0;
  bool _isPlaying = false;
  bool _loading = false;
  String? _error;
  String? _loadedId;
  final Map<String, Track> _liked = {};
  final List<Track> _recent = [];

  List<Track> get queue => _queue;
  Track get current => _queue[_index];
  bool get hasStarted => _loadedId != null;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _loading;
  String? get error => _error;
  int get position => _position;
  List<Track> get recent => List.unmodifiable(_recent);

  bool get liked => _liked.containsKey(current.id);
  List<Track> get likedTracks => _liked.values.toList();

  bool get _simulated => current.audioUrl == null || current.audioUrl!.isEmpty;

  int get duration =>
      current.seconds > 0 ? current.seconds : (_audio.duration?.inSeconds ?? 0);

  double get progress =>
      duration == 0 ? 0.0 : (_position / duration).clamp(0.0, 1.0).toDouble();

  bool isCurrent(Track t) => current.id == t.id;

  // ---------------------------------------------------------------- eventos

  void _onPosition(Duration d) {
    if (_simulated || _loadedId == null) return;
    final s = d.inSeconds;
    if (s != _position) {
      _position = s;
      notifyListeners();
    }
  }

  void _onState(ja.PlayerState st) {
    if (_simulated || _loadedId == null) return;
    _isPlaying = st.playing || _loading;
    if (st.processingState == ja.ProcessingState.completed) {
      next();
      return;
    }
    notifyListeners();
  }

  void _tick() {
    if (!_simulated || !_isPlaying) return;
    _position++;
    if (_position >= current.seconds) {
      next();
      return;
    }
    notifyListeners();
  }

  // --------------------------------------------------------------- controle

  /// Toca [track]. Se [queue] for informada, ela vira a fila atual.
  Future<void> play(Track track, {List<Track>? queue}) async {
    if (queue != null && queue.isNotEmpty) {
      _queue = List<Track>.from(queue);
    }
    var idx = _queue.indexWhere((t) => t.id == track.id);
    if (idx == -1) {
      _queue = [track];
      idx = 0;
    }
    _index = idx;

    if (_loadedId == track.id) {
      await _resume();
    } else {
      await _load();
    }
  }

  Future<void> _load() async {
    final t = current;
    _loadedId = t.id;
    _position = 0;
    _error = null;

    _recent.removeWhere((r) => r.id == t.id);
    _recent.insert(0, t);
    if (_recent.length > 6) _recent.removeLast();

    if (_simulated) {
      await _audio.stop();
      _loading = false;
      _isPlaying = true;
      notifyListeners();
      return;
    }

    _loading = true;
    _isPlaying = true;
    notifyListeners();
    try {
      await _audio.setUrl(t.audioUrl!);
      if (_loadedId != t.id) return; // o usuário trocou de faixa
      unawaited(_audio.play());
    } catch (_) {
      if (_loadedId != t.id) return;
      _error = 'Could not play this track.';
      _isPlaying = false;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> _resume() async {
    if (_simulated) {
      _isPlaying = true;
      notifyListeners();
    } else if (!_audio.playing) {
      unawaited(_audio.play());
    }
  }

  Future<void> toggle() async {
    if (_loadedId != current.id) {
      await _load();
      return;
    }
    if (_simulated) {
      _isPlaying = !_isPlaying;
      notifyListeners();
      return;
    }
    if (_audio.playing) {
      await _audio.pause();
    } else {
      unawaited(_audio.play());
    }
  }

  Future<void> next() async {
    _index = (_index + 1) % _queue.length;
    await _load();
  }

  Future<void> previous() async {
    if (_position > 3) {
      seek(0);
      return;
    }
    _index = (_index - 1 + _queue.length) % _queue.length;
    await _load();
  }

  void seek(double fraction) {
    final target = (fraction * duration).round();
    _position = target;
    notifyListeners();
    if (!_simulated && _loadedId == current.id) {
      _audio.seek(Duration(seconds: target));
    }
  }

  void toggleLike() {
    final t = current;
    if (_liked.containsKey(t.id)) {
      _liked.remove(t.id);
    } else {
      _liked[t.id] = t;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _audio.dispose();
    super.dispose();
  }
}
