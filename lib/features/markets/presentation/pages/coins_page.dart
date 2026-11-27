import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../coin_details/presentation/pages/coin_details_page.dart';
import '../../../watchlist/presentation/providers/watchlist_provider.dart';
import '../../data/models/coin_model.dart';
import '../providers/coins_provider.dart';
import '../widgets/coin_list_item.dart';

class CoinsPage extends ConsumerStatefulWidget {
  const CoinsPage({super.key});

  @override
  ConsumerState<CoinsPage> createState() => _CoinsPageState();
}

class _CoinsPageState extends ConsumerState<CoinsPage> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<Coin> _coins = const [];

  String _query = '';
  CoinFilterOption _filterBy = CoinFilterOption.all;
  CoinSortOption _sortBy = CoinSortOption.marketCap;
  bool _ascending = false;

  @override
  void initState() {
    super.initState();
    _loadCoins();
    Future<void>.microtask(
      () => ref.read(watchlistProvider.notifier).loadWatchlist(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCoins({bool showLoader = true}) async {
    setState(() {
      if (showLoader) {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final useCase = ref.read(getCoinsUseCaseProvider);
      final data = await useCase();
      if (!mounted) return;
      setState(() {
        _coins = data;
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

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  void _resetAllFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filterBy = CoinFilterOption.all;
      _sortBy = CoinSortOption.marketCap;
      _ascending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters =
        _query.isNotEmpty || _filterBy != CoinFilterOption.all;
    final filteredCoins = filterAndSortCoins(
      _coins,
      query: _query,
      filterBy: _filterBy,
      sortBy: _sortBy,
      ascending: _ascending,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Market'),
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or symbol',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clearSearch,
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          _FilterBar(
            selectedFilter: _filterBy,
            onSelectFilter: (option) {
              setState(() {
                _filterBy = option;
              });
            },
          ),
          _SortBar(
            selectedSort: _sortBy,
            ascending: _ascending,
            onSelectSort: (option) {
              setState(() {
                _sortBy = option;
              });
            },
            onToggleDirection: () {
              setState(() {
                _ascending = !_ascending;
              });
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildBody(filteredCoins, hasActiveFilters),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<Coin> coins, bool hasActiveFilters) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ErrorRetryView(
        message: _errorMessage!,
        onRetry: _loadCoins,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _loadCoins(showLoader: false),
      child: coins.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 100),
                const Center(
                  child: Text(
                    'No coins found',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (hasActiveFilters) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _resetAllFilters,
                      child: const Text('Clear filters'),
                    ),
                  ),
                ],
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedFilter,
    required this.onSelectFilter,
  });

  final CoinFilterOption selectedFilter;
  final ValueChanged<CoinFilterOption> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          const Text(
            'Filter:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _OptionChip(
                    label: 'All',
                    isSelected: selectedFilter == CoinFilterOption.all,
                    onSelected: () => onSelectFilter(CoinFilterOption.all),
                  ),
                  const SizedBox(width: 8),
                  _OptionChip(
                    label: 'Gainers',
                    isSelected: selectedFilter == CoinFilterOption.gainers,
                    onSelected: () => onSelectFilter(CoinFilterOption.gainers),
                  ),
                  const SizedBox(width: 8),
                  _OptionChip(
                    label: 'Losers',
                    isSelected: selectedFilter == CoinFilterOption.losers,
                    onSelected: () => onSelectFilter(CoinFilterOption.losers),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar({
    required this.selectedSort,
    required this.ascending,
    required this.onSelectSort,
    required this.onToggleDirection,
  });

  final CoinSortOption selectedSort;
  final bool ascending;
  final ValueChanged<CoinSortOption> onSelectSort;
  final VoidCallback onToggleDirection;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
      child: Row(
        children: [
          const Text(
            'Sort:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _OptionChip(
                    label: 'Market Cap',
                    isSelected: selectedSort == CoinSortOption.marketCap,
                    onSelected: () => onSelectSort(CoinSortOption.marketCap),
                  ),
                  const SizedBox(width: 8),
                  _OptionChip(
                    label: 'Price',
                    isSelected: selectedSort == CoinSortOption.price,
                    onSelected: () => onSelectSort(CoinSortOption.price),
                  ),
                  const SizedBox(width: 8),
                  _OptionChip(
                    label: '24h Change',
                    isSelected: selectedSort == CoinSortOption.change24h,
                    onSelected: () => onSelectSort(CoinSortOption.change24h),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: ascending ? 'Ascending' : 'Descending',
            onPressed: onToggleDirection,
            icon: Icon(
              ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.background,
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      visualDensity: VisualDensity.compact,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }
}
