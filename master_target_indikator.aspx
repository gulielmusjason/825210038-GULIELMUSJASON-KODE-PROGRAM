<%@ Page Language="VB" MasterPageFile="Site.master" %>
<%@ Register TagPrefix="uc" TagName="Panel" Src="ascx/master_target_indikator.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Dashboard Pemeringkatan | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:Panel ID="Panel1" runat="server" />
</asp:Content>