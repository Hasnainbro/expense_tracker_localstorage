import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mh_expense_tracker/models/transaction_model.dart';

class ExportService {
  Future<File> exportCsv(List<TransactionModel> transactions) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
    final file = File('${directory.path}/$fileName');

    final buffer = StringBuffer('Date,Type,Amount,Note\n');
    for (final item in transactions) {
      final date = DateFormat('dd-MM-yyyy').format(item.date);
      buffer.writeln(
        '$date,${item.type.name},${item.amount.toStringAsFixed(2)},"${item.note.replaceAll('"', '""')}"',
      );
    }

    await file.writeAsString(buffer.toString());
    return file;
  }

  Future<File> exportTxt(List<TransactionModel> transactions) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.txt';
    final file = File('${directory.path}/$fileName');

    final buffer = StringBuffer();
    for (final item in transactions) {
      final date = DateFormat('dd-MM-yyyy').format(item.date);
      buffer.writeln(
        '$date | ${item.type.name} | ${item.amount.toStringAsFixed(2)} | ${item.note}',
      );
    }
    await file.writeAsString(buffer.toString());
    return file;
  }

  Future<void> shareFile(File file) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  Future<File> backupTransactions(List<TransactionModel> transactions) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDirectory = Directory('${directory.path}/backups');
    if (!backupDirectory.existsSync()) {
      await backupDirectory.create(recursive: true);
    }
    final fileName =
        'transactions_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
    final file = File('${backupDirectory.path}/$fileName');
    final payload = transactions.map((item) => item.toMap()).toList();
    await file.writeAsString(jsonEncode(payload));
    return file;
  }

  Future<List<FileSystemEntity>> listBackups() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDirectory = Directory('${directory.path}/backups');
    if (!backupDirectory.existsSync()) {
      return [];
    }
    final files = backupDirectory.listSync().whereType<File>().toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<List<TransactionModel>> importTransactionsFromBackup(
    String backupFilePath,
  ) async {
    final file = File(backupFilePath);
    if (!file.existsSync()) {
      return [];
    }
    final raw = await file.readAsString();
    final parsed = jsonDecode(raw);
    if (parsed is! List) {
      return [];
    }
    final result = <TransactionModel>[];
    for (final item in parsed) {
      try {
        result.add(TransactionModel.fromMap(Map<String, dynamic>.from(item)));
      } catch (_) {
        // Skip malformed rows from backup.
      }
    }
    return result;
  }
}
