import '../../../../core/utils/json_helpers.dart';

class ChartPoint {
  const ChartPoint({
    required this.timestamp,
    required this.price,
  });

  final DateTime timestamp;
  final double price;

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    final timestampMs = parseInt(json['timestamp']);
    final price = parseDouble(json['price']);

    if (timestampMs == null || price == null) {
      throw const FormatException('Invalid chart point data.');
    }

    return ChartPoint(
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestampMs),
      price: price,
    );
  }
}
