import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/expense.dart';
import 'expense_provider.dart';

/// Total pengeluaran grup (reaktif)
final expenseTotalProvider = Provider.family<double, String>((ref, groupId) {
  final expenses = ref.watch(expenseListProvider(groupId));
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});

/// Breakdown per kategori untuk donut chart (reaktif)
final expenseCategoryBreakdownProvider =
    Provider.family<Map<String, double>, String>((ref, groupId) {
      final expenses = ref.watch(expenseListProvider(groupId));
      final Map<String, double> result = {};
      for (final e in expenses) {
        result[e.category] = (result[e.category] ?? 0) + e.amount;
      }
      return result;
    });
