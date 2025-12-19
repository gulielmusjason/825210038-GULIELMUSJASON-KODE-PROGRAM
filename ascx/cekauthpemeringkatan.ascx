<script runat="server">

    Sub CekAuthPemeringkatan()
        If Session("idlintar") Is Nothing OrElse String.IsNullOrEmpty(Session("idlintar").ToString()) Then
            RedirectToHomePage()
            Exit Sub
        End If

        If Session("pemerRole") Is Nothing OrElse String.IsNullOrEmpty(Session("pemerRole").ToString()) Then
            qry = "SELECT role FROM t_master_operator WHERE nik='" & Session("idlintar") & "'"
            isidatapemer(qry, "cekuser")
            tutuppemer()

            If dtlistpemer IsNot Nothing AndAlso dtlistpemer.Rows.Count > 0 Then
                Session("pemerRole") = dtlistpemer.Rows(0).Item("role").ToString()
                If Session("pemerRole") = "superadmin" Then
                    Session("superAdmin") = "yes"
                End If
            Else
                RedirectToHomePage()
                Exit Sub
            End If

            dtlistpemer.Clear()
        End If
    End Sub

    Sub CekAuthPemeringkatanAdmin()
        If Session("pemerRole") Is Nothing OrElse String.IsNullOrEmpty(Session("pemerRole").ToString()) Then
            RedirectToAccessDenied()
            Exit Sub
        End If

        Dim userRole As String = Session("pemerRole").ToString()
        If userRole <> "admin" AndAlso userRole <> "superadmin" Then
            RedirectToAccessDenied()
            Exit Sub
        End If
    End Sub

    Sub CekAuthPemeringkatanSuperAdmin()
        If Session("pemerRole") Is Nothing OrElse String.IsNullOrEmpty(Session("pemerRole").ToString()) Then
            RedirectToAccessDenied()
            Exit Sub
        End If

        Dim userRole As String = Session("pemerRole").ToString()
        If userRole <> "superadmin" Then
            RedirectToAccessDenied()
            Exit Sub
        End If
    End Sub


    Sub RedirectToAccessDenied()
        Dim script As String = "document.body.innerHTML = ''; " & _
                                "Swal.fire({icon: 'error', title: 'Akses Ditolak', " & _
                                "text: 'Anda tidak memiliki akses ke halaman ini.', " & _
                                "confirmButtonColor: '#4bb32e'}).then(() => { " & _
                                "window.location.href = '/dashboard_pemeringkatan/index.aspx'; });"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "accessDenied", script, True)
    End Sub

    Sub RedirectToHomePage()
        Dim script As String = "document.body.innerHTML = ''; " & _
                                "Swal.fire({icon: 'error', title: 'Akses Ditolak', " & _
                                "text: 'Anda tidak memiliki akses ke halaman ini.', " & _
                                "confirmButtonColor: '#4bb32e'}).then(() => { " & _
                                "window.location.href = 'http://10.200.120.83/utama.aspx'; });"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "accessDenied", script, True)
    End Sub
</script>
