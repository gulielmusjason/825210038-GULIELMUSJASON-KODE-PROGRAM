<!-- #INCLUDE file ="/con_ascx2022/conpemeringkatan.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conlintar2022.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conhrd_260616a.ascx" -->
<!-- #INCLUDE file ="/dashboard_pemeringkatan/ascx/cekauthpemeringkatan.ascx" -->
<%@ Import Namespace="ClosedXML.Excel" %>
<%@ Import Namespace="System.IO" %>

<script runat="server">
    Public chartConfigJson As String = "[]"
    Public clusterStatsHtml As String = "" ' Untuk penjelasan cluster fakultas
    Public clusterSilhouetteScore As String = "" ' Silhouette score fakultas
    Public clusterOptimalK As String = "" ' K optimal fakultas
    Public clusterCalinskiIndex As String = "" ' Calinski-Harabasz Index fakultas
    Public clusterWCSS As String = "" ' WCSS (Elbow method) fakultas
    
    ' Variabel untuk clustering Dosen-Mahasiswa
    Public clusterDosenMhsStatsHtml As String = "" ' Untuk penjelasan cluster dosen-mhs
    Public clusterDosenMhsSilhouetteScore As String = "" ' Silhouette score dosen-mhs
    Public clusterDosenMhsOptimalK As String = "" ' K optimal dosen-mhs
    Public clusterDosenMhsCalinskiIndex As String = "" ' Calinski-Harabasz Index dosen-mhs
    Public clusterDosenMhsWCSS As String = "" ' WCSS dosen-mhs
    
    ' Variables untuk Faculty Staff data
    Public facultyStaffFullTime As String = "0"
    Public facultyStaffPartTime As String = "0"
    Public facultyStaffHC As String = "0"
    Public facultyStaffFTE As String = "0"
    
    ' Variables untuk Faculty Staff Male data
    Public facultyStaffMaleFullTime As String = "0"
    Public facultyStaffMalePartTime As String = "0"
    Public facultyStaffMaleHC As String = "0"
    Public facultyStaffMaleFTE As String = "0"

    ' Variables untuk Faculty Staff Female data
    Public facultyStaffFemaleFullTime As String = "0"
    Public facultyStaffFemalePartTime As String = "0"
    Public facultyStaffFemaleHC As String = "0"
    Public facultyStaffFemaleFTE As String = "0"
    
    ' Variables untuk Faculty Staff PhD data
    Public facultyStaffPhDFullTime As String = "0"
    Public facultyStaffPhDPartTime As String = "0"
    Public facultyStaffPhDHC As String = "0"
    Public facultyStaffPhDFTE As String = "0"
    
    Private Shared randomGenerator As New Random()
    
    Sub Page_Load(sender As Object, e As EventArgs)
        cekauthlintar()
        CekAuthPemeringkatan()
        If Not Page.IsPostBack Then
            LoadPemeringkatan()
            LoadYearDropdown()
            LoadFakultasDropdown()
            LoadDashboardKPIData()
            LoadDashboardData()
            LoadAndConfigureCharts()
        End If
    End Sub

    Sub LoadPemeringkatan()
        ' Ambil nama file saat ini tanpa extension
        Dim currentFileName As String = System.IO.Path.GetFileNameWithoutExtension(Request.PhysicalPath)
        
        ' Query database berdasarkan nama file
        qry = "SELECT id_pemeringkatan, nama_pemeringkatan FROM t_master_pemeringkatan WHERE nama_url = '" & currentFileName.Replace("'", "''") & "' AND aktif = 1"
        isidatapemer(qry, "getPemeringkatan")
        tutuppemer()

        ' Jika tidak ada data, redirect ke index
        If dtlistpemer.Rows.Count = 0 Then
            Response.Redirect("/dashboard_pemeringkatan/index.aspx")
            Return
        End If

        ' Set judul dan simpan id_pemeringkatan ke session untuk digunakan di fungsi lain
        lblTitle.Text = dtlistpemer.Rows(0)("nama_pemeringkatan").ToString()
        Session("currentIdPemeringkatan") = dtlistpemer.Rows(0)("id_pemeringkatan").ToString()
    End Sub


    Sub LoadYearDropdown()
        ' Get distinct years from dim_waktu table
        qry  = "SELECT DISTINCT tahun FROM dim_waktu ORDER BY tahun DESC"
        isidatapemer(qry, "getYears")
        tutuppemer()
        
        ddlTahun.Items.Clear()
        
        ' Add years from dim_waktu
        For Each row As DataRow In dtlistpemer.Rows
            Dim tahun As String = row("tahun").ToString()
            ddlTahun.Items.Add(New ListItem(tahun, tahun))
        Next
        
        ' Set current year as selected if available, otherwise select first item
        Dim currentYear As String = DateTime.Now.Year.ToString()
        If ddlTahun.Items.FindByValue(currentYear) IsNot Nothing Then
            ddlTahun.SelectedValue = currentYear
        ElseIf ddlTahun.Items.Count > 0 Then
            ddlTahun.SelectedIndex = 0
        End If
    End Sub

    Sub LoadFakultasDropdown()
        ddlFakultas.Items.Clear()

        If Session("pemerRole") = "admin" Or Session("pemerRole") = "superadmin" Then
            qry = "SELECT kd_fakultas, nm_fakultas FROM dim_fakultas ORDER BY nm_fakultas"
            ddlFakultas.Items.Add(New ListItem("Semua Fakultas", "ALL"))
        Else if Session("superAdmin") = "yes"
            qry = "SELECT kd_fakultas, nm_fakultas FROM dim_fakultas ORDER BY nm_fakultas"
        Else
            qry = "SELECT df.kd_fakultas, df.nm_fakultas " & _
                "FROM dim_fakultas df " & _
                "JOIN t_operator_fakultas tf ON df.kd_fakultas = tf.kd_fakultas " & _
                "WHERE tf.nik = '" & Session("idLintar") & "' " & _
                "ORDER BY df.nm_fakultas"
        End If

        isidatapemer2(qry, "getFakultas")
        tutuppemer()

        For Each row As DataRow In dtlistpemer2.Rows
            Dim kdFakultas As String = row("kd_fakultas").ToString()
            Dim nmFakultas As String = row("nm_fakultas").ToString()
            ddlFakultas.Items.Add(New ListItem(nmFakultas, kdFakultas))
        Next

        dtlistpemer2.Clear()
    End Sub

    Sub ddlTahun_SelectedIndexChanged()
        LoadDashboardKPIData()
        LoadDashboardData()
        LoadAndConfigureCharts()
    End Sub

    Sub ddlFakultas_SelectedIndexChanged()
        LoadDashboardKPIData()
        LoadDashboardData()
        LoadAndConfigureCharts()
    End Sub

    Sub LoadDashboardKPIData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        Dim dashboardData As New List(Of Object)()
        
        ' Query untuk total mahasiswa berdasarkan tahun yang dipilih
        qry = "SELECT COUNT(DISTINCT nim) as total_mahasiswa " & _
            "FROM fact_mahasiswa fm " & _
            "JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu " & _
            "WHERE dw.tahun = " & selectedYear
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        
        isidatapemer(qry, "getTotalMahasiswa")
        tutuppemer()
        Dim totalMahasiswa As Integer = If(dtlistpemer.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer.Rows(0)("total_mahasiswa")), _
            Convert.ToInt32(dtlistpemer.Rows(0)("total_mahasiswa")), 0)
        dtlistpemer.Clear()

        ' Query untuk total dosen
        qry = "SELECT COUNT(DISTINCT f.nik) AS total_dosen " & _
            "FROM fact_dosen f " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "WHERE dw.tahun = " & selectedYear
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer2(qry, "getTotalDosen")
        tutuppemer()
        Dim totalDosen As Integer = If(dtlistpemer2.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer2.Rows(0)("total_dosen")), _
            Convert.ToInt32(dtlistpemer2.Rows(0)("total_dosen")), 0)
        dtlistpemer2.Clear()

        ' Hitung rasio dosen per mahasiswa
        Dim rasioDosen As String = "0"
        If totalMahasiswa > 0 AndAlso totalDosen > 0 Then
            rasioDosen = String.Format("1:{0:F0}", totalMahasiswa / totalDosen)
        End If

        ' Query total mahasiswa internasional
        qry = "SELECT COUNT(DISTINCT fe.id_peserta) AS total_mahasiswa_internasional " & _
            "FROM fact_exchange_inbound fe " & _
            "JOIN dim_waktu dw ON fe.id_waktu = dw.id_waktu " & _
            "JOIN dim_negara dn ON fe.id_negara = dn.id_negara " & _
            "WHERE dw.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID'"
            
        isidatapemer3(qry, "getTotalMahasiswaInternasional")
        tutuppemer()
        Dim totalMahasiswaInternasional As Integer = If(dtlistpemer3.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer3.Rows(0)("total_mahasiswa_internasional")), _
            Convert.ToInt32(dtlistpemer3.Rows(0)("total_mahasiswa_internasional")), 0)
        dtlistpemer3.Clear()

        Dim rasioMahasiswaInternasional As String = "0"
        If totalMahasiswa > 0 AndAlso totalMahasiswaInternasional > 0 Then
            rasioMahasiswaInternasional = String.Format("1:{0:F0}", totalMahasiswa / totalMahasiswaInternasional)
        End If

        ' Query total dosen internasional
        qry = "SELECT COUNT(DISTINCT f.id_dosen_tamu) AS total_dosen_internasional " & _
            "FROM fact_dosen_tamu f " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_negara dn ON f.id_negara = dn.id_negara " & _
            "WHERE dw.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID'"
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer4(qry, "getTotalDosenInternasional")
        tutuppemer()
        Dim totalDosenInternasional As Integer = If(dtlistpemer4.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer4.Rows(0)("total_dosen_internasional")), _
            Convert.ToInt32(dtlistpemer4.Rows(0)("total_dosen_internasional")), 0)
        dtlistpemer4.Clear()

        Dim rasioDosenInternasional As String = "0"
        If totalDosen > 0 AndAlso totalDosenInternasional > 0 Then
            rasioDosenInternasional = String.Format("1:{0:F0}", totalDosen / totalDosenInternasional)
        End If

        dashboardData.AddRange(New Object() {
            New With {
                .Total = rasioDosen,
                .Title = "Rasio Dosen per Mahasiswa",
                .BgClass = "bg-blue",
                .Icon = "fa-users",
                .Width = "4"
            },
            New With {
                .Total = rasioMahasiswaInternasional,
                .Title = "Rasio Mahasiswa Internasional",
                .BgClass = "bg-purple",
                .Icon = "fa-globe",
                .Width = "4"
            },
            New With {
                .Total = rasioDosenInternasional,
                .Title = "Rasio Dosen Internasional",
                .BgClass = "bg-navy",
                .Icon = "fa-user",
                .Width = "4"
            }
        })

        rptDashboardKPI.DataSource = dashboardData
        rptDashboardKPI.DataBind()
    End Sub

    Sub LoadFacultyStaffData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        
        Try
            qry = "SELECT " & _
                "ds.kd_status, " & _
                "COALESCE(COUNT(DISTINCT f.nik), 0) AS TOTAL_DOSEN " & _
                "FROM dim_status_dosen ds " & _
                "LEFT JOIN fact_dosen f ON ds.kd_status = f.kd_status " & _
                "LEFT JOIN dim_dosen dd ON f.nik = dd.nik " & _
                "LEFT JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
                "LEFT JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
                "LEFT JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
                "WHERE ds.kd_status IN ('S10', 'S15') " & _
                "AND dw.tahun = " & selectedYear & " "
            
            If selectedFakultas <> "ALL" Then
                qry &= "AND df.kd_fakultas = '" & selectedFakultas & "' "
            End If
            
            qry &= "GROUP BY ds.kd_status"
            
            isidatapemer(qry, "getFacultyStaffData")
            tutuppemer()
            
            Dim fullTime As Integer = 0
            Dim partTime As Integer = 0
            
            For Each row As DataRow In dtlistpemer.Rows
                Dim status As String = row("kd_status").ToString()
                Dim total As Integer = Convert.ToInt32(row("TOTAL_DOSEN"))
                
                If status = "S10" Then
                    fullTime = total
                ElseIf status = "S15" Then
                    partTime = total
                End If
            Next
            
            facultyStaffFullTime = fullTime.ToString()
            facultyStaffPartTime = partTime.ToString()
            facultyStaffHC = (fullTime + partTime).ToString()
            facultyStaffFTE = (fullTime + (partTime / 3.0)).ToString("F2")

            ' Round FTE to nearest integer
            Dim fteValue As Double = fullTime + (partTime / 3.0)
            facultyStaffFTE = Math.Round(fteValue).ToString()
            
            dtlistpemer.Clear()
            
        Catch ex As Exception
            facultyStaffFullTime = "0"
            facultyStaffPartTime = "0"
            facultyStaffHC = "0"
            facultyStaffFTE = "0"
        End Try
    End Sub
    
    Sub LoadFacultyStaffMaleData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        
        Try
            qry = "SELECT " & _
                "ds.kd_status, " & _
                "COALESCE(COUNT(DISTINCT f.nik), 0) AS TOTAL_DOSEN " & _
                "FROM dim_status_dosen ds " & _
                "LEFT JOIN fact_dosen f ON ds.kd_status = f.kd_status " & _
                "LEFT JOIN dim_dosen dd ON f.nik = dd.nik " & _
                "LEFT JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
                "LEFT JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
                "LEFT JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
                "WHERE ds.kd_status IN ('S10', 'S15') " & _
                "AND dw.tahun = " & selectedYear & " " & _
                "AND dd.jenis_kelamin = 'L' "
            
            If selectedFakultas <> "ALL" Then
                qry &= "AND df.kd_fakultas = '" & selectedFakultas & "' "
            End If
            
            qry &= "GROUP BY ds.kd_status"
            
            isidatapemer(qry, "getFacultyStaffMaleData")
            tutuppemer()
            
            Dim fullTime As Integer = 0
            Dim partTime As Integer = 0
            
            For Each row As DataRow In dtlistpemer.Rows
                Dim status As String = row("kd_status").ToString()
                Dim total As Integer = Convert.ToInt32(row("TOTAL_DOSEN"))
                
                If status = "S10" Then
                    fullTime = total
                ElseIf status = "S15" Then
                    partTime = total
                End If
            Next
            
            facultyStaffMaleFullTime = fullTime.ToString()
            facultyStaffMalePartTime = partTime.ToString()
            facultyStaffMaleHC = (fullTime + partTime).ToString()
            ' Calculate FTE value
            Dim fteValue As Double = fullTime + (partTime / 3.0)
            facultyStaffMaleFTE = Math.Round(fteValue).ToString()
            
            dtlistpemer.Clear()
            
        Catch ex As Exception
            facultyStaffMaleFullTime = "0"
            facultyStaffMalePartTime = "0"
            facultyStaffMaleHC = "0"
            facultyStaffMaleFTE = "0"
        End Try
    End Sub
    

    Sub LoadFacultyStaffFemaleData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        
        Try
            qry = "SELECT " & _
                "ds.kd_status, " & _
                "COALESCE(COUNT(DISTINCT f.nik), 0) AS TOTAL_DOSEN " & _
                "FROM dim_status_dosen ds " & _
                "LEFT JOIN fact_dosen f ON ds.kd_status = f.kd_status " & _
                "LEFT JOIN dim_dosen dd ON f.nik = dd.nik " & _
                "LEFT JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
                "LEFT JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
                "LEFT JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
                "WHERE ds.kd_status IN ('S10', 'S15') " & _
                "AND dw.tahun = " & selectedYear & " " & _
                "AND dd.jenis_kelamin = 'P' "
            
            If selectedFakultas <> "ALL" Then
                qry &= "AND df.kd_fakultas = '" & selectedFakultas & "' "
            End If
            
            qry &= "GROUP BY ds.kd_status"
            
            isidatapemer(qry, "getFacultyStaffFemaleData")
            tutuppemer()
            
            Dim fullTime As Integer = 0
            Dim partTime As Integer = 0
            
            For Each row As DataRow In dtlistpemer.Rows
                Dim status As String = row("kd_status").ToString()
                Dim total As Integer = Convert.ToInt32(row("TOTAL_DOSEN"))
                
                If status = "S10" Then
                    fullTime = total
                ElseIf status = "S15" Then
                    partTime = total
                End If
            Next
            
            facultyStaffFemaleFullTime = fullTime.ToString()
            facultyStaffFemalePartTime = partTime.ToString()
            facultyStaffFemaleHC = (fullTime + partTime).ToString()
            Dim fteValue As Double = fullTime + (partTime / 3.0)
            facultyStaffFemaleFTE = Math.Round(fteValue).ToString()
            
            dtlistpemer.Clear()
            
        Catch ex As Exception
            facultyStaffFemaleFullTime = "0"
            facultyStaffFemalePartTime = "0"
            facultyStaffFemaleHC = "0"
            facultyStaffFemaleFTE = "0"
        End Try
    End Sub
    
    Sub LoadFacultyStaffPhDData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        
        Try
            qry = "SELECT " & _
                "ds.kd_status, " & _
                "COALESCE(COUNT(DISTINCT f.nik), 0) AS TOTAL_DOSEN_DOKTOR " & _
                "FROM dim_status_dosen ds " & _
                "LEFT JOIN fact_dosen f ON ds.kd_status = f.kd_status " & _
                "LEFT JOIN dim_pendidikan dp ON f.kd_pendidikan = dp.kd_pendidikan " & _
                "LEFT JOIN dim_dosen dd ON f.nik = dd.nik " & _
                "LEFT JOIN dim_prodi dpr ON f.kd_prodi = dpr.kd_prodi " & _
                "LEFT JOIN dim_fakultas df ON dpr.kd_fakultas = df.kd_fakultas " & _
                "LEFT JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
                "WHERE dp.kd_pendidikan = 'P7' " & _
                "AND ds.kd_status IN ('S10', 'S15') " & _
                "AND dw.tahun = " & selectedYear & " "
            
            If selectedFakultas <> "ALL" Then
                qry &= "AND df.kd_fakultas = '" & selectedFakultas & "' "
            End If
            
            qry &= "GROUP BY ds.kd_status"
            
            isidatapemer(qry, "getFacultyStaffPhDData")
            tutuppemer()
            
            Dim fullTime As Integer = 0
            Dim partTime As Integer = 0
            
            For Each row As DataRow In dtlistpemer.Rows
                Dim status As String = row("kd_status").ToString()
                Dim total As Integer = If(IsNumeric(row("TOTAL_DOSEN_DOKTOR")), Convert.ToInt32(row("TOTAL_DOSEN_DOKTOR")), 0)
                
                If status = "S10" Then
                    fullTime = total
                ElseIf status = "S15" Then
                    partTime = total
                End If
            Next
            
            Dim hc As Integer = fullTime + partTime
            Dim fte As Integer = Math.Round(fullTime + (partTime / 3.0))
            
            facultyStaffPhDFullTime = fullTime.ToString()
            facultyStaffPhDPartTime = partTime.ToString()
            facultyStaffPhDHC = hc.ToString()
            facultyStaffPhDFTE = fte.ToString()
            
            dtlistpemer.Clear()
            
        Catch ex As Exception
            facultyStaffPhDFullTime = "0"
            facultyStaffPhDPartTime = "0"
            facultyStaffPhDHC = "0"
            facultyStaffPhDFTE = "0"
        End Try
    End Sub

    Sub LoadDashboardData()
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        Dim selectedFakultas As String = ddlFakultas.SelectedValue
        Dim dashboardData As New List(Of Object)()

        ' Query untuk total mahasiswa
        qry = "SELECT COUNT(DISTINCT nim) as total_mahasiswa " & _
            "FROM fact_mahasiswa fm " & _
            "JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu " & _
            "JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "WHERE dw.tahun = " & selectedYear
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer(qry, "getTotalMahasiswa")
        tutuppemer()
        Dim totalMahasiswa As String = If(dtlistpemer.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer.Rows(0)("total_mahasiswa")), _
            dtlistpemer.Rows(0)("total_mahasiswa").ToString(), "0")
        dtlistpemer.Clear()

        ' Query untuk total dosen
        qry = "SELECT COUNT(DISTINCT f.nik) AS total_dosen " & _
            "FROM fact_dosen f " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "WHERE dw.tahun = " & selectedYear
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer2(qry, "getTotalDosen")
        tutuppemer()
        Dim totalDosen As String = If(dtlistpemer2.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer2.Rows(0)("total_dosen")), _
            dtlistpemer2.Rows(0)("total_dosen").ToString(), "0")
        dtlistpemer2.Clear()

        ' Query untuk total mahasiswa internasional
        qry = "SELECT COUNT(DISTINCT fe.id_peserta) AS total_mahasiswa_internasional " & _
            "FROM fact_exchange_inbound fe " & _
            "JOIN dim_waktu dw ON fe.id_waktu = dw.id_waktu " & _
            "JOIN dim_negara dn ON fe.id_negara = dn.id_negara " & _
            "WHERE dw.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID'"

        isidatapemer3(qry, "getInternationalStudents")
        tutuppemer()
        Dim totalMahasiswaInternasional As String = If(dtlistpemer3.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer3.Rows(0)("total_mahasiswa_internasional")), _
            dtlistpemer3.Rows(0)("total_mahasiswa_internasional").ToString(), "0")
        dtlistpemer3.Clear()

        ' Query untuk total dosen internasional
        qry = "SELECT COUNT(DISTINCT f.id_dosen_tamu) AS total_dosen_internasional " & _
            "FROM fact_dosen_tamu f " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_negara dn ON f.id_negara = dn.id_negara " & _
            "WHERE dw.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID'"
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer4(qry, "getTotalDosenInternasional")
        tutuppemer()
        Dim totalDosenInternasional As String = If(dtlistpemer4.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer4.Rows(0)("total_dosen_internasional")), _
            dtlistpemer4.Rows(0)("total_dosen_internasional").ToString(), "0")
        dtlistpemer4.Clear()

        dashboardData.AddRange(New Object() {
            New With {
                .Total = totalMahasiswa,
                .Title = "Total Mahasiswa",
                .BgClass = "bg-aqua",
                .Icon = "fa-users",
                .Width = "3"
            },
            New With {
                .Total = totalMahasiswaInternasional,
                .Title = "Jumlah Mahasiswa Internasional",
                .BgClass = "bg-light-blue",
                .Icon = "fa-globe",
                .Width = "3"
            },
            New With {
                .Total = totalDosen,
                .Title = "Total Dosen",
                .BgClass = "bg-green",
                .Icon = "fa-user",
                .Width = "3"
            },
            New With {
                .Total = totalDosenInternasional,
                .Title = "Jumlah Dosen Internasional",
                .BgClass = "bg-olive",
                .Icon = "fa-user",
                .Width = "3"
            }
        })
        
        rptDashboard.DataSource = dashboardData
        rptDashboard.DataBind()
        
        ' Load Faculty Staff data for summary
        LoadFacultyStaffData()
        LoadFacultyStaffMaleData()
        LoadFacultyStaffFemaleData()
        LoadFacultyStaffPhDData()
    End Sub

    Function LoadClusteringData() As String
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        
        Try
            ' === AMBIL DATA CLUSTERING GENDER PER FAKULTAS ===
            ' 1. Ambil Overall Metrics
            qry = "SELECT * FROM t_clustering_gender_metrics WHERE tahun = " & selectedYear
            isidatapemer(qry, "clusterGenderMetrics")
            
            If dtlistpemer.Rows.Count = 0 Then
                ' Jika tidak ada data clustering untuk tahun ini
                tutuppemer()
                dtlistpemer.Clear()
                clusterSilhouetteScore = "0"
                clusterOptimalK = "0"
                clusterCalinskiIndex = "0"
                clusterWCSS = "0"
                clusterStatsHtml = "<div class='alert alert-warning'><strong>Belum ada data clustering untuk tahun " & selectedYear & ".</strong><br/>Silakan proses clustering terlebih dahulu di menu Master Data.</div>"
                Return "[]"
            End If
            
            clusterOptimalK = dtlistpemer.Rows(0)("optimal_K").ToString()
            clusterSilhouetteScore = String.Format("{0:F3}", dtlistpemer.Rows(0)("silhouette_score"))
            clusterCalinskiIndex = String.Format("{0:F3}", dtlistpemer.Rows(0)("calinski_harabasz_index"))
            clusterWCSS = String.Format("{0:F3}", dtlistpemer.Rows(0)("wcss"))
            tutuppemer()
            dtlistpemer.Clear()
            
            ' 2. Ambil Cluster Statistics
            qry = "SELECT * FROM t_clustering_gender_stats WHERE tahun = " & selectedYear & " ORDER BY cluster_id"
            isidatapemer2(qry, "clusterGenderStats")
            Dim dtClusterStats As DataTable = Nothing
            If dtlistpemer2 IsNot Nothing AndAlso dtlistpemer2.Rows.Count > 0 Then
                dtClusterStats = dtlistpemer2.Copy()
            Else
                dtClusterStats = New DataTable()
            End If
            tutuppemer()
            dtlistpemer2.Clear()
            
            ' 3. Ambil Centroids
            qry = "SELECT * FROM t_clustering_gender_centroids WHERE tahun = " & selectedYear & " ORDER BY centroid_id"
            isidatapemer3(qry, "clusterGenderCentroids")
            Dim dtCentroids As DataTable = Nothing
            If dtlistpemer3 IsNot Nothing AndAlso dtlistpemer3.Rows.Count > 0 Then
                dtCentroids = dtlistpemer3.Copy()
            Else
                dtCentroids = New DataTable()
            End If
            tutuppemer()
            dtlistpemer3.Clear()
            
            ' 4. Ambil Data Hasil Clustering untuk Chart
            qry = "SELECT * FROM t_clustering_gender_hasil WHERE tahun = " & selectedYear & " ORDER BY cluster_id, kd_fakultas"
            isidatapemer4(qry, "clusterGenderHasil")
            Dim dtChartData As DataTable = Nothing
            If dtlistpemer4 IsNot Nothing AndAlso dtlistpemer4.Rows.Count > 0 Then
                dtChartData = dtlistpemer4.Copy()
            Else
                dtChartData = New DataTable()
            End If
            tutuppemer()
            dtlistpemer4.Clear()
            
            ' Check if we have data
            If dtChartData.Rows.Count = 0 Then
                clusterStatsHtml = "<div class='alert alert-info'><strong>Tidak ada data fakultas untuk tahun " & selectedYear & ".</strong></div>"
                Return "[]"
            End If
            
            ' Warna untuk visualisasi
            Dim chartColors As String() = {
                "rgba(255, 99, 132, 0.6)",
                "rgba(54, 162, 235, 0.6)",
                "rgba(255, 206, 86, 0.6)",
                "rgba(75, 192, 192, 0.6)",
                "rgba(153, 102, 255, 0.6)",
                "rgba(255, 159, 64, 0.6)"
            }
            Dim chartBorderColors As String() = {
                "rgba(255, 99, 132, 1)",
                "rgba(54, 162, 235, 1)",
                "rgba(255, 206, 86, 1)",
                "rgba(75, 192, 192, 1)",
                "rgba(153, 102, 255, 1)",
                "rgba(255, 159, 64, 1)"
            }
            
            ' === GENERATE CHART DATA JSON ===
            Dim chartData As New System.Text.StringBuilder()
            chartData.Append("[")
            
            ' === GENERATE HTML STATS ===
            Dim clusterStats As New System.Text.StringBuilder()
            
            ' Group chart data by cluster_id
            Dim clusterGroups = dtChartData.AsEnumerable() _
                .GroupBy(Function(r) CInt(r("cluster_id"))) _
                .OrderBy(Function(g) g.Key)
            
            Dim clusterIdx As Integer = 0
            For Each clusterGroup In clusterGroups
                If clusterIdx > 0 Then chartData.Append(",")
                
                Dim clusterId As Integer = clusterGroup.Key
                Dim colorIndex As Integer = clusterIdx
                
                ' Get cluster statistics from stats table
                Dim statRow As DataRow = Nothing
                For Each row As DataRow In dtClusterStats.Rows
                    If CInt(row("cluster_id")) = clusterId Then
                        statRow = row
                        Exit For
                    End If
                Next
                
                ' Build chart dataset
                chartData.Append("{")
                If statRow IsNot Nothing Then
                    chartData.AppendFormat("""label"": ""Cluster {0} ({1} fakultas)"", ", _
                        clusterId, statRow("jumlah_anggota"))
                Else
                    chartData.AppendFormat("""label"": ""Cluster {0} ({1} fakultas)"", ", clusterId, clusterGroup.Count())
                End If
                chartData.Append("""data"": [")
                
                Dim pointIdx As Integer = 0
                For Each dataRow In clusterGroup
                    If pointIdx > 0 Then chartData.Append(",")
                    
                    ' Handle null values safely
                    Dim xVal As Double = 0
                    Dim yVal As Double = 0
                    Dim rasioGender As Double = 0
                    Dim jmlMhs As Integer = 0
                    Dim jmlProdi As Integer = 0
                    Dim jmlL As Integer = 0
                    Dim jmlP As Integer = 0
                    
                    If Not IsDBNull(dataRow("x")) Then
                        xVal = CDbl(dataRow("x"))
                    End If
                    
                    If Not IsDBNull(dataRow("y")) Then
                        yVal = CDbl(dataRow("y"))
                    End If
                    
                    If Not IsDBNull(dataRow("rasio_gender")) Then
                        rasioGender = CDbl(dataRow("rasio_gender"))
                    End If
                    
                    If Not IsDBNull(dataRow("jumlah_mahasiswa")) Then
                        jmlMhs = CInt(dataRow("jumlah_mahasiswa"))
                    End If
                    
                    If Not IsDBNull(dataRow("jumlah_prodi")) Then
                        jmlProdi = CInt(dataRow("jumlah_prodi"))
                    End If
                    
                    If Not IsDBNull(dataRow("jumlah_laki")) Then
                        jmlL = CInt(dataRow("jumlah_laki"))
                    End If
                    
                    If Not IsDBNull(dataRow("jumlah_perempuan")) Then
                        jmlP = CInt(dataRow("jumlah_perempuan"))
                    End If
                    
                    Dim fakultasName As String = If(IsDBNull(dataRow("nm_fakultas")), "", dataRow("nm_fakultas").ToString())
                    
                    chartData.Append("{")
                    chartData.AppendFormat("""x"": {0}, ""y"": {1}, ""fakultas"": ""{2}"", ""jmlMhs"": {3}, ""jmlProdi"": {4}, ""jmlL"": {5}, ""jmlP"": {6}, ""rasio"": {7}", _
                        xVal.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        yVal.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        fakultasName.Replace("""", "\""").Replace("\", "\\").Replace(vbCrLf, " ").Replace(vbCr, " ").Replace(vbLf, " "), _
                        jmlMhs, _
                        jmlProdi, _
                        jmlL, _
                        jmlP, _
                        rasioGender.ToString("F2", System.Globalization.CultureInfo.InvariantCulture))
                    chartData.Append("}")
                    
                    pointIdx += 1
                Next
                
                chartData.Append("],")
                chartData.AppendFormat("""backgroundColor"": ""{0}"", ", chartColors(colorIndex Mod chartColors.Length))
                chartData.AppendFormat("""borderColor"": ""{0}"", ", chartBorderColors(colorIndex Mod chartBorderColors.Length))
                chartData.Append("""borderWidth"": 1")
                chartData.Append("}")
                
                ' === HTML STATS menggunakan data dari tabel stats ===
                If statRow IsNot Nothing Then
                    clusterStats.Append("<div style='margin-bottom: 10px; border-left: 4px solid " & chartBorderColors(colorIndex Mod chartBorderColors.Length) & "; background-color: #f8f9fa; padding: 8px 12px; border-radius: 4px;'>")
                    clusterStats.AppendFormat("<div style='color: {0}; font-size: 13px; font-weight: 700; margin-bottom: 6px;'>Cluster {1} <span style='font-size: 11px; font-weight: 400; color: #666;'>({2} fakultas)</span></div>", _
                        chartBorderColors(colorIndex Mod chartBorderColors.Length), clusterId, statRow("jumlah_anggota"))
                    clusterStats.Append("<div style='font-size: 10px; line-height: 1.6; color: #555;'>")
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Avg Mhs:</span><strong>{0:N0}</strong></div>", _
                        CDbl(statRow("avg_mahasiswa")))
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Range:</span><strong>{0:N0} - {1:N0}</strong></div>", _
                        CInt(statRow("min_mahasiswa")), CInt(statRow("max_mahasiswa")))
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Avg Rasio L/P:</span><strong>{0:F2}</strong></div>", _
                        CDbl(statRow("avg_rasio_gender")))
                    
                    Dim fakultasList As String = If(IsDBNull(statRow("fakultas_list")), "", statRow("fakultas_list").ToString())
                    If Not String.IsNullOrEmpty(fakultasList) Then
                        fakultasList = Server.HtmlEncode(fakultasList)
                        clusterStats.AppendFormat("<div style='margin-top: 6px; padding-top: 6px; border-top: 1px solid #dee2e6; font-size: 9px; color: #666;'>{0}</div>", fakultasList)
                    End If
                    clusterStats.Append("</div></div>")
                End If
                
                clusterIdx += 1
            Next
            
            chartData.Append("]")
            
            ' Simpan HTML stats
            clusterStatsHtml = clusterStats.ToString()
            
            ' === GENERATE CENTROIDS JSON ===
            Dim centroidsData As New System.Text.StringBuilder()
            centroidsData.Append("[")
            
            If dtCentroids IsNot Nothing Then
                For i As Integer = 0 To dtCentroids.Rows.Count - 1
                    If i > 0 Then centroidsData.Append(",")
                    Dim centRow As DataRow = dtCentroids.Rows(i)
                    
                    ' Ambil nilai centroid_x dan centroid_y
                    Dim centX As Double = If(IsDBNull(centRow("centroid_x")), 0.0, CDbl(centRow("centroid_x")))
                    Dim centY As Double = If(IsDBNull(centRow("centroid_y")), 0.0, CDbl(centRow("centroid_y")))
                    
                    centroidsData.Append("{")
                    centroidsData.AppendFormat("""x"": {0}, ""y"": {1}, ""cluster"": {2}", _
                        centX.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        centY.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        centRow("centroid_id"))
                    centroidsData.Append("}")
                Next
            End If
            
            centroidsData.Append("]")
            
            ' === GABUNGKAN CLUSTER DATA DENGAN CENTROIDS ===
            Dim combinedData As String = chartData.ToString()
            If combinedData <> "[]" AndAlso centroidsData.ToString() <> "[]" Then
                ' Remove last bracket dari cluster data
                combinedData = combinedData.Substring(0, combinedData.Length - 1)
                ' Tambahkan centroids dataset dengan format JSON yang benar
                combinedData &= ",{""label"": ""Centroids"", ""data"": " & centroidsData.ToString() & ", "
                combinedData &= """backgroundColor"": ""rgba(0,0,0,0.8)"", ""borderColor"": ""rgba(255,255,255,1)"", "
                combinedData &= """borderWidth"": 2, ""pointRadius"": 8, ""pointStyle"": ""circle""}]"
            End If
            
            Return combinedData
            
        Catch ex As Exception
            ' Handle error gracefully
            clusterSilhouetteScore = "0"
            clusterOptimalK = "0"
            clusterCalinskiIndex = "0"
            clusterWCSS = "0"
            clusterStatsHtml = "<div class='alert alert-danger'><strong>Error:</strong> " & ex.Message & "</div>"
            Return "[]"
        End Try
    End Function

    Function LoadClusteringDosenMhs() As String
        Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        
        Try
            ' === AMBIL DATA CLUSTERING DOSEN-MAHASISWA PER FAKULTAS ===
            ' 1. Ambil Overall Metrics
            qry = "SELECT * FROM t_clustering_dosen_mhs_metrics WHERE tahun = " & selectedYear
            isidatapemer(qry, "clusterDosenMhsMetrics")
            
            If dtlistpemer.Rows.Count = 0 Then
                ' Jika tidak ada data clustering untuk tahun ini
                tutuppemer()
                dtlistpemer.Clear()
                clusterDosenMhsSilhouetteScore = "0"
                clusterDosenMhsOptimalK = "0"
                clusterDosenMhsCalinskiIndex = "0"
                clusterDosenMhsWCSS = "0"
                clusterDosenMhsStatsHtml = "<div class='alert alert-warning'><strong>Belum ada data clustering Dosen-Mahasiswa untuk tahun " & selectedYear & ".</strong><br/>Silakan proses clustering terlebih dahulu di menu Master Data.</div>"
                Return "[]"
            End If
            
            clusterDosenMhsOptimalK = dtlistpemer.Rows(0)("optimal_K").ToString()
            clusterDosenMhsSilhouetteScore = String.Format("{0:F3}", dtlistpemer.Rows(0)("silhouette_score"))
            clusterDosenMhsCalinskiIndex = String.Format("{0:F3}", dtlistpemer.Rows(0)("calinski_harabasz_index"))
            clusterDosenMhsWCSS = String.Format("{0:F3}", dtlistpemer.Rows(0)("wcss"))
            tutuppemer()
            dtlistpemer.Clear()
            
            ' 2. Ambil Cluster Statistics
            qry = "SELECT * FROM t_clustering_dosen_mhs_stats WHERE tahun = " & selectedYear & " ORDER BY cluster_id"
            isidatapemer2(qry, "clusterDosenMhsStats")
            Dim dtClusterStats As DataTable = Nothing
            If dtlistpemer2 IsNot Nothing AndAlso dtlistpemer2.Rows.Count > 0 Then
                dtClusterStats = dtlistpemer2.Copy()
            Else
                dtClusterStats = New DataTable()
            End If
            tutuppemer()
            dtlistpemer2.Clear()
            
            ' 3. Ambil Centroids
            qry = "SELECT * FROM t_clustering_dosen_mhs_centroids WHERE tahun = " & selectedYear & " ORDER BY centroid_id"
            isidatapemer3(qry, "clusterDosenMhsCentroids")
            Dim dtCentroids As DataTable = Nothing
            If dtlistpemer3 IsNot Nothing AndAlso dtlistpemer3.Rows.Count > 0 Then
                dtCentroids = dtlistpemer3.Copy()
            Else
                dtCentroids = New DataTable()
            End If
            tutuppemer()
            dtlistpemer3.Clear()
            
            ' 4. Ambil Data Hasil Clustering
            qry = "SELECT * FROM t_clustering_dosen_mhs_hasil WHERE tahun = " & selectedYear & " ORDER BY cluster_id, kd_fakultas"
            isidatapemer4(qry, "clusterDosenMhsHasil")
            Dim dtChartData As DataTable = Nothing
            If dtlistpemer4 IsNot Nothing AndAlso dtlistpemer4.Rows.Count > 0 Then
                dtChartData = dtlistpemer4.Copy()
            Else
                dtChartData = New DataTable()
            End If
            tutuppemer()
            dtlistpemer4.Clear()
            
            ' Check if we have data
            If dtChartData.Rows.Count = 0 Then
                clusterDosenMhsStatsHtml = "<div class='alert alert-info'><strong>Tidak ada data fakultas untuk tahun " & selectedYear & ".</strong></div>"
                Return "[]"
            End If
        
            ' Warna untuk visualisasi
            Dim chartColors As String() = {
                "rgba(255, 99, 132, 0.6)",
                "rgba(54, 162, 235, 0.6)",
                "rgba(255, 206, 86, 0.6)",
                "rgba(75, 192, 192, 0.6)",
                "rgba(153, 102, 255, 0.6)",
                "rgba(255, 159, 64, 0.6)"
            }
            Dim chartBorderColors As String() = {
                "rgba(255, 99, 132, 1)",
                "rgba(54, 162, 235, 1)",
                "rgba(255, 206, 86, 1)",
                "rgba(75, 192, 192, 1)",
                "rgba(153, 102, 255, 1)",
                "rgba(255, 159, 64, 1)"
            }
            
            ' === GENERATE CHART DATA JSON ===
            Dim chartData As New System.Text.StringBuilder()
            chartData.Append("[")
            
            ' === GENERATE HTML STATS ===
            Dim clusterStats As New System.Text.StringBuilder()
            
            ' Group chart data by cluster_id
            Dim clusterGroups = dtChartData.AsEnumerable() _
                .GroupBy(Function(r) CInt(r("cluster_id"))) _
                .OrderBy(Function(g) g.Key)
            
            Dim clusterIdx As Integer = 0
            For Each clusterGroup In clusterGroups
                If clusterIdx > 0 Then chartData.Append(",")
                
                Dim clusterId As Integer = clusterGroup.Key
                Dim colorIndex As Integer = clusterIdx
                
                ' Get cluster statistics from stats table
                Dim statRow As DataRow = Nothing
                For Each row As DataRow In dtClusterStats.Rows
                    If CInt(row("cluster_id")) = clusterId Then
                        statRow = row
                        Exit For
                    End If
                Next
                
                ' Build chart dataset
                chartData.Append("{")
                If statRow IsNot Nothing Then
                    chartData.AppendFormat("""label"": ""Cluster {0} ({1} fakultas)"", ", _
                        clusterId, statRow("jumlah_anggota"))
                Else
                    chartData.AppendFormat("""label"": ""Cluster {0} ({1} fakultas)"", ", clusterId, clusterGroup.Count())
                End If
                chartData.Append("""data"": [")
                
                Dim pointIdx As Integer = 0
                For Each dataRow In clusterGroup
                    If pointIdx > 0 Then chartData.Append(",")
                    
                    ' Handle null values safely
                    Dim xVal As Double = 0
                    Dim yVal As Double = 0
                    Dim rasioDosenMhs As Double = 0
                    Dim jmlDosen As Integer = 0
                    Dim jmlMhs As Integer = 0
                    
                    If Not IsDBNull(dataRow("x")) Then
                        xVal = CDbl(dataRow("x"))
                    End If
                    
                    If Not IsDBNull(dataRow("y")) Then
                        yVal = CDbl(dataRow("y"))
                    End If
                    
                    If Not IsDBNull(dataRow("rasio_dosen_mhs")) Then
                        rasioDosenMhs = CDbl(dataRow("rasio_dosen_mhs"))
                    End If
                    
                    If Not IsDBNull(dataRow("total_dosen")) Then
                        jmlDosen = CInt(dataRow("total_dosen"))
                    End If
                    
                    If Not IsDBNull(dataRow("total_mahasiswa")) Then
                        jmlMhs = CInt(dataRow("total_mahasiswa"))
                    End If
                    
                    Dim fakultasName As String = If(IsDBNull(dataRow("nm_fakultas")), "", dataRow("nm_fakultas").ToString())
                    
                    chartData.Append("{")
                    chartData.AppendFormat("""x"": {0}, ""y"": {1}, ""fakultas"": ""{2}"", ""jmlDosen"": {3}, ""jmlMhs"": {4}, ""rasio"": {5}", _
                        xVal.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        yVal.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        fakultasName.Replace("""", "\""").Replace("\", "\\").Replace(vbCrLf, " ").Replace(vbCr, " ").Replace(vbLf, " "), _
                        jmlDosen, _
                        jmlMhs, _
                        rasioDosenMhs.ToString("F4", System.Globalization.CultureInfo.InvariantCulture))
                    chartData.Append("}")
                    
                    pointIdx += 1
                Next
                
                chartData.Append("],")
                chartData.AppendFormat("""backgroundColor"": ""{0}"", ", chartColors(colorIndex Mod chartColors.Length))
                chartData.AppendFormat("""borderColor"": ""{0}"", ", chartBorderColors(colorIndex Mod chartBorderColors.Length))
                chartData.Append("""borderWidth"": 1")
                chartData.Append("}")
                
                ' === HTML STATS menggunakan data dari tabel stats ===
                If statRow IsNot Nothing Then
                    clusterStats.Append("<div style='margin-bottom: 10px; border-left: 4px solid " & chartBorderColors(colorIndex Mod chartBorderColors.Length) & "; background-color: #f8f9fa; padding: 8px 12px; border-radius: 4px;'>")
                    clusterStats.AppendFormat("<div style='color: {0}; font-size: 13px; font-weight: 700; margin-bottom: 6px;'>Cluster {1} <span style='font-size: 11px; font-weight: 400; color: #666;'>({2} fakultas)</span></div>", _
                        chartBorderColors(colorIndex Mod chartBorderColors.Length), clusterId, statRow("jumlah_anggota"))
                    clusterStats.Append("<div style='font-size: 10px; line-height: 1.6; color: #555;'>")
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Avg Mhs:</span><strong>{0:N0}</strong></div>", _
                        CDbl(statRow("avg_mahasiswa")))
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Range:</span><strong>{0:N0} - {1:N0}</strong></div>", _
                        CInt(statRow("min_mahasiswa")), CInt(statRow("max_mahasiswa")))
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Avg Dosen:</span><strong>{0:N0}</strong></div>", _
                        CDbl(statRow("avg_dosen")))
                    clusterStats.AppendFormat("<div style='display: flex; justify-content: space-between;'><span>Avg Rasio D/M:</span><strong>{0:F4}</strong></div>", _
                        CDbl(statRow("avg_rasio_dosen_mhs")))
                    
                    Dim fakultasList As String = If(IsDBNull(statRow("fakultas_list")), "", statRow("fakultas_list").ToString())
                    If Not String.IsNullOrEmpty(fakultasList) Then
                        fakultasList = Server.HtmlEncode(fakultasList)
                        clusterStats.AppendFormat("<div style='margin-top: 6px; padding-top: 6px; border-top: 1px solid #dee2e6; font-size: 9px; color: #666;'>{0}</div>", fakultasList)
                    End If
                    clusterStats.Append("</div></div>")
                End If
                
                clusterIdx += 1
            Next
            
            chartData.Append("]")
            
            ' Simpan HTML stats
            clusterDosenMhsStatsHtml = clusterStats.ToString()
            
            ' === GENERATE CENTROIDS JSON ===
            Dim centroidsData As New System.Text.StringBuilder()
            centroidsData.Append("[")
            
            If dtCentroids IsNot Nothing Then
                For i As Integer = 0 To dtCentroids.Rows.Count - 1
                    If i > 0 Then centroidsData.Append(",")
                    Dim centRow As DataRow = dtCentroids.Rows(i)
                    
                    ' Ambil nilai centroid_x dan centroid_y
                    Dim centX As Double = If(IsDBNull(centRow("centroid_x")), 0.0, CDbl(centRow("centroid_x")))
                    Dim centY As Double = If(IsDBNull(centRow("centroid_y")), 0.0, CDbl(centRow("centroid_y")))
                    
                    centroidsData.Append("{")
                    centroidsData.AppendFormat("""x"": {0}, ""y"": {1}, ""cluster"": {2}", _
                        centX.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        centY.ToString("F4", System.Globalization.CultureInfo.InvariantCulture), _
                        centRow("centroid_id"))
                    centroidsData.Append("}")
                Next
            End If
            
            centroidsData.Append("]")
            
            ' === GABUNGKAN CLUSTER DATA DENGAN CENTROIDS ===
            Dim combinedData As String = chartData.ToString()
            If combinedData <> "[]" AndAlso centroidsData.ToString() <> "[]" Then
                ' Remove last bracket dari cluster data
                combinedData = combinedData.Substring(0, combinedData.Length - 1)
                ' Tambahkan centroids dataset dengan format JSON yang benar
                combinedData &= ",{""label"": ""Centroids"", ""data"": " & centroidsData.ToString() & ", "
                combinedData &= """backgroundColor"": ""rgba(0,0,0,0.8)"", ""borderColor"": ""rgba(255,255,255,1)"", "
                combinedData &= """borderWidth"": 2, ""pointRadius"": 8, ""pointStyle"": ""circle""}]"
            End If
            
            Return combinedData
            
        Catch ex As Exception
            ' Handle error gracefully
            clusterDosenMhsSilhouetteScore = "0"
            clusterDosenMhsOptimalK = "0"
            clusterDosenMhsCalinskiIndex = "0"
            clusterDosenMhsWCSS = "0"
            clusterDosenMhsStatsHtml = "<div class='alert alert-danger'><strong>Error:</strong> " & ex.Message & "</div>"
            Return "[]"
        End Try
    End Function

    Sub LoadAndConfigureCharts()
        Try
            Dim selectedFakultas As String = ddlFakultas.SelectedValue
            Dim selectedYear As String = If(ddlTahun.SelectedValue, DateTime.Now.Year.ToString())
        
        ' Query untuk target dan realisasi per indikator
        If selectedFakultas = "ALL" Then
            ' Untuk ALL fakultas, ambil target dan hitung realisasi
            qry = "SELECT " & _
                "mi.nama_indikator, " & _
                "COALESCE(SUM(CAST(pt.target_kuantitatif AS FLOAT)), 0) AS TARGET, " & _
                "CASE " & _
                "    WHEN mi.nama_indikator LIKE '%Mahasiswa%' THEN ( " & _
                "        SELECT COUNT(DISTINCT nim) FROM fact_mahasiswa fm " & _
                "        JOIN dim_waktu dw2 ON fm.id_waktu = dw2.id_waktu " & _
                "        WHERE dw2.tahun = " & selectedYear & " " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Dosen%' AND mi.nama_indikator NOT LIKE '%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT nik) FROM fact_dosen fd " & _
                "        JOIN dim_waktu dw2 ON fd.id_waktu = dw2.id_waktu " & _
                "        WHERE dw2.tahun = " & selectedYear & " " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Dosen%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT id_dosen_tamu) FROM fact_dosen_tamu fdt " & _
                "        JOIN dim_waktu dw2 ON fdt.id_waktu = dw2.id_waktu " & _
                "        JOIN dim_negara dn ON fdt.id_negara = dn.id_negara " & _
                "        WHERE dw2.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID' " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Mahasiswa%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT id_peserta) FROM fact_exchange_inbound fei " & _
                "        JOIN dim_waktu dw2 ON fei.id_waktu = dw2.id_waktu " & _
                "        JOIN dim_negara dn ON fei.id_negara = dn.id_negara " & _
                "        WHERE dw2.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID' " & _
                "    ) " & _
                "    ELSE 0 " & _
                "END AS REALISASI " & _
                "FROM t_master_indikator mi " & _
                "LEFT JOIN t_pemeringkatan_target pt ON mi.id_indikator = pt.id_indikator "
            If Session("currentIdPemeringkatan") IsNot Nothing Then
                qry &= "AND pt.id_pemeringkatan = " & Session("currentIdPemeringkatan") & " "
            End If
            qry &= "LEFT JOIN t_master_tahun_akademik ta ON pt.thn_akdm = ta.thn_akdm " & _
                "LEFT JOIN dim_waktu dw ON ta.thn_akdm = dw.id_waktu " & _
                "WHERE dw.tahun = " & selectedYear & " " & _
                "GROUP BY mi.nama_indikator " & _
                "ORDER BY TARGET DESC"
        Else
            ' Untuk fakultas spesifik, ambil target dan hitung realisasi per fakultas
            qry = "SELECT " & _
                "mi.nama_indikator, " & _
                "COALESCE(SUM(CAST(ptf.target_kuantitatif AS FLOAT)), 0) AS TARGET, " & _
                "CASE " & _
                "    WHEN mi.nama_indikator LIKE '%Mahasiswa%' THEN ( " & _
                "        SELECT COUNT(DISTINCT nim) FROM fact_mahasiswa fm " & _
                "        JOIN dim_prodi dp2 ON fm.kd_prodi = dp2.kd_prodi " & _
                "        JOIN dim_waktu dw2 ON fm.id_waktu = dw2.id_waktu " & _
                "        WHERE dp2.kd_fakultas = '" & selectedFakultas & "' AND dw2.tahun = " & selectedYear & " " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Dosen%' AND mi.nama_indikator NOT LIKE '%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT nik) FROM fact_dosen fd " & _
                "        JOIN dim_prodi dp2 ON fd.kd_prodi = dp2.kd_prodi " & _
                "        JOIN dim_waktu dw2 ON fd.id_waktu = dw2.id_waktu " & _
                "        WHERE dp2.kd_fakultas = '" & selectedFakultas & "' AND dw2.tahun = " & selectedYear & " " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Dosen%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT id_dosen_tamu) FROM fact_dosen_tamu fdt " & _
                "        JOIN dim_prodi dp2 ON fdt.kd_prodi = dp2.kd_prodi " & _
                "        JOIN dim_waktu dw2 ON fdt.id_waktu = dw2.id_waktu " & _
                "        JOIN dim_negara dn ON fdt.id_negara = dn.id_negara " & _
                "        WHERE dp2.kd_fakultas = '" & selectedFakultas & "' AND dw2.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID' " & _
                "    ) " & _
                "    WHEN mi.nama_indikator LIKE '%Mahasiswa%Internasional%' THEN ( " & _
                "        SELECT COUNT(DISTINCT id_peserta) FROM fact_exchange_inbound fei " & _
                "        JOIN dim_waktu dw2 ON fei.id_waktu = dw2.id_waktu " & _
                "        JOIN dim_negara dn ON fei.id_negara = dn.id_negara " & _
                "        WHERE dw2.tahun = " & selectedYear & " AND dn.kd_negara <> 'ID' " & _
                "    ) " & _
                "    ELSE 0 " & _
                "END AS REALISASI " & _
                "FROM t_master_indikator mi " & _
                "LEFT JOIN t_pemeringkatan_target pt ON mi.id_indikator = pt.id_indikator "
            If Session("currentIdPemeringkatan") IsNot Nothing Then
                qry &= "AND pt.id_pemeringkatan = " & Session("currentIdPemeringkatan") & " "
            End If
            qry &= "LEFT JOIN t_master_tahun_akademik ta ON pt.thn_akdm = ta.thn_akdm " & _
                "LEFT JOIN dim_waktu dw ON ta.thn_akdm = dw.id_waktu " & _
                "LEFT JOIN t_pemeringkatan_target_fakultas ptf ON pt.id_target = ptf.id_target " & _
                "WHERE dw.tahun = " & selectedYear & " " & _
                "AND ptf.kd_fakultas = '" & selectedFakultas & "' " & _
                "GROUP BY mi.nama_indikator " & _
                "ORDER BY TARGET DESC"
        End If

        isidatapemer(qry, "getTargetPerIndikator")
        tutuppemer()

        Dim resultTargetPerIndikator = ProcessChartData(dtlistpemer, "multi")
        Dim labelsTargetPerIndikator = resultTargetPerIndikator(0)
        Dim valuesTargetPerIndikator = resultTargetPerIndikator(1)
        dtlistpemer.Clear()

        qry = "SELECT " & _
            "ds.nm_status, " & _
            "COALESCE(laki.total_laki,0) AS [LAKI-LAKI], " & _
            "COALESCE(perempuan.total_perempuan,0) AS [PEREMPUAN] " & _
            "FROM dim_status_dosen ds " & _
            "LEFT JOIN ( " & _
            "    SELECT f.kd_status, COUNT(DISTINCT f.nik) AS total_laki " & _
            "    FROM fact_dosen f " & _
            "    JOIN dim_dosen dd ON f.nik = dd.nik " & _
            "    JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "    JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "    JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "      AND dd.jenis_kelamin = 'L' "
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= "    GROUP BY f.kd_status " & _
            ") laki ON ds.kd_status = laki.kd_status " & _
            "LEFT JOIN ( " & _
            "    SELECT f.kd_status, COUNT(DISTINCT f.nik) AS total_perempuan " & _
            "    FROM fact_dosen f " & _
            "    JOIN dim_dosen dd ON f.nik = dd.nik " & _
            "    JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "    JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "    JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "      AND dd.jenis_kelamin = 'P' "
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= "    GROUP BY f.kd_status " & _
            ") perempuan ON ds.kd_status = perempuan.kd_status " & _
            "WHERE laki.total_laki IS NOT NULL " & _
            "   OR perempuan.total_perempuan IS NOT NULL"

        isidatapemer(qry, "getchartDosenJenisKelamin")
        tutuppemer()

        Dim resultDosenJenisKelamin = ProcessChartData(dtlistpemer, "multi")
        Dim labelsDosenJenisKelamin = resultDosenJenisKelamin(0)
        Dim valuesDosenJenisKelamin = resultDosenJenisKelamin(1)
        dtlistpemer.Clear()

        qry = "SELECT ds.nm_status, COUNT(DISTINCT f.nik) AS total " & _
            "FROM fact_dosen f " & _
            "JOIN dim_status_dosen ds ON f.kd_status = ds.kd_status " & _
            "JOIN dim_prodi dp ON f.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "WHERE dw.tahun = " & selectedYear & " "
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= " GROUP BY ds.nm_status"
        
        isidatapemer2(qry, "getDosenTetapTidakTetap")
        tutuppemer()
        
        Dim resultDosenTetapTidakTetap = ProcessChartData(dtlistpemer2, "simple")
        Dim labelsDosenTetapTidakTetap = resultDosenTetapTidakTetap(0)
        Dim valuesDosenTetapTidakTetap = resultDosenTetapTidakTetap(1)
        dtlistpemer2.Clear()

        ' New query for dosen union

        qry = "SELECT 'DOSEN DOKTOR' AS jenis, " & _
            "COUNT(DISTINCT f.nik) AS total " & _
            "FROM fact_dosen f " & _
            "JOIN dim_pendidikan dp ON f.kd_pendidikan = dp.kd_pendidikan " & _
            "JOIN dim_prodi dpr ON f.kd_prodi = dpr.kd_prodi " & _
            "JOIN dim_fakultas df ON dpr.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "WHERE dw.tahun = " & selectedYear & " AND dp.kd_pendidikan = 'P7'"
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= " UNION ALL " & _
            "SELECT 'DOSEN INTERNASIONAL' AS jenis, " & _
            "COUNT(DISTINCT f.id_dosen_tamu) AS total " & _
            "FROM fact_dosen_tamu f " & _
            "JOIN dim_prodi dpr ON f.kd_prodi = dpr.kd_prodi " & _
            "JOIN dim_fakultas df ON dpr.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON f.id_waktu = dw.id_waktu " & _
            "JOIN dim_negara dn ON f.id_negara = dn.id_negara " & _
            "WHERE dw.tahun = " & selectedYear & " AND dn.kd_negara != 'ID'"
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If

        isidatapemer3(qry, "getDosenUnion")
        tutuppemer()

        Dim resultDosenUnion = ProcessChartData(dtlistpemer3, "simple")
        Dim labelsDosenUnion = resultDosenUnion(0)
        Dim valuesDosenUnion = resultDosenUnion(1)
        dtlistpemer3.Clear()
        
        ' New query for mahasiswa by jenjang
        qry = "SELECT " & _
            "CASE " & _
            "    WHEN SUBSTRING(fm.nim, 3, 1) = '5' THEN 'SARJANA' " & _
            "    WHEN SUBSTRING(fm.nim, 3, 1) IN ('6','7','8') THEN 'PASCA SARJANA' " & _
            "    ELSE 'Lainnya' " & _
            "END AS jenjang, " & _
            "COUNT(DISTINCT fm.nim) AS jumlah_mahasiswa " & _
            "FROM fact_mahasiswa fm " & _
            "JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON dw.id_waktu = fm.id_waktu " & _
            "WHERE dw.tahun = " & selectedYear & " "
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= " GROUP BY " & _
            "CASE " & _
            "    WHEN SUBSTRING(fm.nim, 3, 1) = '5' THEN 'SARJANA' " & _
            "    WHEN SUBSTRING(fm.nim, 3, 1) IN ('6','7','8') THEN 'PASCA SARJANA' " & _
            "    ELSE 'Lainnya' " & _
            "END "

        isidatapemer4(qry, "getMahasiswaJenjang")
        tutuppemer()

        Dim resultMahasiswaJenjang = ProcessChartData(dtlistpemer4, "simple")
        Dim labelsMahasiswaJenjang = resultMahasiswaJenjang(0)
        Dim valuesMahasiswaJenjang = resultMahasiswaJenjang(1)
        dtlistpemer4.Clear()

        ' New query for fakultas data with mahasiswa and dosen counts
        If selectedFakultas <> "ALL" Then
            ' Jika per fakultas, ambil per jurusan (prodi)
            qry = "SELECT " & _
            "dp.nm_prodi, " & _
            "m.jumlah_mahasiswa AS MAHASISWA, " & _
            "d.jumlah_dosen AS DOSEN " & _
            "FROM dim_prodi dp " & _
            "LEFT JOIN ( " & _
            "    SELECT kd_prodi, COUNT(DISTINCT fm.nim) AS jumlah_mahasiswa " & _
            "    FROM fact_mahasiswa fm " & _
            "    JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY kd_prodi " & _
            ") m ON dp.kd_prodi = m.kd_prodi " & _
            "LEFT JOIN ( " & _
            "    SELECT kd_prodi, COUNT(DISTINCT fd.nik) AS jumlah_dosen " & _
            "    FROM fact_dosen fd " & _
            "    JOIN dim_waktu dw ON fd.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY kd_prodi " & _
            ") d ON dp.kd_prodi = d.kd_prodi " & _
            "WHERE dp.kd_fakultas = '" & selectedFakultas & "' " & _
            "GROUP BY dp.nm_prodi, m.jumlah_mahasiswa, d.jumlah_dosen " & _
            "ORDER BY dp.nm_prodi"
        Else
            ' Jika semua fakultas, ambil per fakultas
            qry = "SELECT " & _
            "df.nm_fakultas, " & _
            "m.jumlah_mahasiswa AS MAHASISWA, " & _
            "d.jumlah_dosen AS DOSEN " & _
            "FROM dim_fakultas df " & _
            "LEFT JOIN dim_prodi dp ON df.kd_fakultas = dp.kd_fakultas " & _
            "LEFT JOIN ( " & _
            "    SELECT dp.kd_fakultas, COUNT(DISTINCT fm.nim) AS jumlah_mahasiswa " & _
            "    FROM fact_mahasiswa fm " & _
            "    JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi " & _
            "    JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY dp.kd_fakultas " & _
            ") m ON df.kd_fakultas = m.kd_fakultas " & _
            "LEFT JOIN ( " & _
            "    SELECT dp.kd_fakultas, COUNT(DISTINCT fd.nik) AS jumlah_dosen " & _
            "    FROM fact_dosen fd " & _
            "    JOIN dim_prodi dp ON fd.kd_prodi = dp.kd_prodi " & _
            "    JOIN dim_waktu dw ON fd.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY dp.kd_fakultas " & _
            ") d ON df.kd_fakultas = d.kd_fakultas " & _
            "GROUP BY df.nm_fakultas, m.jumlah_mahasiswa, d.jumlah_dosen " & _
            "ORDER BY df.nm_fakultas"
        End If


        isidatapemer5(qry, "getFakultasData")
        tutuppemer()

        Dim resultFakultas = ProcessChartData(dtlistpemer5, "multi")
        Dim labelsFakultas = resultFakultas(0)
        Dim valuesFakultas = resultFakultas(1)
        dtlistpemer5.Clear()

        ' Query untuk mahasiswa berdasarkan jenis kelamin
        qry = "SELECT " & _
            "CASE " & _
            "    WHEN dm.jenis_kelamin = 'L' THEN 'LAKI-LAKI' " & _
            "    WHEN dm.jenis_kelamin = 'P' THEN 'PEREMPUAN' " & _
            "END AS kategori_kelamin, " & _
            "COUNT(DISTINCT dm.nim) AS total_mahasiswa " & _
            "FROM dim_mahasiswa dm " & _
            "JOIN fact_mahasiswa fm ON dm.nim = fm.nim " & _
            "JOIN dim_prodi dp ON fm.kd_prodi = dp.kd_prodi " & _
            "JOIN dim_fakultas df ON dp.kd_fakultas = df.kd_fakultas " & _
            "JOIN dim_waktu dw ON fm.id_waktu = dw.id_waktu " & _
            "WHERE dw.tahun = " & selectedYear & " "
        If selectedFakultas <> "ALL" Then
            qry &= " AND df.kd_fakultas = '" & selectedFakultas & "'"
        End If
        qry &= " GROUP BY dm.jenis_kelamin " & _
            "ORDER BY dm.jenis_kelamin"

        isidatapemer6(qry, "getMahasiswaJenisKelamin")
        tutuppemer()

        Dim resultMahasiswaJenisKelamin = ProcessChartData(dtlistpemer6, "simple")
        Dim labelsMahasiswaJenisKelamin = resultMahasiswaJenisKelamin(0)
        Dim valuesMahasiswaJenisKelamin = resultMahasiswaJenisKelamin(1)
        dtlistpemer6.Clear()

        qry = "SELECT n.nm_negara AS Negara, " & _
            "COALESCE(inb.Jumlah_Inbound, 0) AS INBOUND, " & _
            "COALESCE(outb.Jumlah_Outbound, 0) AS OUTBOUND " & _
            "FROM dim_negara n " & _
            "LEFT JOIN ( " & _
            "    SELECT id_negara, COUNT(id_peserta) AS Jumlah_Inbound " & _
            "    FROM fact_exchange_inbound fe " & _
            "    JOIN dim_waktu dw ON fe.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY id_negara " & _
            ") inb ON n.id_negara = inb.id_negara " & _
            "LEFT JOIN ( " & _
            "    SELECT id_negara, COUNT(id_peserta) AS Jumlah_Outbound " & _
            "    FROM fact_exchange_outbound fo " & _
            "    JOIN dim_waktu dw ON fo.id_waktu = dw.id_waktu " & _
            "    WHERE dw.tahun = " & selectedYear & " " & _
            "    GROUP BY id_negara " & _
            ") outb ON n.id_negara = outb.id_negara " & _
            "WHERE COALESCE(inb.Jumlah_Inbound, 0) > 0 OR COALESCE(outb.Jumlah_Outbound, 0) > 0 " & _
            "ORDER BY (COALESCE(inb.Jumlah_Inbound, 0) + COALESCE(outb.Jumlah_Outbound, 0)) DESC"

        isidatapemer7(qry, "getExchangeByCountry")
        tutuppemer()

        Dim resultExchangeByCountry = ProcessChartData(dtlistpemer7, "multi")
        Dim labelsExchangeByCountry = resultExchangeByCountry(0)
        Dim valuesExchangeByCountry = resultExchangeByCountry(1)
        dtlistpemer7.Clear()

        ' Load clustering data only when ALL fakultas is selected
        Dim clusteringDataJson As String = ""
        Dim clusteringDosenMhsDataJson As String = ""
        If selectedFakultas = "ALL" Then
            clusteringDataJson = LoadClusteringData()
            clusteringDosenMhsDataJson = LoadClusteringDosenMhs()
        End If

        ' Definisi chart lengkap dalam satu tempat (add new chart to existing list)
        Dim charts As New List(Of Object) From {
            New With {
                .ChartId = "chartTargetPerIndikator",
                .ChartTitle = "Target dan Realisasi per Indikator",
                .ChartType = "bar",
                .Width = "12",
                .Height = "250",
                .labels = labelsTargetPerIndikator,
                .data = valuesTargetPerIndikator,
                .isMulti = True,
                .showLegend = True,
                .indexAxis = "y"
            },
            New With {
                .ChartId = "chartDosenJenisKelamin", 
                .ChartTitle = "Jumlah Dosen Tetap dan Tidak Tetap per Jenis Kelamin", 
                .ChartType = "bar", 
                .Width = "4",
                .Height = "250",
                .labels = labelsDosenJenisKelamin, 
                .data = valuesDosenJenisKelamin, 
                .isMulti = True, 
                .showLegend = True
            },
            New With {
                .ChartId = "chartDosenTetapTidakTetap", 
                .ChartTitle = "Jumlah Dosen Tetap dan Tidak Tetap", 
                .ChartType = "pie", 
                .Width = "4",
                .Height = "250",
                .labels = labelsDosenTetapTidakTetap, 
                .data = valuesDosenTetapTidakTetap, 
                .isMulti = False, 
                .showLegend = True
            },
            New With {
                .ChartId = "chartDosenDoktorInternasional",
                .ChartTitle = "Jumlah Dosen Doktor dan Dosen Internasional",
                .ChartType = "bar",
                .Width = "4",
                .Height = "250",
                .labels = labelsDosenUnion,
                .data = valuesDosenUnion,
                .isMulti = False,
                .showLegend = False
            },
            New With {
                .ChartId = "chartMahasiswaJenjang",
                .ChartTitle = "Jumlah Mahasiswa per Jenjang",
                .ChartType = "pie",
                .Width = "3",
                .Height = "350",
                .labels = labelsMahasiswaJenjang,
                .data = valuesMahasiswaJenjang,
                .isMulti = False,
                .showLegend = True
            },
            New With {
                .ChartId = "chartFakultasData",
                .ChartTitle = If(selectedFakultas <> "ALL", "Jumlah Mahasiswa dan Dosen per Prodi", "Jumlah Mahasiswa dan Dosen per Fakultas"),
                .ChartType = "bar",
                .Width = "9",
                .Height = "350",
                .labels = labelsFakultas,
                .data = valuesFakultas,
                .isMulti = True,
                .showLegend = True,
                .indexAxis = "y"
            },
            New With {
                .ChartId = "chartMahasiswaJenisKelamin",
                .ChartTitle = "Jumlah Mahasiswa per Jenis Kelamin",
                .ChartType = "pie",
                .Width = "3",
                .Height = "250",
                .labels = labelsMahasiswaJenisKelamin,
                .data = valuesMahasiswaJenisKelamin,
                .isMulti = False,
                .showLegend = True
            },
            New With {
                .ChartId = "chartExchangeByCountry",
                .ChartTitle = "Jumlah Mahasiswa Inbound dan Outbound per Negara",
                .ChartType = "bar",
                .Width = "9",
                .Height = "250",
                .labels = labelsExchangeByCountry,
                .data = valuesExchangeByCountry,
                .isMulti = True,
                .showLegend = True,
                .indexAxis = "y"
            }
        }
        
        ' Add clustering charts only when ALL fakultas is selected
        If selectedFakultas = "ALL" Then
            ' Chart 1: Clustering Fakultas
            charts.Add(New With {
                .ChartId = "chartClusteringFakultas",
                .ChartTitle = "Clustering Fakultas (Jumlah Mahasiswa vs Rasio L/P)",
                .ChartType = "scatter",
                .Width = "6",
                .Height = "450",
                .labels = "",
                .data = clusteringDataJson,
                .isMulti = False,
                .showLegend = True,
                .isScatter = True
            })
            
            ' Chart 2: Clustering Dosen-Mahasiswa
            charts.Add(New With {
                .ChartId = "chartClusteringDosenMhs",
                .ChartTitle = "Clustering Fakultas (Jumlah Mahasiswa vs Rasio Dosen/Mahasiswa)",
                .ChartType = "scatter",
                .Width = "6",
                .Height = "450",
                .labels = "",
                .data = clusteringDosenMhsDataJson,
                .isMulti = False,
                .showLegend = True,
                .isScatter = True
            })
        End If
        
        ' Bind untuk repeater (hanya data yang diperlukan untuk layout)
        Dim chartLayoutData = charts.Select(Function(c) New With {
            .ChartId = c.ChartId,
            .ChartTitle = c.ChartTitle,
            .ChartType = c.ChartType,
            .Width = c.Width,
            .Height = c.Height
        }).ToList()
        
        rptCharts.DataSource = chartLayoutData
        rptCharts.DataBind()
        
        ' Generate JSON configuration untuk Chart.js
        Dim sb As New System.Text.StringBuilder()
        sb.Append("[")
        
        For i As Integer = 0 To charts.Count - 1
            If i > 0 Then sb.Append(",")
            sb.Append(BuildChartConfig(charts(i)))
        Next
        
        sb.Append("]")
        chartConfigJson = sb.ToString()
        
        Catch ex As Exception
            ' Log error and ensure valid JSON
            chartConfigJson = "[]"
            Response.Write("<!-- Chart Error: " & ex.Message & " -->")
        End Try
    End Sub

    Function BuildChartConfig(chart As Object) As String
        Dim config As New System.Text.StringBuilder()
        Dim chartType As String = chart.ChartType
        Dim isScatter As Boolean = False
        Dim isCombo As Boolean = False
        
        Try
            isScatter = chart.isScatter
        Catch
        End Try
        
        Try
            isCombo = chart.isCombo
        Catch
        End Try
        
        config.Append("{")
        config.Append("""id"": """ & chart.ChartId & """,")
        config.Append("""type"": """ & chartType & """,")
        config.Append("""data"": {")
        
        If isScatter Then
            config.Append("""datasets"": " & chart.data)
        Else
            config.Append("""labels"": " & StringToArray(chart.labels) & ",")
            
            If chart.isMulti Then
                config.Append("""datasets"": " & BuildMultiDatasets(chart.data, chart.labels, chartType, isCombo))
            Else
                config.Append("""datasets"": [" & BuildSingleDataset(chart.data, chartType) & "]")
            End If
        End If
        
        config.Append("},")
        config.Append("""options"": {")
        config.Append("""responsive"": true, ")
        config.Append("""maintainAspectRatio"": false, ")
        config.Append("""plugins"": {")
        config.Append("""legend"": {""display"": " & chart.showLegend.ToString().ToLower() & "}, ")
        
        If isScatter Then
            config.Append("""datalabels"": {""display"": false}")
        Else
            config.Append("""datalabels"": {")
            config.Append("""display"": true, ")
            config.Append("""color"": ""white"", ")
            If chartType = "bar" Then
                config.Append("""anchor"": ""end"", ")
                config.Append("""align"": ""start"", ")
            Else
                config.Append("""anchor"": ""center"", ")
                config.Append("""align"": ""center"", ")
            End If
            config.Append("""font"": {""weight"": ""bold"", ""size"": 12}")
            config.Append("}")
        End If
        
        config.Append("}")
        
        Dim indexAxisValue As String = ""
        Try
            indexAxisValue = chart.indexAxis
        Catch
        End Try
        
        If Not String.IsNullOrEmpty(indexAxisValue) Then
            config.Append(",""indexAxis"": """ & indexAxisValue & """")
        End If
        
        If isScatter Then
            config.Append(",""scales"": {")
            config.Append("""x"": {")
            config.Append("""title"": {""display"": true, ""text"": ""Jumlah Mahasiswa""}, ")
            config.Append("""min"": 0, ")
            config.Append("""ticks"": {}")
            config.Append("}, ")
            config.Append("""y"": {")
            
            If chart.ChartId = "chartClusteringDosenMhs" Then
                config.Append("""title"": {""display"": true, ""text"": ""Rasio Dosen/Mahasiswa""}, ")
            Else
                config.Append("""title"": {""display"": true, ""text"": ""Rasio Gender (L/P)""}, ")
            End If
            
            config.Append("""min"": 0, ")
            config.Append("}")
            config.Append("}")
        ElseIf chartType = "bar" Or chartType = "line" Then
            config.Append(",""scales"": {""y"": {""beginAtZero"": true}}")
        End If
        
        config.Append("}}")
        
        Return config.ToString()
    End Function

    Function BuildSingleDataset(dataString As String, chartType As String) As String
        Dim data As String = StringToArray(dataString)
        Dim dataCount As Integer = dataString.Split(","c).Length
        Dim colors As String = GenerateColors(dataCount)
        
        Dim dataset As String = """data"": " & data & ", ""backgroundColor"": " & colors
        
        ' Add border for better visibility of small segments
        If chartType = "pie" Or chartType = "doughnut" Then
            dataset &= ", ""borderColor"": ""#ffffff"", ""borderWidth"": 2"
        ElseIf chartType = "line" Then
            dataset &= ", ""borderColor"": """ & GetColorFromPalette(0) & """, ""tension"": 0.4"
        End If
        
        Return "{" & dataset & "}"
    End Function

    Function BuildMultiDatasets(dataString As String, labelsString As String, chartType As String, Optional isCombo As Boolean = False) As String
        Dim dataGroups() As String = dataString.Split("|"c)
        Dim datasets As New List(Of String)()
        
        For i As Integer = 0 To dataGroups.Length - 1
            Dim parts() As String = dataGroups(i).Split(":"c)
            If parts.Length = 2 Then
                Dim seriesName As String = parts(0).Trim()
                Dim seriesData As String = StringToArray(parts(1))
                Dim color As String = GetColorFromPalette(i)
                
                Dim dataset As String = ""
                
                ' Untuk combo chart: pertama bar, kedua line
                If isCombo Then
                    If i = 0 Then
                        ' TARGET sebagai bar
                        dataset = """type"": ""bar"", ""label"": """ & seriesName & """, ""data"": " & seriesData & ", ""backgroundColor"": ""rgba(52, 152, 219, 0.7)"", ""borderColor"": ""rgba(52, 152, 219, 1)"", ""borderWidth"": 2"
                    Else
                        ' REALISASI sebagai line
                        dataset = """type"": ""line"", ""label"": """ & seriesName & """, ""data"": " & seriesData & ", ""backgroundColor"": ""rgba(46, 204, 113, 0.2)"", ""borderColor"": ""rgba(46, 204, 113, 1)"", ""borderWidth"": 3, ""tension"": 0.4, ""fill"": false, ""pointRadius"": 5, ""pointHoverRadius"": 7"
                    End If
                Else
                    ' Chart biasa
                    dataset = """label"": """ & seriesName & """, ""data"": " & seriesData & ", ""backgroundColor"": """ & color & """, ""borderColor"": """ & color & """"
                    
                    If chartType = "line" Then
                        dataset &= ", ""tension"": 0.4, ""fill"": false"
                    End If
                End If
                
                datasets.Add("{" & dataset & "}")
            End If
        Next
        
        Return "[" & String.Join(",", datasets.ToArray()) & "]"
    End Function

    Function StringToArray(str As String) As String
        If String.IsNullOrEmpty(str) Then Return "[]"
        
        Dim items() As String = str.Split(","c)
        Dim result As New List(Of String)()
        
        For Each item As String In items
            Dim cleanItem As String = item.Trim()
            result.Add(If(IsNumeric(cleanItem), cleanItem, """" & cleanItem & """"))
        Next
        
        Return "[" & String.Join(",", result.ToArray()) & "]"
    End Function

    Function GenerateColors(count As Integer) As String
        Dim colors As New List(Of String)()
        For i As Integer = 0 To count - 1
            colors.Add("""" & GetColorFromPalette(i) & """")
        Next
        Return "[" & String.Join(",", colors.ToArray()) & "]"
    End Function

    Function GetColorFromPalette(index As Integer) As String
        Dim colors As String() = {
            "#3498db", "#2ecc71", "#9b59b6", "#34495e", "#16a085",
            "#27ae60", "#8e44ad", "#2c3e50", "#f39c12", "#d35400",
            "#c0392b", "#7f8c8d", "#1abc9c", "#e74c3c", "#95a5a6",
            "#e67e22", "#f1c40f", "#ecf0f1", "#bdc3c7", "#17a2b8"
        }
        Return colors(index Mod colors.Length)
    End Function

    Function ProcessChartData(dt As DataTable, chartType As String, Optional labelColumn As String = "", Optional seriesColumn As String = "", Optional valueColumn As String = "") As String()
        If dt.Rows.Count = 0 Then Return {"", ""}
        
        Select Case chartType
            Case "simple"
                Dim labels = String.Join(",", dt.AsEnumerable().Select(Function(r) r(0).ToString()).ToArray())
                Dim data = String.Join(",", dt.AsEnumerable().Select(Function(r) r(1).ToString()).ToArray())
                Return {labels, data}
                
            Case "multi"
                If dt.Columns.Count >= 3 Then
                    Return ProcessPivotTableData(dt)
                Else
                    If String.IsNullOrEmpty(labelColumn) OrElse String.IsNullOrEmpty(seriesColumn) OrElse String.IsNullOrEmpty(valueColumn) Then
                        If dt.Columns.Count >= 3 Then
                            labelColumn = dt.Columns(0).ColumnName
                            seriesColumn = dt.Columns(1).ColumnName
                            valueColumn = dt.Columns(2).ColumnName
                        End If
                    End If
                    Return ProcessMultiSeriesData(dt, labelColumn, seriesColumn, valueColumn)
                End If
            
            Case Else
                Return {"", ""}
        End Select
    End Function

    Function ProcessPivotTableData(dt As DataTable) As String()
        If dt.Rows.Count = 0 Then Return {"", ""}
        
        Dim labels As New List(Of String)()
        For Each row As DataRow In dt.Rows
            labels.Add(row(0).ToString())
        Next
        
        Dim dataGroups As New List(Of String)()
        For i As Integer = 1 To dt.Columns.Count - 1
            Dim seriesName = dt.Columns(i).ColumnName
            Dim values As New List(Of String)()
            
            For Each row As DataRow In dt.Rows
                Dim value = If(IsDBNull(row(i)), "0", row(i).ToString())
                values.Add(value)
            Next
            
            dataGroups.Add(seriesName & ":" & String.Join(",", values))
        Next
        
        Dim labelsStr = String.Join(",", labels.ToArray())
        Dim dataStr = String.Join("|", dataGroups.ToArray())
        
        Return {labelsStr, dataStr}
    End Function

    Function ProcessMultiSeriesData(dt As DataTable, labelCol As String, seriesCol As String, valueCol As String) As String()
        If dt.Rows.Count = 0 Then Return {"", ""}
        
        Dim labelSet As New HashSet(Of String)()
        Dim seriesSet As New HashSet(Of String)()
        Dim dataLookup As New Dictionary(Of String, Integer)()
        
        For Each row As DataRow In dt.Rows
            Dim label = row(labelCol).ToString()
            Dim series = row(seriesCol).ToString()
            Dim value As Integer = If(IsNumeric(row(valueCol)), Convert.ToInt32(row(valueCol)), 0)
            
            labelSet.Add(label)
            seriesSet.Add(series)
            dataLookup(series & "|" & label) = value
        Next
        
        Dim labels = String.Join(",", labelSet.ToArray())
        
        Dim dataGroups As New List(Of String)()
        For Each series As String In seriesSet
            Dim values As New List(Of String)()
            For Each label As String In labelSet
                Dim key = series & "|" & label
                values.Add(If(dataLookup.ContainsKey(key), dataLookup(key), 0).ToString())
            Next
            dataGroups.Add(series & ":" & String.Join(",", values))
        Next
        
        Return {labels, String.Join("|", dataGroups)}
    End Function

    Sub btnExportExcel1_Click()
        ' Load data terlebih dahulu
        LoadFacultyStaffData()
        LoadFacultyStaffMaleData()
        LoadFacultyStaffFemaleData()
        LoadFacultyStaffPhDData()
        
        ' Buat workbook dan worksheet
        Using workbook As New XLWorkbook()
            Dim ws = workbook.Worksheets.Add("Sheet1")
            Dim row As Integer = 1

            ' === FACULTY STAFF SECTION ===
            ws.Cell(row, 1).Value = "Faculty Staff"
            ws.Cell(row, 2).Value = "Full Time"
            ws.Cell(row, 3).Value = "Part Time"
            ws.Cell(row, 4).Value = "HC"
            ws.Cell(row, 5).Value = "FTE"
            
            ' Style header Faculty Staff
            Dim headerRange1 = ws.Range(row, 1, row, 5)
            headerRange1.Style.Font.Bold = True
            headerRange1.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange1.Style.Fill.BackgroundColor = XLColor.LightBlue
            
            row += 1
            ws.Cell(row, 1).Value = "Faculty Staff"
            ws.Cell(row, 2).Value = facultyStaffFullTime
            ws.Cell(row, 3).Value = facultyStaffPartTime
            ws.Cell(row, 4).Value = facultyStaffHC
            ws.Cell(row, 5).Value = facultyStaffFTE
            row += 1
            ws.Cell(row, 1).Value = "Faculty Staff Male"
            ws.Cell(row, 2).Value = facultyStaffMaleFullTime
            ws.Cell(row, 3).Value = facultyStaffMalePartTime
            ws.Cell(row, 4).Value = facultyStaffMaleHC
            ws.Cell(row, 5).Value = facultyStaffMaleFTE
            row += 1
            ws.Cell(row, 1).Value = "Faculty Staff Female"
            ws.Cell(row, 2).Value = facultyStaffFemaleFullTime
            ws.Cell(row, 3).Value = facultyStaffFemalePartTime
            ws.Cell(row, 4).Value = facultyStaffFemaleHC
            ws.Cell(row, 5).Value = facultyStaffFemaleFTE
            row += 1
            ws.Cell(row, 1).Value = "Faculty Staff Other"
            ws.Cell(row, 2).Value = "0"
            ws.Cell(row, 3).Value = "0"
            ws.Cell(row, 4).Value = "0"
            ws.Cell(row, 5).Value = "0"
            row += 1
            ws.Cell(row, 1).Value = "International Faculty"
            row += 1
            ws.Cell(row, 1).Value = "Faculty Staff with PhD"
            ws.Cell(row, 2).Value = facultyStaffPhDFullTime
            ws.Cell(row, 3).Value = facultyStaffPhDPartTime
            ws.Cell(row, 4).Value = facultyStaffPhDHC
            ws.Cell(row, 5).Value = facultyStaffPhDFTE
            
            ' === STUDENTS - UNDERGRADUATE SECTION ===
            row += 1
            ws.Cell(row, 1).Value = "Students - Undergraduate"
            ws.Cell(row, 2).Value = "Full Time"
            ws.Cell(row, 3).Value = "Part Time"
            ws.Cell(row, 4).Value = "HC"
            ws.Cell(row, 5).Value = "FTE"
            
            ' Style header Undergraduate
            Dim headerRange2 = ws.Range(row, 1, row, 5)
            headerRange2.Style.Font.Bold = True
            headerRange2.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange2.Style.Fill.BackgroundColor = XLColor.LightBlue
            
            row += 1
            ws.Cell(row, 1).Value = "Undergraduate Students"
            row += 1
            ws.Cell(row, 1).Value = "Undergraduate International Students"
            row += 1
            ws.Cell(row, 1).Value = "Undergraduate Exchange Students - Inbound"
            row += 1
            ws.Cell(row, 1).Value = "Undergraduate Exchange Students - Outbound"
            
            ' === STUDENTS - GRADUATE/POSTGRADUATE SECTION ===
            row += 1
            ws.Cell(row, 1).Value = "Students - Graduate/Postgraduate"
            ws.Cell(row, 2).Value = "Full Time"
            ws.Cell(row, 3).Value = "Part Time"
            ws.Cell(row, 4).Value = "HC"
            ws.Cell(row, 5).Value = "FTE"
            
            ' Style header Graduate
            Dim headerRange3 = ws.Range(row, 1, row, 5)
            headerRange3.Style.Font.Bold = True
            headerRange3.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange3.Style.Fill.BackgroundColor = XLColor.LightBlue
            
            row += 1
            ws.Cell(row, 1).Value = "Graduate/Postgraduate Students"
            row += 1
            ws.Cell(row, 1).Value = "Graduate/Postgraduate International Students"
            row += 1
            ws.Cell(row, 1).Value = "Graduate/Postgraduate Inbound Exchange Students"
            row += 1
            ws.Cell(row, 1).Value = "Graduate/Postgraduate Outbound Exchange Students"
            
            ' === STUDENTS - OVERALL SECTION ===
            row += 1
            ws.Cell(row, 1).Value = "Students - Overall"
            ws.Cell(row, 2).Value = "Full Time"
            ws.Cell(row, 3).Value = "Part Time"
            ws.Cell(row, 4).Value = "HC"
            ws.Cell(row, 5).Value = "FTE"
            
            ' Style header Overall
            Dim headerRange4 = ws.Range(row, 1, row, 5)
            headerRange4.Style.Font.Bold = True
            headerRange4.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange4.Style.Fill.BackgroundColor = XLColor.LightBlue
            
            row += 1
            ws.Cell(row, 1).Value = "Students - Overall"
            row += 1
            ws.Cell(row, 1).Value = "International Students - Overall"
            row += 1
            ws.Cell(row, 1).Value = "Students - Distance"
            row += 1
            ws.Cell(row, 1).Value = "International Students - Distance"
            row += 1
            ws.Cell(row, 1).Value = "Exchange Students - Inbound"
            row += 1
            ws.Cell(row, 1).Value = "Exchange Students - Outbound"
            
            ' === STUDENTS DEMOGRAPHICS SECTION ===
            row += 1
            ws.Cell(row, 1).Value = "Students Demographics"
            ws.Cell(row, 2).Value = "Full Time"
            ws.Cell(row, 3).Value = "Part Time"
            ws.Cell(row, 4).Value = "HC"
            ws.Cell(row, 5).Value = "FTE"
            
            ' Style header Demographics
            Dim headerRange5 = ws.Range(row, 1, row, 5)
            headerRange5.Style.Font.Bold = True
            headerRange5.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange5.Style.Fill.BackgroundColor = XLColor.LightBlue
            
            row += 1
            ws.Cell(row, 1).Value = "Students Male"
            row += 1
            ws.Cell(row, 1).Value = "Students Female"
            row += 1
            ws.Cell(row, 1).Value = "Students Other"
            row += 1
            ws.Cell(row, 1).Value = "Count of Places of Origin"
            ws.Range(row, 2, row, 5).Merge()

            ' Tambahkan border untuk semua sel yang digunakan
            Dim usedRange = ws.RangeUsed()
            usedRange.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            usedRange.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            ' Autofit semua kolom
            ws.Columns().AdjustToContents()

            ' === EXPORT FILE ===
            Dim fileName As String = "DashboardData_" & DateTime.Now.ToString("yyyyMMdd_HHmmss") & ".xlsx"

            Using memoryStream As New MemoryStream()
                workbook.SaveAs(memoryStream)
                memoryStream.Position = 0

                Response.Clear()
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                Response.AddHeader("Content-Disposition", "attachment; filename=" & fileName)
                Response.Cache.SetCacheability(HttpCacheability.NoCache)

                Response.BinaryWrite(memoryStream.ToArray())
                Response.End()
            End Using
        End Using
    End Sub
</script>

<style>
    .table-header {
        background-color: #367fa9 !important;
        font-weight: bold !important;
        color: white !important;
        text-align: center !important;
    }

    tr.table-header th {
        text-align: center !important;
    }

    .customPager a {
        color: #000000;
        background-color: #FFFFFF;
        text-decoration: none;
        padding: 6px 10px;
        display: inline-block;
        border-radius: 3px;
        transition: background-color 0.3s;
    }

    .customPager a:hover {
        background-color: #367fa9;
        color: #FFFFFF;
    }

    .customPager span {
        color: #FFFFFF;
        padding: 6px 10px;
        background-color: #367fa9;
        border-radius: 3px;
        font-weight: bold;
    }
</style>

<section class="content-header">
    <h1>DASHBOARD PEMERINGKATAN - <asp:Label ID="lblTitle" runat="server" Text=""></asp:Label></h1>

    <div style="margin: 10px 0;">
        <label for="ddlTahun" style="margin-right: 10px;"><i class="fa fa-calendar"></i> Tahun:</label>
        <asp:DropDownList ID="ddlTahun" runat="server" AutoPostBack="true" 
            OnSelectedIndexChanged="ddlTahun_SelectedIndexChanged"
            CssClass="form-control" style="display: inline-block; width: 200px;">
        </asp:DropDownList>

        <label for="ddlFakultas" style="margin-left: 20px; margin-right: 10px;"><i class="fa fa-university"></i> Fakultas:</label>
        <asp:DropDownList ID="ddlFakultas" runat="server" AutoPostBack="true"
            OnSelectedIndexChanged="ddlFakultas_SelectedIndexChanged"
            CssClass="form-control" style="display: inline-block; width: 250px;">
        </asp:DropDownList>

        <button type="button" class="btn btn-info" style="margin-left: 10px; background-color: #3c8dbc; border-color: #3c8dbc; display: none;" 
            data-toggle="modal" data-target="#modalSummary">
            <i class="fa fa-list"></i> Ringkasan
        </button>
    </div>
    
    <ol class="breadcrumb">
        <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
        <li class="active">Dashboard</li>
    </ol>
</section>

<section class="content">
    <div class="row">
        <asp:Repeater ID="rptDashboardKPI" runat="server">
            <ItemTemplate>
                <div class="col-md-<%# Eval("Width") %> col-sm-6 col-xs-12">
                    <div class="info-box">
                        <span class="info-box-icon <%# Eval("BgClass") %>">
                            <i class="fa <%# Eval("Icon") %>"></i>
                        </span>
                        <div class="info-box-content">
                            <span class="info-box-text" style="font-size:11px"><%# Eval("Title") %></span>
                            <span class="info-box-number"><%# Eval("Total") %></span>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
    <div class="row">
        <asp:Repeater ID="rptDashboard" runat="server">
            <ItemTemplate>
                <div class="col-lg-<%# Eval("Width") %> col-xs-6">
                    <div class="small-box <%# Eval("BgClass") %>">
                        <div class="inner">
                            <h3><%# Eval("Total") %></h3>
                            <p><%# Eval("Title") %></p>
                        </div>
                        <div class="icon">
                            <i class="fa <%# Eval("Icon") %>"></i>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
    
    <div class="row">
        <asp:Repeater ID="rptCharts" runat="server">
            <ItemTemplate>
                <div class="col-md-<%# Eval("Width") %>">
                    <div class="box box-primary">
                        <div class="box-header with-border">
                            <h3 class="box-title" style="font-size:14px"><%# Eval("ChartTitle") %></h3>
                            <div class="box-tools pull-right">
                                <button type="button" class="btn btn-box-tool" data-widget="collapse">
                                    <i class="fa fa-minus"></i>
                                </button>
                            </div>
                        </div>
                        <div class="box-body">
                            <%# If(CStr(Eval("ChartId")) = "chartClusteringFakultas", _
                                "<div class='alert alert-info' style='margin: 0 0 15px 0; padding: 10px; font-size: 11px;'>" & _
                                "<strong><i class='fa fa-info-circle'></i> Fungsi Clustering Gender:</strong> " & _
                                "Mengelompokkan fakultas berdasarkan <strong>jumlah mahasiswa</strong> dan <strong>rasio laki-laki/perempuan</strong>. " & _
                                "</div>" & _
                                "<div class='row' style='margin-bottom: 10px; margin-left: -5px; margin-right: -5px;'>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-aqua' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterOptimalK & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>K Optimal</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-object-group'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-green' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterSilhouetteScore & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>Silhouette</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-check-circle'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box' style='background-color: #ff851b; color: white; margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterWCSS & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>WCSS</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-area-chart'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-yellow' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterCalinskiIndex & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>Calinski-H</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-line-chart'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "</div>", "") %>
                            
                            <%# If(CStr(Eval("ChartId")) = "chartClusteringDosenMhs", _
                                "<div class='alert alert-info' style='margin: 0 0 15px 0; padding: 10px; font-size: 11px;'>" & _
                                "<strong><i class='fa fa-info-circle'></i> Fungsi Clustering Dosen-Mahasiswa:</strong> " & _
                                "Mengelompokkan fakultas berdasarkan <strong>jumlah mahasiswa</strong> dan <strong>rasio dosen per mahasiswa</strong>. " & _
                                "</div>" & _
                                "<div class='row' style='margin-bottom: 10px; margin-left: -5px; margin-right: -5px;'>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-aqua' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterDosenMhsOptimalK & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>K Optimal</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-object-group'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-green' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterDosenMhsSilhouetteScore & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>Silhouette</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-check-circle'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box' style='background-color: #ff851b; color: white; margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterDosenMhsWCSS & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>WCSS</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-area-chart'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-3 col-xs-6' style='padding-left: 5px; padding-right: 5px;'>" & _
                                "<div class='small-box bg-yellow' style='margin-bottom: 10px;'>" & _
                                "<div class='inner' style='padding: 8px 10px;'>" & _
                                "<h3 style='font-size: 22px; margin: 0;'>" & clusterDosenMhsCalinskiIndex & "</h3>" & _
                                "<p style='font-size: 10px; margin: 3px 0 0 0;'>Calinski-H</p>" & _
                                "</div>" & _
                                "<div class='icon' style='font-size: 35px; top: 8px;'><i class='fa fa-line-chart'></i></div>" & _
                                "</div>" & _
                                "</div>" & _
                                "</div>", "") %>
                            
                            <%# If(CStr(Eval("ChartId")) = "chartClusteringFakultas", _
                                "<div class='row'>" & _
                                "<div class='col-md-8'>" & _
                                "<div style='height: " & Eval("Height") & "px;'>" & _
                                "<canvas id='" & Eval("ChartId") & "'></canvas>" & _
                                "</div>" & _
                                "</div>" & _
                                "<div class='col-md-4'>" & _
                                "<div style='margin-bottom: 8px; padding-bottom: 6px; border-bottom: 2px solid #3c8dbc;'>" & _
                                "<span style='font-size: 13px; font-weight: 600; color: #3c8dbc;'><i class='fa fa-info-circle'></i> Statistik Cluster</span>" & _
                                "</div>" & _
                                "<div style='max-height: " & Eval("Height") & "px; overflow-y: auto;'>" & clusterStatsHtml & "</div>" & _
                                "</div>" & _
                                "</div>", _
                                If(CStr(Eval("ChartId")) = "chartClusteringDosenMhs", _
                                    "<div class='row'>" & _
                                    "<div class='col-md-8'>" & _
                                    "<div style='height: " & Eval("Height") & "px;'>" & _
                                    "<canvas id='" & Eval("ChartId") & "'></canvas>" & _
                                    "</div>" & _
                                    "</div>" & _
                                    "<div class='col-md-4'>" & _
                                    "<div style='margin-bottom: 8px; padding-bottom: 6px; border-bottom: 2px solid #3c8dbc;'>" & _
                                    "<span style='font-size: 13px; font-weight: 600; color: #3c8dbc;'><i class='fa fa-info-circle'></i> Statistik Cluster</span>" & _
                                    "</div>" & _
                                    "<div style='max-height: " & Eval("Height") & "px; overflow-y: auto;'>" & clusterDosenMhsStatsHtml & "</div>" & _
                                    "</div>" & _
                                    "</div>", _
                                    "<div style='height: " & Eval("Height") & "px;'>" & _
                                    "<canvas id='" & Eval("ChartId") & "'></canvas>" & _
                                    "</div>")) %>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>


</section>

<!-- Modal Summary -->
<div class="modal fade" id="modalSummary" tabindex="-1" role="dialog" aria-labelledby="modalSummaryLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
                <h4 class="modal-title" id="modalSummaryLabel">Ringkasan</h4>
            </div>
            <div class="modal-body">
                <div style="text-align: right; margin-bottom: 15px;">
                    <asp:Button ID="btnExportExcel1" runat="server" CssClass="btn btn-success" OnClick="btnExportExcel1_Click" Text="Export to Excel" />
                </div>
                <!-- Content for the summary modal -->
                <table class="table table-bordered table-striped">
                    <thead class="table-header">
                        <tr>
                            <td>Faculty Staff</td>
                            <td>Full Time</td>
                            <td>Part Time</td>
                            <td>HC</td>
                            <td>FTE</td>
                        </tr>
                    </thead>
                    <tbody class="text-center">
                        <tr>
                            <td class="text-left">Faculty Staff</td>
                            <td><%= facultyStaffFullTime %></td>
                            <td><%= facultyStaffPartTime %></td>
                            <td><%= facultyStaffHC %></td>
                            <td><%= facultyStaffFTE %></td>
                        </tr>
                        <tr>
                            <td class="text-left">Faculty Staff Male</td>
                            <td><%= facultyStaffMaleFullTime %></td>
                            <td><%= facultyStaffMalePartTime %></td>
                            <td><%= facultyStaffMaleHC %></td>
                            <td><%= facultyStaffMaleFTE %></td>
                        </tr>
                        <tr>
                            <td class="text-left">Faculty Staff Female</td>
                            <td><%= facultyStaffFemaleFullTime %></td>
                            <td><%= facultyStaffFemalePartTime %></td>
                            <td><%= facultyStaffFemaleHC %></td>
                            <td><%= facultyStaffFemaleFTE %></td>
                        </tr>
                        <tr>
                            <td class="text-left">Faculty Staff Other</td>
                            <td>0</td>
                            <td>0</td>
                            <td>0</td>
                            <td>0</td>
                        </tr>
                        <tr>
                            <td class="text-left">International Faculty</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Faculty Staff with PhD</td>
                            <td><%= facultyStaffPhDFullTime %></td>
                            <td><%= facultyStaffPhDPartTime %></td>
                            <td><%= facultyStaffPhDHC %></td>
                            <td><%= facultyStaffPhDFTE %></td>
                        </tr>
                        <tr class="table-header">
                            <th>Students - Undergraduate</th>
                            <th>Full Time</th>
                            <th>Part Time</th>
                            <th>HC</th>
                            <th>FTE</th>
                        </tr>
                        <tr>
                            <td class="text-left">Undergraduate Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Undergraduate International Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Undergraduate Exchange Students - Inbound</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Undergraduate Exchange Students - Outbound</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr class="table-header">
                            <th>Students - Graduate/Postgraduate</th>
                            <th>Full Time</th>
                            <th>Part Time</th>
                            <th>HC</th>
                            <th>FTE</th>
                        </tr>
                        <tr>
                            <td class="text-left">Graduate/Postgraduate Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Graduate/Postgraduate International Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Graduate/Postgraduate Inbound Exchange Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Graduate/Postgraduate Outbound Exchange Students</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr class="table-header">
                            <th>Students - Overall</th>
                            <th>Full Time</th>
                            <th>Part Time</th>
                            <th>HC</th>
                            <th>FTE</th>
                        </tr>
                        <tr>
                            <td class="text-left">Students - Overall</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">International Students - Overall</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Students - Distance</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">International Students - Distance</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Exchange Students - Inbound</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Exchange Students - Outbound</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr class="table-header">
                            <th>Students Demographics</th>
                            <th>Full Time</th>
                            <th>Part Time</th>
                            <th>HC</th>
                            <th>FTE</th>
                        </tr>
                        <tr>
                            <td class="text-left">Students Male</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Students Female</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Students Other</td>
                            <td></td>
                            <td></td>
                            <td></td>
                            <td></td>
                        </tr>
                        <tr>
                            <td class="text-left">Count of Places of Origin</td>
                            <td colspan="4"></td>
                        </tr>
                    </tbody>
                </table>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2"></script>
<script>
    Chart.register(ChartDataLabels);

    document.addEventListener('DOMContentLoaded', function() {
        var chartConfigs = <%= chartConfigJson %>;
        
        if (!chartConfigs || chartConfigs.length === 0) {
            console.error('No chart configurations found');
            return;
        }
        
        chartConfigs.forEach(function(config) {
            var canvas = document.getElementById(config.id);
            if (canvas) {
                if (config.type === 'scatter') {
                    if (!config.options.plugins) config.options.plugins = {};
                    
                    config.options.plugins.datalabels = {
                        display: false
                    };
                    
                    config.options.plugins.tooltip = {
                        callbacks: {
                            label: function(context) {
                                if (context.dataset.label === 'Centroids') {
                                    return 'Centroid';
                                }
                                
                                const point = context.raw;
                                
                                if (config.id === 'chartClusteringDosenMhs') {
                                    return [
                                        'Fakultas: ' + point.fakultas,
                                        'Jumlah Dosen: ' + point.jmlDosen,
                                        'Jumlah Mahasiswa: ' + point.jmlMhs,
                                        'Rasio Dosen/Mhs: ' + (point.rasio ? point.rasio.toFixed(4) : '0')
                                    ];
                                } else {
                                    return [
                                        'Fakultas: ' + point.fakultas,
                                        'Jumlah Mahasiswa: ' + point.jmlMhs,
                                        'Laki-laki: ' + point.jmlL,
                                        'Perempuan: ' + point.jmlP,
                                        'Rasio L/P: ' + (point.rasio ? point.rasio.toFixed(2) : '0.00')
                                    ];
                                }
                            }
                        }
                    };
                }
                
                try {
                    new Chart(canvas, {
                        type: config.type,
                        data: config.data,
                        options: config.options,
                        plugins: [ChartDataLabels]
                    });
                } catch(e) {
                    console.error('Error creating chart ' + config.id + ':', e);
                }
            } else {
                console.error('Canvas not found for chart: ' + config.id);
            }
        });
    });
</script>