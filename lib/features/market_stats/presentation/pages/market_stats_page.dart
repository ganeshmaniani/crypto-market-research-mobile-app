import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../data/models/market_stats_model.dart';
import '../providers/market_stats_provider.dart';
import '../widgets/market_stat_card.dart';

class MarketStatsPage extends ConsumerStatefulWidget {
  const MarketStatsPage({super.key});

  @override
  ConsumerState<MarketStatsPage> createState() => _MarketStatsPageState();
}

class _MarketStatsPageState extends ConsumerState<MarketStatsPage> {
  bool _isLoading = true;
  String? _errorMessage;
  MarketStats? _stats;

  @override
  void initState() {
    super.initState();
    _loadMarketStats();
  }

  Future<void> _loadMarketStats({bool showLoader = true}) async {
    setState(() {
      if (showLoader) {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final useCase = ref.read(getMarketStatsUseCaseProvider);
      final data = await useCase();
      if (!mounted) return;
      setState(() {
        _stats = data;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Statistics'),
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final stats = _stats;
    if (_errorMessage != null || stats == null) {
      return ErrorRetryView(
        message: _errorMessage ?? 'Unable to load market statistics.',
        onRetry: _loadMarketStats,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _loadMarketStats(showLoader: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: _MarketStatsContent(stats: stats),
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
