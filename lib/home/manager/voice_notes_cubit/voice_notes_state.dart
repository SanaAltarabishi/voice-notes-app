part of 'voice_notes_cubit.dart';

sealed class VoiceNotesState extends Equatable {
  const VoiceNotesState();

  @override
  List<Object> get props => [];
}

final class VoiceNotesInitial extends VoiceNotesState {}

final class VoiceNotesLoading extends VoiceNotesState {}

final class VoiceNotesFetched extends VoiceNotesState {
  final List<VoiceNoteModel> voiceNotes;

  const VoiceNotesFetched(this.voiceNotes);

  @override
  List<Object> get props => [voiceNotes];
}

final class VoiceNotesError extends VoiceNotesState {
  final String message;

  const VoiceNotesError(this.message);

  @override
  List<Object> get props => [message];
}

final class VoiceNoteDeleted extends VoiceNotesState {
 final VoiceNoteModel voiceNote;

  const VoiceNoteDeleted(this.voiceNote);

  @override
  List<Object> get props => [voiceNote];
}

final class VoiceNoteAdded extends VoiceNotesState {
  final VoiceNoteModel voiceNote;

  const VoiceNoteAdded(this.voiceNote);

  @override
  List<Object> get props => [voiceNote];
}
