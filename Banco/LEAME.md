# proyecto2progra
Proyecto 2 de programación

Aplicación web (ASP.NET Web Forms, C#, .NET Framework 4.7.2) con inicio de sesión y un examen de 20 preguntas sobre una base de datos SQL Server.

## Contenido

 ExamenFinal.sql | Script de la base de datos: tablas, procedimientos, preguntas y respuestas |
 Banco.slnx | Solución para abrir en Visual Studio |
 Banco/| Proyecto web |
 Banco/Login.aspx | Inicio de sesión principal |
 Banco/CapaPresentacion/ | Páginas de la aplicación |
 Banco/CapaLogica/ | Conexión y lógica (usuarios, examen, clientes) |
 Banco/CapaDatos/ | Clases de datos |
 Banco/css, scss, js,fonts,images,Imagenes| Estilos, scripts e imágenes |
 Banco/index.html | Plantilla estática de inicio de sesión, sin conexión a la base |
 Banco/Web.config | Configuración y cadena de conexión |

### Páginas (CapaPresentacion)

- Inicio.aspx: bienvenida con el nombre del usuario y botón para salir.
- Preguntas.aspx: el examen, una pregunta a la vez, con botones Anterior y Siguiente.
-Notafinal.aspx: nota de 0 a 100.
- WebForm1.aspx: segunda pantalla de inicio de sesión, a la que se llega al salir.
- Menu.aspx: menú de navegación.
- Clientes.aspx: administración de clientes (**no funciona**, ver Pendientes).

## Base de datos

- Tablas: Tipo, Roles,Persona,Usuario,Pregunta,Respuesta,Intento,DetalleIntento.
- Procedimientos: crear, listar, modificar y borrar para las tablas principales,además de ValidarLogin.
- Datos iniciales: 2 tipos, 2 roles, 2 personas y 20 preguntas con sus respuestas.

La aplicación todavía no guarda los resultados en Intento ni DetalleIntento.

## Instalación

Requisitos: Visual Studio con desarrollo web de ASP.NET, SQL Server (por ejemplo, Express) y SSMS.

1. En SSMS, cree una base vacía llamada "Examen".
2. Ejecute "ExamenFinal.sql" dentro de esa base.
3. Cree un usuario para entrar (el script no incluye ninguno):
   
   sql
   INSERT INTO Usuario (correo, clave, idRol, idPersona)
   VALUES ('sofia@banco.com', '1234', 1, 1);
   

4. En Banco/Web.config, cambie CURLING\SQLEXPRESS por el nombre de su servidor.
5. Abra Banco.slnx, marque Login.aspx como página de inicio y ejecute.

## Uso
Inicie sesión, seleccione Examen en el menú, responda las preguntas y pulse **Finalizar Examen**. Las preguntas sin contestar cuentan como incorrectas. La nota es el porcentaje de aciertos.

# Pendientes y limitaciones

 Clientes.aspx usa la tabla cliente y los procedimientos sp_ingresar, sp_modificar y sp_eliminar, que no existen en esta base.
 Las contraseñas se guardan y comparan en texto plano. Sirve para pruebas, no para un sistema real.
 El nombre y correo del usuario se guardan en variables static, así que se comparten entre sesiones simultáneas.
 Las páginas internas no comprueban que el usuario haya iniciado sesión.

# Recursos consultados

Para aprender y resolver dudas se consultaron principalmente:

- Videos de YouTube y TikTok.
- Guías sobre programación.
- Reddit y foros de programación.
