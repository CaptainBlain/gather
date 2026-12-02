import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Presents the app in a phone width column on wide windows, such as the web
/// demo in a desktop browser.
///
/// Narrow windows (phones, or a narrow browser) get the app edge to edge as
/// usual. On wide ones the app sits in a rounded column on a soft backdrop,
/// with a short introduction beside it when there is room. The app below
/// sees a phone sized [MediaQuery], so layouts, sheets and snack bars behave
/// exactly as they do on a phone and stay inside the column.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({required this.child, this.enabled = true, super.key});

  /// The app, usually the router's navigator.
  final Widget child;

  /// When false the frame is never drawn, whatever the window size.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!enabled || media.size.width < Sizes.phoneFrameBreakpoint) {
      return child;
    }

    final showIntro = media.size.width >= Sizes.phoneFrameIntroBreakpoint;
    final height = math.min(
      media.size.height - Insets.xxl * 2,
      Sizes.phoneFrameMaxHeight,
    );
    final frameSize = Size(Sizes.phoneFrameWidth, height);

    final phone = Container(
      key: const ValueKey('phone-frame'),
      width: frameSize.width,
      height: frameSize.height,
      decoration: BoxDecoration(
        borderRadius: Radii.xlAll,
        boxShadow: context.palette.shadowLg,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: Radii.xlAll,
        child: MediaQuery(
          data: media.copyWith(
            size: frameSize,
            padding: EdgeInsets.zero,
            viewPadding: EdgeInsets.zero,
            viewInsets: EdgeInsets.zero,
          ),
          child: child,
        ),
      ),
    );

    return _Backdrop(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Insets.xxl),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIntro) ...[
                const _Intro(),
                const SizedBox(width: Insets.xxxl * 2),
              ],
              phone,
            ],
          ),
        ),
      ),
    );
  }
}

/// Warm surface with two soft glows in the brand and secondary colours.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget glow(Color color, Alignment alignment) => Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: alignment,
            radius: 1.1,
            colors: [
              color.withValues(alpha: Opacities.soft),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Stack(
        children: [
          glow(colors.primary, Alignment.topLeft),
          glow(colors.secondary, Alignment.bottomRight),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// A short note on what the demo is, shown beside the phone on wide screens.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    return SizedBox(
      width: Sizes.phoneFrameIntroWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GATHER',
            style: text.labelSmall?.copyWith(
              color: colors.primary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: Insets.sm),
          Text('Find your people', style: text.displaySmall),
          const SizedBox(height: Insets.lg),
          Text(
            'Discover, map and book local run clubs, supper clubs, pottery '
            'classes and more across four UK cities. This is the same Flutter '
            'app that runs on iOS and Android, built for the web.',
            style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: Insets.xl),
          Text(
            'Events are illustrative and payments run in test mode, so no '
            'money is taken.',
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: Insets.sm),
          Text(
            'Source: github.com/CaptainBlain/gather',
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
