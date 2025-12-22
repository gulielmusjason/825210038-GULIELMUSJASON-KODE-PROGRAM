# Dokumentasi cekauthpemeringkatan.ascx

## Deskripsi Singkat
File ini berisi kumpulan fungsi autentikasi dan otorisasi untuk modul pemeringkatan pada aplikasi dashboard. Fungsi-fungsi di dalamnya memastikan hanya user dengan hak akses yang sesuai (admin/superadmin) yang dapat mengakses fitur tertentu.

---

## Daftar Fungsi dan Alur

### 1. `CekAuthPemeringkatan()`
- **Tujuan:**
  - Mengecek apakah user sudah login (memiliki session `idlintar`).
  - Mengecek dan mengisi session `pemerRole` dari database jika belum ada.
  - Jika role user adalah `superadmin`, set session `superAdmin` ke "yes".
  - Jika tidak ditemukan, redirect ke halaman utama.
- **Alur:**
  1. Cek session `idlintar`. Jika kosong, redirect ke home.
  2. Jika session `pemerRole` kosong, query role user dari database.
  3. Jika role ditemukan, set session `pemerRole` dan (jika superadmin) set session `superAdmin`.
  4. Jika tidak ditemukan, redirect ke home.

### 2. `CekAuthPemeringkatanAdmin()`
- **Tujuan:**
  - Memastikan user adalah admin atau superadmin.
  - Jika tidak, redirect ke halaman akses ditolak.
- **Alur:**
  1. Cek session `pemerRole`. Jika kosong, redirect ke akses ditolak.
  2. Jika role bukan `admin` atau `superadmin`, redirect ke akses ditolak.

### 3. `CekAuthPemeringkatanSuperAdmin()`
- **Tujuan:**
  - Memastikan user adalah superadmin.
  - Jika tidak, redirect ke halaman akses ditolak.
- **Alur:**
  1. Cek session `pemerRole`. Jika kosong, redirect ke akses ditolak.
  2. Jika role bukan `superadmin`, redirect ke akses ditolak.

### 4. `RedirectToAccessDenied()`
- **Tujuan:**
  - Menampilkan pesan akses ditolak dan redirect ke halaman index dashboard pemeringkatan.
- **Alur:**
  1. Kosongkan body halaman.
  2. Tampilkan popup error menggunakan SweetAlert.
  3. Redirect ke `/dashboard_pemeringkatan/index.aspx` setelah popup.

### 5. `RedirectToHomePage()`
- **Tujuan:**
  - Menampilkan pesan akses ditolak dan redirect ke halaman utama aplikasi.
- **Alur:**
  1. Kosongkan body halaman.
  2. Tampilkan popup error menggunakan SweetAlert.
  3. Redirect ke `http://10.200.120.83/utama.aspx` setelah popup.

---

## Catatan
- Semua fungsi redirect menggunakan SweetAlert untuk notifikasi user.
- Session yang digunakan: `idlintar`, `pemerRole`, `superAdmin`.
- Query role user diambil dari tabel `t_master_operator`.
- File ini wajib di-include pada setiap halaman yang membutuhkan proteksi akses pemeringkatan.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
