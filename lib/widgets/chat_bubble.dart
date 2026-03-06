import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_models.dart';

import '../theme/app_colors.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showAvatar;
  final String modelName;

  const ChatBubble({
    super.key,
    required this.message,
    required this.showAvatar,
    required this.modelName,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return _buildUserBubble(context);
    } else {
      return _buildAiBubble(context);
    }
  }

  Widget _buildUserBubble(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: GestureDetector(
              onLongPress: () => _copyToClipboard(context),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72,
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.accentBlue.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: context.colors.bgCard,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: context.colors.borderColor),
            ),
            child: Icon(Icons.person_rounded,
                color: context.colors.textSecondary, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildAiBubble(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Avatar
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: context.colors.accentBlue.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showAvatar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      modelName,
                      style: GoogleFonts.spaceGrotesk(
                        color: context.colors.accentBlueLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                GestureDetector(
                  onLongPress: () => _copyToClipboard(context),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: context.colors.bgCard,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                      border: Border.all(
                        color: context.colors.borderColor.withValues(alpha: 0.6),
                      ),
                    ),
                    child: message.text.isEmpty && message.isStreaming
                        ? _buildStreamingDots()
                        : _buildMessageContent(context, message.text, message.isStreaming),
                  ),
                ),
                const SizedBox(height: 4),
                // Actions row
                if (!message.isStreaming && message.text.isNotEmpty)
                  Row(
                    children: [
                      _actionButton(
                          context, Icons.copy_rounded, 'Copy', () => _copyToClipboard(context)),
                      const SizedBox(width: 4),
                      _actionButton(context, Icons.thumb_up_outlined, 'Good', () {}),
                      const SizedBox(width: 4),
                      _actionButton(
                          context, Icons.thumb_down_outlined, 'Bad', () {}),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreamingDots() {
    return _StreamingDots();
  }

  Widget _buildMessageContent(BuildContext context, String text, bool isStreaming) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._parseText(context, text),
        if (isStreaming)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _InlineCursor(),
          ),
      ],
    );
  }

  List<Widget> _parseText(BuildContext context, String text) {
    final parts = text.split('```');
    List<Widget> widgets = [];
    for (int i = 0; i < parts.length; i++) {
      if (i.isOdd) {
        // Code block
        final lines = parts[i].split('\n');
        final code = lines.length > 1 ? lines.sublist(1).join('\n') : parts[i];
        widgets.add(_buildCodeBlock(code.trim()));
      } else {
        if (parts[i].isNotEmpty) {
          widgets.add(Text(
            parts[i].trim(),
            style: GoogleFonts.spaceGrotesk(
              color: context.colors.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
              height: 1.6,
            ),
          ));
        }
      }
    }
    return widgets;
  }

  Widget _buildCodeBlock(String code) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF21262D)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              code,
              style: GoogleFonts.sourceCodePro(
                color: const Color(0xFFE6EDF3),
                fontSize: 12.5,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(BuildContext context, IconData icon, String tooltip, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: context.colors.textMuted, size: 14),
        ),
      ),
    );
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied to clipboard',
          style: GoogleFonts.spaceGrotesk(fontSize: 13),
        ),
        backgroundColor: context.colors.bgCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _StreamingDots extends StatefulWidget {
  @override
  State<_StreamingDots> createState() => _StreamingDotsState();
}

class _StreamingDotsState extends State<_StreamingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final val = ((_controller.value - delay).clamp(0.0, 0.6)) / 0.6;
            final opacity = (val < 0.5 ? val : 1.0 - val) * 2;
            return Container(
              margin: const EdgeInsets.only(right: 4),
              child: Opacity(
                opacity: opacity.clamp(0.2, 1.0),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: context.colors.accentBlueLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _InlineCursor extends StatefulWidget {
  @override
  State<_InlineCursor> createState() => _InlineCursorState();
}

class _InlineCursorState extends State<_InlineCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 16,
        decoration: BoxDecoration(
          color: context.colors.accentBlueBright,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
