using Banco.Capa_Logica;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Banco.CapaDatos
{
    /// <summary>Único punto para llamar procedimientos almacenados con parámetros.</summary>
    public static class Datos
    {
        public static SqlCommand Comando(string procedimiento, SqlConnection conexion, Dictionary<string, object> parametros)
        {
            var comando = new SqlCommand(procedimiento, conexion) { CommandType = CommandType.StoredProcedure };
            if (parametros != null)
                foreach (var p in parametros) comando.Parameters.AddWithValue(p.Key, p.Value);
            return comando;
        }

        public static DataTable Consultar(string procedimiento, Dictionary<string, object> parametros = null)
        {
            using (var conexion = DBconn.obtenerConexion())
            using (var adaptador = new SqlDataAdapter(Comando(procedimiento, conexion, parametros)))
            {
                var tabla = new DataTable();
                adaptador.Fill(tabla);
                return tabla;
            }
        }

        public static void Ejecutar(string procedimiento, Dictionary<string, object> parametros)
        {
            using (var conexion = DBconn.obtenerConexion())
                Comando(procedimiento, conexion, parametros).ExecuteNonQuery();
        }
    }
}
