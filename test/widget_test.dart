import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crypto_research_app/app/app.dart';
import 'package:crypto_research_app/core/di/injection.dart';
import 'package:crypto_research_app/core/storage/shared_pref_service.dart';
import 'package:crypto_research_app/features/market_stats/data/models/market_stats_model.dart';
import 'package:crypto_research_app/features/market_stats/domain/repositories/market_stats_repository.dart';
import 'package:crypto_research_app/features/markets/data/models/coin_model.dart';
import 'package:crypto_research_app/features/markets/domain/repositories/markets_repository.dart';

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
  testWidgets('App renders DashboardPage with bottom navigation tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          marketsRepositoryProvider.overrideWithValue(
            _SmokeMarketsRepository(),
          ),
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
  });
}
