# TODO — Spesta Web App (No Database, 100% Local)

## Target perbaikan (Transaksi & Export PDF di Web)

### A. Fix reaktivitas total & breakdown (Riverpod)
- [x] 2.1 Buat provider turunan untuk `totalAmount` dan `categoryBreakdown` berdasarkan `expenseListProvider` (bukan membaca `.notifier`)
- [x] 2.2 Update `DashboardScreen` dan `ExportScreen` supaya memakai provider turunan tersebut
- [x] 2.3 Rapikan tipe settlement: pastikan `List<Settlement>` (bukan `List<dynamic>`)

### B. Fix Export PDF untuk Flutter Web
- [x] 3.1 Ganti `Printing.sharePdf()` (MethodChannel) dengan mekanisme download via Blob URL/anchor HTML
- [x] 3.2 Pastikan file name aman (sanitize spasi & karakter spesial)

### C. Konsistensi state deletion (opsional, tapi direkomendasikan)
- [ ] 4.1 Jika group dihapus dan `activeGroupIdProvider` menunjuk group yang hilang, reset ke null

### D. Tes
- [x] 5.1 Flutter build web dijalankan
- [ ] 5.2 Verifikasi tambah/hapus transaksi langsung update dashboard & export
- [x] 5.3 Verifikasi logis download PDF: menggunakan Blob URL (web-safe)
- [ ] 5.4 Jalankan `flutter test`

