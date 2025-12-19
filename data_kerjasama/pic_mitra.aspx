<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="PicMitra" Src="../ascx/data_kerjasama/pic_mitra.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    PIC Mitra | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:PicMitra ID="PicMitra1" runat="server" />
</asp:Content>