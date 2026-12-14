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


        public static int validausuario(string correo, string clave)
        {

            int resultado = 0;

            cls_usuarios.correo = correo;
            cls_usuarios.clave = clave;

            string connectionString = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;

            try
            {
                using (SqlConnection conexion = new SqlConnection(connectionString))
                using (SqlCommand comando = new SqlCommand("SELECT u.correo, u.clave, p.nombre FROM Usuario u INNER JOIN Persona p ON p.idPersona = u.idPersona WHERE u.correo = @correo AND u.clave = @clave", conexion))
                {
                    // Usar parámetros evita inyección SQL
                    comando.Parameters.AddWithValue("@correo", cls_usuarios.correo);
                    comando.Parameters.AddWithValue("@clave", cls_usuarios.clave);

                    conexion.Open();
                    using (SqlDataReader registro = comando.ExecuteReader())
                    {
                        if (registro.Read())
                        {
                            cls_usuarios.SetNombre(registro["nombre"].ToString());
                            return resultado = 1; // Usuario válido
                        }
                        else
                        {
                            return resultado = 0; // Usuario inválido
                        }
                    }
                }
            }
            catch (Exception)
            {

                throw;
            }

        }
    }

}
