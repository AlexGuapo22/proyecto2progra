# Prueba de punta a punta en Windows: levanta el sitio en IIS Express y lo usa como un navegador.
# Requiere la base Examen ya creada con Banco\basedatos\ExamenFinal.sql.
# Uso (desde la raíz del repo):
#   powershell -ExecutionPolicy Bypass -File pruebas\PruebasWeb.ps1 [-Puerto 8085] [-Servidor "(localdb)\MSSQLLocalDB"]
param(
    [int]$Puerto = 8085,
    [string]$Servidor = '(localdb)\MSSQLLocalDB'
)

$ErrorActionPreference = 'Stop'
$base = "http://localhost:$Puerto"
$sitio = (Resolve-Path "$PSScriptRoot\..\Banco").Path
$script:fallos = 0

function Ok($texto)    { Write-Host "OK     $texto" }
function Fallo($texto) { Write-Host "FALLO  $texto"; $script:fallos++ }
function Revisar($condicion, $texto) { if ($condicion) { Ok $texto } else { Fallo $texto } }

function Oculto($html, $nombre) {
    if ($html -match "id=""$nombre"" value=""([^""]*)""") { return $Matches[1] }
    return ''
}

# Hace un postback de Web Forms copiando __VIEWSTATE y __EVENTVALIDATION de la página anterior.
function Postback($url, $paginaAnterior, $campos) {
    $cuerpo = @{
        '__VIEWSTATE'          = Oculto $paginaAnterior '__VIEWSTATE'
        '__VIEWSTATEGENERATOR' = Oculto $paginaAnterior '__VIEWSTATEGENERATOR'
        '__EVENTVALIDATION'    = Oculto $paginaAnterior '__EVENTVALIDATION'
        '__EVENTTARGET'        = ''
        '__EVENTARGUMENT'      = ''
    }
    foreach ($k in $campos.Keys) { $cuerpo[$k] = $campos[$k] }
    return (Invoke-WebRequest "$base/$url" -Method Post -Body $cuerpo -WebSession $script:sesion -UseBasicParsing).Content
}

function Obtener($url) {
    return (Invoke-WebRequest "$base/$url" -WebSession $script:sesion -UseBasicParsing).Content
}

function Estado($url) {
    try { return [int](Invoke-WebRequest "$base/$url" -UseBasicParsing).StatusCode }
    catch { if ($_.Exception.Response) { return [int]$_.Exception.Response.StatusCode } else { return -1 } }
}

# Devuelve el primer trozo de JavaScript que encuentre en la página ('' si no hay)
function JavaScript($html) {
    $m = [regex]::Match($html, '(?s).{0,80}(<script|javascript:|onclick=|onkeypress=|onchange=|WebForm_|__doPostBack).{0,120}', 'IgnoreCase')
    if ($m.Success) { Write-Host "  JavaScript encontrado: $($m.Value)" ; return $m.Value }
    return ''
}

function EsLogin($html) { return ($html -match 'id="btnIngresar"') }

function IniciarSesion($correo, $clave) {
    $login = Obtener 'Login.aspx'
    return Postback 'Login.aspx' $login @{ txtusuario = $correo; txtcontrasena = $clave; btnIngresar = 'Ingresar' }
}

function CerrarSesion() {
    $pag = Obtener 'CapaPresentacion/Inicio.aspx'
    return Postback 'CapaPresentacion/Inicio.aspx' $pag @{ 'ctl00$lnkSalir' = 'Cerrar sesion' }
}

# Respuestas (radio) que se ven en la pregunta actual, en orden
function Opciones($html) {
    $lista = @()
    foreach ($m in [regex]::Matches($html, '<input[^>]*type="radio"[^>]*>')) {
        $tag = $m.Value
        $nombre = ''; $valor = ''
        if ($tag -match 'name="([^"]*)"') { $nombre = $Matches[1] }
        if ($tag -match 'value="([^"]*)"') { $valor = $Matches[1] }
        $lista += [pscustomobject]@{ Nombre = $nombre; Valor = $valor; Marcada = ($tag -match 'checked') }
    }
    return ,$lista
}

function Boton($html, $id) {
    if ($html -match "name=""([^""]*\`$$id)"" value=""([^""]*)""") { return @{ $Matches[1] = $Matches[2] } }
    return $null
}

function Nota($html) {
    if ($html -match 'lblNotaFinal">([^<]*)<') { return $Matches[1].Trim() }
    return ''
}

# Hace el examen completo. $elegir recibe el número de pregunta (0..n-1) y devuelve la opción (1..4).
function HacerExamen($elegir, $etiqueta) {
    $html = Obtener 'CapaPresentacion/Preguntas.aspx'
    for ($i = 0; $i -lt $total; $i++) {
        if (-not ($html -match "Pregunta $($i + 1) de $total")) {
            Fallo "$etiqueta`: se esperaba la pregunta $($i + 1) de $total"
            return $html
        }
        $ops = Opciones $html
        $pos = & $elegir $i
        if ($ops.Count -lt $pos) { Fallo "$etiqueta`: la pregunta $($i + 1) no tiene la opcion $pos"; return $html }
        $campos = Boton $html 'btnsiguiente'
        if ($i -eq $total - 1) {
            Revisar ($campos.Values -contains 'Finalizar Examen') "$etiqueta`: la ultima pregunta muestra el boton Finalizar Examen"
        }
        $campos[$ops[$pos - 1].Nombre] = $ops[$pos - 1].Valor
        $html = Postback 'CapaPresentacion/Preguntas.aspx' $html $campos
    }
    return $html
}

# ---------- Respuestas correctas según la base (posición 1..4 de cada pregunta) ----------
$consulta = "SET NOCOUNT ON; SELECT CAST(p.idPregunta AS varchar(10)) + ',' + CAST((SELECT COUNT(*) FROM Respuesta r2 WHERE r2.idPregunta = p.idPregunta AND r2.idRespuesta <= r.idRespuesta) AS varchar(10)) FROM Pregunta p JOIN Respuesta r ON r.idPregunta = p.idPregunta AND r.Correcta = 1 ORDER BY p.idPregunta;"
$salida = & sqlcmd -S $Servidor -d Examen -h -1 -W -Q $consulta
$correctas = @($salida | Where-Object { $_ -match '^\d+,\d+$' } | ForEach-Object { [int]($_.Split(',')[1]) })
$total = [int]((& sqlcmd -S $Servidor -d Examen -h -1 -W -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM Pregunta;") | Where-Object { $_ -match '^\d+$' } | Select-Object -First 1)
Write-Host "Preguntas en la base: $total (con respuesta correcta: $($correctas.Count))"

# ---------- Levantar IIS Express ----------
$iis = "$env:ProgramFiles\IIS Express\iisexpress.exe"
if (-not (Test-Path $iis)) { $iis = "${env:ProgramFiles(x86)}\IIS Express\iisexpress.exe" }
if (-not (Test-Path $iis)) { throw "No se encontro IIS Express." }

$proceso = Start-Process $iis -ArgumentList "/path:$sitio", "/port:$Puerto", "/clr:v4.0" -PassThru -WindowStyle Hidden
try {
    $listo = $false
    for ($i = 0; $i -lt 30 -and -not $listo; $i++) {
        Start-Sleep -Seconds 1
        try { Invoke-WebRequest "$base/Login.aspx" -UseBasicParsing | Out-Null; $listo = $true } catch { }
    }
    if (-not $listo) { throw "El sitio no respondio en $base" }

    $script:sesion = New-Object Microsoft.PowerShell.Commands.WebRequestSession

    Revisar ($total -eq 20 -and $correctas.Count -eq 20) 'La base tiene 20 preguntas, cada una con su respuesta correcta'

    # 1) Al abrir el sitio sale el login nuevo (y no la plantilla "Login #10")
    $html = Obtener ''
    Revisar ((EsLogin $html) -and ($html -match 'Universidad Hispanoamericana') -and -not ($html -match 'Login #10|Have an account')) 'Al abrir el sitio sale Login.aspx con "Universidad Hispanoamericana"'
    Revisar ((Estado 'index.html') -eq 404) 'La plantilla index.html ya no existe'
    Revisar (-not ($html -cmatch 'Facebook|Twitter|Google|Username|Remember Me|Forgot Password|Have an account')) 'El login no tiene Google, Facebook, Twitter ni "Username"'
    Revisar ((JavaScript $html) -eq '') 'El login no usa JavaScript'
    Revisar (($html -match 'Contraseña') -and ($html -match 'Correo electrónico') -and -not ($html -match 'Ã')) 'El login muestra bien las tildes'

    # 2) Sin sesión, las páginas internas mandan al login
    Revisar (EsLogin (Obtener 'CapaPresentacion/Preguntas.aspx')) 'Sin iniciar sesion, el examen redirige al login'
    Revisar (EsLogin (Obtener 'CapaPresentacion/Inicio.aspx')) 'Sin iniciar sesion, Inicio redirige al login'

    # 3) Datos incorrectos
    $html = IniciarSesion 'maria@uh.com' '0000'
    Revisar ((EsLogin $html) -and ($html -match 'incorrectos')) 'maria@uh.com con clave incorrecta muestra error'
    $html = IniciarSesion 'otro@uh.com' '1234'
    Revisar ((EsLogin $html) -and ($html -match 'incorrectos')) 'Un correo que no existe no puede entrar'
    $html = IniciarSesion '' ''
    Revisar ((EsLogin $html) -and ($html -match 'Escriba su correo')) 'Con los campos vacios pide el correo y la clave'

    # 4) maria@uh.com / 1234 -> menú de estudiante
    $html = IniciarSesion 'maria@uh.com' '1234'
    Revisar (($html -match 'Bienvenido, Mar') -and ($html -match 'Estudiante')) 'maria@uh.com / 1234 entra a Inicio como Estudiante'
    Revisar (-not ($html -match 'Clientes\.aspx')) 'El menu de estudiante no muestra Clientes'
    Revisar ($html -match 'Preguntas\.aspx') 'El menu de estudiante muestra Examen'
    Revisar ((JavaScript $html) -eq '') 'Inicio no usa JavaScript'
    Revisar ((JavaScript (Obtener 'CapaPresentacion/Preguntas.aspx')) -eq '') 'El examen no usa JavaScript'
    Revisar (($html -match 'Cerrar sesión') -and -not ($html -match 'Ã')) 'El menu muestra bien las tildes'

    # 5) Examen completo con todas correctas -> 100
    $html = HacerExamen { param($i) $correctas[$i] } 'Examen con todas correctas'
    Revisar (($html -match 'Nota final') -and ((Nota $html) -eq '100')) "Examen con todas correctas da 100 (nota: $(Nota $html))"

    # 6) Examen marcando siempre la primera opción -> nota según la base
    $aciertos = @($correctas | Where-Object { $_ -eq 1 }).Count
    $esperada = [string]([Math]::Round($aciertos * 100.0 / $total, 2))
    $html = HacerExamen { param($i) 1 } 'Examen con la primera opcion'
    Revisar ((Nota $html) -eq $esperada) "Examen marcando la primera opcion da $esperada (nota: $(Nota $html))"

    # 7) Botón Anterior conserva la respuesta elegida
    $html = Obtener 'CapaPresentacion/Preguntas.aspx'
    $ops = Opciones $html
    $campos = Boton $html 'btnsiguiente'; $campos[$ops[1].Nombre] = $ops[1].Valor
    $html = Postback 'CapaPresentacion/Preguntas.aspx' $html $campos
    Revisar ($html -match "Pregunta 2 de $total") 'Siguiente pasa a la pregunta 2'
    $html = Postback 'CapaPresentacion/Preguntas.aspx' $html (Boton $html 'btnAnterior')
    $ops = Opciones $html
    Revisar (($html -match "Pregunta 1 de $total") -and $ops[1].Marcada) 'Anterior vuelve a la pregunta 1 con la respuesta marcada'

    # 8) Un estudiante no entra a la página de administración
    $html = Obtener 'CapaPresentacion/Clientes.aspx'
    Revisar ($html -match 'solo para administradores') 'maria no puede abrir Clientes.aspx'

    # 9) Cerrar sesión
    $html = CerrarSesion
    Revisar (EsLogin $html) 'Cerrar sesion vuelve al login'
    Revisar (EsLogin (Obtener 'CapaPresentacion/Inicio.aspx')) 'Despues de cerrar sesion ya no se puede entrar a Inicio'

    # 10) La clave quedó guardada con hash y se puede volver a entrar
    $clave = (& sqlcmd -S $Servidor -d Examen -h -1 -W -Q "SET NOCOUNT ON; SELECT LEFT(clave, 7) FROM Usuario WHERE correo = 'maria@uh.com';") | Where-Object { $_ -match '\S' } | Select-Object -First 1
    Revisar ($clave -eq 'PBKDF2$') 'La clave de maria quedo guardada con hash'
    $html = IniciarSesion 'maria@uh.com' '1234'
    Revisar ($html -match 'Bienvenido, Mar') 'maria vuelve a entrar con la clave ya protegida'
    $html = CerrarSesion

    # 11) sofia@uh.com / 1234 -> menú de administrador
    $html = IniciarSesion 'sofia@uh.com' '1234'
    Revisar (($html -match 'Bienvenido, Sofia') -and ($html -match 'Administrador')) 'sofia@uh.com / 1234 entra a Inicio como Administrador'
    Revisar ($html -match 'Clientes\.aspx') 'El menu de administrador muestra Clientes'
    Revisar ((Obtener 'CapaPresentacion/Preguntas.aspx') -match "Pregunta 1 de $total") 'sofia tambien puede abrir el examen'
    Revisar ((Obtener 'Login.aspx') -match 'Bienvenido, Sofia') 'Con la sesion abierta, Login.aspx manda a Inicio'
    $html = CerrarSesion
    Revisar (EsLogin $html) 'sofia cierra sesion'
}
finally {
    Stop-Process -Id $proceso.Id -Force -ErrorAction SilentlyContinue
}

Write-Host ""
if ($script:fallos -gt 0) { Write-Host "Pruebas con fallos: $script:fallos"; exit 1 }
Write-Host "Todas las pruebas pasaron."
exit 0
