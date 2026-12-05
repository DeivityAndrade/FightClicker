# Joga o Ringue da Lua num save de TESTE, sem tocar no seu save real.
# Uso:    powershell -ExecutionPolicy Bypass -File tools\teste\jogar_teste_ringue.ps1 -Campeao
#   -Lobo      Ringue aberto, degrau 1 (nenhum lutador vencido).
#   -Vampiro   Lobo vencido, degrau 2.
#   -Campeao   Lobo e Vampiro vencidos, degrau 3 (o campeao, O Acougueiro, no quadro).
#   -Desafio   Os 3 vencidos, campeao sem o desafio cumprido (tentar o troféu raro: vencer com 80% da vida).
# O capuz do Gato Preto aparece no prego em cerca de 10 s de sala. Cada chamada recria o save de teste do ponto escolhido
# (sem opcao, escolhe -Lobo). O jogo usa uma pasta propria (APPDATA de teste), entao o save real fica intocado.
param([switch]$Lobo, [switch]$Vampiro, [switch]$Campeao, [switch]$Desafio)
$godot = "E:\testePresidente3\tools\godot\Godot_v4.7.2-stable_win64_console.exe"
$projeto = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$env:APPDATA = "$env:LOCALAPPDATA\FightclickerTesteRingue"
if (-not $env:APPDATA.Contains("FightclickerTeste")) { Write-Host "APPDATA nao e o de teste. Abortando."; exit 1 }
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$ponto = "--lobo"
if ($Vampiro) { $ponto = "--vampiro" }
if ($Campeao) { $ponto = "--campeao" }
if ($Desafio) { $ponto = "--desafio" }
Write-Host "Criando o save de teste ($ponto)..."
& $godot --headless --path $projeto --script res://tools/teste/criar_save_ringue.gd -- $ponto
& $godot --path $projeto --position 1950,40
