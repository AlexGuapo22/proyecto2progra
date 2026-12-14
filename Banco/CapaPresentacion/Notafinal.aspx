<%@ Page Title="Nota final · Examen Final" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Notafinal.aspx.cs" Inherits="Banco.CapaPresentacion.Notafinal" %>

<asp:Content ID="Cuerpo" ContentPlaceHolderID="cuerpo" runat="server">
    <section class="tarjeta nota">
        <h1 class="titulo-pagina">Nota final</h1>
        <p class="texto-suave">Su nota final es:</p>
        <p class="nota-valor"><asp:Label ID="lblNotaFinal" runat="server" /></p>
        <p class="texto-suave">de 100 puntos</p>

        <div class="acciones">
            <a class="boton boton-secundario" href="Inicio.aspx">Volver al inicio</a>
            <a class="boton boton-primario" href="Preguntas.aspx">Repetir examen</a>
        </div>
    </section>
    <h2>Mis intentos</h2>
    <asp:GridView ID="gvHistorial" runat="server" CellPadding="6" />
</asp:Content>
