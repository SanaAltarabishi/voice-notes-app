import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';
import 'package:voice_note/core/utils/constant/app_colors.dart';
import 'package:voice_note/core/utils/constant/app_text_styes.dart';
import 'package:voice_note/home/manager/audio_recorder_manager/audio_recorder_controller.dart';
import 'package:voice_note/home/widgets/play_pause_button.dart';
import '../manager/audio_recorder_manager/audio_recorder_file_helper.dart';
import 'audio_wave_view.dart';

class AudioRecorderView extends StatelessWidget {
  const AudioRecorderView({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AudioRecorderController>(
      //todo : check this
      create: (context) => AudioRecorderController(
        audioRecorderFileHelper: AudioRecorderFileHelper(),
      ),
      child: _AudioRecorderViewBody(),
    );
  }
}

//_____________________________________________________________
class _AudioRecorderViewBody extends StatefulWidget {
  const _AudioRecorderViewBody();

  @override
  State<_AudioRecorderViewBody> createState() => __AudioRecorderViewBodyState();
}

class __AudioRecorderViewBodyState extends State<_AudioRecorderViewBody> {
  late final AudioRecorderController _audioRecorderController;

  @override
  void initState() {
    super.initState();
    _audioRecorderController = context.read<AudioRecorderController>();

    _audioRecorderController.startRecording();
  }

  // @override
  // void deactivete() {
  //   context.read<AudioRecorderController>().dispose();
  //   super.deactivate();
  // }

  @override
  void dispose() {
    _audioRecorderController.dispose();
    //context.read<AudioRecorderController>() .dispose(); //this will gives error , because the context so we can use the deactivate method to dispose the controller when the widget is removed from the widget tree
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const AudioWaveView(),
          const SizedBox(height: 18),
          const _TimerText(),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              GestureDetector(
                onTap: () {
                  context.read<AudioRecorderController>().stop((
                    voiceNoteModel,
                  ) {
                    Navigator.pop(context, voiceNoteModel);
                  });
                },
                child: Text(
                  "Save note",
                  style: AppTextStyles.medium(
                    color: AppColors.background,
                    fontSize: 18,
                  ),
                ),
              ),

              StreamBuilder(
                stream: _audioRecorderController.recordStateStream,
                builder: (context, snapshot) {
                  return PlayPauseButton(
                    isPlaying: snapshot.data == RecordState.record,
                    onPressed: () {
                      if (snapshot.data == RecordState.pause) {
                        _audioRecorderController.resume();
                      } else {
                        _audioRecorderController.pause();
                      }
                    },
                  );
                },
              ),
              GestureDetector(
                onTap: () {
                  //todo: delete
                  context.read<AudioRecorderController>().stop((
                    voiceNoteModel,
                  ) {
                    context
                        .read<AudioRecorderController>()
                        .delete(voiceNoteModel.path)
                        .then((value) {
                          Navigator.pop(context);
                        });
                  });
                },
                child: Text(
                  "Dismiss",
                  style: AppTextStyles.medium(
                    color: AppColors.background,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//_____________________________________________________________
class _TimerText extends StatelessWidget {
  const _TimerText();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(16),
      child: StreamBuilder(
        initialData: 0,
        stream: context.read<AudioRecorderController>().recordDurationStream,
        builder: (context, snapshot) {
          final durationInSec = snapshot.data ?? 0;
          final int minutes = durationInSec ~/ 60;
          final int seconds = durationInSec % 60;
          return Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: AppTextStyles.medium(color: AppColors.background),
          );
        },
      ),
    );
  }
}
