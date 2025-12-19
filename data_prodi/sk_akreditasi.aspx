<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="SkAkreditasi" Src="../ascx/data_prodi/sk_akreditasi.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    SK Akreditasi | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:SkAkreditasi ID="SkAkreditasi1" runat="server" />
</asp:Content>