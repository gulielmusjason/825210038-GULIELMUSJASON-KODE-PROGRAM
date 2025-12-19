USE pemeringkatan;
GO

DROP TABLE IF EXISTS t_pemeringkatan_indikator;
DROP TABLE IF EXISTS t_master_indikator;
DROP TABLE IF EXISTS t_master_pemeringkatan;
DROP TABLE IF EXISTS t_master_tahun_akademik;
DROP TABLE IF EXISTS t_pemeringkatan_target;
DROP TABLE IF EXISTS t_pemeringkatan_target_fakultas;
DROP TABLE IF EXISTS t_master_operator;
DROP TABLE IF EXISTS t_operator_fakultas;
DROP TABLE IF EXISTS t_log_etl;

CREATE TABLE t_master_pemeringkatan (
    id_pemeringkatan INT IDENTITY(1,1) PRIMARY KEY,
    nama_pemeringkatan VARCHAR(100),
    menu_image VARCHAR(255),
	nama_url VARCHAR(50) UNIQUE,
    aktif INT
);

CREATE TABLE t_master_indikator (
    id_indikator INT IDENTITY(1,1) PRIMARY KEY,
    nama_indikator VARCHAR(150)
);

CREATE TABLE t_pemeringkatan_indikator (
    id_pemeringkatan INT,
    id_indikator INT,
    PRIMARY KEY (id_pemeringkatan, id_indikator),
    FOREIGN KEY (id_pemeringkatan) REFERENCES t_master_pemeringkatan(id_pemeringkatan),
    FOREIGN KEY (id_indikator) REFERENCES t_master_indikator(id_indikator)
);

CREATE TABLE t_master_tahun_akademik (
    thn_akdm INT PRIMARY KEY,
    tgl_mulai DATE,
    tgl_selesai DATE
);

CREATE TABLE t_pemeringkatan_target (
    id_target INT IDENTITY(1,1) PRIMARY KEY,
    thn_akdm INT NOT NULL,
    id_pemeringkatan INT NOT NULL,
    id_indikator INT NOT NULL,
    target_kuantitatif VARCHAR(255) NULL,
    FOREIGN KEY (thn_akdm) REFERENCES t_master_tahun_akademik(thn_akdm),
    FOREIGN KEY (id_pemeringkatan) REFERENCES t_master_pemeringkatan(id_pemeringkatan),
    FOREIGN KEY (id_indikator) REFERENCES t_master_indikator(id_indikator)
);

CREATE TABLE t_pemeringkatan_target_fakultas (
    id_target INT NOT NULL,
    kd_fakultas VARCHAR(3) NOT NULL,
    target_kuantitatif VARCHAR(255) NULL,
    PRIMARY KEY (id_target, kd_fakultas),
    FOREIGN KEY (id_target) REFERENCES t_pemeringkatan_target(id_target)
);

CREATE TABLE t_master_operator (
    nik CHAR(8) PRIMARY KEY,
    role VARCHAR(50)
);

CREATE TABLE t_operator_fakultas (
    nik CHAR(8),
    kd_fakultas VARCHAR(3),
    PRIMARY KEY (nik, kd_fakultas),
    FOREIGN KEY (nik) REFERENCES t_master_operator(nik)
);

CREATE TABLE t_log_etl (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    created_at DATETIME
);