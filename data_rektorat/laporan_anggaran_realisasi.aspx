<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="LaporanAnggaranRealisasi" Src="../ascx/data_rektorat/laporan_anggaran_realisasi.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Laporan Anggaran dan Realisasi | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:LaporanAnggaranRealisasi ID="LaporanAnggaranRealisasi1" runat="server" />
</asp:Content>