import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

// Plays the draft's background song on a loop (Story 14).
//
// The song file is NOT stored in the GitHub repo because it is copyrighted.
// Each computer needs its own copy saved as assets/music/intro.mp3.
// If the file is missing, the draft still works, just without music.
class DraftMusic {
  static const String songAsset = 'music/intro.mp3'; // path inside assets/

  final AudioPlayer _player = AudioPlayer();
  bool _loaded = false;    // true once the song has started successfully
  bool isPlaying = false;  // used for the Play/Pause Music button label

  // Starts the song and sets it to restart automatically when it ends.
  Future<void> start() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(songAsset));
      _loaded = true;
      isPlaying = true;
    } catch (e) {
      // Missing file or no audio device: keep the draft running without music.
      debugPrint('Background music could not play: $e');
      isPlaying = false;
    }
  }

  // Pauses if playing, otherwise resumes (or starts, if it never loaded).
  Future<void> toggle() async {
    try {
      if (isPlaying) {
        await _player.pause();
        isPlaying = false;
      } else if (_loaded) {
        await _player.resume();
        isPlaying = true;
      } else {
        await start();
      }
    } catch (e) {
      debugPrint('Background music error: $e');
    }
  }

  // Stops the song, for example when the draft is finished.
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('Background music error: $e');
    }
    isPlaying = false;
    _loaded = false;
  }

  // Releases the audio player when the draft page closes.
  void dispose() {
    _player.dispose();
  }
}
