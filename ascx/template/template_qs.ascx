<%@ Import Namespace="ClosedXML.Excel" %>
<%@ Import Namespace="System.IO" %>

<script runat="server">
    Sub Page_Load(sender As Object, e As EventArgs)
        If Not Page.IsPostBack Then
        End If
    End Sub
    
    Sub btnExportExcel1_Click()
        ' Buat workbook dan worksheet
        Using workbook As New XLWorkbook()
            Dim ws = workbook.Worksheets.Add("Sheet1")
            Dim row As Integer = 1

            ' === HEADER ===
            ws.Cell(row, 1).Value = "Persentase/Point"
            ws.Cell(row, 2).Value = "Programme Strength"
            ws.Cell(row, 3).Value = "Jumlah"

            ' Style header
            Dim headerRange = ws.Range(1, 1, 1, 3)
            headerRange.Style.Font.Bold = True
            headerRange.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange.Style.Alignment.Vertical = XLAlignmentVerticalValues.Center
            headerRange.Style.Fill.BackgroundColor = XLColor.LightBlue

            ' === ISI DATA ===
            row += 1
            ' Program Strength
            ws.Cell(row, 2).Value = "Program Strength"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Nama program spesialis yang terpilih"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Graduate Employment Rate
            ws.Cell(row, 1).Value = "1"
            ws.Cell(row, 2).Value = "Graduate Employment Rate"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Total"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Completion or Retention
            ws.Cell(row, 1).Value = "2"
            ws.Cell(row, 2).Value = "Completion or Retention"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Completion/retention/both/none (pilih salah satu)"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Student Satisfaction
            ws.Cell(row, 1).Value = "3"
            ws.Cell(row, 2).Value = "Student Satisfaction"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Qs student survey/ national student survey / none (pilih salah satu)"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Jumlah yang disurvey"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Persentase yang tidak puas"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Persentase yang sangat tidak puas"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Persentase yang cukup puas"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Faculty student ratio
            ws.Cell(row, 1).Value = "4"
            ws.Cell(row, 2).Value = "Faculty student ratio"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Academic Faculty staff"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Full time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Part time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Headcount"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "FTE"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Total Students
            ws.Cell(row, 1).Value = "5"
            ws.Cell(row, 2).Value = "Total Students"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Full time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Part time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Headcount"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "FTE"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' Application per place
            ws.Cell(row, 1).Value = "6"
            ws.Cell(row, 2).Value = "Application per place"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Number of total applications for specialist programme"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Number of total places in first year of specialist programme"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' International students
            ws.Cell(row, 1).Value = "7"
            ws.Cell(row, 2).Value = "International students"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Full time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Part time"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Headcount"
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "FTE"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' International exchange programmes
            ws.Cell(row, 1).Value = "8"
            ws.Cell(row, 2).Value = "International exchange programmes"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Total"
            ws.Cell(row, 3).Value = ""
            row += 1

            ' National and international accreditations for specialist programme
            ws.Cell(row, 1).Value = "9"
            ws.Cell(row, 2).Value = "National and international accreditations for specialist programme"
            ws.Cell(row, 2).Style.Font.Bold = True
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 2).Value = "Total"
            ws.Cell(row, 3).Value = ""

            ' Tambahkan border untuk semua sel yang digunakan
            Dim usedRange = ws.RangeUsed()
            usedRange.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            usedRange.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            ' Autofit semua kolom
            ws.Columns().AdjustToContents()

            ' === EXPORT FILE ===
            Dim fileName As String = "Khusus S1 Akuntansi-R" & DateTime.Now.ToString("yyyyMMdd_HHmmss") & ".xlsx"

            Using memoryStream As New MemoryStream()
                workbook.SaveAs(memoryStream)
                memoryStream.Position = 0

                Response.Clear()
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                Response.AddHeader("Content-Disposition", "attachment; filename=" & fileName)
                Response.Cache.SetCacheability(HttpCacheability.NoCache)

                Response.BinaryWrite(memoryStream.ToArray())
                Response.End()
            End Using
        End Using
    End Sub

    Sub btnExportExcel2_Click()
        ' Buat workbook dan worksheet
        Using workbook As New XLWorkbook()
            Dim ws = workbook.Worksheets.Add("Sheet1")

            Dim row As Integer = 1

            ws.Cell(row, 1).Value = "Graduate employment rate within 24 months of graduation (Program Strength)"
            ws.Cell(row, 1).Style.Font.Bold = True
            ws.Cell(row, 1).Style.Font.FontSize = 16
            row += 2

            ' Tambahkan nama program
            ws.Cell(row, 1).Value = "Program Name:"
            ws.Cell(row, 1).Style.Font.FontSize = 16
            row += 2

            ' === HEADER ===
            ws.Cell(row, 2).Value = "Respondents in the survey (a)"
            ws.Cell(row, 3).Value = "Graduates from the surveyed period (b)"
            ws.Cell(row, 4).Value = "Response rate (a / b)"

            ' Style header
            Dim headerRange1 = ws.Range(row, 1, row, 4)
            headerRange1.Style.Font.Bold = True
            headerRange1.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange1.Style.Alignment.Vertical = XLAlignmentVerticalValues.Center
            headerRange1.Style.Fill.BackgroundColor = XLColor.LightBlue

            row += 1

            ' Tambahkan data tabel pertama
            ws.Cell(row, 1).Value = "UG students"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "PG students"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Total"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Year of graduation (e.g. 2018 and 2019)"
            ws.Range(row, 2, row, 4).Merge()
            ws.Cell(row, 2).Value = ""

            Dim table1Range = ws.Range(row - 4, 1, row, 4)
            table1Range.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            table1Range.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            row += 2

            ' === HEADER TABEL KEDUA ===
            ws.Cell(row, 2).Value = "Employed FT"
            ws.Cell(row, 3).Value = "Employed PT"
            ws.Cell(row, 4).Value = "Unemployed but seeking employment"
            ws.Cell(row, 5).Value = "Other unavailable for work (e.g. military service, further study)"

            ' Style header tabel kedua
            Dim headerRange2 = ws.Range(row, 1, row, 5)
            headerRange2.Style.Font.Bold = True
            headerRange2.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange2.Style.Alignment.Vertical = XLAlignmentVerticalValues.Center
            headerRange2.Style.Fill.BackgroundColor = XLColor.LightBlue

            row += 1

            ' Tambahkan data tabel kedua
            ws.Cell(row, 1).Value = "UG students"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            ws.Cell(row, 5).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "PG students"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            ws.Cell(row, 5).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Total"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            ws.Cell(row, 5).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "How long after graduation (e.g. 24 months)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            ws.Cell(row, 5).Value = ""

            Dim table2Range = ws.Range(row - 4, 1, row, 5)
            table2Range.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            table2Range.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            ' Autofit semua kolom
            ws.Columns().AdjustToContents()

            ' === EXPORT FILE ===
            Dim fileName As String = "GER_Program Strengthv-R" & DateTime.Now.ToString("yyyyMMdd_HHmmss") & ".xlsx"

            Using memoryStream As New MemoryStream()
                workbook.SaveAs(memoryStream)
                memoryStream.Position = 0

                Response.Clear()
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                Response.AddHeader("Content-Disposition", "attachment; filename=" & fileName)
                Response.Cache.SetCacheability(HttpCacheability.NoCache)

                Response.BinaryWrite(memoryStream.ToArray())
                Response.End()
            End Using
        End Using
    End Sub

    Sub btnExportExcel3_Click()
        ' Buat workbook dan worksheet
        Using workbook As New XLWorkbook()
            Dim ws = workbook.Worksheets.Add("Sheet1")

            Dim row As Integer = 1

            ws.Cell(row, 1).Value = "Completion"
            ws.Cell(row, 1).Style.Font.Bold = True
            ws.Cell(row, 1).Style.Font.FontSize = 16
            row += 2

            ' Tambahkan nama program
            ws.Cell(row, 1).Value = "Program Name:"
            ws.Cell(row, 1).Style.Font.FontSize = 16
            row += 2

            ' === HEADER ===
            ws.Cell(row, 2).Value = "No. of students"
            ws.Cell(row, 3).Value = "Year"

            ' Style header
            Dim headerRange = ws.Range(row, 1, row, 3)
            headerRange.Style.Font.Bold = True
            headerRange.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange.Style.Alignment.Vertical = XLAlignmentVerticalValues.Center
            headerRange.Style.Fill.BackgroundColor = XLColor.LightBlue

            row += 1

            ' Tambahkan data tabel
            ws.Cell(row, 1).Value = "Number of students enrolled in specialist program in first year"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Number of students from this cohort who graduated within the expected time period"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Percentage"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            Dim percentageRange = ws.Range(row, 1, row, 3)
            percentageRange.Style.Fill.BackgroundColor = XLColor.LightBlue
            row += 1
            ws.Cell(row, 1).Value = "Source (e.g. annual report, national survey)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Expected length of course (e.g. 4 years)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""

            

            Dim tableRange = ws.Range(row - 5, 1, row, 3)
            tableRange.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            tableRange.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            ' Autofit semua kolom
            ws.Columns().AdjustToContents()

            ' === EXPORT FILE ===
            Dim fileName As String = "Completion_evidence PS" & DateTime.Now.ToString("yyyyMMdd_HHmmss") & ".xlsx"

            Using memoryStream As New MemoryStream()
                workbook.SaveAs(memoryStream)
                memoryStream.Position = 0

                Response.Clear()
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                Response.AddHeader("Content-Disposition", "attachment; filename=" & fileName)
                Response.Cache.SetCacheability(HttpCacheability.NoCache)

                Response.BinaryWrite(memoryStream.ToArray())
                Response.End()
            End Using
        End Using
    End Sub

    Sub btnExportExcel4_Click()
        ' Buat workbook dan worksheet
        Using workbook As New XLWorkbook()
            Dim ws = workbook.Worksheets.Add("Sheet1")

            Dim row As Integer = 1

            ws.Cell(row, 1).Value = "Retention"
            ws.Cell(row, 1).Style.Font.Bold = True
            ws.Cell(row, 1).Style.Font.FontSize = 16
            row += 2

            ' === HEADER ===
            ws.Cell(row, 2).Value = "Undergraduate"
            ws.Cell(row, 3).Value = "Postgraduate"
            ws.Cell(row, 4).Value = "Year"

            ' Style header
            Dim headerRange = ws.Range(row, 1, row, 4)
            headerRange.Style.Font.Bold = True
            headerRange.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center
            headerRange.Style.Alignment.Vertical = XLAlignmentVerticalValues.Center
            headerRange.Style.Fill.BackgroundColor = XLColor.LightBlue

            row += 1

            ' Tambahkan data tabel
            ws.Cell(row, 1).Value = "Number of students enrolled in first year (all degrees)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Number of students who returned for the 2nd year of study (all degrees)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            row += 1
            ws.Cell(row, 1).Value = "Percentage"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""
            Dim percentageRange = ws.Range(row, 1, row, 4)
            percentageRange.Style.Fill.BackgroundColor = XLColor.LightBlue
            row += 1
            ws.Cell(row, 1).Value = "Source (e.g. annual report, national survey)"
            ws.Cell(row, 2).Value = ""
            ws.Cell(row, 3).Value = ""
            ws.Cell(row, 4).Value = ""

            Dim tableRange = ws.Range(row - 4, 1, row, 4)
            tableRange.Style.Border.OutsideBorder = XLBorderStyleValues.Thin
            tableRange.Style.Border.InsideBorder = XLBorderStyleValues.Thin

            ' Autofit semua kolom
            ws.Columns().AdjustToContents()

            ' === EXPORT FILE ===
            Dim fileName As String = "Retention PS_evidencev6" & DateTime.Now.ToString("yyyyMMdd_HHmmss") & ".xlsx"

            Using memoryStream As New MemoryStream()
                workbook.SaveAs(memoryStream)
                memoryStream.Position = 0

                Response.Clear()
                Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                Response.AddHeader("Content-Disposition", "attachment; filename=" & fileName)
                Response.Cache.SetCacheability(HttpCacheability.NoCache)

                Response.BinaryWrite(memoryStream.ToArray())
                Response.End()
            End Using
        End Using
    End Sub
</script>

</script>

<section class="content-header" style="margin-top:20px;">
    <h1>
        Template QS
        <small> &nbsp;</small>
    </h1>
    <ol class="breadcrumb">
        <li><a href="/dashboard_pemeringkatan/index.aspx"><i class="fa fa-dashboard"></i> Dashboard</a></li>
        <li class="active">Template QS</a></li>
    </ol>
</section>
<section class= "content">
    <div class="box">
        <div class="box-header with-border">
            <h3 class="box-title">Khusus S1 Akuntansi-R</h3>
            <div class="box-tools pull-right">
                <asp:Button ID="btnExportExcel1" runat="server" Text="Export to Excel" 
                           CssClass="btn btn-success btn-sm" OnClick="btnExportExcel1_Click" />
            </div>
        </div>
        <div class="box-header with-border">
            <h3 class="box-title">GER Program Strength-R</h3>
            <div class="box-tools pull-right">
                <asp:Button ID="btnExportExcel2" runat="server" Text="Export to Excel" 
                           CssClass="btn btn-success btn-sm" OnClick="btnExportExcel2_Click" />
            </div>
        </div>
        <div class="box-header with-border">
            <h3 class="box-title">Completion Evidence PS</h3>
            <div class="box-tools pull-right">
                <asp:Button ID="btnExportExcel3" runat="server" Text="Export to Excel" 
                           CssClass="btn btn-success btn-sm" OnClick="btnExportExcel3_Click" />
            </div>
        </div>
        <div class="box-header with-border">
            <h3 class="box-title">Retention PS Evidence</h3>
            <div class="box-tools pull-right">
                <asp:Button ID="btnExportExcel4" runat="server" Text="Export to Excel" 
                           CssClass="btn btn-success btn-sm" OnClick="btnExportExcel4_Click" />
            </div>
        </div>
    </div>
</section>