using System;

namespace Banco.CapaDatos
{
    /// <summary>
    /// Usuario que inició sesión. Se guarda en Session["usuario"],
    /// así cada navegador tiene el suyo (nada es static).
    /// </summary>
    [Serializable]
    public class UsuarioSesion
    {
        public const string ClaveSesion = "usuario";
        public const string RolAdministrador = "Administrador";

        public int IdUsuario { get; set; }
        public string Correo { get; set; }
        public string Nombre { get; set; }
        public int IdRol { get; set; }
        public string Rol { get; set; }

        public bool EsAdministrador
        {
            get { return string.Equals(Rol, RolAdministrador, StringComparison.OrdinalIgnoreCase); }
        }
    }
}
