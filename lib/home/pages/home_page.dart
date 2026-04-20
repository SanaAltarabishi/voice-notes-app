import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:local_auth/local_auth.dart';
import 'package:voice_note/core/utils/app_bottom_sheet.dart';
import 'package:voice_note/core/utils/constant/app_colors.dart';
import 'package:voice_note/core/utils/constant/app_text_styes.dart';
import 'package:voice_note/home/manager/voice_notes_cubit/voice_notes_cubit.dart';
import 'package:voice_note/home/model/voice_note_model.dart';
import 'package:voice_note/home/pages/lock_page.dart';
import 'package:voice_note/home/widgets/audio_recorder_view.dart';
import '../widgets/voice_note_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PagingController<int, VoiceNoteModel> _pagingController;

  @override
  void initState() {
    super.initState();

    _pagingController = PagingController<int, VoiceNoteModel>(
      value: PagingState(hasNextPage: true),
      getNextPageKey: (state) {
        if (state.keys == null || state.keys!.isEmpty) return 1;
        final lastPage = state.pages?.last ?? [];
        if (lastPage.isEmpty ||
            lastPage.length < context.read<VoiceNotesCubit>().fetchLimit) {
          return null;
        }
        return (state.keys?.last ?? 1) + 1;
      },
      fetchPage: (pageKey) async {
        try {
          print('here we go');
          final result = await context.read<VoiceNotesCubit>().getAllRecordFile(
            pageKey,
          );
          print('✅ fetched ${result.length} items for page $pageKey');
          return result;
        } catch (e) {
          print('❌ fetchPage error: $e');
          rethrow;
        }
      },
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Voice Notes",
          style: AppTextStyles.bold(fontSize: 24, color: AppColors.black900),
        ),
        actions: [
          IconButton(
            onPressed: () {
              goToLockScreen();
            },
            icon: Icon(Icons.lock),
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(vertical: 10),
          child: BlocListener<VoiceNotesCubit, VoiceNotesState>(
            listener: (context, state) {
              print(state);

              ///  error من cubit (اختياري)
              if (state is VoiceNotesError) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }

              /// 🗑️ بعد الحذف → refresh
              if (state is VoiceNoteDeleted) {
                _pagingController.refresh();
              }

              /// ➕ بعد الإضافة → refresh
              if (state is VoiceNoteAdded) {
                _pagingController.refresh();
              }
            },

            child: RefreshIndicator(
              //todo : not necessary
              onRefresh: () async {
                _pagingController.refresh();
              },

              child: PagingListener<int, VoiceNoteModel>(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView<int, VoiceNoteModel>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: //we have 6 cases :
                    PagedChildBuilderDelegate<VoiceNoteModel>(
                      /// 🧱 عرض العنصر
                      itemBuilder: (context, item, index) {
                        return VoiceNoteCard(voiceNoteInfo: item);
                      },

                      /// ⏳ تحميل أول مرة
                      firstPageProgressIndicatorBuilder: (_) =>
                          const Center(child: CircularProgressIndicator()),

                      /// ⏳ تحميل صفحات جديدة
                      newPageProgressIndicatorBuilder: (_) => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),

                      /// 📭 لا يوجد بيانات
                      noItemsFoundIndicatorBuilder: (_) =>
                          const Center(child: Text("No Voice Notes")),

                      /// ❌ Error أول صفحة
                      firstPageErrorIndicatorBuilder: (_) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("Something went wrong 😢"),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: fetchNextPage, // 🔥 retry
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        );
                      },

                      /// ❌ Error في الصفحات التالية
                      newPageErrorIndicatorBuilder: (_) {
                        return Center(
                          child: ElevatedButton(
                            onPressed: fetchNextPage, // 🔥 retry
                            child: const Text("Retry"),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        onPressed: () async {
          final VoiceNoteModel? voiceNoteModel = await showAppBottomSheet(
            context,
            showCloseButton: false,
            builder: (p0) {
              return const AudioRecorderView();
            },
          );
          if (voiceNoteModel != null && context.mounted) {
            print(voiceNoteModel.name);
            print(voiceNoteModel.path);
            print(voiceNoteModel.createAt);
            //todo : add to list
            context.read<VoiceNotesCubit>().addToVoiceNote(voiceNoteModel);
          }
        },
        child: Icon(Icons.add, color: AppColors.background, size: 30),
      ),
    );
  }

  Future<void> goToLockScreen() async {
    final auth = LocalAuthentication();

    final canAuthenticate =
        await auth.canCheckBiometrics || await auth.isDeviceSupported();

    if (!canAuthenticate) {
      Fluttertoast.showToast(msg: "The device does not support protection.");
      return;
    }

    try {
      final didAuthenticate = await auth.authenticate(
        localizedReason:
            "Verify your identity to access your locked voice notes.",
        biometricOnly: false,
      );

      if (didAuthenticate && context.mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => LockPage()));
      } else {
        Fluttertoast.showToast(msg: "Failed to verify identity.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }
}
