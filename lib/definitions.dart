enum SpendType { food, transport, idle }

class Spend {
  final SpendType type;
  final double amount;
  final DateTime date;

  Spend({required this.type, required this.amount, required this.date});
  Map<String, dynamic> toJson() => {
    'type': type.name,
    'amount': amount,
    'date': date.toIso8601String(),
  };

  factory Spend.fromJson(Map<String, dynamic> json) => Spend(
    type: SpendType.values.firstWhere((e) => e.name == json['type']),
    amount: json['amount'],
    date: DateTime.parse(json['date']),
  );
}
