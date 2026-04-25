import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mh_expense_tracker/providers/transaction_provider.dart';
import 'package:mh_expense_tracker/utils/constants.dart';
import 'package:mh_expense_tracker/widgets/summary_card.dart';
import 'package:mh_expense_tracker/widgets/transaction_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final recent = provider.transactions.take(6).toList();
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: Card(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF213B2A), const Color(0xFF17251C)]
                            : [
                                const Color(0xFF3FA06B),
                                const Color(0xFF2E7D32),
                              ],
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shop Name',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Today's Income",
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Rs ${provider.todayIncome.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.4,
                ),
                delegate: SliverChildListDelegate([
                  SummaryCard(
                    title: "Today's Income",
                    amountText: 'Rs ${provider.todayIncome.toStringAsFixed(0)}',
                    icon: Icons.trending_up_rounded,
                    color: AppConstants.incomeColor,
                  ),
                  SummaryCard(
                    title: "Today's Expense",
                    amountText:
                        'Rs ${provider.todayExpense.toStringAsFixed(0)}',
                    icon: Icons.trending_down_rounded,
                    color: AppConstants.expenseColor,
                  ),
                  SummaryCard(
                    title: "Today's Profit",
                    amountText: 'Rs ${provider.todayProfit.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                    color: provider.todayProfit >= 0
                        ? AppConstants.incomeColor
                        : AppConstants.expenseColor,
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                child: Text(
                  'Recent Transactions',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (recent.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('No transactions yet. Tap + to add one.'),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: recent.length,
                  itemBuilder: (context, index) {
                    final item = recent[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TransactionCard(
                        transaction: item,
                        onDelete: () async {
                          final shouldDelete = await _confirmDelete(context);
                          if (!shouldDelete || !context.mounted) return;
                          await context
                              .read<TransactionProvider>()
                              .deleteTransaction(item.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Transaction deleted'),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        );
      },
    );
  }
}
