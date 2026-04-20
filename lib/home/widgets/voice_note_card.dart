import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:voice_note/core/utils/constant/app_colors.dart';
import 'package:voice_note/home/manager/voice_notes_cubit/voice_notes_cubit.dart';
import 'package:voice_note/home/model/voice_note_model.dart';
import 'package:voice_note/home/widgets/audio_player_view.dart';
import '../../core/utils/app_bottom_sheet.dart';
import '../../core/utils/constant/app_text_styes.dart';
import 'play_pause_button.dart';

class VoiceNoteCard extends StatelessWidget {
  final VoiceNoteModel voiceNoteInfo;
  const VoiceNoteCard({super.key, required this.voiceNoteInfo});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showAppBottomSheet(
          context,
          showCloseButton: true,
          builder: (p0) {
            return  AudioPlayerView(path: voiceNoteInfo.path);
          },
        );
      },
      onLongPressStart: (details) {
        final offset = details.globalPosition;
        showMenu(
          context: context,
          position:
              //  RelativeRect.fromLTRB(
              //   offset.dx,
              //   offset.dy,
              //   MediaQuery.sizeOf(context).width - offset.dx,
              //   MediaQuery.sizeOf(context).height - offset.dy,
              // ),
              RelativeRect.fromSize(
                Rect.fromLTWH(offset.dx, offset.dy, 0, 0),
                MediaQuery.sizeOf(context),
              ),
          items: [
            PopupMenuItem(
              onTap: () {
                context.read<VoiceNotesCubit>().deleteRecordFile(voiceNoteInfo);
              },
              child: Text('Delete', style: AppTextStyles.medium()),
            ),
          ],
        );
      },
      child: Container(
        margin: EdgeInsets.only(left: 20, right: 20, bottom: 20),
        padding: EdgeInsets.all(18),
        // height: 200,
        decoration: ShapeDecoration(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(width: 1),
          ),
        ),
        child: Row(
          children: [
            Flexible(
              child: Column(
                children: [
                  Text(
                    voiceNoteInfo.name,
                    style: AppTextStyles.bold(
                      color: AppColors.black900,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    _formatDate(voiceNoteInfo.createAt),
                    style: AppTextStyles.regular(
                      color: AppColors.gray,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            PlayPauseButton(
              isPlaying: false,
              onPressed: null,
            ), //what the differnet between null and (){}
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('HH:mm . dd MMM yyyy').format(dateTime);
  }
}
//when there is tow tap above each other it will take the last one so the child one