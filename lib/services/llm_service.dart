import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ── Device RAM profile ────────────────────────────────────────────────────
class DeviceProfile {
  final int contextSize;
  final int nGpuLayers;
  final String label;

  const DeviceProfile({
    required this.contextSize,
    required this.nGpuLayers,
    required this.label,
  });

  static const lowEnd = DeviceProfile(
    contextSize: 1024, nGpuLayers: 0, label: 'Low-RAM (1K ctx)');
  static const midRange = DeviceProfile(
    contextSize: 2048, nGpuLayers: 0, label: 'Balanced (2K ctx)');
  static const highEnd = DeviceProfile(
    contextSize: 4096, nGpuLayers: 0, label: 'Performance (4K ctx)');
  static const flagship = DeviceProfile(
    contextSize: 8192, nGpuLayers: 99, label: 'Max + GPU (8K ctx)');

  static const all = [lowEnd, midRange, highEnd, flagship];
}

enum ModelLoadState { unloaded, loading, loaded, error }

/// Chat message pair for history management
class _HistoryEntry {
  final String user;
  final String assistant;
  const _HistoryEntry(this.user, this.assistant);
}

// ── LlmService (llamadart 0.1.0 API) ─────────────────────────────────────────

class LlmService extends ChangeNotifier {
  static const _prefKey = 'last_model_path';

  LlamaService? _llamaService;
  final List<_HistoryEntry> _history = [];

  String? _modelPath;
  String? _modelName;
  ModelLoadState _loadState = ModelLoadState.unloaded;
  String? _errorMessage;
  double _loadProgress = 0.0;
  DeviceProfile _profile = DeviceProfile.midRange;
  bool _isGenerating = false;
  bool _stopRequested = false;

  String _systemPrompt = 'You are a helpful, concise AI assistant running '
      'locally on the user\'s device. Be direct and accurate.';

  // ── Getters ────────────────────────────────────────────────────────────────
  String? get modelPath => _modelPath;
  String? get modelName => _modelName;
  ModelLoadState get loadState => _loadState;
  String? get errorMessage => _errorMessage;
  double get loadProgress => _loadProgress;
  DeviceProfile get profile => _profile;
  bool get isLoaded => _loadState == ModelLoadState.loaded;
  bool get isGenerating => _isGenerating;

  /// Clean, human-readable model name parsed from the GGUF filename.
  /// e.g. "mistral-7b-instruct-v0.3.Q4_K_M.gguf" → "Mistral 7B Instruct v0.3"
  String? get modelDisplayName {
    if (_modelName == null) return null;
    String name = _modelName!.replaceAll('.gguf', '').replaceAll('.GGUF', '');
    // Strip known quantisation suffixes (Q4_K_M, Q5_K_M, F16, Q8_0, …)
    name = name.replaceAll(
        RegExp(r'[._-](Q\d+[_K]?[_MS]?[A-Z0-9]*|F16|F32|Q8|Q4|Q5|IQ\d[_\w]*)$',
            caseSensitive: false),
        '');
    // Replace separators with spaces, then title-case the important tokens.
    name = name.replaceAll(RegExp(r'[-_]'), ' ').trim();
    return name.isEmpty ? _modelName : name;
  }

  /// Quantisation tag extracted from filename (e.g. "Q4_K_M").
  String? get modelQuantization {
    if (_modelName == null) return null;
    final match = RegExp(
            r'(Q\d+[_]?[KMR]?[_]?[MSKR]?[A-Z0-9]*|F16|F32|Q8|IQ\d[_\w]*)',
            caseSensitive: false)
        .firstMatch(_modelName!);
    return match?.group(1)?.toUpperCase();
  }

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> init() async {
    _profile = await _detectProfile();
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null && File(saved).existsSync()) {
      await loadModel(saved);
    } else {
      notifyListeners();
    }
  }

  Future<DeviceProfile> _detectProfile() async {
    try {
      if (Platform.isAndroid) {
        final file = File('/proc/meminfo');
        if (file.existsSync()) {
          for (final line in await file.readAsLines()) {
            if (line.startsWith('MemTotal:')) {
              final kb =
                  int.tryParse(line.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
              final gb = kb / 1024 / 1024;
              if (gb <= 3.5) return DeviceProfile.lowEnd;
              if (gb <= 5.5) return DeviceProfile.midRange;
              if (gb <= 7.5) return DeviceProfile.highEnd;
              return DeviceProfile.flagship;
            }
          }
        }
      }
    } catch (_) {}
    return DeviceProfile.midRange;
  }

  // ── File picking ───────────────────────────────────────────────────────────

  Future<String?> pickGgufFile() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        await Permission.manageExternalStorage.request();
      }
    }
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['gguf'],
        allowMultiple: false,
        dialogTitle: 'Select GGUF Model',
        withData: false,
      );
      return result?.files.first.path;
    } catch (e) {
      _setError('File picker error: $e');
      return null;
    }
  }

  // ── Model loading ──────────────────────────────────────────────────────────

  Future<bool> loadModel(String path) async {
    if (!File(path).existsSync()) {
      _setError('File not found: $path');
      return false;
    }
    await unloadModel();

    _loadState = ModelLoadState.loading;
    _loadProgress = 0.0;
    notifyListeners();

    Timer? progressTimer;
    try {
      _llamaService = LlamaService();

      progressTimer =
          Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (_loadProgress < 0.9) {
          _loadProgress += 0.05;
          notifyListeners();
        }
      });

      // llamadart 0.1.0 API: LlamaService.init(modelPath)
      await _llamaService!.init(path);

      progressTimer.cancel();
      _loadProgress = 1.0;

      _modelPath = path;
      _modelName = path.split(Platform.pathSeparator).last;
      _history.clear();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, path);

      _loadState = ModelLoadState.loaded;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      progressTimer?.cancel();
      _llamaService?.dispose();
      _llamaService = null;
      _setError(
        'Failed to load model.\n\nTips:\n'
        '• Use Q4_K_M quantization (best balance)\n'
        '• ≤7B models for phones with <6 GB RAM\n'
        '• Download from huggingface.co\n\n'
        'Error: $e',
      );
      return false;
    }
  }

  Future<void> unloadModel() async {
    _history.clear();
    if (_llamaService != null) {
      _llamaService!.dispose();
      _llamaService = null;
    }
    _modelPath = null;
    _modelName = null;
    _loadProgress = 0.0;
    _loadState = ModelLoadState.unloaded;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Inference ──────────────────────────────────────────────────────────────

  /// Build a full ChatML-style prompt from system prompt + history + new message
  String _buildPrompt(String userMessage) {
    // Gemma/Llama3 style by default — most available GGUF models respond to this
    final buf = StringBuffer();
    buf.write('<start_of_turn>system\n$_systemPrompt<end_of_turn>\n');
    for (final entry in _history.take(10)) {
      // keep last 10 turns
      buf.write('<start_of_turn>user\n${entry.user}<end_of_turn>\n');
      buf.write(
          '<start_of_turn>model\n${entry.assistant}<end_of_turn>\n');
    }
    buf.write('<start_of_turn>user\n$userMessage<end_of_turn>\n');
    buf.write('<start_of_turn>model\n');
    return buf.toString();
  }

  /// Stream tokens from on-device llama.cpp inference
  Stream<String> chat(
    String userMessage, {
    String? systemPrompt,
  }) async* {
    if (_llamaService == null) {
      yield '⚠️ No model loaded. Tap the model selector to choose a GGUF file.';
      return;
    }

    if (systemPrompt != null) {
      _systemPrompt = systemPrompt;
    }

    _isGenerating = true;
    _stopRequested = false;
    notifyListeners();

    final prompt = _buildPrompt(userMessage);
    final responseBuffer = StringBuffer();

    try {
      // llamadart 0.1.0: LlamaService.generate(prompt) → Stream<String>
      await for (final token in _llamaService!.generate(prompt)) {
        if (_stopRequested) break;
        // Stop on end-of-turn tokens
        if (token.contains('<end_of_turn>') ||
            token.contains('<|eot_id|>') ||
            token.contains('[/INST]')) {
          break;
        }
        responseBuffer.write(token);
        yield token;
      }

      // Save to history for continuity
      _history.add(_HistoryEntry(userMessage, responseBuffer.toString()));
      // Cap history to prevent context overflow
      while (_history.length > 10) {
        _history.removeAt(0);
      }
    } catch (e) {
      yield '\n\n[Inference error: $e]';
    } finally {
      _isGenerating = false;
      _stopRequested = false;
      notifyListeners();
    }
  }

  void stopGeneration() {
    _stopRequested = true;
    _isGenerating = false;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
  }

  // ── Profile ────────────────────────────────────────────────────────────────

  void setProfile(DeviceProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _setError(String error) {
    _loadState = ModelLoadState.error;
    _errorMessage = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _llamaService?.dispose();
    super.dispose();
  }
}
