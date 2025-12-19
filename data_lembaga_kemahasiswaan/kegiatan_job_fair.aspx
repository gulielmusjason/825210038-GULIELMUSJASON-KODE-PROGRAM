<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="KegiatanJobFair" Src="../ascx/data_lembaga_kemahasiswaan/kegiatan_job_fair.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Kegiatan Job Fair | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:KegiatanJobFair ID="KegiatanJobFair1" runat="server" />
</asp:Content>