import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import '../models/student_file.dart';
import 'package:cross_file/cross_file.dart';

class FileService {
  /// Opens a file picker dialog for the user to select a zip file.
  static Future<String?> pickZipFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );

    if (result != null && result.files.single.path != null) {
      return result.files.single.path;
    }
    return null;
  }

  /// Extracts the zip file at [zipPath] in memory and returns a list of [StudentFile].
  static Future<List<StudentFile>> extractDartFilesFromZip(String zipPath) async {
    final bytes = await File(zipPath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    
    List<StudentFile> dartFiles = [];

    for (final file in archive) {
      if (file.isFile) {
        final filename = file.name;
        // Filter: We only want .dart files, ignoring hidden files, build, and .flutter folders
        if (filename.endsWith('.dart') && 
            !filename.contains('/.') && 
            !filename.contains('\\.') &&
            !filename.contains('build/') &&
            !filename.contains('build\\')) {
          
          final content = String.fromCharCodes(file.content as List<int>);
          dartFiles.add(StudentFile(
            filename: filename.split('/').last,
            path: filename,
            content: content,
          ));
        }
      }
    }

    return dartFiles;
  }
}
