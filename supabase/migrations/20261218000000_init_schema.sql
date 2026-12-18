-- Skema awal database Supabase
-- Aplikasi Pembukuan dan Kasir UMKM Daging Sapi (Kelompok 03)
-- Mengacu pada Tabel 3.3 Rancangan Tabel Database (Tugas 4)

create extension if not exists pgcrypto;

-- 1. pengguna
create table public.pengguna (
  id            uuid primary key default gen_random_uuid(),
  nama          text not null,
  peran         text not null check (peran in ('pemilik', 'karyawan')),
  pin_hash      text not null,               -- PIN disimpan dalam bentuk hash
  dibuat_pada   timestamptz not null default now()
);

-- 2. produk
create table public.produk (
  id                 uuid primary key default gen_random_uuid(),
  jenis_daging       text not null unique,
  harga_beli_per_kg  numeric(12,2) not null check (harga_beli_per_kg >= 0),
  harga_jual_per_kg  numeric(12,2) not null check (harga_jual_per_kg >= 0),
  aktif              boolean not null default true,
  diperbarui_pada    timestamptz not null default now()
);

-- 3. barang_masuk
create table public.barang_masuk (
  id                 uuid primary key default gen_random_uuid(),
  tanggal            date not null default current_date,
  produk_id          uuid not null references public.produk(id),
  berat_kg           numeric(10,3) not null check (berat_kg > 0),
  harga_beli_per_kg  numeric(12,2) not null check (harga_beli_per_kg >= 0),
  total_modal        numeric(14,2) generated always as (berat_kg * harga_beli_per_kg) stored,
  nama_pemasok       text,
  pengguna_id        uuid references public.pengguna(id),
  dibuat_pada        timestamptz not null default now()
);

-- 6. bon (dibuat sebelum penjualan karena direferensikan)
create table public.bon (
  id              uuid primary key default gen_random_uuid(),
  nama_pelanggan  text not null,
  jumlah_bon      numeric(14,2) not null check (jumlah_bon >= 0),
  saldo_bon       numeric(14,2) not null check (saldo_bon >= 0),
  status_lunas    boolean generated always as (saldo_bon = 0) stored,
  dibuat_pada     timestamptz not null default now()
);

-- 4. penjualan
create table public.penjualan (
  id            uuid primary key default gen_random_uuid(),
  produk_id     uuid not null references public.produk(id),
  berat_kg      numeric(10,3) not null check (berat_kg > 0),
  total_harga   numeric(14,2) not null check (total_harga >= 0),
  cara_bayar    text not null check (cara_bayar in ('tunai', 'qris', 'bon')),
  bon_id        uuid references public.bon(id),
  pengguna_id   uuid references public.pengguna(id),
  dibatalkan    boolean not null default false,
  waktu         timestamptz not null default now(),
  constraint penjualan_bon_wajib check (cara_bayar <> 'bon' or bon_id is not null)
);

-- 5. penyesuaian_stok
create table public.penyesuaian_stok (
  id              uuid primary key default gen_random_uuid(),
  produk_id       uuid not null references public.produk(id),
  berat_susut_kg  numeric(10,3) not null check (berat_susut_kg > 0),
  keterangan      text,
  tanggal         date not null default current_date
);

-- 7. pembayaran_bon
create table public.pembayaran_bon (
  id            uuid primary key default gen_random_uuid(),
  bon_id        uuid not null references public.bon(id),
  jumlah_bayar  numeric(14,2) not null check (jumlah_bayar > 0),
  tanggal       date not null default current_date
);

-- 8. pesanan
create table public.pesanan (
  id              uuid primary key default gen_random_uuid(),
  nama_pelanggan  text not null,
  produk_id       uuid not null references public.produk(id),
  berat_kg        numeric(10,3) not null check (berat_kg > 0),
  pengambilan     text not null check (pengambilan in ('kios', 'antar')),
  alamat          text,
  status          text not null default 'baru' check (status in ('baru', 'disiapkan', 'selesai')),
  dibuat_pada     timestamptz not null default now()
);

-- 9. riwayat_koreksi
create table public.riwayat_koreksi (
  id             uuid primary key default gen_random_uuid(),
  nama_tabel     text not null,
  data_id        uuid not null,
  aksi           text not null check (aksi in ('koreksi', 'batal')),
  data_sebelum   jsonb,
  data_sesudah   jsonb,
  pengguna_id    uuid references public.pengguna(id),
  waktu          timestamptz not null default now()
);

-- View stok per produk: barang masuk - penjualan (tidak batal) - susut
create view public.stok_produk as
select
  p.id as produk_id,
  p.jenis_daging,
  coalesce((select sum(bm.berat_kg) from public.barang_masuk bm where bm.produk_id = p.id), 0)
  - coalesce((select sum(pj.berat_kg) from public.penjualan pj where pj.produk_id = p.id and not pj.dibatalkan), 0)
  - coalesce((select sum(ps.berat_susut_kg) from public.penyesuaian_stok ps where ps.produk_id = p.id), 0)
    as stok_kg
from public.produk p;

-- Row Level Security aktif di semua tabel (policy hak akses ditambahkan pada tahap berikutnya)
alter table public.pengguna         enable row level security;
alter table public.produk           enable row level security;
alter table public.barang_masuk     enable row level security;
alter table public.bon              enable row level security;
alter table public.penjualan        enable row level security;
alter table public.penyesuaian_stok enable row level security;
alter table public.pembayaran_bon   enable row level security;
alter table public.pesanan          enable row level security;
alter table public.riwayat_koreksi  enable row level security;
