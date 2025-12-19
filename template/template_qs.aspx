<%@ Page Language="VB" MasterPageFile="../Site.master" EnableEventValidation="true" ViewStateEncryptionMode="Auto" %>
<%@ Register TagPrefix="uc" TagName="Panel" Src="../ascx/template/template_qs.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Template QS | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:Panel ID="Panel1" runat="server" />
</asp:Content>