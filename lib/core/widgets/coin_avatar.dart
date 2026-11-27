import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class CoinAvatar extends StatelessWidget {
  const CoinAvatar({
    super.key,
    required this.imageUrl,
    required this.symbol,
    this.radius = 18,
  });

  final String? imageUrl;
  final String symbol;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallbackLetter = symbol.isNotEmpty ? symbol[0] : '?';
    final size = radius * 2;

    Widget buildFallback() {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.avatarBackground,
        child: Text(
          fallbackLetter,
          style: TextStyle(
            fontSize: radius * 0.78,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (imageUrl == null) {
      return buildFallback();
    }

    return ClipOval(
      child: Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => buildFallback(),
      ),
    );
  }
}
