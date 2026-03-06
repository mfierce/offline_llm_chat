import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_models.dart';

import '../theme/app_colors.dart';
import '../screens/settings_screen.dart';

class AppDrawer extends StatelessWidget {
  final List<ChatSession> sessions;
  final ChatSession? activeSession;
  final VoidCallback onNewChat;
  final ValueChanged<ChatSession> onSessionTap;
  final ValueChanged<ChatSession> onSessionDelete;
  final VoidCallback? onManageModels;

  const AppDrawer({
    super.key,
    required this.sessions,
    required this.activeSession,
    required this.onNewChat,
    required this.onSessionTap,
    required this.onSessionDelete,
    this.onManageModels,
  });

  @override
  Widget build(BuildContext context) {
    final today = <ChatSession>[];
    final yesterday = <ChatSession>[];
    final older = <ChatSession>[];

    final now = DateTime.now();
    for (final s in sessions) {
      final diff = now.difference(s.createdAt);
      if (diff.inDays == 0) {
        today.add(s);
      } else if (diff.inDays == 1) {
        yesterday.add(s);
      } else {
        older.add(s);
      }
    }

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.82,
      backgroundColor: context.colors.bgSurface,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 12, 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('OfflineChat',
                          style: GoogleFonts.spaceGrotesk(
                            color: context.colors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          )),
                      Text('100% Private · Local AI',
                          style: GoogleFonts.spaceGrotesk(
                            color: context.colors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          )),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: context.colors.textSecondary, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // New Chat Button
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onNewChat();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.accentBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('New Chat',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ),
            ),

            Divider(color: context.colors.dividerColor, height: 1),

            // Session list
            Expanded(
              child: sessions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded,
                              color: context.colors.textMuted.withValues(alpha: 0.4),
                              size: 40),
                          const SizedBox(height: 12),
                          Text('No conversations yet',
                              style: GoogleFonts.spaceGrotesk(
                                color: context.colors.textMuted,
                                fontSize: 14,
                              )),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      children: [
                        if (today.isNotEmpty) ...[
                          _sectionLabel(context, 'Today'),
                          ...today.map((s) => _sessionTile(context, s)),
                        ],
                        if (yesterday.isNotEmpty) ...[
                          _sectionLabel(context, 'Yesterday'),
                          ...yesterday
                              .map((s) => _sessionTile(context, s)),
                        ],
                        if (older.isNotEmpty) ...[
                          _sectionLabel(context, 'Earlier'),
                          ...older.map((s) => _sessionTile(context, s)),
                        ],
                      ],
                    ),
            ),

            Divider(color: context.colors.dividerColor, height: 1),

            // Bottom actions
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _drawerAction(
                      context, Icons.memory_rounded, 'Manage Models', () {
                    Navigator.pop(context);
                    onManageModels?.call();
                  }),
                  _drawerAction(
                      context, Icons.settings_outlined, 'Settings', () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  }),
                  _drawerAction(
                      context, Icons.info_outline_rounded, 'About', () {
                    Navigator.pop(context);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.spaceGrotesk(
          color: context.colors.textMuted,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _sessionTile(BuildContext context, ChatSession session) {
    final isActive = activeSession?.id == session.id;
    return Dismissible(
      key: Key(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.redAccent, size: 20),
      ),
      onDismissed: (_) => onSessionDelete(session),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: isActive
              ? context.colors.accentBlue.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(
                  color: context.colors.accentBlue.withValues(alpha: 0.3))
              : null,
        ),
        child: ListTile(
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          leading: Icon(
            session.icon,
            color:
                isActive ? context.colors.accentBlueBright : context.colors.textMuted,
            size: 17,
          ),
          title: Text(
            session.title,
            style: GoogleFonts.spaceGrotesk(
              color: isActive
                  ? context.colors.textPrimary
                  : context.colors.textSecondary,
              fontSize: 13.5,
              fontWeight:
                  isActive ? FontWeight.w600 : FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            Navigator.of(context).pop();
            onSessionTap(session);
          },
        ),
      ),
    );
  }

  Widget _drawerAction(BuildContext context, IconData icon, String label,
      VoidCallback onTap) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: context.colors.textSecondary, size: 19),
      title: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: context.colors.textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
