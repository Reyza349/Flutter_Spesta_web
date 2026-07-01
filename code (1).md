# Code Document
## Spesta — Smart Expense Splitter & Bill Organizer

**Versi:** 1.0.0  
**Stack:** Flutter Web (Dart) · Riverpod · Hive · fl_chart · pdf  
**Arsitektur:** Clean Architecture (3-layer)  
**Database:** Tidak ada — 100% lokal via IndexedDB (Hive)

---

## 1. Struktur Proyek

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       # Semua token warna
│   │   └── app_text_styles.dart  # Skala tipografi
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   └── debt_simplifier.dart  # Algoritma inti
│   └── extensions/
│       └── double_ext.dart
│
├── data/
│   ├── models/
│   │   ├── group.dart            # HiveObject
│   │   ├── member.dart           # HiveObject
│   │   └── expense.dart          # HiveObject
│   └── repositories/
│       ├── group_repository.dart
│       └── expense_repository.dart
│
├── domain/
│   └── providers/
│       ├── group_provider.dart
│       ├── expense_provider.dart
│       └── settlement_provider.dart
│
└── presentation/
    ├── screens/
    │   ├── dashboard_screen.dart
    │   ├── transaction_screen.dart
    │   ├── member_screen.dart
    │   └── export_screen.dart
    └── widgets/
        ├── stat_card.dart
        ├── transaction_tile.dart
        ├── member_balance_tile.dart
        ├── donut_chart_widget.dart
        ├── settlement_row.dart
        └── coin_canvas_widget.dart

assets/
├── fonts/
│   ├── Inter-Regular.ttf
│   └── Inter-Medium.ttf
└── icons/

test/
└── domain/
    └── debt_simplifier_test.dart
```

---

## 2. Dependency (pubspec.yaml)

```yaml
name: spesta
description: Smart Expense Splitter — no server, 100% local

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

  # State management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Local storage (IndexedDB on web)
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # Charts
  fl_chart: ^0.68.0

  # PDF export
  pdf: ^3.11.1
  printing: ^5.13.1

  # Utilities
  uuid: ^4.4.0
  intl: ^0.19.0
  flutter_tabler_icons: ^1.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  hive_generator: ^2.0.1
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.0
```

---

## 3. Data Models

### 3.1 Group

```dart
// lib/data/models/group.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'member.dart';

part 'group.g.dart';

@HiveType(typeId: 0)
class Group extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String emoji;

  @HiveField(3)
  late List<Member> members;

  @HiveField(4)
  late DateTime createdAt;

  Group({
    String? id,
    required this.name,
    this.emoji = '💰',
    List<Member>? members,
    DateTime? createdAt,
  }) {
    this.id = id ?? const Uuid().v4();
    this.members = members ?? [];
    this.createdAt = createdAt ?? DateTime.now();
  }
}
```

### 3.2 Member

```dart
// lib/data/models/member.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'member.g.dart';

@HiveType(typeId: 1)
class Member extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String groupId;

  Member({
    String? id,
    required this.name,
    required this.groupId,
  }) {
    this.id = id ?? const Uuid().v4();
  }
}
```

### 3.3 Expense

```dart
// lib/data/models/expense.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'expense.g.dart';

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

  /// Key: memberId, Value: porsi yang ditanggung (bisa beda-beda)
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

  /// Apakah split rata atau manual?
  bool get isEvenSplit {
    if (splitAmounts.isEmpty) return true;
    final expected = amount / splitAmounts.length;
    return splitAmounts.values.every(
      (v) => (v - expected).abs() < 0.01,
    );
  }
}
```

---

## 4. Local Storage — Hive Setup

Hive di Flutter Web otomatis menggunakan IndexedDB bawaan browser. Tidak perlu konfigurasi tambahan.

### 4.1 Inisialisasi (main.dart)

```dart
// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/models/group.dart';
import 'data/models/member.dart';
import 'data/models/expense.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Daftarkan semua adapter yang di-generate oleh hive_generator
  Hive.registerAdapter(GroupAdapter());
  Hive.registerAdapter(MemberAdapter());
  Hive.registerAdapter(ExpenseAdapter());

  // Buka box — data langsung tersedia, tidak perlu await setiap akses
  await Hive.openBox<Group>('groups');
  await Hive.openBox<Member>('members');
  await Hive.openBox<Expense>('expenses');

  runApp(
    const ProviderScope(
      child: SpestaApp(),
    ),
  );
}
```

### 4.2 Repository Pattern

Repository memisahkan logika penyimpanan dari logika bisnis. Provider tidak perlu tahu bahwa data disimpan di Hive.

```dart
// lib/data/repositories/expense_repository.dart

import 'package:hive/hive.dart';
import '../models/expense.dart';

class ExpenseRepository {
  Box<Expense> get _box => Hive.box<Expense>('expenses');

  /// Ambil semua expense dalam satu grup
  List<Expense> getByGroup(String groupId) {
    return _box.values
        .where((e) => e.groupId == groupId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Simpan expense baru — auto-save ke IndexedDB
  Future<void> add(Expense expense) async {
    await _box.put(expense.id, expense);
  }

  /// Update expense yang sudah ada
  Future<void> update(Expense expense) async {
    await _box.put(expense.id, expense);
  }

  /// Hapus expense
  Future<void> delete(String expenseId) async {
    await _box.delete(expenseId);
  }

  /// Hapus semua expense dalam grup (saat grup dihapus)
  Future<void> deleteByGroup(String groupId) async {
    final keys = _box.values
        .where((e) => e.groupId == groupId)
        .map((e) => e.id)
        .toList();
    await _box.deleteAll(keys);
  }
}
```

---

## 5. State Management — Riverpod

### 5.1 Group Provider

```dart
// lib/domain/providers/group_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../data/models/group.dart';
import '../../data/models/member.dart';

/// Provider untuk daftar semua grup
final groupListProvider = StateNotifierProvider<GroupNotifier, List<Group>>(
  (ref) => GroupNotifier(),
);

/// Provider untuk grup yang sedang aktif dibuka
final activeGroupProvider = StateProvider<Group?>((ref) => null);

class GroupNotifier extends StateNotifier<List<Group>> {
  GroupNotifier() : super([]) {
    _loadFromHive();
  }

  Box<Group> get _box => Hive.box<Group>('groups');

  void _loadFromHive() {
    state = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> createGroup(String name, String emoji) async {
    final group = Group(name: name, emoji: emoji);
    await _box.put(group.id, group);
    _loadFromHive();
  }

  Future<void> addMember(String groupId, String memberName) async {
    final group = _box.get(groupId);
    if (group == null) return;

    final member = Member(name: memberName, groupId: groupId);
    group.members.add(member);
    await group.save(); // Hive HiveObject method — langsung persist
    _loadFromHive();
  }

  Future<void> removeMember(String groupId, String memberId) async {
    final group = _box.get(groupId);
    if (group == null) return;

    group.members.removeWhere((m) => m.id == memberId);
    await group.save();
    _loadFromHive();
  }

  Future<void> deleteGroup(String groupId) async {
    await _box.delete(groupId);
    _loadFromHive();
  }
}
```

### 5.2 Expense Provider

```dart
// lib/domain/providers/expense_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/expense.dart';
import '../../data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider((_) => ExpenseRepository());

/// Expense dalam grup aktif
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

  Future<void> addExpense(Expense expense) async {
    await _repo.add(expense);
    state = _repo.getByGroup(groupId);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _repo.delete(expenseId);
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
```

---

## 6. Debt Simplification Algorithm

Ini adalah inti logika bisnis Spesta. Algoritma menghitung saldo bersih setiap anggota, lalu mencari pasangan transfer yang paling efisien.

**Konsep:** Daripada mencatat setiap hubungan utang secara berpasangan (yang bisa sangat banyak), kita hitung "net balance" tiap orang. Jika net balance seseorang negatif, dia punya utang. Jika positif, dia punya piutang. Kemudian kita pasangkan yang paling banyak berutang dengan yang paling banyak berpiutang.

```dart
// lib/core/utils/debt_simplifier.dart

import '../../data/models/expense.dart';
import '../../data/models/member.dart';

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

class DebtSimplifier {
  /// Hitung daftar transfer minimum untuk melunasi semua utang dalam grup.
  ///
  /// Contoh:
  ///   A bayar Rp150rb untuk 3 orang (A, B, C) → masing-masing tanggung Rp50rb
  ///   B bayar Rp90rb untuk 3 orang (A, B, C)  → masing-masing tanggung Rp30rb
  ///
  ///   Net balance:
  ///   A: +150 - 50 - 30 = +70  (berpiutang)
  ///   B: -50 + 90 - 30 = +10   (berpiutang)
  ///   C: -50 - 30     = -80    (berutang)
  ///
  ///   Hasil: C bayar A Rp70rb, C bayar B Rp10rb → 2 transaksi
  static List<Settlement> simplify({
    required List<Member> members,
    required List<Expense> expenses,
  }) {
    // 1. Buat peta memberId → net balance
    final Map<String, double> balance = {
      for (final m in members) m.id: 0.0,
    };

    for (final expense in expenses) {
      // Yang bayar mendapat kredit sebesar total pengeluaran
      balance[expense.paidByMemberId] =
          (balance[expense.paidByMemberId] ?? 0) + expense.amount;

      // Setiap anggota yang terlibat mendapat debit sesuai porsinya
      for (final entry in expense.splitAmounts.entries) {
        balance[entry.key] = (balance[entry.key] ?? 0) - entry.value;
      }
    }

    // 2. Pisahkan menjadi dua tumpukan: kreditor (piutang) dan debitur (utang)
    //    Gunakan sorted list agar pasangan terbesar ketemu duluan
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

    // 3. Buat helper untuk menemukan Member dari id
    Member findMember(String id) =>
        members.firstWhere((m) => m.id == id);

    // 4. Greedy matching: pasangkan debitur terbesar dengan kreditor terbesar
    final settlements = <Settlement>[];
    int ci = 0, di = 0;

    while (ci < creditors.length && di < debtors.length) {
      final creditor = creditors[ci];
      final debtor = debtors[di];

      final transferAmount = creditor.value < debtor.value
          ? creditor.value
          : debtor.value;

      if (transferAmount > 0.01) {
        settlements.add(Settlement(
          from: findMember(debtor.key),
          to: findMember(creditor.key),
          amount: (transferAmount * 100).round() / 100, // bulatkan ke sen
        ));
      }

      creditors[ci] = MapEntry(creditor.key, creditor.value - transferAmount);
      debtors[di] = MapEntry(debtor.key, debtor.value - transferAmount);

      if (creditors[ci].value < 0.01) ci++;
      if (debtors[di].value < 0.01) di++;
    }

    return settlements;
  }

  /// Hitung saldo bersih per anggota (untuk ditampilkan di member balance panel)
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
```

### 6.1 Settlement Provider

```dart
// lib/domain/providers/settlement_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/debt_simplifier.dart';
import 'group_provider.dart';
import 'expense_provider.dart';

/// Daftar transfer minimum untuk grup aktif
final settlementProvider = Provider.family<List<Settlement>, String>(
  (ref, groupId) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => throw StateError('Group not found'),
    );
    final expenses = ref.watch(expenseListProvider(groupId));

    return DebtSimplifier.simplify(
      members: group.members,
      expenses: expenses,
    );
  },
);

/// Net balance per anggota untuk grup aktif
final netBalanceProvider = Provider.family<Map<String, double>, String>(
  (ref, groupId) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere((g) => g.id == groupId);
    final expenses = ref.watch(expenseListProvider(groupId));

    return DebtSimplifier.netBalances(
      members: group.members,
      expenses: expenses,
    );
  },
);
```

---

## 7. Komponen Utama (Presentation Layer)

### 7.1 Dashboard Screen

```dart
// lib/presentation/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/providers/settlement_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/member_balance_tile.dart';
import '../widgets/donut_chart_widget.dart';
import '../widgets/settlement_row.dart';
import '../widgets/coin_canvas_widget.dart';

class DashboardScreen extends ConsumerWidget {
  final String groupId;

  const DashboardScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere((g) => g.id == groupId);
    final expenseNotifier = ref.watch(expenseListProvider(groupId).notifier);
    final expenses = ref.watch(expenseListProvider(groupId));
    final settlements = ref.watch(settlementProvider(groupId));
    final netBalance = ref.watch(netBalanceProvider(groupId));

    // Saldo pengguna saat ini (misalnya memberId dari session/preference)
    // Untuk MVP bisa pakai anggota pertama sebagai "saya"
    final myMemberId = group.members.isNotEmpty ? group.members.first.id : '';
    final myBalance = netBalance[myMemberId] ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1024;

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0A),
          body: isDesktop
              ? _buildDesktopLayout(
                  group: group,
                  expenses: expenses,
                  settlements: settlements,
                  netBalance: netBalance,
                  categoryBreakdown: expenseNotifier.categoryBreakdown,
                  totalAmount: expenseNotifier.totalAmount,
                  myBalance: myBalance,
                )
              : _buildMobileLayout(
                  group: group,
                  expenses: expenses,
                  settlements: settlements,
                  netBalance: netBalance,
                  categoryBreakdown: expenseNotifier.categoryBreakdown,
                  totalAmount: expenseNotifier.totalAmount,
                  myBalance: myBalance,
                ),
        );
      },
    );
  }

  Widget _buildDesktopLayout({required group, required expenses,
    required settlements, required netBalance, required categoryBreakdown,
    required totalAmount, required myBalance}) {
    return Row(
      children: [
        // Sidebar — lihat SidebarWidget
        SidebarWidget(groupId: groupId),
        // Main content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PageHeader(groupId: groupId, group: group),
                const SizedBox(height: 16),
                _StatsRow(
                  total: totalAmount,
                  myBalance: myBalance,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TransactionListCard(
                          expenses: expenses,
                          members: group.members,
                          settlements: settlements,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 300,
                        child: Column(
                          children: [
                            const CoinCanvasWidget(),
                            const SizedBox(height: 14),
                            DonutChartWidget(breakdown: categoryBreakdown),
                            const SizedBox(height: 14),
                            MemberBalanceCard(
                              members: group.members,
                              netBalance: netBalance,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // _buildMobileLayout: single column, stats di atas, list di bawah
  Widget _buildMobileLayout({required group, required expenses,
    required settlements, required netBalance, required categoryBreakdown,
    required totalAmount, required myBalance}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _StatsRow(total: totalAmount, myBalance: myBalance),
          const SizedBox(height: 16),
          DonutChartWidget(breakdown: categoryBreakdown),
          const SizedBox(height: 16),
          TransactionListCard(
            expenses: expenses,
            members: group.members,
            settlements: settlements,
          ),
          const SizedBox(height: 16),
          MemberBalanceCard(members: group.members, netBalance: netBalance),
        ],
      ),
    );
  }
}
```

### 7.2 Coin Canvas Widget (Animasi 3D)

```dart
// lib/presentation/widgets/coin_canvas_widget.dart

import 'dart:math';
import 'package:flutter/material.dart';

class CoinCanvasWidget extends StatefulWidget {
  const CoinCanvasWidget({super.key});

  @override
  State<CoinCanvasWidget> createState() => _CoinCanvasWidgetState();
}

class _CoinCanvasWidgetState extends State<CoinCanvasWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1A0D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0x4000E676),
          width: 0.5,
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _CoinPainter(t: _controller.value * 2 * pi),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _CoinPainter extends CustomPainter {
  final double t;

  _CoinPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawParticles(canvas, size);
    _drawCoins(canvas, size);
    _drawLabel(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00E676).withOpacity(0.04)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawParticles(Canvas canvas, Size size) {
    final rand = Random(42); // seed tetap agar partikel tidak loncat-loncat
    final paint = Paint();

    for (int i = 0; i < 18; i++) {
      final baseX = rand.nextDouble() * size.width;
      final baseY = rand.nextDouble() * size.height;
      // Gerak pelan melingkar berdasarkan waktu
      final dx = sin(t + i * 0.7) * 3;
      final dy = cos(t * 0.8 + i * 0.5) * 3;

      paint.color = const Color(0xFF00E676).withOpacity(0.15 + rand.nextDouble() * 0.2);
      canvas.drawCircle(
        Offset((baseX + dx) % size.width, (baseY + dy) % size.height),
        rand.nextDouble() * 1.5 + 0.5,
        paint,
      );
    }
  }

  void _drawCoins(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.25, size.height * 0.52),
      Offset(size.width * 0.50, size.height * 0.48),
      Offset(size.width * 0.75, size.height * 0.52),
    ];
    const labels = ['円 JPY', 'Rp IDR', '\$ USD'];
    const colors = [
      Color(0xFF00C853),
      Color(0xFF1A5C38),
      Color(0xFF007D3A),
    ];
    const phases = [0.0, 2.1, 4.2];

    // Garis dashed antar koin
    _drawDashedLine(canvas, positions[0], positions[1]);
    _drawDashedLine(canvas, positions[1], positions[2]);

    // Glow ring di koin tengah
    final pulse = 0.5 + 0.5 * sin(t * 2);
    final glowPaint = Paint()
      ..color = const Color(0xFF00E676).withOpacity(0.04 + pulse * 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(positions[1], 42 + pulse * 4, glowPaint);

    for (int i = 0; i < 3; i++) {
      _drawSingleCoin(canvas, positions[i], 38, t + phases[i], colors[i], labels[i]);
    }
  }

  void _drawSingleCoin(Canvas canvas, Offset center, double rx, double angle,
      Color color, String label) {
    final ry = 14.0;
    final ry2 = ry * sin(angle).abs().clamp(0.1, 1.0);

    // Bayangan bawah
    final shadowPaint = Paint()..color = const Color(0xFF0D2A1A);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      shadowPaint,
    );

    // Batang sisi koin (tebal)
    final sidePaint = Paint()..color = color.withOpacity(0.6);
    canvas.drawRect(
      Rect.fromLTWH(center.dx - rx, center.dy - 4, rx * 2, 4),
      sidePaint,
    );

    // Permukaan atas koin
    final coinPaint = Paint()..color = color;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      coinPaint,
    );

    // Border koin
    final borderPaint = Paint()
      ..color = const Color(0xFF00E676).withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry2 * 2),
      borderPaint,
    );

    // Label di atas koin (hanya tampil kalau cukup tinggi)
    if (ry2 > 8) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Color(0xFF0A0A0A),
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        center - Offset(tp.width / 2, tp.height / 2),
      );
    }
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to) {
    final paint = Paint()
      ..color = const Color(0xFF00E676).withOpacity(0.15)
      ..strokeWidth = 0.8;

    const dashLen = 4.0;
    const gapLen = 5.0;
    final total = (to - from).distance;
    final dir = (to - from) / total;

    double d = 0;
    while (d < total) {
      final end = (d + dashLen).clamp(0, total);
      canvas.drawLine(from + dir * d, from + dir * end, paint);
      d += dashLen + gapLen;
    }
  }

  void _drawLabel(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: const TextSpan(
        text: 'Multi-Currency Converter',
        style: TextStyle(
          color: Color(0xFF00E676),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, 14));
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.t != t;
}
```

---

## 8. Export PDF

```dart
// lib/presentation/screens/export_screen.dart (ringkasan)

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> exportSettlementPdf({
  required String groupName,
  required List<Settlement> settlements,
  required double totalAmount,
}) async {
  final doc = pw.Document();

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Ringkasan Pembagian Biaya',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text('Grup: $groupName'),
            pw.SizedBox(height: 12),
            pw.Text('Total Pengeluaran: Rp${totalAmount.toStringAsFixed(0)}'),
            pw.SizedBox(height: 20),
            pw.Text(
              'Transaksi yang Perlu Dilakukan:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            ...settlements.map((s) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text(
                '${s.from.name} → ${s.to.name}: '
                'Rp${s.amount.toStringAsFixed(0)}',
              ),
            )),
          ],
        );
      },
    ),
  );

  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: 'spesta_$groupName.pdf',
  );
}
```

---

## 9. Unit Test — Debt Simplifier

```dart
// test/domain/debt_simplifier_test.dart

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
```

---

## 10. Catatan Arsitektur

### Kenapa tidak pakai database server?

Spesta dirancang untuk berjalan sepenuhnya di browser. Tidak ada akun, tidak ada login, tidak ada server yang perlu dijaga. Data disimpan oleh Hive di IndexedDB browser pengguna — kapasitasnya mencapai ratusan MB, jauh melebihi kebutuhan catatan pengeluaran grup.

Keuntungan yang langsung terasa:
- Tidak ada latensi jaringan — semua operasi selesai dalam milidetik
- Tidak perlu backend, tidak ada biaya server
- Data privat secara default — tidak meninggalkan device tanpa consent pengguna
- Bekerja tanpa koneksi internet

Batasannya:
- Data tidak sinkron antar perangkat (butuh fitur ekspor/impor JSON untuk berbagi)
- Jika browser dihapus datanya atau IndexedDB diclear, data hilang

### Kenapa Riverpod dan bukan Provider atau BLoC?

Riverpod menawarkan type-safety penuh di compile time, tidak bergantung pada BuildContext, dan `StateNotifierProvider.family` sangat cocok untuk pola "data per groupId" yang dipakai di Spesta. Kompleksitasnya lebih rendah dari BLoC untuk skala proyek tugas akhir ini.

### Struktur file `.g.dart` (generated)

Setelah menambah atau mengubah model, jalankan:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Ini akan menghasilkan `group.g.dart`, `member.g.dart`, dan `expense.g.dart` yang berisi adapter Hive. File-file ini tidak perlu diedit manual.
