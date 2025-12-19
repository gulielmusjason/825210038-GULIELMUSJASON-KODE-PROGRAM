<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="ExchangeInbound" Src="../ascx/data_pembelajaran/exchange_inbound.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Exchange Inbound | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:ExchangeInbound ID="ExchangeInbound1" runat="server" />
</asp:Content>