import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../models/budget_category.dart';
import '../models/expense.dart';

class CsvExportService {
  static String build({
    required List<Expense> expenses,
    required Map<String, BudgetCategory> categories,
    required String Function(BudgetCategory) categoryName,
  }) {
    final rows = <String>['date,category,amount,note,recurring'];

    final sorted = [...expenses]..sort((a, b) => a.date.compareTo(b.date));

    for (final e in sorted) {
      final cat = categories[e.categoryId];
      final d = e.date;

      final date =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      rows.add([
        date,
        _escape(cat == null ? '' : categoryName(cat)),
        e.amount.toStringAsFixed(2),
        _escape(e.note ?? ''),
        (e.isRecurring || e.recurringSourceId != null) ? 'yes' : 'no',
      ].join(','));
    }

    return rows.join('\r\n');
  }

  static void download(String csv) {
    final bytes = utf8.encode('\uFEFF$csv');

    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(
        type: 'text/csv;charset=utf-8',
      ),
    );

    final url = web.URL.createObjectURL(blob);

    final date = DateTime.now().toIso8601String().split('T').first;

    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = 'mizania_expenses_$date.csv';

    web.document.body!.appendChild(anchor);
    anchor.click();
    anchor.remove();

    Future.delayed(const Duration(seconds: 1), () {
      web.URL.revokeObjectURL(url);
    });
  }

  static String _escape(String v) {
    if (RegExp(r'^\s*[=+\-@]').hasMatch(v) ||
        v.startsWith('\t') ||
        v.startsWith('\r') ||
        v.startsWith('\n')) {
      v = "'$v";
    }

    if (v.contains(',') ||
        v.contains('"') ||
        v.contains('\n') ||
        v.contains('\r')) {
      return '"${v.replaceAll('"', '""')}"';
    }

    return v;
  }
}
