<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="KegiatanPelatihanCalonLulusan" Src="../ascx/data_lembaga_kemahasiswaan/kegiatan_pelatihan_calon_lulusan.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Kegiatan Pelatihan terhadap Calon Lulusan | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:KegiatanPelatihanCalonLulusan ID="KegiatanPelatihanCalonLulusan1" runat="server" />
</asp:Content>