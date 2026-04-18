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
      future: loadAudio,
      builder: (context, snapshot) {
        return Column(
          children: [
            Slider(
              value: 0.5,
              onChanged: (value) {
                // Handle slider value change
              },
            ),
            Text(
              '',
              style: AppTextStyles.medium(fontSize: 14, color: AppColors.white),
            ),
            SizedBox(height: 12),
            PlayPauseButton(
              isPlaying: false,
              onPressed: () {
                // Handle play/pause button press
              },
            ),
          ],
        );
      },
    );
  }
}
