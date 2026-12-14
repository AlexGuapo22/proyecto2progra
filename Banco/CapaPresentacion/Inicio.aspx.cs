using System;

namespace Banco.CapaPresentacion
{
    public partial class Inicio : PaginaPrivada
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            lblnombre.Text = "Bienvenido, " + Server.HtmlEncode(Usuario.Nombre);
            litRol.Text = Server.HtmlEncode(Usuario.Rol);
            phAdmin.Visible = Usuario.EsAdministrador;

            // Llega aquí cuando un estudiante intenta abrir una página de administración
            pnlAviso.Visible = Request.QueryString["acceso"] == "denegado";
        }
    }
}
