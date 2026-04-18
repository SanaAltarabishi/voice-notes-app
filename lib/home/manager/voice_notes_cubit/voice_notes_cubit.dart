import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voice_note/home/manager/audio_recorder_manager/audio_recorder_file_helper.dart';
import 'package:voice_note/home/model/voice_note_model.dart';

part 'voice_notes_state.dart';

class VoiceNotesCubit extends Cubit<VoiceNotesState> {
  final AudioRecorderFileHelper audioRecorderFileHelper;

  VoiceNotesCubit(this.audioRecorderFileHelper) : super(VoiceNotesInitial());

  int get fetchLimit => audioRecorderFileHelper.fetchlimit;
  // void getAllRecordFile(int pageKey) async {
  //   try {
  //     final vioceNotes = await audioRecorderFileHelper.fetchVoiceNotes(pageKey);
  //     emit(VoiceNotesFetched(vioceNotes));
  //   } catch (e) {
  //     emit(VoiceNotesError(e.toString()));
  //   }
  // }
  Future<List<VoiceNoteModel>> getAllRecordFile(int pageKey) async {
    try {
      final voiceNotes = await audioRecorderFileHelper.fetchVoiceNotes(pageKey);

      return voiceNotes;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  void deleteRecordFile(VoiceNoteModel voiceNoteModel) async {
    try {
      await audioRecorderFileHelper.deleteRecord(voiceNoteModel.path);
      emit(VoiceNoteDeleted(voiceNoteModel));
    } catch (e) {
      emit(VoiceNotesError(e.toString()));
    }
  }

  void addToVoiceNote(VoiceNoteModel voiceNoteModel) async {
    emit(VoiceNoteAdded(voiceNoteModel));
  }
}
