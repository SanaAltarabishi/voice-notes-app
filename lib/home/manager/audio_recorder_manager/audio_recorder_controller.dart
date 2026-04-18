import 'dart:async';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:voice_note/home/manager/audio_recorder_manager/audio_recorder_file_helper.dart';
import 'package:voice_note/home/model/voice_note_model.dart';

//المسؤولية: التحكم الكامل في عملية التسجيل
//(الصلاحيات، البدء، الإيقاف، المؤقت، الـ Streams).

class AudioRecorderController {
  final AudioRecorderFileHelper audioRecorderFileHelper;

  AudioRecorderController({required this.audioRecorderFileHelper});

  //varibles :
  final AudioRecorder _audioRecorder = AudioRecorder();
  Timer? _timer;
  int _recordDuration = 0;

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordDuration++;
      recordDurationInput.add(_recordDuration);
    });
  }

  // void _resetTimer() {
  //   _timer?.cancel();
  //   _recordDuration = 0;
  //   recordDurationInput.add(_recordDuration);
  // }

  //controlllers:
  final StreamController<int> _recordDurationController =
      StreamController<int>.broadcast()..add(0);

  //sink:
  Sink<int> get recordDurationInput => _recordDurationController.sink;

  //streams :
  Stream<int> get recordDurationStream => _recordDurationController.stream;

  Stream<double> get amplitudeStream => _audioRecorder
      .onAmplitudeChanged(const Duration(milliseconds: 160))
      .map((amp) => amp.current);

  Stream<RecordState> get recordStateStream => _audioRecorder.onStateChanged();
  //___________________________________________________

  Future<void> startRecording() async {
    //1. Check and request permissions:
    final isMicPermissionGranted = await _checkMicPermission();

    if (!isMicPermissionGranted) {
      //todo : show error message to user
      return; //to stop execution if permission is not granted
    }

    try {
      final filePath = path.join(
        (await audioRecorderFileHelper.getRecoardsDirectory).path,
        "${DateTime.now().millisecondsSinceEpoch}.m4a",
      );

      await _audioRecorder.start(const RecordConfig(), path: filePath);
      _startTimer();
    } catch (e) {
      //todo : handle error
    }
  }

  //___________________________________________________

  void stop(Function(VoiceNoteModel voiceNoteModel) onStop) async {
    final recordPath = await _audioRecorder.stop();

    if (recordPath != null) {
      onStop(
        VoiceNoteModel(
          name: path.basename(recordPath),
          createAt: DateTime.now().subtract(Duration(seconds: _recordDuration)),
          path: recordPath,
        ),
      );
      //todo : save the file path to database or do something with it
    } else {
      //todo : handle error
    }
  }

  //___________________________________________________
  Future<void> delete(String filePath) async {
    await pause();
    try {
      await audioRecorderFileHelper.deleteRecord(filePath);
    } catch (e) {
      //todo : handle error
    }
  }

  //___________________________________________________
  Future<void> pause() async {
    _timer?.cancel();
    await _audioRecorder.pause();
  }

  //___________________________________________________
  void resume() {
    _startTimer();
    _audioRecorder.resume();
  }

  //___________________________________________________
  Future<bool> _checkMicPermission() async {
    final micPermission = Permission.microphone;
    if (await micPermission.isGranted) {
      return true;
    } else {
      final permissionStatus = await micPermission.request();
      if (permissionStatus.isGranted || permissionStatus.isLimited) {
        return true;
      }
      return false;
    }
  }

  //___________________________________________________
  void dispose() {
    _recordDurationController.close();
    _timer?.cancel();
    _timer = null;
    _audioRecorder.dispose();
  }
}
