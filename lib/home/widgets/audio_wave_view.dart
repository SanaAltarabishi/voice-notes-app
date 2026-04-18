import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voice_note/home/manager/audio_recorder_manager/audio_recorder_controller.dart';
import '../../core/utils/constant/app_colors.dart';

class AudioWaveView extends StatefulWidget {
  const AudioWaveView({super.key});

  @override
  State<AudioWaveView> createState() => _AudioWaveViewState();
}

class _AudioWaveViewState extends State<AudioWaveView> {
  final ScrollController _scrollController = ScrollController();
  List<double> amplitudes = [];
  late StreamSubscription<double> amplitudeSubscription;

  double waveMaxHeight = 50.0;
  final double minimumApl = -67.0;
  @override
  void initState() {
    // TODO: implement initState
    amplitudeSubscription = context
        .read<AudioRecorderController>()
        .amplitudeStream
        .listen((amp) {
          setState(() {
            amplitudes.add(amp);
          });

          if (_scrollController.positions.isNotEmpty) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 175),
              curve: Curves.linear,
            );
          }
        });
    super.initState();
  }

  //___________________________________
  @override
  void dispose() {
    amplitudeSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: waveMaxHeight,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: amplitudes.length,
        scrollDirection: Axis.horizontal,
        itemExtent: 6,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          double amplitude = amplitudes[index].clamp(minimumApl, 0);
          double amplPercentage = 1 - (amplitude / minimumApl).abs();
          double waveHeight = amplPercentage * waveMaxHeight;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),

            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: waveHeight),
                curve: Curves.decelerate,
                duration: const Duration(milliseconds: 100),
                builder: (context, value, child) {
                  return SizedBox(height: value, width: 8, child: child);
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

//todo : this widget need to be better !!
/**
 amplitude from the package between 0 and -70 , so 0 is the max and -70 is the min (no voice here )
and we put the height as 40 , so how the get the percentage of the height to show in the wave view :
p = 1- |amplitude / min |
waveHeight = p * maxHeight

 */


//? permissions of the mic :
/**
android > app > src > main > AndroidManifest.xml
   <uses-permission android:name="android.permission.RECORD_AUDIO"/>
ios :> runner > info.plist:
  <key>NSMicrophoneUsageDescription</key>
	<string>We need to access your microphone to record audio.</string>


  >>this String where appears ? //todo : search about it
 ?? what is pods file ??


 */