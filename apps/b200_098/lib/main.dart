import 'package:flutter/material.dart';

import 'models/expense.dart';
import 'models/expense_category.dart';
import 'screens/home_screen.dart';
import 'state/expense_tracker.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  late final ExpenseTracker _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = ExpenseTracker(initialExpenses: _demoExpenses());
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF2E7D6B);

    return MaterialApp(
      title: 'Bound b200_098',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: ExpenseHomeScreen(tracker: _tracker),
    );
  }
}

List<Expense> _demoExpenses() {
  final now = DateTime.now();
  return <Expense>[
    Expense(
      id: 'demo-1',
      title: 'Weekly groceries',
      amount: 64.20,
      category: ExpenseCategory.food,
      date: now,
    ),
    Expense(
      id: 'demo-2',
      title: 'Bus pass',
      amount: 28.50,
      category: ExpenseCategory.transport,
      date: now.subtract(const Duration(days: 1)),
    ),
    Expense(
      id: 'demo-3',
      title: 'Electricity bill',
      amount: 91.35,
      category: ExpenseCategory.bills,
      date: now.subtract(const Duration(days: 3)),
    ),
    Expense(
      id: 'demo-4',
      title: 'Cinema tickets',
      amount: 24.00,
      category: ExpenseCategory.entertainment,
      date: now.subtract(const Duration(days: 5)),
    ),
  ];
}
