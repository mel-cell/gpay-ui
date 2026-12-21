import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';

/// Drives a smooth horizontal shimmer sweep across descendant [SkeletonBox]es.
class ShimmerScope extends StatefulWidget {
  const ShimmerScope({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1150),
  });

  final Widget child;
  final Duration duration;

  @override
  State<ShimmerScope> createState() => _ShimmerScopeState();
}

class _ShimmerScopeState extends State<ShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final slide = (_controller.value * 2.4) - 1.2;
      return ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment(slide - 0.65, -0.15),
          end: Alignment(slide + 0.65, 0.15),
          colors: const [
            AppColors.skeletonBase,
            AppColors.skeletonHighlight,
            AppColors.skeletonBase,
          ],
          stops: const [0.15, 0.5, 0.85],
        ).createShader(bounds),
        child: child,
      );
    },
  );
}

/// Crisp rounded skeleton placeholder block using strict `AppColors` tokens.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.skeletonBase,
      shape: shape,
      borderRadius: shape == BoxShape.circle
          ? null
          : BorderRadius.circular(radius),
    ),
  );
}

/// Full Keuangan data-area skeleton matching the GoPay Merchant loading state.
class KeuanganSkeletonBody extends StatelessWidget {
  const KeuanganSkeletonBody({super.key});

  @override
  Widget build(BuildContext context) => ShimmerScope(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 146, height: 17, radius: 6),
              const SizedBox(height: 8),
              const SkeletonBox(width: 248, height: 12, radius: 6),
              const SizedBox(height: 14),
              Row(
                children: const [
                  SkeletonBox(width: 72, height: 34, radius: 18),
                  SizedBox(width: 8),
                  SkeletonBox(width: 64, height: 34, radius: 18),
                  SizedBox(width: 8),
                  SkeletonBox(width: 76, height: 34, radius: 18),
                  SizedBox(width: 8),
                  Expanded(child: SkeletonBox(height: 34, radius: 18)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SkeletonBox(
                    width: 34,
                    height: 34,
                    shape: BoxShape.circle,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        SkeletonBox(width: 56, height: 12, radius: 6),
                        SizedBox(height: 6),
                        SkeletonBox(width: 92, height: 14, radius: 6),
                      ],
                    ),
                  ),
                  const SkeletonBox(
                    width: 34,
                    height: 34,
                    shape: BoxShape.circle,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const KeuanganCardSkeleton(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(height: 6, color: AppColors.sectionBand),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  SkeletonBox(width: 76, height: 34, radius: 18),
                  SizedBox(width: 8),
                  SkeletonBox(width: 88, height: 34, radius: 18),
                  SizedBox(width: 8),
                  SkeletonBox(width: 66, height: 34, radius: 18),
                ],
              ),
              const SizedBox(height: 14),
              const AktivitasCardSkeleton(),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Skeleton placeholder matching the `Pendapatan QRIS` breakdown card.
class KeuanganCardSkeleton extends StatelessWidget {
  const KeuanganCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            SkeletonBox(width: 132, height: 16, radius: 6),
            Spacer(),
            SkeletonBox(width: 82, height: 26, radius: 14),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: const [
            SkeletonBox(width: 22, height: 22, shape: BoxShape.circle),
            SizedBox(width: 9),
            SkeletonBox(width: 120, height: 13, radius: 6),
          ],
        ),
        const SizedBox(height: 12),
        const _SkeletonLineRow(leftWidth: 112, rightWidth: 46),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, thickness: 1, color: AppColors.line),
        ),
        Row(
          children: const [
            SkeletonBox(width: 22, height: 22, shape: BoxShape.circle),
            SizedBox(width: 9),
            SkeletonBox(width: 84, height: 13, radius: 6),
          ],
        ),
        const SizedBox(height: 12),
        const _SkeletonLineRow(leftWidth: 48, rightWidth: 40),
        const SizedBox(height: 10),
        const _SkeletonLineRow(leftWidth: 56, rightWidth: 40),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, thickness: 1, color: AppColors.line),
        ),
        const _SkeletonLineRow(leftWidth: 124, rightWidth: 54),
      ],
    ),
  );
}

/// Skeleton placeholder matching the `Aktivitas terakhir` card.
class AktivitasCardSkeleton extends StatelessWidget {
  const AktivitasCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(
            children: const [
              SkeletonBox(width: 128, height: 16, radius: 6),
              Spacer(),
              SkeletonBox(width: 92, height: 28, radius: 14),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              SkeletonBox(width: 72, height: 30, radius: 15),
              SizedBox(height: 28),
              Center(child: SkeletonBox(width: 184, height: 13, radius: 6)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Compact skeleton card shown on Beranda during pull-to-refresh.
class HomeServiceGridSkeleton extends StatelessWidget {
  const HomeServiceGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ShimmerScope(
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      child: Column(
        children: List.generate(
          2,
          (rowIdx) => Padding(
            padding: EdgeInsets.only(top: rowIdx == 0 ? 0 : 16),
            child: Row(
              children: List.generate(
                4,
                (_) => Expanded(
                  child: Column(
                    children: const [
                      SkeletonBox(width: 56, height: 56, radius: 16),
                      SizedBox(height: 8),
                      SkeletonBox(width: 48, height: 10, radius: 5),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SkeletonLineRow extends StatelessWidget {
  const _SkeletonLineRow({required this.leftWidth, required this.rightWidth});

  final double leftWidth;
  final double rightWidth;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SkeletonBox(width: leftWidth, height: 12, radius: 6),
      const Spacer(),
      SkeletonBox(width: rightWidth, height: 12, radius: 6),
    ],
  );
}
