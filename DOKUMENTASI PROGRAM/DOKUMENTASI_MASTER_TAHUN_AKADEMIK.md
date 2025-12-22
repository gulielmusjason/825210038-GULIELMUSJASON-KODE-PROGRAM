# Dokumentasi master_tahun_akademik.ascx

## Deskripsi Singkat
File ini adalah modul manajemen master tahun akademik untuk dashboard pemeringkatan. Berisi logika backend untuk CRUD data tahun akademik, pengisian dropdown tahun, dan validasi data.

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
     - Panggil `PopulateTahunAkademikDropdown()`

### 2. `PopulateTahunAkademikDropdown()`
- **Tujuan:**
  - Mengisi dropdown tahun akademik dari tabel `dim_waktu` yang belum ada di master.
- **Alur:**
  1. Query tahun dari `dim_waktu` dan `t_master_tahun_akademik`
  2. Isi dropdown hanya dengan tahun yang belum ada di master

### 3. `NilaiAwal()`
- **Tujuan:**
  - Mengambil dan menampilkan data tahun akademik dari database.
- **Alur:**
  1. Query ke `t_master_tahun_akademik`
  2. Bind hasil ke GridView `dtMaster`
  3. Update info halaman

### 4. `btnTambah_Click()`
- **Tujuan:**
  - Menampilkan panel tambah data tahun akademik baru.
  - Mengisi dropdown tahun akademik.

### 5. `dtMaster_PageIndexChanged()`
- **Tujuan:**
  - Event handler untuk pagination GridView.

### 6. `UpdatePageInfo()`
- **Tujuan:**
  - Menampilkan info halaman aktif pada UI.

### 7. `ClearText()`
- **Tujuan:**
  - Mengosongkan field form input tahun akademik.

### 8. `btnKembali_Click()`
- **Tujuan:**
  - Kembali ke panel list dari panel tambah.

### 9. `btnTambahSimpan_Click()`
- **Tujuan:**
  - Menyimpan data tahun akademik baru atau update data.
  - Validasi input dan cek duplikasi.
- **Alur:**
  1. Validasi input
  2. Jika mode Simpan: cek duplikasi dengan `CekTahunAkademikExists()` lalu `CreateTahunAkademik()`
  3. Jika mode Update: `UpdateTahunAkademik()`

### 10. `CekTahunAkademikExists()`
- **Tujuan:**
  - Mengecek apakah tahun akademik sudah ada di database.

### 11. `dtMaster_RowCommand()`
- **Tujuan:**
  - Menangani aksi edit/hapus pada baris data.
  - Jika Edit: `EditPanel()`
  - Jika Delete: tampilkan modal konfirmasi

### 12. `EditPanel()`
- **Tujuan:**
  - Menampilkan panel edit data tahun akademik.
  - Mengisi field dengan data yang dipilih.

### 13. `CreateTahunAkademik()`
- **Tujuan:**
  - Menyimpan data tahun akademik baru ke database.

### 14. `UpdateTahunAkademik()`
- **Tujuan:**
  - Update data tahun akademik yang sudah ada.

### 15. Helper Methods
- `ShowAlert()`, `ShowModal()`, `ExecuteQuery()`, dll

---

## Catatan
- Semua aksi CRUD menggunakan tabel `t_master_tahun_akademik`.
- Dropdown tahun hanya menampilkan tahun yang belum ada di master.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Notifikasi menggunakan SweetAlert.
- Data ditampilkan dalam GridView dengan pagination.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
