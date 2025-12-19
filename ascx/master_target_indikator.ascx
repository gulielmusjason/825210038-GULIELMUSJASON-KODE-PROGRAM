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
        ddl_pemeringkatan.Items.Insert(0, New ListItem("-- Pilih Lembaga Pemeringkatan --", ""))
        ddl_pemeringkatan.SelectedIndex = 0
        dtlistpemer.Clear()

        ' Load Indikator - semua indikator (akan difilter saat pilih pemeringkatan)
        LoadAllIndikator()
    End Sub

    ' Load All Indikator
    Sub LoadAllIndikator()
        ddl_indikator.Items.Clear()
        ddl_indikator.Items.Insert(0, New ListItem("-- Pilih Indikator --", ""))
    End Sub

    ' Load Indikator berdasarkan Pemeringkatan
    Sub LoadIndikatorByPemeringkatan(idPemeringkatan As String, Optional valueToPreserve As String = "")
        If String.IsNullOrEmpty(idPemeringkatan) Then
            ' Jika pemeringkatan kosong, load semua indikator
            LoadAllIndikator()
            Return
        End If
        
        ' Load indikator yang sesuai dengan pemeringkatan
        qry = "SELECT DISTINCT mi.id_indikator, mi.nama_indikator " & _
              "FROM t_master_indikator mi " & _
              "INNER JOIN t_pemeringkatan_indikator pi ON mi.id_indikator = pi.id_indikator " & _
              "WHERE pi.id_pemeringkatan = " & idPemeringkatan & " " & _
              "ORDER BY mi.nama_indikator"
        isidatapemer(qry, "getIndikatorByPemeringkatan")
        tutuppemer()
        
        ' Gunakan parameter jika ada, atau ambil dari dropdown jika tidak
        Dim currentValue As String = valueToPreserve
        If String.IsNullOrEmpty(currentValue) Then
            Try
                currentValue = ddl_indikator.SelectedValue
            Catch
                currentValue = ""
            End Try
        End If
        
        ddl_indikator.DataSource = dtlistpemer
        ddl_indikator.DataTextField = "nama_indikator"
        ddl_indikator.DataValueField = "id_indikator"
        ddl_indikator.DataBind()
        ddl_indikator.Items.Insert(0, New ListItem("-- Pilih Indikator --", ""))
        
        ' Coba pertahankan nilai yang sudah dipilih jika masih ada di list
        If Not String.IsNullOrEmpty(currentValue) AndAlso ddl_indikator.Items.FindByValue(currentValue) IsNot Nothing Then
            ddl_indikator.SelectedValue = currentValue
        End If
        
        dtlistpemer.Clear()
    End Sub

    ' Event handler untuk perubahan dropdown pemeringkatan
    Sub ddl_pemeringkatan_SelectedIndexChanged(sender As Object, e As EventArgs)
        LoadIndikatorByPemeringkatan(ddl_pemeringkatan.SelectedValue)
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
        ddl_filter_pemeringkatan.Items.Insert(0, New ListItem("-- Semua Lembaga Pemeringkatan --", ""))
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
    End Sub

    ' Load semua Fakultas untuk input target
    Sub LoadFakultasData()
        ' Load semua fakultas
        qry = "SELECT kd_fakultas, nm_fakultas FROM dim_fakultas ORDER BY nm_fakultas"
        isidatapemer(qry, "getAllFakultas")
        tutuppemer()
        
        rptFakultas.DataSource = dtlistpemer
        rptFakultas.DataBind()
        dtlistpemer.Clear()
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
        
        ' Gabungkan kondisi filter
        If conditions.Count > 0 Then
            whereClause = " WHERE " & String.Join(" AND ", conditions.ToArray())
        End If
        
        qry = "SELECT pt.id_target, pt.thn_akdm, pt.id_pemeringkatan, pt.id_indikator, " & _
              "pt.target_kuantitatif, " & _
              "mp.nama_pemeringkatan, mi.nama_indikator, " & _
              "CASE WHEN EXISTS(SELECT 1 FROM t_pemeringkatan_target_fakultas WHERE id_target = pt.id_target) THEN 1 ELSE 0 END as is_per_fakultas " & _
              "FROM t_pemeringkatan_target pt " & _
              "LEFT JOIN t_master_pemeringkatan mp ON pt.id_pemeringkatan = mp.id_pemeringkatan " & _
              "LEFT JOIN t_master_indikator mi ON pt.id_indikator = mi.id_indikator " & _
              whereClause & _
              " ORDER BY pt.thn_akdm DESC, mp.nama_pemeringkatan, mi.nama_indikator"
        isidatapemer(qry, "data_target")
        tutuppemer()

        dtMaster.DataSource = dtlistpemer
        dtMaster.DataBind()
        dtMaster.Visible = True
        
        UpdatePageInfo()
        dtlistpemer.Clear()
    End Sub
    
    ' Function untuk mendapatkan data fakultas berdasarkan id_target
    Function GetFakultasData(idTarget As Object) As DataTable
        Dim dt As New DataTable()
        
        If idTarget Is Nothing OrElse IsDBNull(idTarget) Then
            Return dt
        End If
        
        qry = "SELECT ptf.kd_fakultas, df.nm_fakultas, ptf.target_kuantitatif " & _
              "FROM t_pemeringkatan_target_fakultas ptf " & _
              "JOIN dim_fakultas df ON ptf.kd_fakultas = df.kd_fakultas " & _
              "WHERE ptf.id_target = " & idTarget.ToString() & " " & _
              "ORDER BY df.nm_fakultas"
        isidatapemer(qry, "getFakultasDetailData")
        tutuppemer()
        
        dt = dtlistpemer.Copy()
        dtlistpemer.Clear()
        
        Return dt
    End Function

    ' Add New Data
    Sub btnTambah_Click(sender As Object, e As EventArgs)
        lblTambahRemark.Text = "Tambah Target Indikator"
        btnTambahSimpan.Text = "Simpan"
        ClearText()
        LoadDropdowns()
        LoadFakultasData()
        
        ' Enable dropdown saat tambah
        ddl_thn_akdm.Enabled = True
        ddl_pemeringkatan.Enabled = True
        ddl_indikator.Enabled = True
        
        pnlLs.Visible = False
        pnlTambah.Visible = True
        pnlFakultas.Visible = True
    End Sub

    ' Pagination Event
    Sub dtMaster_PageIndexChanged(ByVal source As Object, ByVal e As GridViewPageEventArgs)
        dtMaster.PageIndex = e.NewPageIndex
        NilaiAwal()
    End Sub

    ' Row Data Bound Event - untuk menambahkan data attribute
    Sub dtMaster_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            Dim idTarget As String = DataBinder.Eval(e.Row.DataItem, "id_target").ToString()
            Dim isPerFakultas As Boolean = If(IsDBNull(DataBinder.Eval(e.Row.DataItem, "is_per_fakultas")), False, CBool(DataBinder.Eval(e.Row.DataItem, "is_per_fakultas")))
            
            ' Tambahkan attribute untuk JavaScript
            e.Row.Attributes("data-id-target") = idTarget
            e.Row.Attributes("data-per-fakultas") = isPerFakultas.ToString().ToLower()
        End If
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
        dtMaster.PageIndex = 0
        NilaiAwal()
    End Sub

    ' Clear Form Fields
    Sub ClearText()
        ddl_thn_akdm.SelectedIndex = 0
        ddl_pemeringkatan.SelectedIndex = 0
        ddl_indikator.SelectedIndex = 0
        txt_kuantitatif.Text = ""
        
        ' Reset enabled status
        ddl_thn_akdm.Enabled = True
        ddl_pemeringkatan.Enabled = True
        ddl_indikator.Enabled = True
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
        qry = "SELECT pt.thn_akdm, mp.nama_pemeringkatan, mi.nama_indikator " & _
              "FROM t_pemeringkatan_target pt " & _
              "LEFT JOIN t_master_pemeringkatan mp ON pt.id_pemeringkatan = mp.id_pemeringkatan " & _
              "LEFT JOIN t_master_indikator mi ON pt.id_indikator = mi.id_indikator " & _
              "WHERE pt.id_target = " & hf_id_target_detail.Value
        isidatapemer(qry, "getIndikatorInfo")
        tutuppemer()
        
        If dtlistpemer.Rows.Count > 0 Then
            lblDetailIndikator.Text = "<strong>Tahun Akademik:</strong> " & dtlistpemer(0)("thn_akdm").ToString() & "<br />" & _
                                    "<strong>Lembaga Pemeringkatan:</strong> " & dtlistpemer(0)("nama_pemeringkatan").ToString() & "<br />" & _
                                    "<strong>Indikator:</strong> " & dtlistpemer(0)("nama_indikator").ToString()
        End If
        dtlistpemer.Clear()
        
        ' Load data fakultas
        Dim dt As DataTable = GetFakultasData(hf_id_target_detail.Value)
        
        rptModalFakultas.DataSource = dt
        rptModalFakultas.DataBind()
        
        ' Show modal using JavaScript
        Page.ClientScript.RegisterStartupScript(Me.GetType(), "ShowDetailModal", "$('#modal-detail-fakultas').modal('show');", True)
    End Sub

    ' Edit Data
    Sub EditPanel()
        lblTambahRemark.Text = "Edit Target Indikator"
        btnTambahSimpan.Text = "Update"
        LoadDropdowns()
        
        ' Load existing data
        qry = "SELECT pt.thn_akdm, pt.id_pemeringkatan, pt.id_indikator, " & _
              "pt.target_kuantitatif " & _
              "FROM t_pemeringkatan_target pt " & _
              "WHERE pt.id_target = " & hf_id_target.Value

        isidatapemer(qry, "cekdatatarget")
        tutuppemer()

        If dtlistpemer.Rows.Count > 0 Then
            ddl_thn_akdm.SelectedValue = dtlistpemer(0)("thn_akdm").ToString()
            ddl_pemeringkatan.SelectedValue = dtlistpemer(0)("id_pemeringkatan").ToString()
            
            ' Ambil ID indikator yang akan di-set
            Dim idIndikator As String = dtlistpemer(0)("id_indikator").ToString()
            Dim targetKuantitatif As String = dtlistpemer(0)("target_kuantitatif").ToString()
            
            ' Load indikator sesuai pemeringkatan yang dipilih, dengan nilai yang ingin dipertahankan
            LoadIndikatorByPemeringkatan(ddl_pemeringkatan.SelectedValue, idIndikator)
            
            ' Jika indikator tidak ada di list hasil filter, load semua indikator
            If ddl_indikator.Items.FindByValue(idIndikator) Is Nothing Then
                LoadAllIndikator()
                If ddl_indikator.Items.FindByValue(idIndikator) IsNot Nothing Then
                    ddl_indikator.SelectedValue = idIndikator
                End If
            End If
            
            ' Set nilai target
            txt_kuantitatif.Text = targetKuantitatif
            
            ' Load fakultas dan data target fakultas
            LoadFakultasData()
            LoadFakultasTargetData(hf_id_target.Value)
        End If

        ' Disable dropdown saat edit
        ddl_thn_akdm.Enabled = False
        ddl_pemeringkatan.Enabled = False
        ddl_indikator.Enabled = False

        dtlistpemer.Clear()
        pnlLs.Visible = False
        pnlTambah.Visible = True
    End Sub

    ' Load target data per fakultas untuk mode edit
    Sub LoadFakultasTargetData(idTarget As String)
        qry = "SELECT kd_fakultas, target_kuantitatif " & _
              "FROM t_pemeringkatan_target_fakultas WHERE id_target = " & idTarget
        isidatapemer(qry, "getFakultasTarget")
        tutuppemer()
        
        ' Simpan data fakultas target ke ViewState untuk digunakan saat render
        ViewState("FakultasTargetData") = dtlistpemer.Copy()
        dtlistpemer.Clear()
    End Sub

    ' Helper function untuk mendapatkan target fakultas saat edit
    Function GetFakultasTarget(kdFakultas As Object, tipe As String) As String
        If ViewState("FakultasTargetData") Is Nothing Then
            Return ""
        End If
        
        Dim dt As DataTable = CType(ViewState("FakultasTargetData"), DataTable)
        Dim rows() As DataRow = dt.Select("kd_fakultas = '" & kdFakultas.ToString() & "'")
        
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
        
        ' Validasi target global wajib diisi
        If String.IsNullOrWhiteSpace(targetKuantitatif) Then
            ShowAlert("Target global wajib diisi!", "error")
            Exit Sub
        End If
        
        ' Validasi format angka
        Dim targetGlobalValue As Decimal = 0
        If Not Decimal.TryParse(targetKuantitatif, targetGlobalValue) Then
            ShowAlert("Target global harus berupa angka yang valid!", "error")
            Exit Sub
        End If
        
        ' Hitung total target fakultas
        Dim totalFakultas As Decimal = 0
        For Each item As RepeaterItem In rptFakultas.Items
            If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                Dim txtFakultasKuantitatif As TextBox = CType(item.FindControl("txt_fakultas_kuantitatif"), TextBox)
                Dim fakultasKuanti As String = txtFakultasKuantitatif.Text.Trim()
                
                If Not String.IsNullOrWhiteSpace(fakultasKuanti) Then
                    Dim nilaiProdi As Decimal = 0
                    If Decimal.TryParse(fakultasKuanti, nilaiProdi) Then
                        totalFakultas += nilaiProdi
                    End If
                End If
            End If
        Next
        
        ' Validasi total fakultas harus sama persis dengan target global
        If totalFakultas <> targetGlobalValue Then
            ShowAlert("Total target fakultas (" & totalFakultas.ToString() & ") harus sama dengan target global (" & targetGlobalValue.ToString() & ")!", "error")
            Exit Sub
        End If
        
        ' Cek apakah data sudah ada
        qry = "SELECT COUNT(*) as jml FROM t_pemeringkatan_target " & _
              "WHERE thn_akdm = " & ddl_thn_akdm.SelectedValue & " " & _
              "AND id_pemeringkatan = " & ddl_pemeringkatan.SelectedValue & " " & _
              "AND id_indikator = " & ddl_indikator.SelectedValue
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
              "(thn_akdm, id_pemeringkatan, id_indikator, target_kuantitatif) " & _
              "VALUES (" & ddl_thn_akdm.SelectedValue & ", " & ddl_pemeringkatan.SelectedValue & ", " & _
              ddl_indikator.SelectedValue & ", " & _
              IIf(String.IsNullOrWhiteSpace(targetKuantitatif), "NULL", "'" & kutip(targetKuantitatif) & "'") & ")"
        
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menyimpan data target!", "error")
            Exit Sub
        End If
        
        ' Ambil ID yang baru saja di-insert
        qry = "SELECT MAX(id_target) FROM t_pemeringkatan_target WHERE thn_akdm = " & ddl_thn_akdm.SelectedValue & _
              " AND id_pemeringkatan = " & ddl_pemeringkatan.SelectedValue & _
              " AND id_indikator = " & ddl_indikator.SelectedValue
        isidatapemer(qry, "getLastId")
        tutuppemer()
        Dim idTarget As Integer = CInt(dtlistpemer(0)(0))
        dtlistpemer.Clear()
        
        ' Simpan data per fakultas
        For Each item As RepeaterItem In rptFakultas.Items
            If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                Dim hfKdFakultas As HiddenField = CType(item.FindControl("hf_kd_fakultas"), HiddenField)
                Dim txtFakultasKuantitatif As TextBox = CType(item.FindControl("txt_fakultas_kuantitatif"), TextBox)
                
                Dim fakultasKuanti As String = txtFakultasKuantitatif.Text.Trim()
                
                ' Hanya simpan jika field diisi
                If Not String.IsNullOrWhiteSpace(fakultasKuanti) Then
                    qry = "INSERT INTO t_pemeringkatan_target_fakultas " & _
                          "(id_target, kd_fakultas, target_kuantitatif) " & _
                          "VALUES (" & idTarget & ", '" & hfKdFakultas.Value & "', " & _
                          IIf(String.IsNullOrWhiteSpace(fakultasKuanti), "NULL", "'" & kutip(fakultasKuanti) & "'") & ")"
                    ExecuteQuery(qry)
                End If
            End If
        Next
        
        ShowAlert("Data berhasil disimpan!", "success")
        ClearText()
        ViewState.Remove("FakultasTargetData")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Update Existing Data
    Sub UpdateTargetIndikator()
        Dim targetKuantitatif As String = txt_kuantitatif.Text.Trim()
        
        ' Validasi target global wajib diisi
        If String.IsNullOrWhiteSpace(targetKuantitatif) Then
            ShowAlert("Target global wajib diisi!", "error")
            Exit Sub
        End If
        
        ' Validasi format angka
        Dim targetGlobalValue As Decimal = 0
        If Not Decimal.TryParse(targetKuantitatif, targetGlobalValue) Then
            ShowAlert("Target global harus berupa angka yang valid!", "error")
            Exit Sub
        End If
        
        ' Hitung total target fakultas
        Dim totalFakultas As Decimal = 0
        For Each item As RepeaterItem In rptFakultas.Items
            If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                Dim txtFakultasKuantitatif As TextBox = CType(item.FindControl("txt_fakultas_kuantitatif"), TextBox)
                Dim fakultasKuanti As String = txtFakultasKuantitatif.Text.Trim()
                
                If Not String.IsNullOrWhiteSpace(fakultasKuanti) Then
                    Dim nilaiProdi As Decimal = 0
                    If Decimal.TryParse(fakultasKuanti, nilaiProdi) Then
                        totalFakultas += nilaiProdi
                    End If
                End If
            End If
        Next
        
        ' Validasi total fakultas harus sama persis dengan target global
        If totalFakultas <> targetGlobalValue Then
            ShowAlert("Total target fakultas (" & totalFakultas.ToString() & ") harus sama dengan target global (" & targetGlobalValue.ToString() & ")!", "error")
            Exit Sub
        End If
        
        ' Update data target
        qry = "UPDATE t_pemeringkatan_target SET " & _
              "target_kuantitatif = " & IIf(String.IsNullOrWhiteSpace(targetKuantitatif), "NULL", "'" & kutip(targetKuantitatif) & "'") & " " & _
              "WHERE id_target = " & hf_id_target.Value
        
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal mengupdate data target!", "error")
            Exit Sub
        End If
        
        ' Hapus data fakultas lama
        qry = "DELETE FROM t_pemeringkatan_target_fakultas WHERE id_target = " & hf_id_target.Value
        ExecuteQuery(qry)
        
        ' Simpan data per fakultas baru
        For Each item As RepeaterItem In rptFakultas.Items
            If item.ItemType = ListItemType.Item OrElse item.ItemType = ListItemType.AlternatingItem Then
                Dim hfKdFakultas As HiddenField = CType(item.FindControl("hf_kd_fakultas"), HiddenField)
                Dim txtFakultasKuantitatif As TextBox = CType(item.FindControl("txt_fakultas_kuantitatif"), TextBox)
                
                Dim fakultasKuanti As String = txtFakultasKuantitatif.Text.Trim()
                
                ' Hanya simpan jika field diisi
                If Not String.IsNullOrWhiteSpace(fakultasKuanti) Then
                    qry = "INSERT INTO t_pemeringkatan_target_fakultas " & _
                          "(id_target, kd_fakultas, target_kuantitatif) " & _
                          "VALUES (" & hf_id_target.Value & ", '" & hfKdFakultas.Value & "', " & _
                          IIf(String.IsNullOrWhiteSpace(fakultasKuanti), "NULL", "'" & kutip(fakultasKuanti) & "'") & ")"
                    ExecuteQuery(qry)
                End If
            End If
        Next
        
        ShowAlert("Data berhasil diupdate!", "success")
        ClearText()
        ViewState.Remove("FakultasTargetData")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Delete Data
    Sub DeleteTargetIndikator()
        ' Delete target fakultas terlebih dahulu (karena foreign key)
        qry = "DELETE FROM t_pemeringkatan_target_fakultas WHERE id_target = " & hf_id_target.Value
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
                                        <div class="col-sm-4">
                                            <div class="form-group">
                                                <label>Tahun Akademik</label>
                                                <asp:DropDownList ID="ddl_filter_thn_akdm" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                        <div class="col-sm-4">
                                            <div class="form-group">
                                                <label>Lembaga Pemeringkatan</label>
                                                <asp:DropDownList ID="ddl_filter_pemeringkatan" runat="server" CssClass="form-control">
                                                </asp:DropDownList>
                                            </div>
                                        </div>
                                        <div class="col-sm-4">
                                            <div class="form-group">
                                                <label>Indikator</label>
                                                <asp:DropDownList ID="ddl_filter_indikator" runat="server" CssClass="form-control">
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
                                    <asp:TemplateField HeaderText="Lembaga Pemeringkatan" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_pemeringkatan" runat="server" Text='<%# Eval("nama_pemeringkatan") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Indikator" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_indikator" runat="server" Text='<%# Eval("nama_indikator") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Target" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_target_kuantitatif" runat="server" Text='<%# If(IsDBNull(Eval("target_kuantitatif")) OrElse String.IsNullOrEmpty(Eval("target_kuantitatif").ToString()), "-", Eval("target_kuantitatif").ToString()) %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="200px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnDetail" runat="server" Text="Detail" CommandName="DetailRow"
                                                CommandArgument='<%# Eval("id_target") %>' CssClass="btn btn-info btn-sm"
                                                Visible='<%# If(IsDBNull(Eval("is_per_fakultas")) OrElse Not CBool(Eval("is_per_fakultas")), False, True) %>' />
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
                                    <label for="ddl_thn_akdm">Tahun Akademik</label>
                                    <asp:DropDownList ID="ddl_thn_akdm" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_pemeringkatan">Lembaga Pemeringkatan</span></label>
                                    <asp:DropDownList ID="ddl_pemeringkatan" runat="server" CssClass="form-control rounded-0" 
                                        AutoPostBack="True" OnSelectedIndexChanged="ddl_pemeringkatan_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddl_indikator">Indikator</label>
                                    <asp:DropDownList ID="ddl_indikator" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-sm-12">
                                <div class="form-group">
                                    <label for="txt_kuantitatif">Target Global</span></label>
                                    <asp:TextBox ID="txt_kuantitatif" runat="server" CssClass="form-control rounded-0" 
                                        placeholder="Masukkan target global" onkeyup="hitungTotalFakultas()" onchange="hitungTotalFakultas()"></asp:TextBox>
                                    <small class="text-muted">
                                        <i class="fa fa-info-circle"></i> 
                                        <strong>Wajib diisi.</strong> Total target fakultas di bawah harus sama persis dengan target global ini.
                                    </small>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Panel untuk Target Per Fakultas -->
                        <asp:Panel ID="pnlFakultas" runat="server" Visible="True">
                            <div class="row">
                                <div class="col-sm-12">
                                    <div class="box box-info">
                                        <div class="box-header with-border">
                                            <h3 class="box-title">Target Per Fakultas</h3>
                                        </div>
                                        <div class="box-body">
                                            <div class="table-responsive">
                                                <table class="table table-bordered table-striped">
                                                    <thead class="bg-primary text-white">
                                                        <tr>
                                                            <th style="width: 50px;" class="text-center">No</th>
                                                            <th>Fakultas</th>
                                                            <th style="width: 250px;">Target</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <asp:Repeater ID="rptFakultas" runat="server">
                                                            <ItemTemplate>
                                                                <tr>
                                                                    <td class="text-center"><%# Container.ItemIndex + 1 %></td>
                                                                    <td>
                                                                        <asp:HiddenField ID="hf_kd_fakultas" runat="server" Value='<%# Eval("kd_fakultas") %>' />
                                                                        <%# Eval("nm_fakultas") %>
                                                                    </td>
                                                                    <td>
                                                                        <asp:TextBox ID="txt_fakultas_kuantitatif" runat="server" 
                                                                            CssClass="form-control rounded-0 fakultas-kuantitatif-input" 
                                                                            placeholder="Target"
                                                                            Text='<%# GetFakultasTarget(Eval("kd_fakultas"), "kuantitatif") %>' 
                                                                            onkeyup="hitungTotalFakultas()" onchange="hitungTotalFakultas()" />
                                                                    </td>
                                                                </tr>
                                                            </ItemTemplate>
                                                        </asp:Repeater>
                                                    </tbody>
                                                    <tfoot>
                                                        <tr class="bg-light">
                                                            <td colspan="2" class="text-right"><strong>Total Target Fakultas:</strong></td>
                                                            <td>
                                                                <div class="form-control rounded-0" id="totalFakultasKuantitatif" style="background-color: #f4f4f4; font-weight: bold;">
                                                                    0
                                                                </div>
                                                            </td>
                                                        </tr>
                                                        <tr id="warningRow" style="display: none;">
                                                            <td colspan="3" class="text-center">
                                                                <div class="alert alert-warning" id="warningMessage" style="margin-bottom: 0;">
                                                                    <i class="fa fa-exclamation-triangle"></i> 
                                                                    <strong>Perhatian:</strong> <span id="warningText"></span>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </tfoot>
                                                </table>
                                            </div>
                                            <small class="text-muted">
                                                <i class="fa fa-info-circle"></i> 
                                                Isi target untuk setiap fakultas. Biarkan kosong jika tidak ada target untuk fakultas tertentu.
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </asp:Panel>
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
            
            <!-- MODAL UNTUK DETAIL TARGET PER FAKULTAS -->
            <div class="modal fade" id="modal-detail-fakultas" tabindex="-1">
                <div class="modal-dialog modal-lg">
                    <div class="modal-content">
                        <div class="modal-header bg-info">
                            <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                            <h4 class="modal-title">
                                <i class="fa fa-list"></i> Detail Target Per Fakultas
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
                                        <th>Fakultas</th>
                                        <th width="200" class="text-center">Target</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptModalFakultas" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="text-center"><%# Container.ItemIndex + 1 %></td>
                                                <td><%# Eval("nm_fakultas") %></td>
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
            <!-- END MODAL UNTUK DETAIL TARGET PER FAKULTAS -->
        </div>
    </section>
</div>

<script type="text/javascript">
    // Prevent form resubmission on browser refresh
    if (window.history.replaceState) {
        window.history.replaceState(null, null, window.location.href);
    }
    
    // Fungsi untuk menghitung total target fakultas secara realtime
    function hitungTotalFakultas() {
        var inputs = document.querySelectorAll('.fakultas-kuantitatif-input');
        var total = 0;
        
        // Loop semua input dan jumlahkan nilainya
        inputs.forEach(function(input) {
            var value = parseFloat(input.value) || 0;
            total += value;
        });
        
        // Update display total
        var totalDisplay = document.getElementById('totalFakultasKuantitatif');
        if (totalDisplay) {
            totalDisplay.textContent = total.toFixed(2);
        }
        
        // Ambil target global
        var targetGlobalInput = document.getElementById('<%= txt_kuantitatif.ClientID %>');
        var targetGlobal = parseFloat(targetGlobalInput.value) || 0;
        
        // Tampilkan peringatan jika total tidak sama dengan target global
        var warningRow = document.getElementById('warningRow');
        var warningText = document.getElementById('warningText');
        var warningMessage = document.getElementById('warningMessage');
        
        if (targetGlobal > 0 && total !== targetGlobal) {
            warningRow.style.display = '';
            totalDisplay.style.backgroundColor = '#fcf8e3';
            totalDisplay.style.color = '#8a6d3b';
            totalDisplay.style.borderColor = '#faebcc';
            
            var selisih = Math.abs(total - targetGlobal);
            if (total > targetGlobal) {
                warningText.textContent = 'Total target fakultas (' + total.toFixed(2) + ') melebihi target global (' + targetGlobal.toFixed(2) + ') sebesar ' + selisih.toFixed(2) + '. Silakan kurangi!';
                warningMessage.className = 'alert alert-danger';
            } else if (total < targetGlobal) {
                warningText.textContent = 'Total target fakultas (' + total.toFixed(2) + ') masih kurang dari target global (' + targetGlobal.toFixed(2) + ') sebesar ' + selisih.toFixed(2) + '. Silakan tambahkan!';
                warningMessage.className = 'alert alert-warning';
            }
        } else if (targetGlobal > 0 && total === targetGlobal) {
            warningRow.style.display = '';
            totalDisplay.style.backgroundColor = '#dff0d8';
            totalDisplay.style.color = '#3c763d';
            totalDisplay.style.borderColor = '#d6e9c6';
            warningText.textContent = 'Total target fakultas sudah sesuai dengan target global!';
            warningMessage.className = 'alert alert-success';
        } else {
            warningRow.style.display = 'none';
            totalDisplay.style.backgroundColor = '#f4f4f4';
            totalDisplay.style.color = '#000';
            totalDisplay.style.borderColor = '#ccc';
        }
    }
    
    // Jalankan perhitungan saat halaman dimuat (untuk mode edit)
    window.addEventListener('load', function() {
        hitungTotalFakultas();
    });
    
    // Jalankan perhitungan saat DOM ready
    document.addEventListener('DOMContentLoaded', function() {
        hitungTotalFakultas();
    });
</script>