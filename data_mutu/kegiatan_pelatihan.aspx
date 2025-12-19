<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="KegiatanPelatihan" Src="../ascx/data_mutu/kegiatan_pelatihan.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Kegiatan Pelatihan | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:KegiatanPelatihan ID="KegiatanPelatihan1" runat="server" />
</asp:Content>