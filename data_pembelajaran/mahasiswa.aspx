<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="Mahasiswa" Src="../ascx/data_pembelajaran/mahasiswa.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Mahasiswa | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:Mahasiswa ID="Mahasiswa1" runat="server" />
</asp:Content>