# Dokumentasi master_operator.ascx

## Deskripsi Singkat
File ini adalah modul manajemen operator (user/admin/superadmin) untuk dashboard pemeringkatan. Berisi logika backend untuk CRUD data operator, pencarian pegawai, dan pengelolaan hak akses operator ke fakultas.

---

## Daftar Fungsi Utama & Alur

### 1. `page_load()`
- **Tujuan:**
  - Inisialisasi halaman, autentikasi user, dan load data awal.
- **Alur:**
  1. Autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`, `CekAuthPemeringkatanAdmin()`
  2. Jika pertama kali load (bukan postback):
     - Panel list aktif, panel tambah/cari operator/fakultas diatur
     - Panggil `NilaiAwal()`
     - Set event enter pada textbox pencarian

### 2. `NilaiAwal()`
- **Tujuan:**
  - Mengambil dan menampilkan data operator dari database (dengan filter role sesuai session).
  - Join data pegawai dari HRD untuk menampilkan nama.
- **Alur:**
  1. Query ke `t_master_operator` (filter role)
  2. Query ke `t_pegawai` (HRD)
  3. Join data dan tampilkan di GridView `dtMaster`
  4. Update info halaman

### 3. `btnTambah_Click()`
- **Tujuan:**
  - Menampilkan panel tambah data operator baru.

### 4. `btnCariOperatorSearch_Click()` & `CariOperator()`
- **Tujuan:**
  - Menampilkan panel pencarian pegawai dari HRD yang belum menjadi operator.
  - Hasil pencarian di-bind ke GridView `dtCariOperator`.

### 5. `dtCariOperator_RowCommand()`
- **Tujuan:**
  - Memilih pegawai dari hasil pencarian untuk diinput sebagai operator.
  - Jika role user, tampilkan panel pilih fakultas.

### 6. `dtMaster_PageIndexChanged()`
- **Tujuan:**
  - Event handler untuk pagination GridView.

### 7. `UpdatePageInfo()`
- **Tujuan:**
  - Menampilkan info halaman aktif pada UI.

### 8. `ClearText()`
- **Tujuan:**
  - Mengosongkan field form input operator.

### 9. `btnKembali_Click()`
- **Tujuan:**
  - Kembali ke panel list dari panel tambah/cari operator.

### 10. `btnTambahSimpan_Click()`
- **Tujuan:**
  - Menyimpan data operator baru ke database.
  - Validasi input dan hak akses fakultas jika role user.

### 11. Helper Methods
- `PopulateRoleDropdown()`, `PopulateFakultasCheckboxes()`, `ShowAlert()`, dll

---

## Catatan
- Semua aksi CRUD operator menggunakan tabel `t_master_operator`.
- Data pegawai diambil dari tabel HRD `t_pegawai`.
- Hak akses fakultas untuk user diatur melalui checkbox fakultas.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Notifikasi menggunakan SweetAlert.
- Data ditampilkan dalam GridView dengan pagination dan pencarian.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
