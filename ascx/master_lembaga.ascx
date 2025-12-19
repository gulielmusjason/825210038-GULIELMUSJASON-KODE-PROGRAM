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
            pnlKelolaIndikator.Visible = False
            NilaiAwal()
        End If
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        qry = If(String.IsNullOrEmpty(txtSearchPemeringkatan.Text),
                 "SELECT * FROM t_master_pemeringkatan",
                 "SELECT * FROM t_master_pemeringkatan WHERE nama_pemeringkatan LIKE '" & Trim(kutip(txtSearchPemeringkatan.Text)) & "%'")

        isidatapemer(qry, "getdtpemer")
        tutuppemer()

        dtMaster.DataSource = dtlistpemer
        dtMaster.DataBind()
        dtMaster.Visible = True
        dtlistpemer.Clear()
        UpdatePageInfo()
    End Sub

    Sub LoadIndikator()
        qry = If(String.IsNullOrEmpty(txtSearchIndikator.Text),
                 "SELECT b.id_indikator, b.nama_indikator, " & _
                 "CASE WHEN a.id_pemeringkatan IS NOT NULL THEN 1 ELSE 0 END AS status_indikator " & _
                 "FROM t_master_indikator b " & _
                 "LEFT JOIN t_pemeringkatan_indikator a " & _
                 "ON b.id_indikator = a.id_indikator " & _
                 "AND a.id_pemeringkatan = '" & idCRUD.Value & "'",
                 "SELECT b.id_indikator, b.nama_indikator, " & _
                 "CASE WHEN a.id_pemeringkatan IS NOT NULL THEN 1 ELSE 0 END AS status_indikator " & _
                 "FROM t_master_indikator b " & _
                 "LEFT JOIN t_pemeringkatan_indikator a " & _
                 "ON b.id_indikator = a.id_indikator " & _
                 "AND a.id_pemeringkatan = '" & idCRUD.Value & "' " & _
                 "WHERE b.nama_indikator LIKE '" & Trim(kutip(txtSearchIndikator.Text)) & "%'")

        isidatapemer(qry, "getdtindikator")
        tutuppemer()

        dtIndikator.DataSource = dtlistpemer
        dtIndikator.DataBind()
        dtIndikator.Visible = True
        dtlistpemer.Clear()

        Dim semuaChecked As Boolean = True
        For Each row As GridViewRow In dtIndikator.Rows
            Dim chk As CheckBox = TryCast(row.FindControl("chkStatusIndikator"), CheckBox)
            If chk IsNot Nothing AndAlso chk.Checked = False Then
                semuaChecked = False
                Exit For
            End If
        Next

        Dim chkHeader As CheckBox = TryCast(dtIndikator.HeaderRow.FindControl("chkSelectAll"), CheckBox)
        If chkHeader IsNot Nothing Then
            chkHeader.Checked = semuaChecked
        End If
    End Sub


    ' Clear Search
    Sub btnClearSearch_Click()
        txtSearchPemeringkatan.Text = ""
        NilaiAwal()
    End Sub

    Sub btnClearSearchIndikator_Click()
        txtSearchIndikator.Text = ""
        LoadIndikator()
    End Sub

    ' Add New Data
    Sub btnTambah_Click()
        lblTambahRemark.Text = "Tambah Lembaga Pemeringkatan"
        btnTambahSimpan.Text = "Simpan"
        ClearText()
        pnlLs.Visible = False
        pnlTambah.Visible = True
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

    ' Clear Form Fields
    Sub ClearText()
        txt_isi_nama_pemeringkatan.Text = ""
        txt_isi_nama_url.Text = ""
        ddlStatus.SelectedValue = "1"
        hfOldImage.Value = ""
        imgPreview.ImageUrl = "/dashboard_pemeringkatan/images/image_preview.png"
    End Sub

    Sub ClearTextIndikator()
        txtSearchIndikator.Text = ""
    End Sub

    ' Back to List
    Sub btnKembali_Click()
        ClearText()
        pnlLs.Visible = True
        pnlKelolaIndikator.Visible = False
        pnlTambah.Visible = False
    End Sub

    Sub btnKembaliIndikator_Click()
        ClearTextIndikator()
        btnEditIndikator.Text = "Edit"
        btnSimpanIndikator.Visible = False
        pnlLs.Visible = True
        pnlKelolaIndikator.Visible = False
        pnlTambah.Visible = False
    End Sub

    Sub btnEditIndikator_Click()
        If btnEditIndikator.Text = "Edit" Then
            btnEditIndikator.Text = "Batal"
            btnSimpanIndikator.Visible = True
            For Each row As GridViewRow In dtIndikator.Rows
                Dim chk As CheckBox = TryCast(row.FindControl("chkStatusIndikator"), CheckBox)
                Dim chkSelectAll As CheckBox = TryCast(dtIndikator.HeaderRow.FindControl("chkSelectAll"), CheckBox)
                If chk IsNot Nothing Then
                    chkSelectAll.Enabled = True
                    chk.Enabled = True
                End If
            Next
        Else
            btnEditIndikator.Text = "Edit"
            btnSimpanIndikator.Visible = False
            LoadIndikator()
            For Each row As GridViewRow In dtIndikator.Rows
                Dim chk As CheckBox = TryCast(row.FindControl("chkStatusIndikator"), CheckBox)
                Dim chkSelectAll As CheckBox = TryCast(dtIndikator.HeaderRow.FindControl("chkSelectAll"), CheckBox)
                If chk IsNot Nothing Then
                    chkSelectAll.Enabled = False
                    chk.Enabled = False
                End If
            Next
        End If
    End Sub


    Sub btnSimpanIndikator_Click()
         Dim updatedIndikators As New List(Of String)()

        For i As Integer = 0 To dtIndikator.Rows.Count - 1
            Dim row As GridViewRow = dtIndikator.Rows(i)
            Dim chk As CheckBox = TryCast(row.FindControl("chkStatusIndikator"), CheckBox)

            If chk IsNot Nothing AndAlso chk.Checked Then
                Dim id As String = dtIndikator.DataKeys(i).Value.ToString()
                updatedIndikators.Add(id)
            End If
        Next

        Dim success As Boolean = False
        qry = "DELETE FROM t_pemeringkatan_indikator WHERE id_pemeringkatan = '" & idCRUD.Value & "'"
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menghapus data!", "error")
            Exit Sub
        End If

        For Each idIn As String In updatedIndikators
            qry = "INSERT INTO t_pemeringkatan_indikator (id_pemeringkatan, id_indikator) " & _
                "VALUES ('" & idCRUD.Value & "', '" & idIn & "')"
            If Not ExecuteQuery(qry) Then
                ShowAlert("Indikator gagak disimpan!", "error")
                Exit Sub
            End If
        Next
        ShowAlert("Indikator berhasil disimpan!", "success")

        LoadIndikator()
        btnEditIndikator.Text = "Edit"
        btnSimpanIndikator.Visible = False
    End Sub

    ' Upload Image
    Function UploadImage() As String
        If fuLogo.HasFile Then
            Dim fileName As String = fuLogo.FileName
            Dim fileExtension As String = Path.GetExtension(fileName).ToLower()
            Dim allowedExtensions As String() = {".jpg", ".jpeg", ".png"}

            If String.IsNullOrEmpty(fileName) Then
                ShowAlert("Silakan pilih file untuk diupload!", "error")
                Return ""
            End If

            If Not allowedExtensions.Contains(fileExtension) Then
                ShowAlert("Format file tidak didukung! Gunakan JPG, JPEG, PNG", "error")
                Return ""
            End If

            If fuLogo.PostedFile.ContentLength > 2097152 Then
                ShowAlert("Ukuran file terlalu besar! Maksimal 2MB", "error")
                Return ""
            End If

            Dim idValue As String = If(String.IsNullOrEmpty(idCRUD.Value), "new", idCRUD.Value)
            Dim newFileName As String = "pemeringkatan_" & idValue & "_" & DateTime.Now.ToString("yyyyMMddHHmmss") & fileExtension
            Dim uploadPath As String = Server.MapPath("/dashboard_pemeringkatan/images/menu_images/")

            If Not Directory.Exists(uploadPath) Then
                Directory.CreateDirectory(uploadPath)
            End If

            fuLogo.SaveAs(uploadPath & newFileName)
            Return newFileName
        End If
        Return ""
    End Function

    ' Delete Old Image
    Sub DeleteOldImage(imageName As String)
        If Not String.IsNullOrEmpty(imageName) Then
            Dim imagePath As String = Server.MapPath("/dashboard_pemeringkatan/images/menu_images/" & imageName)
            If File.Exists(imagePath) Then
                File.Delete(imagePath)
            End If
        End If
    End Sub

    ' Check if nama_url is unique
    Function IsNamaUrlUnique(namaUrl As String, Optional excludeId As String = "") As Boolean
        If String.IsNullOrWhiteSpace(namaUrl) Then
            Return True
        End If

        Dim checkQry As String = "SELECT COUNT(*) as jumlah FROM t_master_pemeringkatan WHERE nama_url = '" & namaUrl.Trim().Replace("'", "''") & "'"
        
        If Not String.IsNullOrEmpty(excludeId) Then
            checkQry &= " AND id_pemeringkatan != '" & excludeId & "'"
        End If

        isidatapemer(checkQry, "checkunique")
        tutuppemer()

        Dim count As Integer = If(dtlistpemer.Rows.Count > 0, Convert.ToInt32(dtlistpemer(0)("jumlah")), 0)
        dtlistpemer.Clear()

        Return count = 0
    End Function

    ' Save or Update Data
    Sub btnTambahSimpan_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(txt_isi_nama_pemeringkatan.Text) Then
            ShowAlert("Nama pemeringkatan tidak boleh kosong!", "error")
            Exit Sub
        End If

        Select Case btnTambahSimpan.Text
            Case "Simpan"
                CreatePemeringkatan()
            Case "Update"
                UpdatePemeringkatan()
        End Select
    End Sub

    ' Handle Row Commands
    Sub dtMaster_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim idPemeringkatan As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            Case "IndikatorRow"
                idCRUD.Value = idPemeringkatan
                KelolaIndikatorPanel()
            Case "EditRow"
                idCRUD.Value = idPemeringkatan
                EditPanel()
            Case "DeleteRow"
                operasi.Value = "Delete"
                lblinfomodal.Text = "Apakah anda yakin ingin menghapus lembaga pemeringkatan?"
                idCRUD.Value = idPemeringkatan
                ShowModal()
        End Select
    End Sub

    Sub dtIndikator_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim idIndikator As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            
        End Select
    End Sub

    ' Edit Data
    Sub EditPanel()
        lblTambahRemark.Text = "Edit Lembaga Pemeringkatan"
        btnTambahSimpan.Text = "Update"
        qry = "SELECT * FROM t_master_pemeringkatan WHERE id_pemeringkatan='" & idCRUD.Value & "'"

        isidatapemer(qry, "cekdatapemeringkatan")
        tutuppemer()

        idCRUD.Value = dtlistpemer(0)("id_pemeringkatan")
        txt_isi_nama_pemeringkatan.Text = dtlistpemer(0)("nama_pemeringkatan")
        txt_isi_nama_url.Text = If(IsDBNull(dtlistpemer(0)("nama_url")), "", dtlistpemer(0)("nama_url"))
        ddlStatus.SelectedValue = dtlistpemer(0)("aktif")

        If Not IsDBNull(dtlistpemer(0)("menu_image")) AndAlso Not String.IsNullOrEmpty(dtlistpemer(0)("menu_image")) Then
            hfOldImage.Value = dtlistpemer(0)("menu_image")
            imgPreview.ImageUrl = "../images/menu_images/" & dtlistpemer(0)("menu_image")
        End If

        dtlistpemer.Clear()
        pnlLs.Visible = False
        pnlTambah.Visible = True
    End Sub

    Sub KelolaIndikatorPanel()
        pnlLs.Visible = False
        pnlKelolaIndikator.Visible = True

        qry = "SELECT nama_pemeringkatan FROM t_master_pemeringkatan WHERE id_pemeringkatan='" & idCRUD.Value & "'"
        isidatapemer(qry, "getNamaPemeringkatan")
        tutuppemer()

        If dtlistpemer.Rows.Count > 0 Then
            lblKelolaIndikator.Text = "Kelola Indikator Pemeringkatan - " & dtlistpemer(0)("nama_pemeringkatan")
        End If
        dtlistpemer.Clear()
        LoadIndikator()
    End Sub

    ' Create New Data
    Sub CreatePemeringkatan()
        If Not fuLogo.HasFile Then
            ShowAlert("Silakan pilih file logo untuk diupload!", "error")
            Exit Sub
        End If

        If Not IsNamaUrlUnique(txt_isi_nama_url.Text) Then
            ShowAlert("Nama URL sudah digunakan! Silakan gunakan nama URL yang lain.", "error")
            Exit Sub
        End If

        Dim imageName As String = UploadImage()

        qry = "INSERT INTO t_master_pemeringkatan(nama_pemeringkatan, menu_image, nama_url, aktif) " & _
              "VALUES('" & txt_isi_nama_pemeringkatan.Text.Trim().Replace("'", "''") & "', " & _
              "'" & imageName & "', " & _
              "'" & txt_isi_nama_url.Text.Trim().Replace("'", "''") & "', " & _
              "'" & ddlStatus.SelectedValue & "')"

        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menyimpan data!", "error")
            Exit Sub
        End If
        ShowAlert("Data berhasil disimpan!", "success")
        pnlTambah.Visible = False
        pnlLs.Visible = True
        NilaiAwal()
    End Sub

    ' Update Existing Data
    Sub UpdatePemeringkatan()
        Dim imageName As String = hfOldImage.Value

        If Not IsNamaUrlUnique(txt_isi_nama_url.Text, idCRUD.Value) Then
            ShowAlert("Nama URL sudah digunakan! Silakan gunakan nama URL yang lain.", "error")
            Exit Sub
        End If

        If fuLogo.HasFile Then
            Dim newImageName As String = UploadImage()
            If String.IsNullOrEmpty(newImageName) Then Exit Sub
            DeleteOldImage(hfOldImage.Value)
            imageName = newImageName
        End If

        qry = "UPDATE t_master_pemeringkatan SET " & _
              "nama_pemeringkatan = '" & txt_isi_nama_pemeringkatan.Text.Trim().Replace("'", "''") & "', " & _
              "menu_image = '" & imageName & "', " & _
              "nama_url = '" & txt_isi_nama_url.Text.Trim().Replace("'", "''") & "', " & _
              "aktif = '" & ddlStatus.SelectedValue & "' " & _
              "WHERE id_pemeringkatan = '" & idCRUD.Value & "'"

        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal mengupdate data!", "error")
            Exit Sub
        End If
        ShowAlert("Data berhasil diupdate!", "success")
        pnlTambah.Visible = False
        pnlLs.Visible = True
        NilaiAwal()
    End Sub

    ' Delete Data
    Sub DeletePemeringkatan()
        qry = "SELECT menu_image FROM t_master_pemeringkatan WHERE id_pemeringkatan = '" & idCRUD.Value & "'"
        isidatapemer(qry, "getimage")
        tutuppemer()

        Dim imageName As String = If(dtlistpemer.Rows.Count > 0 AndAlso Not IsDBNull(dtlistpemer.Rows(0)("menu_image")), dtlistpemer.Rows(0)("menu_image").ToString(), "")

        qry = "DELETE FROM t_master_pemeringkatan WHERE id_pemeringkatan = '" & idCRUD.Value & "'"

        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menghapus data!", "error")
            Exit Sub
        End If

        dtlistpemer.Clear()
        DeleteOldImage(imageName)
        ShowAlert("Data berhasil dihapus!", "success")
        NilaiAwal()
    End Sub

    ' Accept Modal Confirmation
    Sub btnAccept_Click()
        Select Case operasi.Value
            Case "Delete"
                DeletePemeringkatan()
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
    
</style>

<div class="content-wrapper">
    <section class="content-header" style="margin-top:20px;">
        <h1>
            MASTER LEMBAGA PEMERINGKATAN
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Lembaga Pemeringkatan</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
        <asp:HiddenField ID="idCRUD" runat="server" />
        <asp:HiddenField ID="idIndikatorCRUD" runat="server" />
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Lembaga Pemeringkatan
                        </h3>
                    </div>
                    <div class="box-body">
                        <div class="row pb-3">
                            <div class="col-sm-4">
                                <div class="input-group">
                                    <asp:Textbox id="txtSearchPemeringkatan" placeholder="Nama Lembaga Pemeringkatan" CssClass="form-control"
                                        runat="server">
                                    </asp:Textbox>
                                    <span class="input-group-btn">
                                        <asp:Button id="btnClearSearch" runat="server" OnClick="btnClearSearch_Click"
                                            Text="X" CssClass="btn btn-default btn-flat"></asp:Button>
                                        <asp:Button id="btnsearchmhs" runat="server" OnClick="NilaiAwal"
                                            Text="Cari" CssClass="btn btn-flat" style="background-color: #3c8dbc; color: white; border-color: #3c8dbc;"></asp:Button>
                                    </span>
                                </div>
                            </div>
                            <div class="col-sm-8 text-right">
                                <asp:Button ID="btnTambah" runat="server" Text="Tambah Data" CssClass="btn btn-success"
                                    OnClick="btntambah_click"/>
                            </div>
                        </div>
                        <div class="row" style="margin-top:20px;">
                            <div id="pageInfo" runat="server" class="col-sm-12 text-muted"> </div>
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtMaster" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" DataKeyField="id_pemeringkatan" AllowPaging="True" PageSize="10"
                                OnPageIndexChanging="dtMaster_PageIndexChanged" PagerStyle-CssClass="customPager"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc"
                                HeaderStyle-ForeColor="white" OnRowCommand="dtMaster_RowCommand">
                                <Columns>
                                    <asp:TemplateField HeaderText="No" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_no" runat="server" Text='<%# Container.DataItemIndex + 1 %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Logo" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <asp:Image ID="img_logo" runat="server" 
                                                ImageUrl='<%# "../images/menu_images/" & Eval("menu_image") %>'
                                                Height="60px" CssClass="img-thumbnail" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama Pemeringkatan" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama_pemeringkatan" runat="server" Text='<%# Eval("nama_pemeringkatan") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama URL" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama_url" runat="server" Text='<%# Eval("nama_url") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Status" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" ItemStyle-Width="100px" HeaderStyle-Width="100px">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_status" runat="server" 
                                                Text='<%# If(Eval("aktif") = "1", "Aktif", "Tidak Aktif") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="250px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnKelolaIndikator" runat="server" Text="Kelola Indikator" CommandName="IndikatorRow"
                                                CommandArgument='<%# Eval("id_pemeringkatan") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditRow"
                                                CommandArgument='<%# Eval("id_pemeringkatan") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnDelete" runat="server" Text="Hapus" CommandName="DeleteRow"
                                                CommandArgument='<%# Eval("id_pemeringkatan") %>' CssClass="btn btn-danger btn-sm" />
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
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            <asp:Label ID="lblTambahRemark" runat="server" Text="Tambah Lembaga Pemeringkatan"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                        <asp:HiddenField ID="hfOldImage" runat="server" Value="" />
                        
                        <asp:Button ID="btnTambahBatal" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembali_Click"/>
                        <br><br>
                        
                        <div class="row">
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="txt_isi_nama_pemeringkatan">Nama Pemeringkatan</label>
                                    <asp:TextBox ID="txt_isi_nama_pemeringkatan" runat="server" Text="" MaxLength="100"
                                        CssClass="form-control rounded-0">
                                    </asp:TextBox>
                                </div>
                            </div>
                            
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="txt_isi_nama_url">Nama URL</label>
                                    <asp:TextBox ID="txt_isi_nama_url" runat="server" Text="" MaxLength="50"
                                        CssClass="form-control rounded-0">
                                    </asp:TextBox>
                                </div>
                            </div>
                            
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="ddlStatus">Status</label>
                                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control">
                                        <asp:ListItem Value="1" Text="Aktif" />
                                        <asp:ListItem Value="0" Text="Tidak Aktif" />
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-sm-6">
                                <div class="form-group">
                                    <label for="fuLogo">Logo</label>
                                    <asp:FileUpload ID="fuLogo" runat="server" CssClass="form-control" 
                                        OnChange="previewImage(this)" 
                                        accept=".jpg,.jpeg,.png" />
                                    <small class="form-text text-muted">Format: JPG, JPEG, PNG. Maksimal 2MB</small>
                                </div>
                                <div class="form-group">
                                    <asp:Image ID="imgPreview" runat="server" Height="100px" CssClass="img-thumbnail" 
                                        ImageUrl="/dashboard_pemeringkatan/images/image_preview.png" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="box-footer">
                        <asp:Button ID="btnTambahSimpan" runat="server" Text="Simpan" CssClass="btn btn-success" 
                            OnClick="btnTambahSimpan_Click"/>
                    </div>
                </div>
            </asp:Panel>
            <asp:Panel ID="pnlKelolaIndikator" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            <asp:Label ID="lblKelolaIndikator" runat="server"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                    <asp:Button ID="btnKembaliIndikator" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembaliIndikator_Click"/>
                        <br><br>
                        <div class="row pb-3">
                            <div class="col-sm-4">
                                <div class="input-group">
                                    <asp:Textbox id="txtSearchIndikator" placeholder="Nama Indikator" CssClass="form-control"
                                        runat="server">
                                    </asp:Textbox>
                                    <span class="input-group-btn">
                                        <asp:Button id="btnClearSearchIndikator" runat="server" OnClick="btnClearSearchIndikator_Click"
                                            Text="X" CssClass="btn btn-default btn-flat"></asp:Button>
                                        <asp:Button id="btnSearchIndikator" runat="server" OnClick="LoadIndikator"
                                            Text="Cari" CssClass="btn btn-flat" style="background-color: #3c8dbc; color: white; border-color: #3c8dbc;"></asp:Button>
                                    </span>
                                </div>
                            </div>
                        </div>
                        <div class="row" style="margin-top:20px;">
                            <div class="col-sm-12 text-right" style="margin-bottom:10px;">
                                <asp:Button ID="btnEditIndikator" runat="server" Text="Edit" OnClick ="btnEditIndikator_Click"
                                    CssClass="btn btn-warning" />
                                <asp:Button ID="btnSimpanIndikator" runat="server" Text="Simpan Indikator" CssClass="btn btn-success"
                                    OnClick="btnSimpanIndikator_Click" Visible="false" />
                            </div>
                            
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtIndikator" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" DataKeyNames="id_indikator"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc"
                                HeaderStyle-ForeColor="white" OnRowCommand="dtIndikator_RowCommand" EmptyDataText="Tidak ada data tersedia">
                                <Columns>
                                    <asp:TemplateField HeaderText="No" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_no" runat="server" Text='<%# Container.DataItemIndex + 1 %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama Indikator" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama_indikator" runat="server" Text='<%# Eval("nama_indikator") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="100px" HeaderStyle-CssClass="text-center">
                                        <HeaderTemplate>
                                            <asp:CheckBox ID="chkSelectAll" runat="server" 
                                                onclick="toggleAll(this)" CssClass="form-check-input" Enabled="false"/>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkStatusIndikator" runat="server"
                                                Checked='<%# Eval("status_indikator") = 1 %>'
                                                Enabled="false" CssClass="form-check-input"
                                                onclick="updateSelectAll()" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
            <asp:HiddenField ID="operasi" runat="server" />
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
        </div>
    </section>
</div>

<script type="text/javascript">
    if (window.history.replaceState) {
        window.history.replaceState(null, null, window.location.href);
    }

    function toggleAll(source) {
        var checkboxes = document.querySelectorAll('[id*="chkStatusIndikator"]');
        for (var i = 0; i < checkboxes.length; i++) {
            checkboxes[i].checked = source.checked;
        }
    }

    function updateSelectAll() {
        var checkboxes = document.querySelectorAll('[id*="chkStatusIndikator"]');
        var allChecked = true;
        for (var i = 0; i < checkboxes.length; i++) {
            if (!checkboxes[i].checked) {
                allChecked = false;
                break;
            }
        }
        document.querySelector('[id*="chkSelectAll"]').checked = allChecked;
    }

    function previewImage(input) {
        if (input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function (e) {
                var imgPreview = document.getElementById('<%= imgPreview.ClientID %>');
                imgPreview.src = e.target.result;
                imgPreview.style.display = 'block';
            };
            reader.readAsDataURL(input.files[0]);
        }
    }
</script>