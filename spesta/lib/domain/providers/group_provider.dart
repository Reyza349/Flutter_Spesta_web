import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/group.dart';
import '../../data/models/member.dart';
import '../../data/repositories/group_repository.dart';

final groupRepositoryProvider = Provider((_) => GroupRepository());

/// Provider untuk daftar semua grup
final groupListProvider = StateNotifierProvider<GroupNotifier, List<Group>>(
  (ref) => GroupNotifier(ref.read(groupRepositoryProvider)),
);

/// Provider untuk ID grup yang sedang aktif
final activeGroupIdProvider = StateProvider<String?>((ref) => null);

/// Provider untuk grup aktif (derived)
final activeGroupProvider = Provider<Group?>((ref) {
  final id = ref.watch(activeGroupIdProvider);
  if (id == null) return null;
  final groups = ref.watch(groupListProvider);
  try {
    return groups.firstWhere((g) => g.id == id);
  } catch (_) {
    return null;
  }
});

class GroupNotifier extends StateNotifier<List<Group>> {
  final GroupRepository _repo;

  GroupNotifier(this._repo) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAll();
  }

  void createGroup(String name, String emoji) {
    final group = Group(name: name, emoji: emoji);
    _repo.add(group);
    _load();
  }

  void addMember(String groupId, String memberName) {
    final group = _repo.getById(groupId);
    if (group == null) return;
    final member = Member(name: memberName, groupId: groupId);
    group.members.add(member);
    _repo.update(group);
    _load();
  }

  void removeMember(String groupId, String memberId) {
    final group = _repo.getById(groupId);
    if (group == null) return;
    group.members.removeWhere((m) => m.id == memberId);
    _repo.update(group);
    _load();
  }

  void deleteGroup(String groupId) {
    _repo.delete(groupId);
    _load();
  }
}
