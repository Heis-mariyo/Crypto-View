import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

class _ShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _ShimmerBox({this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Midnight Blue shimmer skeleton for the Dashboard screen.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceElevated,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          const _ShimmerBox(height: 84, radius: 16),
          const SizedBox(height: 20),
          const _ShimmerBox(height: 176, radius: 20),
          const SizedBox(height: 24),
          const _ShimmerBox(width: 150, height: 18, radius: 6),
          const SizedBox(height: 12),
          SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) =>
                  const _ShimmerBox(width: 156, height: 138, radius: 18),
            ),
          ),
          const SizedBox(height: 24),
          const _ShimmerBox(height: 38, radius: 20),
          const SizedBox(height: 14),
          for (var i = 0; i < 4; i++) ...[
            const _ShimmerBox(height: 64, radius: 14),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Midnight Blue shimmer skeleton for the Markets asset list.
class MarketListSkeleton extends StatelessWidget {
  const MarketListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceElevated,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        itemCount: 9,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const _ShimmerBox(width: 40, height: 40, radius: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerBox(width: 90, height: 14, radius: 4),
                      SizedBox(height: 6),
                      _ShimmerBox(width: 54, height: 11, radius: 4),
                    ],
                  ),
                ),
                const _ShimmerBox(width: 64, height: 28, radius: 6),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _ShimmerBox(width: 72, height: 14, radius: 4),
                    SizedBox(height: 6),
                    _ShimmerBox(width: 48, height: 11, radius: 4),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Midnight Blue shimmer skeleton for the detail chart area.
class ChartSkeleton extends StatelessWidget {
  const ChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceElevated,
      child: const _ShimmerBox(height: 240, radius: 16),
    );
  }
}
