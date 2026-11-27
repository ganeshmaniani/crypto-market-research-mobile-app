import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/chart_point_model.dart';
import '../providers/chart_provider.dart';

class CoinPriceChart extends ConsumerWidget {
  const CoinPriceChart({
    super.key,
    required this.coinId,
  });

  final String coinId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedChartPeriodProvider);
    final chartAsync = ref.watch(selectedCoinChartProvider(coinId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Price Chart',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: ChartPeriod.values.map((period) {
                    final isSelected = period == selectedPeriod;
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(period.label),
                        selected: isSelected,
                        showCheckmark: false,
                        onSelected: (_) {
                          ref
                              .read(selectedChartPeriodProvider.notifier)
                              .selectPeriod(period);
                        },
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                        visualDensity: VisualDensity.compact,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: chartAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(
                                coinChartProvider(
                                  (coinId: coinId, period: selectedPeriod),
                                ).notifier,
                              )
                              .refresh();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (points) {
                  if (points.isEmpty) {
                    return const Center(
                      child: Text(
                        'No chart data available',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return _PriceLineChart(
                    points: points,
                    isIntraday: selectedPeriod == ChartPeriod.oneDay,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceLineChart extends StatelessWidget {
  const _PriceLineChart({
    required this.points,
    required this.isIntraday,
  });

  final List<ChartPoint> points;
  final bool isIntraday;

  @override
  Widget build(BuildContext context) {
    final sorted = List<ChartPoint>.from(points)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final spots = sorted
        .map(
          (point) => FlSpot(
            point.timestamp.millisecondsSinceEpoch.toDouble(),
            point.price,
          ),
        )
        .toList();

    var minY = sorted.first.price;
    var maxY = sorted.first.price;
    for (final point in sorted) {
      if (point.price < minY) minY = point.price;
      if (point.price > maxY) maxY = point.price;
    }

    if (minY == maxY) {
      final padding = minY == 0 ? 1.0 : minY.abs() * 0.02;
      minY -= padding;
      maxY += padding;
    } else {
      final padding = (maxY - minY) * 0.08;
      minY -= padding;
      maxY += padding;
    }

    var minX = spots.first.x;
    var maxX = spots.last.x;
    if (minX == maxX) {
      const oneHourMs = 3600000.0;
      minX -= oneHourMs;
      maxX += oneHourMs;
    }

    final yInterval = (maxY - minY) / 3;
    final xInterval = (maxX - minX) / 3;

    final isPositive = sorted.last.price >= sorted.first.price;
    final lineColor = sorted.length == 1
        ? AppColors.primary
        : (isPositive ? AppColors.positive : AppColors.negative);

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: const Border(
            left: BorderSide(color: AppColors.border),
            bottom: BorderSide(color: AppColors.border),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 64,
              interval: yInterval,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    Formatters.formatCompactPrice(value),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: xInterval,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) {
                final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                return SideTitleWidget(
                  meta: meta,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                  child: Text(
                    Formatters.formatChartAxisDate(
                      date,
                      isIntraday: isIntraday,
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.textPrimary,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final date = DateTime.fromMillisecondsSinceEpoch(
                  spot.x.toInt(),
                );
                return LineTooltipItem(
                  '${Formatters.formatPrice(spot.y)}\n'
                  '${Formatters.formatChartTooltipDate(date)}',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: lineColor,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
      duration: Duration.zero,
    );
  }
}
