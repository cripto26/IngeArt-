param(
    [Parameter(Mandatory = $true)]
    [string]$Mensaje,

    [Parameter(Mandatory = $true)]
    [string[]]$Archivos
)

$ErrorActionPreference = 'Stop'
$raiz = $PSScriptRoot
$frontend = Join-Path $raiz 'Front_Ingear'
$produccion = 'refs/remotes/origin/produccion'

function Invocar-Git {
    & git @args
    if ($LASTEXITCODE -ne 0) {
        throw "Falló git $($args -join ' ')"
    }
}

# Consulta qué versión está publicada.
Invocar-Git -C $raiz fetch origin "refs/heads/produccion:$produccion"
$versionPublicada = (Invocar-Git -C $raiz rev-parse "${produccion}:Front_Ingear").Trim()

# Guarda solo los archivos que indicaste.
Invocar-Git -C $frontend add -- @Archivos
& git -C $frontend diff --cached --quiet -- @Archivos
switch ($LASTEXITCODE) {
    0 { Write-Host 'Se usará el commit actual del frontend.' }
    1 { Invocar-Git -C $frontend commit --only -m $Mensaje -- @Archivos }
    default { throw 'Falló la revisión de los archivos preparados.' }
}

$version = (Invocar-Git -C $frontend rev-parse HEAD).Trim()
if ($version -eq $versionPublicada) {
    Write-Host 'Esta versión del frontend ya está registrada en produccion.'
    return
}

# Comprueba que el cambio parte de la versión publicada y súbelo.
Invocar-Git -C $frontend merge-base --is-ancestor $versionPublicada $version
Invocar-Git -C $frontend push -u origin HEAD

# Prepara el commit de publicación en una carpeta temporal.
$temporal = Join-Path ([System.IO.Path]::GetTempPath()) "ingear-publicar-$([guid]::NewGuid())"
Invocar-Git -C $raiz worktree add --detach $temporal $produccion

try {
    Invocar-Git -C $temporal update-index --cacheinfo "160000,$version,Front_Ingear"
    Invocar-Git -C $temporal commit -m "Publicar frontend: $Mensaje"
    Invocar-Git -C $temporal push origin HEAD:refs/heads/produccion
} finally {
    & git -C $raiz worktree remove $temporal
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Quedó la carpeta temporal en $temporal"
    }
}