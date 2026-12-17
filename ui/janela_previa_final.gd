class_name JanelaPreviaFinal
extends JanelaPrevia
## Fase 11a: a prévia da ÚLTIMA LUTA. Mesma moldura, retratos, atributos, selo de risco e as 3 táticas da prévia de sempre; muda o que é dele:
## antes do Reencontro é a SILHUETA com o título oculto (QUEM TREINA AQUI) e a linha da lasca no poste; depois, John Bullet com o retrato e a linha dos
## dois toques. Sem "em jogo" (não há prêmio nem Legado em risco: perder custa zero) e sem a regra do tempo. Os dados vêm de `GameState.final_previa()`.


func _montar() -> void:
	var opp: Dictionary = _dados.opponent
	var ids: Dictionary = UiTema.manifest().get("by_data_id", {})
	var info_opp: Dictionary = ids.get(str(opp.id), {})
	var revanche := bool(_dados.get("rematch", false))  # 11b: a REVANCHE (retrato e nome verdadeiros, sem prêmio, "ele também treina")
	var rev := bool(_dados.get("revealed", false)) or revanche
	var extra := 0.0
	if revanche:
		extra = 12.0 + (12.0 if bool(_dados.get("trained", false)) else 0.0)
	var altura := 300.0 + extra
	var oy := roundf((360.0 - altura) / 2.0) - 16.0
	moldura("ui_window", Rect2(152, 16 + oy, 336, altura))
	faixa_titulo("neutral", Rect2(154, 18 + oy, 332, 16), str(_dados.get("rematch_title", UiTema.txt("rematch_title", "REVANCHE"))) if revanche else UiTema.txt("final_button", "ÚLTIMA LUTA"))
	var y := 46.0 + oy
	var ret := str(info_opp.get("portrait", "")) if rev else str(info_opp.get("portrait_silhouette", info_opp.get("portrait", "")))
	retrato(ret, str(info_opp.get("portrait_frame", "ui_portrait_frame")), X0, y, false)
	UiTema.rotulo(painel, UiTema.txt("preview_him", "ELE"), UiTema.G2, X0 + 42, y + 2)
	var titulo := str(_dados.get("title", "")).to_upper()
	if not rev:
		titulo = UiTema.txt("final_title_hidden", titulo).to_upper()
	UiTema.rotulo(painel, titulo, UiTema.WHITE, X0 + 42, y + 13)
	UiTema.rotulo(painel, str(opp.profile).to_upper(), UiTema.cor_nome(str(info_opp.get("color", "g3"))), X0 + 42, y + 24)
	var vs := UiTema.textura_rect(painel, "ui_vs_badge", 304, y + 6)
	vs.pivot_offset = Vector2(16, 12)
	retrato(UiTema.nome_retrato_jogador(), "ui_portrait_frame", X1 - 36, y, true)
	var dir := X1 - 42
	_rotulo_dir(UiTema.txt("preview_you", "VOCÊ"), UiTema.G2, dir, y + 2)
	_rotulo_dir(GameState.texto_hud_lutador(), UiTema.WHITE, dir, y + 13)
	_rotulo_dir(UiTema.singular("%d %s" % [GameState.indice_escada, UiTema.txt("sum_wins", "VITÓRIAS")]), UiTema.G3, dir, y + 24)

	y += 44.0
	UiTema.rotulo_centro(painel, (str(_dados.get("rematch_line", "")) if revanche else str(_dados.get("line", ""))).to_upper(), UiTema.CREAM, 320.0, y)
	y += 15.0
	if revanche:
		UiTema.rotulo_centro(painel, str(_dados.get("rematch_count", "")).to_upper(), UiTema.Y1, 320.0, y - 3.0)
		y += 12.0
		if bool(_dados.get("trained", false)):
			UiTema.rotulo_centro(painel, str(_dados.get("trained_text", "")).to_upper(), UiTema.R3, 320.0, y - 3.0)
			y += 12.0
	for atr in ATRIBUTOS:
		_linha_atributo(atr, y)
		y += 17.0
	y += 1.0
	var lead := str(_dados.get("lead", ""))
	if lead != "":
		UiTema.rotulo_centro(painel, UiTema.txt("lead_" + lead), UiTema.R3, 320.0, y)
	y += 14.0
	_selo_area = Control.new()
	_selo_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_selo_area.position = Vector2(X0, y)
	painel.add_child(_selo_area)
	_aviso = UiTema.rotulo(painel, "", UiTema.Y1, X0 + 130, y + 3, X1 - X0 - 130, HORIZONTAL_ALIGNMENT_RIGHT)
	_percent = UiTema.rotulo(painel, "", UiTema.WHITE, X0, y + 3)
	_percent.visible = false
	y += 22.0
	UiTema.rotulo(painel, UiTema.txt("tactic_label", "TÁTICA"), UiTema.G3, X0, y)
	y += 13.0
	var x := X0
	for t in GameState.lutas.taticas:
		_montar_tatica(t, x, y)
		x += 107.0
	y += 22.0 + 2.0 + 13.0 + 2.0
	_dica = UiTema.rotulo(painel, "", UiTema.G3, X0, y, X1 - X0, HORIZONTAL_ALIGNMENT_CENTER)
	_montar_cartao_passiva()
	var yb := 16.0 + oy + altura - 12.0 - 26.0  # a 12 px da borda de baixo da janela
	var larg_botao := (X1 - X0 - 4.0) / 2.0
	var voltar := botao_texto(Rect2(X0, yb, larg_botao, 26), UiTema.txt("back_button", "VOLTAR A TREINAR"))
	voltar.pressed.connect(func() -> void: voltar_pedido.emit())
	var lutar := botao_texto(Rect2(X0 + larg_botao + 4.0, yb, larg_botao, 26), UiTema.txt("fight_button", "LUTAR!"), UiTema.Y2, "", 2, "ui_button_fight")
	lutar.pressed.connect(func() -> void: lutar_pedido.emit())


## Sem os avisos da prévia comum (AMARELO = PODE PERDER, ESPERE FICAR VERDE): aqui perder não custa nada e não há "esperar".
func _mostrar_risco(rot: String, animar: bool) -> void:
	var mudou := rot != _selo_rotulo
	_selo_rotulo = rot
	if _selo != null:
		_selo.queue_free()
		_selo = null
	if rot == "":
		return
	_selo = UiTema.selo_carimbo(_selo_area, rot, 0, 0)
	if animar and mudou:
		_selo.modulate = Color(2.4, 2.4, 2.4)
		_selo.create_tween().tween_property(_selo, "modulate", Color.WHITE, 0.35)
	_aviso.text = ""
	_percent.visible = bool(_dados.get("show_percent", false))
	if _percent.visible:
		var pct := int(_dados.risks.get(_tatica, {}).get("percent", 0))
		_percent.text = UiTema.txt("preview_percent", "{n}%", {"n": pct})
		UiTema.pintar(_percent, UiTema.cor_risco(rot))
		_percent.position.x = _selo_area.position.x + _selo.size.x + 8.0
