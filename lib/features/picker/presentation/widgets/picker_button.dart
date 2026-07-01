import 'package:flutter/material.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/theme/app_colors.dart';
import 'package:huex/core/theme/app_text_styles.dart';

/// Reusable large action button used on the Home/Picker screen.
/// Used for both Camera and Gallery buttons.
class PickerButton extends StatefulWidget {
  const PickerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  State<PickerButton> createState() => _PickerButtonState();
}

class _PickerButtonState extends State<PickerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: AppConstants.animFast,
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          decoration: BoxDecoration(
            color: _pressed
                ? widget.color.withOpacity(0.15)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
            border: Border.all(
              color: _pressed
                  ? widget.color.withOpacity(0.6)
                  : widget.color.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Icon container
              AnimatedContainer(
                duration: AppConstants.animFast,
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(_pressed ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Icon(widget.icon, color: widget.color, size: 24),
              ),
              const SizedBox(width: 16),
              // Labels
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.label, style: AppTextStyles.headingSmall),
                    const SizedBox(height: 2),
                    Text(widget.subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              // Arrow
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: widget.color.withOpacity(0.6),
              ),
            ],
          ),
        ),
      );
}
