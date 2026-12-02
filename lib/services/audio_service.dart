import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _enabled = true;

  static const List<String> _tracks = [
    'audio/music_1.mp3',
    'audio/music_2.mp3',
    'audio/music_3.mp3',
    'audio/music_4.mp3',
  ];

  Future<void> init(bool soundEnabled) async {
    _enabled = soundEnabled;
    if (kIsWeb) {
      // Browsers block autoplay before user interaction; start on explicit toggle/tap.
      return;
    }
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.45);
      if (_enabled) {
        await startMusic();
      }
    } catch (_) {}
  }

  Future<void> startMusic() async {
    if (!_enabled || _isPlaying) return;
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.45);
      final track = _tracks[Random().nextInt(_tracks.length)];
      await _player.play(AssetSource(track));
      _isPlaying = true;
    } catch (_) {
      // Ignore audio errors on unsupported/autoplay-blocked environments
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _enabled = enabled;
    if (enabled) {
      await startMusic();
    } else {
      _isPlaying = false;
      try {
        await _player.pause();
      } catch (_) {}
    }
  }

  bool get isEnabled => _enabled;
}
