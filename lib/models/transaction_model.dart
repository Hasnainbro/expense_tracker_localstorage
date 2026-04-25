enum TransactionType { income, expense }

class TransactionModel {
  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.note,
    required this.date,
    required this.timestamp,
  });

  final String id;
  final double amount;
  final TransactionType type;
  final String note;
  final DateTime date;
  final DateTime timestamp;

  TransactionModel copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    String? note,
    DateTime? date,
    DateTime? timestamp,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      note: note ?? this.note,
      date: date ?? this.date,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type.name,
      'note': note,
      'date': date.toIso8601String(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static TransactionModel fromMap(Map<String, dynamic> map) {
    final typeString = (map['type'] ?? 'expense').toString();
    return TransactionModel(
      id: (map['id'] ?? '').toString(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      type: typeString == TransactionType.income.name
          ? TransactionType.income
          : TransactionType.expense,
      note: (map['note'] ?? '').toString(),
      date: DateTime.tryParse((map['date'] ?? '').toString()) ?? DateTime.now(),
      timestamp:
          DateTime.tryParse((map['timestamp'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
