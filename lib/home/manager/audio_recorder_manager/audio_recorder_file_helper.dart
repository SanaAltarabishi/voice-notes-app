import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as Path;
import 'package:voice_note/home/model/voice_note_model.dart';

// إدارة ملفات التسجيل (إنشاء مجلدات، حفظ، حذف)
class AudioRecorderFileHelper {
  final String _recordDirectoryName = 'audio_records';
  String? _appDirectoryPath;
  final int fetchlimit = 15;

  //___________________________

  Future<String> get _getAppDirPath async {
    _appDirectoryPath ??= (await getApplicationCacheDirectory()).path;
    return _appDirectoryPath!;
  }

  //___________________________
  Future<Directory> get getRecoardsDirectory async {
    Directory recordDir = Directory(
      Path.join((await _getAppDirPath), _recordDirectoryName),
    );

    if (!await recordDir.exists()) {
      await recordDir.create(recursive: true);
    }
    return recordDir;
  }

  //___________________________
  Future<void> deleteRecord(String filePath) async {
    final File file = File(filePath);

    try {
      await file.delete();
    } catch (e) {
      throw "file deletion failed: $e";
    }
  }

  //_______________________________________
  Future<List<VoiceNoteModel>> fetchVoiceNotes(int pageKey) async {
    //pageKey =1 > first 15 pages
    //pageKey=2 > second 15 pages
    int skipItems = (pageKey - 1).clamp(0, pageKey) * fetchlimit;
    // int takeItems = (pageKey * fetchlimit).clamp(
    //   fetchlimit,
    //   pageKey * fetchlimit,
    // );
    print('📄 pageKey=$pageKey | skip=$skipItems | take=$fetchlimit');
    List<VoiceNoteModel> voiceNotes = [];
    var files = await (await getRecoardsDirectory)
        .list()
        .skip(skipItems)
        .take(fetchlimit)
        .toList();
    print('📁 found ${files.length} files');
    //.list() :it return stream so we can controll it
    //.listSync(); //this gets all files
    for (var file in files) {
      voiceNotes.add(
        VoiceNoteModel(
          name: Path.basename(file.path),
          createAt: file.statSync().modified,
          path: file.path,
        ),
      );
    }
    //sort form newest to the oldest : b bigger to a smaller if we need it from smaller to bigger we make it a compare to b
    voiceNotes.sort((a, b) => b.createAt.compareTo(a.createAt));
    return voiceNotes;
  }
}
