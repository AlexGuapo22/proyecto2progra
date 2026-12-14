using Banco.CapaDatos;
using Banco.CapaLogica;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Banco.CapaPresentacion
{
    /// <summary>Un solo formulario para los 6 CRUD. La tabla llega en ?tabla=</summary>
    public partial class Mantenimiento : PaginaAdmin
    {
        // tabla -> { columna/parámetro de texto, llave foránea 1, llave foránea 2 }
        private static readonly Dictionary<string, string[]> Tablas = new Dictionary<string, string[]>
        {
            { "Rol",       new[] { "Descripcion", null, null } },
            { "Tipo",      new[] { "Descripcion", null, null } },
            { "Persona",   new[] { "nombre", "Tipo", null } },
            { "Usuario",   new[] { "correo", "Rol", "Persona" } },
            { "Pregunta",  new[] { "Descripcion", null, null } },
            { "Respuesta", new[] { "Descripcion", "Pregunta", null } }
        };

        private string Tabla
        {
            get
            {
                string t = Request.QueryString["tabla"];
                return t != null && Tablas.ContainsKey(t) ? t : "Rol";
            }
        }

        private int IdElegido
        {
            get { return (int)(ViewState["id"] ?? 0); }
            set { ViewState["id"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            string[] c = Tablas[Tabla];
            litTitulo.Text = "Mantenimiento de " + Tabla;
            lblTexto.Text = c[0];
            Llenar(ph1, lbl1, ddl1, c[1]);
            Llenar(ph2, lbl2, ddl2, c[2]);
            phClave.Visible = Tabla == "Usuario";
            chkCorrecta.Visible = Tabla == "Respuesta";
            Refrescar();
        }

        private void Llenar(PlaceHolder panel, Label etiqueta, DropDownList lista, string fk)
        {
            panel.Visible = fk != null;
            if (fk == null) return;
            DataTable datos = Datos.Consultar("Listar" + fk);
            etiqueta.Text = fk;
            lista.DataSource = datos;
            lista.DataValueField = datos.Columns[0].ColumnName;
            lista.DataTextField = datos.Columns[1].ColumnName;
            lista.DataBind();
        }

        private void Refrescar()
        {
            gv.DataSource = Datos.Consultar("Listar" + Tabla);
            gv.DataKeyNames = new[] { ((DataTable)gv.DataSource).Columns[0].ColumnName };
            gv.DataBind();
        }

        private DataRow Fila(int id)
        {
            foreach (DataRow f in Datos.Consultar("Listar" + Tabla).Rows)
                if (Convert.ToInt32(f[0]) == id) return f;
            return null;
        }

        private void Limpiar()
        {
            IdElegido = 0;
            gv.SelectedIndex = -1;
            txtTexto.Text = "";
            chkCorrecta.Checked = false;
        }

        protected void gv_SelectedIndexChanged(object sender, EventArgs e)
        {
            DataRow f = Fila((int)gv.SelectedDataKey.Value);
            if (f == null) return;
            IdElegido = Convert.ToInt32(f[0]);
            string[] c = Tablas[Tabla];
            txtTexto.Text = f[c[0]].ToString();
            if (c[1] != null) ddl1.SelectedValue = f["id" + c[1]].ToString();
            if (c[2] != null) ddl2.SelectedValue = f["id" + c[2]].ToString();
            if (Tabla == "Respuesta") chkCorrecta.Checked = (bool)f["Correcta"];
        }

        protected void btnNuevo_Click(object sender, EventArgs e)
        {
            Limpiar();
        }

        // Evita que el administrador se quede sin acceso
        private bool Protegido()
        {
            if (IdElegido == 0) return false;
            if (Tabla == "Usuario") return IdElegido == Usuario.IdUsuario;
            return Tabla == "Rol" && Fila(IdElegido)["Descripcion"].ToString() == UsuarioSesion.RolAdministrador;
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            string[] c = Tablas[Tabla];
            string texto = txtTexto.Text.Trim();
            bool nuevo = IdElegido == 0;
            if (texto == "" || (nuevo && Tabla == "Usuario" && txtClave.Text == ""))
            {
                lblMensaje.Text = "Complete todos los campos.";
                return;
            }
            if (Protegido())
            {
                lblMensaje.Text = "No puede modificar su propio usuario ni el rol Administrador.";
                return;
            }

            var p = new Dictionary<string, object> { { "@" + c[0], texto } };
            if (c[1] != null) p.Add("@id" + c[1], int.Parse(ddl1.SelectedValue));
            if (c[2] != null) p.Add("@id" + c[2], int.Parse(ddl2.SelectedValue));
            if (Tabla == "Respuesta") p.Add("@Correcta", chkCorrecta.Checked);
            if (!nuevo) p.Add("@id" + Tabla, IdElegido);
            if (nuevo && Tabla == "Usuario") p.Add("@clave", Seguridad.HashearClave(txtClave.Text));

            Intentar(() =>
            {
                Datos.Ejecutar((nuevo ? "Crear" : "Modificar") + Tabla, p);
                if (!nuevo && Tabla == "Usuario" && txtClave.Text != "")
                    Datos.Ejecutar("ActualizarClave", new Dictionary<string, object>
                        { { "@idUsuario", IdElegido }, { "@clave", Seguridad.HashearClave(txtClave.Text) } });
            });
        }

        protected void btnBorrar_Click(object sender, EventArgs e)
        {
            if (IdElegido == 0) { lblMensaje.Text = "Seleccione un registro."; return; }
            if (Protegido()) { lblMensaje.Text = "No puede eliminar su propio usuario ni el rol Administrador."; return; }
            Intentar(() => Datos.Ejecutar("Borrar" + Tabla, new Dictionary<string, object> { { "@id" + Tabla, IdElegido } }));
        }

        private void Intentar(Action accion)
        {
            try
            {
                accion();
                Limpiar();
                Refrescar();
                lblMensaje.Text = "Cambios guardados.";
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547) lblMensaje.Text = "No se puede: hay datos relacionados con este registro.";
                else if (ex.Number == 2601 || ex.Number == 2627) lblMensaje.Text = "Dato repetido (correo ya usado o la pregunta ya tiene respuesta correcta).";
                else if (ex.Number == 50000) lblMensaje.Text = Server.HtmlEncode(ex.Message);
                else throw;
            }
        }
    }
}
