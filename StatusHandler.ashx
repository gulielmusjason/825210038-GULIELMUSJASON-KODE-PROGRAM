<%@ WebHandler Language="VB" Class="StatusHandler" %>

Imports System
Imports System.Web
Imports System.Web.SessionState

Public Class StatusHandler
    Implements IHttpHandler, IRequiresSessionState

    Public ReadOnly Property IsReusable() As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

    Public Sub ProcessRequest(ByVal context As HttpContext) Implements IHttpHandler.ProcessRequest
        Try
            ' Cek apakah user ini yang memulai proses ETL
            Dim etlSessionId As String = If(context.Application("ETL_SessionID"), "").ToString()
            Dim currentSessionId As String = context.Session.SessionID
            
            ' Jika ada proses ETL yang berjalan tapi bukan dari session ini, return idle
            If Not String.IsNullOrEmpty(etlSessionId) AndAlso etlSessionId <> currentSessionId Then
                context.Response.ContentType = "application/json"
                context.Response.Write("{""status"":""idle"",""errorMessage"":"""",""progress"":"""",""progressPercent"":0}")
                Return
            End If
            
            ' Gunakan Session state untuk status per user
            Dim status As String = GetSessionETLStatus(context)
            Dim errorMsg As String = If(context.Session("ETLError"), "").ToString()
            Dim progressMsg As String = If(context.Session("ETLProgress"), "").ToString()
            Dim progressPercent As Integer = If(context.Session("ETLProgressPercent"), 0)
            
            ' Jika status running, cek apakah sudah berjalan terlalu lama
            If status = "running" AndAlso context.Session("ETLStartTime") IsNot Nothing Then
                Dim startTime As DateTime
                If DateTime.TryParse(context.Session("ETLStartTime").ToString(), startTime) Then
                    If DateTime.Now.Subtract(startTime).TotalMinutes > 30 Then
                        ' Reset jika sudah lebih dari 30 menit
                        context.Session("ETLStatus") = "error"
                        context.Session("ETLError") = "Proses ETL timeout setelah 30 menit"
                        context.Session("ETLStartTime") = Nothing
                        context.Session("ETLProgress") = ""
                        context.Session("ETLProgressPercent") = 0
                        status = "error"
                        errorMsg = "Proses ETL timeout setelah 30 menit"
                    End If
                End If
            End If
            
            ' Escape JSON strings dengan benar
            Dim escapedError As String = EscapeJsonString(errorMsg)
            Dim escapedProgress As String = EscapeJsonString(progressMsg)
            
            context.Response.ContentType = "application/json"
            context.Response.Write("{""status"":""" & status & """,""errorMessage"":""" & escapedError & """,""progress"":""" & escapedProgress & """,""progressPercent"":" & progressPercent & "}")
            
        Catch ex As Exception
            ' Jika ada error, return status error
            context.Response.ContentType = "application/json"
            Dim escapedExMsg As String = EscapeJsonString(ex.Message)
            context.Response.Write("{""status"":""error"",""errorMessage"":""Error checking status: " & escapedExMsg & """}")
        End Try
    End Sub

    ' Fungsi untuk escape string JSON dengan benar
    Private Function EscapeJsonString(ByVal str As String) As String
        If String.IsNullOrEmpty(str) Then
            Return ""
        End If
        
        Return str.Replace("\", "\\") _
                  .Replace("""", "\""") _
                  .Replace(vbCr, "\r") _
                  .Replace(vbLf, "\n") _
                  .Replace(vbTab, "\t") _
                  .Replace(vbBack, "\b") _
                  .Replace(vbFormFeed, "\f")
    End Function

    ' Fungsi untuk mendapatkan status ETL untuk session user ini
    Private Function GetSessionETLStatus(context As HttpContext) As String
        Return If(context.Session("ETLStatus"), "idle").ToString()
    End Function

End Class
