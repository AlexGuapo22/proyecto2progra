<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Banco.Login" %>

<!DOCTYPE html>

<html lang="es">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Iniciar sesión · Universidad Hispanoamericana</title>
    <link rel="stylesheet" href="css/Site.css" />
</head>
<body class="login-page">
    <%-- Sin JavaScript: solo HTML, CSS y controles de ASP.NET. "Ingresar" envía el formulario
         y Login.aspx.cs valida el correo y la contraseña en la base. --%>

    <!-- Fondo animado (solo decoración) -->
    <div class="login-fondo" aria-hidden="true">
        <span class="burbuja b1"></span>
        <span class="burbuja b2"></span>
        <span class="burbuja b3"></span>
        <span class="burbuja b4"></span>
    </div>

    <main class="login-contenedor">
        <form id="form1" runat="server" class="login-tarjeta">

            <div class="login-logo" aria-hidden="true">
                <svg viewBox="0 0 24 24" width="30" height="30" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M22 10 12 5 2 10l10 5 10-5Z" />
                    <path d="M6 12v5c3 2 9 2 12 0v-5" />
                </svg>
            </div>

            <h1 class="login-titulo">Universidad Hispanoamericana</h1>
            <p class="login-subtitulo">Iniciar sesión</p>

            <asp:Panel ID="pnlError" runat="server" CssClass="alerta alerta-error" Visible="false" role="alert">
                <asp:Literal ID="litError" runat="server" />
            </asp:Panel>

            <div class="campo">
                <asp:TextBox runat="server" ID="txtusuario" CssClass="campo-input" TextMode="Email"
                    placeholder=" " autocomplete="username" MaxLength="50" required="required" />
                <label class="campo-label" for="txtusuario">Correo electrónico</label>
            </div>

            <div class="campo campo-clave">
                <asp:TextBox runat="server" ID="txtcontrasena" CssClass="campo-input" TextMode="Password"
                    placeholder=" " autocomplete="current-password" required="required" />
                <label class="campo-label" for="txtcontrasena">Contraseña</label>
            </div>

            <asp:Button runat="server" ID="btnIngresar" Text="Ingresar" CssClass="boton boton-primario boton-bloque" OnClick="btnIngresar_Click" />

            <p class="login-pie">Examen Final · Programación II</p>
        </form>
    </main>
</body>
</html>
