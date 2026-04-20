import 'package:flutter/material.dart';
import 'package:voice_note/core/utils/constant/app_text_styes.dart';
import 'package:voice_note/home/widgets/play_pause_button.dart';
import '../../core/utils/constant/app_colors.dart';
import '../manager/audio_player_controller/audio_player_controller.dart';

class AudioPlayerView extends StatefulWidget {
  final String path;
  const AudioPlayerView({super.key, required this.path});

  @override
  State<AudioPlayerView> createState() => _AudioPlayerViewState();
}

class _AudioPlayerViewState extends State<AudioPlayerView> {
  final AudioPlayerController _audioPlayerController = AudioPlayerController();
  late final Future loadAudio;
  double? sliderTempValue;

  @override
  void initState() {
    loadAudio = _audioPlayerController.loadAudio(
      widget.path,
    ); //to avoid calling loadAudio in build method and cause multiple call to it
    super.initState();
  }

  @override
  void dispose() {
    _audioPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future:
          loadAudio, //_audioPlayerController.loadAudio( widget.path,); if we do it like this it will call loadAudio every time build method is called which is not what we want
      builder: (context, snapshot) {
        final audioDuration = _audioPlayerController.duration.toDouble();
        return StreamBuilder(
          stream: _audioPlayerController.progressStream,
          builder: (context, asyncSnapshot) {
            double progress = (asyncSnapshot.data ?? 0).toDouble();
            return Column(
              children: [
                Slider(
                  min: 0,
                  activeColor: AppColors.primary,
                  max: audioDuration,
                  value:
                      sliderTempValue ??
                      progress.clamp(
                        0,
                        audioDuration,
                      ), // Ensure progress does not exceed duration
                  onChanged: (value) {
                    setState(() {
                      sliderTempValue = value;
                    });
                    //  _audioPlayerController.seek(value.toInt());
                  },
                  onChangeEnd: (value) {
                    _audioPlayerController.seek(value.toInt());
                    sliderTempValue = null;
                    _audioPlayerController.play();
                  },
                  onChangeStart: (value) {
                    _audioPlayerController.pause();
                  },
                ),
                Text(
                  _formatToDateTime(progress.toInt()),
                  style: AppTextStyles.medium(
                    fontSize: 14,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(height: 12),
                StreamBuilder(
                  stream: _audioPlayerController.playStatusStream,
                  builder: (context, asyncSnapshot) {
                    final bool isPlaying = asyncSnapshot.data ?? false;
                    return PlayPauseButton(
                      isPlaying: isPlaying,
                      onPressed: () {
                        // Handle play/pause button press:
                        if (isPlaying) {
                          _audioPlayerController.pause();
                        } else {
                          _audioPlayerController.play();
                        }
                      },
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatToDateTime(int durationInMillis) {
    // final duration = Duration(milliseconds: durationInMillis);
    // String twoDigits(int n) => n.toString().padLeft(2, '0');
    // final minutes = twoDigits(duration.inMinutes.remainder(60));
    // final seconds = twoDigits(duration.inSeconds.remainder(60));
    // return '$minutes:$seconds';

    final int minutes = durationInMillis ~/ Duration.millisecondsPerMinute;
    final int seconds =
        (durationInMillis % Duration.millisecondsPerMinute) ~/
        Duration.millisecondsPerSecond;
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}
