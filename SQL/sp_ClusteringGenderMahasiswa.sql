-- =====================================================
-- CREATE TABLES untuk Clustering Gender Mahasiswa
-- Dashboard Pemeringkatan
-- =====================================================

USE [pemeringkatan];
GO

-- === DROP TABLE JIKA SUDAH ADA ===
IF OBJECT_ID('dbo.t_clustering_gender_metrics', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_gender_metrics;
IF OBJECT_ID('dbo.t_clustering_gender_stats', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_gender_stats;
IF OBJECT_ID('dbo.t_clustering_gender_centroids', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_gender_centroids;
IF OBJECT_ID('dbo.t_clustering_gender_hasil', 'U') IS NOT NULL DROP TABLE dbo.t_clustering_gender_hasil;
GO

-- === TABEL 1: Metrics Keseluruhan ===
CREATE TABLE dbo.t_clustering_gender_metrics (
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
CREATE TABLE dbo.t_clustering_gender_stats (
    tahun INT,
    cluster_id INT,
    jumlah_anggota INT,
    avg_mahasiswa FLOAT,
    min_mahasiswa INT,
    max_mahasiswa INT,
    avg_rasio_gender FLOAT,
    fakultas_list NVARCHAR(MAX),
    PRIMARY KEY (tahun, cluster_id)
);
GO

-- === TABEL 3: Centroids ===
CREATE TABLE dbo.t_clustering_gender_centroids (
    tahun INT,
    centroid_id INT,
    centroid_mahasiswa FLOAT,
    centroid_rasio FLOAT,
    centroid_x FLOAT,
    centroid_y FLOAT,
    PRIMARY KEY (tahun, centroid_id)
);
GO

-- === TABEL 4: Detail Hasil Clustering ===
CREATE TABLE dbo.t_clustering_gender_hasil (
    tahun INT,
    kd_fakultas VARCHAR(10),
    nm_fakultas NVARCHAR(200),
    jumlah_mahasiswa INT,
    jumlah_prodi INT,
    jumlah_laki INT,
    jumlah_perempuan INT,
    rasio_gender FLOAT,
    cluster_id INT,
    norm_mahasiswa FLOAT,
    norm_rasio FLOAT,
    x FLOAT,
    y FLOAT,
    centroid_mahasiswa FLOAT,
    centroid_rasio FLOAT,
    PRIMARY KEY (tahun, kd_fakultas)
);
GO


IF OBJECT_ID('dbo.sp_RunGenderPython', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_RunGenderPython;
GO

CREATE PROCEDURE dbo.sp_RunGenderPython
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
    df["rasio_gender"] = 0
    df["cluster_id"] = 1
    df["norm_mahasiswa"] = df["norm_rasio"] = 0
    df["optimal_K"] = 1
    df["silhouette_score"] = df["calinski_harabasz_index"] = df["wcss"] = 0
    df["centroid_mahasiswa"] = df["jumlah_mahasiswa"]
    df["centroid_rasio"] = 0
    df["centroid_x"] = df["centroid_y"] = 0.5
else:
    df["rasio_gender"] = df["jumlah_laki"] / (df["jumlah_perempuan"] + 1e-9)
    X = df[["jumlah_mahasiswa", "rasio_gender"]].fillna(0).values

    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)

    max_K = min(6, len(df))
    if max_K < 2:
        df["cluster_id"] = 1
        df["optimal_K"] = 1
        df["silhouette_score"] = 0
        df["calinski_harabasz_index"] = 0
        df["wcss"] = 0
        df["centroid_mahasiswa"] = df["jumlah_mahasiswa"].mean()
        df["centroid_rasio"] = df["rasio_gender"].mean()
        df["norm_mahasiswa"] = 0.5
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
        centroids_asli = pd.DataFrame(centroids_original, columns=["centroid_mahasiswa", "centroid_rasio"])
        centroids_asli["cluster_id"] = np.arange(1, best_K + 1)
        df = df.merge(centroids_asli, on="cluster_id", how="left")

        min_mhs, max_mhs = df["jumlah_mahasiswa"].min(), df["jumlah_mahasiswa"].max()
        min_rasio, max_rasio = df["rasio_gender"].min(), df["rasio_gender"].max()
        df["norm_mahasiswa"] = (df["jumlah_mahasiswa"] - min_mhs) / (max_mhs - min_mhs + 1e-9)
        df["norm_rasio"] = (df["rasio_gender"] - min_rasio) / (max_rasio - min_rasio + 1e-9)
        df["centroid_x"] = (df["centroid_mahasiswa"] - min_mhs) / (max_mhs - min_mhs + 1e-9)
        df["centroid_y"] = (df["centroid_rasio"] - min_rasio) / (max_rasio - min_rasio + 1e-9)
        df["optimal_K"] = best_K
        df["silhouette_score"] = silhouette_score(X_scaled, df["cluster_id"] - 1)
        df["calinski_harabasz_index"] = ch_score(X_scaled, df["cluster_id"] - 1)
        df["wcss"] = final_model.inertia_

output_cols = [
    "kd_fakultas", "nm_fakultas", "jumlah_mahasiswa", "jumlah_prodi",
    "jumlah_laki", "jumlah_perempuan", "rasio_gender", "cluster_id",
    "norm_mahasiswa", "norm_rasio", "centroid_mahasiswa", "centroid_rasio",
    "centroid_x", "centroid_y", "optimal_K", "silhouette_score",
    "calinski_harabasz_index", "wcss"
]
OutputDataSet = df[output_cols]
',
        @input_data_1 = N'
SELECT 
    df.kd_fakultas, 
    df.nm_fakultas,
    COUNT(DISTINCT dm.nim) AS jumlah_mahasiswa,
    COUNT(DISTINCT dp.kd_prodi) AS jumlah_prodi,
    COUNT(DISTINCT CASE WHEN dm.jenis_kelamin = ''L'' THEN dm.nim END) AS jumlah_laki,
    COUNT(DISTINCT CASE WHEN dm.jenis_kelamin = ''P'' THEN dm.nim END) AS jumlah_perempuan
FROM fact_mahasiswa fm
INNER JOIN dim_mahasiswa dm ON fm.nim = dm.nim
INNER JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi
INNER JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas
INNER JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu
WHERE dw.tahun = @tahun_param
GROUP BY df.kd_fakultas, df.nm_fakultas
HAVING COUNT(DISTINCT dm.nim) > 0
',
        @params = N'@tahun_param INT',
        @tahun_param = @tahun;
END
GO


IF OBJECT_ID('dbo.sp_ClusteringGenderMahasiswa', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_ClusteringGenderMahasiswa;
GO

CREATE PROCEDURE dbo.sp_ClusteringGenderMahasiswa
    @tahun INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.t_clustering_gender_metrics WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_gender_stats WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_gender_centroids WHERE tahun = @tahun;
    DELETE FROM dbo.t_clustering_gender_hasil WHERE tahun = @tahun;

    CREATE TABLE #clustering_result (
        kd_fakultas VARCHAR(10),
        nm_fakultas NVARCHAR(200),
        jumlah_mahasiswa INT,
        jumlah_prodi INT,
        jumlah_laki INT,
        jumlah_perempuan INT,
        rasio_gender FLOAT,
        cluster_id INT,
        norm_mahasiswa FLOAT,
        norm_rasio FLOAT,
        centroid_mahasiswa FLOAT,
        centroid_rasio FLOAT,
        centroid_x FLOAT,
        centroid_y FLOAT,
        optimal_K INT,
        silhouette_score FLOAT,
        calinski_harabasz_index FLOAT,
        wcss FLOAT
    );

    INSERT INTO #clustering_result
    EXEC dbo.sp_RunGenderPython @tahun;

    -- === Insert hasil ke tabel utama ===
    INSERT INTO dbo.t_clustering_gender_hasil (
        tahun, kd_fakultas, nm_fakultas, jumlah_mahasiswa, jumlah_prodi,
        jumlah_laki, jumlah_perempuan, rasio_gender, cluster_id, 
        norm_mahasiswa, norm_rasio, x, y, 
        centroid_mahasiswa, centroid_rasio
    )
    SELECT 
        @tahun,
        kd_fakultas,
        nm_fakultas,
        jumlah_mahasiswa,
        jumlah_prodi,
        jumlah_laki,
        jumlah_perempuan,
        rasio_gender,
        cluster_id,
        norm_mahasiswa,
        norm_rasio,
        norm_mahasiswa AS x,
        norm_rasio AS y,
        centroid_mahasiswa,
        centroid_rasio
    FROM #clustering_result;

    INSERT INTO dbo.t_clustering_gender_metrics (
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

    INSERT INTO dbo.t_clustering_gender_stats (
        tahun, cluster_id, jumlah_anggota, avg_mahasiswa, 
        min_mahasiswa, max_mahasiswa, avg_rasio_gender, fakultas_list
    )
    SELECT 
        @tahun,
        cluster_id,
        COUNT(*) AS jumlah_anggota,
        AVG(CAST(jumlah_mahasiswa AS FLOAT)),
        MIN(jumlah_mahasiswa),
        MAX(jumlah_mahasiswa),
        AVG(rasio_gender),
        STRING_AGG(nm_fakultas, ', ')
    FROM #clustering_result
    GROUP BY cluster_id;

    INSERT INTO dbo.t_clustering_gender_centroids (
        tahun, centroid_id, centroid_mahasiswa, centroid_rasio, 
        centroid_x, centroid_y
    )
    SELECT 
        @tahun,
        cluster_id,
        MAX(centroid_mahasiswa),
        MAX(centroid_rasio),
        MAX(centroid_x),
        MAX(centroid_y)
    FROM #clustering_result
    GROUP BY cluster_id;

    DROP TABLE #clustering_result;

    PRINT 'Clustering tahun ' + CAST(@tahun AS VARCHAR(4)) + ' selesai.';
END