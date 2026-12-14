# proyecto2progra

Proyecto 2 de programación.

Aplicación web (ASP.NET Web Forms, C#, .NET Framework 4.7.2) con inicio de sesión y un examen de 20 preguntas sobre una base de datos SQL Server.

## Contenido

- `Banco/basedatos/`: scripts `ExamenFinal.sql` y `Actualizacion.sql`.
- `Banco/CapaPresentacion/`: páginas de la aplicación.
- `Banco/CapaLogica/`: conexión y lógica de usuarios y exámenes.
- `Banco/CapaDatos/`: clases para el manejo de datos.
- `Banco/Login.aspx`: inicio de sesión principal.
- `Banco/css/` e `Imagenes/`: estilos e imágenes.
- `Banco/Web.config`: configuración y cadena de conexión.
- `ExamenFinalProgra.slnx`: solución para abrir en Visual Studio.

## Páginas (CapaPresentacion)

- `Site.Master`: página maestra con el menú, el nombre del usuario y la opción de cerrar sesión.
- `PaginaPrivada.cs`: controla el acceso a las páginas internas según la sesión y el rol.
- `Inicio.aspx`: bienvenida con el nombre y el rol del usuario.
- `Preguntas.aspx`: examen con una pregunta a la vez y botones Anterior y Siguiente.
- `Notafinal.aspx`: muestra la nota de 0 a 100.
- `Menu.aspx`: redirige a Inicio.
- `Mantenimiento.aspx`: permite realizar operaciones de mantenimiento de Rol, Tipo, Persona, Usuario, Pregunta y Respuesta (solo Administrador).

Los estilos se encuentran en `css/Site.css`. Las animaciones y los estilos de la página se manejan mediante CSS.

## Base de datos

- Tablas: Tipo, Roles, Persona, Usuario, Pregunta, Respuesta, Intento y DetalleIntento.
- Procedimientos: creación, listado, modificación y eliminación de registros, además de `ValidarLogin`.
- Datos iniciales: 2 tipos, 2 roles, 2 personas y 20 preguntas con sus respuestas.

Cada examen terminado se guarda en las tablas `Intento` y `DetalleIntento`. La página de la nota muestra el historial.

## Instalación

Requisitos: Visual Studio con desarrollo web de ASP.NET, SQL Server (por ejemplo, Express) y SQL Server Management Studio (SSMS).

1. En SSMS, cree una base de datos vacía llamada `Examen`.
2. Ejecute el script `ExamenFinal.sql` dentro de esa base de datos.
3. El script crea dos usuarios de prueba:

   | Correo | Clave | Rol |
   |---|---|---|
   | sofia@uh.com | 1234 | Administrador |
   | maria@uh.com | 1234 | Estudiante |

   Las claves del script están en texto plano solo para poder cargarlas. En el primer inicio de sesión, la aplicación las cambia por un hash PBKDF2 (SHA-256 con sal), por lo que en la tabla ya no queda la clave legible.

4. Ejecute `Actualizacion.sql` si corresponde aplicar las actualizaciones incluidas en ese archivo.
5. En `Banco/Web.config`, cambie el nombre del servidor SQL si su instalación no utiliza `.\SQLEXPRESS`.
6. Abra `ExamenFinalProgra.slnx` en Visual Studio y ejecute el proyecto. El sitio abre directamente `Login.aspx`, según la configuración de `Web.config`.

## Pruebas en Windows

El repositorio incluye el flujo `.github/workflows/compilar.yml`, que permite probar el proyecto en Windows desde la pestaña **Actions** de GitHub.

Las pruebas realizan lo siguiente:

1. Compilan el proyecto con MSBuild y las páginas ASPX.
2. Crean la base de datos con `ExamenFinal.sql` en SQL Server LocalDB.
3. Levantan el sitio en IIS Express y ejecutan `pruebas/PruebasWeb.ps1`.
4. Comprueban el inicio de sesión con los usuarios de prueba, el menú según el rol, el examen, la nota y el cierre de sesión.

Para ejecutar la prueba manualmente en una computadora con Windows, con la base `Examen` creada, utilice:

```powershell
powershell -ExecutionPolicy Bypass -File pruebas\PruebasWeb.ps1 -Servidor ".\SQLEXPRESS"
```

## Uso

Inicie sesión, seleccione Examen en el menú, responda las preguntas y pulse **Finalizar Examen**. Las preguntas sin contestar cuentan como incorrectas. La nota corresponde al porcentaje de aciertos.

## Inicio de sesión y seguridad

- Las claves se guardan con hash PBKDF2 (`CapaLogica/Seguridad.cs`). Si un usuario todavía tiene la clave en texto plano, se migra al hash cuando inicia sesión.
- Al entrar, los datos del usuario (id, correo, nombre y rol) se guardan en la sesión de ASP.NET: `Session["usuario"]`. La sesión vence después de 20 minutos sin uso.
- Sin sesión, cualquier página interna redirige al login.
- `Mantenimiento.aspx` solo está disponible para el rol Administrador.
- Si falla el inicio de sesión, el mensaje es siempre "Correo o contraseña incorrectos".
- La opción **Cerrar sesión** borra la sesión y vuelve al login.

## Recursos consultados

Para aprender y resolver dudas se consultaron principalmente:

- Videos de YouTube y TikTok.
- Guías sobre programación.
- Reddit y foros de programación.
