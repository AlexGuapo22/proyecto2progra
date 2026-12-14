using Banco.CapaDatos;
using Banco.CapaLogica;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;

namespace Banco.CapaPresentacion
{
    public partial class Preguntas : PaginaPrivada
    {
        // Cada usuario conserva su avance en ViewState (nada es static)
        private int Indice
        {
            get { return (int)(ViewState["indice"] ?? 0); }
            set { ViewState["indice"] = value; }
        }

        // idRespuesta elegida en cada pregunta (0 = sin contestar)
        private int[] Elegidas
        {
            get { return (int[])ViewState["elegidas"]; }
            set { ViewState["elegidas"] = value; }
        }

        private RadioButton[] Opciones
        {
            get { return new[] { RadioButton1, RadioButton2, RadioButton3, RadioButton4 }; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                List<Cls_Preguntas> preguntas = Examen_Logica.ObtenerPreguntas();
                if (preguntas.Count == 0)
                {
                    lblpregunta.Text = "No se encontraron preguntas. Revise la base de datos.";
                    foreach (RadioButton opcion in Opciones) opcion.Visible = false;
                    btnAnterior.Visible = false;
                    btnsiguiente.Visible = false;
                    return;
                }

                Elegidas = new int[preguntas.Count];
                Mostrar(preguntas);
            }
        }

        private void Mostrar(List<Cls_Preguntas> preguntas)
        {
            Cls_Preguntas pregunta = preguntas[Indice];
            List<Cls_Respuetas> respuestas = Examen_Logica.ObtenerRespuestas(pregunta.id);

            lblpregunta.Text = "Pregunta " + (Indice + 1) + " de " + preguntas.Count + ": " + pregunta.Descripcion;

            RadioButton[] opciones = Opciones;
            for (int i = 0; i < opciones.Length; i++)
            {
                bool existe = i < respuestas.Count;
                opciones[i].Visible = existe;
                opciones[i].Text = existe ? respuestas[i].Descripcion : string.Empty;
                opciones[i].Checked = existe && respuestas[i].id == Elegidas[Indice];
            }

            btnAnterior.Enabled = Indice > 0;
            btnsiguiente.Text = Indice == preguntas.Count - 1 ? "Finalizar Examen" : "Siguiente";
        }

        // Guarda la opcion marcada; cambiarla no suma puntos dos veces
        private void GuardarRespuesta(List<Cls_Preguntas> preguntas)
        {
            List<Cls_Respuetas> respuestas = Examen_Logica.ObtenerRespuestas(preguntas[Indice].id);
            RadioButton[] opciones = Opciones;
            int[] elegidas = Elegidas;

            for (int i = 0; i < opciones.Length && i < respuestas.Count; i++)
            {
                if (opciones[i].Checked) elegidas[Indice] = respuestas[i].id;
            }

            Elegidas = elegidas;
        }

        protected void btnsiguiente_Click(object sender, EventArgs e)
        {
            List<Cls_Preguntas> preguntas = Examen_Logica.ObtenerPreguntas();
            if (preguntas.Count != Elegidas.Length)
            {
                Response.Redirect("Preguntas.aspx");
                return;
            }

            GuardarRespuesta(preguntas);

            if (Indice < preguntas.Count - 1)
            {
                Indice++;
                Mostrar(preguntas);
                return;
            }

            int aciertos = 0;
            for (int i = 0; i < preguntas.Count; i++)
            {
                if (Examen_Logica.ObtenerRespuestas(preguntas[i].id)
                        .Any(r => r.id == Elegidas[i] && r.correcta))
                {
                    aciertos++;
                }
            }

            double nota = Math.Round(aciertos * 100.0 / preguntas.Count, 2);
            Intento_Logica.Guardar(Usuario.IdUsuario, preguntas, Elegidas, nota);
            Session["nota"] = nota;
            Response.Redirect("Notafinal.aspx");
        }

        protected void btnAnterior_Click(object sender, EventArgs e)
        {
            List<Cls_Preguntas> preguntas = Examen_Logica.ObtenerPreguntas();
            if (preguntas.Count != Elegidas.Length)
            {
                Response.Redirect("Preguntas.aspx");
                return;
            }

            GuardarRespuesta(preguntas);
            if (Indice > 0) Indice--;
            Mostrar(preguntas);
        }
    }
}
