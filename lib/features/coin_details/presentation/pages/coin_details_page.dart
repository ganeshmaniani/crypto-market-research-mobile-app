import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/coin_avatar.dart';
import '../../../watchlist/presentation/providers/watchlist_provider.dart';
import '../../data/models/coin_detail_model.dart';
import '../providers/chart_provider.dart';
import '../providers/coin_detail_provider.dart';
import '../widgets/coin_market_info.dart';
import '../widgets/coin_price_chart.dart';

class CoinDetailsPage extends ConsumerWidget {
  const CoinDetailsPage({
    super.key,
    required this.coinId,
  });

  final String coinId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(coinDetailProvider(coinId));
    final appBarTitle = detailAsync.value?.name ?? 'Coin Details';

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          _DetailsWatchlistButton(coinId: coinId),
        ],
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: detailAsync.when(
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
                          ref
                              .read(coinDetailProvider(coinId).notifier)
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
              ),
              data: (detail) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () {
                  final period = ref.read(selectedChartPeriodProvider);
                  return Future.wait([
                    ref.read(coinDetailProvider(coinId).notifier).refresh(),
                    ref
                        .read(
                          coinChartProvider(
                            (coinId: coinId, period: period),
                          ).notifier,
                        )
                        .refresh(),
                  ]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CoinDetailsHeader(detail: detail),
                      const SizedBox(height: 16),
                      CoinPriceChart(coinId: coinId),
                      const SizedBox(height: 16),
                      CoinMarketInfo(detail: detail),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
