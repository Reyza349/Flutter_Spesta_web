import 'package:flutter_test/flutter_test.dart';
import 'package:spesta/core/utils/debt_simplifier.dart';
import 'package:spesta/data/models/member.dart';
import 'package:spesta/data/models/expense.dart';

void main() {
  late Member randi, siti, budi;

  setUp(() {
    randi = Member(id: 'r', name: 'Randi', groupId: 'g1');
    siti  = Member(id: 's', name: 'Siti',  groupId: 'g1');
    budi  = Member(id: 'b', name: 'Budi',  groupId: 'g1');
  });

  test('Split rata tiga orang — hasil satu transfer', () {
    // Siti bayar Rp150rb untuk 3 orang (masing-masing Rp50rb)
    // Budi bayar Rp90rb untuk 3 orang (masing-masing Rp30rb)
    // Net: Randi = -80, Siti = +70, Budi = +10
    final expenses = [
      Expense(
        groupId: 'g1',
        title: 'Makan',
        amount: 150000,
        paidByMemberId: 's',
        splitAmounts: {'r': 50000, 's': 50000, 'b': 50000},
        category: 'makanan',
      ),
      Expense(
        groupId: 'g1',
        title: 'Taksi',
        amount: 90000,
        paidByMemberId: 'b',
        splitAmounts: {'r': 30000, 's': 30000, 'b': 30000},
        category: 'transportasi',
      ),
    ];

    final results = DebtSimplifier.simplify(
      members: [randi, siti, budi],
      expenses: expenses,
    );

    expect(results.length, 2);
    expect(results[0].from.id, 'r');
    expect(results[0].to.id, 's');
    expect(results[0].amount, closeTo(70000, 1));
    expect(results[1].from.id, 'r');
    expect(results[1].to.id, 'b');
    expect(results[1].amount, closeTo(10000, 1));
  });

  test('Sudah lunas — tidak ada transfer', () {
    final expenses = [
      Expense(
        groupId: 'g1',
        title: 'Kopi',
        amount: 30000,
        paidByMemberId: 'r',
        splitAmounts: {'r': 15000, 's': 15000},
        category: 'makanan',
      ),
      Expense(
        groupId: 'g1',
        title: 'Air',
        amount: 30000,
        paidByMemberId: 's',
        splitAmounts: {'r': 15000, 's': 15000},
        category: 'makanan',
      ),
    ];

    final results = DebtSimplifier.simplify(
      members: [randi, siti, budi],
      expenses: expenses,
    );

    expect(results, isEmpty);
  });
}
