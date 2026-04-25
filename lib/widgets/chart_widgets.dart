import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mh_expense_tracker/models/transaction_model.dart';
import 'package:mh_expense_tracker/services/analytics_service.dart';
import 'package:mh_expense_tracker/utils/constants.dart';

class IncomeExpensePieChart extends StatelessWidget {
  const IncomeExpensePieChart({super.key, required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final income = analytics.totalIncome(transactions);
    final expense = analytics.totalExpense(transactions);
    final total = (income + expense) == 0 ? 1 : income + expense;

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 36,
        sections: [
          PieChartSectionData(
            value: income,
            color: AppConstants.incomeColor,
            title: '${(income / total * 100).toStringAsFixed(0)}%',
          ),
          PieChartSectionData(
            value: expense,
            color: AppConstants.expenseColor,
            title: '${(expense / total * 100).toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({super.key, required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final analytics = AnalyticsService();
    final data = analytics.monthlyTotals(transactions);

    final groups = List.generate(12, (index) {
      final month = index + 1;
      final income = data[month]?[TransactionType.income] ?? 0;
      final expense = data[month]?[TransactionType.expense] ?? 0;
      return BarChartGroupData(
        x: month,
        barsSpace: 4,
        barRods: [
          BarChartRodData(
            toY: income,
            width: 7,
            color: AppConstants.incomeColor,
            borderRadius: BorderRadius.circular(4),
          ),
          BarChartRodData(
            toY: expense,
            width: 7,
            color: AppConstants.expenseColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
        barGroups: groups,
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 36),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const labels = [
                  '',
                  'J',
                  'F',
                  'M',
                  'A',
                  'M',
                  'J',
                  'J',
                  'A',
                  'S',
                  'O',
                  'N',
                  'D',
                ];
                return Text(labels[value.toInt()]);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class IncomeTrendLineChart extends StatelessWidget {
  const IncomeTrendLineChart({super.key, required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final incomeItems =
        transactions
            .where((item) => item.type == TransactionType.income)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    double cumulative = 0;
    final spots = <FlSpot>[];
    for (var i = 0; i < incomeItems.length; i++) {
      cumulative += incomeItems[i].amount;
      spots.add(FlSpot(i.toDouble(), cumulative));
    }

    if (spots.isEmpty) {
      spots.add(const FlSpot(0, 0));
    }

    return LineChart(
      LineChartData(
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: AppConstants.primaryColor,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppConstants.primaryColor.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}
