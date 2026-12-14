using Banco.CapaDatos;
using Banco.CapaLogica;
using System;
using System.Web;

namespace Banco
{
    public partial class Login : System.Web.UI.Page
    {
        private const string MensajeCredenciales = "Correo o contraseña incorrectos.";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Si ya hay sesión, no tiene sentido volver a pedir los datos
            if (!IsPostBack && Session[UsuarioSesion.ClaveSesion] != null)
            {
                Response.Redirect("~/CapaPresentacion/Inicio.aspx");
            }
        }

        protected void btnIngresar_Click(object sender, EventArgs e)
        {
            string correo = txtusuario.Text.Trim();
            string clave = txtcontrasena.Text;

            if (correo.Length == 0 || clave.Length == 0)
            {
                MostrarError("Escriba su correo y su contraseña.");
                return;
            }

            UsuarioSesion usuario;
            try
            {
                usuario = Usuarios_Logica.IniciarSesion(correo, clave);
            }
            catch (Exception)
            {
                MostrarError("No se pudo conectar con el servidor. Intente de nuevo en unos minutos.");
                return;
            }

            if (usuario == null)
            {
                // Mismo mensaje si falla el correo o la clave
                MostrarError(MensajeCredenciales);
                return;
            }

            Session[UsuarioSesion.ClaveSesion] = usuario;
            Response.Redirect("~/CapaPresentacion/Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void MostrarError(string mensaje)
        {
            litError.Text = HttpUtility.HtmlEncode(mensaje);
            pnlError.Visible = true;
            form1.Attributes["class"] = "login-tarjeta con-error";
        }
    }
}
