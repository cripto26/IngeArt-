param(
    [switch]$VistaPrevia,
    [switch]$MigracionAplicada
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$referenciaProduccion = 'refs/remotes/origin/produccion'
$repositorios = [ordered]@{
    API_Ingear = 'codex/minimal-runtime-20261124'
    Front_Ingear = 'codex/cloud-lan-ready-20261103'
}

function Invocar-Git {
    & git.exe @args
    if ($LASTEXITCODE -ne 0) {
        throw "Fallo git $($args -join ' ')"
    }
}

if (-not $VistaPrevia) {
    Invocar-Git -C $raiz fetch --no-tags origin "refs/heads/produccion:$referenciaProduccion"
}
$produccion = Invocar-Git -C $raiz rev-parse --verify $referenciaProduccion
$versiones = [ordered]@{}
$cambios = @()
$migraciones = @()

foreach ($nombre in $repositorios.Keys) {
    $carpeta = Join-Path $raiz $nombre
    $rutaGit = Invocar-Git -C $carpeta rev-parse --show-toplevel
    if ([IO.Path]::GetFullPath($rutaGit) -ne $carpeta) {
        throw "No se encontro el repositorio $nombre en $carpeta."
    }

    $rama = $repositorios[$nombre]
    $anterior = Invocar-Git -C $raiz rev-parse "${produccion}:$nombre"
    $revision = Invocar-Git -C $carpeta rev-parse --verify "refs/heads/$rama"
    $versiones[$nombre] = $revision
    if ($anterior -eq $revision) {
        continue
    }

    & git.exe -C $carpeta merge-base --is-ancestor $anterior $revision
    if ($LASTEXITCODE -ne 0) {
        throw "La rama $rama de $nombre debe incluir la version en produccion ($anterior). Sincronizala antes de publicar."
    }
    $cambios += $nombre
    Write-Host "$nombre $($anterior.Substring(0, 7)) -> $($revision.Substring(0, 7)) ($rama)"
    if ($nombre -eq 'API_Ingear') {
        $migraciones = @(Invocar-Git -C $carpeta diff --name-only $anterior $revision '--' app/db/migrations/versions)
    }
}

if ($cambios.Count -eq 0) {
    Write-Host 'La rama produccion ya referencia ambos commits.'
    return
}

if ($migraciones.Count -gt 0) {
    Write-Host 'Esta version de la API incluye cambios de migracion:'
    $migraciones | ForEach-Object { Write-Host "  $_" }
    if (-not $VistaPrevia -and -not $MigracionAplicada) {
        throw 'Despues de que ingear-migrate termine correctamente para esta version, ejecuta Publicar-IngeArt -MigracionAplicada en la terminal IngeArt.'
    }
}

if ($VistaPrevia) {
    Write-Host 'Vista previa basada en la ultima referencia local de origin/produccion.'
    return
}

foreach ($nombre in $cambios) {
    $carpeta = Join-Path $raiz $nombre
    $revision = $versiones[$nombre]
    $rama = $repositorios[$nombre]
    Invocar-Git -C $carpeta push origin "${revision}:refs/heads/$rama"
}

$temporal = Join-Path ([IO.Path]::GetTempPath()) "ingear-publicar-$([guid]::NewGuid())"
Invocar-Git -C $raiz worktree add --detach $temporal $produccion
try {
    foreach ($nombre in $cambios) {
        Invocar-Git -C $temporal update-index --cacheinfo "160000,$($versiones[$nombre]),$nombre"
    }
    Invocar-Git -C $temporal commit -m "Publicar IngeArt - $($cambios -join ' y ')"
    Invocar-Git -C $temporal push --recurse-submodules=no origin HEAD:refs/heads/produccion
    Write-Host 'Sigue Publicar IngeArt en https://github.com/cripto26/IngeArt-/actions'
} finally {
    & git.exe -C $raiz worktree remove $temporal
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Quedo el arbol de trabajo temporal en $temporal."
    }
}
