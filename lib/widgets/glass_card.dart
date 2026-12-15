import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  /// Backdrop blur radius. 10 instead of the earlier 20: the cards look the
  /// same over this app's flat background, and a smaller sigma is markedly
  /// cheaper to render on a low-end GPU.
  final double blurAmount;
  final Color? customColor;
  final Border? customBorder;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.blurAmount = 10,
    this.customColor,
    this.customBorder,
  });

  /// One blur filter per radius, reused by every card on screen instead of
  /// allocating a new one on each build.
  static final Map<double, ImageFilter> _blurFilters = {};

  static ImageFilter _blurFilterFor(double sigma) {
    return _blurFilters.putIfAbsent(
      sigma,
      () => ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fill =
        customColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Colors.black.withValues(alpha: 0.4)
            : AppColors.glassWhite);

    Widget content = Padding(
      padding: padding ?? const EdgeInsets.all(24),
      child: child,
    );

    // A fully opaque fill hides the blurred backdrop completely, so the most
    // expensive part of the card can be skipped without changing the look.
    if (fill.a < 1.0) {
      content = BackdropFilter(
        filter: _blurFilterFor(blurAmount),
        child: content,
      );
    }

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: fill,
        border: customBorder ?? Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.1)
              : AppColors.glassStroke,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withValues(alpha: 0.2)
                : const Color(0xFF003527).withValues(alpha: 0.05),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      ),
    );
  }
}
