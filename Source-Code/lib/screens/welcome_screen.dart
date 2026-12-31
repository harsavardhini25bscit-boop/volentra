import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app-theme.dart';

/// Civic-response welcome screen featuring Volentra branding, a custom vector
/// shield illustration, mission tagline, and Log in / Register actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.onLogin,
    this.onRegister,
  });

  /// Invoked when the user taps the **Log in** button.
  final VoidCallback? onLogin;

  /// Invoked when the user taps the **Register** button.
  final VoidCallback? onRegister;

  void _handleFallback(BuildContext context, String action) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$action screen coming soon.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final heroSurfaceTop = isDark
        ? colors.surfaceContainerLow
        : colors.primaryContainer.withValues(alpha: 0.38);
    final heroSurfaceBottom = theme.scaffoldBackgroundColor;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.52, 1.0],
            colors: [
              heroSurfaceTop,
              heroSurfaceBottom,
              heroSurfaceBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxContentWidth = 460.0;
              final illustrationSize = math
                  .min(constraints.maxWidth * 0.62, 260.0)
                  .clamp(180.0, 260.0);

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - (AppSpacing.lg * 2),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top brand header
                          _VolentraBrandHeader(
                            colors: colors,
                            textTheme: textTheme,
                            semantic: semantic,
                          ),

                          // Shield illustration & messaging
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xxl,
                            ),
                            child: Column(
                              children: [
                                Semantics(
                                  image: true,
                                  label:
                                      'Volentra civic-response shield illustration',
                                  child: SizedBox(
                                    width: illustrationSize,
                                    height: illustrationSize,
                                    child: CustomPaint(
                                      painter: _VolentraShieldPainter(
                                        colorScheme: colors,
                                        semanticColors: semantic,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxl),
                                Text(
                                  'Ready when your\ncommunity needs you.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.displaySmall?.copyWith(
                                    color: colors.onSurface,
                                    height: 1.14,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Coordinate local volunteers, verify urgent '
                                  'alerts, and respond faster together — all '
                                  'from one trusted civic hub.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                _TrustHighlights(
                                  colors: colors,
                                  textTheme: textTheme,
                                  semantic: semantic,
                                ),
                              ],
                            ),
                          ),

                          // Primary auth actions + footnote
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FilledButton.icon(
                                onPressed: onRegister ??
                                    () => _handleFallback(context, 'Register'),
                                icon: const Icon(Icons.person_add_alt_1_rounded),
                                label: const Text('Register'),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              OutlinedButton.icon(
                                onPressed: onLogin ??
                                    () => _handleFallback(context, 'Log in'),
                                icon: const Icon(Icons.login_rounded),
                                label: const Text('Log in'),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 14,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      'Trusted local coordination · Privacy-first',
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VolentraBrandHeader extends StatelessWidget {
  const _VolentraBrandHeader({
    required this.colors,
    required this.textTheme,
    required this.semantic,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.primary, colors.secondary],
            ),
            borderRadius: AppRadii.borderMd,
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Volentra',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: colors.onSurface,
                ),
              ),
              Text(
                'Civic Response Network',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.xs + 1,
          ),
          decoration: BoxDecoration(
            color: semantic.successContainer,
            borderRadius: AppRadii.borderPill,
            border: Border.all(
              color: semantic.success.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: semantic.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                'Ready',
                style: textTheme.labelSmall?.copyWith(
                  color: semantic.onSuccessContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrustHighlights extends StatelessWidget {
  const _TrustHighlights({
    required this.colors,
    required this.textTheme,
    required this.semantic,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _HighlightPill(
          icon: Icons.bolt_rounded,
          label: 'Rapid alerts',
          accent: semantic.warning,
          colors: colors,
          textTheme: textTheme,
        ),
        _HighlightPill(
          icon: Icons.verified_rounded,
          label: 'Verified teams',
          accent: colors.secondary,
          colors: colors,
          textTheme: textTheme,
        ),
        _HighlightPill(
          icon: Icons.location_on_rounded,
          label: 'Local coverage',
          accent: colors.primary,
          colors: colors,
          textTheme: textTheme,
        ),
      ],
    );
  }
}

class _HighlightPill extends StatelessWidget {
  const _HighlightPill({
    required this.icon,
    required this.label,
    required this.accent,
    required this.colors,
    required this.textTheme,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm - 1,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadii.borderPill,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom vector shield emblem illustrating civic protection and rapid response.
class _VolentraShieldPainter extends CustomPainter {
  const _VolentraShieldPainter({
    required this.colorScheme,
    required this.semanticColors,
    required this.isDark,
  });

  final ColorScheme colorScheme;
  final VolentraSemanticColors semanticColors;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2;

    // Soft outer atmospheric halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          colorScheme.secondary.withValues(alpha: isDark ? 0.22 : 0.16),
          colorScheme.primary.withValues(alpha: isDark ? 0.10 : 0.06),
          Colors.transparent,
        ],
        stops: const [0.25, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius));
    canvas.drawCircle(center, baseRadius, haloPaint);

    // Concentric civic dispatch radar rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.14);
    canvas.drawCircle(center, baseRadius * 0.90, ringPaint);
    canvas.drawCircle(
      center,
      baseRadius * 0.72,
      ringPaint..color = colorScheme.secondary.withValues(alpha: isDark ? 0.28 : 0.18),
    );

    // Inner soft disc behind shield
    final discPaint = Paint()
      ..color = isDark
          ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.7)
          : colorScheme.surfaceContainerLowest.withValues(alpha: 0.9);
    canvas.drawCircle(center, baseRadius * 0.58, discPaint);

    // Orbiting responder node dots
    _drawNode(
      canvas,
      Offset(center.dx - baseRadius * 0.62, center.dy - baseRadius * 0.36),
      baseRadius * 0.045,
      colorScheme.secondary,
    );
    _drawNode(
      canvas,
      Offset(center.dx + baseRadius * 0.64, center.dy - baseRadius * 0.24),
      baseRadius * 0.05,
      semanticColors.warning,
    );
    _drawNode(
      canvas,
      Offset(center.dx + baseRadius * 0.52, center.dy + baseRadius * 0.50),
      baseRadius * 0.04,
      colorScheme.primary,
    );
    _drawNode(
      canvas,
      Offset(center.dx - baseRadius * 0.56, center.dy + baseRadius * 0.42),
      baseRadius * 0.036,
      semanticColors.success,
    );

    // Shield geometry
    final shieldWidth = baseRadius * 0.98;
    final shieldHeight = baseRadius * 1.16;
    final shieldTop = center.dy - shieldHeight * 0.49;
    final shieldBottom = shieldTop + shieldHeight;
    final halfW = shieldWidth / 2;

    final shieldPath = _buildShieldPath(
      centerX: center.dx,
      top: shieldTop,
      bottom: shieldBottom,
      halfWidth: halfW,
    );

    // Grounded drop shadow
    canvas.drawShadow(
      shieldPath.shift(const Offset(0, 6)),
      colorScheme.primary.withValues(alpha: isDark ? 0.45 : 0.32),
      18,
      false,
    );

    // Primary shield fill gradient (civic navy -> action teal)
    final shieldRect = Rect.fromLTRB(
      center.dx - halfW,
      shieldTop,
      center.dx + halfW,
      shieldBottom,
    );
    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [const Color(0xFF1D5477), const Color(0xFF0F766E)]
            : [colorScheme.primary, colorScheme.secondary],
      ).createShader(shieldRect);
    canvas.drawPath(shieldPath, shieldPaint);

    // Subtle right-half facet for crisp architectural depth
    canvas.save();
    canvas.clipPath(shieldPath);
    final facetPaint = Paint()..color = Colors.white.withValues(alpha: 0.07);
    canvas.drawRect(
      Rect.fromLTRB(center.dx, shieldTop, center.dx + halfW, shieldBottom),
      facetPaint,
    );

    // Top diagonal sheen
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTRB(
          center.dx - halfW,
          shieldTop,
          center.dx + halfW,
          shieldTop + shieldHeight * 0.48,
        ),
      );
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx - halfW,
        shieldTop,
        center.dx + halfW,
        shieldTop + shieldHeight * 0.48,
      ),
      sheenPaint,
    );
    canvas.restore();

    // Inner inset shield stroke
    final innerPath = _buildShieldPath(
      centerX: center.dx,
      top: shieldTop + shieldHeight * 0.085,
      bottom: shieldBottom - shieldHeight * 0.105,
      halfWidth: halfW * 0.80,
    );
    final innerBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.white.withValues(alpha: 0.34);
    canvas.drawPath(innerPath, innerBorderPaint);

    // Crisp outer rim stroke
    final outerBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = Colors.white.withValues(alpha: 0.65);
    canvas.drawPath(shieldPath, outerBorderPaint);

    // Central verified check + subtle circular medallion
    final emblemCenter = Offset(center.dx, shieldTop + shieldHeight * 0.45);
    final medallionRadius = baseRadius * 0.21;
    canvas.drawCircle(
      emblemCenter,
      medallionRadius,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      emblemCenter,
      medallionRadius * 0.78,
      Paint()..color = Colors.white,
    );

    final checkPath = Path()
      ..moveTo(
        emblemCenter.dx - medallionRadius * 0.34,
        emblemCenter.dy + medallionRadius * 0.02,
      )
      ..lineTo(
        emblemCenter.dx - medallionRadius * 0.08,
        emblemCenter.dy + medallionRadius * 0.28,
      )
      ..lineTo(
        emblemCenter.dx + medallionRadius * 0.36,
        emblemCenter.dy - medallionRadius * 0.24,
      );

    final checkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.2, baseRadius * 0.036)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = isDark ? const Color(0xFF0F766E) : colorScheme.primary;
    canvas.drawPath(checkPath, checkPaint);

    // Small signal arc bars at top of shield interior
    final pulsePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.52);
    final pulseCenter = Offset(center.dx, emblemCenter.dy);
    canvas.drawArc(
      Rect.fromCircle(center: pulseCenter, radius: medallionRadius * 1.32),
      -math.pi * 0.72,
      math.pi * 0.44,
      false,
      pulsePaint,
    );
  }

  Path _buildShieldPath({
    required double centerX,
    required double top,
    required double bottom,
    required double halfWidth,
  }) {
    final height = bottom - top;
    final shoulderY = top + height * 0.13;
    final curveStartY = top + height * 0.50;

    return Path()
      ..moveTo(centerX, top)
      ..quadraticBezierTo(
        centerX + halfWidth * 0.48,
        top + height * 0.08,
        centerX + halfWidth,
        shoulderY,
      )
      ..lineTo(centerX + halfWidth * 0.96, curveStartY)
      ..cubicTo(
        centerX + halfWidth * 0.90,
        top + height * 0.78,
        centerX + halfWidth * 0.42,
        top + height * 0.92,
        centerX,
        bottom,
      )
      ..cubicTo(
        centerX - halfWidth * 0.42,
        top + height * 0.92,
        centerX - halfWidth * 0.90,
        top + height * 0.78,
        centerX - halfWidth * 0.96,
        curveStartY,
      )
      ..lineTo(centerX - halfWidth, shoulderY)
      ..quadraticBezierTo(
        centerX - halfWidth * 0.48,
        top + height * 0.08,
        centerX,
        top,
      )
      ..close();
  }

  void _drawNode(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius * 1.75,
      Paint()..color = color.withValues(alpha: isDark ? 0.25 : 0.18),
    );
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = isDark ? colorScheme.surface : Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _VolentraShieldPainter oldDelegate) {
    return oldDelegate.colorScheme != colorScheme ||
        oldDelegate.semanticColors != semanticColors ||
        oldDelegate.isDark != isDark;
  }
}
