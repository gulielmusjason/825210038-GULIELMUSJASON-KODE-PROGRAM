<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="PkmMahasiswa" Src="../ascx/data_lembaga_kemahasiswaan/pkm_mahasiswa.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    PKM Mahasiswa | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:PkmMahasiswa ID="PkmMahasiswa1" runat="server" />
</asp:Content>