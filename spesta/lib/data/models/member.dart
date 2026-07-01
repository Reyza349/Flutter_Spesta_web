import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'member.g.dart';

/// Model data Member — anggota dalam sebuah grup.
@HiveType(typeId: 1)
class Member extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String groupId;

  Member({String? id, required this.name, required this.groupId}) {
    this.id = id ?? const Uuid().v4();
  }

  /// Inisial 2 huruf untuk avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.length >= 2
        ? name.substring(0, 2).toUpperCase()
        : name.toUpperCase();
  }
}
