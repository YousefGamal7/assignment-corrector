import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student_file.dart';
import '../models/analysis_result.dart';
import '../models/final_report.dart';
import '../services/ai_service.dart';
import '../services/file_service.dart';

// API Key State
final apiKeyProvider = StateProvider<String>((ref) => '');

// Extracted Files State
final studentFilesProvider = StateProvider<List<StudentFile>>((ref) => []);

// Selected File State
final selectedFileProvider = StateProvider<StudentFile?>((ref) => null);

// Loading State for Single Analysis
final isAnalyzingProvider = StateProvider<bool>((ref) => false);

// Analysis Results State (for single file view backwards compatibility or just use map)
final analysisResultProvider = StateProvider<AnalysisResult?>((ref) => null);

// Map of all analysis results
final fileResultsProvider = StateProvider<Map<String, AnalysisResult>>((ref) => {});

// Set of files currently being analyzed (for individual loaders if needed)
final analyzingFilesProvider = StateProvider<Set<String>>((ref) => {});

// Progress for Analyze All
final isAnalyzingAllProvider = StateProvider<bool>((ref) => false);
final analyzingProgressProvider = StateProvider<int>((ref) => 0);

// Final Report State
final finalReportProvider = StateProvider<FinalReport?>((ref) => null);
final isGeneratingReportProvider = StateProvider<bool>((ref) => false);

// Error State
final errorProvider = StateProvider<String?>((ref) => null);

class AppStateController {
  final Ref ref;

  AppStateController(this.ref);

  Future<void> loadZipFile(String path) async {
    try {
      ref.read(errorProvider.notifier).state = null;
      ref.read(studentFilesProvider.notifier).state = [];
      ref.read(selectedFileProvider.notifier).state = null;
      ref.read(analysisResultProvider.notifier).state = null;
      ref.read(fileResultsProvider.notifier).state = {};
      ref.read(finalReportProvider.notifier).state = null;
      ref.read(analyzingFilesProvider.notifier).state = {};

      final files = await FileService.extractDartFilesFromZip(path);
      ref.read(studentFilesProvider.notifier).state = files;
      if (files.isNotEmpty) {
        ref.read(selectedFileProvider.notifier).state = files.first;
      } else {
        ref.read(errorProvider.notifier).state = 'No valid .dart files found in the ZIP.';
      }
    } catch (e) {
      ref.read(errorProvider.notifier).state = 'Failed to load ZIP: $e';
    }
  }

  void selectFile(StudentFile file) {
    ref.read(selectedFileProvider.notifier).state = file;
    // Set the legacy provider to the currently selected file's result if it exists
    final results = ref.read(fileResultsProvider);
    ref.read(analysisResultProvider.notifier).state = results[file.path];
    ref.read(errorProvider.notifier).state = null;
  }

  Future<void> analyzeCurrentFile() async {
    final apiKey = ref.read(apiKeyProvider);
    final selectedFile = ref.read(selectedFileProvider);

    if (apiKey.isEmpty) {
      ref.read(errorProvider.notifier).state = 'Please enter a Gemini API Key.';
      return;
    }

    if (selectedFile == null) {
      ref.read(errorProvider.notifier).state = 'No file selected to analyze.';
      return;
    }

    try {
      ref.read(isAnalyzingProvider.notifier).state = true;
      ref.read(errorProvider.notifier).state = null;
      
      final analyzing = ref.read(analyzingFilesProvider);
      ref.read(analyzingFilesProvider.notifier).state = {...analyzing, selectedFile.path};
      
      final result = await AiService.analyzeCode(apiKey, selectedFile.content);
      
      ref.read(analysisResultProvider.notifier).state = result;
      
      final currentResults = ref.read(fileResultsProvider);
      ref.read(fileResultsProvider.notifier).state = {
        ...currentResults,
        selectedFile.path: result,
      };

    } catch (e) {
      ref.read(errorProvider.notifier).state = 'Analysis failed: $e';
    } finally {
      ref.read(isAnalyzingProvider.notifier).state = false;
      final analyzing = ref.read(analyzingFilesProvider);
      ref.read(analyzingFilesProvider.notifier).state = analyzing.where((path) => path != selectedFile.path).toSet();
    }
  }

  Future<void> analyzeAllFiles() async {
    final apiKey = ref.read(apiKeyProvider);
    final files = ref.read(studentFilesProvider);

    if (apiKey.isEmpty) {
      ref.read(errorProvider.notifier).state = 'Please enter a Gemini API Key.';
      return;
    }

    if (files.isEmpty) {
      ref.read(errorProvider.notifier).state = 'No files to analyze.';
      return;
    }

    ref.read(isAnalyzingAllProvider.notifier).state = true;
    ref.read(analyzingProgressProvider.notifier).state = 0;
    ref.read(errorProvider.notifier).state = null;

    int progress = 0;
    for (final file in files) {
      final analyzing = ref.read(analyzingFilesProvider);
      ref.read(analyzingFilesProvider.notifier).state = {...analyzing, file.path};

      try {
        final result = await AiService.analyzeCode(apiKey, file.content);
        
        final currentResults = ref.read(fileResultsProvider);
        ref.read(fileResultsProvider.notifier).state = {
          ...currentResults,
          file.path: result,
        };

        // Update selected file result if it's currently selected
        final selected = ref.read(selectedFileProvider);
        if (selected?.path == file.path) {
          ref.read(analysisResultProvider.notifier).state = result;
        }
      } catch (e) {
        ref.read(errorProvider.notifier).state = 'Failed on ${file.filename}: $e';
      } finally {
        final analyzingAfter = ref.read(analyzingFilesProvider);
        ref.read(analyzingFilesProvider.notifier).state = analyzingAfter.where((path) => path != file.path).toSet();
      }

      progress++;
      ref.read(analyzingProgressProvider.notifier).state = progress;

      // Small delay to respect rate limits
      await Future.delayed(const Duration(seconds: 2));
    }

    ref.read(isAnalyzingAllProvider.notifier).state = false;
  }

  Future<void> generateFinalReport() async {
    final apiKey = ref.read(apiKeyProvider);
    final results = ref.read(fileResultsProvider);

    if (apiKey.isEmpty) {
      ref.read(errorProvider.notifier).state = 'Please enter a Gemini API Key.';
      return;
    }

    if (results.isEmpty) {
      ref.read(errorProvider.notifier).state = 'No analysis results to evaluate.';
      return;
    }

    try {
      ref.read(isGeneratingReportProvider.notifier).state = true;
      ref.read(errorProvider.notifier).state = null;

      final report = await AiService.generateFinalReport(apiKey, results);
      ref.read(finalReportProvider.notifier).state = report;
    } catch (e) {
      ref.read(errorProvider.notifier).state = 'Failed to generate final report: $e';
    } finally {
      ref.read(isGeneratingReportProvider.notifier).state = false;
    }
  }
}

final appStateControllerProvider = Provider((ref) => AppStateController(ref));
