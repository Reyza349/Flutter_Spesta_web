import 'package:hive/hive.dart';
import '../models/expense.dart';

/// Repository CRUD untuk Expense — 100% local via Hive (IndexedDB on web).
class ExpenseRepository {
  static const _boxName = 'expenses';

  Box<Expense> get _box => Hive.box<Expense>(_boxName);

  /// Ambil semua expense dalam satu grup, sorted by date desc
  List<Expense> getByGroup(String groupId) {
    final list = _box.values.where((e) => e.groupId == groupId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> add(Expense expense) async {
    await _box.put(expense.id, expense);
  }

  Future<void> update(Expense expense) async {
    await _box.put(expense.id, expense);
  }

  Future<void> delete(String expenseId) async {
    await _box.delete(expenseId);
  }

  Future<void> deleteByGroup(String groupId) async {
    final keys = _box.values
        .where((e) => e.groupId == groupId)
        .map((e) => e.id)
        .toList();
    await _box.deleteAll(keys);
  }
}
