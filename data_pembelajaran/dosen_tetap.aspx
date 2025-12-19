<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="DosenTetap" Src="../ascx/data_pembelajaran/dosen_tetap.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Dosen Tetap | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:DosenTetap ID="DosenTetap1" runat="server" />
</asp:Content>