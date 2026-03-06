import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isThinkMode;
  final bool isWebSearch;
  final bool isGenerating;
  final ValueChanged<bool> onThinkModeToggle;
  final ValueChanged<bool> onWebSearchToggle;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;
  final VoidCallback? onAttach;

  const MessageInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isThinkMode,
    required this.isWebSearch,
    required this.isGenerating,
    required this.onThinkModeToggle,
    required this.onWebSearchToggle,
    required this.onSend,
    required this.onStop,
    this.onAttach,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() {
    final has = widget.controller.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _handleSend() {
    if (_hasText && !widget.isGenerating) {
      widget.onSend(widget.controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.bgDeepNavy,
        border: Border(top: BorderSide(color: context.colors.dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toggles row: Think Mode + Web Search
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _TogglePill(
                      icon: widget.isThinkMode
                          ? Icons.lightbulb_rounded
                          : Icons.lightbulb_outline_rounded,
                      label: widget.isThinkMode ? 'Think: On' : 'Think Mode',
                      active: widget.isThinkMode,
                      activeColor: const Color(0xFFFBBF24),
                      onTap: () =>
                          widget.onThinkModeToggle(!widget.isThinkMode),
                    ),
                    const SizedBox(width: 8),
                    _TogglePill(
                      icon: Icons.travel_explore_rounded,
                      label: widget.isWebSearch ? 'Web: On' : 'Web Search',
                      active: widget.isWebSearch,
                      activeColor: context.colors.accentBlueBright,
                      onTap: () =>
                          widget.onWebSearchToggle(!widget.isWebSearch),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Input box
              Container(
                decoration: BoxDecoration(
                  color: context.colors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.focusNode.hasFocus
                        ? context.colors.accentBlue.withValues(alpha: 0.55)
                        : context.colors.borderColor,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Attach
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 2),
                      child: IconButton(
                        tooltip: 'Attach / Load Model',
                        icon: Icon(Icons.add_rounded,
                            color: context.colors.textSecondary, size: 22),
                        onPressed: widget.onAttach,
                        padding: const EdgeInsets.all(10),
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ),

                    // Text field
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        maxLines: 7,
                        minLines: 1,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        enabled: !widget.isGenerating,
                        style: GoogleFonts.spaceGrotesk(
                          color: context.colors.textPrimary,
                          fontSize: 14.5,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.isGenerating
                              ? 'Generating…'
                              : widget.isWebSearch
                                  ? 'Search the web…'
                                  : 'Message OfflineChat…',
                          hintStyle: GoogleFonts.spaceGrotesk(
                            color: context.colors.textMuted,
                            fontSize: 14.5,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 2),
                        ),
                        onSubmitted: (_) => _handleSend(),
                      ),
                    ),

                    // Tools icon
                    Padding(
                      padding: const EdgeInsets.only(right: 2, bottom: 2),
                      child: IconButton(
                        tooltip: 'Tools',
                        icon: Icon(Icons.tune_rounded,
                            color: context.colors.textSecondary, size: 20),
                        onPressed: () {},
                        padding: const EdgeInsets.all(10),
                        constraints:
                            const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ),

                    // Send / Stop button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 8, 8),
                      child: widget.isGenerating
                          ? GestureDetector(
                              onTap: widget.onStop,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color:
                                          Colors.red.withValues(alpha: 0.4)),
                                ),
                                child: const Icon(Icons.stop_rounded,
                                    color: Colors.redAccent, size: 20),
                              ),
                            )
                          : GestureDetector(
                              onTap: _hasText ? _handleSend : null,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: _hasText
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF1D4ED8),
                                            Color(0xFF3B82F6),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: _hasText
                                      ? null
                                      : context.colors.bgCardHover,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: _hasText
                                      ? [
                                          BoxShadow(
                                            color: context.colors.accentBlue
                                                .withValues(alpha: 0.45),
                                            blurRadius: 10,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Icon(
                                  widget.isWebSearch
                                      ? Icons.travel_explore_rounded
                                      : Icons.arrow_upward_rounded,
                                  color: _hasText
                                      ? Colors.white
                                      : context.colors.textMuted,
                                  size: 20,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),
              Text(
                'Runs 100% offline · Data never leaves this device',
                style: GoogleFonts.spaceGrotesk(
                  color: context.colors.textMuted.withValues(alpha: 0.5),
                  fontSize: 10.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Toggle Pill ────────────────────────────────────────────────────────────────

class _TogglePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _TogglePill({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.12)
              : context.colors.bgCard.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? activeColor.withValues(alpha: 0.4)
                : context.colors.borderColor.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: active ? activeColor : context.colors.textMuted,
                size: 14),
            const SizedBox(width: 5),
            Text(label,
                style: GoogleFonts.spaceGrotesk(
                  color: active ? activeColor : context.colors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                )),
            const SizedBox(width: 6),
            _MiniToggle(value: active, color: activeColor),
          ],
        ),
      ),
    );
  }
}

class _MiniToggle extends StatelessWidget {
  final bool value;
  final Color color;

  const _MiniToggle({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 28,
      height: 16,
      decoration: BoxDecoration(
        color:
            value ? color : context.colors.textMuted.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        alignment:
            value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.all(2),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }
}
