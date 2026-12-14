<%@ Page Title="Clientes · Examen Final" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Clientes.aspx.cs" Inherits="Banco.CapaPresentacion.Clientes" %>

<asp:Content ID="Cuerpo" ContentPlaceHolderID="cuerpo" runat="server">
    <h1 class="titulo-pagina">Gestión de clientes</h1>

    <asp:Panel ID="pnlMensaje" runat="server" CssClass="alerta" Visible="false" role="status">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <section class="tarjeta">
        <div class="tabla-scroll">
            <asp:GridView ID="GridView1" runat="server" CssClass="tabla" GridLines="None"
                EmptyDataText="No hay clientes para mostrar." />
        </div>
    </section>

    <section class="tarjeta">
        <h2 class="subtitulo">Datos del cliente</h2>
        <div class="formulario">
            <div class="grupo">
                <asp:Label ID="lblcodigo" runat="server" Text="Código" AssociatedControlID="txtcodigo" />
                <asp:TextBox ID="txtcodigo" runat="server" CssClass="entrada" TextMode="Number" />
            </div>
            <div class="grupo">
                <asp:Label ID="lblnombre" runat="server" Text="Nombre" AssociatedControlID="txtnombre" />
                <asp:TextBox ID="txtnombre" runat="server" CssClass="entrada" />
            </div>
            <div class="grupo">
                <asp:Label ID="lbledad" runat="server" Text="Edad" AssociatedControlID="txtedad" />
                <asp:TextBox ID="txtedad" runat="server" CssClass="entrada" TextMode="Number" />
            </div>
            <div class="grupo">
                <asp:Label ID="lblsaldo" runat="server" Text="Saldo" AssociatedControlID="txtsaldo" />
                <asp:TextBox ID="txtsaldo" runat="server" CssClass="entrada" TextMode="Number" step="0.01" />
            </div>
        </div>

        <div class="acciones">
            <asp:Button ID="btnAgregar" runat="server" Text="Agregar" CssClass="boton boton-primario" OnClick="btnAgregar_Click" />
            <asp:Button ID="btnEditar" runat="server" Text="Editar" CssClass="boton boton-secundario" OnClick="btnEditar_Click" />
            <asp:Button ID="btnBorrar" runat="server" Text="Borrar" CssClass="boton boton-peligro" OnClick="btnBorrar_Click" />
        </div>
    </section>
</asp:Content>
