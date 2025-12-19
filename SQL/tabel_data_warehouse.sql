USE pemeringkatan;
GO

DROP TABLE IF EXISTS stg_t_pegawai_dosen;
DROP TABLE IF EXISTS stg_tjadwal_dosen;
DROP TABLE IF EXISTS stg_t_dosen_tamu;
DROP TABLE IF EXISTS stg_treg_mahasiswa;
DROP TABLE IF EXISTS stg_tjurus3;
DROP TABLE IF EXISTS stg_exchange_outbound;
DROP TABLE IF EXISTS stg_exchange_inbound;
DROP TABLE IF EXISTS stg_penelitian_dosen;
DROP TABLE IF EXISTS stg_luaran_penelitian_dosen;
DROP TABLE IF EXISTS stg_pkm_dosen;
DROP TABLE IF EXISTS stg_luaran_pkm_dosen;


DROP TABLE IF EXISTS fact_luaran_pkm_dosen;
DROP TABLE IF EXISTS fact_pkm_dosen;
DROP TABLE IF EXISTS fact_luaran_penelitian_dosen;
DROP TABLE IF EXISTS fact_penelitian_dosen;
DROP TABLE IF EXISTS fact_exchange_inbound;
DROP TABLE IF EXISTS fact_exchange_outbound;
DROP TABLE IF EXISTS fact_mahasiswa;
DROP TABLE IF EXISTS fact_dosen_tamu;
DROP TABLE IF EXISTS fact_dosen;

DROP TABLE IF EXISTS dim_pkm_dosen;
DROP TABLE IF EXISTS dim_skema_pkm;
DROP TABLE IF EXISTS dim_jenis_luaran_pkm;

DROP TABLE IF EXISTS dim_penelitian_dosen;
DROP TABLE IF EXISTS dim_skema_penelitian;
DROP TABLE IF EXISTS dim_jenis_luaran_penelitian;

DROP TABLE IF EXISTS dim_program_exchange_inbound;
DROP TABLE IF EXISTS dim_kode_program_exchange_inbound;
DROP TABLE IF EXISTS dim_peserta_exchange_inbound;

DROP TABLE IF EXISTS dim_program_exchange_outbound;
DROP TABLE IF EXISTS dim_kode_program_exchange_outbound;
DROP TABLE IF EXISTS dim_peserta_exchange_outbound;

DROP TABLE IF EXISTS dim_universitas;
DROP TABLE IF EXISTS dim_mahasiswa;
DROP TABLE IF EXISTS dim_negara;
DROP TABLE IF EXISTS dim_dosen_tamu;
DROP TABLE IF EXISTS dim_pendidikan;
DROP TABLE IF EXISTS dim_dosen;
DROP TABLE IF EXISTS dim_status_dosen;
DROP TABLE IF EXISTS dim_waktu;
DROP TABLE IF EXISTS dim_prodi;
DROP TABLE IF EXISTS dim_fakultas;

CREATE TABLE dim_fakultas (
    kd_fakultas VARCHAR(3) PRIMARY KEY,
    nm_fakultas NVARCHAR(50)
);

CREATE TABLE dim_prodi (
	kd_prodi VARCHAR(3) PRIMARY KEY,
	nm_prodi VARCHAR(50),
	kd_fakultas VARCHAR(3),
	CONSTRAINT fk_prodi_fakultas FOREIGN KEY (kd_fakultas) REFERENCES dim_fakultas(kd_fakultas)
);

CREATE TABLE dim_waktu (
    id_waktu INT PRIMARY KEY,
    tahun INT,
	semester TINYINT,
	start_date DATETIME,
    end_date DATETIME
);

CREATE TABLE dim_status_dosen (
    kd_status VARCHAR(3) PRIMARY KEY,
    nm_status VARCHAR(50)
);

CREATE TABLE dim_dosen (
    nik NVARCHAR(8) PRIMARY KEY,
    nm_dosen NVARCHAR(100),
    gelar NVARCHAR(50),
    jenis_kelamin CHAR(1)
);

CREATE TABLE dim_pendidikan (
    kd_pendidikan CHAR(2) PRIMARY KEY,
    nm_pendidikan VARCHAR(30),
    kd_jenjang CHAR(1)
);

CREATE TABLE dim_dosen_tamu (
    id_dosen_tamu INT PRIMARY KEY,
    gelar VARCHAR(50),
    nm_depan VARCHAR(100),
    nm_belakang VARCHAR(100)
);


CREATE TABLE dim_negara (
	id_negara INT PRIMARY KEY,
    kd_negara VARCHAR(5),
    nm_negara VARCHAR(150)
);

CREATE TABLE dim_mahasiswa (
    nim CHAR(9) PRIMARY KEY,
    nm_mahasiswa NVARCHAR(100),
    jenis_kelamin CHAR(1)
);

CREATE TABLE dim_peserta_exchange_outbound (
    id_peserta BIGINT PRIMARY KEY,
    nim CHAR(9),
    nm_mahasiswa VARCHAR(150),
	jenis_kelamin CHAR(1)
);

CREATE TABLE dim_kode_program_exchange_outbound (
    kd_program VARCHAR(2) PRIMARY KEY,
    nm_program VARCHAR(120),
);

CREATE TABLE dim_program_exchange_outbound (
    id_program BIGINT PRIMARY KEY,
    tujuan VARCHAR(MAX)
);

CREATE TABLE dim_universitas (
    id_universitas INT PRIMARY KEY,
    nm_universitas VARCHAR(150)
);

CREATE TABLE dim_peserta_exchange_inbound(
    id_peserta BIGINT PRIMARY KEY,
    nim CHAR(9),
    nm_mahasiswa VARCHAR(150),
	jenis_kelamin CHAR(1)
);

CREATE TABLE dim_kode_program_exchange_inbound (
    kd_program VARCHAR(2) PRIMARY KEY,
    nm_program VARCHAR(120),
);

CREATE TABLE dim_program_exchange_inbound (
    id_program BIGINT PRIMARY KEY,
    tujuan VARCHAR(MAX)
);

CREATE TABLE dim_skema_penelitian (
	id_skema INT PRIMARY KEY,
	nm_skema VARCHAR(50)
);

CREATE TABLE dim_jenis_luaran_penelitian (
	kd_luaran VARCHAR(1) PRIMARY KEY,
	nm_luaran VARCHAR(255),
	publikasi VARCHAR(1)
);

CREATE TABLE dim_penelitian_dosen (
	id_penelitian BIGINT PRIMARY KEY,
	judul VARCHAR(500)
);

CREATE TABLE dim_jenis_luaran_pkm (
	kd_luaran VARCHAR(1) PRIMARY KEY,
	nm_luaran VARCHAR(255),
	publikasi VARCHAR(1)
);

CREATE TABLE dim_skema_pkm (
	id_skema INT PRIMARY KEY,
	nm_skema VARCHAR(50)
);

CREATE TABLE dim_pkm_dosen (
	id_pkm BIGINT PRIMARY KEY,
	judul VARCHAR(500)
);

CREATE TABLE fact_dosen (
    nik NVARCHAR(8),
    kd_prodi VARCHAR(3),
    kd_status VARCHAR(3),
	kd_pendidikan CHAR(2),
    id_waktu INT,
    CONSTRAINT FK_fact_dosen_dosen FOREIGN KEY (nik) REFERENCES dim_dosen(nik),
    CONSTRAINT FK_fact_dosen_prodi FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
    CONSTRAINT FK_fact_dosen_status FOREIGN KEY (kd_status) REFERENCES dim_status_dosen(kd_status),
	CONSTRAINT FK_fact_dosen_pendidikan FOREIGN KEY (kd_pendidikan) REFERENCES dim_pendidikan(kd_pendidikan),
    CONSTRAINT FK_fact_dosen_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_dosen_tamu (
    id_dosen_tamu INT,
	kd_prodi VARCHAR(3),
	id_negara INT,
	id_universitas INT,
    id_waktu INT,
    CONSTRAINT PK_fact_dosen_tamu PRIMARY KEY (id_dosen_tamu),
    CONSTRAINT FK_fact_dosen_tamu_dosen FOREIGN KEY (id_dosen_tamu) REFERENCES dim_dosen_tamu(id_dosen_tamu),
	CONSTRAINT FK_fact_dosen_tamu_prod FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
    CONSTRAINT FK_fact_dosen_tamu_negara FOREIGN KEY (id_negara) REFERENCES dim_negara(id_negara),
	CONSTRAINT FK_fact_dosen_tamu_univ FOREIGN KEY (id_universitas) REFERENCES dim_universitas(id_universitas),
    CONSTRAINT FK_fact_dosen_tamu_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_mahasiswa (
    nim CHAR(9),
    kd_prodi VARCHAR(3),
    id_waktu INT,
    CONSTRAINT FK_fact_mhs_mhs FOREIGN KEY (nim) REFERENCES dim_mahasiswa(nim),
    CONSTRAINT FK_fact_mhs_prod FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
    CONSTRAINT FK_fact_mhs_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_exchange_outbound (
	id_peserta BIGINT,
	kd_prodi VARCHAR(3),
    id_program BIGINT,
    kd_program VARCHAR(2),
    id_negara INT,
    id_universitas INT,
    id_waktu INT,
	durasi_bulan INT,
	CONSTRAINT FK_feo_peserta FOREIGN KEY (id_peserta) REFERENCES dim_peserta_exchange_outbound(id_peserta),
	CONSTRAINT FK_feo_prodi FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
    CONSTRAINT FK_feo_program FOREIGN KEY (id_program) REFERENCES dim_program_exchange_outbound(id_program),
    CONSTRAINT FK_feo_kodeprogram FOREIGN KEY (kd_program) REFERENCES dim_kode_program_exchange_outbound(kd_program),
    CONSTRAINT FK_feo_negara FOREIGN KEY (id_negara) REFERENCES dim_negara(id_negara),
    CONSTRAINT FK_feo_univ FOREIGN KEY (id_universitas) REFERENCES dim_universitas(id_universitas),
    CONSTRAINT FK_feo_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_exchange_inbound (
	id_peserta BIGINT,
    id_program BIGINT,
    kd_program VARCHAR(2),
    id_negara INT,
    id_universitas INT,
    id_waktu INT,
	durasi_bulan INT,
	CONSTRAINT FK_fei_peserta FOREIGN KEY (id_peserta) REFERENCES dim_peserta_exchange_inbound(id_peserta),
    CONSTRAINT FK_fei_program FOREIGN KEY (id_program) REFERENCES dim_program_exchange_inbound(id_program),
    CONSTRAINT FK_fei_kodeprogram FOREIGN KEY (kd_program) REFERENCES dim_kode_program_exchange_inbound(kd_program),
    CONSTRAINT FK_fei_negara FOREIGN KEY (id_negara) REFERENCES dim_negara(id_negara),
    CONSTRAINT FK_fei_univ FOREIGN KEY (id_universitas) REFERENCES dim_universitas(id_universitas),
    CONSTRAINT FK_fei_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);


CREATE TABLE fact_penelitian_dosen (
	id_penelitian BIGINT,
	kd_prodi VARCHAR(3),
	id_skema INT,
	id_waktu INT,
	dana_usulan BIGINT,
	dana_usulan_reviewer BIGINT,
	dana_honor_disetujui BIGINT,
	dana_penelitian_disetujui BIGINT,
	CONSTRAINT FK_fpd_penelitian FOREIGN KEY (id_penelitian) REFERENCES dim_penelitian_dosen(id_penelitian),
	CONSTRAINT FK_fpd_skema FOREIGN KEY (id_skema) REFERENCES dim_skema_penelitian(id_skema),
	CONSTRAINT FK_fpd_prod FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
	CONSTRAINT FK_fpd_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_luaran_penelitian_dosen (
	id_penelitian BIGINT,
	kd_luaran VARCHAR(1),
	kd_prodi VARCHAR(3),
	id_skema INT,
	id_waktu INT,
	CONSTRAINT FK_flpd_penelitian FOREIGN KEY (id_penelitian) REFERENCES dim_penelitian_dosen(id_penelitian),
	CONSTRAINT FK_flpd_jenisluaran FOREIGN KEY (kd_luaran) REFERENCES dim_jenis_luaran_penelitian(kd_luaran),
	CONSTRAINT FK_flpd_skema FOREIGN KEY (id_skema) REFERENCES dim_skema_penelitian(id_skema),
	CONSTRAINT FK_flpd_prod FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
	CONSTRAINT FK_flpd_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);


CREATE TABLE fact_pkm_dosen (
	id_pkm BIGINT,
	kd_prodi VARCHAR(3),
	id_skema INT,
	id_waktu INT,
	dana_usulan BIGINT,
	dana_usulan_reviewer BIGINT,
	dana_honor_disetujui BIGINT,
	dana_pkm_disetujui BIGINT,
	CONSTRAINT FK_fpk_pkm FOREIGN KEY (id_pkm) REFERENCES dim_pkm_dosen(id_pkm),
	CONSTRAINT FK_fpk_skema FOREIGN KEY (id_skema) REFERENCES dim_skema_pkm(id_skema),
	CONSTRAINT FK_fpk_prod FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
	CONSTRAINT FK_fpk_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE fact_luaran_pkm_dosen (
	id_pkm BIGINT,
	kd_luaran VARCHAR(1),
	kd_prodi VARCHAR(3),
	id_skema INT,
	id_waktu INT,
	CONSTRAINT FK_flpkm_pkm FOREIGN KEY (id_pkm) REFERENCES dim_pkm_dosen(id_pkm),
	CONSTRAINT FK_flpkm_jenisluaran FOREIGN KEY (kd_luaran) REFERENCES dim_jenis_luaran_pkm(kd_luaran),
	CONSTRAINT FK_flpkm_skema FOREIGN KEY (id_skema) REFERENCES dim_skema_pkm(id_skema),
	CONSTRAINT FK_flpkm_fak FOREIGN KEY (kd_prodi) REFERENCES dim_prodi(kd_prodi),
	CONSTRAINT FK_flpkm_waktu FOREIGN KEY (id_waktu) REFERENCES dim_waktu(id_waktu)
);

CREATE TABLE stg_t_pegawai_dosen (
    nik CHAR(8),
    nama VARCHAR(50),
    kode_jur NVARCHAR(3),
    kdstatus CHAR(3),
    kdpend CHAR(2)
);

CREATE TABLE stg_tjadwal_dosen (
    kd_dosen CHAR(8),
    th_akdk CHAR(5)
);


CREATE TABLE stg_t_dosen_tamu (
    id_dosen_tamu INT,
	tahun_akademik INT,
	kode_jur VARCHAR(3),
    id_universitas INT,
    id_negara INT
);

CREATE TABLE stg_treg_mahasiswa (
    nim1 CHAR(9),
    th_akdk CHAR(5),
    sts_reg CHAR(1)
);

CREATE TABLE stg_tjurus3 (
    kode_jurnim VARCHAR(3),
    kode_jur VARCHAR(3)
);


CREATE TABLE stg_exchange_outbound (
    ids BIGINT,
	kdprodi VARCHAR(5),
    id_tep_program BIGINT,
    kd_program VARCHAR(2),
    id_negara BIGINT,
    id_univ BIGINT,
    tgl_awal DATETIME,
    tgl_akhir DATETIME
);


CREATE TABLE stg_exchange_inbound (
    id_tep_peserta BIGINT,
    id_tep_program BIGINT,
    kd_program VARCHAR(2),
    id_negara BIGINT,
    id_univ BIGINT,
    tgl_awal DATETIME,
    tgl_akhir DATETIME
);

CREATE TABLE stg_penelitian_dosen (
    id_pen BIGINT,
    kd_prodi CHAR(20),
    idskema INT,
    periode VARCHAR(20),
    dana_usulan BIGINT,
    dana_usulan_reviewer BIGINT,
    dana_hnr_disujui BIGINT,
    dana_pnltn_disujui BIGINT
);


CREATE TABLE stg_luaran_penelitian_dosen (
    id_pen BIGINT,
    kd_luaran VARCHAR(10),
    kd_prodi CHAR(20),
    idskema INT,
    periode VARCHAR(20)
);

CREATE TABLE stg_pkm_dosen (
    id_pkm BIGINT,
    kd_prodi CHAR(20),
    idskema INT,
    periode VARCHAR(20),
    dana_usulan BIGINT,
    dana_usulan_reviewer BIGINT,
    dana_hnr_disujui BIGINT,
    dana_pnltn_disujui BIGINT
);

CREATE TABLE stg_luaran_pkm_dosen (
    id_pkm BIGINT,
    kd_luaran VARCHAR(10),
    kd_prodi CHAR(20),
    idskema INT,
    periode VARCHAR(20)
);