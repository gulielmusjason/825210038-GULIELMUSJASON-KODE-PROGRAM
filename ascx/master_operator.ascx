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
            pnlCariOperator.Visible = False
            pnlOperator.Visible = True
            pnlFakultas.Visible = False
            NilaiAwal()

            txt_cari_operator.Attributes.Add("onkeydown", "if (event.key === 'Enter' || event.keyCode==13) { document.getElementById('" & btnCariOperatorSearch.ClientID & "').click(); return false; }")
        End If
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        ' --- Ambil data dari database pemer ---

        qry = "SELECT * FROM t_master_operator"
        If Session("pemerRole") = "superadmin" Then
            qry = "SELECT * FROM t_master_operator WHERE role = 'admin' OR role = 'user'"
        ElseIf Session("pemerRole") = "admin" Then
            qry = "SELECT * FROM t_master_operator WHERE role = 'user'"
        End If
        isidatapemer(qry, "getdtMaster")
        tutuppemer()

        ' --- Ambil data dari database HRD ---
        qry = "SELECT nik, nama FROM t_pegawai"
        isidatahrd(qry, "getTotalData")
        tutuphrd()

        Dim dtOperator As DataTable = dtlistpemer
        Dim dtPegawai As DataTable = dtlisthrd

        ' --- LINQ JOIN antar DataTable ---
        Dim data = From op In dtOperator.AsEnumerable()
                        Join pg In dtPegawai.AsEnumerable()
                        On op.Field(Of String)("nik") Equals pg.Field(Of String)("nik")
                        Select New With {
                            .nik = op.Field(Of String)("nik"),
                            .nama = pg.Field(Of String)("nama"),
                            .role = op.Field(Of String)("role")
                        }

        ' --- Binding hasil LINQ ke DataGrid ---
        dtMaster.DataSource = data.ToList()
        dtMaster.DataBind()
        dtMaster.Visible = True

        dtlistpemer.Clear()
        dtlisthrd.Clear()
        UpdatePageInfo()
    End Sub

    ' Add New Data
    Sub btnTambah_Click()
        lblTambahRemark.Text = "Tambah Operator"
        btnTambahSimpan.Text = "Simpan"
        ClearText()
        hf_listFakultas.Value = ""
        txt_cari_operator.Text = ""
        ddl_role.Enabled = False
        pnlFakultas.Visible = False
        PopulateRoleDropdown()
        pnlLs.Visible = False
        pnlTambah.Visible = True
        pnlOperator.Visible = True
        pnlCariOperator.Visible = False
    End Sub
    
    Sub btnCariOperatorSearch_Click()
        pnlCariOperator.Visible = True
        CariOperator()
    End Sub
    
    Sub CariOperator()
        Dim searchText As String = txt_cari_operator.Text.Trim()
        
        ' --- Ambil data dari database HRD dan t_master_operator ---
        qry = "SELECT nik, nama FROM t_pegawai"
        isidatahrd(qry, "getPegawai")
        tutuphrd()

        qry = "SELECT nik FROM t_master_operator"
        isidatapemer(qry, "getMasterOperator")
        tutuppemer()

        Dim dtPegawai As DataTable = dtlisthrd
        Dim dtMasterOperator As DataTable = dtlistpemer

        ' --- LINQ Query untuk mencari data berdasarkan pencarian dengan LIKE ---
        Dim data = (From pg In dtPegawai.AsEnumerable()
                    Where Not dtMasterOperator.AsEnumerable().
                        Any(Function(mo) mo.Field(Of String)("nik") = pg.Field(Of String)("nik")) AndAlso
                        (String.IsNullOrEmpty(searchText) OrElse
                        pg.Field(Of String)("nik").ToLower().Contains(searchText.ToLower()) OrElse
                        pg.Field(Of String)("nama").ToLower().Contains(searchText.ToLower()))
                    Order By pg.Field(Of String)("nik")
                    Select New With {
                        .nik = pg.Field(Of String)("nik"),
                        .nama = pg.Field(Of String)("nama")
                    }).Take(10).ToList()

        ' --- Binding hasil LINQ ke GridView ---
        dtCariOperator.DataSource = data
        dtCariOperator.DataBind()

        dtlistpemer.Clear()
        dtlisthrd.Clear()

        dtCariOperator.Visible = True
        pnlCariOperator.Visible = True
    End Sub
    
    ' Handle Pilih Operator
    Sub dtCariOperator_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtCariOperator.RowCommand
        If e.CommandName = "PilihOperator" Then
            Dim index As Integer = Convert.ToInt32(e.CommandArgument)
            Dim row As GridViewRow = dtCariOperator.Rows(index)
            
            Dim lblNik As Label = CType(row.FindControl("lbl_nik_cari"), Label)
            Dim lblNama As Label = CType(row.FindControl("lbl_nama_cari"), Label)
            
            txt_nik.Text = lblNik.Text
            txt_nama.Text = lblNama.Text
            ddl_role.Enabled = True
            
            txt_cari_operator.Text = ""
            pnlCariOperator.Visible = False
            
            if ddl_role.SelectedValue = "user" Then
                PopulateFakultasCheckboxes()
                pnlFakultas.Visible = True
            Else
                pnlFakultas.Visible = False
            End If
        End If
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
        txt_nik.Text = ""
        txt_nama.Text = ""
    End Sub

    ' Back to List
    Sub btnKembali_Click(sender As Object, e As EventArgs)
        ClearText()
        txt_cari_operator.Text = ""
        pnlLs.Visible = True
        pnlTambah.Visible = False
        pnlCariOperator.Visible = False
        pnlFakultas.Visible = False
    End Sub

    ' Save Data
    Sub btnTambahSimpan_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(txt_nik.Text) Then
            ShowAlert("NIK tidak boleh kosong!", "error")
            Exit Sub
        End If

        If String.IsNullOrWhiteSpace(txt_nama.Text) Then
            ShowAlert("Nama tidak boleh kosong!", "error")
            Exit Sub
        End If

        If ddl_role.SelectedValue = "user" Then
            Dim fakultasDipilih As Boolean = False
            For Each item As ListItem In chk_fakultas.Items
                If item.Selected Then
                    fakultasDipilih = True
                    Exit For
                End If
            Next
            If Not fakultasDipilih Then
                ShowAlert("Minimal satu fakultas harus dipilih!", "error")
                Exit Sub
            End If
        End If

        If btnTambahSimpan.Text = "Simpan" Then
            CreateOperator()
        ElseIf btnTambahSimpan.Text = "Update" Then
            UpdateOperator()
        End If

        pnlTambah.Visible = False
        pnlCariOperator.Visible = False
        pnlFakultas.Visible = False
        pnlLs.Visible = True

        NilaiAwal()
    End Sub

    ' Handle Row Commands
    Sub dtMaster_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles dtMaster.RowCommand
        Dim nik As String = e.CommandArgument.ToString()
        Select Case e.CommandName
            Case "EditRow"
                hf_listFakultas.Value = ""
                LoadOperatorData(nik)
            Case "DeleteRow"
                operasi.Value = "Delete"
                lblinfomodal.Text = "Apakah anda yakin ingin menghapus operator?"
                idCRUD.Value = nik
                ShowModal()
        End Select
    End Sub

    Sub PopulateRoleDropdown()
        ddl_role.Items.Clear()
        If Session("pemerRole") = "superadmin" Then
            ddl_role.Items.Add(New ListItem("Admin", "admin"))
        End If
        ddl_role.Items.Add(New ListItem("User", "user"))
    End Sub

    Sub PopulateFakultasCheckboxes()
        chk_fakultas.Items.Clear()

        ' --- Ambil daftar fakultas ---
        qry = "SELECT kd_div, nama_fak " & _
            "FROM t_fakultas " & _
            "ORDER BY nama_fak"

        isidata(qry, "getFakultas")
        tutup()

        chk_fakultas.DataSource = dtlist
        chk_fakultas.DataTextField = "nama_fak"
        chk_fakultas.DataValueField = "kd_div"
        chk_fakultas.DataBind()

        ' --- Restore pilihan sebelumnya dari HiddenField ---
        If Not String.IsNullOrEmpty(hf_listFakultas.Value) Then
            Dim list = hf_listFakultas.Value

            For Each item As ListItem In chk_fakultas.Items
            If list.Contains(item.Value) Then
                item.Selected = True
            End If
            Next
        End If
        dtlist.Clear()
    End Sub


    Sub LoadOperatorData(nik As String)
        ' --- Ambil data dari database pemer ---
        qry = "SELECT * FROM t_master_operator"
        isidatapemer(qry, "getdtMaster")
        tutuppemer()
        Dim dtOperator As DataTable = dtlistpemer.Copy()

        qry = "SELECT nik, nama, kd_divisi FROM t_pegawai"
        isidatahrd(qry, "getPegawai")
        tutuphrd()
        Dim dtPegawai As DataTable = dtlisthrd.Copy()

        qry = "SELECT STRING_AGG(ofa.kd_fakultas, ',') AS list_kd_fakultas " & _
            "FROM t_master_operator o " & _
            "LEFT JOIN t_operator_fakultas ofa ON o.nik = ofa.nik " & _
            "WHERE o.nik = '" & nik & "' " & _
            "GROUP BY o.nik, o.role " & _
            "ORDER BY o.nik"

        isidatapemer2(qry, "getOperatorFakultas")
        tutuppemer()

        Dim dtOperatorFakultas As DataTable = dtlistpemer2.Copy()
        
        dtlistpemer.Clear()
        dtlistpemer2.Clear()
        dtlisthrd.Clear()
    
        Dim data = From op In dtOperator.AsEnumerable()
            Where op.Field(Of String)("nik") = nik
            Group Join pg In dtPegawai.AsEnumerable()
            On op.Field(Of String)("nik") Equals pg.Field(Of String)("nik") Into pgGroup = Group
            From pg In pgGroup.DefaultIfEmpty()
            Select New With {
                .nik = op.Field(Of String)("nik"),
                .nama = If(pg IsNot Nothing, pg.Field(Of String)("nama"), String.Empty),
                .role = op.Field(Of String)("role")
            }

        If data.Any() Then
            Dim row = data.First()
            PopulateRoleDropdown()
            ddl_role.Enabled = True
            txt_nik.Text = row.nik
            txt_nama.Text = row.nama
            ddl_role.SelectedValue = row.role
            
            If ddl_role.SelectedValue = "user" Then
                Dim fakultasRow = dtOperatorFakultas.AsEnumerable().FirstOrDefault()
                If fakultasRow IsNot Nothing Then
                    hf_listFakultas.Value = fakultasRow.Field(Of String)("list_kd_fakultas")
                End If
                PopulateFakultasCheckboxes()
                pnlFakultas.Visible = True
            Else
                pnlFakultas.Visible = False
            End If

            lblTambahRemark.Text = "Edit Operator"
            btnTambahSimpan.Text = "Update"
            pnlLs.Visible = False
            pnlTambah.Visible = True
            pnlOperator.Visible = False
            pnlCariOperator.Visible = False
        Else
            ShowAlert("Data operator tidak ditemukan!", "error")
        End If

    End Sub

    ' Create New Data
    Sub CreateOperator()
        Dim selectedRole As String = ddl_role.SelectedValue
        Dim nik As String = txt_nik.Text.Trim()

        ' Insert ke t_master_operator
        qry = "INSERT INTO t_master_operator(nik, role) VALUES('" & nik & "', '" & selectedRole & "')"
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal menyimpan data!", "error")
            Exit Sub
        End If

        ' Jika role user, insert ke t_operator_fakultas
        If selectedRole = "user" Then
            Dim selectedFakultas As New List(Of String)
            For Each item As ListItem In chk_fakultas.Items
                If item.Selected Then
                    selectedFakultas.Add(item.Value)
                End If
            Next

            For Each kdFakultas As String In selectedFakultas
                qry = "INSERT INTO t_operator_fakultas(nik, kd_fakultas) VALUES('" & nik & "', '" & kdFakultas & "')"
                If Not ExecuteQuery(qry) Then
                    ShowAlert("Gagal menyimpan data fakultas!", "error")
                    Exit Sub
                End If
            Next
        End If

        ShowAlert("Data berhasil disimpan!", "success")
    End Sub

    
    Sub UpdateOperator()
        Dim selectedRole As String = ddl_role.SelectedValue
        Dim nik As String = txt_nik.Text.Trim()

        ' Update role di t_master_operator
        qry = "UPDATE t_master_operator SET role = '" & selectedRole & "' WHERE nik = '" & nik & "'"
        If Not ExecuteQuery(qry) Then
            ShowAlert("Gagal mengupdate data!", "error")
            Exit Sub
        End If

        ' Jika role user, update t_operator_fakultas
        If selectedRole = "user" Then
            ' Hapus semua fakultas lama
            qry = "DELETE FROM t_operator_fakultas WHERE nik = '" & nik & "'"
            ExecuteQuery(qry)

            ' Tambahkan fakultas yang dipilih
            Dim selectedFakultas As New List(Of String)
            For Each item As ListItem In chk_fakultas.Items
                If item.Selected Then
                    selectedFakultas.Add(item.Value)
                End If
            Next

            For Each kdFakultas As String In selectedFakultas
                qry = "INSERT INTO t_operator_fakultas(nik, kd_fakultas) VALUES('" & nik & "', '" & kdFakultas & "')"
                If Not ExecuteQuery(qry) Then
                    ShowAlert("Gagal mengupdate data fakultas!", "error")
                    Exit Sub
                End If
            Next
        Else
            ' Jika bukan user, hapus semua data fakultas
            qry = "DELETE FROM t_operator_fakultas WHERE nik = '" & nik & "'"
            ExecuteQuery(qry)
        End If

        ShowAlert("Data berhasil diupdate!", "success")
    End Sub

    ' Delete Data
    Sub DeleteOperator()
        ' Hapus data fakultas terkait terlebih dahulu
        qry = "DELETE FROM t_operator_fakultas WHERE nik = '" & idCRUD.Value & "'"
        ExecuteQuery(qry) ' Tidak perlu cek error, jika tidak ada data tidak masalah

        ' Hapus data operator
        qry = "DELETE FROM t_master_operator WHERE nik = '" & idCRUD.Value & "'"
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
                DeleteOperator()
        End Select
    End Sub

    Sub ddl_role_SelectedIndexChanged()
        If ddl_role.SelectedValue = "user" Then
            PopulateFakultasCheckboxes()
            pnlFakultas.Visible = True
        Else
            pnlFakultas.Visible = False
        End If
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
            MASTER OPERATOR
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Master Operator</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Operator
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
                                AutoGenerateColumns="False" DataKeyField="nik" AllowPaging="True" PageSize="10"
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
                                    <asp:TemplateField HeaderText="NIK" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nik" runat="server" Text='<%# Eval("nik") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Nama" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_nama" runat="server" Text='<%# Eval("nama") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Role" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_role" runat="server" Text='<%# Eval("role") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Aksi" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="150px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="EditRow"
                                                CommandArgument='<%# Eval("nik") %>' CssClass="btn btn-warning btn-sm" />
                                            <asp:Button ID="btnDelete" runat="server" Text="Hapus" CommandName="DeleteRow"
                                                CommandArgument='<%# Eval("nik") %>' CssClass="btn btn-danger btn-sm" />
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
                            <asp:Label ID="lblTambahRemark" runat="server" Text="Tambah Operator"></asp:Label>
                        </h3>
                    </div>
                    <div class="box-body">
                        <asp:HiddenField ID="hf_nik" runat="server" Value="" />
                        
                        <asp:Button ID="btnTambahBatal" runat="server" Text="Kembali" CssClass="btn btn-danger" 
                            OnClick="btnKembali_Click"/>
                        <br><br>
                        
                        <asp:Panel ID="pnlOperator" runat="server" Visible="True">
                            <div class="row">
                                <div class="col-sm-12">
                                    <h5><strong>Cari Operator Berdasarkan NIK atau Nama</strong></h5>
                                    <div class="row">
                                        <div class="col-sm-6">
                                            <div class="input-group">
                                                <asp:TextBox ID="txt_cari_operator" runat="server" CssClass="form-control" 
                                                    placeholder="Masukkan NIK/Nama"></asp:TextBox>
                                                <span class="input-group-btn">
                                                    <asp:Button ID="btnCariOperatorSearch" runat="server" Text="Cari" 
                                                        CssClass="btn btn-flat" style="background-color: #3c8dbc; color: white; border-color: #3c8dbc;"
                                                        OnClick="btnCariOperatorSearch_Click"/>
                                                </span>
                                            </div>
                                        </div>
                                    </div>
                                    <br />
                                    
                                    <!-- Panel Cari Operator -->
                                    <asp:Panel ID="pnlCariOperator" runat="server" Visible="False">
                                        <div class="table-responsive">
                                            <asp:GridView ID="dtCariOperator" CssClass="table table-bordered" runat="server"
                                                AutoGenerateColumns="False" DataKeyField="nik"
                                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                                HeaderStyle-BackColor="#3c8dbc"
                                                HeaderStyle-ForeColor="white" OnRowCommand="dtCariOperator_RowCommand">
                                                <Columns>
                                                    <asp:TemplateField HeaderText="Pilih" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="80px">
                                                        <ItemTemplate>
                                                            <asp:Button ID="btnPilih" runat="server" Text="Pilih" CommandName="PilihOperator"
                                                                CommandArgument='<%# Container.DataItemIndex %>' CssClass="btn btn-primary btn-sm" />
                                                        </ItemTemplate>
                                                    </asp:TemplateField>
                                                    <asp:TemplateField HeaderText="nik" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lbl_nik_cari" runat="server" Text='<%# Eval("nik") %>' />
                                                        </ItemTemplate>
                                                    </asp:TemplateField>
                                                    <asp:TemplateField HeaderText="nama" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Left">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lbl_nama_cari" runat="server" Text='<%# Eval("nama") %>' />
                                                        </ItemTemplate>
                                                    </asp:TemplateField>
                                                </Columns>
                                            </asp:GridView>
                                        </div>
                                        <p style="color:red;">*Hanya menampilkan 10 data teratas</p>
                                    </asp:Panel>
                                    
                                    <br />
                                    <h5><strong>NIK dan Nama Operator Terpilih</strong></h5>
                                </div>
                            </div>
                        </asp:Panel>
                        <div class="row">
                            <div class="col-sm-4">
                                <div class="form-group">
                                    <label for="txt_nik">NIK</label>
                                    <asp:TextBox ID="txt_nik" runat="server" Text="" MaxLength="20"
                                        CssClass="form-control rounded-0" ReadOnly="true">
                                    </asp:TextBox>
                                </div>
                            </div>
                            <div class="col-sm-6">
                                <div class="form-group">
                                    <label for="txt_nama">Nama</label>
                                    <asp:TextBox ID="txt_nama" runat="server" Text="" MaxLength="100"
                                        CssClass="form-control rounded-0" ReadOnly="true">
                                    </asp:TextBox>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-sm-6">
                                <div class="form-group">
                                    <label for="ddl_role">Role</label>
                                    <asp:DropDownList ID="ddl_role" runat="server" CssClass="form-control rounded-0" 
                                        OnSelectedIndexChanged="ddl_role_SelectedIndexChanged" AutoPostBack="True">
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>

                        <asp:Panel ID="pnlFakultas" runat="server" Visible="False">
                            <asp:HiddenField ID="hf_listFakultas" runat="server" />
                            <div class="row">
                                <div class="col-sm-6">
                                    <div class="form-group">
                                        <label for="chk_fakultas">Pilih Fakultas yang dapat diakses</label>
                                        <asp:CheckBoxList ID="chk_fakultas" runat="server" RepeatDirection="Vertical">
                                        </asp:CheckBoxList>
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