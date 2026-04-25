import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mh_expense_tracker/models/transaction_model.dart';
import 'package:mh_expense_tracker/providers/transaction_provider.dart';
import 'package:mh_expense_tracker/screens/add_transaction/add_transaction_screen.dart';
import 'package:mh_expense_tracker/utils/date_utils.dart';
import 'package:mh_expense_tracker/widgets/transaction_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _pickCustomDateRange(BuildContext context) async {
    final provider = context.read<TransactionProvider>();
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: provider.customRange,
      currentDate: now,
    );
    if (range != null) {
      provider.setDateFilter(DateFilterType.custom, customRange: range);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final transactions = provider.filteredTransactions;
        final grouped = <String, List<TransactionModel>>{};
        for (final item in transactions) {
          final key = AppDateUtils.relativeDayLabel(item.date);
          grouped.putIfAbsent(key, () => []).add(item);
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: provider.setSearchQuery,
                        decoration: const InputDecoration(
                          hintText: 'Search by note...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('All'),
                              selected: provider.typeFilter == null,
                              onSelected: (_) => provider.setTypeFilter(null),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Income'),
                              selected:
                                  provider.typeFilter == TransactionType.income,
                              onSelected: (_) => provider.setTypeFilter(
                                provider.typeFilter == TransactionType.income
                                    ? null
                                    : TransactionType.income,
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Expense'),
                              selected:
                                  provider.typeFilter ==
                                  TransactionType.expense,
                              onSelected: (_) => provider.setTypeFilter(
                                provider.typeFilter == TransactionType.expense
                                    ? null
                                    : TransactionType.expense,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<DateFilterType>(
                              value: provider.dateFilter,
                              items: const [
                                DropdownMenuItem(
                                  value: DateFilterType.all,
                                  child: Text('All Time'),
                                ),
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
                                  child: Text('Custom Range'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                if (value == DateFilterType.custom) {
                                  _pickCustomDateRange(context);
                                } else {
                                  provider.setDateFilter(value);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: grouped.isEmpty
                  ? const Center(child: Text('No matching transactions found.'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: grouped.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                entry.key,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            ...entry.value.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Dismissible(
                                  key: ValueKey(item.id),
                                  background: Card(
                                    color: Colors.blue.withValues(alpha: 0.15),
                                    child: const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Padding(
                                        padding: EdgeInsets.only(left: 20),
                                        child: Icon(Icons.edit),
                                      ),
                                    ),
                                  ),
                                  secondaryBackground: Card(
                                    color: Colors.red.withValues(alpha: 0.18),
                                    child: const Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                        padding: EdgeInsets.only(right: 20),
                                        child: Icon(Icons.delete),
                                      ),
                                    ),
                                  ),
                                  confirmDismiss: (direction) async {
                                    final transactionProvider = context
                                        .read<TransactionProvider>();
                                    if (direction ==
                                        DismissDirection.startToEnd) {
                                      await Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AddTransactionScreen(
                                            existing: item,
                                          ),
                                        ),
                                      );
                                      return false;
                                    }
                                    final shouldDelete = await _confirmDelete(
                                      context,
                                    );
                                    if (!shouldDelete) return false;
                                    await transactionProvider.deleteTransaction(
                                      item.id,
                                    );
                                    if (!context.mounted) return true;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Transaction deleted'),
                                      ),
                                    );
                                    return true;
                                  },
                                  child: TransactionCard(
                                    transaction: item,
                                    onDelete: () async {
                                      final shouldDelete = await _confirmDelete(
                                        context,
                                      );
                                      if (!shouldDelete || !context.mounted) {
                                        return;
                                      }
                                      await context
                                          .read<TransactionProvider>()
                                          .deleteTransaction(item.id);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Transaction deleted'),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      }).toList(),
                    ),
            ),
          ],
        );
      },
    );
  }
}
