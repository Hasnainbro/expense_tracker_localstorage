import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mh_expense_tracker/providers/transaction_provider.dart';
import 'package:mh_expense_tracker/widgets/chart_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final data = provider.filteredTransactions;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Income vs Expense',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 230,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: IncomeExpensePieChart(transactions: data),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Monthly Income vs Expense',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 280,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: MonthlyBarChart(transactions: data),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Income Trend',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 260,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: IncomeTrendLineChart(transactions: data),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}
