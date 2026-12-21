$global:IngeArtRaiz = Split-Path -Parent $PSScriptRoot

function global:Publicar-IngeArt {
    param([switch]$VistaPrevia, [switch]$MigracionAplicada)

    & (Join-Path $global:IngeArtRaiz 'scripts/Publicar-IngeArt.ps1') @PSBoundParameters
}

function global:git {
    if ($args.Count -eq 1 -and $args[0] -eq 'push') {
        $repositorio = & git.exe rev-parse --show-toplevel 2>$null
        if ($LASTEXITCODE -eq 0) {
            $raiz = $global:IngeArtRaiz.Replace('\', '/')
            $rama = & git.exe branch --show-current
            if (($repositorio -eq "$raiz/API_Ingear" -and $rama -eq 'codex/minimal-runtime-20261124') -or
                ($repositorio -eq "$raiz/Front_Ingear" -and $rama -eq 'codex/cloud-lan-ready-20261103')) {
                Publicar-IngeArt
                return
            }
        }
    }

    & git.exe @args
}

Write-Host 'IngeArt - produccion. git push publica los commits de API y frontend mediante GitHub Actions.'
Write-Host 'Publicar-IngeArt -VistaPrevia muestra las revisiones previstas.'
