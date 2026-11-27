import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../coin_details/presentation/pages/coin_details_page.dart';
import '../providers/coins_provider.dart';
import '../widgets/coin_list_item.dart';

class CoinsPage extends ConsumerStatefulWidget {
  const CoinsPage({super.key});

  @override
  ConsumerState<CoinsPage> createState() => _CoinsPageState();
}

class _CoinsPageState extends ConsumerState<CoinsPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(coinSearchSortProvider).query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(coinSearchSortProvider.notifier).clearQuery();
  }

  void _resetAllFilters() {
    _searchController.clear();
    ref.read(coinSearchSortProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final coinsAsync = ref.watch(filteredCoinsProvider);
    final searchSort = ref.watch(coinSearchSortProvider);
    final hasActiveFilters = searchSort.query.isNotEmpty ||
        searchSort.filterBy != CoinFilterOption.all;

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
                ref.read(coinSearchSortProvider.notifier).setQuery(value);
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or symbol',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: searchSort.query.isNotEmpty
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
            selectedFilter: searchSort.filterBy,
            onSelectFilter: (option) {
              ref.read(coinSearchSortProvider.notifier).setFilterOption(option);
            },
          ),
          _SortBar(
            selectedSort: searchSort.sortBy,
            ascending: searchSort.ascending,
            onSelectSort: (option) {
              ref.read(coinSearchSortProvider.notifier).setSortOption(option);
            },
            onToggleDirection: () {
              ref.read(coinSearchSortProvider.notifier).toggleSortDirection();
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: coinsAsync.when(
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
                          ref.read(coinsProvider.notifier).refresh();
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
              data: (coins) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => ref.read(coinsProvider.notifier).refresh(),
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
                                  builder: (_) =>
                                      CoinDetailsPage(coinId: coin.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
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
