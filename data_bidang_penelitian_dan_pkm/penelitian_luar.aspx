<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="PenelitianLuar" Src="../ascx/data_bidang_penelitian_dan_pkm/penelitian_luar.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Penelitian atau Publikasi dengan PT/Pihak Luar | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:PenelitianLuar ID="PenelitianLuar1" runat="server" />
</asp:Content>