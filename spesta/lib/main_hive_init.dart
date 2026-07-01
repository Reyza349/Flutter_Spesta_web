import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/models/group.dart';
import 'data/models/member.dart';
import 'data/models/expense.dart';

/// Init Hive untuk Spesta (Hive/IndexedDB on web).
/// Wajib dipanggil sebelum runApp.
import 'data/repositories/hive_adapter_seeder.dart';

Future<void> initHiveForSpesta() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register adapter dari file *.g.dart (generated).
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(GroupAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(MemberAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(ExpenseAdapter());
  }

  // Open box.
  if (!Hive.isBoxOpen('groups')) {
    await Hive.openBox<Group>('groups');
  }
  if (!Hive.isBoxOpen('members')) {
    await Hive.openBox<Member>('members');
  }
  if (!Hive.isBoxOpen('expenses')) {
    await Hive.openBox<Expense>('expenses');
  }

  // Seed dummy data (only when empty)
  await HiveAdapterSeeder.seedIfEmpty();
}
