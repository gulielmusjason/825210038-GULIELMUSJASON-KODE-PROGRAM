# Dokumentasi master_indikator.ascx

## Deskripsi Singkat
File ini adalah modul manajemen master indikator untuk dashboard pemeringkatan. Berisi logika backend untuk CRUD (Create, Read, Update, Delete) data indikator yang digunakan dalam sistem pemeringkatan.

---

## Daftar Fungsi Utama & Alur

### 1. `page_load()`
- **Tujuan:**
  - Inisialisasi halaman, autentikasi user, dan load data awal.
- **Alur:**
  1. Autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`, `CekAuthPemeringkatanAdmin()`
  2. Jika pertama kali load (bukan postback):
     - Panel list aktif, panel tambah nonaktif
     - Panggil `NilaiAwal()`

### 2. `NilaiAwal()`
- **Tujuan:**
  - Mengambil dan menampilkan data indikator dari database (dengan/ tanpa filter pencarian).
- **Alur:**
  1. Query ke `t_master_indikator` (dengan filter jika ada input search)
  2. Bind hasil ke GridView `dtMaster`
  3. Update info halaman

### 3. `btnClearSearch_Click()`
- **Tujuan:**
  - Menghapus filter pencarian dan reload data.

### 4. `btnTambah_Click()`
- **Tujuan:**
  - Menampilkan panel tambah data baru.

### 5. `dtMaster_PageIndexChanged()`
- **Tujuan:**
  - Event handler untuk pagination GridView.

### 6. `UpdatePageInfo()`
- **Tujuan:**
  - Menampilkan info halaman aktif pada UI.

### 7. `btnKembali_Click()`
- **Tujuan:**
  - Kembali ke panel list dari panel tambah/edit.

### 8. `btnTambahSimpan_Click()`
- **Tujuan:**
  - Menyimpan data baru atau update data indikator.
- **Alur:**
  1. Validasi input.
  2. Jika mode Simpan: `CreateIndikator()`
  3. Jika mode Update: `UpdateIndikator()`

### 9. `dtMaster_RowCommand()`
- **Tujuan:**
  - Menangani aksi edit/hapus pada baris data.
- **Alur:**
  1. Jika Edit: `EditPanel()`
  2. Jika Delete: tampilkan modal konfirmasi

### 10. `EditPanel()`
- **Tujuan:**
  - Menampilkan panel edit data indikator.

### 11. `CreateIndikator()`
- **Tujuan:**
  - Menyimpan data indikator baru ke database.

### 12. `UpdateIndikator()`
- **Tujuan:**
  - Update data indikator yang sudah ada.

### 13. `DeleteIndikator()`
- **Tujuan:**
  - Menghapus data indikator dari database.

### 14. `btnAccept_Click()`
- **Tujuan:**
  - Menangani konfirmasi modal untuk delete.

### 15. Helper Methods
- `ShowAlert()`, `ShowModal()`, `ExecuteQuery()`, `ClearText()`

---

## Catatan
- Semua aksi CRUD menggunakan tabel `t_master_indikator`.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Notifikasi menggunakan SweetAlert.
- Data ditampilkan dalam GridView dengan pagination dan pencarian.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
