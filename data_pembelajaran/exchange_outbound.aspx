<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="ExchangeOutbound" Src="../ascx/data_pembelajaran/exchange_outbound.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Exchange Outbound | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:ExchangeOutbound ID="ExchangeOutbound1" runat="server" />
</asp:Content>