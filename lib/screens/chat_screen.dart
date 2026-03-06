import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/chat_models.dart';
import '../services/llm_service.dart';
import '../services/web_search_service.dart';

import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/app_drawer.dart';
import 'model_picker_screen.dart';
import '../theme/app_colors.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────────
  final List<ChatSession> _sessions = [];
  ChatSession? _activeSession;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isWebSearchMode = false;
  bool _isThinkMode = false;
  bool _isTyping = false;
  bool _showScrollToBottom = false;
  bool _isSearching = false; // web search in progress

  StreamSubscription<String>? _inferenceSubscription;

  late AnimationController _fabAnimController;
  late Animation<double> _fabAnim;

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _fabAnim =
        CurvedAnimation(parent: _fabAnimController, curve: Curves.easeOut);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _inferenceSubscription?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _inputController.dispose();
    _focusNode.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  // ── Scroll ─────────────────────────────────────────────────────────────────
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final atBottom = _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 80;
    if (!atBottom && !_showScrollToBottom) {
      setState(() => _showScrollToBottom = true);
      _fabAnimController.forward();
    } else if (atBottom && _showScrollToBottom) {
      _fabAnimController.reverse().then((_) {
        if (mounted) setState(() => _showScrollToBottom = false);
      });
    }
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients &&
          _scrollController.position.hasContentDimensions) {
        if (animated) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController
              .jumpTo(_scrollController.position.maxScrollExtent);
        }
      }
    });
  }

  // ── Session management ─────────────────────────────────────────────────────
  void _startNewChat() {
    context.read<LlmService>().clearHistory();
    setState(() {
      _activeSession = null;
      _isTyping = false;
    });
    _inputController.clear();
  }

  void _createOrUpdateSession(ChatMessage msg) {
    if (_activeSession == null) {
      final session = ChatSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: msg.text.length > 42
            ? '${msg.text.substring(0, 42)}…'
            : msg.text,
        createdAt: DateTime.now(),
        icon: _iconFor(msg.text),
      );
      session.messages.add(msg);
      setState(() {
        _sessions.insert(0, session);
        _activeSession = session;
      });
    } else {
      setState(() => _activeSession!.messages.add(msg));
    }
  }

  IconData _iconFor(String text) {
    final l = text.toLowerCase();
    if (l.contains('code') || l.contains('dart') || l.contains('flutter')) {
      return Icons.code_rounded;
    }
    if (l.contains('search') || l.contains('find') || l.contains('look')) {
      return Icons.search_rounded;
    }
    return Icons.chat_bubble_outline_rounded;
  }

  void _switchSession(ChatSession session) {
    setState(() {
      _activeSession = session;
      _isTyping = false;
    });
    _scrollToBottom();
  }

  void _deleteSession(ChatSession session) {
    setState(() {
      _sessions.remove(session);
      if (_activeSession?.id == session.id) {
        _activeSession = _sessions.isNotEmpty ? _sessions.first : null;
      }
    });
  }

  // ── Send message ───────────────────────────────────────────────────────────
  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final llm = context.read<LlmService>();

    // User message
    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    _createOrUpdateSession(userMsg);
    _inputController.clear();
    _focusNode.unfocus();
    _scrollToBottom();

    // ── Web search ────────────────────────────────────────────────────────
    String enrichedPrompt = text.trim();
    if (_isWebSearchMode || WebSearchService.needsWebSearch(text)) {
      setState(() => _isSearching = true);

      // Show "searching…" status message
      final searchMsg = ChatMessage(
        id: 'search_${DateTime.now().millisecondsSinceEpoch}',
        text: '🔍 Searching the web for: "$text"',
        isUser: false,
        timestamp: DateTime.now(),
        isStreaming: false,
        status: MessageStatus.searching,
      );
      setState(() => _activeSession!.messages.add(searchMsg));
      _scrollToBottom();

      try {
        final List<WebSearchResult> results = await WebSearchService.search(text);
        if (results.isNotEmpty) {
          final contextData = WebSearchService.formatResultsForPrompt(results, text);
          enrichedPrompt = '$contextData\n\nUser question: $text';
          // Update status message to show results found
          setState(() {
            final idx = _activeSession!.messages
                .indexWhere((m) => m.id == searchMsg.id);
            if (idx != -1) {
              _activeSession!.messages[idx] =
                  _activeSession!.messages[idx].copyWith(
                text:
                    '🔍 Found ${results.length} web results · Generating answer…',
              );
            }
          });
        } else {
          setState(() {
            final idx = _activeSession!.messages
                .indexWhere((m) => m.id == searchMsg.id);
            if (idx != -1) {
              _activeSession!.messages[idx] =
                  _activeSession!.messages[idx].copyWith(
                text: '🔍 No web results found · Answering from model knowledge…',
              );
            }
          });
        }
      } catch (_) {}

      setState(() => _isSearching = false);
    }

    // ── LLM inference ─────────────────────────────────────────────────────
    if (!llm.isLoaded) {
      // Prompt user to load a model
      setState(() {
        _activeSession!.messages.add(ChatMessage(
          id: 'no_model_${DateTime.now().millisecondsSinceEpoch}',
          text:
              '⚠️ No model loaded yet.\n\nTap **☰ Menu → Manage Models** to select a GGUF file from your device.\n\nDownload free models from: huggingface.co/models?search=gguf',
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      return;
    }

    setState(() => _isTyping = true);

    final responseId = 'a_${DateTime.now().millisecondsSinceEpoch}';
    final aiMsg = ChatMessage(
      id: responseId,
      text: '',
      isUser: false,
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    setState(() {
      _isTyping = false;
      _activeSession!.messages.add(aiMsg);
    });
    _scrollToBottom();

    // Stream tokens from real llama.cpp inference
    final systemPrompt = _isThinkMode
        ? 'You are a thoughtful AI assistant running locally. '
            'When answering, reason step-by-step before giving your final answer. '
            'Be thorough but concise. All processing happens on the user\'s device.'
        : 'You are a helpful, concise AI assistant running locally '
            'on the user\'s device. Be direct and accurate.';

    final inferenceStream = llm.chat(
      enrichedPrompt,
      systemPrompt: systemPrompt,
    );

    _inferenceSubscription = inferenceStream.listen(
      (token) {
        if (!mounted) return;
        setState(() {
          final idx = _activeSession!.messages
              .indexWhere((m) => m.id == responseId);
          if (idx != -1) {
            _activeSession!.messages[idx] =
                _activeSession!.messages[idx].copyWith(
              text: _activeSession!.messages[idx].text + token,
            );
          }
        });
        _scrollToBottom(animated: false);
      },
      onDone: () {
        if (!mounted) return;
        setState(() {
          final idx = _activeSession!.messages
              .indexWhere((m) => m.id == responseId);
          if (idx != -1) {
            _activeSession!.messages[idx] =
                _activeSession!.messages[idx].copyWith(isStreaming: false);
          }
        });
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          final idx = _activeSession!.messages
              .indexWhere((m) => m.id == responseId);
          if (idx != -1) {
            _activeSession!.messages[idx] =
                _activeSession!.messages[idx].copyWith(
              text: 'Error: $e',
              isStreaming: false,
              status: MessageStatus.error,
            );
          }
        });
      },
    );
  }

  void _stopGeneration() {
    _inferenceSubscription?.cancel();
    context.read<LlmService>().stopGeneration();
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  Future<void> _openModelPicker() async {
    final llm = context.read<LlmService>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ModelPickerScreen(llmService: llm),
    ));
  }

  void _showAttachPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AttachSheet(
        onCamera: () {
          Navigator.pop(context);
          _showSnack('Camera — coming soon');
        },
        onGallery: () {
          Navigator.pop(context);
          _showSnack('Gallery — coming soon');
        },
        onFile: () {
          Navigator.pop(context);
          _openModelPicker();
        },
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: GoogleFonts.spaceGrotesk(fontSize: 13)),
      backgroundColor: context.colors.bgCard,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final llm = context.watch<LlmService>();
    final messages = _activeSession?.messages ?? [];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: context.colors.bgDeepNavy,
      drawer: AppDrawer(
        sessions: _sessions,
        activeSession: _activeSession,
        onNewChat: _startNewChat,
        onSessionTap: _switchSession,
        onSessionDelete: _deleteSession,
        onManageModels: _openModelPicker,
      ),
      appBar: _buildAppBar(llm),
      body: Stack(
        children: [
          Column(
            children: [
              // Model status banner (if no model loaded or loading)
              if (llm.loadState != ModelLoadState.loaded)
                _ModelBanner(
                  state: llm.loadState,
                  error: llm.errorMessage,
                  progress: llm.loadProgress,
                  onTap: _openModelPicker,
                ),
              Expanded(
                child: messages.isEmpty
                    ? _buildEmptyState(llm)
                    : _buildMessageList(messages),
              ),
              if (_isTyping || _isSearching) const TypingIndicator(),
              MessageInput(
                controller: _inputController,
                focusNode: _focusNode,
                isThinkMode: _isThinkMode,
                isWebSearch: _isWebSearchMode,
                isGenerating: llm.isGenerating,
                onThinkModeToggle: (v) =>
                    setState(() => _isThinkMode = v),
                onWebSearchToggle: (v) =>
                    setState(() => _isWebSearchMode = v),
                onSend: _sendMessage,
                onStop: _stopGeneration,
                onAttach: _showAttachPicker,
              ),
            ],
          ),
          if (_showScrollToBottom)
            Positioned(
              bottom: 120,
              right: 16,
              child: ScaleTransition(
                scale: _fabAnim,
                child: GestureDetector(
                  onTap: () => _scrollToBottom(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: context.colors.bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.colors.borderColor),
                    ),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: context.colors.textSecondary, size: 20),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(LlmService llm) {
    return AppBar(
      backgroundColor: context.colors.bgDeepNavy,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: IconButton(
        tooltip: 'Menu',
        icon: Icon(Icons.menu_rounded,
            color: context.colors.textSecondary, size: 24),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: GestureDetector(
        onTap: _openModelPicker,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: context.colors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: llm.isLoaded
                  ? context.colors.borderColor
                  : Colors.orange.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: llm.isLoaded
                      ? const Color(0xFF22C55E)
                      : llm.loadState == ModelLoadState.loading
                          ? Colors.orange
                          : context.colors.textMuted,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: llm.isLoaded
                      ? [
                          BoxShadow(
                            color: const Color(0xFF22C55E)
                                .withValues(alpha: 0.5),
                            blurRadius: 6,
                          )
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                llm.modelDisplayName ??
                    (llm.loadState == ModelLoadState.loading
                        ? 'Loading…'
                        : 'Select Model ▾'),
                style: GoogleFonts.spaceGrotesk(
                  color: llm.isLoaded
                      ? context.colors.textPrimary
                      : context.colors.textSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down_rounded,
                  color: context.colors.textSecondary, size: 16),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'History',
          icon: Icon(Icons.history_rounded,
              color: context.colors.textSecondary, size: 22),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'New Chat',
            icon: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: context.colors.accentBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: context.colors.accentBlue.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(Icons.add_rounded,
                  color: context.colors.accentBlueBright, size: 18),
            ),
            onPressed: _startNewChat,
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: context.colors.dividerColor),
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState(LlmService llm) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 52),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.accentBlue.withValues(alpha: 0.4),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            Text(
              llm.isLoaded
                  ? 'How can I help you?'
                  : 'Load a Model to Start',
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              llm.isLoaded
                  ? '${llm.modelDisplayName ?? llm.modelName!}${llm.modelQuantization != null ? ' · ${llm.modelQuantization}' : ''} · ${llm.profile.label}'
                  : 'Select a .gguf file from your device storage',
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textSecondary,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 28),
            if (!llm.isLoaded) ...[
              ElevatedButton.icon(
                onPressed: _openModelPicker,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.accentBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: Text('Select GGUF Model',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 20),
            ],
            // Suggestion chips (only when model loaded)
            if (llm.isLoaded) ...[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _chip('✍️  Write code'),
                  _chip('🧠  Explain AI'),
                  _chip('🌐  Search web'),
                  _chip('🐛  Debug code'),
                  _chip('📝  Summarize'),
                  _chip('💡  Brainstorm'),
                ],
              ),
              const SizedBox(height: 24),
            ],
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: context.colors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.colors.borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded,
                      color: Color(0xFF22C55E), size: 14),
                  const SizedBox(width: 8),
                  Text(
                    'End-to-end private · Zero cloud · No API keys',
                    style: GoogleFonts.spaceGrotesk(
                      color: context.colors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 140),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return GestureDetector(
      onTap: () {
        _inputController.text = label.replaceAll(RegExp(r'^.+?\s+'), '');
        _focusNode.requestFocus();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Text(label,
            style: GoogleFonts.spaceGrotesk(
              color: context.colors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            )),
      ),
    );
  }

  Widget _buildMessageList(List<ChatMessage> messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final showAvatar =
            !msg.isUser && (index == 0 || messages[index - 1].isUser);
        return ChatBubble(
          message: msg,
          showAvatar: showAvatar,
          modelName: context.read<LlmService>().modelDisplayName ?? 'AI',
        );
      },
    );
  }
}

// ── Model Status Banner ────────────────────────────────────────────────────────

class _ModelBanner extends StatelessWidget {
  final ModelLoadState state;
  final String? error;
  final double progress;
  final VoidCallback onTap;

  const _ModelBanner({
    required this.state,
    required this.error,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state == ModelLoadState.unloaded) return const SizedBox.shrink();

    Color color;
    IconData icon;
    String message;

    switch (state) {
      case ModelLoadState.loading:
        color = Colors.orange;
        icon = Icons.hourglass_top_rounded;
        message = 'Loading model… ${(progress * 100).toInt()}%';
        break;
      case ModelLoadState.error:
        color = Colors.red;
        icon = Icons.error_outline_rounded;
        message = error ?? 'Model error';
        break;
      default:
        return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: color.withValues(alpha: 0.12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.spaceGrotesk(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (state == ModelLoadState.loading)
              SizedBox(
                width: 100,
                height: 4,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: color.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Attach Bottom Sheet ────────────────────────────────────────────────────────

class _AttachSheet extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onFile;

  const _AttachSheet({
    required this.onCamera,
    required this.onGallery,
    required this.onFile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Text('Add Attachment',
                  style: GoogleFonts.spaceGrotesk(
                    color: context.colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _opt(context, Icons.camera_alt_rounded, 'Camera', onCamera),
                  _opt(context, Icons.photo_library_rounded, 'Gallery', onGallery),
                  _opt(context, Icons.memory_rounded, 'Load Model', onFile),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opt(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: context.colors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.borderColor),
            ),
            child:
                Icon(icon, color: context.colors.accentBlueBright, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: GoogleFonts.spaceGrotesk(
                  color: context.colors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
