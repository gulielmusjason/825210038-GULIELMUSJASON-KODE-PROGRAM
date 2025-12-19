<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="PenelitianDosen" Src="../ascx/data_bidang_penelitian_dan_pkm/penelitian_dosen.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Penelitian Dosen | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:PenelitianDosen ID="PenelitianDosen1" runat="server" />
</asp:Content>