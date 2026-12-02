import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Paints a gentle shimmer across its [child]. Use with [SkeletonBox] shapes
/// to show the layout of content that is still loading.
class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.shimmer,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.surfaceContainerHigh;
    final highlight = context.colors.surfaceContainerLowest;
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final slide = _controller.value * 3 - 1;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.3, 0.5, 0.7],
              begin: Alignment(slide - 1, -0.3),
              end: Alignment(slide + 1, 0.3),
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}

/// A placeholder block drawn inside a [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    this.height,
    this.borderRadius = Radii.smAll,
    super.key,
  });

  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHigh,
        borderRadius: borderRadius,
      ),
    );
  }
}

/// Skeleton matching the anatomy of an event card.
class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonBox(
          width: Sizes.thumbnail,
          height: Sizes.thumbnail,
          borderRadius: Radii.mdAll,
        ),
        SizedBox(width: Insets.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: Insets.xxxl * 1.5, height: Insets.md),
              SizedBox(height: Insets.sm),
              SkeletonBox(height: Insets.lg),
              SizedBox(height: Insets.xs),
              SkeletonBox(width: Insets.xxxl * 3, height: Insets.lg),
              SizedBox(height: Insets.md),
              SkeletonBox(
                width: Insets.xxxl * 2,
                height: Insets.xl,
                borderRadius: Radii.pillAll,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
