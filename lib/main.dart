import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voice_note/home/manager/audio_recorder_manager/audio_recorder_file_helper.dart';
import 'package:voice_note/home/manager/voice_notes_cubit/voice_notes_cubit.dart';
import 'home/pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MultiBlocProvider(
        providers: [
          RepositoryProvider(create: (_) => AudioRecorderFileHelper()),
          BlocProvider(
            create: (context) =>
                VoiceNotesCubit(context.read<AudioRecorderFileHelper>()),
          ),
        ],
        child: const HomePage(),
      ),
    );
  }
}
