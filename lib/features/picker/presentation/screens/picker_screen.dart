import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/constants/app_routes.dart';
import 'package:huex/core/theme/app_colors.dart';
import 'package:huex/core/theme/app_text_styles.dart';
import 'package:huex/features/palette/presentation/bloc/palette_bloc.dart';
import 'package:huex/features/palette/presentation/bloc/palette_event.dart';
import 'package:huex/features/palette/presentation/bloc/palette_state.dart';
import 'package:huex/features/picker/presentation/bloc/picker_bloc.dart';
import 'package:huex/features/picker/presentation/bloc/picker_event.dart';
import 'package:huex/features/picker/presentation/bloc/picker_state.dart';
import 'package:huex/features/picker/presentation/widgets/picker_button.dart';
import 'package:huex/features/picker/presentation/widgets/recent_palette_card.dart';

/// Home screen — entry point of HueX.
/// Shows camera + gallery picker buttons and recent palette history.
class PickerScreen extends StatefulWidget {
  const PickerScreen({super.key});

  @override
  State<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends State<PickerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    // Load history when screen opens
    context.read<PaletteBloc>().add(const LoadHistory());

    // Hero fade + slide animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PickerBloc, PickerState>(
        listener: _onPickerStateChange,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingLarge,
                    vertical: AppConstants.paddingXL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 40),
                      _buildPickerButtons(),
                      const SizedBox(height: 40),
                      _buildRecentPalettes(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  // ── Header ──────────────────────────────────────────────────────────────────
  Widget _buildHeader() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo + app name row
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    'Hx',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(AppConstants.appName,
                  style: AppTextStyles.headingLarge),
            ],
          ),
          const SizedBox(height: 20),
          // Title
          Text(
            'Extract colors\nfrom anything.',
            style: AppTextStyles.displayMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppConstants.appTagline,
            style: AppTextStyles.bodyMedium,
          ),
        ],
      );

  // ── Picker Buttons ───────────────────────────────────────────────────────────
  Widget _buildPickerButtons() =>
      BlocBuilder<PickerBloc, PickerState>(
        builder: (context, state) {
          final isLoading = state is PickerLoading;

          return Column(
            children: [
              // Camera button
              PickerButton(
                icon: Icons.camera_alt_rounded,
                label: 'Camera',
                subtitle: 'Point at any object',
                color: AppColors.primary,
                onTap: isLoading
                    ? () {}
                    : () => context
                        .read<PickerBloc>()
                        .add(const PickImageFromCamera()),
              ),
              const SizedBox(height: 12),
              // Gallery button
              PickerButton(
                icon: Icons.photo_library_rounded,
                label: 'Gallery',
                subtitle: 'Pick an existing image',
                color: AppColors.secondary,
                onTap: isLoading
                    ? () {}
                    : () => context
                        .read<PickerBloc>()
                        .add(const PickImageFromGallery()),
              ),
              // Loading indicator
              if (isLoading) ...[
                const SizedBox(height: 24),
                _buildLoadingIndicator(),
              ],
            ],
          );
        },
      );

  Widget _buildLoadingIndicator() => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Text('Extracting colors…',
                style: AppTextStyles.bodyMedium),
          ],
        ),
      );

  // ── Recent Palettes ──────────────────────────────────────────────────────────
  Widget _buildRecentPalettes() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent', style: AppTextStyles.headingSmall),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.history),
                child: Text(
                  'See all',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BlocBuilder<PaletteBloc, PaletteState>(
            builder: (context, state) {
              if (state is HistoryLoaded && state.palettes.isNotEmpty) {
                return SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.palettes.take(10).length,
                    itemBuilder: (context, index) {
                      final palette = state.palettes[index];
                      return RecentPaletteCard(
                        palette: palette,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.palette,
                          arguments: {
                            'imagePath': palette.imagePath,
                            'colors': palette.colorValues
                                .map((v) => Color(v))
                                .toList(),
                            'readOnly': true,
                          },
                        ),
                      );
                    },
                  ),
                );
              }
              // Empty state
              return _buildEmptyState();
            },
          ),
        ],
      );

  Widget _buildEmptyState() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
            color: AppColors.border,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.palette_outlined,
              size: 36,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 10),
            Text(
              'No palettes yet',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap Camera or Gallery to extract your first palette',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  // ── BLoC Listener ───────────────────────────────────────────────────────────
  void _onPickerStateChange(BuildContext context, PickerState state) {
    if (state is ColorsExtracted) {
      // Navigate to palette screen with extracted data
      Navigator.pushNamed(
        context,
        AppRoutes.palette,
        arguments: {
          'imagePath': state.imagePath,
          'colors': state.colors,
          'readOnly': false,
        },
      );
      // Reset picker so back navigation works correctly
      context.read<PickerBloc>().add(const ResetPicker());
    }

    if (state is PickerError) {
      _showErrorSnackbar(context, state.failure.message);
      context.read<PickerBloc>().add(const ResetPicker());
    }
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: message.contains('Permission')
              ? SnackBarAction(
                  label: 'Settings',
                  textColor: AppColors.primary,
                  onPressed: () {
                    // openAppSettings() can be called here if needed
                  },
                )
              : null,
        ),
      );
  }
}
