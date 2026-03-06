import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bgDeepNavy,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colors.bgDeepNavy,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colors.textSecondary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Appearance',
            style: GoogleFonts.spaceGrotesk(
              color: colors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: colors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.borderColor),
            ),
            child: Column(
              children: [
                _ThemeRadioTile(
                  title: 'System Default',
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  onChanged: (m) => themeProvider.setThemeMode(m!),
                ),
                Divider(height: 1, color: colors.dividerColor),
                _ThemeRadioTile(
                  title: 'Light / White Mode',
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  onChanged: (m) => themeProvider.setThemeMode(m!),
                ),
                Divider(height: 1, color: colors.dividerColor),
                _ThemeRadioTile(
                  title: 'Dark Mode',
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  onChanged: (m) => themeProvider.setThemeMode(m!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeRadioTile extends StatelessWidget {
  final String title;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode?> onChanged;

  const _ThemeRadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.spaceGrotesk(
                  color: colors.textPrimary,
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: colors.accentBlueBright, size: 22)
            else
              Icon(Icons.circle_outlined, color: colors.textMuted, size: 22),
          ],
        ),
      ),
    );
  }
}
