<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="KegiatanPelatihanMahasiswa" Src="../ascx/data_pusdiklat/kegiatan_pelatihan_mahasiswa.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Kegiatan Pelatihan Mahasiswa | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:KegiatanPelatihanMahasiswa ID="KegiatanPelatihanMahasiswa1" runat="server" />
</asp:Content>