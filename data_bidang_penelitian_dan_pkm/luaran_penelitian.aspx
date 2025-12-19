<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="LuaranPenelitian" Src="../ascx/data_bidang_penelitian_dan_pkm/luaran_penelitian.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Luaran Penelitian | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:LuaranPenelitian ID="LuaranPenelitian1" runat="server" />
</asp:Content>