using Banco.CapaDatos;
using System;

namespace Banco.CapaPresentacion
{
    /// <summary>
    /// Página interna: solo se abre con sesión iniciada.
    /// Sin sesión, vuelve al login.
    /// </summary>
    public class PaginaPrivada : System.Web.UI.Page
    {
        protected UsuarioSesion Usuario
        {
            get { return Session[UsuarioSesion.ClaveSesion] as UsuarioSesion; }
        }

        protected override void OnInit(EventArgs e)
        {
            // Que el navegador no muestre páginas internas desde caché después de salir
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            if (Usuario == null)
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            base.OnInit(e);
        }
    }

    /// <summary>
    /// Página de administración: además de la sesión, exige rol Administrador.
    /// </summary>
    public class PaginaAdmin : PaginaPrivada
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            if (Usuario != null && !Usuario.EsAdministrador)
            {
                Response.Redirect("~/CapaPresentacion/Inicio.aspx?acceso=denegado", true);
            }
        }
    }
}
