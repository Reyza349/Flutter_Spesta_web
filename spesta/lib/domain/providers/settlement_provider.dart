import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/debt_simplifier.dart';
import 'group_provider.dart';
import 'expense_provider.dart';

/// Daftar transfer minimum untuk grup tertentu
final settlementProvider = Provider.family<List<Settlement>, String>((
  ref,
  groupId,
) {
  final groups = ref.watch(groupListProvider);
  try {
    final group = groups.firstWhere((g) => g.id == groupId);
    final expenses = ref.watch(expenseListProvider(groupId));
    return DebtSimplifier.simplify(members: group.members, expenses: expenses);
  } catch (_) {
    return [];
  }
});

/// Net balance per anggota untuk grup tertentu
final netBalanceProvider = Provider.family<Map<String, double>, String>((
  ref,
  groupId,
) {
  final groups = ref.watch(groupListProvider);
  try {
    final group = groups.firstWhere((g) => g.id == groupId);
    final expenses = ref.watch(expenseListProvider(groupId));
    return DebtSimplifier.netBalances(
      members: group.members,
      expenses: expenses,
    );
  } catch (_) {
    return {};
  }
});
