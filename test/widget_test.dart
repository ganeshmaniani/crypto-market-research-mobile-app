import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crypto_research_app/app/app.dart';
import 'package:crypto_research_app/core/providers/core_providers.dart';
import 'package:crypto_research_app/core/storage/shared_pref_service.dart';
import 'package:crypto_research_app/features/coin_details/data/models/chart_point_model.dart';
import 'package:crypto_research_app/features/coin_details/data/models/coin_detail_model.dart';
import 'package:crypto_research_app/features/coin_details/domain/repositories/coin_details_repository.dart';
import 'package:crypto_research_app/features/coin_details/presentation/providers/coin_detail_provider.dart';
import 'package:crypto_research_app/features/market_stats/data/models/market_stats_model.dart';
import 'package:crypto_research_app/features/market_stats/domain/repositories/market_stats_repository.dart';
import 'package:crypto_research_app/features/market_stats/presentation/providers/market_stats_provider.dart';
import 'package:crypto_research_app/features/markets/data/models/coin_model.dart';
import 'package:crypto_research_app/features/markets/domain/repositories/markets_repository.dart';
import 'package:crypto_research_app/features/markets/presentation/providers/coins_provider.dart';

class _SmokeMarketsRepository implements MarketsRepository {
  @override
  Future<List<Coin>> getCoins({int page = 1, int perPage = 50}) async {
    return const [
      Coin(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 95000,
        marketCap: 1880000000000,
        priceChangePercentage24h: 2.5,
      ),
    ];
  }
}

class _SmokeCoinDetailsRepository implements CoinDetailsRepository {
  final List<int> requestedDays = [];

  @override
  Future<CoinDetail> getCoinDetail(String coinId) async {
    return CoinDetail(
      id: coinId,
      symbol: 'BTC',
      name: 'Bitcoin',
      marketCapRank: 1,
      currentPrice: 95000,
      priceChangePercentage24h: 2.5,
      marketCap: 1880000000000,
    );
  }

  @override
  Future<List<ChartPoint>> getCoinChart(
    String coinId, {
    int days = 7,
  }) async {
    requestedDays.add(days);
    return [
      ChartPoint(timestamp: DateTime(2026, 1, 1), price: 93000),
      ChartPoint(timestamp: DateTime(2026, 1, 2), price: 95000),
    ];
  }
}

class _SmokeMarketStatsRepository implements MarketStatsRepository {
  @override
  Future<MarketStats> getMarketStats() async {
    return const MarketStats(
      totalMarketCapUsd: 3180000000000,
      btcDominance: 58.4,
    );
  }
}

class _SmokeSharedPrefService extends SharedPrefService {
  @override
  Future<List<String>?> getStringList(String key) async => const [];

  @override
  Future<void> setStringList(String key, List<String> value) async {}
}

void main() {
  testWidgets(
      'App renders DashboardPage tabs and loads CoinDetailsPage via use cases',
      (WidgetTester tester) async {
    final detailsRepo = _SmokeCoinDetailsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketsRepositoryProvider.overrideWithValue(
            _SmokeMarketsRepository(),
          ),
          coinDetailsRepositoryProvider.overrideWithValue(detailsRepo),
          marketStatsRepositoryProvider.overrideWithValue(
            _SmokeMarketStatsRepository(),
          ),
          sharedPrefServiceProvider.overrideWithValue(
            _SmokeSharedPrefService(),
          ),
        ],
        child: const CryptoResearchApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Crypto Market'), findsOneWidget);
    expect(find.text('Bitcoin'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Market Statistics'), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Your watchlist is empty'), findsOneWidget);

    await tester.tap(find.text('Markets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bitcoin'));
    await tester.pumpAndSettle();

    expect(find.text('Market Information'), findsOneWidget);
    expect(detailsRepo.requestedDays, [7]);

    await tester.tap(find.text('30D'));
    await tester.pumpAndSettle();
    expect(detailsRepo.requestedDays, [7, 30]);
  });
}
