# Dokumentasi dashboard_qswur.ascx

## Deskripsi Singkat
File ini adalah modul dashboard untuk pemeringkatan QS WUR (Quacquarelli Symonds World University Rankings). Berisi logika backend untuk menampilkan data, statistik, dan visualisasi terkait dosen, mahasiswa, dan indikator pemeringkatan berbasis data warehouse.

---

## Daftar Fungsi Utama & Alur

### 1. `Page_Load()`
- **Tujuan:**
  - Inisialisasi halaman, autentikasi user, dan load data awal dashboard.
- **Alur:**
  1. Autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`
  2. Jika pertama kali load (bukan postback):
     - `LoadPemeringkatan()`
     - `LoadYearDropdown()`
     - `LoadFakultasDropdown()`
     - `LoadDashboardKPIData()`
     - `LoadDashboardData()`
     - `LoadAndConfigureCharts()`

### 2. `LoadPemeringkatan()`
- **Tujuan:**
  - Mengambil info pemeringkatan dari database berdasarkan nama file.
  - Set judul dashboard dan session id_pemeringkatan.
- **Alur:**
  1. Query ke `t_master_pemeringkatan` berdasarkan nama file.
  2. Jika tidak ditemukan, redirect ke index.
  3. Set judul dan session.

### 3. `LoadYearDropdown()`
- **Tujuan:**
  - Mengisi dropdown tahun dari tabel `dim_waktu`.
- **Alur:**
  1. Query distinct tahun.
  2. Isi dropdown dan set tahun aktif.

### 4. `LoadFakultasDropdown()`
- **Tujuan:**
  - Mengisi dropdown fakultas sesuai role user.
- **Alur:**
  1. Jika admin/superadmin: tampilkan semua fakultas.
  2. Jika user biasa: tampilkan fakultas sesuai hak akses.

### 5. `ddlTahun_SelectedIndexChanged()` & `ddlFakultas_SelectedIndexChanged()`
- **Tujuan:**
  - Event handler saat dropdown tahun/fakultas berubah.
  - Reload data dashboard dan chart.

### 6. `LoadDashboardKPIData()`
- **Tujuan:**
  - Mengambil dan menghitung data KPI utama (rasio dosen/mahasiswa, internasional, dsb).
- **Alur:**
  1. Query total mahasiswa, dosen, mahasiswa internasional, dosen internasional.
  2. Hitung rasio dan tampilkan di dashboard KPI.

### 7. `LoadFacultyStaffData()`
- **Tujuan:**
  - Mengambil data dosen full-time/part-time berdasarkan status dan tahun.
- **Alur:**
  1. Query status dosen (S10: full-time, S15: part-time).
  2. Simpan hasil ke variabel untuk ditampilkan di UI.

---

## Variabel Penting
- `chartConfigJson`, `clusterStatsHtml`, `clusterSilhouetteScore`, dll: Untuk konfigurasi chart dan statistik clustering.
- `facultyStaffFullTime`, `facultyStaffPartTime`, dll: Untuk data dosen berdasarkan status dan gender.

---

## Catatan
- File ini menggunakan koneksi ke beberapa database (pemeringkatan, lintar, hrd).
- Semua query data menggunakan helper: `isidatapemer`, `isidatapemer2`, dst.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Data dashboard dan chart di-load dinamis sesuai tahun/fakultas yang dipilih user.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
