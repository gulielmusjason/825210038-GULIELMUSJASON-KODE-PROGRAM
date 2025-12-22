# Dokumentasi master_lembaga.ascx

## Deskripsi Singkat
File ini adalah modul manajemen master lembaga pemeringkatan untuk dashboard. Berisi logika backend untuk CRUD data lembaga pemeringkatan dan pengelolaan indikator yang terkait dengan masing-masing lembaga.

---

## Daftar Fungsi Utama & Alur

### 1. `page_load()`
- **Tujuan:**
  - Inisialisasi halaman, autentikasi user, dan load data awal.
- **Alur:**
  1. Autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`, `CekAuthPemeringkatanAdmin()`
  2. Jika pertama kali load (bukan postback):
     - Panel list aktif, panel tambah & kelola indikator nonaktif
     - Panggil `NilaiAwal()`

### 2. `NilaiAwal()`
- **Tujuan:**
  - Mengambil dan menampilkan data lembaga pemeringkatan dari database (dengan/ tanpa filter pencarian).
- **Alur:**
  1. Query ke `t_master_pemeringkatan` (dengan filter jika ada input search)
  2. Bind hasil ke GridView `dtMaster`
  3. Update info halaman

### 3. `LoadIndikator()`
- **Tujuan:**
  - Mengambil dan menampilkan data indikator yang terkait dengan lembaga terpilih.
- **Alur:**
  1. Query ke `t_master_indikator` dan `t_pemeringkatan_indikator` (dengan filter jika ada input search)
  2. Bind hasil ke GridView `dtIndikator`
  3. Update status checkbox dan select all

### 4. `btnClearSearch_Click()` & `btnClearSearchIndikator_Click()`
- **Tujuan:**
  - Menghapus filter pencarian dan reload data.

### 5. `btnTambah_Click()`
- **Tujuan:**
  - Menampilkan panel tambah data baru.

### 6. `dtMaster_PageIndexChanged()`
- **Tujuan:**
  - Event handler untuk pagination GridView.

### 7. `UpdatePageInfo()`
- **Tujuan:**
  - Menampilkan info halaman aktif pada UI.

### 8. `btnKembali_Click()` & `btnKembaliIndikator_Click()`
- **Tujuan:**
  - Kembali ke panel list dari panel tambah/kelola indikator.

### 9. `btnEditIndikator_Click()`
- **Tujuan:**
  - Mengaktifkan/menonaktifkan mode edit pada daftar indikator.

### 10. `btnSimpanIndikator_Click()`
- **Tujuan:**
  - Menyimpan perubahan indikator yang terkait dengan lembaga ke database.
- **Alur:**
  1. Hapus semua relasi indikator-lembaga untuk id terpilih
  2. Insert relasi baru sesuai checkbox yang dicentang

### 11. Helper Methods
- `ClearText()`, `ClearTextIndikator()`, `ShowAlert()`, `ExecuteQuery()`, dll

---

## Catatan
- Semua aksi CRUD lembaga menggunakan tabel `t_master_pemeringkatan`.
- Relasi lembaga-indikator menggunakan tabel `t_pemeringkatan_indikator`.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Notifikasi menggunakan SweetAlert.
- Data ditampilkan dalam GridView dengan pagination dan pencarian.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
