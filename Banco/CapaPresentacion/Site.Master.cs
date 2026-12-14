using Banco.CapaDatos;
using System;
using System.IO;

namespace Banco.CapaPresentacion
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            UsuarioSesion usuario = Session[UsuarioSesion.ClaveSesion] as UsuarioSesion;
            if (usuario == null) return; // PaginaPrivada ya redirige al login

            litNombre.Text = Server.HtmlEncode(usuario.Nombre);
            litRol.Text = Server.HtmlEncode(usuario.Rol);

            // El menú cambia según el rol
            phAdmin.Visible = usuario.EsAdministrador;
        }

        protected void lnkSalir_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        /// <summary>Marca en el menú la página que está abierta.</summary>
        protected string Activo(string pagina)
        {
            string actual = Path.GetFileName(Request.Path);
            return string.Equals(actual, pagina, StringComparison.OrdinalIgnoreCase) ? "activo" : "";
        }
    }
}
