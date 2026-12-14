class_name JanelaConviteSecreto
extends JanelaBase
## Fase 10d1: o papel amarelado do envelope da mala do Osmar (torneio secreto). Só desenha: título e as 6 linhas vêm de
## `GameState.convite_secreto()`. Janela pequena no meio da tela, linhas alinhadas à esquerda, botão OK centralizado.

signal fechou

const LARG := 300.0
const MARGEM := 18.0


func abrir_com(c: Dictionary) -> void:
	var linhas: Array = []
	for l in c.get("paper", []):
		for q in _quebrar(str(l).to_upper(), LARG - 2.0 * MARGEM):
			linhas.append(q)
	var alt := 36.0 + 14.0 * float(linhas.size()) + 56.0
	var x0 := roundf((640.0 - LARG) / 2.0)
	var y0 := roundf((360.0 - alt) / 2.0)
	moldura("ui_window", Rect2(x0, y0, LARG, alt))
	faixa_titulo("victory", Rect2(x0 + 6, y0 + 6, LARG - 12.0, 22), str(c.get("title", "")).to_upper(), UiTema.Y1, 1)
	var y := y0 + 38.0
	for l in linhas:
		UiTema.rotulo(painel, str(l), UiTema.INK, x0 + MARGEM, y)
		y += 14.0
	var b := botao_texto(Rect2(roundf(320.0 - 40.0), y0 + alt - 38.0, 80, 26), "OK", UiTema.WHITE, "ui_button_normal", 1, "", true)
	b.name = "Ok"
	b.pressed.connect(func() -> void: fechou.emit())
	animar_entrada()


func _quebrar(texto: String, larg: float) -> Array[String]:
	var linhas: Array[String] = []
	var atual := ""
	for palavra in texto.split(" ", false):
		var tentativa: String = palavra if atual == "" else atual + " " + palavra
		if atual != "" and UiTema.largura_visivel(tentativa) > larg:
			linhas.append(atual)
			atual = palavra
		else:
			atual = tentativa
	if atual != "":
		linhas.append(atual)
	if linhas.is_empty():
		linhas.append("")
	return linhas
