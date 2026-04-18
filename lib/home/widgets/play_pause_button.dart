import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:voice_note/core/utils/constant/app_colors.dart';

class PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final Function()? onPressed;

  const PlayPauseButton({super.key, required this.isPlaying, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      //why we have material  ?
      //to make the shadow appears when tapping
      shape: const CircleBorder(),
      color: AppColors.primary,
      clipBehavior: Clip.hardEdge,//to the ontap only inside the circle not outside
      child: InkWell(
        onTap: onPressed,
        child: Container(
          width: 54,
          height: 54,
          padding: EdgeInsets.only(left: isPlaying ? 0 : 4),
          child: Icon(
            isPlaying ? FeatherIcons.pause : FeatherIcons.play,
            color: AppColors.background,
          ),
        ),
      ),
    );
  }
}
