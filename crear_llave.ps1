# 70zo - Crear la llave propia para firmar la app de Android (una sola vez).
#
# - Crea la llave en C:\Users\<tu usuario>\llaves-70zo\70zo.jks con una
#   contrasena al azar (nadie la tiene que escribir ni recordar).
# - Deja android\key.properties en el proyecto (no se sube a GitHub).
# - Guarda una copia de key.properties junto a la llave.
#
# GUARDA LA CARPETA llaves-70zo EN UN LUGAR SEGURO (tu Google Drive o una
# USB). Sin esa llave no se podra actualizar la app en el celular.
#
# Uso (Terminal de Android Studio):
#   powershell -ExecutionPolicy Bypass -File .\crear_llave.ps1

$ErrorActionPreference = 'Stop'
$Proyecto = Split-Path -Parent $MyInvocation.MyCommand.Path
$Carpeta = Join-Path $HOME 'llaves-70zo'
$Llave = Join-Path $Carpeta '70zo.jks'
$Propiedades = Join-Path $Proyecto 'android\key.properties'
$Copia = Join-Path $Carpeta 'key.properties'

if (Test-Path $Llave) {
  Write-Host "Ya tienes una llave en $Llave. No se crea otra." -ForegroundColor Yellow
  if (-not (Test-Path $Propiedades) -and (Test-Path $Copia)) {
    Copy-Item $Copia $Propiedades
    Write-Host "Se volvio a poner android\key.properties desde la copia." -ForegroundColor Green
  }
  exit 0
}

# keytool viene con Android Studio.
$candidatos = @()
$comando = Get-Command keytool -ErrorAction SilentlyContinue
if ($comando) { $candidatos += $comando.Source }
if ($env:JAVA_HOME) { $candidatos += (Join-Path $env:JAVA_HOME 'bin\keytool.exe') }
$candidatos += 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
$candidatos += 'C:\Program Files\Android\Android Studio\jre\bin\keytool.exe'
$candidatos += (Join-Path $env:LOCALAPPDATA 'Programs\Android Studio\jbr\bin\keytool.exe')
$keytool = $null
foreach ($c in $candidatos) {
  if ($c -and (Test-Path $c)) { $keytool = $c; break }
}
if (-not $keytool) {
  Write-Host "No encuentro keytool (viene con Android Studio)." -ForegroundColor Red
  Write-Host "Comparte este mensaje para revisarlo."
  exit 1
}

New-Item -ItemType Directory -Force -Path $Carpeta | Out-Null

# Contrasena al azar de 24 letras y numeros.
$letras = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'.ToCharArray()
$azar = New-Object byte[] 24
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($azar)
$clave = -join ($azar | ForEach-Object { $letras[$_ % $letras.Length] })

& $keytool -genkeypair -keystore $Llave -storetype PKCS12 -keyalg RSA `
  -keysize 2048 -validity 10000 -alias 70zo `
  -storepass $clave -keypass $clave `
  -dname 'CN=70zo, O=Discoteca 70zo, C=CO' | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Llave)) {
  Write-Host "No se pudo crear la llave." -ForegroundColor Red
  exit 1
}

$ruta = $Llave -replace '\\', '/'
$texto = "storePassword=$clave`r`nkeyPassword=$clave`r`nkeyAlias=70zo`r`nstoreFile=$ruta`r`n"
[IO.File]::WriteAllText($Propiedades, $texto)
[IO.File]::WriteAllText($Copia, $texto)

Write-Host ""
Write-Host "LISTO: llave creada en $Carpeta" -ForegroundColor Green
Write-Host "Guarda esa carpeta en tu Google Drive o en una USB." -ForegroundColor Yellow
