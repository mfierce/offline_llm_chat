import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_models.dart';

import '../theme/app_colors.dart';

class ModelSelector extends StatelessWidget {
  final LlmModel selectedModel;
  final List<LlmModel> models;
  final ValueChanged<LlmModel> onModelSelected;

  const ModelSelector({
    super.key,
    required this.selectedModel,
    required this.models,
    required this.onModelSelected,
  });

  void _showModelPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ModelPickerSheet(
        models: models,
        selectedModel: selectedModel,
        onSelect: (m) {
          onModelSelected(m);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showModelPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: selectedModel.isLoaded
                    ? const Color(0xFF22C55E)
                    : context.colors.textMuted,
                borderRadius: BorderRadius.circular(4),
                boxShadow: selectedModel.isLoaded
                    ? [
                        BoxShadow(
                          color: const Color(0xFF22C55E)
                              .withValues(alpha: 0.55),
                          blurRadius: 6,
                        )
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              selectedModel.displayName,
              style: GoogleFonts.spaceGrotesk(
                color: context.colors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: context.colors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Model Picker Sheet ────────────────────────────────────────────────────────

class _ModelPickerSheet extends StatelessWidget {
  final List<LlmModel> models;
  final LlmModel selectedModel;
  final ValueChanged<LlmModel> onSelect;

  const _ModelPickerSheet({
    required this.models,
    required this.selectedModel,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: BoxDecoration(
        color: context.colors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.textMuted,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Text(
                  'Select Model',
                  style: GoogleFonts.spaceGrotesk(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.colors.accentBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: context.colors.accentBlue.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    '🔒 Local Only',
                    style: GoogleFonts.spaceGrotesk(
                      color: context.colors.accentBlueLight,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: context.colors.dividerColor, height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: models
                  .map((m) => _ModelTile(
                        model: m,
                        isSelected: m.id == selectedModel.id,
                        onTap: () => onSelect(m),
                      ))
                  .toList(),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  final LlmModel model;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModelTile({
    required this.model,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? context.colors.accentBlue.withValues(alpha: 0.08)
          : Colors.transparent,
      child: InkWell(
        onTap: model.isLoaded ? onTap : null,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: context.colors.dividerColor, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.colors.accentBlue.withValues(alpha: 0.2)
                      : context.colors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? context.colors.accentBlue.withValues(alpha: 0.5)
                        : context.colors.borderColor,
                  ),
                ),
                child: Icon(
                  Icons.memory_rounded,
                  color: isSelected
                      ? context.colors.accentBlueBright
                      : context.colors.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          model.displayName,
                          style: GoogleFonts.spaceGrotesk(
                            color: model.isLoaded
                                ? context.colors.textPrimary
                                : context.colors.textMuted,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (model.isLoaded) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Loaded',
                              style: GoogleFonts.spaceGrotesk(
                                color: const Color(0xFF22C55E),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${model.quantization} · ${model.fileSizeGb}',
                      style: GoogleFonts.spaceGrotesk(
                        color: context.colors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Status
              if (isSelected)
                Icon(Icons.check_circle_rounded,
                    color: context.colors.accentBlueBright, size: 20)
              else if (!model.isLoaded)
                Icon(Icons.download_rounded,
                    color: context.colors.textMuted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
