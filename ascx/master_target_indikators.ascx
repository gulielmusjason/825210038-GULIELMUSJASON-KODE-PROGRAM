<!-- #INCLUDE file ="/con_ascx2022/conlintar2022.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conhrd_260616a.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conpemeringkatan.ascx" -->
<!-- #INCLUDE file ="/dashboard_pemeringkatan/ascx/cekauthpemeringkatan.ascx" -->

<script runat="server">
    ' Page Load Event
    Sub page_load(o As Object, e As EventArgs)
        cekauthlintar()
        CekAuthPemeringkatan()
        CekAuthPemeringkatanAdmin()
        If Not Page.IsPostBack Then
            pnlLs.Visible = True
            pnlTambah.Visible = False
            LoadDropdowns()
            LoadFilterDropdowns()
            NilaiAwal()
        End If
    End Sub

    ' Load Dropdown Data
    Sub LoadDropdowns()
        ' Load Tahun Akademik
        qry = "SELECT thn_akdm FROM t_master_tahun_akademik ORDER BY thn_akdm DESC"
        isidatapemer(qry, "getTahunAkademik")
        tutuppemer()
        
        ddl_thn_akdm.DataSource = dtlistpemer
        ddl_thn_akdm.DataTextField = "thn_akdm"
        ddl_thn_akdm.DataValueField = "thn_akdm"
        ddl_thn_akdm.DataBind()
        ddl_thn_akdm.Items.Insert(0, New ListItem("-- Pilih Tahun Akademik --", ""))
        dtlistpemer.Clear()

        ' Load Pemeringkatan
        qry = "SELECT id_pemeringkatan, nama_pemeringkatan FROM t_master_pemeringkatan ORDER BY nama_pemeringkatan"
        isidatapemer(qry, "getPemeringkatan")
        tutuppemer()
        
        ddl_pemeringkatan.DataSource = dtlistpemer
        ddl_pemeringkatan.DataTextField = "nama_pemeringkatan"
        ddl_pemeringkatan.DataValueField = "id_pemeringkatan"
        ddl_pemeringkatan.DataBind()
        ddl_pemeringkatan.Items.Insert(0, New ListItem("-- Pilih Pemeringkatan --", ""))
        dtlistpemer.Clear()

        ' Load Indikator
        qry = "SELECT id_indikator, nama_indikator FROM t_master_indikator ORDER BY nama_indikator"
        isidatapemer(qry, "getIndikator")
        tutuppemer()
        
        ddl_indikator.DataSource = dtlistpemer
        ddl_indikator.DataTextField = "nama_indikator"
        ddl_indikator.DataValueField = "id_indikator"
        ddl_indikator.DataBind()
        ddl_indikator.Items.Insert(0, New ListItem("-- Pilih Indikator --", ""))
        dtlistpemer.Clear()

        ' Load Fakultas untuk DropDownList
        qry = "SELECT kd_fakultas, nm_fakultas FROM dim_fakultas ORDER BY nm_fakultas"
        isidatapemer(qry, "getFakultas")
        tutuppemer()
        
        ddl_fakultas.DataSource = dtlistpemer
        ddl_fakultas.DataTextField = "nm_fakultas"
        ddl_fakultas.DataValueField = "kd_fakultas"
        ddl_fakultas.DataBind()
        ddl_fakultas.Items.Insert(0, New ListItem("-- Pilih Fakultas --", ""))
        dtlistpemer.Clear()
    End Sub

    ' Load Filter Dropdowns
    Sub LoadFilterDropdowns()
        ' Load Tahun Akademik untuk filter - hanya yang ada di data
        qry = "SELECT DISTINCT pt.thn_akdm " & _
              "FROM t_pemeringkatan_target pt " & _
              "ORDER BY pt.thn_akdm DESC"
        isidatapemer(qry, "getFilterTahun")
        tutuppemer()
        
        ddl_filter_thn_akdm.DataSource = dtlistpemer
        ddl_filter_thn_akdm.DataTextField = "thn_akdm"
        ddl_filter_thn_akdm.DataValueField = "thn_akdm"
        ddl_filter_thn_akdm.DataBind()
        ddl_filter_thn_akdm.Items.Insert(0, New ListItem("-- Semua Tahun --", ""))
        dtlistpemer.Clear()

        ' Load Pemeringkatan untuk filter - hanya yang ada di data
        qry = "SELECT DISTINCT mp.id_pemeringkatan, mp.nama_pemeringkatan " & _
              "FROM t_pemeringkatan_target pt " & _
              "INNER JOIN t_master_pemeringkatan mp ON pt.id_pemeringkatan = mp.id_pemeringkatan " & _
              "ORDER BY mp.nama_pemeringkatan"
        isidatapemer(qry, "getFilterPemeringkatan")
        tutuppemer()
        
        ddl_filter_pemeringkatan.DataSource = dtlistpemer
        ddl_filter_pemeringkatan.DataTextField = "nama_pemeringkatan"
        ddl_filter_pemeringkatan.DataValueField = "id_pemeringkatan"
        ddl_filter_pemeringkatan.DataBind()
        ddl_filter_pemeringkatan.Items.Insert(0, New ListItem("-- Semua Pemeringkatan --", ""))
        dtlistpemer.Clear()

        ' Load Indikator untuk filter - hanya yang ada di data
        qry = "SELECT DISTINCT mi.id_indikator, mi.nama_indikator " & _
              "FROM t_pemeringkatan_target pt " & _
              "INNER JOIN t_master_indikator mi ON pt.id_indikator = mi.id_indikator " & _
              "ORDER BY mi.nama_indikator"
        isidatapemer(qry, "getFilterIndikator")
        tutuppemer()
        
        ddl_filter_indikator.DataSource = dtlistpemer
        ddl_filter_indikator.DataTextField = "nama_indikator"
        ddl_filter_indikator.DataValueField = "id_indikator"
        ddl_filter_indikator.DataBind()
        ddl_filter_indikator.Items.Insert(0, New ListItem("-- Semua Indikator --", ""))
        dtlistpemer.Clear()

        ' Load Fakultas untuk filter - hanya yang ada di data
        qry = "SELECT DISTINCT df.kd_fakultas, df.nm_fakultas " & _
              "FROM t_pemeringkatan_target pt " & _
              "JOIN dim_fakultas df ON pt.kd_fakultas = df.kd_fakultas " & _
              "ORDER BY df.nm_fakultas"
        isidatapemer(qry, "getFilterFakultas")
        tutuppemer()
        
        ddl_filter_fakultas.DataSource = dtlistpemer
        ddl_filter_fakultas.DataTextField = "nm_fakultas"
        ddl_filter_fakultas.DataValueField = "kd_fakultas"
        ddl_filter_fakultas.DataBind()
        ddl_filter_fakultas.Items.Insert(0, New ListItem("-- Semua Fakultas --", ""))
        dtlistpemer.Clear()
    End Sub

    ' Load Prodi berdasarkan Fakultas yang dipilih
    Sub LoadProdiByFakultas(idFakultas As String)
        If String.IsNullOrEmpty(idFakultas) Then
            pnlProdi.Visible = False
            Return
        End If

        ' Load Prodi dari fakultas yang dipilih
        qry = "SELECT p.kd_prodi, p.nm_prodi FROM dim_prodi p JOIN dim_fakultas f ON p.kd_fakultas = f.kd_fakultas WHERE f.kd_fakultas = '" & idFakultas & "' ORDER BY p.nm_prodi"
        isidatapemer(qry, "getProdi")
        tutuppemer()
        
        rptProdi.DataSource = dtlistpemer
        rptProdi.DataBind()
        dtlistpemer.Clear()
    End Sub

    ' Event handler untuk perubahan fakultas
    Sub ddl_fakultas_SelectedIndexChanged(sender As Object, e As EventArgs)
        If chk_per_prodi.Checked AndAlso Not String.IsNullOrEmpty(ddl_fakultas.SelectedValue) Then
            LoadProdiByFakultas(ddl_fakultas.SelectedValue)
            pnlProdi.Visible = True
        Else
            pnlProdi.Visible = False
        End If
    End Sub

    ' Event handler untuk checkbox per prodi
    Sub chk_per_prodi_CheckedChanged(sender As Object, e As EventArgs)
        If chk_per_prodi.Checked AndAlso Not String.IsNullOrEmpty(ddl_fakultas.SelectedValue) Then
            LoadProdiByFakultas(ddl_fakultas.SelectedValue)
            pnlProdi.Visible = True
        Else
            pnlProdi.Visible = False
        End If
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        ' === Ambil data dari t_pemeringkatan_target dengan filter ===
        Dim whereClause As String = ""
        Dim conditions As New List(Of String)()
        
        ' Filter Tahun Akademik
        If Not String.IsNullOrEmpty(ddl_filter_thn_akdm.SelectedValue) Then
            conditions.Add("pt.thn_akdm = '" & ddl_filter_thn_akdm.SelectedValue & "'")
        End If
        
        ' Filter Pemeringkatan
        If Not String.IsNullOrEmpty(ddl_filter_pemeringkatan.SelectedValue) Then
            conditions.Add("pt.id_pemeringkatan = " & ddl_filter_pemeringkatan.SelectedValue)
        End If
        
        ' Filter Indikator
        If Not String.IsNullOrEmpty(ddl_filter_indikator.SelectedValue) Then
            conditions.Add("pt.id_indikator = " & ddl_filter_indikator.SelectedValue)
        End If
        
        ' Filter Fakultas
        If Not String.IsNullOrEmpty(ddl_filter_fakultas.SelectedValue) Then
            conditions.Add("pt.kd_fakultas = '" & ddl_filter_fakultas.SelectedValue & "'")
        End If
        
        ' Gabungkan kondisi filter
        If conditions.Count > 0 Then
            whereClause = " WHERE " & String.Join(" AND ", conditions.ToArray())
        End If
        
        qry = "SELECT pt.id_target, pt.thn_akdm, pt.id_pemeringkatan, pt.id_indikator, " & _
              "pt.kd_fakultas, pt.target_kuantitatif, " & _
              "mp.nama_pemeringkatan, mi.nama_indikator, df.nm_fakultas " & _
              "FROM t_pemeringkatan_target pt " & _
              "LEFT JOIN t_master_pemeringkatan mp ON pt.id_pemeringkatan = mp.id_pemeringkatan " & _
              "LEFT JOIN t_master_indikator mi ON pt.id_indikator = mi.id_indikator " & _
              "LEFT JOIN dim_fakultas df ON pt.kd_fakultas = df.kd_fakultas " & _
              whereClause & _
              " ORDER BY pt.thn_akdm DESC, mp.nama_pemeringkatan, df.nm_fakultas, mi.nama_indikator"
        isidatapemer(qry, "data_target")
        tutuppemer()

        dtMaster.DataSource = dtlistpemer
        dtMaster.DataBind()
        dtMaster.Visible = True
        
        UpdatePageInfo()
        dtlistpemer.Clear()
    End Sub
    ' Add New Data
    Sub btnTambah_Click(sender As Object, e As EventArgs)
        lblTambahRemark.Text = "Tambah Target Indikator"
        btnTambahSimpan.Text = "Simpan"
        ClearText()
        LoadDropdowns()
        
        ' Enable dropdown saat tambah
        ddl_thn_akdm.Enabled = True
        ddl_pemeringkatan.Enabled = True
        ddl_indikator.Enabled = True
        ddl_fakultas.Enabled = True
        
        pnlLs.Visible = False
        pnlTambah.Visible = True
        pnlProdi.Visible = False
    End Sub

    ' Pagination Event
    Sub dtMaster_PageIndexChanged(ByVal source As Object, ByVal e As GridViewPageEventArgs)
        dtMaster.PageIndex = e.NewPageIndex
        NilaiAwal()
    End Sub

    ' Update Page Info
    Sub UpdatePageInfo()
        If dtMaster.PageCount > 0 Then
            pageInfo.InnerHtml = "Halaman " & (dtMaster.PageIndex + 1) & " dari " & dtMaster.PageCount
        End If
    End Sub

    ' Filter Data
    Sub btnFilter_Click(sender As Object, e As EventArgs)
        dtMaster.PageIndex = 0 ' Reset ke halaman pertama
        NilaiAwal()
    End Sub

    ' Reset Filter
    Sub btnResetFilter_Click(sender As Object, e As EventArgs)
        ddl_filter_thn_akdm.SelectedIndex = 0
        ddl_filter_pemeringkatan.SelectedIndex = 0
        ddl_filter_indikator.SelectedIndex = 0
        ddl_filter_fakultas.SelectedIndex = 0
        dtMaster.PageIndex = 0
        NilaiAwal()
    End Sub

    ' Clear Form Fields
    Sub ClearText()
        ddl_thn_akdm.SelectedIndex = 0
        ddl_pemeringkatan.SelectedIndex = 0
        ddl_indikator.SelectedIndex = 0
        ddl_fakultas.SelectedIndex = 0
        txt_kuantitatif.Text = ""
        chk_per_prodi.Checked = False
        pnlProdi.Visible = False
        
        ' Reset enabled status
        ddl_thn_akdm.Enabled = True
        ddl_pemeringkatan.Enabled = True
        ddl_indikator.Enabled = True
        ddl_fakultas.Enabled = True
        chk_per_prodi.Enabled = True
    End Sub

    ' Back to List
    Sub btnKembali_Click(sender As Object, e As EventArgs)
        ClearText()
        
        pnlLs.Visible = True
        pnlTambah.Visible = False
    End Sub

    ' Save or Update Data
    Sub btnTambahSimpan_Click(sender As Object, e As EventArgs)
        ' Validasi untuk mode Simpan dan Update
        Select Case btnTambahSimpan.Text
            Case "Simpan"
                ' Validasi untuk mode tambah
                If String.IsNullOrWhiteSpace(ddl_thn_akdm.SelectedValue) Then
                    ShowAlert("Tahun akademik tidak boleh kosong!", "error")
                    Return
                End If

                If String.IsNullOrWhiteSpace(ddl_pemeringkatan.SelectedValue) Then
                    ShowAlert("Pemeringkatan tidak boleh kosong!", "error")
                    Return
                End If

                If String.IsNullOrWhiteSpace(ddl_indikator.SelectedValue) Then
                    ShowAlert("Indikator tidak boleh kosong!", "error")
                    Return
                End If

                If String.IsNullOrWhiteSpace(ddl_fakultas.SelectedValue) Then
                    ShowAlert("Fakultas tidak boleh kosong!", "error")
                    Return
                End If
                
            Case "Update"
                ' Validasi untuk mode edit - data sudah diload
                If String.IsNullOrWhiteSpace(hf_id_target.Value) Then
                    ShowAlert("ID Target tidak valid!", "error")
                    Return
                End If
        End Select

        Select Case btnTambahSimpan.Text
            Case "Simpan"
                CreateTargetIndikator()
            Case "Update"
                UpdateTargetIndikator()
        End Select
    End Sub

    ' Handle Row Commands
    Sub dtMaster_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim idTarget As String = e.CommandArgument.ToString()
        
        Select Case e.CommandName
            Case "DetailRow"
                hf_id_target_detail.Value = idTarget
                ShowDetailModal()
            Case "EditRow"
                hf_id_target.Value = idTarget
                EditPanel()
            Case "DeleteRow"
                operasi.Value = "Delete"
                lblinfomodal.Text = "Apakah anda yakin ingin menghapus target indikator?"
                hf_id_target.Value = idTarget
                ShowModal()
        End Select
    End Sub
    
    ' Show Detail Modal
    Sub ShowDetailModal()
        ' Load informasi indikator
        qry = "SELECT pt.thn_akdm, mp.nama_pemeringkatan, mi.nama_indikator, df.nm_fakultas " & _
              "FROM t_pemeringkatan_target pt " & _
              "LEFT JOIN t_master_pemeringkatan mp ON pt.id_pemeringkatan = mp.id_pemeringkatan " & _
              "LEFT JOIN t_master_indikator mi ON pt.id_indikator = mi.id_indikator " & _
              "LEFT JOIN dim_fakultas df ON pt.kd_fakultas = df.kd_fakultas " & _
              "WHERE pt.id_target = " & hf_id_target_detail.Value
        isidatapemer(qry, "getIndikatorInfo")
        tutuppemer()
        
        If dtlistpemer.Rows.Count > 0 Then
            lblDetailIndikator.Text = "<strong>Tahun Akademik:</strong> " & dtlistpemer(0)("thn_akdm").ToString() & "<br />" & _
                                    "<strong>Pemeringkatan:</strong> " & dtlistpemer(0)("nama_pemeringkatan").ToString() & "<br />" & _
                                    "<strong>Indikator:</strong> " & dtlistpemer(0)("nama_indikator").ToString() & "<br />" & _
                                    "<strong>Fakultas:</strong> " & dtlistpemer(0)("nm_fakultas").ToString()
        End If
        dtlistpemer.Clear()
        
        ' Load data prodi
        Dim dt As DataTable = GetProdiData(hf_id_target_detail.Value)
        
        rptModalProdi.DataSource = dt
        rptModalProdi.DataBind()
        
        ' Show modal using JavaScript
        Page.ClientScript.RegisterStartupScript(Me.GetType(), "ShowDetailModal", "$('#modal-detail-prodi').modal('show');", True)
    End Sub

    ' Edit Data
    Sub EditPanel()
        lblTambahRemark.Text = "Edit Target Indikator"
        btnTambahSimpan.Text = "Update"
        LoadDropdowns()
        
        ' Load existing data
        qry = "SELECT pt.thn_akdm, pt.id_pemeringkatan, pt.id_indikator, pt.kd_fakultas, " & _
              "pt.target_kuantitatif, pt.is_per_prodi " & _
              "FROM t_pemeringkatan_target pt " & _
              "WHERE pt.id_target = " & hf_id_target.Value

        isidatapemer(qry, "cekdatatarget")
        tutuppemer()

        If dtlistpemer.Rows.Count > 0 Then
            ddl_thn_akdm.SelectedValue = dtlistpemer(0)("thn_akdm").ToString()
            ddl_pemeringkatan.SelectedValue = dtlistpemer(0)("id_pemeringkatan").ToString()
            ddl_indikator.SelectedValue = dtlistpemer(0)("id_indikator").ToString()
            ddl_fakultas.SelectedValue = dtlistpemer(0)("kd_fakultas").ToString()
            
            ' Set nilai target
            txt_kuantitatif.Text = If(IsDBNull(dtlistpemer(0)("target_kuantitatif")), "", dtlistpemer(0)("target_kuantitatif").ToString())
            
            ' Set checkbox per prodi
            Dim isPerProdi As Boolean = If(IsDBNull(dtlistpemer(0)("is_per_prodi")), False, CBool(dtlistpemer(0)("is_per_prodi")))
            chk_per_prodi.Checked = isPerProdi
            
            ' Load prodi jika per prodi
            If isPerProdi Then
                LoadProdiByFakultas(ddl_fakultas.SelectedValue)
                LoadProdiTargetData(hf_id_target.Value)
                pnlProdi.Visible = True
            Else
                pnlProdi.Visible = False
            End If
        End If

        ' Disable dropdown saat edit
        ddl_thn_akdm.Enabled = False
        ddl_pemeringkatan.Enabled = False
        ddl_indikator.Enabled = False
        ddl_fakultas.Enabled = False
        chk_per_prodi.Enabled = True

        dtlistpemer.Clear()
        pnlLs.Visible = False
        pnlTambah.Visible = True
    End Sub

    ' Load target data per prodi untuk mode edit
    Sub LoadProdiTargetData(idTarget As String)
        qry = "SELECT kd_prodi, target_kuantitatif " & _
              "FROM t_pemeringkatan_target_prodi WHERE id_target = " & idTarget
        isidatapemer(qry, "getProdiTarget")
        tutuppemer()
        
        ' Simpan data prodi target ke ViewState untuk digunakan saat render
        ViewState("ProdiTargetData") = dtlistpemer.Copy()
        dtlistpemer.Clear()
    End Sub

    ' Helper function untuk mendapatkan target prodi saat edit
    Function GetProdiTarget(kodeJur As Object, tipe As String) As String
        If ViewState("ProdiTargetData") Is Nothing Then
            Return ""
        End If
        
        Dim dt As DataTable = CType(ViewState("ProdiTargetData"), DataTable)
        Dim rows() As DataRow = dt.Select("kd_prodi = " & kodeJur.ToString())
        
        If rows.Length > 0 Then
            If tipe = "kuantitatif" Then
                Return If(IsDBNull(rows(0)("target_kuantitatif")), "", rows(0)("target_kuantitatif").ToString())
            End If
        End If
        
        Return ""
    End Function

    ' Create New Data
    Sub CreateTargetIndikator()
        Dim targetKuantitatif As String = txt_kuantitatif.Text.Trim()
        Dim isPerProdi As Integer = If(chk_per_prodi.Checked, 1, 0)
        
        ' Validasi minimal satu target harus diisi jika tidak per prodi
        If Not chk_per_prodi.Checked AndAlso String.IsNullOrWhiteSpace(targetKuantitatif) Then
            ShowAlert("Target harus diisi!", "error")
            Exit Sub
        End If
        
        ' Validasi jika per prodi, jumlah target prodi tidak boleh melebihi target fakultas
        If chk_per_prodi.Checked Then
            Dim totalProdiKuanti As Decimal = 0
            Dim targetFakultasKuanti As Decimal = 0

            ' Validasi jika target fakultas kosong, prodi tidak boleh diisi
            If String.IsNullOrWhiteSpace(targetKuantitatif) Then
                For Each item As RepeaterItem In rptProdi.Items
                    If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                        Dim txtProdiKuantitatif As TextBox = CType(item.FindControl("txt_prodi_kuantitatif"), TextBox)
                        Dim prodiKuanti As String = txtProdiKuantitatif.Text.Trim()

                        If Not String.IsNullOrWhiteSpace(prodiKuanti) Then
                            ShowAlert("Target fakultas harus diisi jika ada target di prodi!", "error")
                            Exit Sub
                        End If
                    End If
                Next
            End If

            ' Parse target fakultas
            If Decimal.TryParse(targetKuantitatif, targetFakultasKuanti) Then
                ' Hitung total target kuantitatif dari semua prodi
                For Each item As RepeaterItem In rptProdi.Items
                    If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                        Dim txtProdiKuantitatif As TextBox = CType(item.FindControl("txt_prodi_kuantitatif"), TextBox)
                        Dim prodiKuanti As String = txtProdiKuantitatif.Text.Trim()

                        If Not String.IsNullOrWhiteSpace(prodiKuanti) Then
                            Dim nilaiProdi As Decimal = 0
                            If Decimal.TryParse(prodiKuanti, nilaiProdi) Then
                                totalProdiKuanti += nilaiProdi
                            End If
                        End If
                    End If
                Next

                ' Validasi total tidak boleh melebihi target fakultas
                If totalProdiKuanti > targetFakultasKuanti Then
                    ShowAlert("Total target prodi (" & totalProdiKuanti.ToString() & ") tidak boleh melebihi target fakultas (" & targetFakultasKuanti.ToString() & ")!", "error")
                    Exit Sub
                End If
            End If
        End If
        
        ' Cek apakah data sudah ada
        qry = "SELECT COUNT(*) as jml FROM t_pemeringkatan_target " & _
              "WHERE thn_akdm = " & ddl_thn_akdm.SelectedValue & " " & _
              "AND id_pemeringkatan = " & ddl_pemeringkatan.SelectedValue & " " & _
              "AND id_indikator = " & ddl_indikator.SelectedValue & " " & _
              "AND kd_fakultas = '" & ddl_fakultas.SelectedValue & "'"
        isidatapemer(qry, "cekdata")
        tutuppemer()
        
        If dtlistpemer.Rows.Count > 0 AndAlso CInt(dtlistpemer(0)("jml")) > 0 Then
            dtlistpemer.Clear()
            ShowAlert("Data sudah ada! Gunakan menu edit untuk mengubah data.", "warning")
            Exit Sub
        End If
        dtlistpemer.Clear()
        
        ' Insert target ke t_pemeringkatan_target
        qry = "INSERT INTO t_pemeringkatan_target " & _
              "(thn_akdm, id_pemeringkatan, id_indikator, kd_fakultas, target_kuantitatif, is_per_prodi) " & _
              "VALUES (" & ddl_thn_akdm.SelectedValue & ", " & ddl_pemeringkatan.SelectedValue & ", " & _
              ddl_indikator.SelectedValue & ", '" & ddl_fakultas.SelectedValue & "', " & _
              IIf(String.IsNullOrWhiteSpace(targetKuantitatif), "NULL", "'" & kutip(targetKuantitatif) & "'") & ", " & _
              isPerProdi & ")"
        
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menyimpan data target!", "error")
            Exit Sub
        End If
        
        ' Ambil ID yang baru saja di-insert
        qry = "SELECT MAX(id_target) FROM t_pemeringkatan_target WHERE thn_akdm = " & ddl_thn_akdm.SelectedValue & _
              " AND id_pemeringkatan = " & ddl_pemeringkatan.SelectedValue & _
              " AND id_indikator = " & ddl_indikator.SelectedValue & _
              " AND kd_fakultas = '" & ddl_fakultas.SelectedValue & "'"
        isidatapemer(qry, "getLastId")
        tutuppemer()
        Dim idTarget As Integer = CInt(dtlistpemer(0)(0))
        dtlistpemer.Clear()
        
        ' Jika per prodi, simpan data per prodi
        If chk_per_prodi.Checked Then
            For Each item As RepeaterItem In rptProdi.Items
                If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                    Dim hfKodeJur As HiddenField = CType(item.FindControl("hf_kd_prodi"), HiddenField)
                    Dim txtProdiKuantitatif As TextBox = CType(item.FindControl("txt_prodi_kuantitatif"), TextBox)
                    
                    Dim prodiKuanti As String = txtProdiKuantitatif.Text.Trim()
                    
                    ' Hanya simpan jika field diisi
                    If Not String.IsNullOrWhiteSpace(prodiKuanti) Then
                        qry = "INSERT INTO t_pemeringkatan_target_prodi " & _
                              "(id_target, kd_prodi, target_kuantitatif) " & _
                              "VALUES (" & idTarget & ", " & hfKodeJur.Value & ", " & _
                              IIf(String.IsNullOrWhiteSpace(prodiKuanti), "NULL", "'" & kutip(prodiKuanti) & "'") & ")"
                        ExecuteQuery(qry)
                    End If
                End If
            Next
        End If
        
        ShowAlert("Data berhasil disimpan!", "success")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Update Existing Data
    Sub UpdateTargetIndikator()
        Dim targetKuantitatif As String = txt_kuantitatif.Text.Trim()
        Dim isPerProdi As Integer = If(chk_per_prodi.Checked, 1, 0)
        
        ' Validasi minimal satu target harus diisi jika tidak per prodi
        If Not chk_per_prodi.Checked AndAlso String.IsNullOrWhiteSpace(targetKuantitatif) Then
            ShowAlert("Target harus diisi!", "error")
            Exit Sub
        End If

        ' Validasi fakultas tidak boleh kosong jika ada prodi
        If chk_per_prodi.Checked AndAlso String.IsNullOrWhiteSpace(ddl_fakultas.SelectedValue) Then
            ShowAlert("Fakultas tidak boleh kosong jika ada target per prodi!", "error")
            Exit Sub
        End If
        
        ' Validasi jika per prodi, jumlah target prodi tidak boleh melebihi target fakultas
        If chk_per_prodi.Checked AndAlso Not String.IsNullOrWhiteSpace(targetKuantitatif) Then
            Dim totalProdiKuanti As Decimal = 0
            Dim targetFakultasKuanti As Decimal = 0
            
            ' Parse target fakultas
            If Decimal.TryParse(targetKuantitatif, targetFakultasKuanti) Then
                ' Hitung total target kuantitatif dari semua prodi
                For Each item As RepeaterItem In rptProdi.Items
                    If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                        Dim txtProdiKuantitatif As TextBox = CType(item.FindControl("txt_prodi_kuantitatif"), TextBox)
                        Dim prodiKuanti As String = txtProdiKuantitatif.Text.Trim()
                        
                        If Not String.IsNullOrWhiteSpace(prodiKuanti) Then
                            Dim nilaiProdi As Decimal = 0
                            If Decimal.TryParse(prodiKuanti, nilaiProdi) Then
                                totalProdiKuanti += nilaiProdi
                            End If
                        End If
                    End If
                Next
                
                ' Validasi total tidak boleh melebihi target fakultas
                If totalProdiKuanti > targetFakultasKuanti Then
                    ShowAlert("Total target prodi (" & totalProdiKuanti.ToString() & ") tidak boleh melebihi target fakultas (" & targetFakultasKuanti.ToString() & ")!", "error")
                    Exit Sub
                End If
            End If
        End If
        
        ' Update data target
        qry = "UPDATE t_pemeringkatan_target SET " & _
              "target_kuantitatif = " & IIf(String.IsNullOrWhiteSpace(targetKuantitatif), "NULL", "'" & kutip(targetKuantitatif) & "'") & ", " & _
              "is_per_prodi = " & isPerProdi & " " & _
              "WHERE id_target = " & hf_id_target.Value
        
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal mengupdate data target!", "error")
            Exit Sub
        End If
        
        ' Hapus data prodi lama
        qry = "DELETE FROM t_pemeringkatan_target_prodi WHERE id_target = " & hf_id_target.Value
        ExecuteQuery(qry)
        ' Jika per prodi, simpan data per prodi baru
        If chk_per_prodi.Checked Then
            For Each item As RepeaterItem In rptProdi.Items
                If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                    Dim hfKodeJur As HiddenField = CType(item.FindControl("hf_kd_prodi"), HiddenField)
                    Dim txtProdiKuantitatif As TextBox = CType(item.FindControl("txt_prodi_kuantitatif"), TextBox)
                    
                    Dim prodiKuanti As String = txtProdiKuantitatif.Text.Trim()
                    
                    ' Hanya simpan jika field diisi
                    If Not String.IsNullOrWhiteSpace(prodiKuanti) Then
                        qry = "INSERT INTO t_pemeringkatan_target_prodi " & _
                              "(id_target, kd_prodi, target_kuantitatif) " & _
                              "VALUES (" & hf_id_target.Value & ", " & hfKodeJur.Value & ", " & _
                              IIf(String.IsNullOrWhiteSpace(prodiKuanti), "NULL", "'" & kutip(prodiKuanti) & "'") & ")"
                        ExecuteQuery(qry)
                    End If
                End If
            Next
        End If
        
        ShowAlert("Data berhasil diupdate!", "success")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Delete Data
    Sub DeleteTargetIndikator()
        ' Delete target prodi terlebih dahulu (karena foreign key)
        qry = "DELETE FROM t_pemeringkatan_target_prodi WHERE id_target = " & hf_id_target.Value
        ExecuteQuery(qry)
        
        ' Delete target utama
        qry = "DELETE FROM t_pemeringkatan_target WHERE id_target = " & hf_id_target.Value
        
        If ExecuteQuery(qry) Then
            ShowAlert("Data berhasil dihapus!", "success")
        Else
            ShowAlert("Gagal menghapus data!", "error")
        End If
        
        NilaiAwal()
    End Sub

    ' Accept Modal Confirmation
    Sub btnAccept_Click()
        Select Case operasi.Value
            Case "Delete"
                DeleteTargetIndikator()
        End Select
    End Sub

    ' Helper Methods
    Sub ShowAlert(message As String, alertType As String)
        Dim cleanMessage As String = message.Replace("'", "\'")
        Dim script As String = "Swal.fire({icon:'" & alertType & "', text:'" & cleanMessage & "', confirmButtonColor:'#4bb32e'});"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showalert", script, True)
    End Sub

    Sub ShowModal()
        Page.ClientScript.RegisterStartupScript(Me.GetType(), "Pop", "$('#modal-confirm').modal();", True)
    End Sub

    Function ExecuteQuery(qry As String) As Boolean
        bukadoangpemer()
        Try
            simpanpemer(qry)
            Return True
        Catch ex As Exception
            Return False
        Finally
            tutuppemer()
        End Try
    End Function

</script>

<style>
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
    /* Style untuk dropdown yang di-disable */
    .form-control[disabled] {
        background-color: #f5f5f5 !important;
        color: #666 !important;
        cursor: not-allowed !important;
        opacity: 0.8 !important;
    }
    /* Style untuk checkbox list */
    .checkbox-list label {
        display: block;
        margin-bottom: 5px;
        font-weight: normal;
    }
    .checkbox-list input[type="checkbox"] {
        margin-right: 5px;
    }
    /* Style untuk table header */
    .bg-primary {
        background-color: #3c8dbc !important;
    }
    .text-white {
        color: white !important;
    }
    
    /* Style untuk modal header */
    .modal-header.bg-info {
        background-color: #00c0ef;
        color: white;
    }
    .modal-header.bg-info .close {
        color: white;
        opacity: 0.8;
    }
    .modal-header.bg-info .close:hover {
        opacity: 1;
    }
</style>

<div class="content-wrapper">
    <section class="content-header" style="margin-top:20px;">
        <h1>
            MASTER TARGET INDIKATOR
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Target Indikator</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Target Indikator
                        </h3>
                    </div>
                    <div class="box-body">
                        <div class="row" style="margin-bottom: 15px;">
                            <div class="col-sm-12 text-right">
                                <asp:Button ID="btnTambah" runat="server" Text="Tambah Data" CssClass="btn btn-success"
                                    OnClick="btntambah_click"/>
                            </div>
                        </div>
                        
                        <!-- Filter Section -->
                        <div class="row" style="margin-bottom: 20px;">
                            <div class="col-sm-12">
                                <div style="background-color: #f9f9f9; padding: 15px; border-radius: 5px; border: 1px solid #ddd;">
                                    <div class="row">
                                        <div class="col-sm-12">
                                            <h4 style="margin-top: 0; margin-bottom: 15px;">
                                                <i class="fa fa-filter"></i> Filter Data
                                            </h4>
                                        </div>
                                    </div>
                                    <div class="row">
                                        <div class="col-sm-3">
                                            <div class="form-group">
                                                <label>Tahun Akademik</label>
                                                <asp:DropDownList ID="ddl_filter_thn_akdm" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                        <div class="col-sm-3">
                                            <div class="form-group">
                                                <label>Pemeringkatan</label>
                                                <asp:DropDownList ID="ddl_filter_pemeringkatan" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                        <div class="col-sm-3">
                                            <div class="form-group">
                                                <label>Indikator</label>
                                                <asp:DropDownList ID="ddl_filter_indikator" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                        <div class="col-sm-3">
                                            <div class="form-group">
                                                <label>Fakultas</label>
                                                <asp:DropDownList ID="ddl_filter_fakultas" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="row">
                                        <div class="col-sm-12 text-right">
                                            <asp:Button ID="btnFilter" runat="server" Text="Terapkan Filter" 
                                                CssClass="btn btn-info" OnClick="btnFilter_Click" />
                                            <asp:Button ID="btnResetFilter" runat="server" Text="Reset Filter" 
                                                CssClass="btn btn-default" OnClick="btnResetFilter_Click" style="margin-left: 5px;" />
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row" style="margin-top:20px;">
                            <div id="pageInfo" runat="server" class="col-sm-12 text-muted"> </div>
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtMaster" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" AllowPaging="True" PageSize="10"
                                OnPageIndexChanging="dtMaster_PageIndexChanged" PagerStyle-CssClass="customPager"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc"
                                HeaderStyle-ForeColor="white" OnRowCommand="dtMaster_RowCommand" OnRowDataBound="dtMaster_RowDataBound" EmptyDataText="Tidak ada data tersedia">
                                <Columns>
                                    <asp:TemplateField HeaderText="No" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_no" runat="server" Text='<%# Container.DataItemIndex + 1 %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Tahun Akademik" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_thn_akdm" runat="server" Text='<%# Eval("thn_akdm") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Pemeringkatan" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_pemeringkatan" runat="server" Text='<%# Eval("nama_pemeringkatan") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Indikator" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_indikator" runat="server" Text='<%# Eval("nama_indikator") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Fakultas" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_fakultas" runat="server" Text='<%# Eval("nm_fakultas") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Target" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_target_kuantitatif" runat="server" Text='<%# If(IsDBNull(Eval("target_kuantitatif")) OrElse String.IsNullOrEmpty(Eval("target_kuantitatif").ToString()), "-", Eval("target_kuantitatif").ToString()) %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Per Prodi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_is_per_prodi" runat="server" Text='<%# If(IsDBNull(Eval("is_per_prodi")) OrElse Not CBool(Eval("is_per_prodi")), "Tidak", "Ya") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="200px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnDetail" runat="server" Text="Detail" CommandName="DetailRow"
                                                CommandArgument='<%# Eval("id_target") %>' CssClass="btn btn-info btn-sm"
                                                Visible='<%# If(IsDBNull(Eval("is_per_prodi")) OrElse Not CBool(Eval("is_per_prodi")), False, True) %>' />
                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditRow"
                                                CommandArgument='<%# Eval("id_target") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnDelete" runat="server" Text="Hapus" CommandName="DeleteRow"
                                                CommandArgument='<%# Eval("id_target") %>' CssClass="btn btn-danger btn-sm" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            <asp:Panel ID="pnlTambah" runat="server" Width="100%">
                <asp:HiddenField ID="hf_id_target" runat="server" Value="" />
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            <asp:Label ID="lblTambahRemark" runat="server" Text="Tambah Target Indikator"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                        <asp:Button ID="btnTambahBatal" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembali_Click"/>
                        <br><br>
                        
                        <div class="row">
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_thn_akdm">Tahun Akademik <span class="text-red">*</span></label>
                                    <asp:DropDownList ID="ddl_thn_akdm" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_pemeringkatan">Pemeringkatan <span class="text-red">*</span></label>
                                    <asp:DropDownList ID="ddl_pemeringkatan" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_indikator">Indikator <span class="text-red">*</span></label>
                                    <asp:DropDownList ID="ddl_indikator" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_fakultas">Fakultas <span class="text-red">*</span></label>
                                    <asp:DropDownList ID="ddl_fakultas" runat="server" CssClass="form-control rounded-0" 
                                        AutoPostBack="True" OnSelectedIndexChanged="ddl_fakultas_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-sm-8">
                                <div class="form-group">
                                    <label for="txt_kuantitatif">Target</label>
                                    <asp:TextBox ID="txt_kuantitatif" runat="server" CssClass="form-control rounded-0" 
                                        placeholder="Masukkan target"></asp:TextBox>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-sm-12">
                                <div class="form-group">
                                    <div class="checkbox">
                                        <label>
                                            <asp:CheckBox ID="chk_per_prodi" runat="server" AutoPostBack="True" 
                                                OnCheckedChanged="chk_per_prodi_CheckedChanged" />
                                            <strong>Atur Target Per Prodi</strong>
                                        </label>
                                    </div>
                                    <small class="text-muted">
                                        <i class="fa fa-info-circle"></i> 
                                        Centang jika ingin mengatur target per prodi dari fakultas yang dipilih.
                                    </small>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Panel untuk Target Per Prodi -->
                        <asp:Panel ID="pnlProdi" runat="server" Visible="False">
                            <div class="row">
                                <div class="col-sm-12">
                                    <div class="box box-info">
                                        <div class="box-header with-border">
                                            <h3 class="box-title">Target Per Prodi</h3>
                                        </div>
                                        <div class="box-body">
                                            <div class="table-responsive">
                                                <table class="table table-bordered table-striped">
                                                    <thead class="bg-primary text-white">
                                                        <tr>
                                                            <th style="width: 50px;" class="text-center">No</th>
                                                            <th>Program Studi</th>
                                                            <th style="width: 250px;">Target</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <asp:Repeater ID="rptProdi" runat="server">
                                                            <ItemTemplate>
                                                                <tr>
                                                                    <td class="text-center"><%# Container.ItemIndex + 1 %></td>
                                                                    <td>
                                                                        <asp:HiddenField ID="hf_kd_prodi" runat="server" Value='<%# Eval("kd_prodi") %>' />
                                                                        <%# Eval("nm_prodi") %>
                                                                    </td>
                                                                    <td>
                                                                        <asp:TextBox ID="txt_prodi_kuantitatif" runat="server" 
                                                                            CssClass="form-control rounded-0 prodi-kuantitatif-input" 
                                                                            placeholder="Target"
                                                                            Text='<%# GetProdiTarget(Eval("kd_prodi"), "kuantitatif") %>'
                                                                            onkeyup="hitungTotalProdi()" />
                                                                    </td>
                                                                </tr>
                                                            </ItemTemplate>
                                                        </asp:Repeater>
                                                    </tbody>
                                                    <tfoot>
                                                        <tr class="bg-light">
                                                            <td colspan="2" class="text-right"><strong>Total Target Prodi:</strong></td>
                                                            <td>
                                                                <div class="form-control rounded-0" id="totalProdiKuantitatif" style="background-color: #f4f4f4; font-weight: bold;">
                                                                    0
                                                                </div>
                                                            </td>
                                                        </tr>
                                                        <tr id="warningRow" style="display: none;">
                                                            <td colspan="3" class="text-center">
                                                                <div class="alert alert-danger" style="margin-bottom: 0;">
                                                                    <i class="fa fa-exclamation-triangle"></i> 
                                                                    <strong>Peringatan:</strong> Total target prodi (<span id="totalValue">0</span>) 
                                                                    melebihi target fakultas (<span id="targetFakultas">0</span>)!
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </tfoot>
                                                </table>
                                            </div>
                                            <small class="text-muted">
                                                <i class="fa fa-info-circle"></i> 
                                                Isi target untuk setiap prodi. Biarkan kosong jika tidak ada target untuk prodi tertentu.
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </asp:Panel>
                        
                        <div class="row">
                            <div class="col-sm-12">
                                <small class="text-muted">
                                    <i class="fa fa-info-circle"></i> 
                                    Target harus diisi.
                                </small>
                            </div>
                        </div>
                    </div>
                    <div class="box-footer">
                        <asp:Button ID="btnTambahSimpan" runat="server" Text="Simpan" CssClass="btn btn-success" 
                            OnClick="btnTambahSimpan_Click"/>
                    </div>
                </div>
            </asp:Panel>
            <asp:HiddenField ID="operasi" runat="server" />
            <asp:HiddenField ID="hf_id_target_detail" runat="server" />
            
            <!-- MODAL UNTUK KONFIRMASI CRUD -->
            <div class="modal modal-default fade" id="modal-confirm" data-keyboard="false" data-backdrop="static">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header" >
                            <h4 class="modal-title">
                                <asp:Label ID="lblmodal" runat="server" Text="Konfirmasi" Visible="True"></asp:Label>
                            </h4>
                        </div>
                        <div class="modal-body">
                            <asp:Label ID="lblinfomodal" Text="" runat="server"></asp:Label>
                        </div>
                        <div class="modal-footer">
                            <asp:Button ID="btnTidak" runat="server" UseSubmitBehavior="false" Text="Tidak" CssClass="btn btn-default pull-left" data-dismiss="modal" />
                            <asp:Button ID="btnTerima" OnClick="btnAccept_Click" runat="server" UseSubmitBehavior="false" Text="Ya" CssClass="btn btn-primary"/>
                        </div>
                    </div> 
                </div>
            </div>
            <!-- END MODAL UNTUK KONFIRMASI CRUD -->
            
            <!-- MODAL UNTUK DETAIL TARGET PER PRODI -->
            <div class="modal fade" id="modal-detail-prodi" tabindex="-1">
                <div class="modal-dialog modal-lg">
                    <div class="modal-content">
                        <div class="modal-header bg-info">
                            <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                            <h4 class="modal-title">
                                <i class="fa fa-list"></i> Detail Target Per Prodi
                            </h4>
                        </div>
                        <div class="modal-body">
                            <div class="box box-info" style="margin-bottom: 15px;">
                                <div class="box-header with-border">
                                    <h4 class="box-title">
                                        <i class="fa fa-info-circle"></i> Informasi Indikator
                                    </h4>
                                </div>
                                <div class="box-body">
                                    <asp:Label ID="lblDetailIndikator" runat="server" Text="" style="font-weight: normal;"></asp:Label>
                                </div>
                            </div>
                            <table class="table table-bordered table-striped">
                                <thead class="bg-primary text-white">
                                    <tr>
                                        <th width="50" class="text-center">No</th>
                                        <th>Program Studi</th>
                                        <th width="200" class="text-center">Target</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptModalProdi" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="text-center"><%# Container.ItemIndex + 1 %></td>
                                                <td><%# Eval("nm_prodi") %></td>
                                                <td class="text-center"><%# If(IsDBNull(Eval("target_kuantitatif")) OrElse String.IsNullOrEmpty(Eval("target_kuantitatif").ToString()), "-", Eval("target_kuantitatif").ToString()) %></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-danger" data-dismiss="modal">
                                <i class="fa fa-close"></i> Tutup
                            </button>
                        </div>
                    </div>
                </div>
            </div>
            <!-- END MODAL UNTUK DETAIL TARGET PER PRODI -->
        </div>
    </section>
</div>

<script type="text/javascript">
    // Prevent form resubmission on browser refresh
    if (window.history.replaceState) {
        window.history.replaceState(null, null, window.location.href);
    }
    
    // Fungsi untuk menghitung total target prodi secara realtime
    function hitungTotalProdi() {
        var inputs = document.querySelectorAll('.prodi-kuantitatif-input');
        var total = 0;
        
        // Loop semua input dan jumlahkan nilainya
        inputs.forEach(function(input) {
            var value = parseFloat(input.value) || 0;
            total += value;
        });
        
        // Update display total
        var totalDisplay = document.getElementById('totalProdiKuantitatif');
        if (totalDisplay) {
            totalDisplay.textContent = total.toFixed(2);
        }
        
        // Ambil target fakultas
        var targetFakultasInput = document.getElementById('<%= txt_kuantitatif.ClientID %>');
        var targetFakultas = parseFloat(targetFakultasInput.value) || 0;
        
        // Update nilai di peringatan
        document.getElementById('totalValue').textContent = total.toFixed(2);
        document.getElementById('targetFakultas').textContent = targetFakultas.toFixed(2);
        
        // Tampilkan peringatan jika total melebihi target fakultas
        var warningRow = document.getElementById('warningRow');
        if (total > targetFakultas) {
            warningRow.style.display = '';
            totalDisplay.style.backgroundColor = '#f2dede';
            totalDisplay.style.color = '#a94442';
        } else {
            warningRow.style.display = 'none';
            totalDisplay.style.backgroundColor = '#f4f4f4';
            totalDisplay.style.color = '#000';
        }
    }
    
    // Jalankan perhitungan saat halaman dimuat (untuk mode edit)
    window.addEventListener('load', function() {
        hitungTotalProdi();
    });
    
    // Jalankan perhitungan saat target fakultas berubah
    document.addEventListener('DOMContentLoaded', function() {
        var targetFakultasInput = document.getElementById('<%= txt_kuantitatif.ClientID %>');
        if (targetFakultasInput) {
            targetFakultasInput.addEventListener('keyup', hitungTotalProdi);
            targetFakultasInput.addEventListener('change', hitungTotalProdi);
        }
    });
</script>