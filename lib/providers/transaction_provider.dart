import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mh_expense_tracker/database/transaction_db.dart';
import 'package:mh_expense_tracker/models/transaction_model.dart';
import 'package:mh_expense_tracker/services/analytics_service.dart';

enum DateFilterType { today, month, year, custom, all }

class TransactionProvider extends ChangeNotifier {
  TransactionProvider({
    required TransactionDb transactionDb,
    required AnalyticsService analyticsService,
  }) : _transactionDb = transactionDb,
       _analyticsService = analyticsService;

  final TransactionDb _transactionDb;
  final AnalyticsService _analyticsService;

  final Random _random = Random();

  List<TransactionModel> _transactions = [];
  String _searchQuery = '';
  TransactionType? _typeFilter;
  DateFilterType _dateFilter = DateFilterType.all;
  DateTimeRange? _customRange;

  List<TransactionModel> get transactions => _transactions;
  String get searchQuery => _searchQuery;
  TransactionType? get typeFilter => _typeFilter;
  DateFilterType get dateFilter => _dateFilter;
  DateTimeRange? get customRange => _customRange;

  Future<void> loadTransactions() async {
    _transactions = await _transactionDb.getAllTransactions();
    notifyListeners();
  }

  String _newId() {
    return '${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(99999)}';
  }

  Future<void> addTransaction({
    required double amount,
    required TransactionType type,
    required String note,
    required DateTime date,
  }) async {
    final model = TransactionModel(
      id: _newId(),
      amount: amount,
      type: type,
      note: note,
      date: date,
      timestamp: DateTime.now(),
    );
    await _transactionDb.addTransaction(model);
    await loadTransactions();
  }

  Future<void> editTransaction({
    required String id,
    required double amount,
    required TransactionType type,
    required String note,
    required DateTime date,
  }) async {
    final existing = _transactions.firstWhere((item) => item.id == id);
    await _transactionDb.editTransaction(
      existing.copyWith(
        amount: amount,
        type: type,
        note: note,
        date: date,
        timestamp: DateTime.now(),
      ),
    );
    await loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionDb.deleteTransaction(id);
    await loadTransactions();
  }

  List<TransactionModel> get filteredTransactions {
    final now = DateTime.now();
    final result = <TransactionModel>[];
    for (final item in _transactions) {
      try {
        final noteText = item.note.toString().toLowerCase();
        final matchesSearch = noteText.contains(_searchQuery.toLowerCase());
        final matchesType = _typeFilter == null || item.type == _typeFilter;
        final matchesDate = switch (_dateFilter) {
          DateFilterType.today =>
            item.date.year == now.year &&
                item.date.month == now.month &&
                item.date.day == now.day,
          DateFilterType.month =>
            item.date.year == now.year && item.date.month == now.month,
          DateFilterType.year => item.date.year == now.year,
          DateFilterType.custom =>
            _customRange != null &&
                !item.date.isBefore(_customRange!.start) &&
                !item.date.isAfter(_customRange!.end),
          DateFilterType.all => true,
        };
        if (matchesSearch && matchesType && matchesDate) {
          result.add(item);
        }
      } catch (_) {
        // Skip malformed records from stale local cache.
      }
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setDateFilter(DateFilterType filter, {DateTimeRange? customRange}) {
    _dateFilter = filter;
    _customRange = customRange;
    notifyListeners();
  }

  double incomeOf(List<TransactionModel> list) =>
      _analyticsService.totalIncome(list);
  double expenseOf(List<TransactionModel> list) =>
      _analyticsService.totalExpense(list);
  double profitOf(List<TransactionModel> list) =>
      _analyticsService.profit(list);

  double get todayIncome {
    final today = filteredByToday(_transactions);
    return incomeOf(today);
  }

  double get todayExpense {
    final today = filteredByToday(_transactions);
    return expenseOf(today);
  }

  double get todayProfit => todayIncome - todayExpense;

  List<TransactionModel> filteredByToday(List<TransactionModel> list) {
    final now = DateTime.now();
    final result = <TransactionModel>[];
    for (final item in list) {
      try {
        if (item.date.year == now.year &&
            item.date.month == now.month &&
            item.date.day == now.day) {
          result.add(item);
        }
      } catch (_) {
        // Skip malformed records from stale local cache.
      }
    }
    return result;
  }
}
