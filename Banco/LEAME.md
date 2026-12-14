# proyecto2progra
Proyecto 2 de programación

Aplicación web (ASP.NET Web Forms, C#, .NET Framework 4.7.2) con inicio de sesión y un examen de 20 preguntas sobre una base de datos SQL Server.

## Contenido

 ExamenFinal.sql | Script de la base de datos: tablas, procedimientos, preguntas y respuestas |
 ExamenFinalProgra.slnx | Solución para abrir en Visual Studio |
 Banco/| Proyecto web |
 Banco/Login.aspx | Inicio de sesión principal |
 Banco/CapaPresentacion/ | Páginas de la aplicación |
 Banco/CapaLogica/ | Conexión y lógica (usuarios, examen, clientes) |
 Banco/CapaDatos/ | Clases de datos |
 Banco/css, Imagenes | Estilos e imágenes (el sitio no usa JavaScript) |
 Banco/Web.config | Configuración y cadena de conexión |

### Páginas (CapaPresentacion)

- Site.Master: página maestra con el menú (cambia según el rol), el nombre del usuario y "Cerrar sesión".
- PaginaPrivada.cs: las páginas internas heredan de PaginaPrivada (exige sesión) o PaginaAdmin (exige rol Administrador).
- Inicio.aspx: bienvenida con el nombre y el rol del usuario.
- Preguntas.aspx: el examen, una pregunta a la vez, con botones Anterior y Siguiente.
-Notafinal.aspx: nota de 0 a 100.
- Menu.aspx: redirige a Inicio (el menú ahora está en Site.Master).
- Clientes.aspx: administración de clientes, solo para el rol Administrador (la tabla todavía no existe, ver Pendientes).

Todos los estilos están en una sola hoja externa: `css/Site.css` (login con animaciones, menú adaptable a celular y examen). Las animaciones son solo CSS: el sitio no usa JavaScript.

## Base de datos

- Tablas: Tipo, Roles,Persona,Usuario,Pregunta,Respuesta,Intento,DetalleIntento.
- Procedimientos: crear, listar, modificar y borrar para las tablas principales,además de ValidarLogin.
- Datos iniciales: 2 tipos, 2 roles, 2 personas y 20 preguntas con sus respuestas.

La aplicación todavía no guarda los resultados en Intento ni DetalleIntento.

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

4. En Banco/Web.config, si su servidor no es .\SQLEXPRESS, cambie ese nombre por el de su servidor.
5. Abra ExamenFinalProgra.slnx y ejecute. El sitio abre directamente Login.aspx (está configurado en Web.config).

## Pruebas en Windows

Cada vez que se sube un cambio a GitHub, `.github/workflows/compilar.yml` prueba el proyecto en Windows (pestaña **Actions** del repositorio):

1. Compila el proyecto con MSBuild (el mismo compilador de Visual Studio) y compila todas las páginas ASPX.
2. Crea la base con `ExamenFinal.sql` en SQL Server LocalDB.
3. Levanta el sitio en IIS Express y corre `pruebas/PruebasWeb.ps1`: login con maria y sofia, menú según el rol, examen completo (nota 100 con todas correctas), botón Anterior y cerrar sesión.

Para correr la misma prueba en una computadora con Windows (con la base Examen ya creada):

```
powershell -ExecutionPolicy Bypass -File pruebas\PruebasWeb.ps1 -Servidor ".\SQLEXPRESS"
```

## Uso
Inicie sesión, seleccione Examen en el menú, responda las preguntas y pulse **Finalizar Examen**. Las preguntas sin contestar cuentan como incorrectas. La nota es el porcentaje de aciertos.

# Pendientes y limitaciones

 Clientes.aspx usa la tabla cliente y los procedimientos sp_ingresar, sp_modificar y sp_eliminar, que no existen en esta base.

## Inicio de sesión y seguridad

- Las claves se guardan con hash PBKDF2 (`CapaLogica/Seguridad.cs`). Si un usuario todavía tiene la clave en texto plano, se migra al hash cuando inicia sesión.
- Al entrar, el usuario (id, correo, nombre y rol) se guarda en la sesión de ASP.NET: `Session["usuario"]`. La sesión vence a los 20 minutos sin uso.
- Sin sesión, cualquier página interna redirige al login. Clientes.aspx solo la ve el rol Administrador; un estudiante que la abre vuelve al inicio con un aviso.
- Si falla el inicio de sesión, el mensaje es siempre "Correo o contraseña incorrectos.": no dice cuál de los dos falló.
- "Cerrar sesión" (en el menú) borra la sesión y vuelve al login.

# Recursos consultados

Para aprender y resolver dudas se consultaron principalmente:

- Videos de YouTube y TikTok.
- Guías sobre programación.
- Reddit y foros de programación.
