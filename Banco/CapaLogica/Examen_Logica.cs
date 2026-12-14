using Banco.Capa_Logica;
using Banco.CapaDatos;
using Banco.CapaPresentacion;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using Banco.CapaLogica;

namespace Banco.CapaLogica
{
    public class Examen_Logica
    {
        public static List<Cls_Preguntas> ObtenerPreguntas()
        {
            List<Cls_Preguntas> preguntasExamen = new List<Cls_Preguntas>();


            SqlConnection Conn = new SqlConnection();

            try
            {

                using (Conn = DBconn.obtenerConexion())
                {
                    SqlCommand cmd = new SqlCommand("ListarPregunta", Conn)
                    {
                        CommandType = CommandType.StoredProcedure
                    };
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            Cls_Preguntas Cls_Preguntas = new Cls_Preguntas();
                            Cls_Preguntas.id = reader.GetInt32(0);
                            Cls_Preguntas.Descripcion = reader.GetString(1);
                            preguntasExamen.Add(Cls_Preguntas);
                        }

                    }
                }
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                return preguntasExamen;
            }
            finally
            {
                Conn.Close();
                Conn.Dispose();
            }

            return preguntasExamen;
        }


        public static List<Cls_Respuetas> ObtenerRespuestas(int codigoPregunta)
        {
            List<Cls_Respuetas> respuestasExamen = new List<Cls_Respuetas>();
            SqlConnection Conn = new SqlConnection();

            try
            {

                using (Conn = DBconn.obtenerConexion())
                {
                    SqlCommand cmd = new SqlCommand("SELECT idRespuesta, Descripcion, Correcta FROM Respuesta WHERE idPregunta = @codigopregunta ORDER BY idRespuesta", Conn);
                    cmd.Parameters.Add(new SqlParameter("@codigopregunta", codigoPregunta));
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            Cls_Respuetas Cls_Respuetas = new Cls_Respuetas();
                            Cls_Respuetas.codigopregunta = codigoPregunta;
                            Cls_Respuetas.id = reader.GetInt32(0);
                            Cls_Respuetas.Descripcion = reader.GetString(1);
                            Cls_Respuetas.correcta = reader.GetBoolean(2);
                            respuestasExamen.Add(Cls_Respuetas);
                        }

                    }
                    Cls_Respuetas.cantidad = respuestasExamen.Count;
                }
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                return respuestasExamen;
            }
            finally
            {
                Conn.Close();
                Conn.Dispose();
            }

            return respuestasExamen;
        }

    }
}