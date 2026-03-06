import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import '../services/llm_service.dart';

import '../theme/app_colors.dart';

class ModelPickerScreen extends StatefulWidget {
  final LlmService llmService;

  const ModelPickerScreen({super.key, required this.llmService});

  @override
  State<ModelPickerScreen> createState() => _ModelPickerScreenState();
}

class _ModelPickerScreenState extends State<ModelPickerScreen> {
  List<FileSystemEntity> _foundFiles = [];
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _scanForGgufFiles();
  }

  Future<void> _scanForGgufFiles() async {
    setState(() => _isScanning = true);
    final found = <FileSystemEntity>[];

    final searchRoots = await _getSearchRoots();
    for (final root in searchRoots) {
      try {
        await _scanDir(Directory(root), found);
      } catch (_) {}
    }

    setState(() {
      _foundFiles = found;
      _isScanning = false;
    });
  }

  Future<List<String>> _getSearchRoots() async {
    final roots = <String>[];
    try {
      if (Platform.isAndroid) {
        roots.addAll([
          '/storage/emulated/0/Download',
          '/storage/emulated/0/Documents',
          '/storage/emulated/0/Models',
          '/sdcard/Download',
          '/sdcard/Documents',
        ]);
      } else if (Platform.isIOS) {
        final docs = await getApplicationDocumentsDirectory();
        roots.add(docs.path);
      } else {
        // Desktop (Windows/Linux/macOS)
        final home = Platform.environment['USERPROFILE'] ??
            Platform.environment['HOME'] ?? '';
        if (home.isNotEmpty) {
          roots.add('$home/Downloads');
          roots.add('$home/Documents');
          roots.add('$home/Models');
        }
        final appDir = await getApplicationDocumentsDirectory();
        roots.add(appDir.path);
      }
    } catch (_) {}
    return roots;
  }

  Future<void> _scanDir(Directory dir, List<FileSystemEntity> found,
      {int depth = 0}) async {
    if (depth > 3) return; // avoid infinite recursion
    try {
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.gguf')) {
          found.add(entity);
        } else if (entity is Directory && depth < 3) {
          await _scanDir(entity, found, depth: depth + 1);
        }
      }
    } catch (_) {}
  }

  Future<void> _pickFromBrowser() async {
    final path = await widget.llmService.pickGgufFile();
    if (path != null && mounted) {
      await _loadAndPop(path);
    }
  }

  Future<void> _loadAndPop(String path) async {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LoadingDialog(llmService: widget.llmService),
    );
    final ok = await widget.llmService.loadModel(path);
    if (mounted) {
      Navigator.of(context).pop(); // close loading dialog
      if (ok) Navigator.of(context).pop(true); // return to chat
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bgDeepNavy,
      appBar: AppBar(
        backgroundColor: context.colors.bgDeepNavy,
        title: Text('Select GGUF Model',
            style: GoogleFonts.spaceGrotesk(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w700,
            )),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: context.colors.textSecondary),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.colors.dividerColor),
        ),
      ),
      body: Column(
        children: [
          // RAM profile selector
          _ProfileSelector(
            current: widget.llmService.profile,
            onChanged: widget.llmService.setProfile,
          ),

          Divider(color: context.colors.dividerColor, height: 1),

          // Browse button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickFromBrowser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.accentBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.folder_open_rounded, size: 20),
                label: Text('Browse Storage for .gguf File',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ),
          ),

          // Auto-detected files
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text('Found on device',
                    style: GoogleFonts.spaceGrotesk(
                      color: context.colors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    )),
                const Spacer(),
                if (_isScanning)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.colors.accentBlueBright,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: _scanForGgufFiles,
                    child: Icon(Icons.refresh_rounded,
                        color: context.colors.textMuted, size: 18),
                  ),
              ],
            ),
          ),

          Expanded(
            child: _foundFiles.isEmpty && !_isScanning
                ? _buildEmptyFiles()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _foundFiles.length,
                    itemBuilder: (_, i) => _GgufFileTile(
                      file: _foundFiles[i] as File,
                      isCurrentModel:
                          widget.llmService.modelPath == _foundFiles[i].path,
                      onTap: () => _loadAndPop(_foundFiles[i].path),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFiles() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              color: context.colors.textMuted, size: 48),
          const SizedBox(height: 12),
          Text('No .gguf files found automatically',
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textMuted,
                fontSize: 14,
              )),
          const SizedBox(height: 6),
          Text('Use "Browse Storage" button above',
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textMuted.withValues(alpha: 0.6),
                fontSize: 12,
              )),
          const SizedBox(height: 20),
          Text('Recommended: Download a Q4_K_M model\nfrom Hugging Face',
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textMuted.withValues(alpha: 0.5),
                fontSize: 11,
              )),
        ],
      ),
    );
  }
}

class _GgufFileTile extends StatelessWidget {
  final File file;
  final bool isCurrentModel;
  final VoidCallback onTap;

  const _GgufFileTile({
    required this.file,
    required this.isCurrentModel,
    required this.onTap,
  });

  String get _fileName => file.path.split(Platform.pathSeparator).last;
  String get _filePath {
    final parts = file.path.split(Platform.pathSeparator);
    return parts.length > 2
        ? '…/${parts[parts.length - 2]}/$_fileName'
        : file.path;
  }

  String get _fileSize {
    try {
      final bytes = file.lengthSync();
      if (bytes > 1e9) return '${(bytes / 1e9).toStringAsFixed(1)} GB';
      if (bytes > 1e6) return '${(bytes / 1e6).toStringAsFixed(0)} MB';
      return '$bytes B';
    } catch (_) {
      return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrentModel
            ? context.colors.accentBlue.withValues(alpha: 0.12)
            : context.colors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentModel
              ? context.colors.accentBlue.withValues(alpha: 0.4)
              : context.colors.borderColor,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: context.colors.accentBlue.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.memory_rounded,
              color: context.colors.accentBlueBright, size: 22),
        ),
        title: Text(
          _fileName,
          style: GoogleFonts.spaceGrotesk(
            color: context.colors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$_fileSize · $_filePath',
          style: GoogleFonts.spaceGrotesk(
            color: context.colors.textMuted,
            fontSize: 11.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: isCurrentModel
            ? Icon(Icons.check_circle_rounded,
                color: context.colors.accentBlueBright, size: 20)
            : Icon(Icons.chevron_right_rounded,
                color: context.colors.textMuted, size: 20),
        onTap: onTap,
      ),
    );
  }
}

/// Choose RAM profile manually
class _ProfileSelector extends StatelessWidget {
  final DeviceProfile current;
  final ValueChanged<DeviceProfile> onChanged;

  const _ProfileSelector({
    required this.current,
    required this.onChanged,
  });

  static const _profiles = [
    DeviceProfile.lowEnd,
    DeviceProfile.midRange,
    DeviceProfile.highEnd,
    DeviceProfile.flagship,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.memory_rounded,
                  color: context.colors.accentBlueBright, size: 16),
              const SizedBox(width: 8),
              Text('RAM Profile',
                  style: GoogleFonts.spaceGrotesk(
                    color: context.colors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  )),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.colors.accentBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Auto-detected',
                  style: GoogleFonts.spaceGrotesk(
                    color: context.colors.accentBlueLight,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _profiles
                  .map((p) => _ProfileChip(
                        profile: p,
                        isSelected: p.label == current.label,
                        onTap: () => onChanged(p),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  final DeviceProfile profile;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProfileChip({
    required this.profile,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.accentBlue.withValues(alpha: 0.2)
              : context.colors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? context.colors.accentBlue.withValues(alpha: 0.6)
                : context.colors.borderColor,
          ),
        ),
        child: Text(
          profile.label,
          style: GoogleFonts.spaceGrotesk(
            color: isSelected
                ? context.colors.accentBlueLight
                : context.colors.textSecondary,
            fontSize: 12,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Loading dialog shown while model is being loaded into RAM
class _LoadingDialog extends StatelessWidget {
  final LlmService llmService;

  const _LoadingDialog({required this.llmService});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.colors.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: ListenableBuilder(
        listenable: llmService,
        builder: (_, __) {
          final progress = llmService.loadProgress;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.memory_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(height: 16),
              Text('Loading Model',
                  style: GoogleFonts.spaceGrotesk(
                    color: context.colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 6),
              Text(
                llmService.profile.label,
                style: GoogleFonts.spaceGrotesk(
                  color: context.colors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress > 0 ? progress : null,
                  backgroundColor: context.colors.bgCard,
                  valueColor: AlwaysStoppedAnimation(
                      context.colors.accentBlueBright),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(progress * 100).toInt()}%  ·  Mapping GGUF into memory...',
                style: GoogleFonts.spaceGrotesk(
                  color: context.colors.textMuted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
            ],
          );
        },
      ),
    );
  }
}
