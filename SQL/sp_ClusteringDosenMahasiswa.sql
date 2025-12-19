-- =====================================================
-- SCRIPT LENGKAP CLUSTERING K-MEANS++ 
-- Untuk Dashboard Pemeringkatan
-- =====================================================

USE [pemeringkatan];
GO

-- === DROP TABLE JIKA SUDAH ADA ===
IF OBJECT_ID('dbo.t_clustering_dosen_mhs_metrics', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_dosen_mhs_metrics;
IF OBJECT_ID('dbo.t_clustering_dosen_mhs_stats', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_dosen_mhs_stats;
IF OBJECT_ID('dbo.t_clustering_dosen_mhs_centroids', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_dosen_mhs_centroids;
IF OBJECT_ID('dbo.t_clustering_dosen_mhs_hasil', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_dosen_mhs_hasil;
GO

-- === TABEL 1: Metrics Keseluruhan ===
CREATE TABLE dbo.t_clustering_dosen_mhs_metrics (
    tahun INT PRIMARY KEY,
    optimal_K INT,
    silhouette_score FLOAT,
    calinski_harabasz_index FLOAT,
    wcss FLOAT,
    total_fakultas INT,
    generated_at DATETIME
);
GO

-- === TABEL 2: Statistik Per Cluster ===
CREATE TABLE dbo.t_clustering_dosen_mhs_stats (
    tahun INT,
    cluster_id INT,
    jumlah_anggota INT,
    avg_mahasiswa FLOAT,
    min_mahasiswa INT,
    max_mahasiswa INT,
    avg_dosen FLOAT,
    min_dosen INT,
    max_dosen INT,
    avg_rasio_dosen_mhs FLOAT,
    fakultas_list NVARCHAR(MAX),
    PRIMARY KEY (tahun, cluster_id)
);
GO

-- === TABEL 3: Centroids ===
CREATE TABLE dbo.t_clustering_dosen_mhs_centroids (
    tahun INT,
    centroid_id INT,
    centroid_mahasiswa FLOAT,
    centroid_dosen FLOAT,
    centroid_rasio_dosen_mhs FLOAT,
    centroid_x FLOAT,
    centroid_y FLOAT,
    PRIMARY KEY (tahun, centroid_id)
);
GO

-- === TABEL 4: Detail Hasil Clustering ===
CREATE TABLE dbo.t_clustering_dosen_mhs_hasil (
    tahun INT,
    kd_fakultas VARCHAR(10),
    nm_fakultas NVARCHAR(200),
    total_mahasiswa INT,
    total_dosen INT,
    rasio_dosen_mhs FLOAT,
    cluster_id INT,
    norm_mahasiswa FLOAT,
    norm_dosen FLOAT,
    norm_rasio FLOAT,
    x FLOAT,
    y FLOAT,
    centroid_mahasiswa FLOAT,
    centroid_dosen FLOAT,
    centroid_rasio_dosen_mhs FLOAT,
    PRIMARY KEY (tahun, kd_fakultas)
);
GO

IF OBJECT_ID('dbo.sp_RunDosenMhsPython', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_RunDosenMhsPython;
GO

CREATE PROCEDURE dbo.sp_RunDosenMhsPython
    @tahun INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC sp_execute_external_script
        @language = N'Python',
        @script = N'
import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score

try:
    from sklearn.metrics import calinski_harabasz_score as ch_score
except ImportError:
    from sklearn.metrics import calinski_harabaz_score as ch_score

df = InputDataSet.copy()

if df.shape[0] < 2:
    df["cluster_id"] = 1
    df["norm_mahasiswa"] = df["norm_dosen"] = df["norm_rasio"] = 0
    df["optimal_K"] = 1
    df["silhouette_score"] = df["calinski_harabasz_index"] = df["wcss"] = 0
    df["centroid_mahasiswa"] = df["total_mahasiswa"]
    df["centroid_dosen"] = df["total_dosen"]
    df["centroid_rasio_dosen_mhs"] = df["rasio_dosen_mhs"]
    df["centroid_x"] = df["centroid_y"] = 0.5
else:
    X = df[["total_mahasiswa", "total_dosen", "rasio_dosen_mhs"]].fillna(0).values
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)
    max_K = min(6, len(df))
    if max_K < 2:
        df["cluster_id"] = 1
        df["optimal_K"] = 1
        df["silhouette_score"] = 0
        df["calinski_harabasz_index"] = 0
        df["wcss"] = 0
        df["centroid_mahasiswa"] = df["total_mahasiswa"].mean()
        df["centroid_dosen"] = df["total_dosen"].mean()
        df["centroid_rasio_dosen_mhs"] = df["rasio_dosen_mhs"].mean()
        df["norm_mahasiswa"] = 0.5
        df["norm_dosen"] = 0.5
        df["norm_rasio"] = 0.5
        df["centroid_x"] = df["centroid_y"] = 0.5
    else:
        wcss_list = []
        models = []
        for k in range(2, max_K + 1):
            kmeans = KMeans(n_clusters=k, init="k-means++", random_state=42, n_init=10, max_iter=300)
            kmeans.fit(X_scaled)
            wcss_list.append(kmeans.inertia_)
            models.append(kmeans)
        deltas = [wcss_list[i-1] - wcss_list[i] for i in range(1, len(wcss_list))]
        elbow_index = np.argmax(deltas)
        elbow_K = elbow_index + 2
        best_sil = -1
        best_K = elbow_K
        for k in range(max(2, elbow_K - 1), min(max_K, elbow_K + 1) + 1):
            idx = k - 2
            labels = models[idx].predict(X_scaled)
            if len(set(labels)) > 1:
                sil = silhouette_score(X_scaled, labels)
                if sil > best_sil:
                    best_sil = sil
                    best_K = k
        final_model = models[best_K - 2]
        df["cluster_id"] = final_model.predict(X_scaled) + 1
        centroids_scaled = final_model.cluster_centers_
        centroids_original = scaler.inverse_transform(centroids_scaled)
        centroids_asli = pd.DataFrame(centroids_original, columns=["centroid_mahasiswa", "centroid_dosen", "centroid_rasio_dosen_mhs"])
        centroids_asli["cluster_id"] = np.arange(1, best_K + 1)
        df = df.merge(centroids_asli, on="cluster_id", how="left")
        min_mhs = df["total_mahasiswa"].min()
        max_mhs = df["total_mahasiswa"].max()
        min_dsn = df["total_dosen"].min()
        max_dsn = df["total_dosen"].max()
        min_rasio = df["rasio_dosen_mhs"].min()
        max_rasio = df["rasio_dosen_mhs"].max()
        df["norm_mahasiswa"] = (df["total_mahasiswa"] - min_mhs) / (max_mhs - min_mhs + 1e-9)
        df["norm_dosen"] = (df["total_dosen"] - min_dsn) / (max_dsn - min_dsn + 1e-9)
        df["norm_rasio"] = (df["rasio_dosen_mhs"] - min_rasio) / (max_rasio - min_rasio + 1e-9)
        df["centroid_x"] = (df["centroid_mahasiswa"] - min_mhs) / (max_mhs - min_mhs + 1e-9)
        df["centroid_y"] = (df["centroid_rasio_dosen_mhs"] - min_rasio) / (max_rasio - min_rasio + 1e-9)
        df["optimal_K"] = best_K
        df["silhouette_score"] = silhouette_score(X_scaled, df["cluster_id"] - 1)
        df["calinski_harabasz_index"] = ch_score(X_scaled, df["cluster_id"] - 1)
        df["wcss"] = final_model.inertia_
output_cols = [
    "kd_fakultas", "nm_fakultas", "total_mahasiswa", "total_dosen",
    "rasio_dosen_mhs", "cluster_id",
    "norm_mahasiswa", "norm_dosen", "norm_rasio", 
    "centroid_mahasiswa", "centroid_dosen", "centroid_rasio_dosen_mhs",
    "centroid_x", "centroid_y", "optimal_K", "silhouette_score",
    "calinski_harabasz_index", "wcss"
]
OutputDataSet = df[output_cols]
',
        @input_data_1 = N'
SELECT 
    df.kd_fakultas,
    df.nm_fakultas,
    SUM(ISNULL(mhs.jumlah_mahasiswa, 0)) AS total_mahasiswa,
    SUM(ISNULL(dsn.jumlah_dosen, 0)) AS total_dosen,
    CASE 
        WHEN SUM(ISNULL(mhs.jumlah_mahasiswa, 0)) > 0 
        THEN CAST(SUM(ISNULL(dsn.jumlah_dosen, 0)) AS FLOAT) / 
             CAST(SUM(ISNULL(mhs.jumlah_mahasiswa, 0)) AS FLOAT)
        ELSE 0 
    END AS rasio_dosen_mhs
FROM dim_fakultas df
LEFT JOIN dim_prodi dp ON dp.kd_fakultas = df.kd_fakultas
LEFT JOIN (
    SELECT 
        fm.kd_prodi,
        COUNT(DISTINCT fm.nim) AS jumlah_mahasiswa
    FROM fact_mahasiswa fm
    INNER JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu
    WHERE dw.tahun = @tahun_param
    GROUP BY fm.kd_prodi
) mhs ON dp.kd_prodi = mhs.kd_prodi
LEFT JOIN (
    SELECT 
        fd.kd_prodi,
        COUNT(DISTINCT fd.nik) AS jumlah_dosen
    FROM fact_dosen fd
    INNER JOIN dim_waktu dw ON fd.id_waktu = dw.id_waktu
    WHERE dw.tahun = @tahun_param
    GROUP BY fd.kd_prodi
) dsn ON dp.kd_prodi = dsn.kd_prodi
WHERE ISNULL(mhs.jumlah_mahasiswa, 0) > 0 
   OR ISNULL(dsn.jumlah_dosen, 0) > 0
GROUP BY 
    df.kd_fakultas,
    df.nm_fakultas
',
        @params = N'@tahun_param INT',
        @tahun_param = @tahun;
END
GO

IF OBJECT_ID('dbo.sp_ClusteringDosenMahasiswa', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_ClusteringDosenMahasiswa;
GO

CREATE PROCEDURE dbo.sp_ClusteringDosenMahasiswa
    @tahun INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.t_clustering_dosen_mhs_metrics WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_dosen_mhs_stats WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_dosen_mhs_centroids WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_dosen_mhs_hasil WHERE tahun = @tahun;
    CREATE TABLE #clustering_result (
        kd_fakultas VARCHAR(10),
        nm_fakultas NVARCHAR(200),
        total_mahasiswa INT,
        total_dosen INT,
        rasio_dosen_mhs FLOAT,
        cluster_id INT,
        norm_mahasiswa FLOAT,
        norm_dosen FLOAT,
        norm_rasio FLOAT,
        centroid_mahasiswa FLOAT,
        centroid_dosen FLOAT,
        centroid_rasio_dosen_mhs FLOAT,
        centroid_x FLOAT,
        centroid_y FLOAT,
        optimal_K INT,
        silhouette_score FLOAT,
        calinski_harabasz_index FLOAT,
        wcss FLOAT
    );
    INSERT INTO #clustering_result
    EXEC dbo.sp_RunDosenMhsPython @tahun;
    INSERT INTO dbo.t_clustering_dosen_mhs_hasil (
        tahun, kd_fakultas, nm_fakultas, total_mahasiswa, total_dosen,
        rasio_dosen_mhs, cluster_id, 
        norm_mahasiswa, norm_dosen, norm_rasio, x, y, 
        centroid_mahasiswa, centroid_dosen, centroid_rasio_dosen_mhs
    )
    SELECT 
        @tahun,
        kd_fakultas,
        nm_fakultas,
        total_mahasiswa,
        total_dosen,
        rasio_dosen_mhs,
        cluster_id,
        norm_mahasiswa,
        norm_dosen,
        norm_rasio,
        norm_mahasiswa AS x,
        norm_rasio AS y,
        centroid_mahasiswa,
        centroid_dosen,
        centroid_rasio_dosen_mhs
    FROM #clustering_result;
    INSERT INTO dbo.t_clustering_dosen_mhs_metrics (
        tahun, optimal_K, silhouette_score, calinski_harabasz_index, 
        wcss, total_fakultas, generated_at
    )
    SELECT TOP 1
        @tahun,
        optimal_K,
        silhouette_score,
        calinski_harabasz_index,
        wcss,
        (SELECT COUNT(*) FROM #clustering_result),
        GETDATE()
    FROM #clustering_result;
    INSERT INTO dbo.t_clustering_dosen_mhs_stats (
        tahun, cluster_id, jumlah_anggota, avg_mahasiswa, 
        min_mahasiswa, max_mahasiswa, avg_dosen, min_dosen, max_dosen,
        avg_rasio_dosen_mhs, fakultas_list
    )
    SELECT 
        @tahun,
        cluster_id,
        COUNT(*) AS jumlah_anggota,
        AVG(CAST(total_mahasiswa AS FLOAT)),
        MIN(total_mahasiswa),
        MAX(total_mahasiswa),
        AVG(CAST(total_dosen AS FLOAT)),
        MIN(total_dosen),
        MAX(total_dosen),
        AVG(rasio_dosen_mhs),
        STRING_AGG(nm_fakultas, ', ')
    FROM #clustering_result
    GROUP BY cluster_id;
    INSERT INTO dbo.t_clustering_dosen_mhs_centroids (
        tahun, centroid_id, centroid_mahasiswa, centroid_dosen, 
        centroid_rasio_dosen_mhs, centroid_x, centroid_y
    )
    SELECT 
        @tahun,
        cluster_id,
        MAX(centroid_mahasiswa),
        MAX(centroid_dosen),
        MAX(centroid_rasio_dosen_mhs),
        MAX(centroid_x),
        MAX(centroid_y)
    FROM #clustering_result
    GROUP BY cluster_id;
    DROP TABLE #clustering_result;
    PRINT 'Clustering tahun ' + CAST(@tahun AS VARCHAR(4)) + ' selesai.';
END