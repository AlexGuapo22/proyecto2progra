using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Banco.CapaLogica;
using Banco.CapaDatos;

namespace Banco.CapaPresentacion
{
    public partial class Notafinal : PaginaPrivada
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["nota"] == null)
            {
                Response.Redirect("Preguntas.aspx");
                return;
            }

            lblNotaFinal.Text = Session["nota"].ToString();
            gvHistorial.DataSource = Intento_Logica.Historial(Usuario.IdUsuario);
            gvHistorial.DataBind();
        }
    }
}