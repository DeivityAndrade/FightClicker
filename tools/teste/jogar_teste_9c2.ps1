# Joga o comeco adiantado da 9c2 num save de TESTE, sem tocar no seu save real.
# Uso:    powershell -ExecutionPolicy Bypass -File tools\teste\jogar_teste_9c2.ps1 -Nascida
#   -Nascida   A campanha atual ja nasceu no centro (degrau 2).
#   -Posto     Campanha viva pronta para APOSENTAR: a proxima nasce no centro (para ver o nascimento).
# A linhagem ja chegou ao templo, tem os 2 degraus comprados e Legado de sobra para os nos do TEMPLO.
# Cada chamada recria o save de teste (sem opcao, escolhe -Nascida). O jogo usa uma pasta propria (APPDATA de teste).
#   -Mudo      Abre o jogo com o driver de audio Dummy (sem som).
param([switch]$Nascida, [switch]$Posto, [switch]$Mudo)
$godot = "E:\testePresidente3\tools\godot\Godot_v4.7.2-stable_win64_console.exe"
$projeto = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$appdataReal = $env:APPDATA
$appdataTeste = "$env:LOCALAPPDATA\FightclickerTeste9c2"
# Guarda de verdade: a pasta de teste tem de ser outra, e ficar fora do APPDATA real (onde mora o save do dono).
if ($appdataTeste -eq $appdataReal -or $appdataTeste.StartsWith($appdataReal, [StringComparison]::OrdinalIgnoreCase) -or -not $appdataTeste.Contains("FightclickerTeste")) {
	Write-Host "A pasta de teste e a mesma do save real. Abortando."; exit 1
}
$env:APPDATA = $appdataTeste
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
if ($env:APPDATA -eq $appdataReal) { Write-Host "APPDATA ainda e o real. Abortando."; exit 1 }
$ponto = "--nascida"
if ($Posto) { $ponto = "--posto" }
Write-Host "Criando o save de teste ($ponto)..."
& $godot --headless --path $projeto --script res://tools/teste/criar_save_9c2.gd -- $ponto
if ($LASTEXITCODE -ne 0) { Write-Host "O criador do save de teste falhou (codigo $LASTEXITCODE). Abortando."; exit 1 }
$extra = @()
if ($Mudo) { $extra = @("--audio-driver", "Dummy") }
& $godot --path $projeto --position 1950,40 --max-fps 30 @extra
