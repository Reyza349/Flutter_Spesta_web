# Design Document
## Spesta — Smart Expense Splitter & Bill Organizer

**Versi:** 1.0.0  
**Tanggal:** Juli 2025  
**Platform:** Flutter Web (Desktop-first, Mobile Responsive)

---

## 1. Filosofi Desain

Spesta dirancang dengan prinsip **"zero friction"** — pengguna bisa langsung mencatat pengeluaran tanpa registrasi, tanpa loading dari server, tanpa hambatan. Tampilan mengikuti pendekatan minimalis gelap (*dark-first*) karena sesi pencatatan patungan sering terjadi di malam hari, di meja makan, atau di tempat dengan cahaya rendah.

Tiga prinsip utama yang memandu setiap keputusan visual:

- **Kejelasan di atas dekorasi** — setiap elemen visual harus membawa informasi, bukan sekadar mengisi ruang.
- **Hierarki warna yang bermakna** — hijau emerald selalu berarti surplus/positif, merah marun selalu berarti utang/negatif. Warna tidak boleh dipakai sembarangan.
- **Responsif tanpa mengorbankan kepadatan** — tampilan desktop memanfaatkan ruang lebar dengan sidebar dan grid, tampilan mobile beralih ke single-column tanpa kehilangan informasi penting.

---

## 2. Sistem Warna

### 2.1 Palet Utama

| Nama Token | Hex | Peran |
|---|---|---|
| `colorBackground` | `#0A0A0A` | Background halaman utama |
| `colorSurface` | `#111111` | Background card/panel |
| `colorSurface2` | `#161616` | Background card sekunder |
| `colorSurface3` | `#1A1A1A` | Background elemen tersier (chip, tooltip) |
| `colorBorder` | `rgba(255,255,255,0.06)` | Garis pembatas default |
| `colorBorderGreen` | `rgba(0,230,118,0.25)` | Garis pembatas aksen |

### 2.2 Palet Semantik

| Nama Token | Hex | Peran |
|---|---|---|
| `colorGreen` | `#00E676` | Surplus, penerimaan, aksi utama |
| `colorGreenDim` | `#00C853` | Hover state tombol hijau |
| `colorGreenMuted` | `#1B3A26` | Background badge/chip hijau |
| `colorGreenGlow` | `rgba(0,230,118,0.18)` | Efek cahaya / border glow |
| `colorRed` | `#EF5350` | Utang, status negatif |
| `colorRedMuted` | `#3A1B1B` | Background badge/chip merah |

### 2.3 Palet Teks

| Nama Token | Hex | Peran |
|---|---|---|
| `colorTextPrimary` | `#F0F0F0` | Teks utama / judul |
| `colorTextSecondary` | `#888888` | Teks pendukung / label |
| `colorTextMuted` | `#555555` | Teks hint / placeholder |

### 2.4 Warna Kategori Transaksi

Warna ini dipakai secara konsisten di ikon kategori dan donut chart:

| Kategori | Hex | Contoh Penggunaan |
|---|---|---|
| Makanan | `#00E676` | Ikon hijau, segmen donut |
| Transportasi | `#60A5FA` | Ikon biru, segmen donut |
| Akomodasi | `#A78BFA` | Ikon ungu, segmen donut |
| Tiket/Hiburan | `#FBBF24` | Ikon kuning, segmen donut |

---

## 3. Tipografi

Spesta menggunakan satu typeface saja: **Inter** (Google Fonts). Ini menjaga konsistensi di semua platform tanpa perlu khawatir fallback font berbeda antar OS.

```dart
// pubspec.yaml
fonts:
  - family: Inter
    fonts:
      - asset: assets/fonts/Inter-Regular.ttf   // weight: 400
      - asset: assets/fonts/Inter-Medium.ttf    // weight: 500
```

### Skala Tipografi

| Nama | Size | Weight | Digunakan untuk |
|---|---|---|---|
| `displayLarge` | 24px | 500 | Judul halaman |
| `titleMedium` | 16px | 500 | Judul card, section header |
| `bodyMedium` | 13px | 400 | Teks isi, nama transaksi |
| `bodySmall` | 11px | 400 | Label, meta info, badge |
| `labelMedium` | 10px | 500 | Uppercase section label (letter-spacing 0.08em) |

**Aturan penting:** Semua teks kategori/label menggunakan `sentence case`, bukan Title Case atau ALL CAPS (kecuali label section sidebar yang 10px dengan letter-spacing).

---

## 4. Layout & Grid

### 4.1 Breakpoint

| Nama | Lebar | Behavior |
|---|---|---|
| Mobile | < 768px | Single column, sidebar jadi bottom nav atau drawer |
| Tablet | 768–1024px | Sidebar tersembunyi, tombol menu muncul |
| Desktop | > 1024px | Sidebar tetap tampil, layout 2-kolom |

### 4.2 Struktur Layout Desktop

```
┌─────────────────────────────────────────────┐
│              TOP NAV BAR (52px)             │
├──────────────┬──────────────────────────────┤
│              │                              │
│   SIDEBAR    │        MAIN CONTENT          │
│   (220px)    │        (flex: 1)             │
│              │                              │
│  - Navigation│  - Stats Row (3 kolom)       │
│  - Grup List │  - Body Grid:                │
│  - Hint Card │    · Transaction List (1fr)  │
│              │    · Right Panel (300px)     │
└──────────────┴──────────────────────────────┘
```

### 4.3 Spacing System

Sistem spacing menggunakan kelipatan 4px untuk konsistensi:

| Token | Value | Penggunaan |
|---|---|---|
| `space4` | 4px | Gap antar elemen inline |
| `space8` | 8px | Padding dalam chip/badge |
| `space12` | 12px | Gap antar card |
| `space16` | 16px | Padding dalam card |
| `space20` | 20px | Padding halaman |
| `space24` | 24px | Margin antar section |

---

## 5. Komponen UI

### 5.1 Top Navigation Bar

**Tinggi:** 52px | **Background:** `#0D0D0D` | **Border-bottom:** 0.5px `colorBorder`

Terdiri dari tiga area:
- **Kiri:** Logo icon (28×28px, border-radius 8px, background hijau) + nama aplikasi
- **Tengah:** Pill nama grup aktif (background `colorGreenMuted`, warna teks `colorGreen`, border-radius 20px)
- **Kanan:** Ikon notifikasi + avatar pengguna (30×30px lingkaran)

```
[ 💚 Spesta ]  ←  [· Liburan Lombok 🏝 ]  →  [ 🔔 ] [ RZ ]
```

### 5.2 Sidebar

**Lebar:** 220px | **Background:** `#0D0D0D` | **Border-right:** 0.5px `colorBorder`

Sidebar dibagi menjadi empat zona vertikal:

1. **Navigation Menu** — item menu dengan ikon dan label. State aktif ditandai dengan `border-left: 2px solid colorGreen` dan background `rgba(0,230,118,0.06)`.
2. **Grup Aktif** — daftar grup sebagai chip kecil (8px dot berwarna + nama grup). Grup yang sedang dibuka punya background `colorSurface3`.
3. **Smart Settlement Hint Card** — card kecil di bagian bawah sidebar yang menampilkan notifikasi singkat jika ada utang yang bisa disederhanakan.

Aturan visual sidebar:
- Item tidak aktif: warna teks `colorTextSecondary`
- Item aktif: warna teks `colorGreen`, border-left 2px hijau
- Badge count (jumlah transaksi): background `colorGreenMuted`, teks `colorGreen`, font-size 10px

### 5.3 Stat Cards

Tiga card di baris atas konten utama. Masing-masing berisi:
- Label uppercase 11px (`colorTextSecondary`)
- Nilai besar 22px weight 500
- Baris perubahan kecil 11px

Card pertama (Total Pengeluaran) menggunakan `border-color: colorBorderGreen` dan background `rgba(0,230,118,0.04)` untuk memberi aksen.

| Kartu | Warna Nilai | Contoh |
|---|---|---|
| Total Pengeluaran | `colorTextPrimary` | Rp1,24 jt |
| Harus Menerima | `colorGreen` | +Rp187rb |
| Harus Membayar | `colorRed` | −Rp64rb |

### 5.4 Transaction List Card

Setiap baris transaksi terdiri dari:

```
[ ICON ]  [ Nama Transaksi        ]  [ Rp240.000    ]
[ 34px ]  [ Meta: tanggal · split ]  [ dibayar Randi]
```

- **Ikon kategori:** 34×34px, border-radius 9px, background transparan berwarna (12% opacity) dengan ikon di tengah.
- **Settlement block** di bawah daftar transaksi menggunakan background `rgba(0,230,118,0.03)` dengan border-top untuk memisahkan secara visual.

### 5.5 Settlement Row

Elemen kunci yang menampilkan hasil algoritma penyederhanaan utang:

```
[ Randi ]  →  [ Budi ]  · · · · · ·  Rp64.000
```

- Nama pengirim/penerima dalam chip `colorSurface3` dengan border-radius 6px
- Panah berwarna `colorGreen`
- Jumlah di kanan, bold, hijau

### 5.6 Donut Chart

Menggunakan package `fl_chart`. Konfigurasi utama:
- Radius donut: 32px (lubang tengah lebar untuk menampilkan total)
- Teks di tengah: total dalam format dipersingkat ("Rp1,24jt"), 11px, weight 500
- Tidak ada animasi berlebihan — cukup `animationDuration: 400ms` dengan `Curves.easeOut`
- Legenda di samping kanan chart (bukan di bawah) agar hemat ruang vertikal

### 5.7 Member Balance Row

```
[ Avatar ]  [ Nama           ]  [ +Rp123rb ]
[ 32px  ]   [ status kecil   ]  [ hijau/merah ]
```

- Avatar: lingkaran 32px dengan inisial 2 huruf, background transparan berwarna (15% opacity)
- Status "Akan menerima" → teks `colorGreen`
- Status "Perlu bayar" → teks `colorRed`
- Status "Lunas" → teks `colorTextSecondary`

### 5.8 3D Canvas Animation

Sebuah `Canvas` element (atau `CustomPainter` di Flutter) yang merender tiga koin berotasi untuk visualisasi Multi-Currency Converter. Detail implementasi ada di `code.md`.

Visual yang ditampilkan:
- Background gelap dengan grid garis tipis (`rgba(0,230,118,0.04)`)
- Partikel kecil mengambang (18 titik, bergerak perlahan)
- Tiga koin elips berputar dengan fase berbeda (offset 2.1 rad satu sama lain)
- Garis dashed tipis menghubungkan antar koin
- Label "Multi-Currency Converter" dan subtitle "100% lokal · no server"

---

## 6. Aturan Visual Tambahan

### Border & Corner Radius

| Elemen | Border | Radius |
|---|---|---|
| Card utama | 0.5px solid `colorBorder` | 12px |
| Tombol primary | none | 8px |
| Chip/badge | 0.5px solid `colorBorderGreen` | 20px (pill) |
| Ikon kategori | none | 9px |
| Avatar | 1.5px solid `colorBorderGreen` | 50% (lingkaran) |
| Settlement chip | none | 6px |

### Konsistensi Warna Semantik

Aturan ini tidak boleh dilanggar di bagian manapun dalam aplikasi:

- Warna hijau (`colorGreen`) **hanya** untuk nilai positif, aksi utama, dan status lunas/surplus.
- Warna merah (`colorRed`) **hanya** untuk nilai negatif dan status utang.
- Warna biru, ungu, dan kuning **hanya** untuk kategori transaksi (tidak untuk status finansial).

### State Interaktif

| State | Visual |
|---|---|
| Hover (item menu) | background `rgba(255,255,255,0.03)`, transisi 150ms |
| Hover (tombol primary) | background `colorGreenDim` |
| Tap/Active | scale(0.98), durasi 100ms |
| Focus | outline 1px `colorGreen` dengan offset 2px |

---

## 7. Ilustrasi & Ikon

**Ikon:** Package `flutter_tabler_icons` atau SVG custom. Semua ikon menggunakan style outline (bukan filled) untuk konsistensi dengan tema minimalis.

Ukuran standar:
- Ikon navigasi sidebar: 16–18px
- Ikon kategori dalam tx row: 15px
- Ikon dekoratif: 14px

**Tidak menggunakan:** emoji sebagai ikon fungsional (hanya boleh di judul grup atau label informal yang dibuat pengguna sendiri).

---

## 8. Dark Mode

Aplikasi ini dark-only secara default. Tidak ada light mode dalam MVP. Pertimbangannya:
- Use case utama (pencatatan di kafe/makan malam) cocok dengan dark mode
- Menghindari kompleksitas dua tema di tahap pengembangan awal
- Palet yang sudah dirancang memiliki kontras yang baik secara konsisten

Jika ingin menambahkan light mode di versi berikutnya, semua token warna sudah disiapkan sebagai Dart constants sehingga penggantian cukup dilakukan di satu file `app_colors.dart`.

---

## 9. Referensi Visual

Mockup interaktif lengkap dapat dilihat sebagai artefak terpisah yang menampilkan semua komponen di atas dalam satu halaman dashboard utuh. Referensi desain mengacu pada:

- Material Design 3 (untuk sistem spacing dan aksesibilitas)
- Linear App dan Vercel Dashboard (untuk pendekatan dark-first minimalis)
- Splitwise (sebagai referensi domain, bukan visual)
