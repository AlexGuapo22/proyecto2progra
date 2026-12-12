
Create table Tipo
(
idTipo INT IDENTITY(1,1) PRIMARY KEY,
descripcion varchar(30) not null
)
GO
INSERT INTO Tipo(descripcion) VALUES ('Estudiante'),('Docente');
Go

Create table Roles
(
idRol INT IDENTITY(1,1) PRIMARY KEY,
Descripcion varchar(50)not null

)
GO
INSERT INTO Roles(Descripcion) VALUES ('Administrador'),('Estudiante')
GO


Create table Persona
(
idPersona INT IDENTITY(1,1) PRIMARY KEY,
nombre VARCHAR(100) NOT NULL,
idTipo INT NOT NULL FOREIGN KEY REFERENCES Tipo(idTipo)
)
GO

INSERT INTO Persona(nombre, idTipo) VALUES ('Sofia', 2),('María López', 1)
GO

Create table Usuario
(
idusuario INT IDENTITY(1,1) PRIMARY KEY,
correo VARCHAR(50)NOT NULL,
clave VARCHAR(255) NOT NULL,
idRol INT NOT NULL FOREIGN KEY REFERENCES Roles(idRol),
idPersona INT NOT NULL FOREIGN KEY REFERENCES Persona(idPersona)

)
GO
CREATE UNIQUE INDEX UX_Usuario_Correo ON Usuario(correo);
GO
Create table Pregunta
(
idPregunta INT IDENTITY(1,1) PRIMARY KEY,
Descripcion VARCHAR(255) NOT NULL
)
GO
Create table Respuesta
(
idRespuesta INT IDENTITY(1,1) PRIMARY KEY,
Descripcion VARCHAR(255),
idPregunta INT NOT NULL FOREIGN KEY REFERENCES Pregunta(idPregunta),
Correcta BIT NOT NULL
)
GO
CREATE UNIQUE INDEX UX_Respuesta_UnaCorrecta ON dbo.Respuesta(idPregunta) WHERE correcta = 1;
GO

Create table Intento
(
idIntento int IDENTITY(1,1) PRIMARY KEY,
idUsuario int NOT NULL FOREIGN KEY REFERENCES Usuario(idUsuario),
fecha DATETIME not null DEFAULT GETDATE(),
nota DECIMAL(5,2) null CHECK (nota IS NULL OR(nota >= 0 AND nota <= 100))
)
GO

Create table DetalleIntento
(
idDetalle int IDENTITY(1,1) PRIMARY KEY,
idIntento int not null FOREIGN KEY REFERENCES Intento(idIntento),
idPregunta int not null FOREIGN KEY  REFERENCES Pregunta(idPregunta),
idRespuesta int null FOREIGN KEY  REFERENCES Respuesta(idRespuesta),
CONSTRAINT UQ_DetalleIntento UNIQUE (idIntento, idPregunta)
)
GO

CREATE PROCEDURE CrearRol
	@Descripcion varchar(50)
as
  begin
		INSERT INTO Roles(Descripcion) VALUES (@Descripcion);
END;
GO



CREATE PROCEDURE ListarRol
as
	begin
		Select * from Roles;
END;
GO


CREATE PROCEDURE ModificarRol
	@idRol INT,
	@Descripcion varchar(50)
as
	begin
	UPDATE Roles SET Descripcion = @Descripcion WHERE idRol = @idRol;
END;
GO


CREATE PROCEDURE BorrarRol
	@idRol INT
as
	begin
		DELETE FROM Roles WHERE idRol = @idRol;
END;
GO



CREATE PROCEDURE CrearTipo
	@Descripcion VARCHAR(30)
as
	begin
	INSERT INTO Tipo(Descripcion) VALUES (@Descripcion);
END;
GO


CREATE PROCEDURE ListarTipo
as 
	begin
	SELECT * FROM Tipo;
END;
GO


CREATE PROCEDURE ModificarTipo
	@idTipo INT,
	@Descripcion VARCHAR(30)
as 
	begin
		UPDATE Tipo SET Descripcion = @Descripcion	WHERE idTipo = @idTipo;
END;
GO

CREATE PROCEDURE BorrarTipo
    @idTipo INT
AS
BEGIN
    DELETE FROM Tipo  WHERE idTipo = @idTipo;
END;
GO




-- 1. CREAR PERSONA
CREATE OR ALTER PROCEDURE CrearPersona
    @nombre VARCHAR(100),
    @idTipo INT
AS
BEGIN
    INSERT INTO Persona (nombre, idTipo)
    VALUES (@nombre, @idTipo);
END;
GO

-- 2. LISTAR PERSONAS
CREATE PROCEDURE ListarPersona
AS
BEGIN
    SELECT * FROM Persona ;
END;
GO

-- 3. MODIFICAR PERSONA
CREATE OR ALTER PROCEDURE ModificarPersona
    @idPersona INT,
    @nombre VARCHAR(100),
    @idTipo INT
AS
BEGIN
    UPDATE Persona	SET	nombre = @nombre, idTipo = @idTipo  WHERE idPersona = @idPersona;
END;
GO

-- 4. ELIMINAR PERSONA
CREATE PROCEDURE BorrarPersona
    @idPersona INT
AS
BEGIN
    DELETE FROM Persona WHERE idPersona = @idPersona;
END;
GO



CREATE PROCEDURE CrearUsuario
	@correo varchar(50),
	@clave varchar(255),
    @idRol INT,
    @idPersona INT
AS
BEGIN
    INSERT INTO Usuario (correo, clave, idRol, idPersona) VALUES (@correo, @clave, @idRol, @idPersona);
END;
GO

CREATE PROCEDURE ListarUsuario
AS
BEGIN
    SELECT * FROM Usuario;
END;
GO

CREATE PROCEDURE ModificarUsuario
    @idUsuario INT,
    @correo VARCHAR(50),
    @idRol INT,
    @idPersona INT
AS
BEGIN
    UPDATE Usuario SET correo = @correo, idRol = @idRol, idPersona = @idPersona WHERE idUsuario = @idUsuario;
END;
GO

CREATE PROCEDURE BorrarUsuario
    @idUsuario INT
AS
BEGIN
    DELETE FROM Usuario WHERE idUsuario = @idUsuario;
END;
GO




CREATE PROCEDURE CrearPregunta
    @Descripcion varchar(50)
as
    begin
    INSERT INTO Pregunta(Descripcion) VALUES(@Descripcion);
END;
GO
CREATE PROCEDURE ListarPregunta
as
    begin
    SELECT * FROM Pregunta
END;
GO

CREATE PROCEDURE ModificarPregunta
    @idPregunta INT,
    @Descripcion varchar(50)
as
    begin
    UPDATE Pregunta SET Descripcion = @Descripcion WHERE idPregunta = @idPregunta;
END;
GO

CREATE PROCEDURE BorrarPregunta
    @idPregunta INT
as
    begin
    IF EXISTS(SELECT 1 FROM Respuesta WHERE idPregunta = @idPregunta)
    begin
        RAISERROR('No se puede eliminar porque tiene respuestas asociadas', 16,1);
        RETURN;
    END;
    IF EXISTS (SELECT 1 FROM DetalleIntento WHERE idPregunta = @idPregunta )
    BEGIN
        RAISERROR('No se puede eliminar: la pregunta está asociada a un intento de examen.', 16, 1);
        RETURN;
    END;
    DELETE FROM Pregunta WHERE idPregunta = @idPregunta;
END;
GO






CREATE PROCEDURE CrearRespuesta
    @Descripcion varchar(50),
    @idPregunta INT,
    @Correcta bit
as
    begin
    INSERT INTO Respuesta(Descripcion, idPregunta, Correcta) VALUES (@Descripcion, @idPregunta, @Correcta);
END;
GO

CREATE PROCEDURE ListarRespuesta
as
    begin
    SELECT * FROM Respuesta
END;
GO


CREATE PROCEDURE ModificarRespuesta
    @idRespuesta INT,
    @Descripcion varchar(50),
    @idPregunta INT,
    @Correcta bit
as 
    begin
       UPDATE Respuesta SET Descripcion = @Descripcion, idPregunta = @idPregunta, Correcta = @Correcta WHERE idRespuesta = @idRespuesta;
END;
GO

CREATE PROCEDURE BorrarRespuesta
    @idRespuesta INT
as
    begin
        IF EXISTS( SELECT 1 FROM DetalleIntento WHERE idRespuesta = @idRespuesta)
        begin
            RAISERROR('No se puede eliminar: esta respuesta ya fue utilizada en un examen.', 16, 1);
            RETURN;
        END;

        DELETE FROM Respuesta WHERE idRespuesta = @idRespuesta;
END;
GO




CREATE OR ALTER PROCEDURE CrearIntento
    @idUsuario INT
as 
    begin 
    INSERT INTO Intento(idUsuario) VALUES (@idUsuario);
END;
GO

CREATE PROCEDURE ListarIntento
as
    begin
    SELECT * FROM Intento;
END;
GO



CREATE PROCEDURE ModificarIntento
    @idIntento INT,
    @nota DECIMAL(5,2)
AS
BEGIN
    UPDATE Intento SET nota = @nota WHERE idIntento = @idIntento;
END;
GO



   

CREATE PROCEDURE CrearDetalleIntento
    @idIntento INT,
    @idPregunta INT,
    @idRespuesta INT
as 
    begin
    INSERT INTO DetalleIntento(idIntento, idPregunta, idRespuesta) VALUES (@idIntento, @idPregunta, @idRespuesta);
END;
GO

CREATE PROCEDURE ListarDetalleIntento
as
    begin
        SELECT * FROM DetalleIntento;
END;
GO

CREATE OR ALTER PROCEDURE ValidarLogin
    @correo varchar(50)

as 
    begin
        SELECT idUsuario, correo, clave, idRol, idPersona FROM dbo.Usuario WHERE correo = @correo
END;
GO

Alter Table Pregunta
ALTER COLUMN Descripcion VARCHAR(255) NOT NULL;
GO
Alter Table Respuesta
ALTER COLUMN Descripcion VARCHAR(255) NOT NULL;
GO

-- BANCO DE 20 PREGUNTAS Y SUS RESPUESTAS

-- Pregunta 1
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuanto es 2+2?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('1', @idPregunta, 0),
('2', @idPregunta, 0),
('3', @idPregunta, 0),
('4', @idPregunta, 1);
GO

-- Pregunta 2
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Un dia tiene 24 horas?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Verdadero', @idPregunta, 1),
('Falso', @idPregunta, 0);
GO

-- Pregunta 3
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuanto es 4*2?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('6', @idPregunta, 0),
('8', @idPregunta, 1),
('10', @idPregunta, 0),
('12', @idPregunta, 0);
GO

-- Pregunta 4
INSERT INTO Pregunta(Descripcion)
VALUES ('Cual es la capital de EEUU?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Washington D. C.', @idPregunta, 1),
('New York', @idPregunta, 0),
('Los Ángeles', @idPregunta, 0),
('Chicago', @idPregunta, 0);
GO

-- Pregunta 5
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuál es el planeta más cercano al sol?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Venus', @idPregunta, 0),
('Marte', @idPregunta, 0),
('Mercurio', @idPregunta, 1),
('Júpiter', @idPregunta, 0);
GO

-- Pregunta 6
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuál es el oceáno más grande del mundo?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Atlántico', @idPregunta, 0),
('Índico', @idPregunta, 0),
('Pacífico', @idPregunta, 1),
('Ártico', @idPregunta, 0);
GO

-- Pregunta 7
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuántos lados tiene un hexágono?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('5', @idPregunta, 0),
('6', @idPregunta, 1),
('7', @idPregunta, 0),
('8', @idPregunta, 0);
GO

-- Pregunta 8
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Cuál es el animal terrestre más grande del mundo?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('León', @idPregunta, 0),
('Jirafa', @idPregunta, 0),
('Elefante africano', @idPregunta, 1),
('Rinoceronte', @idPregunta, 0);
GO

-- Pregunta 9
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué significa SQL?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Simple Question Language', @idPregunta, 0),
('Structured Query Language', @idPregunta, 1),
('System Quality Language', @idPregunta, 0),
('Standard Quick Language', @idPregunta, 0);
GO

-- Pregunta 10
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué es una clave primaria en SQL?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Una contraseña de acceso', @idPregunta, 0),
('Un identificador único en cada registro', @idPregunta, 1),
('Una instruccion para borrar datos', @idPregunta, 0),
('Una relacion entre dos servidores', @idPregunta, 0);
GO

-- Pregunta 11
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué significa depurar un programa?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Buscar y corregir errores', @idPregunta, 1),
('Instalar un programa', @idPregunta, 0),
('Cambiar el diseño', @idPregunta, 0),
('Eliminar un programa', @idPregunta, 0);
GO

-- Pregunta 12
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué función tiene una llave foránea en SQL?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Proteger contraseñas', @idPregunta, 0),
('Eliminar datos repetidos', @idPregunta, 0),
('Relacionar tablas', @idPregunta, 1),
('Crear usuarios', @idPregunta, 0);
GO

-- Pregunta 13
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué es una API?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Un sistema operativo', @idPregunta, 0),
('Una interfaz para comunicar apps', @idPregunta, 1),
('Un tipo de procesador', @idPregunta, 0),
('Un lenguaje de programación', @idPregunta, 0);
GO

-- Pregunta 14
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué palabra se utiliza en C# para crear un objeto?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('class', @idPregunta, 0),
('void', @idPregunta, 0),
('new', @idPregunta, 1),
('return', @idPregunta, 0);
GO

-- Pregunta 15
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué propiedad de una transacción SQL garantiza que se complete totalmente o no se aplique?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Atomicidad', @idPregunta, 1),
('Consistencia', @idPregunta, 0),
('Aislamiento', @idPregunta, 0),
('Durabilidad', @idPregunta, 0);
GO

-- Pregunta 16
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Qué estructura de datos utiliza el principio LIFO?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Cola', @idPregunta, 0),
('Pila', @idPregunta, 1),
('Árbol', @idPregunta, 0),
('Lista', @idPregunta, 0);
GO

-- Pregunta 17
INSERT INTO Pregunta(Descripcion)
VALUES ('¿En C#, una clase puede heredar directamente de varias clases?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Verdadero', @idPregunta, 0),
('Falso', @idPregunta, 1);
GO

-- Pregunta 18
INSERT INTO Pregunta(Descripcion)
VALUES ('¿El código HTTP 404 indica que el recurso solicitado no fue encontrado?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Verdadero', @idPregunta, 1),
('Falso', @idPregunta, 0);
GO

-- Pregunta 19
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Una transacción SQL permite ejecutar varias operaciones como una sola unidad de trabajo?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Verdadero', @idPregunta, 1),
('Falso', @idPregunta, 0);
GO

-- Pregunta 20
INSERT INTO Pregunta(Descripcion)
VALUES ('¿Un indice UNIQUE permite almacenar valores duplicados en la columna indexada?');

DECLARE @idPregunta INT = SCOPE_IDENTITY();

INSERT INTO Respuesta(Descripcion, idPregunta, Correcta)
VALUES
('Verdadero', @idPregunta, 0),
('Falso', @idPregunta, 1);
GO

