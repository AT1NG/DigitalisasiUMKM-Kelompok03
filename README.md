# Aplikasi Pembukuan dan Kasir Berbasis HP – UMKM Penjualan Daging Sapi Segar & Import

Proyek mata kuliah **Digitalisasi UMKM** – Kelas A, Kelompok 03
Program Studi Teknik Informatika, Fakultas Sains dan Teknologi, Universitas Muhammadiyah Bandung

Dosen Pengampu: Taufik Rahmat Kurniawan, S.Kom., M.T.

## Anggota Tim

| No | Nama | NIM | Peran |
|----|------|-----|-------|
| 1 | Allif Fadhlan Ariidhi (Ketua) | 200102027 | UI aplikasi Flutter |
| 2 | Muhammad Faathir Al Mukhrij | 230102084 | Backend Supabase & sinkronisasi |
| 3 | Muhammad Ilyas Satria Fauzan | 230102090 | Pengujian & dokumentasi |

## Deskripsi Singkat

Mitra proyek ini adalah usaha penjualan daging sapi segar dan import milik Bapak Ahmad Surya Nurhakim di Pasar Cibeureum, Ciwidey. Masalah utama mitra adalah sering salah menghitung total belanja pelanggan, catatan stok, penjualan, bon, dan pesanan yang masih terpisah di buku, serta data yang belum dibackup.

Solusi yang dibuat adalah aplikasi pembukuan dan kasir berbasis HP Android dengan fitur:

- Kasir per kg / per nominal Rp dengan perhitungan otomatis (tunai, QRIS, bon)
- Pencatatan barang masuk, stok, dan penyesuaian stok (susut)
- Pencatatan bon/piutang pelanggan dan pembayarannya
- Pencatatan pesanan dari WhatsApp
- Dashboard KPI pemilik (omzet, keuntungan, stok, bon belum lunas)
- Login PIN dengan hak akses pemilik dan karyawan
- Mode offline (SQLite) dengan sinkronisasi ke cloud

Sistem memakai pendekatan **Cloud** tanpa perangkat IoT/microcontroller, karena mitra sudah memiliki timbangan digital dan masalah utamanya ada pada perhitungan dan pencatatan.

## Teknologi

| Bagian | Teknologi |
|--------|-----------|
| Aplikasi mobile | Flutter (Android) |
| Database lokal | SQLite |
| Komunikasi data | HTTP REST API (HTTPS, JSON) |
| Backend & database cloud | Supabase (PostgreSQL) |

## Struktur Repositori

```
.
├── app/                     # Aplikasi Flutter
│   ├── lib/main.dart
│   └── pubspec.yaml
├── supabase/
│   └── migrations/          # Skema database Supabase
└── README.md
```

## Menjalankan Proyek

**Backend (Supabase)**

1. Buat project baru di https://supabase.com.
2. Jalankan isi file `supabase/migrations/20261218000000_init_schema.sql` di menu SQL Editor.

**Aplikasi (Flutter)**

```bash
cd app
flutter create . --platforms android --org id.ac.umbandung
flutter pub get
flutter run --dart-define=SUPABASE_URL=<url-project> --dart-define=SUPABASE_ANON_KEY=<anon-key>
```
