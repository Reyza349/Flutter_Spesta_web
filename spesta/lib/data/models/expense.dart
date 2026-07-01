import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'expense.g.dart';

/// Model data Expense — pencatatan satu transaksi pengeluaran.
@HiveType(typeId: 2)
class Expense extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String groupId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late double amount;

  @HiveField(4)
  late String paidByMemberId;

  /// Key: memberId, Value: porsi yang ditanggung
  @HiveField(5)
  late Map<String, double> splitAmounts;

  @HiveField(6)
  late String category;

  @HiveField(7)
  late DateTime date;

  @HiveField(8)
  late String currency;

  Expense({
    String? id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.paidByMemberId,
    required this.splitAmounts,
    this.category = 'lainnya',
    DateTime? date,
    this.currency = 'IDR',
  }) {
    this.id = id ?? const Uuid().v4();
    this.date = date ?? DateTime.now();
  }

  /// Apakah split rata?
  bool get isEvenSplit {
    if (splitAmounts.isEmpty) return true;
    final expected = amount / splitAmounts.length;
    return splitAmounts.values.every((v) => (v - expected).abs() < 0.01);
  }
}
