# Joga o Ringue da Lua num save de TESTE, sem tocar no seu save real.
# Uso:    powershell -ExecutionPolicy Bypass -File tools\teste\jogar_teste_ringue.ps1 -Campeao
#   -Lobo      Ringue aberto, degrau 1 (nenhum lutador vencido).
#   -Vampiro   Lobo vencido, degrau 2.
#   -Campeao   Lobo e Vampiro vencidos, degrau 3 (o campeao, O Acougueiro, no quadro).
#   -Desafio   Os 3 vencidos, campeao sem o desafio cumprido (tentar o troféu raro: vencer com 80% da vida).
# O capuz do Gato Preto aparece no prego em cerca de 10 s de sala. Cada chamada recria o save de teste do ponto escolhido
# (sem opcao, escolhe -Lobo). O jogo usa uma pasta propria (APPDATA de teste), entao o save real fica intocado.
#   -Mudo      Abre o jogo com o driver de audio Dummy (sem som).
param([switch]$Lobo, [switch]$Vampiro, [switch]$Campeao, [switch]$Desafio, [switch]$Mudo)
$godot = "E:\testePresidente3\tools\godot\Godot_v4.7.2-stable_win64_console.exe"
$projeto = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$appdataReal = $env:APPDATA
$appdataTeste = "$env:LOCALAPPDATA\FightclickerTesteRingue"
# Guarda de verdade: a pasta de teste tem de ser outra, e ficar fora do APPDATA real (onde mora o save do dono).
if ($appdataTeste -eq $appdataReal -or $appdataTeste.StartsWith($appdataReal, [StringComparison]::OrdinalIgnoreCase) -or -not $appdataTeste.Contains("FightclickerTeste")) {
	Write-Host "A pasta de teste e a mesma do save real. Abortando."; exit 1
}
$env:APPDATA = $appdataTeste
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
# Confere de novo depois de aplicar: se o APPDATA ainda for o real, nada roda.
if ($env:APPDATA -eq $appdataReal) { Write-Host "APPDATA ainda e o real. Abortando."; exit 1 }
$ponto = "--lobo"
if ($Vampiro) { $ponto = "--vampiro" }
if ($Campeao) { $ponto = "--campeao" }
if ($Desafio) { $ponto = "--desafio" }
Write-Host "Criando o save de teste ($ponto)..."
& $godot --headless --path $projeto --script res://tools/teste/criar_save_ringue.gd -- $ponto
if ($LASTEXITCODE -ne 0) { Write-Host "O criador do save de teste falhou (codigo $LASTEXITCODE). Abortando."; exit 1 }
$extra = @()
if ($Mudo) { $extra = @("--audio-driver", "Dummy") }
& $godot --path $projeto --position 1950,40 --max-fps 30 @extra
