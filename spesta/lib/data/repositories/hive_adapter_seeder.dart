import 'package:hive/hive.dart';

import '../models/group.dart';
import '../models/member.dart';
import '../models/expense.dart';

/// Seeder dummy data untuk MVP.
/// - Menulis data ke Hive (IndexedDB on web)
/// - Hanya jalan jika box kosong
class HiveAdapterSeeder {
  static const _dummyGroupId = 'lombok_trip_id';

  static Future<void> seedIfEmpty() async {
    final groupBox = Hive.box<Group>('groups');
    final expenseBox = Hive.box<Expense>('expenses');

    // Jika sudah ada data, jangan overwrite.
    if (groupBox.isNotEmpty || expenseBox.isNotEmpty) return;

    final members = <Member>[
      Member(id: 'm1', name: 'Randi', groupId: _dummyGroupId),
      Member(id: 'm2', name: 'Siti', groupId: _dummyGroupId),
      Member(id: 'm3', name: 'Budi', groupId: _dummyGroupId),
      Member(id: 'm4', name: 'Rian', groupId: _dummyGroupId),
    ];

    final group = Group(
      id: _dummyGroupId,
      name: 'Liburan Lombok',
      emoji: '🏝',
      members: members,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    );

    await groupBox.put(group.id, group);

    final expenses = <Expense>[
      Expense(
        id: 'e1',
        groupId: _dummyGroupId,
        title: 'Makan malam Sate Rembiga',
        amount: 240000,
        paidByMemberId: 'm1',
        splitAmounts: {'m1': 60000, 'm2': 60000, 'm3': 60000, 'm4': 60000},
        category: 'Makanan',
        date: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      ),
      Expense(
        id: 'e2',
        groupId: _dummyGroupId,
        title: 'Sewa motor 2 unit',
        amount: 320000,
        paidByMemberId: 'm2',
        splitAmounts: {'m1': 80000, 'm2': 80000, 'm3': 80000, 'm4': 80000},
        category: 'Transportasi',
        date: DateTime.now().subtract(const Duration(days: 2, hours: 2)),
      ),
      Expense(
        id: 'e3',
        groupId: _dummyGroupId,
        title: 'Tiket masuk snorkeling',
        amount: 480000,
        paidByMemberId: 'm3',
        splitAmounts: {'m1': 120000, 'm2': 120000, 'm3': 120000, 'm4': 120000},
        category: 'Tiket',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
      ),
      Expense(
        id: 'e4',
        groupId: _dummyGroupId,
        title: 'Hotel Lombok Resort',
        amount: 1200000,
        paidByMemberId: 'm1',
        splitAmounts: {'m1': 300000, 'm2': 300000, 'm3': 300000, 'm4': 300000},
        category: 'Akomodasi',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      ),
    ];

    for (final e in expenses) {
      await expenseBox.put(e.id, e);
    }

    // Members box tidak wajib dipakai oleh aplikasi saat ini,
    // karena members disimpan sebagai embedded list di Group.
    // Jadi kita tidak mengisi 'members' box untuk menghindari duplikasi.
  }
}
