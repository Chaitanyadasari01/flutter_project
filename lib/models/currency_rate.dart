class CurrencyRate {
  final String date;
  final String base;
  final String quote;
  final double rate;

  const CurrencyRate({
    required this.date,
    required this.base,
    required this.quote,
    required this.rate,
  });

  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    return CurrencyRate(
      date: json['date'] as String? ?? 'Latest',
      base: (json['base'] as String? ?? '').toUpperCase(),
      quote: (json['quote'] as String? ?? '').toUpperCase(),
      rate: (json['rate'] as num?)?.toDouble() ?? 1.0,
    );
  }

  double convert(double amount) {
    return amount * rate;
  }
}
