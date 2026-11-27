import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/coin_avatar.dart';
import '../../../watchlist/presentation/providers/watchlist_provider.dart';
import '../../data/models/coin_model.dart';

class CoinListItem extends StatelessWidget {
  const CoinListItem({
    super.key,
    required this.coin,
    this.onTap,
  });

  final Coin coin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final change24h = coin.priceChangePercentage24h;
    final Color changeColor;
    if (change24h == null) {
      changeColor = AppColors.textSecondary;
    } else if (change24h >= 0) {
      changeColor = AppColors.positive;
    } else {
      changeColor = AppColors.negative;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CoinAvatar(
              imageUrl: coin.image,
              symbol: coin.symbol,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${coin.symbol} · MCap ${Formatters.formatCompactCurrency(coin.marketCap)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.formatPrice(coin.currentPrice),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.formatPercentage(change24h),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: changeColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            _WatchlistBookmarkButton(coinId: coin.id),
          ],
        ),
      ),
    );
  }
}

class _WatchlistBookmarkButton extends ConsumerWidget {
  const _WatchlistBookmarkButton({required this.coinId});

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
