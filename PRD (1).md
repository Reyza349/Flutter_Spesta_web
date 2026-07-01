# Product Requirement Document (PRD)
## Project: Smart Expense Splitter & Bill Organizer (Spesta)

### 1. Project Overview & Value Proposition
**Spesta** adalah sebuah *web application* modern dan responsif yang dibangun menggunakan Flutter Web untuk membantu kelompok, teman sekamar, atau rekan perjalanan dalam membagi pengeluaran (patungan) secara adil dan transparan. 

Aplikasi ini beroperasi **100% tanpa database eksternal**, mengandalkan penyimpanan lokal browser yang efisien serta manajemen state yang reaktif. Dengan pendekatan UI/UX yang bersih, minimalis, dan transisi yang mulus, Spesta menawarkan solusi instan tanpa perlu proses registrasi akun yang rumit.

### 2. User Personas
* **Randi (Mahasiswa, 21 tahun):** Sering nongkrong atau mengerjakan tugas kelompok di kafe. Membutuhkan alat cepat untuk menghitung bagian masing-masing orang tanpa harus mendaftar akun terlebih dahulu.
* **Siti (Traveler, 25 tahun):** Sering melakukan *open trip* bersama teman-teman. Membutuhkan sistem pencatatan selama beberapa hari yang datanya tidak hilang saat browser ditutup, serta bisa diekspor ke WhatsApp grup.

### 3. Core Features & Capabilities
Aplikasi terbagi menjadi 3 modul utama yang saling terintegrasi:

#### A. Dashboard & Group Management
* **Pembuatan Grup Instan:** Pengguna dapat membuat grup perjalanan/kegiatan baru tanpa batasan.
* **Manajemen Anggota:** Menambahkan, mengubah, atau menghapus nama anggota dalam grup secara dinamis.
* **Ringkasan Saldo Kumpulan:** Menampilkan total pengeluaran kelompok dan status finansial masing-masing anggota (siapa yang surplus dan siapa yang berutang).

#### B. Expense Tracker & Smart Settlement Engine
* **Pencatatan Transaksi:** Input pengeluaran yang meliputi Judul, Jumlah Uang, Siapa yang Membayar, dan Siapa saja yang terlibat (bisa dibagi rata atau disesuaikan secara manual).
* **Multi-Currency Converter (Simulasi):** Pengubah nilai mata uang berbasis statis/pilihan default untuk memudahkan perjalanan internasional.
* **Debt Optimization Algorithm (Simplify Debts):** Algoritma internal yang menyederhanakan rantai utang. 
  * *Contoh:* Jika A berutang ke B Rp50.000, dan B berutang ke C Rp50.000, sistem akan langsung menyarankan A membayar Rp50.000 ke C.

#### C. Data Export & Analytics Visual
* **Interactive Charts (`fl_chart`):** Visualisasi berbentuk *Donut Chart* untuk kategori pengeluaran dan *Bar Chart* untuk melihat kontribusi pembayaran tiap anggota.
* **Export PDF & Text Report:** Menghasilkan ringkasan akhir pembagian utang yang siap disalin ke clipboard text atau diunduh dalam bentuk file PDF rapi.

### 4. Technical Architecture & Data Strategy (No-Database)
Karena aplikasi ini dirancang tanpa database server side, strategi arsitektur berikut digunakan untuk memastikan persistensi dan keandalan data:

```
[ Flutter Web View (UI) ]
         │
         ▼
[ State Management (Riverpod / Provider) ] ◄──► [ Debt Optimization Engine ]
         │
         ▼
[ Hive / SharedPreferences Local Storage ] (IndexedDB Browser)
```

* **State Management (Riverpod / Provider):** Bertanggung jawab memegang *state* data grup dan transaksi secara *real-time* di memori aplikasi selama aplikasi berjalan. Setiap kali ada perubahan (tambah transaksi/anggota), state akan memperbarui UI secara otomatis.
* **Local Storage (Hive / `shared_preferences`):** * Di Flutter Web, `Hive` memanfaatkan **IndexedDB** bawaan browser yang memiliki kapasitas penyimpanan jauh lebih besar dan terstruktur dibanding *localStorage* biasa.
  * Setiap ada perubahan state, aplikasi melakukan *auto-save* ke Hive dalam bentuk dokumen JSON terenkripsi lokal atau data terstruktur. Data akan tetap ada meskipun tab browser di-*refresh* atau komputer dimatikan.
* **Export Engine:** Menggunakan *package* `pdf` untuk merender halaman HTML/Canvas menjadi dokumen PDF secara *on-the-fly* langsung dari sisi klien.

### 5. Non-Functional Requirements (UI/UX & Performance)
* **Skema Warna:** Desain minimalis modern dengan opsi *Dark Mode*. Menggunakan palet warna profesional (misalnya dominasi warna abu-abu gelap/terang, putih bersih, dengan aksen warna tegas seperti hijau emerald untuk surplus dan merah marun untuk utang).
* **Responsivitas:** Layout adaptif yang terlihat seperti aplikasi desktop yang lega saat dibuka di laptop, dan otomatis menyesuaikan menjadi *single-column* layout saat diakses melalui smartphone.
* **Zero Latency:** Karena pengolahan data terjadi di sisi klien (lokal), transisi antar-halaman dan pembaruan grafik harus terjadi secara instan (< 50ms).

---

## Roadmap Pengembangan Sederhana untuk Tugas Akhir
1. **Minggu 1:** Perancangan UI/UX menggunakan Figma (Wireframing responsif).
2. **Minggu 2:** Setup proyek Flutter Web & Implementasi State Management awal (Model data: Group, Member, Expense).
3. **Minggu 3:** Integrasi Hive untuk auto-save data lokal dan pengujian ketahanan data (*refresh page*).
4. **Minggu 4:** Implementasi algoritma penyederhanaan utang (*settlement*) dan pembuatan grafik visual.
5. **Minggu 5:** Fitur ekspor PDF/Teks, *finishing* UI/UX, dan penyusunan dokumen laporan Tugas Akhir.
