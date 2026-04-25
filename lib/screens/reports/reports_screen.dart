import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mh_expense_tracker/database/transaction_db.dart';
import 'package:mh_expense_tracker/providers/transaction_provider.dart';
import 'package:mh_expense_tracker/services/export_service.dart';
import 'package:mh_expense_tracker/widgets/custom_button.dart';
import 'package:mh_expense_tracker/widgets/summary_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.exportService,
    required this.transactionDb,
  });

  final ExportService exportService;
  final TransactionDb transactionDb;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateFilterType _selectedFilter = DateFilterType.today;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TransactionProvider>().setDateFilter(_selectedFilter);
    });
  }

  Future<void> _export(bool csv) async {
    final provider = context.read<TransactionProvider>();
    final data = provider.filteredTransactions;
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transactions to export')),
      );
      return;
    }
    final file = csv
        ? await widget.exportService.exportCsv(data)
        : await widget.exportService.exportTxt(data);
    await widget.exportService.shareFile(file);
  }

  Future<void> _backupDatabase() async {
    final transactions = context.read<TransactionProvider>().transactions;
    final file = await widget.exportService.backupTransactions(transactions);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Backup created: ${file.path.split('/').last}')),
    );
  }

  Future<void> _restoreDialog() async {
    final backups = await widget.exportService.listBackups();
    if (!mounted) return;

    if (backups.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No backup files found')));
      return;
    }

    final selected = await showModalBottomSheet<FileSystemEntity>(
      context: context,
      builder: (context) => ListView.builder(
        itemCount: backups.length,
        itemBuilder: (context, index) {
          final item = backups[index];
          final name = item.path.split('/').last;
          return ListTile(
            leading: const Icon(Icons.restore_rounded),
            title: Text(name),
            onTap: () => Navigator.of(context).pop(item),
          );
        },
      ),
    );

    if (selected == null) return;
    final restored = await widget.exportService.importTransactionsFromBackup(
      selected.path,
    );
    await widget.transactionDb.replaceAllTransactions(restored);
    if (!mounted) return;
    await context.read<TransactionProvider>().loadTransactions();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Database restored successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final data = provider.filteredTransactions;
        final income = provider.incomeOf(data);
        final expense = provider.expenseOf(data);
        final profit = provider.profitOf(data);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<DateFilterType>(
              initialValue: _selectedFilter,
              decoration: const InputDecoration(labelText: 'Report Filter'),
              items: const [
                DropdownMenuItem(
                  value: DateFilterType.today,
                  child: Text('Today'),
                ),
                DropdownMenuItem(
                  value: DateFilterType.month,
                  child: Text('This Month'),
                ),
                DropdownMenuItem(
                  value: DateFilterType.year,
                  child: Text('This Year'),
                ),
                DropdownMenuItem(
                  value: DateFilterType.custom,
                  child: Text('Custom Date Range'),
                ),
              ],
              onChanged: (value) async {
                if (value == null) return;
                if (value == DateFilterType.custom) {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (range == null) return;
                  setState(() {
                    _selectedFilter = value;
                  });
                  provider.setDateFilter(value, customRange: range);
                  return;
                }
                setState(() => _selectedFilter = value);
                provider.setDateFilter(value);
              },
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 10) / 2;
                final cardHeight = cardWidth * 0.72;
                return SizedBox(
                  height: cardHeight * 2 + 10,
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: cardWidth / cardHeight,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      SummaryCard(
                        title: 'Income',
                        amountText: 'Rs ${income.toStringAsFixed(0)}',
                        icon: Icons.arrow_downward_rounded,
                        color: Colors.green,
                      ),
                      SummaryCard(
                        title: 'Expense',
                        amountText: 'Rs ${expense.toStringAsFixed(0)}',
                        icon: Icons.arrow_upward_rounded,
                        color: Colors.red,
                      ),
                      SummaryCard(
                        title: 'Profit',
                        amountText: 'Rs ${profit.toStringAsFixed(0)}',
                        icon: Icons.pie_chart_rounded,
                        color: profit >= 0 ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CustomButton(
                      label: 'Export CSV',
                      icon: Icons.file_download_outlined,
                      onPressed: () => _export(true),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      label: 'Export TXT',
                      icon: Icons.text_snippet_outlined,
                      onPressed: () => _export(false),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      label: 'Backup Database',
                      icon: Icons.backup_outlined,
                      onPressed: _backupDatabase,
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      label: 'Restore Database',
                      icon: Icons.restore_page_outlined,
                      onPressed: _restoreDialog,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
