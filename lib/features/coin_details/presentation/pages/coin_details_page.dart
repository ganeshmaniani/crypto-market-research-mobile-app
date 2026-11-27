import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/coin_avatar.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../watchlist/presentation/providers/watchlist_provider.dart';
import '../../data/models/chart_point_model.dart';
import '../../data/models/coin_detail_model.dart';
import '../providers/chart_provider.dart';
import '../providers/coin_detail_provider.dart';
import '../widgets/coin_market_info.dart';
import '../widgets/coin_price_chart.dart';

class CoinDetailsPage extends ConsumerStatefulWidget {
  const CoinDetailsPage({
    super.key,
    required this.coinId,
  });

  final String coinId;

  @override
  ConsumerState<CoinDetailsPage> createState() => _CoinDetailsPageState();
}

class _CoinDetailsPageState extends ConsumerState<CoinDetailsPage> {
  bool _isLoading = true;
  String? _errorMessage;
  CoinDetail? _detail;

  ChartPeriod _selectedPeriod = ChartPeriod.sevenDays;
  bool _isChartLoading = true;
  String? _chartErrorMessage;
  List<ChartPoint> _chartPoints = const [];
  int _chartRequestId = 0;

  @override
  void initState() {
    super.initState();
    if (widget.coinId.trim().isNotEmpty) {
      _loadCoinDetail();
      _loadChart();
      Future<void>.microtask(
        () => ref.read(watchlistProvider.notifier).loadWatchlist(),
      );
    } else {
      _isLoading = false;
      _isChartLoading = false;
      _errorMessage = 'Coin ID is missing.';
    }
  }

  Future<void> _loadCoinDetail({bool showLoader = true}) async {
    setState(() {
      if (showLoader) {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final useCase = ref.read(getCoinDetailUseCaseProvider);
      final data = await useCase(widget.coinId);
      if (!mounted) return;
      setState(() {
        _detail = data;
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

  Future<void> _loadChart({bool showLoader = true}) async {
    final requestId = ++_chartRequestId;
    setState(() {
      if (showLoader) {
        _isChartLoading = true;
      }
      _chartErrorMessage = null;
    });

    try {
      final useCase = ref.read(getCoinChartUseCaseProvider);
      final data = await useCase(
        widget.coinId,
        days: _selectedPeriod.days,
      );
      if (!mounted || requestId != _chartRequestId) return;
      setState(() {
        _chartPoints = data;
        _isChartLoading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _chartRequestId) return;
      setState(() {
        _isChartLoading = false;
        _chartErrorMessage = error.toString();
      });
    }
  }

  void _onSelectPeriod(ChartPeriod period) {
    if (period == _selectedPeriod && _chartErrorMessage == null) return;
    setState(() {
      _selectedPeriod = period;
    });
    _loadChart();
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final appBarTitle = detail?.name ?? 'Coin Details';

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          _DetailsWatchlistButton(coinId: widget.coinId),
        ],
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: _buildBody(detail),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(CoinDetail? detail) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null || detail == null) {
      return ErrorRetryView(
        message: _errorMessage ?? 'Unable to load coin details.',
        onRetry: _loadCoinDetail,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => Future.wait([
        _loadCoinDetail(showLoader: false),
        _loadChart(showLoader: false),
      ]),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CoinDetailsHeader(detail: detail),
            const SizedBox(height: 16),
            CoinPriceChart(
              selectedPeriod: _selectedPeriod,
              isLoading: _isChartLoading,
              errorMessage: _chartErrorMessage,
              points: _chartPoints,
              onSelectPeriod: _onSelectPeriod,
              onRetry: _loadChart,
            ),
            const SizedBox(height: 16),
            CoinMarketInfo(detail: detail),
          ],
        ),
      ),
    );
  }
}

class _CoinDetailsHeader extends StatelessWidget {
  const _CoinDetailsHeader({required this.detail});

  final CoinDetail detail;

  @override
  Widget build(BuildContext context) {
    final change24h = detail.priceChangePercentage24h;
    final Color changeColor;
    if (change24h == null) {
      changeColor = AppColors.textSecondary;
    } else if (change24h >= 0) {
      changeColor = AppColors.positive;
    } else {
      changeColor = AppColors.negative;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CoinAvatar(
                  imageUrl: detail.image,
                  symbol: detail.symbol,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              detail.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (detail.marketCapRank != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.badgeBackground,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                '#${detail.marketCapRank}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail.symbol,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  Formatters.formatPrice(detail.currentPrice),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${Formatters.formatPercentage(change24h)} (24h)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: changeColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsWatchlistButton extends ConsumerWidget {
  const _DetailsWatchlistButton({required this.coinId});

  final String coinId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWatchlisted = ref.watch(isCoinWatchlistedProvider(coinId));

    return IconButton(
      tooltip: isWatchlisted ? 'Remove from watchlist' : 'Add to watchlist',
      onPressed: () {
        ref.read(watchlistProvider.notifier).toggleCoin(coinId);
      },
      icon: Icon(
        isWatchlisted ? Icons.bookmark : Icons.bookmark_border,
        color: isWatchlisted ? AppColors.primary : AppColors.textSecondary,
      ),
    );
  }
}
