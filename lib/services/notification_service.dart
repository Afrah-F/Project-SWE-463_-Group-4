import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../models/expense.dart';
import '../utils/formatters.dart';

class NotificationService {
  static bool get isGranted => web.Notification.permission == 'granted';

  static Future<bool> requestPermission() async {
    if (isGranted) return true;

    final permission = await web.Notification.requestPermission().toDart;

    return permission.toDart == 'granted';
  }

  static bool show({
    required String title,
    required String body,
  }) {
    if (!isGranted) return false;

    web.Notification(
      title,
      web.NotificationOptions(body: body),
    );

    return true;
  }

  // Calculate the next monthly bill date.
  static DateTime nextDueDate(
    Expense expense,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);

    var month = DateTime(now.year, now.month);

    final originalMonth = DateTime(
      expense.date.year,
      expense.date.month,
    );

    if (month.isBefore(originalMonth)) {
      month = originalMonth;
    }

    DateTime dueDate(DateTime m) {
      final day = expense.date.day.clamp(
        1,
        daysInMonth(m.year, m.month),
      );

      return DateTime(m.year, m.month, day);
    }

    var due = dueDate(month);

    if (due.isBefore(today)) {
      month = DateTime(month.year, month.month + 1);
      due = dueDate(month);
    }

    return due;
  }

  // Find recurring bills due tomorrow.
  static List<Expense> upcomingBills(
    List<Expense> expenses,
    DateTime now,
  ) {
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day + 1,
    );

    return expenses.where((expense) {
      if (!expense.isRecurring || expense.recurringSourceId != null) {
        return false;
      }

      final due = nextDueDate(expense, now);

      return due == tomorrow;
    }).toList();
  }
}
