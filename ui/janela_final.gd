class_name JanelaFinal
extends JanelaBase
## Fase 11a: o fim da ÚLTIMA LUTA. Derrota: FALTOU {n}% (ou NO SINO...), a linha do motivo, a dica de sempre, a fala do John e só VOLTAR AO DOJO (custo
## zero: a derrota não tira nada). Vitória: o título e a linha, sem número nenhum (prêmio zero); a cena da vitória é da 11b. Os dados são `luta.final`.

signal voltar_pedido


func abrir_com(info: Dictionary, venceu: bool) -> void:
	var linhas: Array = []  # [texto, cor, escala]
	var titulo := ""
	var revanche := str(info.get("kind", "final")) == "rematch"
	if venceu and revanche:  # 11b: REVANCHE VENCIDA, sem número de prêmio (a fala do John saiu em balão na tela de luta)
		titulo = str(info.get("win_title", UiTema.txt("rematch_win_title", "REVANCHE VENCIDA"))).to_upper()
		linhas.append([str(info.get("win_count_text", "")).to_upper(), UiTema.Y1])
	elif venceu:
		titulo = str(info.get("prize_title", UiTema.txt("final_prize_title", "ÚLTIMA LUTA VENCIDA"))).to_upper()
		linhas.append([str(info.get("prize_line", "")).to_upper(), UiTema.CREAM])
	else:
		titulo = UiTema.txt("final_defeat_title", "FALTOU")
		var curto: Dictionary = info.get("short", {}) if info.get("short", {}) is Dictionary else {}
		linhas.append([str(curto.get("text", "")).to_upper(), UiTema.Y1])
		var motivo: Dictionary = info.get("reason", {}) if info.get("reason", {}) is Dictionary else {}
		linhas.append([str(motivo.get("text", "")).to_upper(), UiTema.CREAM])
		linhas.append([str(info.get("tip", "")).to_upper(), UiTema.G3])
	var h := 104.0 + float(linhas.size()) * 20.0 + (22.0 if not venceu and str(info.get("defeat_text", "")) != "" else 0.0)
	var y0 := roundf((360.0 - h) / 2.0)
	moldura("ui_window", Rect2(152, y0, 336, h))
	faixa_titulo("neutral", Rect2(154, y0 + 2, 332, 16), titulo)
	var y := y0 + 32.0
	for l in linhas:
		if str(l[0]) != "":
			UiTema.rotulo_centro(painel, str(l[0]), l[1], 320.0, y)
		y += 20.0
	if not venceu and str(info.get("defeat_text", "")) != "":
		divisor(172, y, 296)
		y += 7.0
		UiTema.rotulo_centro(painel, "\"" + str(info.defeat_text).to_lower() + "\"", UiTema.G2, 320.0, y)
		y += 15.0
	var larg := 168.0
	var b := botao_texto(Rect2(320.0 - larg / 2.0, y0 + h - 40.0, larg, 26), UiTema.txt("final_back_dojo", "VOLTAR AO DOJO"), UiTema.Y2, "", 1, "ui_button_fight", true)
	b.pressed.connect(func() -> void: voltar_pedido.emit())
	animar_entrada()
