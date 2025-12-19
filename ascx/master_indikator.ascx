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
        End If
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        qry = If(String.IsNullOrEmpty(txtsearchmhs.Text),
                 "SELECT * FROM t_master_indikator",
                 "SELECT * FROM t_master_indikator WHERE nama_indikator LIKE '" & Trim(kutip(txtsearchmhs.Text)) & "%'")

        isidatapemer(qry, "getdtMaster")
        tutuppemer()

        dtMaster.DataSource = dtlistpemer
        dtMaster.DataBind()
        dtMaster.Visible = True
        dtlistpemer.Clear()
        UpdatePageInfo()
    End Sub

    ' Clear Search
    Sub btnClearSearch_Click(sender As Object, e As EventArgs)
        txtsearchmhs.Text = ""
        NilaiAwal()
    End Sub

    ' Add New Data
    Sub btnTambah_Click(sender As Object, e As EventArgs)
        lblTambahRemark.Text = "Tambah Indikator"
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
        txt_isi_nama_indikator.Text = ""
    End Sub

    ' Back to List
    Sub btnKembali_Click(sender As Object, e As EventArgs)
        ClearText()
        pnlLs.Visible = True
        pnlTambah.Visible = False
    End Sub

    ' Save or Update Data
    Sub btnTambahSimpan_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(txt_isi_nama_indikator.Text) Then
            ShowAlert("Nama indikator tidak boleh kosong!", "error")
            Exit Sub
        End If

        Select Case btnTambahSimpan.Text
            Case "Simpan"
                CreateIndikator()
            Case "Update"
                UpdateIndikator()
        End Select
    End Sub

    ' Handle Row Commands
    Sub dtMaster_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim idIndikator As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            Case "EditRow"
                idCRUD.Value = idIndikator
                EditPanel()
            Case "DeleteRow"
                operasi.Value = "Delete"
                lblinfomodal.Text = "Apakah anda yakin ingin menghapus indikator?"
                idCRUD.Value = idIndikator
                ShowModal()
        End Select
    End Sub

    ' Edit Data
    Sub EditPanel()
        lblTambahRemark.Text = "Edit Indikator"
        btnTambahSimpan.Text = "Update"
        qry = "SELECT * FROM t_master_indikator WHERE id_indikator='" & idCRUD.Value & "'"

        isidatapemer(qry, "cekdataindikator")
        tutuppemer()

        hf_id_indikator.Value = dtlistpemer(0)("id_indikator")
        txt_isi_nama_indikator.Text = dtlistpemer(0)("nama_indikator")

        dtlistpemer.Clear()

        pnlLs.Visible = False
        pnlTambah.Visible = True
    End Sub

    ' Create New Data
    Sub CreateIndikator()
        qry = "INSERT INTO t_master_indikator(nama_indikator) " & _
              "VALUES('" & txt_isi_nama_indikator.Text.Trim().Replace("'", "''") & "')"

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
    Sub UpdateIndikator()
        qry = "UPDATE t_master_indikator SET " & _
              "nama_indikator = '" & txt_isi_nama_indikator.Text.Trim().Replace("'", "''") & "' " & _
              "WHERE id_indikator = '" & hf_id_indikator.Value & "'"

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
    Sub DeleteIndikator()
        qry = "DELETE FROM t_master_indikator WHERE id_indikator = '" & idCRUD.Value & "'"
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
                DeleteIndikator()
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
            MASTER INDIKATOR
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Indikator</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Indikator
                        </h3>
                    </div>
                    <div class="box-body">
                        <div class="row pb-3">
                            <div class="col-sm-4">
                                <div class="input-group">
                                    <asp:Textbox id="txtsearchmhs" placeholder="Nama Indikator" CssClass="form-control"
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
                                AutoGenerateColumns="False" DataKeyField="id_indikator" AllowPaging="True" PageSize="10"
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
                                    <asp:TemplateField HeaderText="ID Indikator" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" Visible="False">
                                        <ItemTemplate>
                                            <asp:HiddenField ID="txt_id_indikator" runat="server" Value='<%# Eval("id_indikator") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama Indikator" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama_indikator" runat="server" Text='<%# Eval("nama_indikator") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditRow"
                                                CommandArgument='<%# Eval("id_indikator") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnDelete" runat="server" Text="Hapus" CommandName="DeleteRow"
                                                CommandArgument='<%# Eval("id_indikator") %>' CssClass="btn btn-danger btn-sm" />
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
                            <asp:Label ID="lblTambahRemark" runat="server" Text="Tambah Indikator"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                        <asp:HiddenField ID="hf_id_indikator" runat="server" Value="" />
                        
                        <asp:Button ID="btnTambahBatal" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembali_Click"/>
                        <br><br>
                        
                        <div class="row">
                            <div class="col-sm-6">
                                <div class="form-group">
                                    <label for="txt_isi_nama_indikator">Nama Indikator</label>
                                    <asp:TextBox ID="txt_isi_nama_indikator" runat="server" Text="" MaxLength="255"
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