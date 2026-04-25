import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mh_expense_tracker/database/transaction_db.dart';
import 'package:mh_expense_tracker/providers/theme_provider.dart';
import 'package:mh_expense_tracker/providers/transaction_provider.dart';
import 'package:mh_expense_tracker/screens/add_transaction/add_transaction_screen.dart';
import 'package:mh_expense_tracker/screens/analytics/analytics_screen.dart';
import 'package:mh_expense_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:mh_expense_tracker/screens/history/history_screen.dart';
import 'package:mh_expense_tracker/screens/reports/reports_screen.dart';
import 'package:mh_expense_tracker/services/analytics_service.dart';
import 'package:mh_expense_tracker/services/export_service.dart';
import 'package:mh_expense_tracker/utils/constants.dart';
import 'package:mh_expense_tracker/utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(
            transactionDb: TransactionDb(),
            analyticsService: AnalyticsService(),
          )..loadTransactions(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppConstants.appName,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: themeProvider.themeMode,
          home: const HomeShell(),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _titles = const ['Welcome Back!', 'History', 'Reports', 'Analytics'];

  Future<void> _showThemePicker() async {
    final themeProvider = context.read<ThemeProvider>();
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose theme',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.phone_android_rounded),
                title: const Text('System'),
                onTap: () => Navigator.of(context).pop(ThemeMode.system),
              ),
              ListTile(
                leading: const Icon(Icons.light_mode_rounded),
                title: const Text('Light'),
                onTap: () => Navigator.of(context).pop(ThemeMode.light),
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_rounded),
                title: const Text('Dark'),
                onTap: () => Navigator.of(context).pop(ThemeMode.dark),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      themeProvider.setThemeMode(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardScreen(),
      const HistoryScreen(),
      ReportsScreen(
        exportService: ExportService(),
        transactionDb: TransactionDb(),
      ),
      const AnalyticsScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            onPressed: _showThemePicker,
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Theme',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.assessment_outlined),
            selectedIcon: Icon(Icons.assessment_rounded),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}
