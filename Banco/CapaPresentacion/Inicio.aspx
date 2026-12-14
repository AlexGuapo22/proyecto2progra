<%@ Page Title="Inicio · Examen Final" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="Banco.CapaPresentacion.Inicio" %>

<asp:Content ID="Cuerpo" ContentPlaceHolderID="cuerpo" runat="server">

    <asp:Panel ID="pnlAviso" runat="server" CssClass="alerta alerta-aviso" Visible="false" role="alert">
        Esa sección es solo para administradores.
    </asp:Panel>

    <section class="tarjeta bienvenida">
        <div>
            <h1 class="titulo-pagina"><asp:Label ID="lblnombre" runat="server" /></h1>
            <p class="texto-suave">Rol: <span class="etiqueta-rol"><asp:Literal ID="litRol" runat="server" /></span></p>
        </div>
        <asp:Image ID="Image1" runat="server" CssClass="banner" AlternateText=""
            ImageUrl="~/Imagenes/fondos institucionales_Mesa de trabajo 1 copia 4.png" />
    </section>

    <section class="rejilla-accesos" aria-label="Accesos rápidos">
        <a class="tarjeta acceso" href="Preguntas.aspx">
            <span class="acceso-titulo">Examen</span>
            <span class="texto-suave">Responda las 20 preguntas y vea su nota al final.</span>
        </a>

        <asp:PlaceHolder ID="phAdmin" runat="server" Visible="false">
            <a class="tarjeta acceso" href="Clientes.aspx">
                <span class="acceso-titulo">Clientes</span>
                <span class="texto-suave">Administración (solo rol Administrador).</span>
            </a>
        </asp:PlaceHolder>
    </section>

</asp:Content>
