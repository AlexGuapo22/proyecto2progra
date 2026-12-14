using Banco.Capa_Logica;
using Banco.CapaDatos;
using System;
using System.Collections.Generic;
using System.Data;

namespace Banco.CapaLogica
{
    public static class Intento_Logica
    {
        /// <summary>Guarda intento, detalle y nota en una transacción: todo o nada.</summary>
        public static void Guardar(int idUsuario, List<Cls_Preguntas> preguntas, int[] elegidas, double nota)
        {
            using (var conexion = DBconn.obtenerConexion())
            using (var tx = conexion.BeginTransaction())
            {
                var cmd = Datos.Comando("CrearIntento", conexion, new Dictionary<string, object> { { "@idUsuario", idUsuario } });
                cmd.Transaction = tx;
                int idIntento = Convert.ToInt32(cmd.ExecuteScalar());

                for (int i = 0; i < preguntas.Count; i++)
                {
                    cmd = Datos.Comando("CrearDetalleIntento", conexion, new Dictionary<string, object>
                    {
                        { "@idIntento", idIntento },
                        { "@idPregunta", preguntas[i].id },
                        { "@idRespuesta", elegidas[i] == 0 ? (object)DBNull.Value : elegidas[i] }
                    });
                    cmd.Transaction = tx;
                    cmd.ExecuteNonQuery();
                }

                cmd = Datos.Comando("ModificarIntento", conexion, new Dictionary<string, object>
                    { { "@idIntento", idIntento }, { "@nota", (decimal)nota } });
                cmd.Transaction = tx;
                cmd.ExecuteNonQuery();
                tx.Commit();
            }
        }

        public static DataTable Historial(int idUsuario)
        {
            return Datos.Consultar("ListarIntentoPorUsuario", new Dictionary<string, object> { { "@idUsuario", idUsuario } });
        }
    }
}
