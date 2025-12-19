<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="SaranaPrasarana" Src="../ascx/data_rektorat/sarana_prasarana.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Sarana dan Prasarana | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:SaranaPrasarana ID="SaranaPrasarana1" runat="server" />
</asp:Content>