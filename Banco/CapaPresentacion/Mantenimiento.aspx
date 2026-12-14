<%@ Page Title="Mantenimiento · Examen Final" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Mantenimiento.aspx.cs" Inherits="Banco.CapaPresentacion.Mantenimiento" %>

<asp:Content ID="Cuerpo" ContentPlaceHolderID="cuerpo" runat="server">
    <div class="exam-form">
        <h1><asp:Literal ID="litTitulo" runat="server" /></h1>
        <p>
            <a href="?tabla=Rol">Roles</a> | <a href="?tabla=Tipo">Tipos</a> | <a href="?tabla=Persona">Personas</a> |
            <a href="?tabla=Usuario">Usuarios</a> | <a href="?tabla=Pregunta">Preguntas</a> | <a href="?tabla=Respuesta">Respuestas</a>
        </p>

        <p><asp:Label ID="lblTexto" runat="server" AssociatedControlID="txtTexto" />
           <asp:TextBox ID="txtTexto" runat="server" /></p>
        <asp:PlaceHolder ID="ph1" runat="server">
            <p><asp:Label ID="lbl1" runat="server" /> <asp:DropDownList ID="ddl1" runat="server" /></p>
        </asp:PlaceHolder>
        <asp:PlaceHolder ID="ph2" runat="server">
            <p><asp:Label ID="lbl2" runat="server" /> <asp:DropDownList ID="ddl2" runat="server" /></p>
        </asp:PlaceHolder>
        <asp:PlaceHolder ID="phClave" runat="server">
            <p>Clave (vacía = no cambiar) <asp:TextBox ID="txtClave" runat="server" TextMode="Password" /></p>
        </asp:PlaceHolder>
        <asp:CheckBox ID="chkCorrecta" runat="server" Text="Es la respuesta correcta" />

        <div class="exam-actions">
            <asp:Button ID="btnNuevo" runat="server" Text="Nuevo" OnClick="btnNuevo_Click" CssClass="exam-button exam-button-secondary" />
            <asp:Button ID="btnBorrar" runat="server" Text="Eliminar" OnClick="btnBorrar_Click" OnClientClick="return confirm('¿Eliminar el registro seleccionado?');" CssClass="exam-button exam-button-secondary" />
            <asp:Button ID="btnGuardar" runat="server" Text="Guardar" OnClick="btnGuardar_Click" CssClass="exam-button exam-button-primary" />
        </div>
        <p><asp:Label ID="lblMensaje" runat="server" EnableViewState="false" /></p>

        <div style="overflow-x:auto">
            <asp:GridView ID="gv" runat="server" AutoGenerateSelectButton="true" OnSelectedIndexChanged="gv_SelectedIndexChanged" CellPadding="6" />
        </div>
    </div>
</asp:Content>
