# proyecto2progra
Proyecto 2 de programación

Aplicación web (ASP.NET Web Forms, C#, .NET Framework 4.7.2) con inicio de sesión y un examen de 20 preguntas sobre una base de datos SQL Server.

## Contenido

- `Banco/basedatos/`: `ExamenFinal.sql` y `Actualizacion.sql`.
- `Banco/CapaPresentacion/`, `CapaLogica/`, `CapaDatos/`: páginas, lógica y datos.
- `ExamenFinalProgra.slnx`: solución de Visual Studio.

### Páginas (CapaPresentacion)

- Site.Master: página maestra con el menú (cambia según el rol), el nombre del usuario y "Cerrar sesión".
- PaginaPrivada.cs: las páginas internas heredan de PaginaPrivada (exige sesión) o PaginaAdmin (exige rol Administrador).
- Inicio.aspx: bienvenida con el nombre y el rol del usuario.
- Preguntas.aspx: el examen, una pregunta a la vez, con botones Anterior y Siguiente.
-Notafinal.aspx: nota de 0 a 100.
- Menu.aspx: redirige a Inicio (el menú ahora está en Site.Master).
- Mantenimiento.aspx: CRUD de Rol, Tipo, Persona, Usuario, Pregunta y Respuesta (solo Administrador).

Todos los estilos están en una sola hoja externa: `css/Site.css` (login con animaciones, menú adaptable a celular y examen).

## Base de datos

- Tablas: Tipo, Roles,Persona,Usuario,Pregunta,Respuesta,Intento,DetalleIntento.
- Procedimientos: crear, listar, modificar y borrar para las tablas principales,además de ValidarLogin.
- Datos iniciales: 2 tipos, 2 roles, 2 personas y 20 preguntas con sus respuestas.

Cada examen terminado se guarda en Intento y DetalleIntento; la página de la nota muestra el historial.

## Instalación

Requisitos: Visual Studio con desarrollo web de ASP.NET, SQL Server (por ejemplo, Express) y SSMS.

1. En SSMS, cree una base vacía llamada "Examen".
2. Ejecute "ExamenFinal.sql" dentro de esa base.
3. El script ya crea dos usuarios de prueba:

   | Correo | Clave | Rol |
   |---|---|---|
   | sofia@uh.com | 1234 | Administrador |
   | maria@uh.com | 1234 | Estudiante |

   Las claves del script están en texto plano solo para poder cargarlas. En el primer inicio de sesión, la aplicación las cambia por un hash PBKDF2 (SHA-256 con sal), así que en la tabla ya no queda la clave legible.

4. Ejecute `Actualizacion.sql`.
5. En Banco/Web.config, cambie el nombre del servidor por el suyo.
6. Abra ExamenFinalProgra.slnx, marque Login.aspx como página de inicio y ejecute.

## Uso
Inicie sesión, seleccione Examen en el menú, responda las preguntas y pulse **Finalizar Examen**. Las preguntas sin contestar cuentan como incorrectas. La nota es el porcentaje de aciertos.

## Inicio de sesión y seguridad

- Las claves se guardan con hash PBKDF2 (`CapaLogica/Seguridad.cs`). Si un usuario todavía tiene la clave en texto plano, se migra al hash cuando inicia sesión.
- Al entrar, el usuario (id, correo, nombre y rol) se guarda en la sesión de ASP.NET: `Session["usuario"]`. La sesión vence a los 20 minutos sin uso.
- Sin sesión, cualquier página interna redirige al login. Mantenimiento.aspx solo la ve el rol Administrador; un estudiante que la abre vuelve al inicio con un aviso.
- Si falla el inicio de sesión, el mensaje es siempre "Correo o contraseña incorrectos.": no dice cuál de los dos falló.
- "Cerrar sesión" (en el menú) borra la sesión y vuelve al login.

# Recursos consultados

Para aprender y resolver dudas se consultaron principalmente:

- Videos de YouTube y TikTok.
- Guías sobre programación.
- Reddit y foros de programación.
