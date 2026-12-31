import 'package:material_ui/material_ui.dart';

import '../theme/app-theme.dart';

/// Visual hierarchy options for [AppButton].
enum AppButtonVariant { primary, tonal, outlined, text }

/// Reusable Material 3 button with consistent Volentra sizing, rounded corners,
/// optional leading icon, and built-in loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = AppSpacing.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final spinnerColor = switch (variant) {
      AppButtonVariant.primary => colors.onPrimary,
      AppButtonVariant.tonal => colors.onSecondaryContainer,
      AppButtonVariant.outlined || AppButtonVariant.text => colors.primary,
    };

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: spinnerColor,
            ),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : Text(label);

    final minSize = Size(fullWidth ? double.infinity : 0, height);
    final shape = AppRadii.shapeMd;

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            shape: shape,
            padding: AppSpacing.buttonPadding,
          ),
          child: child,
        ),
      AppButtonVariant.tonal => FilledButton.tonal(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            shape: shape,
            padding: AppSpacing.buttonPadding,
          ),
          child: child,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: minSize,
            shape: shape,
            padding: AppSpacing.buttonPadding,
          ),
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            minimumSize: minSize,
            shape: shape,
            padding: AppSpacing.buttonPadding,
          ),
          child: child,
        ),
    };
  }
}
