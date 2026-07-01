import 'dart:io';

import 'package:flutter/material.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/theme/app_colors.dart';
import 'package:huex/core/theme/app_text_styles.dart';
import 'package:huex/core/utils/color_utils.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';

/// Small horizontal card showing a saved palette in the recent list on Home.
class RecentPaletteCard extends StatelessWidget {
  const RecentPaletteCard({
    super.key,
    required this.palette,
    required this.onTap,
  });

  final PaletteModel palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = palette.colorValues
        .map((v) => Color(v))
        .toList();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: File(palette.imagePath).existsSync()
                  ? Image.file(
                      File(palette.imagePath),
                      width: double.infinity,
                      height: 72,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 72,
                      color: AppColors.surfaceElevated,
                      child: const Icon(
                        Icons.image_not_supported_rounded,
                        color: AppColors.textDisabled,
                        size: 20,
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            // Color swatches row
            Row(
              children: colors
                  .map(
                    (c) => Expanded(
                      child: Container(
                        height: 20,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            // Hex preview of first color
            Text(
              ColorUtils.toHex(colors.first),
              style: AppTextStyles.mono.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
