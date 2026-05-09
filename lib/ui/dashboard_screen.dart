import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_provider.dart';
import 'widgets/upload_area.dart';
import 'widgets/results_panel.dart';
import 'widgets/final_report_dialog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(studentFilesProvider);
    final selectedFile = ref.watch(selectedFileProvider);
    final error = ref.watch(errorProvider);
    final isAnalyzing = ref.watch(isAnalyzingProvider);
    final isAnalyzingAll = ref.watch(isAnalyzingAllProvider);
    final analyzingProgress = ref.watch(analyzingProgressProvider);
    final analyzingFiles = ref.watch(analyzingFilesProvider);
    final fileResults = ref.watch(fileResultsProvider);
    final isGeneratingReport = ref.watch(isGeneratingReportProvider);
    final finalReport = ref.watch(finalReportProvider);

    // Show dialog automatically when finalReport is available and we just generated it
    ref.listen(finalReportProvider, (previous, next) {
      if (next != null && previous == null) {
        FinalReportDialog.show(context, next);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dart Assignment Grader'),
        elevation: 2,
        actions: [
          if (finalReport != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ElevatedButton.icon(
                onPressed: () => FinalReportDialog.show(context, finalReport),
                icon: const Icon(Icons.assessment),
                label: const Text('View Final Report'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SizedBox(
              width: 300,
              child: TextField(
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: 'Enter Gemini API Key',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onChanged: (val) => ref.read(apiKeyProvider.notifier).state = val,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (error != null)
            Container(
              width: double.infinity,
              color: Colors.redAccent.withOpacity(0.2),
              padding: const EdgeInsets.all(8),
              child: Text(error, style: const TextStyle(color: Colors.red)),
            ),
          if (isAnalyzingAll)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.primaryContainer,
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text('Analyzing file $analyzingProgress of ${files.length}...', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: files.isEmpty ? 0 : analyzingProgress / files.length),
                ],
              ),
            ),
          Expanded(
            child: Row(
              children: [
                // Left Panel: Upload & File List
                Container(
                  width: 300,
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: Column(
                    children: [
                      const UploadArea(),
                      if (files.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ElevatedButton.icon(
                                onPressed: isAnalyzingAll ? null : () => ref.read(appStateControllerProvider).analyzeAllFiles(),
                                icon: const Icon(Icons.library_books),
                                label: const Text('Analyze All Files'),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: isGeneratingReport || fileResults.isEmpty ? null : () => ref.read(appStateControllerProvider).generateFinalReport(),
                                icon: isGeneratingReport ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.grade),
                                label: Text(isGeneratingReport ? 'Generating...' : 'Generate Final Report'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                                  foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: files.length,
                          itemBuilder: (context, index) {
                            final file = files[index];
                            final isSelected = file == selectedFile;
                            final isAnalyzingThis = analyzingFiles.contains(file.path);
                            final isAnalyzed = fileResults.containsKey(file.path);
                            
                            Widget trailingIcon = const SizedBox();
                            if (isAnalyzingThis) {
                              trailingIcon = const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2));
                            } else if (isAnalyzed) {
                              trailingIcon = const Icon(Icons.check_circle, color: Colors.green, size: 20);
                            } else {
                              trailingIcon = const Icon(Icons.schedule, color: Colors.grey, size: 20);
                            }

                            return ListTile(
                              title: Text(file.filename, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(file.path, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                              selected: isSelected,
                              selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
                              trailing: trailingIcon,
                              onTap: () {
                                ref.read(appStateControllerProvider).selectFile(file);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Middle Panel: Code Viewer
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      if (selectedFile != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(selectedFile.path, style: const TextStyle(fontWeight: FontWeight.bold)),
                              ElevatedButton.icon(
                                onPressed: isAnalyzing || isAnalyzingAll ? null : () {
                                  ref.read(appStateControllerProvider).analyzeCurrentFile();
                                },
                                icon: isAnalyzing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.analytics),
                                label: Text(isAnalyzing ? 'Analyzing...' : 'Analyze Single Code'),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: selectedFile == null
                            ? const Center(child: Text('Select a file to view code'))
                            : SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: SelectableText(
                                  selectedFile.content,
                                  style: const TextStyle(fontFamily: 'Consolas', fontSize: 14),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                
                // Right Panel: Results
                Container(
                  width: 350,
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: Theme.of(context).dividerColor)),
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  child: const ResultsPanel(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
