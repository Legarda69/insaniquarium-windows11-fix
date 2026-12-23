# Insaniquarium Deluxe (Steam) en Windows 10 y 11: pantalla completa e idioma.
# Insaniquarium Deluxe (Steam) on Windows 10 and 11: fullscreen and language fix.
#
# Se abre con Instalar.bat o Desinstalar.bat. No pide permisos de administrador.
# Run it with Instalar.bat (install) or Desinstalar.bat (uninstall). No admin rights needed.

param([switch]$Desinstalar)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# ---------------------------------------------------------------- Datos fijos
$UrlTraductor = 'https://github.com/FunkyFr3sh/cnc-ddraw/releases/download/v7.1.0.0/cnc-ddraw.zip'
$HuellaZip    = '0B13AB89A64C9918189B1DADD449EF6ED3CB3B7B19CABD96D8ADBD95505BB908' # SHA-256
$CarpetaDatos = Join-Path $env:ProgramData 'PopCap Games\Insaniquarium'
$Respaldo     = Join-Path $env:LOCALAPPDATA 'InsaniquariumFix'
$ClaveJuego   = 'HKCU:\Software\PopCap\Insaniquarium'
$ClaveCompat  = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
$Registro     = Join-Path $PSScriptRoot 'registro.txt'
$EnEspanol    = (Get-UICulture).TwoLetterISOLanguageName -eq 'es'

# Opciones de compatibilidad que hacen fallar el juego o el arreglo
$ModosQueSobran = 'WIN95', 'WIN98', 'WINXPSP2', 'WINXPSP3', 'VISTARTM', 'VISTASP1', 'VISTASP2', 'WIN7RTM',
                  'WIN8RTM', '640X480', '256COLOR', '16BITCOLOR', 'DISABLEDXMAXIMIZEDWINDOWEDMODE', 'RUNASADMIN'

# ------------------------------------------------------------------- Ayudantes
function Texto($es, $en) { if ($EnEspanol) { $es } else { $en } }

function Avisar($texto, $color = 'Gray') {
    Write-Host $texto -ForegroundColor $color
    Add-Content -LiteralPath $Registro -Value $texto -Encoding UTF8
}

function LeerRegistro($clave, $nombre) {
    if (Test-Path -LiteralPath $clave) { (Get-Item -LiteralPath $clave).GetValue($nombre, $null) }
}

function PonerRegistro($clave, $nombre, $valor, $tipo) {
    if ($null -ne $valor) {
        if (-not (Test-Path -LiteralPath $clave)) { New-Item -Path $clave -Force | Out-Null }
        New-ItemProperty -LiteralPath $clave -Name $nombre -Value $valor -PropertyType $tipo -Force | Out-Null
    }
    elseif ($null -ne (LeerRegistro $clave $nombre)) {
        Remove-ItemProperty -LiteralPath $clave -Name $nombre
    }
}

function Huella($archivo) { (Get-FileHash -LiteralPath $archivo -Algorithm SHA256).Hash }

function BuscarSteam {
    $ruta = LeerRegistro 'HKCU:\Software\Valve\Steam' 'SteamPath'
    if (-not $ruta) { $ruta = LeerRegistro 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' 'InstallPath' }
    if (-not $ruta) { throw (Texto 'No encontré Steam en este computador.' 'Steam was not found on this computer.') }
    [IO.Path]::GetFullPath($ruta)
}

function BuscarJuego($steam) {
    # Steam puede tener juegos en varios discos: la lista esta en libraryfolders.vdf
    $bibliotecas = @($steam)
    $lista = [IO.Path]::Combine($steam, 'steamapps\libraryfolders.vdf')
    if ([IO.File]::Exists($lista)) {
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($lista), '"path"\s+"([^"]+)"')) {
            $bibliotecas += $m.Groups[1].Value.Replace('\\', '\')
        }
    }
    foreach ($b in $bibliotecas) {
        $carpeta = [IO.Path]::Combine($b, 'steamapps\common\Insaniquarium Deluxe')
        if ([IO.File]::Exists([IO.Path]::Combine($carpeta, 'InsaniquariumDeluxe.exe'))) { return $carpeta }
    }
    throw (Texto 'No encontré Insaniquarium Deluxe. Instálalo primero desde Steam.' `
                 'Insaniquarium Deluxe was not found. Install it from Steam first.')
}

function RevisarJuegoCerrado {
    if (Get-Process -Name 'popcapgame1', 'Insaniquarium', 'InsaniquariumDeluxe' -ErrorAction SilentlyContinue) {
        throw (Texto 'Insaniquarium está abierto. Ciérralo y vuelve a intentarlo.' `
                     'Insaniquarium is running. Close it and try again.')
    }
}

function DescargarTraductor {
    # Baja cnc-ddraw de su pagina oficial y comprueba que sea exactamente el archivo que se probo
    $trabajo = Join-Path $env:TEMP ('insaniquarium-fix-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $trabajo | Out-Null
    $zip = Join-Path $trabajo 'cnc-ddraw.zip'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $UrlTraductor -OutFile $zip -UseBasicParsing
    if ((Huella $zip) -ne $HuellaZip) {
        Remove-Item -LiteralPath $trabajo -Recurse -Force
        throw (Texto 'El archivo descargado no es el esperado. No se instaló nada.' `
                     'The downloaded file is not the expected one. Nothing was installed.')
    }
    Expand-Archive -LiteralPath $zip -DestinationPath $trabajo
    $trabajo
}

# --------------------------------------------------------------------- Instalar
function Instalar {
    $steam = BuscarSteam
    $juego = BuscarJuego $steam
    $normal = Join-Path $juego 'Insaniquarium.exe'
    $deluxe = Join-Path $juego 'InsaniquariumDeluxe.exe'
    $steamDll = Join-Path $juego 'Steam.dll'
    $carpetas = @($CarpetaDatos, $juego)
    $programas = @($normal, $deluxe, (Join-Path $juego 'popcapgame1.exe'), (Join-Path $CarpetaDatos 'popcapgame1.exe'))
    Avisar (Texto "Juego encontrado: $juego" "Game found: $juego")
    RevisarJuegoCerrado

    Avisar (Texto '1/5 Descargando cnc-ddraw desde su página oficial...' '1/5 Downloading cnc-ddraw from its official page...')
    $trabajo = DescargarTraductor

    # El respaldo se hace una sola vez, para poder volver siempre al estado original
    $archivoEstado = Join-Path $Respaldo 'estado.json'
    if (-not (Test-Path -LiteralPath $archivoEstado)) {
        Avisar (Texto '2/5 Guardando un respaldo...' '2/5 Making a backup...')
        New-Item -ItemType Directory -Force -Path $Respaldo | Out-Null
        if (Test-Path -LiteralPath $normal) { Copy-Item -LiteralPath $normal -Destination (Join-Path $Respaldo 'Insaniquarium.exe') -Force }
        for ($i = 0; $i -lt $carpetas.Count; $i++) {
            foreach ($nombre in 'ddraw.dll', 'ddraw.ini') {
                $previo = Join-Path $carpetas[$i] $nombre
                if (Test-Path -LiteralPath $previo) { Copy-Item -LiteralPath $previo -Destination (Join-Path $Respaldo "$i-$nombre") -Force }
            }
        }
        [ordered]@{
            Juego           = $juego
            SteamDllCopiado = -not (Test-Path -LiteralPath $steamDll)
            ScreenMode      = LeerRegistro $ClaveJuego 'ScreenMode'
            Is3D            = LeerRegistro $ClaveJuego 'Is3D'
            Compatibilidad  = @($programas | ForEach-Object { [ordered]@{ Programa = $_; Valor = LeerRegistro $ClaveCompat $_ } })
        } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $archivoEstado -Encoding UTF8
    }
    else { Avisar (Texto '2/5 Ya existe un respaldo del estado original.' '2/5 A backup of the original state already exists.') }

    Avisar (Texto '3/5 Arreglando la pantalla completa...' '3/5 Fixing fullscreen...')
    foreach ($carpeta in $carpetas) {
        New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
        Copy-Item -LiteralPath (Join-Path $trabajo 'ddraw.dll') -Destination (Join-Path $carpeta 'ddraw.dll') -Force
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ddraw.ini') -Destination (Join-Path $carpeta 'ddraw.ini') -Force
    }
    PonerRegistro $ClaveJuego 'ScreenMode' 1 'DWord' # pantalla completa
    PonerRegistro $ClaveJuego 'Is3D' 0 'DWord'       # sin aceleracion 3D: cnc-ddraw no la soporta

    Avisar (Texto '4/5 Quitando modos de compatibilidad que molestan...' '4/5 Removing harmful compatibility modes...')
    foreach ($programa in $programas) {
        $valor = LeerRegistro $ClaveCompat $programa
        if ($valor) {
            $quedan = @($valor -split '\s+' | Where-Object { $_ -and $_ -ne '~' -and $ModosQueSobran -notcontains $_ })
            $nuevo = $null
            if ($quedan.Count) { $nuevo = '~ ' + ($quedan -join ' ') }
            PonerRegistro $ClaveCompat $programa $nuevo 'String'
        }
    }

    Avisar (Texto '5/5 Arreglando el idioma...' '5/5 Fixing the language...')
    # Al cambiar de idioma, Steam actualiza InsaniquariumDeluxe.exe pero abre Insaniquarium.exe, que sigue en ingles
    if (-not (Test-Path -LiteralPath $normal) -or (Huella $normal) -ne (Huella $deluxe)) { Copy-Item -LiteralPath $deluxe -Destination $normal -Force }
    if (-not (Test-Path -LiteralPath $steamDll)) { Copy-Item -LiteralPath (Join-Path $steam 'Steam.dll') -Destination $steamDll }

    Remove-Item -LiteralPath $trabajo -Recurse -Force
    foreach ($carpeta in $carpetas) {
        if (-not (Test-Path -LiteralPath (Join-Path $carpeta 'ddraw.dll'))) {
            throw (Texto "Falta ddraw.dll en $carpeta. Puede que tu antivirus lo haya borrado." `
                         "ddraw.dll is missing in $carpeta. Your antivirus may have removed it.")
        }
    }

    Avisar ''
    Avisar (Texto '¡Listo! Abre Insaniquarium desde Steam.' 'Done! Start Insaniquarium from Steam.') 'Green'
    Avisar (Texto 'Si cambias el idioma en Steam, ejecuta Instalar.bat otra vez.' 'If you change the language in Steam, run Instalar.bat again.')
}

# ------------------------------------------------------------------ Desinstalar
function Desinstalar {
    $archivoEstado = Join-Path $Respaldo 'estado.json'
    if (-not (Test-Path -LiteralPath $archivoEstado)) {
        throw (Texto 'No hay nada que deshacer: no encontré el respaldo.' 'Nothing to undo: no backup was found.')
    }
    RevisarJuegoCerrado
    $estado = Get-Content -LiteralPath $archivoEstado -Raw -Encoding UTF8 | ConvertFrom-Json
    $carpetas = @($CarpetaDatos, $estado.Juego)

    for ($i = 0; $i -lt $carpetas.Count; $i++) {
        foreach ($nombre in 'ddraw.dll', 'ddraw.ini') {
            $actual = Join-Path $carpetas[$i] $nombre
            $previo = Join-Path $Respaldo "$i-$nombre"
            if (Test-Path -LiteralPath $previo) { Copy-Item -LiteralPath $previo -Destination $actual -Force }
            elseif (Test-Path -LiteralPath $actual) { Remove-Item -LiteralPath $actual -Force }
        }
    }
    $exeOriginal = Join-Path $Respaldo 'Insaniquarium.exe'
    if (Test-Path -LiteralPath $exeOriginal) { Copy-Item -LiteralPath $exeOriginal -Destination (Join-Path $estado.Juego 'Insaniquarium.exe') -Force }
    if ($estado.SteamDllCopiado) { Remove-Item -LiteralPath (Join-Path $estado.Juego 'Steam.dll') -Force -ErrorAction SilentlyContinue }
    PonerRegistro $ClaveJuego 'ScreenMode' $estado.ScreenMode 'DWord'
    PonerRegistro $ClaveJuego 'Is3D' $estado.Is3D 'DWord'
    foreach ($c in $estado.Compatibilidad) { PonerRegistro $ClaveCompat $c.Programa $c.Valor 'String' }
    Remove-Item -LiteralPath $Respaldo -Recurse -Force
    Avisar (Texto 'Listo: el juego quedó como estaba antes. Tus partidas no se tocaron.' `
                  'Done: the game is back to how it was. Your saves were not touched.') 'Green'
}

# ----------------------------------------------------------------------- Inicio
Set-Content -LiteralPath $Registro -Value "insaniquarium-windows11-fix $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -Encoding UTF8
try {
    if ($Desinstalar) { Desinstalar } else { Instalar }
}
catch {
    Avisar ''
    Avisar ('ERROR: ' + $_.Exception.Message) 'Red'
    exit 1
}
