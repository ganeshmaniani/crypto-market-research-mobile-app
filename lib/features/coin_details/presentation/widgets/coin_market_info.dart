import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/coin_detail_model.dart';

class CoinMarketInfo extends StatelessWidget {
  const CoinMarketInfo({
    super.key,
    required this.detail,
  });

  final CoinDetail detail;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Market Cap', Formatters.formatCompactCurrency(detail.marketCap)),
      ('24h Trading Volume', Formatters.formatCompactCurrency(detail.totalVolume)),
      ('24h High', Formatters.formatPrice(detail.high24h)),
      ('24h Low', Formatters.formatPrice(detail.low24h)),
      (
        'Circulating Supply',
        Formatters.formatSupply(
          detail.circulatingSupply,
          symbol: detail.symbol,
        ),
      ),
      (
        'Total Supply',
        Formatters.formatSupply(detail.totalSupply, symbol: detail.symbol),
      ),
      (
        'Maximum Supply',
        Formatters.formatSupply(detail.maxSupply, symbol: detail.symbol),
      ),
      ('All-Time High (ATH)', Formatters.formatPrice(detail.ath)),
      ('All-Time Low (ATL)', Formatters.formatPrice(detail.atl)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Market Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              _InfoRow(label: rows[i].$1, value: rows[i].$2),
              if (i < rows.length - 1) const Divider(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
