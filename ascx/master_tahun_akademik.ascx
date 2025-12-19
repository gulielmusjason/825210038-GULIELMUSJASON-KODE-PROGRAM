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
            NilaiAwal()
            PopulateTahunAkademikDropdown()
        End If
    End Sub
    
    ' Populate Dropdown Tahun Akademik
    Sub PopulateTahunAkademikDropdown()
        ddl_thn_akdm.Items.Clear()
        ddl_thn_akdm.Items.Add(New ListItem("-- Pilih Tahun Akademik --", ""))
        
        ' Get existing tahun akademik from database
        qry = "SELECT DISTINCT id_waktu FROM dim_waktu WHERE id_waktu IS NOT NULL ORDER BY id_waktu DESC"
        isidatapemer(qry, "getdimwaktutahun")
        tutuppemer()
        
        Dim existingTahunMaster As New List(Of String)()
        qry = "SELECT thn_akdm FROM t_master_tahun_akademik"
        isidatapemer(qry, "getexistingtahun")
        tutuppemer()
        
        For Each row As DataRow In dtlistpemer.Rows
            existingTahunMaster.Add(row("thn_akdm").ToString())
        Next
        dtlistpemer.Clear()
        
        ' Populate dropdown dengan tahun dari dim_waktu yang belum ada di master
        qry = "SELECT DISTINCT id_waktu FROM dim_waktu WHERE id_waktu IS NOT NULL ORDER BY id_waktu DESC"
        isidatapemer(qry, "getdimwaktutahun")
        tutuppemer()
        
        For Each row As DataRow In dtlistpemer.Rows
            Dim tahun As String = row("id_waktu").ToString()
            If Not existingTahunMaster.Contains(tahun) Then
                ddl_thn_akdm.Items.Add(New ListItem(tahun, tahun))
            End If
        Next
        dtlistpemer.Clear()
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        qry = "SELECT * FROM t_master_tahun_akademik ORDER BY thn_akdm DESC"

        isidatapemer(qry, "getdtMaster")
        tutuppemer()

        dtMaster.DataSource = dtlistpemer
        dtMaster.DataBind()
        dtMaster.Visible = True
        dtlistpemer.Clear()
        UpdatePageInfo()
    End Sub

    ' Add New Data
    Sub btnTambah_Click(sender As Object, e As EventArgs)
        lblTambahRemark.Text = "Tambah Tahun Akademik"
        btnTambahSimpan.Text = "Simpan"
        ClearText()
        ddl_thn_akdm.Enabled = True
        PopulateTahunAkademikDropdown()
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
        ddl_thn_akdm.SelectedIndex = 0
        txt_tgl_mulai.Text = ""
        txt_tgl_selesai.Text = ""
    End Sub

    ' Back to List
    Sub btnKembali_Click(sender As Object, e As EventArgs)
        ClearText()
        pnlLs.Visible = True
        pnlTambah.Visible = False
    End Sub

    ' Save or Update Data
    Sub btnTambahSimpan_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(ddl_thn_akdm.SelectedValue) Then
            ShowAlert("Tahun akademik tidak boleh kosong!", "error")
            Exit Sub
        End If

        If String.IsNullOrWhiteSpace(txt_tgl_mulai.Text) Then
            ShowAlert("Tanggal mulai tidak boleh kosong!", "error")
            Exit Sub
        End If

        If String.IsNullOrWhiteSpace(txt_tgl_selesai.Text) Then
            ShowAlert("Tanggal selesai tidak boleh kosong!", "error")
            Exit Sub
        End If

        Select Case btnTambahSimpan.Text
            Case "Simpan"
                ' Cek apakah tahun akademik sudah ada
                If CekTahunAkademikExists(ddl_thn_akdm.SelectedValue) Then
                    ShowAlert("Tahun akademik " & ddl_thn_akdm.SelectedValue & " sudah ada!", "error")
                    Exit Sub
                End If
                CreateTahunAkademik()
            Case "Update"
                UpdateTahunAkademik()
        End Select
    End Sub
    
    ' Cek apakah tahun akademik sudah ada
    Function CekTahunAkademikExists(thnAkdm As String) As Boolean
        qry = "SELECT COUNT(*) as jml FROM t_master_tahun_akademik WHERE thn_akdm='" & thnAkdm & "'"
        isidatapemer(qry, "cektahunakademik")
        tutuppemer()
        
        Dim exists As Boolean = False
        If dtlistpemer.Rows.Count > 0 AndAlso Convert.ToInt32(dtlistpemer(0)("jml")) > 0 Then
            exists = True
        End If
        dtlistpemer.Clear()
        Return exists
    End Function

    ' Handle Row Commands
    Sub dtMaster_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim thnAkdm As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            Case "EditRow"
                idCRUD.Value = thnAkdm
                EditPanel()
            Case "DeleteRow"
                operasi.Value = "Delete"
                lblinfomodal.Text = "Apakah anda yakin ingin menghapus tahun akademik?"
                idCRUD.Value = thnAkdm
                ShowModal()
        End Select
    End Sub

    ' Edit Data
    Sub EditPanel()
        lblTambahRemark.Text = "Edit Tahun Akademik"
        btnTambahSimpan.Text = "Update"
        qry = "SELECT * FROM t_master_tahun_akademik WHERE thn_akdm='" & idCRUD.Value & "'"

        isidatapemer(qry, "cekdatatahunakademik")
        tutuppemer()

        hf_thn_akdm.Value = dtlistpemer(0)("thn_akdm")
        Dim currentThnAkdm As String = dtlistpemer(0)("thn_akdm")
        
        ' Populate dropdown dan tambahkan tahun akademik yang sedang diedit
        ddl_thn_akdm.Items.Clear()
        ddl_thn_akdm.Items.Add(New ListItem(currentThnAkdm, currentThnAkdm))
        ddl_thn_akdm.SelectedValue = currentThnAkdm
        
        txt_tgl_mulai.Text = dtlistpemer(0)("tgl_mulai")
        txt_tgl_selesai.Text = dtlistpemer(0)("tgl_selesai")

        ddl_thn_akdm.Enabled = False ' Disable dropdown saat edit
        dtlistpemer.Clear()
        pnlLs.Visible = False
        pnlTambah.Visible = True
    End Sub

    ' Create New Data
    Sub CreateTahunAkademik()
        qry = "INSERT INTO t_master_tahun_akademik(thn_akdm, tgl_mulai, tgl_selesai) " & _
            "VALUES('" & ddl_thn_akdm.SelectedValue.Trim() & "', '" & txt_tgl_mulai.Text & "', '" & txt_tgl_selesai.Text & "')"

        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menyimpan data!", "error")
            Exit Sub
        End If

        ShowAlert("Data berhasil disimpan!", "success")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Update Existing Data
    Sub UpdateTahunAkademik()
        qry = "UPDATE t_master_tahun_akademik SET " & _
            "tgl_mulai = '" & txt_tgl_mulai.Text & "', " & _
            "tgl_selesai = '" & txt_tgl_selesai.Text & "' " & _
            "WHERE thn_akdm = '" & hf_thn_akdm.Value & "'"

        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal mengupdate data!", "error")
            Exit Sub
        End If
        ShowAlert("Data berhasil diupdate!", "success")
        NilaiAwal()
        pnlTambah.Visible = False
        pnlLs.Visible = True
    End Sub

    ' Delete Data
    Sub DeleteTahunAkademik()
        qry = "DELETE FROM t_master_tahun_akademik WHERE thn_akdm = '" & idCRUD.Value & "'"
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menghapus data!", "error")
            Exit Sub
        End If
        ShowAlert("Data berhasil dihapus!", "success")
        NilaiAwal()
    End Sub

    ' Accept Modal Confirmation
    Sub btnAccept_Click()
        Select Case operasi.Value
            Case "Delete"
                DeleteTahunAkademik()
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
            MASTER TAHUN AKADEMIK
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Tahun Akademik</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Tahun Akademik
                        </h3>
                    </div>
                    <div class="box-body">
                        <div class="row pb-3">
                            <div class="col-sm-12 text-right">
                                <asp:Button ID="btnTambah" runat="server" Text="Tambah Data" CssClass="btn btn-success"
                                    OnClick="btntambah_click"/>
                            </div>
                        </div>
                        <div class="row" style="margin-top:20px;">
                            <div id="pageInfo" runat="server" class="col-sm-12 text-muted"> </div>
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtMaster" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" DataKeyField="thn_akdm" AllowPaging="True" PageSize="10"
                                OnPageIndexChanging="dtMaster_PageIndexChanged" PagerStyle-CssClass="customPager"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc"
                                HeaderStyle-ForeColor="white" OnRowCommand="dtMaster_RowCommand" EmptyDataText="Tidak ada data tersedia">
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
                                    <asp:TemplateField HeaderText="Tanggal Mulai" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_tgl_mulai" runat="server" Text='<%# If(IsDBNull(Eval("tgl_mulai")) OrElse Eval("tgl_mulai") Is Nothing, "-", Format(CDate(Eval("tgl_mulai")), "dd/MM/yyyy")) %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Tanggal Selesai" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_tgl_selesai" runat="server" Text='<%# If(IsDBNull(Eval("tgl_selesai")) OrElse Eval("tgl_selesai") Is Nothing, "-", Format(CDate(Eval("tgl_selesai")), "dd/MM/yyyy")) %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditRow"
                                                CommandArgument='<%# Eval("thn_akdm") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnDelete" runat="server" Text="Hapus" CommandName="DeleteRow"
                                                CommandArgument='<%# Eval("thn_akdm") %>' CssClass="btn btn-danger btn-sm" />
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
                <asp:HiddenField ID="idCRUD" runat="server" />
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            <asp:Label ID="lblTambahRemark" runat="server" Text="Tambah Tahun Akademik"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                        <asp:HiddenField ID="hf_thn_akdm" runat="server" Value="" />
                        
                        <asp:Button ID="btnTambahBatal" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembali_Click"/>
                        <br><br>
                        
                        <div class="row">
                            <div class="col-sm-3">
                                <div class="form-group">
                                    <label for="ddl_thn_akdm">Tahun Akademik</label>
                                    <asp:DropDownList ID="ddl_thn_akdm" runat="server" CssClass="form-control rounded-0">
                                    </asp:DropDownList>
                                    <small class="text-muted">Format: YYYYS (Contoh: 20241 untuk 2024 Ganjil, 20242 untuk 2024 Genap)</small>
                                </div>
                            </div>
                            <div class="col-sm-3">
                                <div class="form-group">
                                    <label for="txt_tgl_mulai">Tanggal Mulai</label>
                                    <asp:TextBox ID="txt_tgl_mulai" runat="server" Text="" TextMode="Date"
                                        CssClass="form-control rounded-0">
                                    </asp:TextBox>
                                </div>
                            </div>
                            <div class="col-sm-3">
                                <div class="form-group">
                                    <label for="txt_tgl_selesai">Tanggal Selesai</label>
                                    <asp:TextBox ID="txt_tgl_selesai" runat="server" Text="" TextMode="Date"
                                        CssClass="form-control rounded-0">
                                    </asp:TextBox>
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
</script>