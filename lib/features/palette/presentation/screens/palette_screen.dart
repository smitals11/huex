import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/theme/app_colors.dart';
import 'package:huex/core/theme/app_text_styles.dart';
import 'package:huex/core/utils/color_utils.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';
import 'package:huex/features/palette/presentation/bloc/palette_bloc.dart';
import 'package:huex/features/palette/presentation/bloc/palette_event.dart';
import 'package:huex/features/palette/presentation/bloc/palette_state.dart';

/// Full Palette Result Screen.
/// Shows extracted colors as a detailed list with hex/RGB.
/// User can tap any color to copy its hex code.
/// Save button saves all extracted colors to Hive history.
class PaletteScreen extends StatefulWidget {
  const PaletteScreen({super.key});

  @override
  State<PaletteScreen> createState() => _PaletteScreenState();
}

class _PaletteScreenState extends State<PaletteScreen> {
  // Tracks which color row is currently expanded
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final args =
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final String imagePath = args['imagePath'] as String;
    final List<Color> colors = args['colors'] as List<Color>;
    final bool readOnly = args['readOnly'] as bool? ?? false;

    return BlocListener<PaletteBloc, PaletteState>(
      listener: (context, state) {
        if (state is PaletteSaved) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.success, size: 18),
                    const SizedBox(width: 10),
                    Text(AppConstants.paletteSaved,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textPrimary)),
                  ],
                ),
              ),
            );
        }
        if (state is PaletteError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.failure.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context, imagePath, colors, readOnly),
            _buildColorCount(colors),
            _buildColorList(colors),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
        // Save button at bottom
        bottomNavigationBar: readOnly
            ? null
            : _buildSaveBar(context, colors, imagePath),
      ),
    );
  }

  // ── App Bar with image ───────────────────────────────────────────────────
  Widget _buildAppBar(
      BuildContext context,
      String imagePath,
      List<Color> colors,
      bool readOnly,
      ) =>
      SliverAppBar(
        expandedHeight: 260,
        pinned: true,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Share icon — Feature 3 (export sheet)
          IconButton(
            icon: const Icon(Icons.ios_share_rounded,
                color: AppColors.textPrimary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Export coming in Feature 3!')),
              );
            },
          ),
        ],
        flexibleSpace: FlexibleSpaceBar(
          background: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              File(imagePath).existsSync()
                  ? Image.file(
                File(imagePath),
                fit: BoxFit.cover,
              )
                  : Container(color: AppColors.surface),
              // Gradient overlay so AppBar blends into background
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.background.withOpacity(0.7),
                      AppColors.background,
                    ],
                    stops: const [0.4, 0.75, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  // ── Color count header ───────────────────────────────────────────────────
  Widget _buildColorCount(List<Color> colors) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Text(
            '${colors.length} Colors Extracted',
            style: AppTextStyles.headingMedium,
          ),
          const SizedBox(width: 10),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Text(
              'Tap to copy',
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    ),
  );

  // ── Color list ──────────────────────────────────────────────────────────
  Widget _buildColorList(List<Color> colors) => SliverList(
    delegate: SliverChildBuilderDelegate(
          (context, index) => _ColorListItem(
        color: colors[index],
        index: index,
        isExpanded: _expandedIndex == index,
        onTap: () {
          setState(() {
            _expandedIndex =
            _expandedIndex == index ? null : index;
          });
        },
        onCopy: (value, label) => _copyToClipboard(context, value, label),
      ),
      childCount: colors.length,
    ),
  );

  // ── Save bar at bottom ───────────────────────────────────────────────────
  Widget _buildSaveBar(
      BuildContext context,
      List<Color> colors,
      String imagePath,
      ) =>
      BlocBuilder<PaletteBloc, PaletteState>(
        builder: (context, state) {
          final isSaving = state is PaletteLoading;
          final isSaved = state is PaletteSaved;

          return Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving || isSaved
                    ? null
                    : () => _savePalette(context, colors, imagePath),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isSaved ? AppColors.success : AppColors.primary,
                  disabledBackgroundColor: isSaved
                      ? AppColors.success.withOpacity(0.7)
                      : AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        AppConstants.borderRadiusMedium),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.background,
                  ),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSaved
                          ? Icons.check_rounded
                          : Icons.save_rounded,
                      size: 18,
                      color: AppColors.background,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isSaved
                          ? 'Saved!'
                          : 'Save All ${colors.length} Colors',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.background,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  // ── Actions ─────────────────────────────────────────────────────────────
  void _savePalette(
      BuildContext context, List<Color> colors, String imagePath) {
    final palette = PaletteModel(
      id: const Uuid().v4(),
      colorValues: colors.map((c) => c.value).toList(),
      imagePath: imagePath,
      createdAt: DateTime.now(),
    );
    context.read<PaletteBloc>().add(SavePalette(palette));
  }

  void _copyToClipboard(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label copied!'),
          duration: const Duration(seconds: 1),
        ),
      );
  }
}

// ── Color List Item ────────────────────────────────────────────────────────
class _ColorListItem extends StatelessWidget {
  const _ColorListItem({
    required this.color,
    required this.index,
    required this.isExpanded,
    required this.onTap,
    required this.onCopy,
  });

  final Color color;
  final int index;
  final bool isExpanded;
  final VoidCallback onTap;
  final void Function(String value, String label) onCopy;

  @override
  Widget build(BuildContext context) {
    final hex = ColorUtils.toHex(color);
    final rgb = ColorUtils.toRGB(color);
    final hsl = ColorUtils.toHSL(color);
    final css = ColorUtils.toCSSVariable(color, name: 'color-${index + 1}');
    final textColor = ColorUtils.contrastColor(color);
    final isDark = ColorUtils.isDark(color);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animNormal,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
          BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
            color: isExpanded
                ? color.withOpacity(0.5)
                : AppColors.border,
            width: isExpanded ? 1.5 : 1,
          ),
          boxShadow: isExpanded
              ? [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Column(
          children: [
            // ── Main row ──────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Color swatch
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(
                          AppConstants.borderRadiusMedium),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: textColor.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Hex + RGB
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hex, style: AppTextStyles.mono),
                        const SizedBox(height: 4),
                        Text(rgb, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  // Copy hex + expand indicator
                  Row(
                    children: [
                      // Quick copy hex button
                      GestureDetector(
                        onTap: () => onCopy(hex, 'Hex $hex'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            'Copy',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? color.withOpacity(0.9)
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Expand arrow
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: AppConstants.animNormal,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textDisabled,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Expanded detail rows ───────────────
            if (isExpanded) ...[
              Divider(
                  color: AppColors.border, thickness: 1, height: 1),
              _buildFormatRows(hex, rgb, hsl, css),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormatRows(
      String hex, String rgb, String hsl, String css) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Column(
          children: [
            _FormatRow(
              label: 'HEX',
              value: hex,
              onCopy: () => onCopy(hex, 'Hex'),
            ),
            const SizedBox(height: 8),
            _FormatRow(
              label: 'RGB',
              value: rgb,
              onCopy: () => onCopy(rgb, 'RGB'),
            ),
            const SizedBox(height: 8),
            _FormatRow(
              label: 'HSL',
              value: hsl,
              onCopy: () => onCopy(hsl, 'HSL'),
            ),
            const SizedBox(height: 8),
            _FormatRow(
              label: 'CSS',
              value: css,
              onCopy: () => onCopy(css, 'CSS variable'),
            ),
          ],
        ),
      );
}

// ── Format Row ─────────────────────────────────────────────────────────────
class _FormatRow extends StatelessWidget {
  const _FormatRow({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onCopy,
    child: Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius:
        BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Label badge
          Container(
            width: 40,
            padding: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 10),
          // Value
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.mono.copyWith(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Copy icon
          const Icon(
            Icons.copy_rounded,
            size: 14,
            color: AppColors.textDisabled,
          ),
        ],
      ),
    ),
  );
}