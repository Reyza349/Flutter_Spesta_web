import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/expense.dart';
import '../../data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider((_) => ExpenseRepository());

/// Expense dalam grup tertentu (family by groupId)
final expenseListProvider =
    StateNotifierProvider.family<ExpenseNotifier, List<Expense>, String>(
  (ref, groupId) => ExpenseNotifier(
    ref.read(expenseRepositoryProvider),
    groupId,
  ),
);

class ExpenseNotifier extends StateNotifier<List<Expense>> {
  final ExpenseRepository _repo;
  final String groupId;

  ExpenseNotifier(this._repo, this.groupId) : super([]) {
    state = _repo.getByGroup(groupId);
  }

  void addExpense(Expense expense) {
    _repo.add(expense);
    state = _repo.getByGroup(groupId);
  }

  void deleteExpense(String expenseId) {
    _repo.delete(expenseId);
    state = _repo.getByGroup(groupId);
  }

  /// Total pengeluaran grup
  double get totalAmount =>
      state.fold(0, (sum, e) => sum + e.amount);

  /// Breakdown per kategori untuk donut chart
  Map<String, double> get categoryBreakdown {
    final Map<String, double> result = {};
    for (final e in state) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    return result;
  }
}
