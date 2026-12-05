# Roda as checagens de qualidade (criterio de pronto de toda fatia, ARCHITECTURE 12).
# Uso: na pasta do projeto, `.\scripts\check.ps1`
$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
$falhou = $false

function Rodar($nome, [scriptblock]$bloco) {
    Write-Host "== $nome" -ForegroundColor Cyan
    & $bloco
    if ($LASTEXITCODE -ne 0) { Write-Host "FALHOU: $nome" -ForegroundColor Red; $script:falhou = $true }
}

if (-not (Test-Path Packages)) { wally install }
if (-not (Test-Path roblox.toml)) { selene generate-roblox-std }

Rodar "Blink (gera a rede)" { Push-Location net; blink rede; Pop-Location }
Rodar "StyLua" { stylua --check src tests .lune }
Rodar "selene" { selene src tests .lune }
Rodar "sourcemap" { rojo sourcemap default.project.json -o sourcemap.json }
Rodar "luau-lsp" {
    luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --defs=types/globalTypes.d.luau `
        --ignore="Packages/**" --ignore="ServerPackages/**" --ignore="src/shared/Net/**" src
}
Rodar "Testes (Lune)" { lune run test }

if ($falhou) { exit 1 } else { Write-Host "Tudo certo." -ForegroundColor Green }
