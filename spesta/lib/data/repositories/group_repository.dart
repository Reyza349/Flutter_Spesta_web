import 'package:hive/hive.dart';
import '../models/group.dart';

/// Repository CRUD untuk Group — 100% local via Hive (IndexedDB on web).
class GroupRepository {
  static const _boxName = 'groups';

  Box<Group> get _box => Hive.box<Group>(_boxName);

  List<Group> getAll() {
    final values = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return values;
  }

  Future<void> add(Group group) async {
    await _box.put(group.id, group);
  }

  Future<void> update(Group group) async {
    await _box.put(group.id, group);
  }

  Future<void> delete(String groupId) async {
    await _box.delete(groupId);
  }

  Group? getById(String id) {
    return _box.get(id);
  }
}
