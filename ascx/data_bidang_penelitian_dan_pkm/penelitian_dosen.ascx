<!-- #INCLUDE file ="../../../con_ascx2022/conlintar2022.ascx" -->
<!-- #INCLUDE file ="../../../con_ascx2022/conpemeringkatan.ascx" -->

<script runat="server">

    ' Page Load Event
    Sub page_load(o As Object, e As EventArgs)
        cekauthlintar()
        If Not Page.IsPostBack Then
            pnlLs.Visible = True
            NilaiAwal()
        End If
    End Sub

    ' Initialize Data
    Sub NilaiAwal()
        qry = If(String.IsNullOrEmpty(txtsearch.Text),
             "SELECT f.nm_fakultas AS Fakultas, w.tahun, COUNT(fp.id_penelitian) AS Jumlah_Penelitian, " & _
             "SUM(fp.dana_usulan) AS Total_Dana_Usulan, SUM(fp.dana_usulan_reviewer) AS Total_Dana_Reviewer, " & _
             "SUM(fp.dana_honor_disetujui) AS Total_Dana_Honor_disetujui, SUM(fp.dana_penelitian_disetujui) AS Total_Dana_Disetujui " & _
             "FROM fact_penelitian_dosen fp " & _
             "JOIN dim_prodi p ON fp.kd_prodi = p.kd_prodi " & _
             "JOIN dim_fakultas f ON p.kd_fakultas = f.kd_fakultas " & _
             "JOIN dim_waktu w ON fp.id_waktu = w.id_waktu " & _
             "GROUP BY f.nm_fakultas, w.tahun " & _
             "ORDER BY w.tahun DESC, f.nm_fakultas", _
             "SELECT f.nm_fakultas AS Fakultas, w.tahun, COUNT(fp.id_penelitian) AS Jumlah_Penelitian, " & _
             "SUM(fp.dana_usulan) AS Total_Dana_Usulan, SUM(fp.dana_usulan_reviewer) AS Total_Dana_Reviewer, " & _
             "SUM(fp.dana_honor_disetujui) AS Total_Dana_Honor_disetujui, SUM(fp.dana_penelitian_disetujui) AS Total_Dana_Disetujui " & _
             "FROM fact_penelitian_dosen fp " & _
             "JOIN dim_prodi p ON fp.kd_prodi = p.kd_prodi " & _
             "JOIN dim_fakultas f ON p.kd_fakultas = f.kd_fakultas " & _
             "JOIN dim_waktu w ON fp.id_waktu = w.id_waktu " & _
             "WHERE f.nm_fakultas LIKE '" & Trim(kutip(txtsearch.Text)) & "%' " & _
             "GROUP BY f.nm_fakultas, w.tahun " & _
             "ORDER BY w.tahun DESC, f.nm_fakultas")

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
        txtsearch.Text = ""
        NilaiAwal()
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
</script>

<div class="content-wrapper">
    <section class="content-header" style="margin-top:20px;">
        <h1>
            PENELITIAN DOSEN
        </h1>
        <ol class="breadcrumb">
            <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Beranda</a></li>
            <li class="active">Penelitian Dosen</li>
        </ol>
    </section>
    <section class="content">
        <div class="container-fluid">
            <!-- Panel Utama -->
            <asp:Panel ID="pnlLs" runat="server" Width="100%">
                <div class="box box-primary">
                    <div class="box-header">
                        <h3 class="box-title">
                            List Penelitian Dosen
                        </h3>
                    </div>
                    <div class="box-body">
                        <div class="row pb-3">
                            <div class="col-sm-4">
                                <div class="input-group">
                                    <asp:Textbox id="txtsearch" placeholder="Nama Fakultas" CssClass="form-control"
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
                        </div>
                        <div class="row" style="margin-top:20px;">
                            <div id="pageInfo" runat="server" class="col-sm-12 text-muted"> </div>
                            <div class="col-sm-12" style="overflow-x: auto;">
                                <asp:GridView ID="dtMaster" CssClass="table table-bordered" runat="server"
                                AutoGenerateColumns="False" DataKeyField="id_indikator" AllowPaging="True" PageSize="10"
                                OnPageIndexChanging="dtMaster_PageIndexChanged" PagerStyle-CssClass="customPager"
                                Font-Size="15px" AlternatingItemStyle-BackColor="#eeeeee" Visible="False"
                                HeaderStyle-BackColor="#3c8dbc" HeaderStyle-ForeColor="white" EmptyDataText="Tidak ada data tersedia">
                                <Columns>
                                    <asp:TemplateField HeaderText="No" HeaderStyle-CssClass="text-center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_no" runat="server" Text='<%# Container.DataItemIndex + 1 %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Fakultas" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_fakultas" runat="server" Text='<%# Eval("Fakultas") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Tahun" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_tahun" runat="server" Text='<%# Eval("tahun") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Jumlah Penelitian" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_jumlah_penelitian" runat="server" Text='<%# Eval("Jumlah_Penelitian") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Total Dana Usulan" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_total_dana_usulan" runat="server" Text='<%# Eval("Total_Dana_Usulan", "{0:N0}") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Total Dana Reviewer" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_total_dana_reviewer" runat="server" Text='<%# Eval("Total_Dana_Reviewer", "{0:N0}") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Total Dana Honor Disetujui" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_total_dana_honor_disetujui" runat="server" Text='<%# Eval("Total_Dana_Honor_disetujui", "{0:N0}") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Total Dana Disetujui" HeaderStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <asp:Label ID="txt_total_dana_disetujui" runat="server" Text='<%# Eval("Total_Dana_Disetujui", "{0:N0}") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </section>
</div>

<script type="text/javascript">
    if (window.history.replaceState) {
        window.history.replaceState(null, null, window.location.href);
    }
</script>