using System;

namespace Banco.CapaPresentacion
{
    public partial class Menu : PaginaPrivada
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // El menú está en Site.Master y cambia según el rol
            Response.Redirect("Inicio.aspx");
        }
    }
}
