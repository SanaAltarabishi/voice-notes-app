import 'package:flutter/material.dart';
import 'package:voice_note/core/utils/constant/app_colors.dart';

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  bool showCloseButton = false,
}) async {
  return await showModalBottomSheet<T?>(
    context: context,
    backgroundColor: AppColors.blue800,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(35),
        topRight: Radius.circular(35),
      ),
    ),
    builder: (context) {
      return PopScope(
        canPop: false,

        child: Padding(
          padding: const EdgeInsetsGeometry.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCloseButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    //or gesture
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: AppColors.white),
                  ),
                ),
              builder(context),
            ],
          ),
        ),
      );
    },
    //  isScrollControlled: true,
  );
}
