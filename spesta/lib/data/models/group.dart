import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'member.dart';

part 'group.g.dart';

/// Model data Group — menyimpan info grup dan daftar anggotanya.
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
