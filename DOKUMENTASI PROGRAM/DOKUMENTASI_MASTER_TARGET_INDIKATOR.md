# Dokumentasi master_target_indikator.ascx

## Deskripsi Singkat
File ini adalah modul manajemen target indikator untuk dashboard pemeringkatan. Berisi logika backend untuk CRUD data target indikator, pengisian dropdown dinamis, filter data, dan pengelolaan target per fakultas.

---

## Daftar Fungsi Utama & Alur

### 1. `page_load()`
- **Tujuan:**
  - Inisialisasi halaman, autentikasi user, dan load data awal.
- **Alur:**
  1. Autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`, `CekAuthPemeringkatanAdmin()`
  2. Jika pertama kali load (bukan postback):
     - Panel list aktif, panel tambah nonaktif
     - Panggil `LoadDropdowns()`, `LoadFilterDropdowns()`, `NilaiAwal()`

### 2. `LoadDropdowns()`
- **Tujuan:**
  - Mengisi dropdown tahun akademik, pemeringkatan, dan indikator.
- **Alur:**
  1. Query ke `t_master_tahun_akademik`, `t_master_pemeringkatan`, dan `t_master_indikator`
  2. Isi dropdown sesuai hasil query

### 3. `LoadIndikatorByPemeringkatan()`
- **Tujuan:**
  - Mengisi dropdown indikator sesuai lembaga pemeringkatan yang dipilih.

### 4. `LoadFilterDropdowns()`
- **Tujuan:**
  - Mengisi dropdown filter tahun, pemeringkatan, dan indikator berdasarkan data yang ada.

### 5. `LoadFakultasData()`
- **Tujuan:**
  - Mengisi data fakultas untuk input target per fakultas.

### 6. `NilaiAwal()`
- **Tujuan:**
  - Mengambil dan menampilkan data target indikator dari database dengan filter.
- **Alur:**
  1. Query ke `t_pemeringkatan_target` (join master pemeringkatan & indikator)
  2. Filter berdasarkan dropdown filter jika ada
  3. Bind hasil ke GridView/list

### 7. Event Handler Dropdown
- **Tujuan:**
  - Meng-handle perubahan dropdown pemeringkatan untuk update indikator.

### 8. Helper Methods
- `ShowAlert()`, `ShowModal()`, `ExecuteQuery()`, dll

---

## Catatan
- Semua aksi CRUD target indikator menggunakan tabel `t_pemeringkatan_target`.
- Relasi ke master tahun akademik, pemeringkatan, indikator, dan fakultas.
- Proteksi akses menggunakan include cekauthpemeringkatan.ascx.
- Notifikasi menggunakan SweetAlert.
- Data ditampilkan dalam GridView/list dengan filter dinamis.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
