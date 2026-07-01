import '../../data/models/expense.dart';
import '../../data/models/member.dart';

/// Hasil penyederhanaan utang: [from] harus transfer [amount] ke [to].
class Settlement {
  final Member from;
  final Member to;
  final double amount;

  const Settlement({
    required this.from,
    required this.to,
    required this.amount,
  });
}

/// Algoritma inti Spesta: menyederhanakan rantai utang menjadi transfer minimum.
///
/// Konsep:
/// 1. Hitung net balance tiap anggota (total dibayar - total ditanggung)
/// 2. Pisahkan kreditor (positif) dan debitur (negatif)
/// 3. Greedy matching: pasangkan debitur terbesar dengan kreditor terbesar
class DebtSimplifier {
  DebtSimplifier._();

  /// Hitung daftar transfer minimum untuk melunasi semua utang.
  static List<Settlement> simplify({
    required List<Member> members,
    required List<Expense> expenses,
  }) {
    // 1. Hitung net balance per anggota
    final Map<String, double> balance = {
      for (final m in members) m.id: 0.0,
    };

    for (final expense in expenses) {
      balance[expense.paidByMemberId] =
          (balance[expense.paidByMemberId] ?? 0) + expense.amount;

      for (final entry in expense.splitAmounts.entries) {
        balance[entry.key] = (balance[entry.key] ?? 0) - entry.value;
      }
    }

    // 2. Pisahkan kreditor dan debitur
    final creditors = <MapEntry<String, double>>[];
    final debtors = <MapEntry<String, double>>[];

    balance.forEach((memberId, amount) {
      if (amount > 0.01) {
        creditors.add(MapEntry(memberId, amount));
      } else if (amount < -0.01) {
        debtors.add(MapEntry(memberId, amount.abs()));
      }
    });

    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    // 3. Helper: find Member by id
    Member findMember(String id) =>
        members.firstWhere((m) => m.id == id);

    // 4. Greedy matching
    final settlements = <Settlement>[];
    int ci = 0, di = 0;

    while (ci < creditors.length && di < debtors.length) {
      final creditor = creditors[ci];
      final debtor = debtors[di];

      final transferAmount =
          creditor.value < debtor.value ? creditor.value : debtor.value;

      if (transferAmount > 0.01) {
        settlements.add(Settlement(
          from: findMember(debtor.key),
          to: findMember(creditor.key),
          amount: (transferAmount * 100).round() / 100,
        ));
      }

      creditors[ci] = MapEntry(creditor.key, creditor.value - transferAmount);
      debtors[di] = MapEntry(debtor.key, debtor.value - transferAmount);

      if (creditors[ci].value < 0.01) ci++;
      if (debtors[di].value < 0.01) di++;
    }

    return settlements;
  }

  /// Hitung saldo bersih per anggota.
  static Map<String, double> netBalances({
    required List<Member> members,
    required List<Expense> expenses,
  }) {
    final Map<String, double> balance = {
      for (final m in members) m.id: 0.0,
    };

    for (final expense in expenses) {
      balance[expense.paidByMemberId] =
          (balance[expense.paidByMemberId] ?? 0) + expense.amount;

      for (final entry in expense.splitAmounts.entries) {
        balance[entry.key] = (balance[entry.key] ?? 0) - entry.value;
      }
    }

    return balance;
  }
}
