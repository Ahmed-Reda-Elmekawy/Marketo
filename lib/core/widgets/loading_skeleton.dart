import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A single pulsing placeholder block.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    this.height = 16,
    this.width = double.infinity,
    this.radius = AppSpacing.radius,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Placeholder grid shown while the catalog loads.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    this.itemCount = 6,
    this.shrinkWrap = false,
    super.key,
  });

  final int itemCount;

  /// True when the skeleton sits inside another scrollable (the Home
  /// page scroll): the grid then sizes to its content and never
  /// scrolls on its own, so the page scroll moves it with the offers.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.60,
      ),
      itemCount: itemCount,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: 0)),
              Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SkeletonBox(height: 12, radius: 4),
                    SizedBox(height: 4),
                    SkeletonBox(height: 12, width: 90, radius: 4),
                    SizedBox(height: 16),
                    SkeletonBox(height: 10, width: 70, radius: 4),
                    SizedBox(height: 12),
                    SkeletonBox(height: 16, width: 120, radius: 6),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Skeleton row list used by orders, addresses and notifications.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    this.itemCount = 3,
    this.height = 132,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    super.key,
  });

  final int itemCount;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) => SkeletonBox(
        height: height,
        radius: AppSpacing.radiusCard,
      ),
    );
  }
}
