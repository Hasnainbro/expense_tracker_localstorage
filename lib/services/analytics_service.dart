import 'package:mh_expense_tracker/models/transaction_model.dart';

class AnalyticsService {
  double totalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((item) => item.type == TransactionType.income)
        .fold(0, (sum, item) => sum + item.amount);
  }

  double totalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((item) => item.type == TransactionType.expense)
        .fold(0, (sum, item) => sum + item.amount);
  }

  double profit(List<TransactionModel> transactions) {
    return totalIncome(transactions) - totalExpense(transactions);
  }

  Map<int, Map<TransactionType, double>> monthlyTotals(
    List<TransactionModel> transactions, {
    int? year,
  }) {
    final selectedYear = year ?? DateTime.now().year;
    final map = <int, Map<TransactionType, double>>{};

    for (final item in transactions.where((t) => t.date.year == selectedYear)) {
      final month = item.date.month;
      map.putIfAbsent(
        month,
        () => {TransactionType.income: 0, TransactionType.expense: 0},
      );
      map[month]![item.type] = map[month]![item.type]! + item.amount;
    }

    return map;
  }
}
