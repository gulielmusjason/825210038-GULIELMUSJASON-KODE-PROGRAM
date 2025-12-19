<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="KegiatanPelatihanDosen" Src="../ascx/data_pusdiklat/kegiatan_pelatihan_dosen.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Kegiatan Pelatihan Dosen | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:KegiatanPelatihanDosen ID="KegiatanPelatihanDosen1" runat="server" />
</asp:Content>