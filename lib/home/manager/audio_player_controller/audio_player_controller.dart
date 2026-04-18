import 'package:just_audio/just_audio.dart';

class AudioPlayerController {
  final AudioPlayer _audioPlayer = AudioPlayer();



  Future<void> loadAudio(String filePath) async {
    try {//todo : do we need try and catch here ?
      await _audioPlayer.setFilePath(filePath);
      await _audioPlayer.load();
      _audioPlayer.play();
    } catch (e) {
      throw "Error loading audio: $e";
    }
  }

  void play() {
    _audioPlayer.play();
  }

  void pause() {
    _audioPlayer.pause();
  }

  void stop() {
    _audioPlayer.stop();
  }

  void seek(int durationInMill) {
    _audioPlayer.seek(Duration(milliseconds: durationInMill));
  }

  void dispose() async {
    await _audioPlayer.stop();
    _audioPlayer.dispose();
  }
}
