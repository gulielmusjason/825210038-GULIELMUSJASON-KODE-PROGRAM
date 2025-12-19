<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="IjinPembukaanProdi" Src="../ascx/data_prodi/ijin_pembukaan_prodi.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Ijin Pembukaan Prodi | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:IjinPembukaanProdi ID="IjinPembukaanProdi1" runat="server" />
</asp:Content>