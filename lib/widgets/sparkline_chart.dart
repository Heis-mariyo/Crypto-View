import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Minimalist 7-day sparkline chart powered by fl_chart.
class SparklineChart extends StatelessWidget {
  final List<double> prices;
  final bool isPositive;
  final double strokeWidth;
  final bool showArea;

  const SparklineChart({
    super.key,
    required this.prices,
    required this.isPositive,
    this.strokeWidth = 1.8,
    this.showArea = true,
  });

  @override
  Widget build(BuildContext context) {
    if (prices.length < 2) {
      return Center(
        child: Container(
          height: 1.5,
          decoration: BoxDecoration(
            color: AppColors.borderStrong,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }

    // Downsample to ~28 points for crisp rendering and low layout cost.
    final sampled = _downsample(prices, 28);
    var minVal = sampled.first;
    var maxVal = sampled.first;
    for (final v in sampled) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }

    final range = maxVal - minVal;
    final padding = range == 0
        ? (minVal == 0 ? 1.0 : minVal * 0.02)
        : range * 0.12;
    final lineColor = isPositive ? AppColors.positive : AppColors.negative;

    final spots = <FlSpot>[
      for (var i = 0; i < sampled.length; i++) FlSpot(i.toDouble(), sampled[i]),
    ];

    return IgnorePointer(
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (sampled.length - 1).toDouble(),
          minY: minVal - padding,
          maxY: maxVal + padding,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.28,
              color: lineColor,
              barWidth: strokeWidth,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: showArea,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.20),
                    lineColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 220),
      ),
    );
  }

  List<double> _downsample(List<double> input, int targetCount) {
    if (input.length <= targetCount) return input;
    final step = (input.length - 1) / (targetCount - 1);
    return List<double>.generate(targetCount, (i) {
      final index = (i * step).round().clamp(0, input.length - 1);
      return input[index];
    }, growable: false);
  }
}
