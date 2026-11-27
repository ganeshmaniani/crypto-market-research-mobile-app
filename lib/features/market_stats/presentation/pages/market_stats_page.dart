import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/market_stats_model.dart';
import '../providers/market_stats_provider.dart';
import '../widgets/market_stat_card.dart';

class MarketStatsPage extends ConsumerWidget {
  const MarketStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(marketStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Statistics'),
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: statsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 40,
                        color: AppColors.negative,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(marketStatsProvider.notifier).refresh();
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
              ),
              data: (stats) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () =>
                    ref.read(marketStatsProvider.notifier).refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: _MarketStatsContent(stats: stats),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketStatsContent extends StatelessWidget {
  const _MarketStatsContent({required this.stats});

  final MarketStats stats;

  @override
  Widget build(BuildContext context) {
    final change24h = stats.marketCapChangePercentage24hUsd;
    final Color changeColor;
    if (change24h == null) {
      changeColor = AppColors.textSecondary;
    } else if (change24h >= 0) {
      changeColor = AppColors.positive;
    } else {
      changeColor = AppColors.negative;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatPairRow(
          left: MarketStatCard(
            title: 'Total Market Cap',
            value: Formatters.formatCompactCurrency(stats.totalMarketCapUsd),
          ),
          right: MarketStatCard(
            title: '24h Trading Volume',
            value: Formatters.formatCompactCurrency(stats.totalVolume24hUsd),
          ),
        ),
        const SizedBox(height: 12),
        _StatPairRow(
          left: MarketStatCard(
            title: '24h Market Cap Change',
            value: Formatters.formatPercentage(change24h),
            valueColor: changeColor,
          ),
          right: MarketStatCard(
            title: 'BTC Dominance',
            value: Formatters.formatSharePercentage(stats.btcDominance),
          ),
        ),
        const SizedBox(height: 12),
        _StatPairRow(
          left: MarketStatCard(
            title: 'ETH Dominance',
            value: Formatters.formatSharePercentage(stats.ethDominance),
          ),
          right: MarketStatCard(
            title: 'Active Cryptocurrencies',
            value: Formatters.formatInteger(stats.activeCryptocurrencies),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _DetailRow(
                  label: 'Total Markets',
                  value: Formatters.formatInteger(stats.markets),
                ),
                const Divider(height: 20),
                _DetailRow(
                  label: 'Last Updated',
                  value: Formatters.formatDateTime(stats.updatedAt),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatPairRow extends StatelessWidget {
  const _StatPairRow({
    required this.left,
    required this.right,
  });

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
