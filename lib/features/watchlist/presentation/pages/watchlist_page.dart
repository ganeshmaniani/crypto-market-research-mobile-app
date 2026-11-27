import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../coin_details/presentation/pages/coin_details_page.dart';
import '../../../markets/data/models/coin_model.dart';
import '../../../markets/presentation/providers/coins_provider.dart';
import '../../../markets/presentation/widgets/coin_list_item.dart';
import '../providers/watchlist_provider.dart';

class WatchlistPage extends ConsumerStatefulWidget {
  const WatchlistPage({super.key});

  @override
  ConsumerState<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends ConsumerState<WatchlistPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Coin> _allCoins = const [];

  @override
  void initState() {
    super.initState();
    _loadWatchlistCoins();
  }

  Future<void> _loadWatchlistCoins({bool showLoader = true}) async {
    setState(() {
      if (showLoader) {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      await ref
          .read(watchlistProvider.notifier)
          .loadWatchlist(forceRefresh: !showLoader);
      final useCase = ref.read(getCoinsUseCaseProvider);
      final data = await useCase();
      if (!mounted) return;
      setState(() {
        _allCoins = data;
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
    final savedIds = ref.watch(watchlistProvider);
    final savedIdSet = savedIds.toSet();
    final coins =
        _allCoins.where((coin) => savedIdSet.contains(coin.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: _buildBody(coins, savedIds),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<Coin> coins, List<String> savedIds) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ErrorRetryView(
        message: _errorMessage!,
        onRetry: _loadWatchlistCoins,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _loadWatchlistCoins(showLoader: false),
      child: coins.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 100),
                const Icon(
                  Icons.bookmark_border,
                  size: 40,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    savedIds.isEmpty
                        ? 'Your watchlist is empty'
                        : 'No watchlisted coins available',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    savedIds.isEmpty
                        ? 'Tap the bookmark icon on any coin to save it here.'
                        : 'Pull down to refresh market data.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: coins.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final coin = coins[index];
                return CoinListItem(
                  coin: coin,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CoinDetailsPage(coinId: coin.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
