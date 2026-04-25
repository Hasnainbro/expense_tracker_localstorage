import 'package:mh_expense_tracker/database/db_factory.dart';
import 'package:mh_expense_tracker/models/transaction_model.dart';
import 'package:mh_expense_tracker/utils/constants.dart';
import 'package:sembast/sembast.dart';

class TransactionDb {
  static const _dbName = 'mh_expense_tracker.db';
  final _store = stringMapStoreFactory.store(AppConstants.transactionBox);
  Database? _database;

  Future<void> init() async {
    _database ??= await appDatabaseFactory.openDatabase(_dbName);
  }

  Future<Database> get _db async {
    await init();
    return _database!;
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await _db;
    final records = await _store.find(db);
    final items = <TransactionModel>[];
    for (final record in records) {
      try {
        final item = TransactionModel.fromMap(record.value);
        if (item.id.isNotEmpty && item.amount.isFinite) {
          items.add(item);
        }
      } catch (_) {
        // Skip malformed records without failing startup.
      }
    }
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await _db;
    await _store.record(transaction.id).put(db, transaction.toMap());
  }

  Future<void> editTransaction(TransactionModel transaction) async {
    final db = await _db;
    await _store.record(transaction.id).put(db, transaction.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    final db = await _db;
    await _store.record(id).delete(db);
  }

  Future<List<TransactionModel>> filterByDate(
    DateTime from,
    DateTime to,
  ) async {
    return (await getAllTransactions())
        .where((item) => !item.date.isBefore(from) && !item.date.isAfter(to))
        .toList();
  }

  Future<List<TransactionModel>> filterByType(TransactionType type) async {
    return (await getAllTransactions())
        .where((item) => item.type == type)
        .toList();
  }

  Future<void> replaceAllTransactions(
    List<TransactionModel> transactions,
  ) async {
    final db = await _db;
    await _store.delete(db);
    for (final item in transactions) {
      await _store.record(item.id).put(db, item.toMap());
    }
  }
}
