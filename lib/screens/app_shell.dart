import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations_x.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';

import 'budgets_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'savings_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int budgetsTab = 2;

  int _index = 0;
  Timer? _reminderTimer;
  bool _checkingReminders = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkBillReminders();
    });

    _reminderTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkBillReminders(),
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkBillReminders() async {
    if (!mounted || _checkingReminders) return;

    _checkingReminders = true;

    try {
      final settings = context.read<SettingsProvider>();
      final user = context.read<AuthProvider>().user;

      if (user == null ||
          !settings.billRemindersEnabled ||
          !NotificationService.isGranted) {
        return;
      }

      final expenses = context
          .read<ExpenseProvider>()
          .expenses
          .where((expense) => expense.userId == user.uid)
          .toList();

      final now = DateTime.now();

      final bills = NotificationService.upcomingBills(
        expenses,
        now,
      );

      if (bills.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();

      for (final bill in bills) {
        if (!mounted) return;

        if (context.read<AuthProvider>().user?.uid != user.uid ||
            !context.read<SettingsProvider>().billRemindersEnabled) {
          return;
        }

        final dueDate = NotificationService.nextDueDate(
          bill,
          now,
        );

        final dateKey = '${dueDate.year}-${dueDate.month}-${dueDate.day}';

        final reminderKey = 'mizania_reminder_${user.uid}_${bill.id}_$dateKey';

        if (prefs.getBool(reminderKey) == true) {
          continue;
        }

        final isArabic = context.read<SettingsProvider>().isArabic;

        final shown = NotificationService.show(
          title: 'Mizania',
          body: isArabic
              ? 'لديك فاتورة متكررة مستحقة غدًا'
              : 'You have a recurring bill due tomorrow.',
        );

        if (shown) {
          await prefs.setBool(reminderKey, true);
        }
      }
    } catch (e) {
      debugPrint('Bill reminder check failed: $e');
    } finally {
      _checkingReminders = false;
    }
  }

  void _goTo(int i) {
    setState(() => _index = i);
    _checkBillReminders();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onManage: () => _goTo(budgetsTab)),
      const HistoryScreen(),
      const BudgetsScreen(),
      const SavingsScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.t('tab_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: context.t('tab_history'),
          ),
          NavigationDestination(
            icon: const Icon(
              Icons.account_balance_wallet_outlined,
            ),
            selectedIcon: const Icon(
              Icons.account_balance_wallet,
            ),
            label: context.t('tab_budgets'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.monetization_on_outlined),
            selectedIcon: const Icon(Icons.monetization_on),
            label: context.t('tab_savings'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline),
            selectedIcon: const Icon(Icons.pie_chart),
            label: context.t('tab_reports'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: context.t('tab_settings'),
          ),
        ],
      ),
    );
  }
}
