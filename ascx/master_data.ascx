<!-- #INCLUDE file ="/con_ascx2022/conlintar2022.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conpemeringkatan.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/condecdummy.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conhrd_260616a.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conexchange.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conexchangenew.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conpenelitian2.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conpkm.ascx" -->
<!-- #INCLUDE file ="/dashboard_pemeringkatan/ascx/cekauthpemeringkatan.ascx" -->


<%@ Import Namespace="System.Threading.Tasks" %>

<script runat="server">
    Dim batchSize As Integer = 500000
    
    ' Module-level variables untuk range tahun ETL
    Dim tahunAwal As String = "0"
    Dim tahunAkhir As String = "0"

    ' Page Load Event
    Sub page_load(o As Object, e As EventArgs)
    
        cekauthlintar()
        CekAuthPemeringkatan()
        CekAuthPemeringkatanAdmin()
        
        ' Initialize status indicator based on current ETL status FOR THIS SESSION
        Dim currentStatus As String = GetSessionETLStatus()
        
        If currentStatus = "running" Then
            ' Jika ETL sedang berjalan di sesi ini, continue monitoring
            Dim script As String = "setTimeout(function(){ disableETLButton(); showProgressBar('Proses Berjalan', 'Memulai...'); updateStatusIndicator('running'); checkETLStatus(); }, 1000);"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "continueETL", script, True)
        Else
            ' Set status indicator ke idle jika tidak ada proses yang berjalan
            Dim script As String = "setTimeout(function(){ updateStatusIndicator('idle'); }, 500);"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "initStatus", script, True)
        End If
        
        If Not Page.IsPostBack Then
            NilaiAwal()
        End If
    End Sub

    ' Fungsi untuk mendapatkan status ETL untuk session ini
    Function GetSessionETLStatus() As String
        Return If(Session("ETLStatus"), "idle").ToString()
    End Function
    
    ' Fungsi untuk mendapatkan status ETL secara global (application-wide) - untuk locking
    Function GetGlobalETLStatus() As String
        SyncLock Application
            Return If(Application("ETLStatus"), "idle").ToString()
        End SyncLock
    End Function

    ' Fungsi untuk set status ETL untuk session dan global
    Sub SetGlobalETLStatus(status As String, Optional errorMsg As String = "", Optional startTime As DateTime? = Nothing)
        ' Set session status (untuk UI user ini)
        Session("ETLStatus") = status
        Session("ETLError") = errorMsg
        If startTime.HasValue Then
            Session("ETLStartTime") = startTime
        ElseIf status = "idle" OrElse status = "completed" OrElse status = "error" Then
            Session("ETLStartTime") = Nothing
            Session("ETLProgress") = ""
            Session("ETLProgressPercent") = 0
        End If
        
        ' Set global status (untuk locking)
        SyncLock Application
            Application("ETLStatus") = status
            If status = "idle" OrElse status = "completed" OrElse status = "error" Then
                Application("ETLStartTime") = Nothing
            ElseIf startTime.HasValue Then
                Application("ETLStartTime") = startTime
            End If
        End SyncLock
    End Sub

    ' Fungsi untuk set progress message ETL untuk session ini
    Sub SetGlobalETLProgress(progressMsg As String)
        Session("ETLProgress") = progressMsg
    End Sub

    Sub ETLData(sender As Object, e As EventArgs)
        ' Validasi apakah ETL sedang berjalan (Global Check)
        Dim currentStatus As String = GetGlobalETLStatus()
        
        If currentStatus = "running" Then
            ' Jika ETL sedang berjalan, tampilkan pesan
            Dim warningScript As String = "Swal.fire({icon: 'warning', title: 'Peringatan!', text: 'Proses ETL sedang berjalan. Mohon tunggu hingga selesai.', confirmButtonColor: '#4bb32e'});"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "etlwarning", warningScript, True)
            Return
        End If

        ' Double-check dengan locking untuk mencegah race condition
        SyncLock Application
            If GetGlobalETLStatus() = "running" Then
                Dim warningScript As String = "Swal.fire({icon: 'warning', title: 'Peringatan!', text: 'Proses ETL sedang berjalan. Mohon tunggu hingga selesai.', confirmButtonColor: '#4bb32e'});"
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "etlwarning", warningScript, True)
                Return
            End If
            
            ' Set status global dan session
            SetGlobalETLStatus("running", "", DateTime.Now)
        End SyncLock

        ' Simpan Session ID untuk digunakan di background task
        Dim currentSessionId As String = Session.SessionID
        
        ' Jalankan proses ETL di latar belakang
        Dim rangeTahun As String = ddlTahunAwal.SelectedValue & "-" & ddlTahunAkhir.SelectedValue
        Dim task As Task = Task.Run(Sub()
                                            Try
                                                ' Simpan Session ID ke Application untuk tracking
                                                Application("ETL_SessionID") = currentSessionId
                                                
                                                RunETLProcess(rangeTahun)
                                                
                                                ' Set status menjadi completed hanya jika masih running
                                                If GetGlobalETLStatus() = "running" Then
                                                    SetGlobalETLStatus("completed")
                                                    ' Insert log ETL setelah selesai
                                                    InsertETLLog()
                                                End If
                                            Catch ex As Exception
                                                ' Handle error di background task
                                                SetGlobalETLStatus("error", ex.Message)
                                            Finally
                                                ' Cleanup
                                                Application("ETL_SessionID") = Nothing
                                            End Try
                                    End Sub)

        ' Tampilkan loading dan mulai polling
        Dim script As String = "showSwalLoadingWithPolling();"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "etlloading", script, True)
    End Sub

    Sub ClusteringData(sender As Object, e As EventArgs)
        ' Validasi apakah Clustering sedang berjalan (Global Check)
        Dim currentStatus As String = GetGlobalETLStatus()
        
        If currentStatus = "running" Then
            ' Jika proses sedang berjalan, tampilkan pesan
            Dim warningScript As String = "Swal.fire({icon: 'warning', title: 'Peringatan!', text: 'Proses sedang berjalan. Mohon tunggu hingga selesai.', confirmButtonColor: '#4bb32e'});"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clusteringwarning", warningScript, True)
            Return
        End If
        
        ' Validasi range tahun di dim_waktu
        Dim tahunAwal As Integer = Convert.ToInt32(ddlTahunAwal.SelectedValue)
        Dim tahunAkhir As Integer = Convert.ToInt32(ddlTahunAkhir.SelectedValue)
        
        ' Cek tahun yang ada di dim_waktu untuk range yang dipilih
        qry = "SELECT DISTINCT tahun FROM dim_waktu WHERE tahun BETWEEN " & Math.Min(tahunAwal, tahunAkhir) & " AND " & Math.Max(tahunAwal, tahunAkhir) & " ORDER BY tahun"
        isidatapemer(qry, "cekTahun")
        
        If dtlistpemer.Rows.Count = 0 Then
            dtlistpemer.Clear()
            tutuppemer()
            Dim errorScript As String = "Swal.fire({icon: 'error', title: 'Error!', text: 'Tidak ada data di dim_waktu untuk range tahun yang dipilih (" & Math.Min(tahunAwal, tahunAkhir) & " - " & Math.Max(tahunAwal, tahunAkhir) & "). Silakan jalankan Perbarui Data terlebih dahulu.', confirmButtonColor: '#4bb32e'});"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clusteringerror", errorScript, True)
            Return
        End If
        
        ' Cek apakah semua tahun dalam range ada di dim_waktu
        Dim tahunYangAda As New List(Of Integer)
        For Each row As DataRow In dtlistpemer.Rows
            tahunYangAda.Add(Convert.ToInt32(row("tahun")))
        Next
        dtlistpemer.Clear()
        tutuppemer()
        
        ' Bandingkan dengan range yang dipilih
        Dim tahunYangHilang As New List(Of Integer)
        For thn As Integer = Math.Min(tahunAwal, tahunAkhir) To Math.Max(tahunAwal, tahunAkhir)
            If Not tahunYangAda.Contains(thn) Then
                tahunYangHilang.Add(thn)
            End If
        Next
        
        If tahunYangHilang.Count > 0 Then
            Dim tahunHilangStr As String
            If tahunYangHilang.Count = 1 Then
                tahunHilangStr = tahunYangHilang(0).ToString()
            ElseIf tahunYangHilang.Last() - tahunYangHilang.First() + 1 = tahunYangHilang.Count Then
                tahunHilangStr = tahunYangHilang.First() & " - " & tahunYangHilang.Last()
            Else
                tahunHilangStr = String.Join(", ", tahunYangHilang)
            End If
            Dim errorScript As String = "Swal.fire({icon: 'error', title: 'Data Belum Lengkap!', text: 'Data untuk tahun " & tahunHilangStr & " belum tersedia. Silakan jalankan Perbarui Data terlebih dahulu untuk melengkapi data tahun yang dipilih.', confirmButtonColor: '#4bb32e'});"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clusteringerror", errorScript, True)
            Return
        End If

        ' Double-check dengan locking untuk mencegah race condition
        SyncLock Application
            If GetGlobalETLStatus() = "running" Then
                Dim warningScript As String = "Swal.fire({icon: 'warning', title: 'Peringatan!', text: 'Proses sedang berjalan. Mohon tunggu hingga selesai.', confirmButtonColor: '#4bb32e'});"
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clusteringwarning", warningScript, True)
                Return
            End If
            
            ' Set status global
            SetGlobalETLStatus("running", "", DateTime.Now)
        End SyncLock

        ' Simpan Session ID untuk digunakan di background task
        Dim currentSessionId As String = Session.SessionID
        
        ' Jalankan proses Clustering di latar belakang
        Dim rangeTahun As String = ddlTahunAwal.SelectedValue & "-" & ddlTahunAkhir.SelectedValue
        Dim task As Task = Task.Run(Sub()
                                            Try
                                                ' Simpan Session ID ke Application untuk tracking
                                                Application("ETL_SessionID") = currentSessionId
                                                
                                                RunClusteringProcess(rangeTahun)
                                                ' Set status menjadi completed hanya jika masih running
                                                If GetGlobalETLStatus() = "running" Then
                                                    SetGlobalETLStatus("completed")
                                                End If
                                            Catch ex As Exception
                                                ' Set status error dengan pesan lengkap
                                                SetGlobalETLStatus("error", ex.Message)
                                            Finally
                                                ' Cleanup
                                                Application("ETL_SessionID") = Nothing
                                            End Try
                                    End Sub)

        ' Tampilkan loading dan mulai polling
        Dim script As String = "showSwalLoadingWithPollingClustering();"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clusteringloading", script, True)
    End Sub

    Sub RunClusteringProcess(rangeTahun As String)
        ' Hitung total semua item terlebih dahulu
        Dim whereClause As String = ""
        If rangeTahun <> "all" Then
            Dim parts As String() = rangeTahun.Split("-"c)
            If parts.Length = 2 Then
                Dim awal As Integer = Convert.ToInt32(parts(0))
                Dim akhir As Integer = Convert.ToInt32(parts(1))
                If awal <= akhir Then
                    whereClause = " WHERE tahun BETWEEN " & awal.ToString() & " AND " & akhir.ToString()
                Else
                    ' Jika tahun awal > akhir, tukar
                    whereClause = " WHERE tahun BETWEEN " & akhir.ToString() & " AND " & awal.ToString()
                End If
            End If
        End If
        qry = "SELECT DISTINCT tahun FROM dim_waktu" & whereClause & " ORDER BY tahun DESC"
        isidatapemer(qry, "getTahun")
        Dim totalTahunPerStep As Integer = dtlistpemer.Rows.Count
        dtlistpemer.Clear()
        tutuppemer()
        
        ' Simpan daftar tahun ke Application untuk digunakan di fungsi clustering
        Application("ClusteringTahunList") = Nothing ' Reset
        qry = "SELECT DISTINCT tahun FROM dim_waktu" & whereClause & " ORDER BY tahun DESC"
        isidatapemer(qry, "getTahun")
        Dim tahunList As New List(Of Integer)
        For Each row As DataRow In dtlistpemer.Rows
            tahunList.Add(Convert.ToInt32(row("tahun")))
        Next
        Application("ClusteringTahunList") = tahunList
        dtlistpemer.Clear()
        tutuppemer()
        
        ' Total item = 2 step * jumlah tahun per step
        Dim totalAllItems As Integer = 2 * totalTahunPerStep
        
        ' Simpan ke Application untuk digunakan di fungsi lain
        Application("ClusteringTotalItems") = totalAllItems
        Application("ClusteringCurrentItem") = 0
        
        Dim steps As String() = {"Clustering_DosenMahasiswa", "Clustering_GenderMahasiswa"}

        Dim stepDescriptions As New Dictionary(Of String, String) From {
            {"Clustering_DosenMahasiswa", "Clustering Dosen Mahasiswa"},
            {"Clustering_GenderMahasiswa", "Clustering Gender Mahasiswa"}
        }

        For i As Integer = 0 To steps.Length - 1
            Dim stepName As String = steps(i)
            Dim stepDescription As String = stepDescriptions(stepName)
            Dim stepNumber As Integer = i + 1
            
            Try
                Select Case stepName
                    Case "Clustering_DosenMahasiswa"
                    RunClusteringDosenMahasiswa(stepNumber, steps.Length, stepDescription)
                    Case "Clustering_GenderMahasiswa"
                    RunClusteringGenderMahasiswa(stepNumber, steps.Length, stepDescription)
                End Select
            Catch ex As Exception
                Dim stepErrorMessage As String = "Error pada proses clustering pada step " & stepName & ": " & ex.Message
                SetGlobalETLStatus("error", stepErrorMessage)
                Throw
            End Try
        Next
        
        ' Bersihkan Application variables
        Application("ClusteringTahunList") = Nothing
    End Sub

    Function RunClusteringDosenMahasiswa(currentStep As Integer, totalSteps As Integer, stepDescription As String) As Dictionary(Of String, Object)
        ' Ambil daftar tahun dari Application yang sudah difilter
        Dim tahunList As List(Of Integer) = DirectCast(Application("ClusteringTahunList"), List(Of Integer))
        
        Dim totalTahun As Integer = tahunList.Count
        Dim sukses As Integer = 0
        Dim gagal As Integer = 0
        Dim errorMessages As String = ""
        
        ' Ambil total keseluruhan item dan current item dari Application
        Dim totalAllItems As Integer = If(Application("ClusteringTotalItems"), totalTahun * totalSteps)
        Dim currentItemGlobal As Integer = If(Application("ClusteringCurrentItem"), 0)
        
        ' Hitung range progress untuk step ini (misal step 1 dari 2 = 0-50%)
        Dim baseProgress As Integer = ((currentStep - 1) * 100) \ totalSteps
        Dim stepRange As Integer = 100 \ totalSteps
        
        ' Loop untuk setiap tahun
        For Each tahun As Integer In tahunList
            currentItemGlobal += 1
            
            ' Hitung progress berdasarkan total keseluruhan
            Dim totalProgress As Integer = (currentItemGlobal * 100) \ totalAllItems
            
            ' Update progress dengan informasi tahun dan total item gabungan
            Dim progressMsg As String = String.Format("({0}/{1}) {2} - Tahun {3}", currentItemGlobal, totalAllItems, stepDescription, tahun)
            SetGlobalETLProgress(progressMsg)
            
            ' Set progress percentage untuk progress bar (di session user ini)
            Session("ETLProgressPercent") = totalProgress
            SyncLock Application
                Application("ClusteringCurrentItem") = currentItemGlobal
            End SyncLock
            
            Dim qryClustering As String = "EXEC sp_ClusteringDosenMahasiswa @tahun = " & tahun
            
            Dim errorMsg As String = ""
            If ExecuteQuerySP(qryClustering, errorMsg) Then
                sukses += 1
            Else
                gagal += 1
                errorMessages &= "Tahun " & tahun & ": " & errorMsg & "<br>"
            End If
        Next
        
        dtlistpemer.Clear()
        tutuppemer()
        
        Return New Dictionary(Of String, Object) From {
            {"total", totalTahun},
            {"sukses", sukses},
            {"gagal", gagal},
            {"errorMessages", errorMessages}
        }
    End Function

    Function RunClusteringGenderMahasiswa(currentStep As Integer, totalSteps As Integer, stepDescription As String) As Dictionary(Of String, Object)
        ' Ambil daftar tahun dari Application yang sudah difilter
        Dim tahunList As List(Of Integer) = DirectCast(Application("ClusteringTahunList"), List(Of Integer))
        
        Dim totalTahun As Integer = tahunList.Count
        Dim sukses As Integer = 0
        Dim gagal As Integer = 0
        Dim errorMessages As String = ""
        
        ' Ambil total keseluruhan item dan current item dari Application
        Dim totalAllItems As Integer = If(Application("ClusteringTotalItems"), totalTahun * totalSteps)
        Dim currentItemGlobal As Integer = If(Application("ClusteringCurrentItem"), 0)
        
        ' Hitung range progress untuk step ini (misal step 2 dari 2 = 50-100%)
        Dim baseProgress As Integer = ((currentStep - 1) * 100) \ totalSteps
        Dim stepRange As Integer = 100 \ totalSteps
        
        ' Loop untuk setiap tahun
        For Each tahun As Integer In tahunList
            currentItemGlobal += 1
            
            ' Hitung progress berdasarkan total keseluruhan
            Dim totalProgress As Integer = (currentItemGlobal * 100) \ totalAllItems
            
            ' Update progress dengan informasi tahun dan total item gabungan
            Dim progressMsg As String = String.Format("({0}/{1}) {2} - Tahun {3}", currentItemGlobal, totalAllItems, stepDescription, tahun)
            SetGlobalETLProgress(progressMsg)
            
            ' Set progress percentage untuk progress bar (di session user ini)
            Session("ETLProgressPercent") = totalProgress
            SyncLock Application
                Application("ClusteringCurrentItem") = currentItemGlobal
            End SyncLock
            
            Dim qryClustering As String = "EXEC sp_ClusteringGenderMahasiswa @tahun = " & tahun
            
            Dim errorMsg As String = ""
            If ExecuteQuerySP(qryClustering, errorMsg) Then
                sukses += 1
            Else
                gagal += 1
                errorMessages &= "Tahun " & tahun & ": " & errorMsg & "<br>"
            End If
        Next
        
        dtlistpemer.Clear()
        tutuppemer()

        Return New Dictionary(Of String, Object) From {
            {"total", totalTahun},
            {"sukses", sukses},
            {"gagal", gagal},
            {"errorMessages", errorMessages}
        }
    End Function

    ' Helper function untuk execute stored procedure
    Function ExecuteQuerySP(qry As String, ByRef errorMsg As String) As Boolean
        Try
            bukadoangpemer()
            simpanpemer(qry)
            tutuppemer()
            errorMsg = ""
            Return True
        Catch ex As Exception
            errorMsg = ex.Message
            tutuppemer()
            Return False
        End Try
    End Function


    Sub RunETLProcess(rangeTahun As String)
        ' Set module-level variables untuk digunakan di fungsi lain
        If Not String.IsNullOrEmpty(rangeTahun) Then
            Dim parts As String() = rangeTahun.Split("-"c)
            If parts.Length = 2 Then
                Dim awal As Integer = Convert.ToInt32(parts(0))
                Dim akhir As Integer = Convert.ToInt32(parts(1))
                If awal > akhir Then
                    Dim temp As Integer = awal
                    awal = akhir
                    akhir = temp
                End If
                tahunAwal = awal.ToString()
                tahunAkhir = akhir.ToString()
            End If
        End If
        Dim steps As String() = {"ClearAllData", "ETL_dim_fakultas", "ETL_dim_prodi", "ETL_dim_waktu", "ETL_dim_status_dosen",
                    "ETL_dim_dosen", "ETL_dim_pendidikan", "ETL_dim_negara", "ETL_dim_dosen_tamu",
                    "ETL_dim_mahasiswa", "ETL_dim_peserta_exchange_outbound",
                    "ETL_dim_kode_program_exchange_outbound", "ETL_dim_program_exchange_outbound",
                    "ETL_dim_universitas", "ETL_dim_peserta_exchange_inbound",
                    "ETL_dim_kode_program_exchange_inbound", "ETL_dim_program_exchange_inbound",
                    "ETL_dim_skema_penelitian", "ETL_dim_jenis_luaran_penelitian", "ETL_dim_penelitian_dosen",
                    "ETL_dim_skema_pkm", "ETL_dim_jenis_luaran_pkm",
                    "ETL_dim_pkm_dosen", "ETL_fact_dosen", "ETL_fact_dosen_tamu",
                    "ETL_fact_mahasiswa", "ETL_fact_exchange_outbound", "ETL_fact_exchange_inbound", "ETL_fact_penelitian_dosen",
                    "ETL_fact_luaran_penelitian_dosen", "ETL_fact_pkm_dosen", "ETL_fact_luaran_pkm_dosen"}

        Dim stepDescriptions As New Dictionary(Of String, String) From {
            {"ClearAllData", "Membersihkan data lama dan tabel clustering"},
            {"ETL_dim_fakultas", "Memproses dimensi fakultas"},
            {"ETL_dim_prodi", "Memproses dimensi prodi"},
            {"ETL_dim_waktu", "Memproses dimensi waktu"},
            {"ETL_dim_status_dosen", "Memproses dimensi status dosen"},
            {"ETL_dim_dosen", "Memproses dimensi dosen"},
            {"ETL_dim_pendidikan", "Memproses dimensi pendidikan"},
            {"ETL_dim_negara", "Memproses dimensi negara"},
            {"ETL_dim_dosen_tamu", "Memproses dimensi dosen tamu"},
            {"ETL_dim_mahasiswa", "Memproses dimensi mahasiswa"},
            {"ETL_dim_peserta_exchange_outbound", "Memproses dimensi peserta exchange outbound"},
            {"ETL_dim_kode_program_exchange_outbound", "Memproses dimensi kode program exchange outbound"},
            {"ETL_dim_program_exchange_outbound", "Memproses dimensi program exchange outbound"},
            {"ETL_dim_universitas", "Memproses dimensi universitas"},
            {"ETL_dim_peserta_exchange_inbound", "Memproses dimensi peserta exchange inbound"},
            {"ETL_dim_kode_program_exchange_inbound", "Memproses dimensi kode program exchange inbound"},
            {"ETL_dim_program_exchange_inbound", "Memproses dimensi program exchange inbound"},
            {"ETL_dim_skema_penelitian", "Memproses dimensi skema penelitian"},
            {"ETL_dim_jenis_luaran_penelitian", "Memproses dimensi jenis luaran penelitian"},
            {"ETL_dim_penelitian_dosen", "Memproses dimensi penelitian dosen"},
            {"ETL_dim_skema_pkm", "Memproses dimensi skema PKM"},
            {"ETL_dim_jenis_luaran_pkm", "Memproses dimensi jenis luaran PKM"},
            {"ETL_dim_pkm_dosen", "Memproses dimensi PKM dosen"},
            {"ETL_fact_dosen", "Memproses fakta dosen"},
            {"ETL_fact_dosen_tamu", "Memproses fakta dosen tamu"},
            {"ETL_fact_mahasiswa", "Memproses fakta mahasiswa"},
            {"ETL_fact_exchange_outbound", "Memproses fakta exchange outbound"},
            {"ETL_fact_exchange_inbound", "Memproses fakta exchange inbound"},
            {"ETL_fact_penelitian_dosen", "Memproses fakta penelitian dosen"},
            {"ETL_fact_luaran_penelitian_dosen", "Memproses fakta luaran penelitian dosen"},
            {"ETL_fact_pkm_dosen", "Memproses fakta PKM dosen"},
            {"ETL_fact_luaran_pkm_dosen", "Memproses fakta luaran PKM dosen"}
        }

        For i As Integer = 0 To steps.Length - 1
            Dim stepName As String = steps(i)
            Dim stepDescription As String = stepDescriptions(stepName)
            Dim progressText As String = String.Format("({0}/{1}) {2}", i + 1, steps.Length, stepDescription)
            
            ' Update progress dan percentage
            SetGlobalETLProgress(progressText)
            Dim progressPercent As Integer = ((i + 1) * 100) \ steps.Length
            Session("ETLProgressPercent") = progressPercent
            
            Try
                Select Case stepName
                    Case "ClearAllData"
                    ClearAllData()
                    Case "ETL_dim_fakultas"
                    ETL_dim_fakultas()
                    Case "ETL_dim_prodi"
                    ETL_dim_prodi()
                    Case "ETL_dim_waktu"
                    ETL_dim_waktu()
                    Case "ETL_dim_status_dosen"
                    ETL_dim_status_dosen()
                    Case "ETL_dim_dosen"
                    ETL_dim_dosen()
                    Case "ETL_dim_pendidikan"
                    ETL_dim_pendidikan()
                    Case "ETL_dim_negara"
                    ETL_dim_negara()
                    Case "ETL_dim_dosen_tamu"
                    ETL_dim_dosen_tamu()
                    Case "ETL_dim_mahasiswa"
                    ETL_dim_mahasiswa()
                    Case "ETL_dim_peserta_exchange_outbound"
                    ETL_dim_peserta_exchange_outbound()
                    Case "ETL_dim_kode_program_exchange_outbound"
                    ETL_dim_kode_program_exchange_outbound()
                    Case "ETL_dim_program_exchange_outbound"
                    ETL_dim_program_exchange_outbound()
                    Case "ETL_dim_universitas"
                    ETL_dim_universitas()
                    Case "ETL_dim_peserta_exchange_inbound"
                    ETL_dim_peserta_exchange_inbound()
                    Case "ETL_dim_kode_program_exchange_inbound"
                    ETL_dim_kode_program_exchange_inbound()
                    Case "ETL_dim_program_exchange_inbound"
                    ETL_dim_program_exchange_inbound()
                    Case "ETL_dim_skema_penelitian"
                    ETL_dim_skema_penelitian()
                    Case "ETL_dim_jenis_luaran_penelitian"
                    ETL_dim_jenis_luaran_penelitian()
                    Case "ETL_dim_penelitian_dosen"
                    ETL_dim_penelitian_dosen()
                    Case "ETL_dim_skema_pkm"
                    ETL_dim_skema_pkm()
                    Case "ETL_dim_jenis_luaran_pkm"
                    ETL_dim_jenis_luaran_pkm()
                    Case "ETL_dim_pkm_dosen"
                    ETL_dim_pkm_dosen()
                    Case "ETL_fact_dosen"
                    Staging()
                    ETL_fact_dosen()
                    Case "ETL_fact_dosen_tamu"
                    ETL_fact_dosen_tamu()
                    Case "ETL_fact_mahasiswa"
                    ETL_fact_mahasiswa()
                    Case "ETL_fact_exchange_outbound"
                    ETL_fact_exchange_outbound()
                    Case "ETL_fact_exchange_inbound"
                    ETL_fact_exchange_inbound()
                    Case "ETL_fact_penelitian_dosen"
                    ETL_fact_penelitian_dosen()
                    Case "ETL_fact_luaran_penelitian_dosen"
                    ETL_fact_luaran_penelitian_dosen()
                    Case "ETL_fact_pkm_dosen"
                    ETL_fact_pkm_dosen()
                    Case "ETL_fact_luaran_pkm_dosen"
                    ETL_fact_luaran_pkm_dosen()
                End Select
            Catch ex As Exception
                ClearAllData()
                Dim stepErrorMessage As String = "Error pada proses memperbarui data pada step " & stepName & ": " & ex.Message
                SetGlobalETLStatus("error", stepErrorMessage)
                Throw
            End Try
        Next
    End Sub

    ' Fungsi untuk insert log setelah ETL selesai
    Sub InsertETLLog()
        bukadoangpemer()
        qry = "INSERT INTO t_log_etl (created_at) VALUES (GETDATE())"
        simpanpemer(qry)
        tutuppemer()
    End Sub

    Sub ClearAllData()
        bukadoangpemer()

        ' Daftar tabel yang mau dihapus (urutkan dari FACT ke DIM)
        Dim tables As String() = {
            "fact_luaran_pkm_dosen",
            "fact_pkm_dosen",
            "fact_luaran_penelitian_dosen",
            "fact_penelitian_dosen",
            "fact_exchange_inbound",
            "fact_exchange_outbound",
            "fact_mahasiswa",
            "fact_dosen_tamu",
            "fact_dosen",
            "dim_pkm_dosen",
            "dim_skema_pkm",
            "dim_jenis_luaran_pkm",
            "dim_penelitian_dosen",
            "dim_skema_penelitian",
            "dim_jenis_luaran_penelitian",
            "dim_program_exchange_inbound",
            "dim_kode_program_exchange_inbound",
            "dim_peserta_exchange_inbound",
            "dim_program_exchange_outbound",
            "dim_kode_program_exchange_outbound",
            "dim_peserta_exchange_outbound",
            "dim_universitas",
            "dim_mahasiswa",
            "dim_negara",
            "dim_dosen_tamu",
            "dim_pendidikan",
            "dim_dosen",
            "dim_status_dosen",
            "dim_waktu",
            "dim_prodi",
            "dim_fakultas",
            "stg_t_pegawai_dosen",
            "stg_tjadwal_dosen",
            "stg_t_dosen_tamu",
            "stg_treg_mahasiswa",
            "stg_tjurus3",
            "stg_exchange_outbound",
            "stg_exchange_inbound",
            "stg_penelitian_dosen",
            "stg_luaran_penelitian_dosen",
            "stg_pkm_dosen",
            "stg_luaran_pkm_dosen",
            "t_clustering_dosen_mhs_hasil",
            "t_clustering_dosen_mhs_centroids",
            "t_clustering_dosen_mhs_stats",
            "t_clustering_dosen_mhs_metrics",
            "t_clustering_gender_hasil",
            "t_clustering_gender_centroids",
            "t_clustering_gender_stats",
            "t_clustering_gender_metrics"
        }

        ' Loop delete per batch agar cepat & tidak lock besar
        For Each tbl As String In tables
            Dim qry As String =
                "WHILE (1=1) " &
                "BEGIN " &
                "   DELETE TOP (500000) FROM " & tbl & "; " &
                "   IF @@ROWCOUNT = 0 BREAK; " &
                "END;"
            simpanpemer(qry)
        Next

        tutuppemer()
    End Sub

    Sub ETL_dim_fakultas()
        qry = "SELECT kd_div AS kd_fakultas, nama_fak AS nm_fakultas " & _
            "FROM t_fakultas " & _
            "WHERE kd_div IS NOT NULL " & _
            "  AND nama_fak IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_fakultas", connstringlintar)
    End Sub

    Sub ETL_dim_prodi()
        qry = "SELECT kode_jur AS kd_prodi, nama_jur AS nm_prodi, kode_div AS kd_fakultas " & _
            "FROM tjurus3 j " & _
            "JOIN t_fakultas f ON j.kode_div = f.kd_div " & _
            "WHERE kode_jur IS NOT NULL " & _
            "  AND nama_jur IS NOT NULL " & _
            "  AND kode_div IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_prodi", connstringlintar)
    End Sub

    Sub ETL_dim_waktu()
        ' === Insert data waktu ===
        ' Gunakan range tahun dari variabel module-level yang sudah di-set di RunETLProcess
        Dim awal As Integer = If(String.IsNullOrEmpty(tahunAwal), Year(Now) - 9, Convert.ToInt32(tahunAwal))
        Dim akhir As Integer = If(String.IsNullOrEmpty(tahunAkhir), Year(Now), Convert.ToInt32(tahunAkhir))
        
        ' Build dynamic UNION ALL untuk range tahun yang dipilih
        Dim tahunUnions As New List(Of String)
        For tahun As Integer = awal To akhir
            tahunUnions.Add("SELECT " & tahun & " AS tahun")
        Next
        
        qry = "INSERT INTO dim_waktu (id_waktu, tahun, semester, start_date, end_date) " & _
            "SELECT CAST(CAST(t.tahun AS VARCHAR(4)) + CAST(s.semester AS VARCHAR(1)) AS INT) AS id_waktu, " & _
            "       t.tahun AS tahun, " & _
            "       s.semester AS semester, " & _
            "       CASE s.semester " & _
            "           WHEN 1 THEN DATEFROMPARTS(t.tahun, 1, 1) " & _
            "           WHEN 2 THEN DATEFROMPARTS(t.tahun, 7, 1) " & _
            "       END AS start_date, " & _
            "       CASE s.semester " & _
            "           WHEN 1 THEN DATEFROMPARTS(t.tahun, 6, 30) " & _
            "           WHEN 2 THEN DATEFROMPARTS(t.tahun, 12, 31) " & _
            "       END AS end_date " & _
            "FROM ( " & _
            String.Join(" UNION ALL ", tahunUnions) & _
            ") t " & _
            "CROSS JOIN (SELECT 1 AS semester UNION ALL SELECT 2) s " & _
            "WHERE t.tahun IS NOT NULL " & _
            "  AND s.semester IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_waktu", connstringpemer)
    End Sub

    Sub ETL_dim_status_dosen()
        qry = "SELECT kdstatus AS kd_status, nmstatus AS nm_status " & _
            "FROM t_status " & _
            "WHERE kdstatus IS NOT NULL " & _
            "  AND nmstatus IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_status_dosen", connstringhrd)
    End Sub

    Sub ETL_dim_dosen()
        qry = "SELECT nik AS nik, nama AS nm_dosen, gelar AS gelar, kdjnskel AS jenis_kelamin " & _
            "FROM t_pegawai " & _
            "WHERE nik IS NOT NULL " & _
            "  AND nama IS NOT NULL " & _
            "  AND kdjnskel IS NOT NULL " & _
            "  AND pinabsen <> '999999' " & _
            "  AND kdstatus IN ('S10','S15')"

        BulkLoadOLEDBToSQLServer(qry, "dim_dosen", connstringhrd)
    End Sub

    Sub ETL_dim_pendidikan()
        qry = "SELECT kdpendidikan AS kd_pendidikan, nmpendidikan AS nm_pendidikan, kdjenjang AS kd_jenjang " & _
            "FROM t_pendidikan " & _
            "WHERE kdpendidikan IS NOT NULL " & _
            "  AND nmpendidikan IS NOT NULL " & _
            "  AND kdjenjang IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_pendidikan", connstringhrd)
    End Sub

    Sub ETL_dim_negara()
        qry = "SELECT id_negara AS id_negara, kd_negara AS kd_negara, nama_negara AS nm_negara " & _
            "FROM tep_negara " & _
            "WHERE id_negara IS NOT NULL " & _
            "  AND kd_negara IS NOT NULL " & _
            "  AND nama_negara IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_negara", connexchange)
    End Sub

    Sub ETL_dim_dosen_tamu()
        qry = "SELECT id_dosen_tamu AS id_dosen_tamu, title AS gelar, first_name AS nm_depan, last_name AS nm_belakang " & _
            "FROM t_dosen_tamu " & _
            "WHERE id_dosen_tamu IS NOT NULL " & _
            "  AND first_name IS NOT NULL " & _
            "  AND last_name IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_dosen_tamu", connstringlintar)
    End Sub

    Sub ETL_dim_mahasiswa()
        qry = "SELECT tb1.nim1 AS nim, tb1.nama AS nm_mahasiswa, " & _
            "CASE " & _
            "    WHEN tb2.jk = '1' THEN 'L' " & _
            "    WHEN tb2.jk = '2' THEN 'P' " & _
            "END AS jenis_kelamin " & _
            "FROM tbio01 tb1 " & _
            "JOIN tbio02 tb2 ON tb1.nim1 = tb2.nim1 " & _
            "WHERE tb1.nim0 IS NOT NULL " & _
            "  AND tb1.nim1 IS NOT NULL " & _
            "  AND tb1.nama IS NOT NULL " & _
            "  AND tb2.jk IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_mahasiswa", connstringdec)
    End Sub


    Sub ETL_dim_peserta_exchange_outbound()
        qry = "SELECT ids AS id_peserta, nim, nama AS nm_mahasiswa, " & _
              "CASE WHEN gender = 'Pria' THEN 'L' WHEN gender = 'Wanita' THEN 'P' END AS jenis_kelamin " & _
              "FROM tep_peserta_biodata " & _
              "WHERE ids IS NOT NULL " & _
              "  AND nim IS NOT NULL " & _
              "  AND nama IS NOT NULL " & _
              "  AND gender IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_peserta_exchange_outbound", connexchange)
    End Sub

    Sub ETL_dim_kode_program_exchange_outbound()
        qry = "SELECT kd_program AS kd_program, nm_program AS nm_program " & _
            "FROM m_program " & _
            "WHERE kd_program IS NOT NULL AND nm_program IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_kode_program_exchange_outbound", connexchange)
    End Sub

    Sub ETL_dim_program_exchange_outbound()
        qry = "SELECT id_tep_program AS id_program, tujuan " & _
            "FROM tep_program " & _
            "WHERE id_tep_program IS NOT NULL AND tujuan IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_program_exchange_outbound", connexchange)
    End Sub

    Sub ETL_dim_universitas()
        Dim universities1 As DataTable = GetDataTable("SELECT id_univ AS id_universitas, nama_univ AS nm_universitas " & _
                                                    "FROM tep_univ " & _
                                                    "WHERE id_univ IS NOT NULL AND nama_univ IS NOT NULL", connexchange)

        Dim universities2 As DataTable = GetDataTable("SELECT id_univ AS id_universitas, nama_univ AS nm_universitas " & _
                                                    "FROM tep_univ " & _
                                                    "WHERE id_univ IS NOT NULL AND nama_univ IS NOT NULL", connexchangenew)

        ' Combine the two DataTables
        universities1.Merge(universities2)

        ' Remove duplicates based on id_universitas
        Dim uniqueUniversities = universities1.AsEnumerable().GroupBy(Function(row) row.Field(Of Integer)("id_universitas")).Select(Function(group) group.First()).CopyToDataTable()

        ' Bulk insert into the target table
        BulkInsertPemerSQLServer("dim_universitas", uniqueUniversities)
    End Sub

    Sub ETL_dim_peserta_exchange_inbound()
        qry = "SELECT id_tep_peserta AS id_peserta, nim, nama AS nm_mahasiswa, " & _
            "CASE WHEN jk = '1' THEN 'L' WHEN jk = '2' THEN 'P' END AS jenis_kelamin " & _
            "FROM tep_peserta " & _
            "WHERE id_tep_peserta IS NOT NULL AND nim IS NOT NULL AND nama IS NOT NULL AND jk IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_peserta_exchange_inbound", connexchangenew)
    End Sub

    Sub ETL_dim_kode_program_exchange_inbound()
        qry = "SELECT kd_program AS kd_program, nm_program AS nm_program " & _
            "FROM m_program " & _
            "WHERE kd_program IS NOT NULL " & _
            "  AND nm_program IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_kode_program_exchange_inbound", connexchangenew)
    End Sub

    Sub ETL_dim_program_exchange_inbound()
        qry = "SELECT id_tep_program AS id_program, tujuan AS tujuan " & _
            "FROM tep_program " & _
            "WHERE id_tep_program IS NOT NULL " & _
            "  AND tujuan IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_program_exchange_inbound", connexchangenew)
    End Sub

    Sub ETL_dim_skema_penelitian()
        qry = "SELECT idskema AS id_skema, nama_skema AS nm_skema " & _
            "FROM tbl_master_skema " & _
            "WHERE idskema IS NOT NULL " & _
            "  AND nama_skema IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_skema_penelitian", connstringpenel)
    End Sub

    Sub ETL_dim_jenis_luaran_penelitian()
        qry = "SELECT kd_luaran AS kd_luaran, nama_luaran AS nm_luaran, publikasi AS publikasi " & _
            "FROM tbl_master_luaran " & _
            "WHERE kd_luaran IS NOT NULL " & _
            "  AND nama_luaran IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_jenis_luaran_penelitian", connstringpenel)
    End Sub

    Sub ETL_dim_penelitian_dosen()
        qry = "SELECT id_pen AS id_penelitian, judul AS judul " & _
            "FROM tbl_penelitian_pengajuan " & _
            "WHERE id_pen IS NOT NULL " & _
            "  AND judul IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_penelitian_dosen", connstringpenel)
    End Sub

    Sub ETL_dim_skema_pkm()
        qry = "SELECT idskema AS id_skema, nama_skema AS nm_skema " & _
            "FROM tbl_master_skema " & _
            "WHERE idskema IS NOT NULL " & _
            "  AND nama_skema IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_skema_pkm", connstringpkm)
    End Sub

    Sub ETL_dim_jenis_luaran_pkm()
        qry = "SELECT kd_luaran AS kd_luaran, nama_luaran AS nm_luaran, publikasi AS publikasi " & _
            "FROM tbl_master_luaran " & _
            "WHERE kd_luaran IS NOT NULL " & _
            "  AND nama_luaran IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_jenis_luaran_pkm", connstringpkm)
    End Sub

    Sub ETL_dim_pkm_dosen()
        qry = "SELECT id_pkm AS id_pkm, judul AS judul " & _
            "FROM tbl_pkm_pengajuan " & _
            "WHERE id_pkm IS NOT NULL " & _
            "  AND judul IS NOT NULL"

        BulkLoadOLEDBToSQLServer(qry, "dim_pkm_dosen", connstringpkm)
    End Sub

    Sub Staging()
        qry = "SELECT t.nik, t.nama, td.kode_jur, t.kdstatus, t.kdpend " & _
            "FROM t_pegawai t " & _
            "JOIN t_dosen td ON t.nik = td.nik " & _
            "WHERE t.nik IS NOT NULL " & _
            "  AND t.nama IS NOT NULL " & _
            "  AND td.kode_jur IS NOT NULL " & _
            "  AND t.kdstatus IS NOT NULL " & _
            "  AND t.kdpend IS NOT NULL"
        BulkLoadOLEDBToSQLServer(qry, "stg_t_pegawai_dosen", connstringhrd)

        qry = "SELECT kd_dosen, th_akdk " & _
            "FROM tjadwal " & _
            "WHERE kd_dosen IS NOT NULL " & _
            "  AND th_akdk IS NOT NULL " & _
            "  AND CAST(LEFT(th_akdk, 4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_tjadwal_dosen", connstringdec)

        qry = "SELECT id_dosen_tamu, tahun_akademik, kode_jur, id_universitas, id_negara " & _
            "FROM t_dosen_tamu " & _
            "WHERE id_dosen_tamu IS NOT NULL " & _
            "  AND kode_jur IS NOT NULL " & _
            "  AND id_universitas IS NOT NULL " & _
            "  AND id_negara IS NOT NULL " & _
            "  AND tahun_akademik IS NOT NULL " & _
            "  AND CAST(LEFT(tahun_akademik, 4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_t_dosen_tamu", connstringlintar)

        qry = "SELECT nim1, th_akdk, sts_reg " & _
            "FROM treg " & _
            "WHERE nim1 IS NOT NULL " & _
            "  AND th_akdk IS NOT NULL " & _
            "  AND sts_reg IN ('A','C') " & _
            "  AND CAST(LEFT(th_akdk, 4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_treg_mahasiswa", connstringdec)

        qry = "SELECT kode_jurnim, kode_jur " & _
            "FROM tjurus3 " & _
            "WHERE kode_jurnim IS NOT NULL " & _
            "  AND kode_jur IS NOT NULL"
        BulkLoadOLEDBToSQLServer(qry, "stg_tjurus3", connstringlintar)

        qry = "SELECT p.ids, p.kdprodi, t.id_tep_program, t.kd_program, t.id_negara, t.id_univ, t.tgl_awal, t.tgl_akhir " & _
            "FROM tep_peserta_biodata p " & _
            "JOIN tep_program t ON p.id_tep_program = t.id_tep_program " & _
            "WHERE p.ids IS NOT NULL " & _
            "  AND p.kdprodi IS NOT NULL " & _
            "  AND t.id_tep_program IS NOT NULL " & _
            "  AND t.kd_program IS NOT NULL " & _
            "  AND t.id_negara IS NOT NULL " & _
            "  AND t.id_univ IS NOT NULL " & _
            "  AND t.tgl_awal IS NOT NULL " & _
            "  AND t.tgl_akhir IS NOT NULL"
        BulkLoadOLEDBToSQLServer(qry, "stg_exchange_outbound", connexchange)

        qry = "SELECT p.id_tep_peserta, t.id_tep_program, t.kd_program, p.id_negara, t.id_univ, t.tgl_awal, t.tgl_akhir " & _
            "FROM tep_peserta p " & _
            "JOIN tep_program t ON p.id_tep_program = t.id_tep_program " & _
            "WHERE p.id_tep_peserta IS NOT NULL " & _
            "  AND t.id_tep_program IS NOT NULL " & _
            "  AND t.kd_program IS NOT NULL " & _
            "  AND p.id_negara IS NOT NULL " & _
            "  AND t.id_univ IS NOT NULL " & _
            "  AND t.tgl_awal IS NOT NULL " & _
            "  AND t.tgl_akhir IS NOT NULL"
        BulkLoadOLEDBToSQLServer(qry, "stg_exchange_inbound", connexchangenew)

        qry = "SELECT id_pen, kd_prodi, idskema, periode, dana_usulan, dana_usulan_reviewer, dana_hnr_disujui, dana_pnltn_disujui " & _
            "FROM tbl_penelitian_pengajuan " & _
            "WHERE id_pen IS NOT NULL " & _
            "  AND kd_prodi IS NOT NULL " & _
            "  AND idskema IS NOT NULL " & _
            "  AND periode IS NOT NULL " & _
            "  AND CAST(LEFT(periode,4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_penelitian_dosen", connstringpenel)


        qry = "SELECT pp.id_pen, pp.kd_luaran, pg.kd_prodi, pg.idskema, pg.periode " & _
            "FROM tbl_penelitian_pgj_luaran pp " & _
            "JOIN tbl_penelitian_pengajuan pg ON pp.id_pen = pg.id_pen " & _
            "WHERE pp.id_pen IS NOT NULL " & _
            "  AND pp.kd_luaran IS NOT NULL " & _
            "  AND pg.kd_prodi IS NOT NULL " & _
            "  AND pg.idskema IS NOT NULL " & _
            "  AND pg.periode IS NOT NULL " & _
            "  AND CAST(LEFT(pg.periode,4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_luaran_penelitian_dosen", connstringpenel)

        qry = "SELECT pp.id_pkm, pp.kd_prodi, pp.idskema, pp.periode, pp.dana_usulan, pp.dana_usulan_reviewer, pp.dana_hnr_disujui, pp.dana_pnltn_disujui " & _
            "FROM tbl_pkm_pengajuan pp " & _
            "WHERE pp.id_pkm IS NOT NULL " & _
            "  AND pp.kd_prodi IS NOT NULL " & _
            "  AND pp.idskema IS NOT NULL " & _
            "  AND pp.periode IS NOT NULL " & _
            "  AND CAST(LEFT(pp.periode,4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_pkm_dosen", connstringpkm)

        qry = "SELECT pp.id_pkm, pp.kd_luaran, pg.kd_prodi, pg.idskema, pg.periode " & _
            "FROM tbl_pkm_pgj_luaran pp " & _
            "JOIN tbl_pkm_pengajuan pg ON pp.id_pkm = pg.id_pkm " & _
            "WHERE pp.id_pkm IS NOT NULL " & _
            "  AND pp.kd_luaran IS NOT NULL " & _
            "  AND pg.kd_prodi IS NOT NULL " & _
            "  AND pg.idskema IS NOT NULL " & _
            "  AND pg.periode IS NOT NULL " & _
            "  AND CAST(LEFT(pg.periode,4) AS INT) BETWEEN " & tahunAwal & " AND " & tahunAkhir
        BulkLoadOLEDBToSQLServer(qry, "stg_luaran_pkm_dosen", connstringpkm)
    End Sub

    Sub ETL_fact_dosen()
        qry = "SELECT dd.nik, dp.kd_prodi, ds.kd_status, dpend.kd_pendidikan, dw.id_waktu " & _
            "FROM stg_t_pegawai_dosen t " & _
            "JOIN stg_tjadwal_dosen j ON t.nik = j.kd_dosen " & _
            "JOIN dim_dosen dd ON t.nik = dd.nik " & _
            "JOIN dim_prodi dp ON t.kode_jur = dp.kd_prodi " & _
            "JOIN dim_status_dosen ds ON t.kdstatus = ds.kd_status " & _
            "JOIN dim_pendidikan dpend ON t.kdpend = dpend.kd_pendidikan " & _
            "JOIN dim_waktu dw ON TRY_CAST(j.th_akdk AS INT) = dw.id_waktu " & _
            "GROUP BY dd.nik, dp.kd_prodi, ds.kd_status, dpend.kd_pendidikan, dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_dosen", connstringpemer)
    End Sub


    Sub ETL_fact_dosen_tamu()
        qry = "SELECT ddt.id_dosen_tamu, dp.kd_prodi, dn.id_negara, du.id_universitas, dw.id_waktu " & _
            "FROM stg_t_dosen_tamu tdt " & _
            "JOIN dim_dosen_tamu ddt ON tdt.id_dosen_tamu = ddt.id_dosen_tamu " & _
            "JOIN dim_prodi dp ON tdt.kode_jur = dp.kd_prodi " & _
            "JOIN dim_negara dn ON tdt.id_negara = dn.id_negara " & _
            "JOIN dim_universitas du ON tdt.id_universitas = du.id_universitas " & _
            "JOIN dim_waktu dw ON tdt.tahun_akademik = dw.id_waktu " & _
            "GROUP BY ddt.id_dosen_tamu, dp.kd_prodi, dn.id_negara, du.id_universitas, dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_dosen_tamu", connstringpemer)
    End Sub


    Sub ETL_fact_mahasiswa()
        qry = "SELECT dm.nim, dp.kd_prodi, dw.id_waktu " & _
            "FROM stg_treg_mahasiswa tr " & _
            "JOIN stg_tjurus3 tj ON LEFT(tr.nim1,3) = tj.kode_jurnim " & _
            "JOIN dim_mahasiswa dm ON tr.nim1 = dm.nim " & _
            "JOIN dim_prodi dp ON tj.kode_jur = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON tr.th_akdk = dw.id_waktu " & _
            "GROUP BY dm.nim, dp.kd_prodi, dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_mahasiswa", connstringpemer)
    End Sub


    Sub ETL_fact_exchange_outbound()
        qry = "SELECT dps.id_peserta, dp.kd_prodi, dpe.id_program, dkp.kd_program, dn.id_negara, du.id_universitas, dw.id_waktu, CAST(ROUND(DATEDIFF(DAY, s.tgl_awal, s.tgl_akhir) / 30.0, 0) AS INT) AS durasi_bulan " & _
            "FROM stg_exchange_outbound s " & _
            "JOIN stg_tjurus3 tj ON s.kdprodi = tj.kode_jurnim " & _
            "JOIN dim_prodi dp ON tj.kode_jur = dp.kd_prodi " & _
            "JOIN dim_peserta_exchange_outbound dps ON s.ids = dps.id_peserta " & _
            "JOIN dim_program_exchange_outbound dpe ON s.id_tep_program = dpe.id_program " & _
            "JOIN dim_kode_program_exchange_outbound dkp ON s.kd_program = dkp.kd_program " & _
            "JOIN dim_negara dn ON s.id_negara = dn.id_negara " & _
            "JOIN dim_universitas du ON s.id_univ = du.id_universitas " & _
            "JOIN dim_waktu dw ON s.tgl_awal BETWEEN dw.start_date AND dw.end_date"
        BulkLoadOLEDBToSQLServer(qry, "fact_exchange_outbound", connstringpemer)
    End Sub

    Sub ETL_fact_exchange_inbound()
        qry = "SELECT dps.id_peserta, dpe.id_program, dkp.kd_program, dn.id_negara, du.id_universitas, dw.id_waktu, CAST(ROUND(DATEDIFF(DAY, s.tgl_awal, s.tgl_akhir) / 30.0, 0) AS INT) AS durasi_bulan " & _
            "FROM stg_exchange_inbound s " & _
            "JOIN dim_peserta_exchange_inbound dps ON s.id_tep_peserta = dps.id_peserta " & _
            "JOIN dim_program_exchange_inbound dpe ON s.id_tep_program = dpe.id_program " & _
            "JOIN dim_kode_program_exchange_inbound dkp ON s.kd_program = dkp.kd_program " & _
            "JOIN dim_negara dn ON s.id_negara = dn.id_negara " & _
            "JOIN dim_universitas du ON s.id_univ = du.id_universitas " & _
            "JOIN dim_waktu dw ON s.tgl_awal BETWEEN dw.start_date AND dw.end_date"
        BulkLoadOLEDBToSQLServer(qry, "fact_exchange_inbound", connstringpemer)
    End Sub

    Sub ETL_fact_penelitian_dosen()
        qry = "SELECT dp.id_penelitian, df.kd_prodi, ds.id_skema, dw.id_waktu, s.dana_usulan, s.dana_usulan_reviewer, s.dana_hnr_disujui AS dana_honor_disetujui, s.dana_pnltn_disujui AS dana_penelitian_disetujui " & _
            "FROM stg_penelitian_dosen s " & _
            "JOIN stg_tjurus3 t ON s.kd_prodi = t.kode_jurnim " & _
            "JOIN dim_penelitian_dosen dp ON s.id_pen = dp.id_penelitian " & _
            "JOIN dim_prodi df ON t.kode_jur = df.kd_prodi " & _
            "JOIN dim_skema_penelitian ds ON s.idskema = ds.id_skema " & _
            "JOIN dim_waktu dw ON s.periode = dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_penelitian_dosen", connstringpemer)
    End Sub

    Sub ETL_fact_luaran_penelitian_dosen()
        qry = "SELECT dp.id_penelitian, dj.kd_luaran, df.kd_prodi, ds.id_skema, dw.id_waktu " & _
            "FROM stg_luaran_penelitian_dosen s " & _
            "JOIN stg_tjurus3 t ON s.kd_prodi = t.kode_jurnim " & _
            "JOIN dim_penelitian_dosen dp ON s.id_pen = dp.id_penelitian " & _
            "JOIN dim_jenis_luaran_penelitian dj ON s.kd_luaran = dj.kd_luaran " & _
            "JOIN dim_prodi df ON t.kode_jur = df.kd_prodi " & _
            "JOIN dim_skema_penelitian ds ON s.idskema = ds.id_skema " & _
            "JOIN dim_waktu dw ON s.periode = dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_luaran_penelitian_dosen", connstringpemer)
    End Sub

    Sub ETL_fact_pkm_dosen()
        qry = "SELECT dp.id_pkm, df.kd_prodi, ds.id_skema, dw.id_waktu, s.dana_usulan, s.dana_usulan_reviewer, s.dana_hnr_disujui AS dana_honor_disetujui, s.dana_pnltn_disujui AS dana_pkm_disetujui " & _
            "FROM stg_pkm_dosen s " & _
            "JOIN stg_tjurus3 t ON s.kd_prodi = t.kode_jurnim " & _
            "JOIN dim_pkm_dosen dp ON s.id_pkm = dp.id_pkm " & _
            "JOIN dim_prodi df ON t.kode_jur = df.kd_prodi " & _
            "JOIN dim_skema_pkm ds ON s.idskema = ds.id_skema " & _
            "JOIN dim_waktu dw ON s.periode = dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_pkm_dosen", connstringpemer)
    End Sub

    Sub ETL_fact_luaran_pkm_dosen()
        qry = "SELECT dp.id_pkm, dj.kd_luaran, df.kd_prodi, ds.id_skema, dw.id_waktu " & _
            "FROM stg_luaran_pkm_dosen s " & _
            "JOIN stg_tjurus3 t ON s.kd_prodi = t.kode_jurnim " & _
            "JOIN dim_pkm_dosen dp ON s.id_pkm = dp.id_pkm " & _
            "JOIN dim_jenis_luaran_pkm dj ON s.kd_luaran = dj.kd_luaran " & _
            "JOIN dim_prodi df ON t.kode_jur = df.kd_prodi " & _
            "JOIN dim_skema_pkm ds ON s.idskema = ds.id_skema " & _
            "JOIN dim_waktu dw ON s.periode = dw.id_waktu"
        BulkLoadOLEDBToSQLServer(qry, "fact_luaran_pkm_dosen", connstringpemer)
    End Sub



        ' Fungsi untuk mendapatkan waktu terakhir ETL dijalankan
    Function GetLastETLUpdate() As String
        qry = "SELECT TOP 1 created_at FROM t_log_etl ORDER BY created_at DESC"
        isidatapemer(qry, "getLastETL")
        
        Dim lastUpdate As String = ""
        If dtlistpemer.Rows.Count > 0 Then
            Dim createdAt As DateTime = CDate(dtlistpemer.Rows(0)("created_at"))
            lastUpdate = createdAt.ToString("dd MMM yyyy HH:mm")
        Else
            lastUpdate = "Belum pernah diperbarui"
        End If
        
        dtlistpemer.Clear()
        tutuppemer()
        Return lastUpdate
    End Function

    ' Initialize Data
    Sub NilaiAwal()
        ' Set last update time
        lblLastUpdate.Text = GetLastETLUpdate()
        
        ' Set available years
        lblAvailableYears.Text = GetAvailableYears()
        
        qry = "SELECT 'dim_fakultas' AS nama_tabel, COUNT(*) AS jumlah_row FROM dim_fakultas " & _
            "UNION ALL " & _
            "SELECT 'dim_prodi', COUNT(*) FROM dim_prodi " & _
            "UNION ALL " & _
            "SELECT 'dim_waktu', COUNT(*) FROM dim_waktu " & _
            "UNION ALL " & _
            "SELECT 'dim_status_dosen', COUNT(*) FROM dim_status_dosen " & _
            "UNION ALL " & _
            "SELECT 'dim_dosen', COUNT(*) FROM dim_dosen " & _
            "UNION ALL " & _
            "SELECT 'dim_pendidikan', COUNT(*) FROM dim_pendidikan " & _
            "UNION ALL " & _
            "SELECT 'dim_negara', COUNT(*) FROM dim_negara " & _
            "UNION ALL " & _
            "SELECT 'dim_dosen_tamu', COUNT(*) FROM dim_dosen_tamu " & _
            "UNION ALL " & _
            "SELECT 'dim_mahasiswa', COUNT(*) FROM dim_mahasiswa " & _
            "UNION ALL " & _
            "SELECT 'dim_peserta_exchange_outbound', COUNT(*) FROM dim_peserta_exchange_outbound " & _
            "UNION ALL " & _
            "SELECT 'dim_kode_program_exchange_outbound', COUNT(*) FROM dim_kode_program_exchange_outbound " & _
            "UNION ALL " & _
            "SELECT 'dim_program_exchange_outbound', COUNT(*) FROM dim_program_exchange_outbound " & _
            "UNION ALL " & _
            "SELECT 'dim_universitas', COUNT(*) FROM dim_universitas " & _
            "UNION ALL " & _
            "SELECT 'dim_peserta_exchange_inbound', COUNT(*) FROM dim_peserta_exchange_inbound " & _
            "UNION ALL " & _
            "SELECT 'dim_kode_program_exchange_inbound', COUNT(*) FROM dim_kode_program_exchange_inbound " & _
            "UNION ALL " & _
            "SELECT 'dim_program_exchange_inbound', COUNT(*) FROM dim_program_exchange_inbound " & _
            "UNION ALL " & _
            "SELECT 'dim_skema_penelitian', COUNT(*) FROM dim_skema_penelitian " & _
            "UNION ALL " & _
            "SELECT 'dim_jenis_luaran_penelitian', COUNT(*) FROM dim_jenis_luaran_penelitian " & _
            "UNION ALL " & _
            "SELECT 'dim_penelitian_dosen', COUNT(*) FROM dim_penelitian_dosen " & _
            "UNION ALL " & _
            "SELECT 'dim_skema_pkm', COUNT(*) FROM dim_skema_pkm " & _
            "UNION ALL " & _
            "SELECT 'dim_jenis_luaran_pkm', COUNT(*) FROM dim_jenis_luaran_pkm " & _
            "UNION ALL " & _
            "SELECT 'dim_pkm_dosen', COUNT(*) FROM dim_pkm_dosen " & _
            "UNION ALL " & _
            "SELECT 'fact_dosen', COUNT(*) FROM fact_dosen " & _
            "UNION ALL " & _
            "SELECT 'fact_dosen_tamu', COUNT(*) FROM fact_dosen_tamu " & _
            "UNION ALL " & _
            "SELECT 'fact_mahasiswa', COUNT(*) FROM fact_mahasiswa " & _
            "UNION ALL " & _
            "SELECT 'fact_exchange_outbound', COUNT(*) FROM fact_exchange_outbound " & _
            "UNION ALL " & _
            "SELECT 'fact_exchange_inbound', COUNT(*) FROM fact_exchange_inbound " & _
            "UNION ALL " & _
            "SELECT 'fact_penelitian_dosen', COUNT(*) FROM fact_penelitian_dosen " & _
            "UNION ALL " & _
            "SELECT 'fact_luaran_penelitian_dosen', COUNT(*) FROM fact_luaran_penelitian_dosen " & _
            "UNION ALL " & _
            "SELECT 'fact_pkm_dosen', COUNT(*) FROM fact_pkm_dosen " & _
            "UNION ALL " & _
            "SELECT 'fact_luaran_pkm_dosen', COUNT(*) FROM fact_luaran_pkm_dosen"

        isidatapemer(qry, "getdtEtl")
        tutuppemer()

        dtEtl.DataSource = dtlistpemer
        dtEtl.DataBind()
        dtEtl.Visible = True
        dtlistpemer.Clear()
        
        ' Isi dropdown tahun awal dan akhir (10 tahun terakhir secara manual)
        ddlTahunAwal.Items.Clear()
        ddlTahunAkhir.Items.Clear()
        
        Dim tahunSekarang As Integer = DateTime.Now.Year
        For i As Integer = 0 To 9
            Dim tahun As Integer = tahunSekarang - i
            ddlTahunAwal.Items.Add(New ListItem(tahun.ToString(), tahun.ToString()))
            ddlTahunAkhir.Items.Add(New ListItem(tahun.ToString(), tahun.ToString()))
        Next
        
        ' Set default: awal ke 10 tahun lalu, akhir ke tahun terbaru
        ddlTahunAwal.SelectedIndex = ddlTahunAwal.Items.Count - 1
        ddlTahunAkhir.SelectedIndex = 0
        
        tutuppemer()
        
        UpdatePageInfo()
    End Sub

    ' Pagination Event
    Sub dtEtl_PageIndexChanged(ByVal source As Object, ByVal e As GridViewPageEventArgs)
        dtEtl.PageIndex = e.NewPageIndex
        NilaiAwal()
    End Sub

    ' Update Page Info
    Sub UpdatePageInfo()
        If dtEtl.PageCount > 0 Then
            pageInfo.InnerHtml = "Halaman " & (dtEtl.PageIndex + 1) & " dari " & dtEtl.PageCount
        End If
    End Sub
    
    ' Fungsi untuk mendapatkan tahun yang tersedia di dim_waktu
    Function GetAvailableYears() As String
        qry = "SELECT MIN(tahun) AS min_tahun, MAX(tahun) AS max_tahun FROM dim_waktu"
        isidatapemer(qry, "getAvailableYears")
        
        If dtlistpemer.Rows.Count > 0 Then
            Dim minTahun As String = dtlistpemer.Rows(0)("min_tahun").ToString()
            Dim maxTahun As String = dtlistpemer.Rows(0)("max_tahun").ToString()
            
            dtlistpemer.Clear()
            tutuppemer()
            
            If minTahun = maxTahun Then
                Return minTahun
            Else
                Return minTahun & " - " & maxTahun
            End If
        Else
            dtlistpemer.Clear()
            tutuppemer()
            Return "Belum ada data"
        End If
    End Function
</script>

<div class="content-wrapper">
    <asp:Panel ID="pnlLs" runat="server" Width="100%">
    <section class="content-header" style="margin-top:20px;">
        <h1>
            MASTER DATA
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Data</li>
        </ol>
    </section>
    <section class="content">
        <div class="row">
            <div class="col-md-12">
                <div class="box box-primary">
                    <div class="box-header with-border">
                        <h3 class="box-title">Master Data</h3>
                    </div>
                    <div class="box-body">
                        <div class="alert alert-warning" style="margin-bottom: 15px;">
                            <i class="fa fa-exclamation-triangle"></i> <strong>Peringatan:</strong> Saat memperbarui data, semua data akan direset dan dashboard hanya akan menampilkan data untuk tahun yang dipilih.
                            <p style="margin-top: 10px; margin-bottom: 0;"><strong>Tahun tersedia saat ini:</strong> <asp:Label ID="lblAvailableYears" runat="server" Text="-"></asp:Label></p>
                        </div>
                        <div class="form-group" style="margin-bottom: 15px;">
                            <label>Pilih Range Tahun:</label><br/>
                            <label for="ddlTahunAwal">Tahun Awal:</label>
                            <asp:DropDownList ID="ddlTahunAwal" runat="server" CssClass="form-control" style="width: 150px; display: inline-block; margin-right: 10px;">
                            </asp:DropDownList>
                            <label for="ddlTahunAkhir">Tahun Akhir:</label>
                            <asp:DropDownList ID="ddlTahunAkhir" runat="server" CssClass="form-control" style="width: 150px; display: inline-block;">
                            </asp:DropDownList>
                        </div>
                        <asp:Button ID="btnETL" runat="server" Text="Perbarui Data" OnClick="ETLData" CssClass="btn btn-primary" />
                        <asp:Button ID="btnClustering" runat="server" Text="Proses Clustering" OnClick="ClusteringData" CssClass="btn btn-success" style="margin-left: 10px;" />
                        <span style="margin-left: 15px; color: #666; font-size: 14px;">
                            <i class="fa fa-clock-o"></i> Terakhir diperbarui: <asp:Label ID="lblLastUpdate" runat="server" Text="-" style="font-weight: bold;"></asp:Label>
                        </span>
                        
                        <!-- Progress Bar Container -->
                        <div id="progressBarContainer" style="display: none; margin-top: 20px; margin-bottom: 10px;">
                            <div style="background-color: #f4f4f4; border-radius: 4px; padding: 15px; border: 1px solid #ddd;">
                                <div style="margin-bottom: 10px;">
                                    <strong id="progressTitle">Memproses data...</strong>
                                </div>
                                <div class="progress" style="margin-bottom: 10px; height: 25px;">
                                    <div id="progressBar" class="progress-bar progress-bar-striped active" role="progressbar" 
                                         style="width: 0%; background-color: #3c8dbc;">
                                        <span id="progressPercent" style="font-weight: bold;">0%</span>
                                    </div>
                                </div>
                                <div id="progressMessage" style="color: #666; font-size: 13px;">
                                    Memulai proses...
                                </div>
                            </div>
                        </div>
                        
                        <div class="form-group" style="margin-top: 15px;">
                            <label>Status: <span id="statusIndicator">-</span></label>
                        </div>
                        <div class="row" style="margin-top:20px;">
                            <div id="pageInfo" runat="server" class="col-sm-12 text-muted"> </div>
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtEtl" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" DataKeyField="id_indikator" AllowPaging="True" PageSize="20"
                                OnPageIndexChanging="dtEtl_PageIndexChanged" PagerStyle-CssClass="customPager"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc" HeaderStyle-ForeColor="white">
                                <Columns>
                                    <asp:TemplateField HeaderText="No" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_no" runat="server" Text='<%# Container.DataItemIndex + 1 %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama Tabel" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama_tabel" runat="server" Text='<%# Eval("nama_tabel") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Jumlah Row" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_jumlah_row" runat="server" Text='<%# String.Format("{0:N0}", Eval("jumlah_row")) %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>
    </asp:Panel>
</div>

<style>
    /* Progress Bar Animation */
    @keyframes pulse {
        0% { opacity: 1; }
        50% { opacity: 0.8; }
        100% { opacity: 1; }
    }
    
    #progressBarContainer {
        animation: fadeIn 0.3s ease-in;
    }
    
    @keyframes fadeIn {
        from { opacity: 0; transform: translateY(-10px); }
        to { opacity: 1; transform: translateY(0); }
    }
    
    .progress-bar.active {
        animation: pulse 1.5s ease-in-out infinite;
    }
    
    #progressMessage {
        min-height: 20px;
        transition: all 0.3s ease;
    }
</style>

<script type="text/javascript">
    if (window.history.replaceState) {
        window.history.replaceState(null, null, window.location.href);
    }

    function showSwalLoadingWithPolling() {
        // Disable tombol ETL untuk mencegah multiple click
        disableETLButton();
        
        // Tampilkan progress bar
        showProgressBar('Memproses Data', 'Memulai proses ETL...');
        
        // Mulai polling untuk check status
        checkETLStatus();
    }

    function showProgressBar(title, message) {
        var container = document.getElementById('progressBarContainer');
        var titleEl = document.getElementById('progressTitle');
        var messageEl = document.getElementById('progressMessage');
        var progressBar = document.getElementById('progressBar');
        var progressPercent = document.getElementById('progressPercent');
        
        if (container) {
            container.style.display = 'block';
            if (titleEl) titleEl.textContent = title;
            if (messageEl) messageEl.textContent = message;
            if (progressBar) {
                progressBar.style.width = '0%';
                progressBar.className = 'progress-bar progress-bar-striped active';
                progressBar.style.backgroundColor = '#3c8dbc';
            }
            if (progressPercent) progressPercent.textContent = '0%';
        }
    }

    function updateProgressBar(percent, message) {
        var progressBar = document.getElementById('progressBar');
        var progressPercent = document.getElementById('progressPercent');
        var messageEl = document.getElementById('progressMessage');
        
        if (progressBar) {
            progressBar.style.width = percent + '%';
        }
        if (progressPercent) {
            progressPercent.textContent = percent + '%';
        }
        if (messageEl && message) {
            messageEl.textContent = message;
        }
    }

    function hideProgressBar() {
        var container = document.getElementById('progressBarContainer');
        if (container) {
            container.style.display = 'none';
        }
    }

    function showProgressSuccess(message) {
        var progressBar = document.getElementById('progressBar');
        var messageEl = document.getElementById('progressMessage');
        
        if (progressBar) {
            progressBar.style.width = '100%';
            progressBar.className = 'progress-bar progress-bar-success';
            progressBar.style.backgroundColor = '#00a65a';
        }
        if (messageEl) {
            messageEl.innerHTML = '<i class="fa fa-check-circle"></i> ' + message;
            messageEl.style.color = '#00a65a';
            messageEl.style.fontWeight = 'bold';
        }
    }

    function showProgressError(message) {
        var progressBar = document.getElementById('progressBar');
        var messageEl = document.getElementById('progressMessage');
        
        if (progressBar) {
            progressBar.className = 'progress-bar progress-bar-danger';
            progressBar.style.backgroundColor = '#dd4b39';
        }
        if (messageEl) {
            messageEl.innerHTML = '<i class="fa fa-times-circle"></i> ' + message;
            messageEl.style.color = '#dd4b39';
            messageEl.style.fontWeight = 'bold';
        }
    }

    function disableETLButton() {
        var btnETL = document.getElementById('<%= btnETL.ClientID %>');
        var btnClustering = document.getElementById('<%= btnClustering.ClientID %>');
        
        if (btnETL) {
            btnETL.disabled = true;
            btnETL.innerHTML = 'Memproses...';
            btnETL.style.opacity = '0.6';
        }
        if (btnClustering) {
            btnClustering.disabled = true;
            btnClustering.style.opacity = '0.6';
        }
    }

    function enableETLButton() {
        var btnETL = document.getElementById('<%= btnETL.ClientID %>');
        var btnClustering = document.getElementById('<%= btnClustering.ClientID %>');
        
        if (btnETL) {
            btnETL.disabled = false;
            btnETL.innerHTML = 'Perbarui Data';
            btnETL.style.opacity = '1';
        }
        if (btnClustering) {
            btnClustering.disabled = false;
            btnClustering.style.opacity = '1';
        }
    }

    function updateStatusIndicator(status) {
        var indicator = document.getElementById('statusIndicator');
        if (indicator) {
            if (status.indexOf('running') === 0) {
                indicator.innerHTML = '<span style="color: orange;">Sedang Berjalan' + (status.length > 7 ? ' ' + status.substring(8) : '') + '</span>';
            } else {
                switch(status) {
                    case 'completed':
                        indicator.innerHTML = '<span style="color: green;">Selesai</span>';
                        break;
                    case 'error':
                        indicator.innerHTML = '<span style="color: red;">Error</span>';
                        break;
                    default:
                        indicator.innerHTML = '<span style="color: gray;">Idle</span>';
                }
            }
        }
    }

    function checkETLStatus() {
        $.ajax({
            type: "GET",
            url: "/dashboard_pemeringkatan/StatusHandler.ashx?_=" + new Date().getTime(),
            dataType: "json",
            timeout: 10000, // 10 second timeout
            success: function(result) {
                if (result.status === "completed") {
                    showProgressSuccess('Data telah selesai diperbarui.');
                    enableETLButton();
                    updateStatusIndicator('completed');
                    
                    setTimeout(function() {
                        hideProgressBar();
                        Swal.fire({
                            icon: 'success',
                            title: 'Selesai!',
                            text: 'Data telah selesai diperbarui.',
                            confirmButtonColor: '#4bb32e'
                        }).then(() => {
                            location.reload();
                        });
                    }, 1500);
                } else if (result.status === "error") {
                    showProgressError('Terjadi kesalahan pada proses ETL');
                    enableETLButton();
                    updateStatusIndicator('error');
                    
                    setTimeout(function() {
                        Swal.fire({
                            icon: 'error',
                            title: 'Error!',
                            text: result.errorMessage || 'Terjadi kesalahan pada proses ETL',
                            confirmButtonColor: '#4bb32e',
                            width: '600px'
                        }).then(() => {
                            hideProgressBar();
                            location.reload();
                        });
                    }, 1500);
                } else if (result.status === "running") {
                    updateStatusIndicator('running');
                    
                    // Update progress message
                    if (result.progress) {
                        // Ekstrak nomor step dari progress (contoh: "(5/33) Memproses...")
                        var match = result.progress.match(/\((\d+)\/(\d+)\)/);
                        if (match) {
                            var current = parseInt(match[1]);
                            var total = parseInt(match[2]);
                            var percent = Math.round((current / total) * 100);
                            updateProgressBar(percent, result.progress);
                        } else {
                            updateProgressBar(50, result.progress);
                        }
                    }
                    
                    // Poll lagi setelah 2 detik
                    setTimeout(function() {
                        checkETLStatus();
                    }, 2000);
                } else {
                    // Status tidak dikenal, tetap poll dengan delay lebih lama
                    setTimeout(function() {
                        checkETLStatus();
                    }, 3000);
                }
            },
            error: function(xhr, status, error) {
                console.log('Error polling status:', status, error);
                
                // Jika timeout atau error jaringan, coba lagi
                if (status === 'timeout' || status === 'error') {
                    setTimeout(function() {
                        checkETLStatus();
                    }, 3000);
                } else {
                    // Error fatal, stop polling
                    showProgressError('Tidak dapat memeriksa status: ' + error);
                    enableETLButton();
                    updateStatusIndicator('error');
                    
                    setTimeout(function() {
                        Swal.fire({
                            icon: 'error',
                            title: 'Error!',
                            text: 'Tidak dapat memeriksa status: ' + error,
                            confirmButtonColor: '#4bb32e'
                        }).then(() => {
                            hideProgressBar();
                        });
                    }, 1500);
                }
            }
        });
    }

    // Fungsi untuk tombol Clustering
    function showSwalLoadingWithPollingClustering() {
        disableClusteringButton();
        
        // Tampilkan progress bar
        showProgressBar('Proses Clustering', 'Memulai proses clustering...');
        
        // Mulai polling untuk check status
        checkClusteringStatus();
    }

    function disableClusteringButton() {
        var btnClustering = document.getElementById('<%= btnClustering.ClientID %>');
        var btnETL = document.getElementById('<%= btnETL.ClientID %>');
        
        if (btnClustering) {
            btnClustering.disabled = true;
            btnClustering.innerHTML = 'Memproses...';
            btnClustering.style.opacity = '0.6';
        }
        if (btnETL) {
            btnETL.disabled = true;
            btnETL.style.opacity = '0.6';
        }
    }

    function enableClusteringButton() {
        var btnClustering = document.getElementById('<%= btnClustering.ClientID %>');
        var btnETL = document.getElementById('<%= btnETL.ClientID %>');
        
        if (btnClustering) {
            btnClustering.disabled = false;
            btnClustering.innerHTML = 'Proses Clustering';
            btnClustering.style.opacity = '1';
        }
        if (btnETL) {
            btnETL.disabled = false;
            btnETL.style.opacity = '1';
        }
    }

    function checkClusteringStatus() {
        $.ajax({
            type: "GET",
            url: "/dashboard_pemeringkatan/StatusHandler.ashx?_=" + new Date().getTime(),
            dataType: "json",
            timeout: 10000, // 10 second timeout
            success: function(result) {
                if (result.status === "completed") {
                    showProgressSuccess('Proses clustering telah selesai.');
                    enableClusteringButton();
                    updateStatusIndicator('completed');
                    
                    setTimeout(function() {
                        hideProgressBar();
                        Swal.fire({
                            icon: 'success',
                            title: 'Selesai!',
                            text: 'Proses clustering telah selesai.',
                            confirmButtonColor: '#4bb32e'
                        }).then(() => {
                            location.reload();
                        });
                    }, 1500);
                } else if (result.status === "error") {
                    showProgressError(result.errorMessage || 'Terjadi kesalahan pada proses clustering');
                    enableClusteringButton();
                    updateStatusIndicator('error');
                    
                    setTimeout(function() {
                        Swal.fire({
                            icon: 'error',
                            title: 'Error!',
                            text: result.errorMessage || 'Terjadi kesalahan pada proses clustering',
                            confirmButtonColor: '#4bb32e',
                            width: '600px'
                        }).then(() => {
                            hideProgressBar();
                            location.reload();
                        });
                    }, 1500);
                } else if (result.status === "running") {
                    updateStatusIndicator('running');
                    
                    // Update progress message
                    if (result.progress) {
                        // Gunakan progressPercent dari server jika tersedia
                        var percent = 50; // default
                        if (result.progressPercent !== undefined && result.progressPercent > 0) {
                            percent = result.progressPercent;
                        } else {
                            // Fallback: Cek apakah ini pesan clustering dengan tahun
                            // Format: "(2/5) Clustering Dosen Mahasiswa - Tahun 2023"
                            var yearMatch = result.progress.match(/\((\d+)\/(\d+)\)/);
                            if (yearMatch) {
                                var current = parseInt(yearMatch[1]);
                                var total = parseInt(yearMatch[2]);
                                percent = Math.round((current / total) * 100);
                            }
                        }
                        updateProgressBar(percent, result.progress);
                    }
                    
                    // Poll lagi setelah 2 detik
                    setTimeout(function() {
                        checkClusteringStatus();
                    }, 2000);
                } else {
                    // Status tidak dikenal, tetap poll dengan delay lebih lama
                    setTimeout(function() {
                        checkClusteringStatus();
                    }, 3000);
                }
            },
            error: function(xhr, status, error) {
                console.log('Error polling status:', status, error);
                
                // Jika timeout atau error jaringan, coba lagi
                if (status === 'timeout' || status === 'error') {
                    setTimeout(function() {
                        checkClusteringStatus();
                    }, 3000);
                } else {
                    // Error fatal, stop polling
                    showProgressError('Tidak dapat memeriksa status: ' + error);
                    enableClusteringButton();
                    updateStatusIndicator('error');
                    
                    setTimeout(function() {
                        Swal.fire({
                            icon: 'error',
                            title: 'Error!',
                            text: 'Tidak dapat memeriksa status: ' + error,
                            confirmButtonColor: '#4bb32e'
                        }).then(() => {
                            hideProgressBar();
                        });
                    }, 1500);
                }
            }
        });
    }
</script>