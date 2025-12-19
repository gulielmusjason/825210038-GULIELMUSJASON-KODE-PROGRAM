<%@ Page Language="VB" MasterPageFile="../Site.master" %>
<%@ Register TagPrefix="uc" TagName="PkmDosen" Src="../ascx/data_lembaga_kemahasiswaan/pkm_dosen.ascx" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    PKM Dosen | Universitas Tarumanagara
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <uc:PkmDosen ID="PkmDosen1" runat="server" />
</asp:Content>