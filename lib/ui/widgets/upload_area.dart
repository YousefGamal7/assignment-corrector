import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desktop_drop/desktop_drop.dart';
import '../../providers/app_state_provider.dart';
import '../../services/file_service.dart';

class UploadArea extends ConsumerStatefulWidget {
  const UploadArea({super.key});

  @override
  ConsumerState<UploadArea> createState() => _UploadAreaState();
}

class _UploadAreaState extends ConsumerState<UploadArea> {
  bool _isDragging = false;

  Future<void> _handleUpload() async {
    final path = await FileService.pickZipFile();
    if (path != null) {
      ref.read(appStateControllerProvider).loadZipFile(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropTarget(
      onDragEntered: (details) => setState(() => _isDragging = true),
      onDragExited: (details) => setState(() => _isDragging = false),
      onDragDone: (details) {
        setState(() => _isDragging = false);
        if (details.files.isNotEmpty) {
          final file = details.files.first;
          if (file.path.endsWith('.zip')) {
            ref.read(appStateControllerProvider).loadZipFile(file.path);
          } else {
            ref.read(errorProvider.notifier).state = 'Please drop a .zip file.';
          }
        }
      },
      child: Container(
        height: 120,
        width: double.infinity,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isDragging 
              ? Theme.of(context).colorScheme.primaryContainer 
              : Theme.of(context).colorScheme.surfaceContainer,
          border: Border.all(
            color: _isDragging 
                ? Theme.of(context).colorScheme.primary 
                : Theme.of(context).dividerColor,
            width: 2,
            style: BorderStyle.solid, // Flutter doesn't natively support dashed borders without a package, so we use solid.
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: _handleUpload,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_zip,
                size: 40,
                color: _isDragging 
                    ? Theme.of(context).colorScheme.primary 
                    : Theme.of(context).iconTheme.color,
              ),
              const SizedBox(height: 8),
              const Text('Drag .zip here', style: TextStyle(fontWeight: FontWeight.bold)),
              const Text('or click to browse', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
