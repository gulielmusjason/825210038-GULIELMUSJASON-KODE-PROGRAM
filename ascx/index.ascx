<!-- #INCLUDE file ="/con_ascx2022/conpemeringkatan.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conhrd_260616a.ascx" -->
<!-- #INCLUDE file ="/con_ascx2022/conlintar2022.ascx" -->
<!-- #INCLUDE file ="/dashboard_pemeringkatan/ascx/cekauthpemeringkatan.ascx" -->

<script runat="server">
    Sub Page_Load(sender As Object, e As EventArgs)
        cekauthlintar()
        CekAuthPemeringkatan()
        If Not Page.IsPostBack Then
            nilai_awal()
        End If
    End Sub

    Sub nilai_awal()
        LoadPemeringkatan()
    End Sub
    
    Sub LoadPemeringkatan()
        Dim qry As String = "SELECT id_pemeringkatan, nama_pemeringkatan, menu_image, nama_url FROM t_master_pemeringkatan WHERE aktif = 1 ORDER BY nama_pemeringkatan"
        
        isidatapemer(qry, "getPemeringkatan")
        rptPemeringkatan.DataSource = dtlistpemer
        rptPemeringkatan.DataBind()
        tutuppemer()
    End Sub
    
    Function GetBoxStyle(itemIndex As Integer) As String
        ' Generate HSL color with varying hue
        Dim hue As Integer = (itemIndex * 137) Mod 360 ' Golden angle approximation for better distribution
        Dim saturation As Integer = 70 ' Fixed saturation
        Dim lightness As Integer = 85 ' Light background
        
        Return "border-top: 4px solid hsl(" & hue & ", " & saturation & "%, " & (lightness - 20) & "%);"
    End Function
    
    Sub btnLihatDashboard_Command(sender As Object, e As CommandEventArgs)
        Dim namaUrl As String = e.CommandArgument.ToString()
        Dim filePath As String = Server.MapPath(namaUrl & ".aspx")
        
        ' Cek apakah file ada
        If System.IO.File.Exists(filePath) Then
            Response.Redirect(namaUrl & ".aspx")
        Else
            ' Set session untuk alert
            Session("ShowAlert") = "true"
            Session("AlertMessage") = "Dashboard untuk lembaga pemeringkatan ini belum tersedia."
            Response.Redirect(Request.RawUrl)
        End If
    End Sub


    Sub ShowAlert(message As String, alertType As String)
        Dim cleanMessage As String = message.Replace("'", "\'")
        Dim script As String = "Swal.fire({icon:'" & alertType & "', text:'" & cleanMessage & "', confirmButtonColor:'#4bb32e'});"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showalert", script, True)
    End Sub
</script>

<section class="content" style="margin-top:20px;">
    <!-- Ranking Categories Grid -->
    <div class="row">
        <asp:Repeater ID="rptPemeringkatan" runat="server">
            <ItemTemplate>
                <div class="col-md-4 col-sm-6 col-xs-12">
                    <div class="box" style="<%# GetBoxStyle(Container.ItemIndex) %>">
                        <div class="box-body text-center" style="padding: 20px;">
                            <img src='images/menu_images/<%# Eval("menu_image") %>' alt="Pemeringkatan Image" class="img-responsive center-block" style="max-height: 70px; margin-bottom: 10px;" />
                            <h4 style="min-height: 48px;"><%# Eval("nama_pemeringkatan") %></h4>
                            <asp:Button ID="btnLihatDashboard" runat="server" 
                                Text="Lihat Dashboard" 
                                CssClass="btn btn-primary" 
                                CommandArgument='<%# Eval("nama_url") %>'
                                OnCommand="btnLihatDashboard_Command" />
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</section>

<script>
    <% If Session("ShowAlert") = "true" Then %>
        Swal.fire({
            icon: 'warning',
            title: 'Belum Tersedia',
            text: '<%= Session("AlertMessage") %>',
            confirmButtonText: 'OK',
            confirmButtonColor: '#4bb32e'
        });
        <% 
            Session("ShowAlert") = Nothing
            Session("AlertMessage") = Nothing
        %>
    <% End If %>
</script>
