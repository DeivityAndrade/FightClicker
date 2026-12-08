class_name JanelaAvisoTemplo
extends JanelaBase
## Fase 9c1: o aviso único do save antigo que já tem o cinturão mundial ("TEMPLO NA MONTANHA LIBERADO" + a linha do Roteirista).
## Só desenha: o texto vem de `GameState.aviso_templo()` e fechar chama `aviso_templo_visto()` (grava o marco e salva) por quem abre.

signal fechou


func abrir_com(a: Dictionary) -> void:
	var linhas := _quebrar(str(a.get("line", "")).to_upper(), 280.0)
	var extra := 12.0 * float(maxi(linhas.size() - 1, 0))
	var alt := 138.0 + extra
	var y0 := roundf((360.0 - alt) / 2.0)
	moldura("ui_window", Rect2(150, y0, 340, alt))
	faixa_titulo("victory", Rect2(156, y0 + 6, 328, 22), str(a.get("title", "")).to_upper(), UiTema.Y1, 1)
	var icone := UiTema.textura_rect(painel, "icon_belt_world", 312, y0 + 28)
	icone.set_meta("ui_pos", "center_h")
	var y := y0 + 52.0
	for l in linhas:
		UiTema.rotulo_centro(painel, l, UiTema.INK, 320.0, y)
		y += 12.0
	var b := botao_texto(Rect2(240, y0 + alt - 40.0, 160, 28), UiTema.txt("victory_continue", "CONTINUAR"), UiTema.WHITE, "ui_button_normal", 1, "", true)
	b.name = "Continuar"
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
	return linhas
