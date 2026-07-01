Catatan rework Hive:

Target:
- Group, Member, Expense dijadikan HiveType + HiveObject
- Jalankan build_runner agar adapter *.g.dart terbentuk

Alur:
1) Ubah masing-masing model file:
   - Tambahkan `import 'package:hive/hive.dart';`
   - Tambahkan `part 'xxx.g.dart';`
   - Tambahkan `@HiveType(typeId: X)`
   - Ubah field menjadi `@HiveField(n)`
2) Jalankan:
   flutter pub run build_runner build --delete-conflicting-outputs
3) Init Hive di main.dart:
   Hive.initFlutter();
   Hive.registerAdapter(GroupAdapter()); dst.
   await Hive.openBox<Group>('groups'); dst.

Penentuan typeId:
- gunakan typeId unik per model (misal: Group=0, Member=1, Expense=2)

