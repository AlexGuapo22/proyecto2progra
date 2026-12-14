using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;

namespace Banco.CapaPresentacion
{
    // Solo la ve el rol Administrador
    public partial class Clientes : PaginaAdmin
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LlenarGrid();
            }
        }

        private void MostrarMensaje(string mensaje, bool esError)
        {
            litMensaje.Text = Server.HtmlEncode(mensaje);
            pnlMensaje.CssClass = esError ? "alerta alerta-error" : "alerta alerta-exito";
            pnlMensaje.Visible = true;
        }

        protected void LlenarGrid()
        {
            try
            {
                string constr = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
                using (SqlConnection con = new SqlConnection(constr))
                using (SqlCommand cmd = new SqlCommand("SELECT * FROM cliente", con))
                {
                    con.Open();
                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        GridView1.DataSource = rdr;
                        GridView1.DataBind();
                    }
                }
            }
            catch (SqlException)
            {
                // La tabla cliente todavía no existe en la base Examen
                MostrarMensaje("El módulo de clientes todavía no está disponible en la base de datos.", true);
            }
        }

        private bool LeerDatos(out int codigo, out string nombre, out int edad, out float saldo)
        {
            nombre = txtnombre.Text.Trim();
            edad = 0;
            saldo = 0;

            bool ok = int.TryParse(txtcodigo.Text, out codigo)
                && nombre.Length > 0
                && int.TryParse(txtedad.Text, out edad)
                && float.TryParse(txtsaldo.Text, NumberStyles.Float, CultureInfo.InvariantCulture, out saldo);

            if (!ok) MostrarMensaje("Complete código, nombre, edad y saldo con valores válidos.", true);
            return ok;
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            int codigo, edad; string nombre; float saldo;
            if (!LeerDatos(out codigo, out nombre, out edad, out saldo)) return;

            Resultado(Capa_Logica.Cliente_Logica.Agregarclientes(codigo, nombre, edad, saldo), "agregado");
        }

        protected void btnEditar_Click(object sender, EventArgs e)
        {
            int codigo, edad; string nombre; float saldo;
            if (!LeerDatos(out codigo, out nombre, out edad, out saldo)) return;

            Resultado(Capa_Logica.Cliente_Logica.Modificarclientes(codigo, nombre, edad, saldo), "modificado");
        }

        protected void btnBorrar_Click(object sender, EventArgs e)
        {
            int codigo;
            if (!int.TryParse(txtcodigo.Text, out codigo))
            {
                MostrarMensaje("Escriba el código del cliente que desea borrar.", true);
                return;
            }

            Resultado(Capa_Logica.Cliente_Logica.Borrarclientes(codigo), "borrado");
        }

        private void Resultado(int filas, string accion)
        {
            if (filas > 0)
            {
                MostrarMensaje("Cliente " + accion + " correctamente.", false);
                LlenarGrid();
            }
            else
            {
                MostrarMensaje("No se pudo completar la operación. Revise los datos.", true);
            }
        }
    }
}
