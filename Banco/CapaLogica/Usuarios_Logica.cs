using Banco.CapaDatos;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace Banco.CapaLogica
{
    public class Usuarios_Logica
    {
        /// <summary>
        /// Valida correo y clave contra la tabla Usuario.
        /// Devuelve el usuario (con nombre y rol) o null si el correo o la clave no coinciden.
        /// Si la clave guardada estaba en texto plano, la reemplaza por su hash.
        /// </summary>
        public static UsuarioSesion IniciarSesion(string correo, string clave)
        {
            if (string.IsNullOrWhiteSpace(correo) || string.IsNullOrEmpty(clave)) return null;

            string connectionString = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;

            using (SqlConnection conexion = new SqlConnection(connectionString))
            {
                conexion.Open();

                UsuarioSesion usuario = null;
                string claveGuardada = null;

                using (SqlCommand comando = new SqlCommand(
                    "SELECT u.idUsuario, u.correo, u.clave, u.idRol, r.Descripcion AS rol, p.nombre " +
                    "FROM Usuario u " +
                    "INNER JOIN Persona p ON p.idPersona = u.idPersona " +
                    "INNER JOIN Roles r ON r.idRol = u.idRol " +
                    "WHERE u.correo = @correo", conexion))
                {
                    // Usar parámetros evita inyección SQL
                    comando.Parameters.AddWithValue("@correo", correo.Trim());

                    using (SqlDataReader registro = comando.ExecuteReader())
                    {
                        if (registro.Read())
                        {
                            claveGuardada = registro["clave"].ToString();
                            usuario = new UsuarioSesion
                            {
                                IdUsuario = Convert.ToInt32(registro["idUsuario"]),
                                Correo = registro["correo"].ToString(),
                                Nombre = registro["nombre"].ToString(),
                                IdRol = Convert.ToInt32(registro["idRol"]),
                                Rol = registro["rol"].ToString()
                            };
                        }
                    }
                }

                if (usuario == null || !Seguridad.VerificarClave(clave, claveGuardada))
                {
                    return null; // No se dice si falló el correo o la clave
                }

                if (Seguridad.EsTextoPlano(claveGuardada))
                {
                    using (SqlCommand actualizar = new SqlCommand(
                        "UPDATE Usuario SET clave = @clave WHERE idUsuario = @id", conexion))
                    {
                        actualizar.Parameters.AddWithValue("@clave", Seguridad.HashearClave(clave));
                        actualizar.Parameters.AddWithValue("@id", usuario.IdUsuario);
                        actualizar.ExecuteNonQuery();
                    }
                }

                return usuario;
            }
        }

        /// <summary>
        /// Versión anterior (1 = válido, 0 = inválido). Se conserva por compatibilidad;
        /// las páginas nuevas usan IniciarSesion y guardan el usuario en la sesión.
        /// </summary>
        public static int validausuario(string correo, string clave)
        {
            UsuarioSesion usuario = IniciarSesion(correo, clave);
            if (usuario == null) return 0;

            cls_usuarios.correo = usuario.Correo;
            cls_usuarios.SetNombre(usuario.Nombre);
            return 1;
        }
    }

}
