class Payment {
  final double amount;
  final String currency;
  final String? paymentStatus;
  final String? paymentMethod;
  final DateTime createdAt;
 
  Payment({
    required this.amount,
    required this.currency,
    this.paymentStatus,
    this.paymentMethod,
    required this.createdAt,
  });
 
  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'N/A',
      paymentStatus: json['payment_status'],
      paymentMethod: json['payment_method'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}