# Dokumentasi Alur Master Data

## Ringkasan Alur Proses


1. **Inisialisasi & Autentikasi**
   - Saat halaman dimuat, fungsi: `page_load()`
   - Fungsi autentikasi: `cekauthlintar()`, `CekAuthPemeringkatan()`, `CekAuthPemeringkatanAdmin()`
   - Status ETL dicek: `GetSessionETLStatus()`, `GetGlobalETLStatus()`
   - Jika ETL berjalan, UI update status dan progress.

2. **Trigger ETL (Extract, Transform, Load)**
   - User klik tombol "Perbarui Data" → memicu: `ETLData()`
   - Fungsi pengecekan status global: `GetGlobalETLStatus()`
   - Jika idle, set status: `SetGlobalETLStatus()`
   - Proses ETL dijalankan di background thread (`Task.Run`), range tahun diambil dari dropdown.

3. **Proses ETL (RunETLProcess)**
   - Fungsi utama: `RunETLProcess(rangeTahun)`
   - 33 langkah ETL dijalankan berurutan:
     1. `ClearAllData()` — hapus semua data lama (dim, fact, staging, clustering)
     2. `ETL_dim_*()` — load data master (fakultas, prodi, waktu, dosen, mahasiswa, dsb)
     3. `ETL_fact_*()` — load data fakta (dosen, mahasiswa, penelitian, PKM, dsb)
   - Setiap langkah update progress: `SetGlobalETLProgress()`
   - Jika error, proses dihentikan, data dibersihkan ulang, status error: `SetGlobalETLStatus()`

4. **Progress & Status Monitoring**
   - UI polling AJAX ke `StatusHandler.ashx` setiap 2-3 detik
   - Status, progress, error diambil dari session/application: `Session("ETLStatus")`, `Session("ETLProgress")`, dll
   - Progress bar dan status indicator diupdate di halaman

5. **Selesai/Log**
   - Jika ETL selesai, status di-set ke "completed": `SetGlobalETLStatus("completed")`
   - Log proses ETL dicatat: `InsertETLLog()`
   - User dapat menjalankan proses clustering setelah ETL sukses

6. **Clustering (Opsional)**
   - User klik tombol clustering → memicu: `ClusteringData()`
   - Validasi tahun dan status ETL: `GetGlobalETLStatus()`, pengecekan data di `dim_waktu`
   - Proses clustering: `RunClusteringDosenMahasiswa()`, `RunClusteringGenderMahasiswa()`
   - Progress clustering diupdate: `SetGlobalETLProgress()`
   - Hasil clustering disimpan, status diupdate

---

## Diagram Alur Sederhana

### Urutan Alur Proses Master Data

1. Halaman dimuat → Autentikasi user dan admin
2. Cek status ETL (session & global)
   - Jika status "idle": tombol ETL aktif
   - Jika status "running": tampilkan progress
3. User klik tombol ETL
4. Cek status global ETL
   - Jika "idle": jalankan ETL di background
5. Jalankan 33 step ETL secara berurutan
6. Update progress setiap langkah
7. Jika selesai:
   - Set status "completed"
   - Insert log ETL
   - User bisa menjalankan clustering
8. Jika error:
   - Set status "error" dan lakukan cleanup
9. User bisa menjalankan clustering data (opsional)
10. Progress clustering diupdate hingga selesai/error

---

## Penjelasan Komponen Utama

- **Autentikasi**: Cek hak akses user dan admin sebelum proses ETL/Clustering.
- **Status ETL**: Disimpan di session (per user) dan application (global/lock).
- **ETLData**: Event handler tombol ETL, memulai proses ETL jika tidak ada proses lain.
- **RunETLProcess**: Menjalankan seluruh pipeline ETL (33 langkah), update progress setiap step.
- **Polling Status**: AJAX ke StatusHandler.ashx untuk update progress bar dan status di UI.
- **InsertETLLog**: Mencatat log proses ETL ke database.
- **ClusteringData**: Proses clustering hanya bisa dijalankan jika ETL sudah sukses.

---

## Catatan
- Hanya satu proses ETL/Clustering yang bisa berjalan dalam satu waktu (global lock).
- Semua proses berjalan di background, UI tetap responsif.
- Progress dan error handling real-time.

---

**Dokumentasi dibuat pada:** 22 Desember 2025
