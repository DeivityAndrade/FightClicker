class_name JanelaPremioBriga
extends JanelaPremioRonda
## Ronda 2a1: prêmio da noite de briga (depois da luta no beco). Mesma janela do prêmio da Ronda, com outro conteúdo: BRIGA GANHA
## (ficha nova, recorte, desafio cumprido, estilo novo, lenda) ou NOITE PERDIDA (SAIU MANCANDO, o capuz volta no próximo relógio e a
## REVANCHE fica no quadro). Só lê o `night_prize` que `GameState.briga_lutar()` devolveu; nada de regra aqui.
## Ronda 2a2 (o chefe, `boss`): na vitória vêm também o capacete (normal e/ou o raro aceso), o título da imprensa e o cartaz no menu.


## 10a: a noite da chave mundial (o prêmio traz `world`).
func _mundo() -> bool:
	return str(_premio.get("night", "")) == "world"


## 10a: 1ª vitória sobre um degrau da chave (a janela diz DEGRAU VENCIDO e a linha do degrau; nas repetições vale a de BRIGA GANHA).
func _degrau_novo() -> bool:
	return _mundo() and bool(_premio.get("win", false)) and int(_premio.get("step_won", 0)) > 0


func _titulo_da_janela(_sobe: bool) -> String:
	if bool(_premio.get("final", false)) and bool(_premio.get("win", false)):  # 10c1 (P4): o fim da lenda tem título próprio
		return UiTema.txt("world_final_prize_title", "FIM DA LENDA").to_upper()
	if _degrau_novo():
		return UiTema.txt("world_win_title", "DEGRAU VENCIDO").to_upper()
	if str(_premio.get("night", "")) == "ringue" and bool(_premio.get("win", false)):
		return str(_premio.get("title", _premio.get("win_title", UiTema.txt("ringue_win_title", "DEGRAU VENCIDO")))).to_upper()
	return str(_premio.get("title", UiTema.txt("alley_prize_title", "BRIGA GANHA"))).to_upper()


func _linhas(sobe: bool) -> Array:
	var p := _premio
	var r: Array = []
	var venceu := bool(p.get("win", false))
	var nivel := int(p.get("level", 0))
	r.append({"h": 28.0, "f": func(y: float) -> void: _ganho(y, 2)})
	r.append_array(_linha_dinheiro_noite())
	if sobe:
		var sube := str(p.get("level_up_line", "")).to_upper()
		if sube != "":
			var n := _linhas_de(sube)
			r.append({"h": 9.0 * float(n) + 7.0, "f": func(y: float) -> void: _texto(sube, UiTema.Y1, y, n)})
	if venceu:
		var linha := str(p.get("line", "")).to_upper()
		if bool(p.get("final", false)):
			linha = UiTema.txt("world_final_prize_line", "O CAMPINHO FICOU QUIETO. A LENDA FECHOU.").to_upper()  # P4: não é a linha do beco
		elif _degrau_novo():
			var ultimo := 0
			for f in GameState.dossie_mundo():
				if not bool(f.get("hidden", false)):
					ultimo = maxi(ultimo, int(f.get("step", 0)))
			linha = UiTema.txt("world_win_line_final" if int(p.get("step_won", 0)) >= ultimo else "world_win_line", "").to_upper()
		if linha != "":
			var n2 := _linhas_de(linha)
			r.append({"h": 9.0 * float(n2) + 7.0, "f": func(y: float) -> void: _texto(linha, UiTema.G3, y, n2)})
		if int(p.get("step_won", 0)) > 0:  # 8b3: a chave avançou (DEGRAU n DE 3)
			var passo := UiTema.txt("ringue_key_step", "DEGRAU {n} DE 3", {"n": int(p.get("step_won", 0))}).to_upper()
			r.append({"h": 12.0, "f": func(y: float) -> void: _linha_centrada(passo, UiTema.Y2, y)})
		if bool(p.get("dossier_new", false)):
			var d := str(p.get("dossier_line", "")).to_upper()
			var c := str(p.get("clipping_line", "")).to_upper()
			var junto := d + "  -  " + c  # 8b4: ficha e recorte numa linha so, se couber (enxuga a janela)
			if UiTema.largura_visivel(junto) <= 260.0:
				r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(junto, UiTema.Y1, y)})
			else:
				r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(d, UiTema.Y1, y)})
				r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(c, UiTema.Y1, y)})
			var manchete := str(p.get("headline", "")).to_upper()
			if manchete != "":
				var n3 := _linhas_de(manchete)
				r.append({"h": 9.0 * float(n3) + 8.0, "f": func(y: float) -> void: _texto(manchete, UiTema.G3, y, n3)})
		if bool(p.get("boss", false)) or str(p.get("trophy_new", "")) != "" or bool(p.get("hood_new", false)):  # 8b4: o campeão do Ringue também dá troféu, título e capuz
			r.append_array(_linhas_chefe())
		if bool(p.get("challenge_done", false)):
			r.append({"h": 17.0, "f": func(y: float) -> void: _faixa_desafio(y)})
			var estilo := str(p.get("style_text", "")).to_upper()
			_pagina_junta = false
			var pg := _texto_pagina()
			if estilo != "" and _mundo() and pg != "" and UiTema.largura_visivel(estilo + "  -  " + pg) <= 270.0:
				estilo = estilo + "  -  " + pg  # 10b: o estilo e a página rara numa linha só (a janela cabe na tela)
				_pagina_junta = true
			if estilo != "":
				r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(estilo, UiTema.Y1, y)})
	else:
		var perdeu := str(p.get("line", "")).to_upper()
		if perdeu != "":
			r.append({"h": 17.0, "f": func(y: float) -> void: _linha_centrada(perdeu, UiTema.R3, y)})
		var sub := str(p.get("sub", "")).to_upper()
		if sub != "":
			var n4 := _linhas_de(sub)
			r.append({"h": 9.0 * float(n4) + 8.0, "f": func(y: float) -> void: _texto(sub, UiTema.G3, y, n4)})
		if bool(p.get("revenge", false)):
			r.append({"h": 22.0, "f": func(y: float) -> void: _carimbo_revanche(y)})
	if _mundo():
		r.append_array(_linhas_mundo(venceu))
	r.append({"h": 32.0, "f": func(y: float) -> void: _bolinhas(y, nivel, sobe)})
	r.append({"h": 40.0, "f": func(y: float) -> void: _botao_voltar(y)})
	return r


## 10a: o que só a chave mundial acrescenta: a pista nova do Capivarão (derrota), a página do álbum (vitória) e a fala dele.
func _linhas_mundo(venceu: bool) -> Array:
	var p := _premio
	var r: Array = []
	if bool(p.get("final", false)):  # 10c1: a luz conta o resultado (AS LUZES VOLTARAM / O BAIRRO CONTINUA APAGADO)
		var luz := UiTema.txt("world_final_win_line" if venceu else "world_final_lose_line", "").to_upper()
		if luz != "":
			var nl := _linhas_de(luz)
			var apertado := 5.0 if (venceu and str(p.get("art_notice", "")) != "") else 0.0  # 10c2: com a linha do aviso a janela cabe na tela
			r.append({"h": 9.0 * float(nl) + 6.0 - apertado, "f": func(y: float) -> void: _texto(luz, UiTema.Y2 if venceu else UiTema.R3, y, nl)})
	var aviso := str(p.get("art_notice", "")).to_upper()  # 10c2: o aviso único da arte nova (O CAPUZ APRENDEU UM JEITO), 1 vez, só no FIM DA LENDA
	if venceu and bool(p.get("final", false)) and aviso != "":
		GameState.aviso_arte_visto()  # o marco já foi gravado pelo prêmio; garante (nunca 2 vezes)
		r.append({"h": 10.0, "f": func(y: float) -> void: _linha_aviso_arte(aviso, y)})
	if int(p.get("clue_new", 0)) > 0:
		var novo := str(p.get("clue_new_line", "")).to_upper()
		if novo != "":
			r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(novo, UiTema.Y1, y)})
		var pista := str(p.get("clue_line", "")).to_upper()
		if pista != "":
			var np := _linhas_de(pista)
			r.append({"h": 9.0 * float(np) + 6.0, "f": func(y: float) -> void: _texto(pista, UiTema.G3, y, np)})
	if not venceu and str(p.get("reason_line", "")) != "":  # 10b: onde o chefe de 2 fases te pegou e o que fazer
		var motivo := str(p.get("reason_line", "")).to_upper()
		var nm := _linhas_de(motivo)
		r.append({"h": 9.0 * float(nm) + 6.0, "f": func(y: float) -> void: _texto(motivo, UiTema.R3, y, nm)})
		var nota := str(p.get("reason_opp_line", "")).to_upper()
		if nota != "":
			var nn := _linhas_de(nota)
			r.append({"h": 9.0 * float(nn) + 6.0, "f": func(y: float) -> void: _texto(nota, UiTema.G3, y, nn)})
		var dicas: Variant = p.get("reason_tips", [])
		if dicas is Array and not (dicas as Array).is_empty():
			var dica := str((dicas as Array)[0]).to_upper()
			var nd := _linhas_de(dica)
			r.append({"h": 9.0 * float(nd) + 6.0, "f": func(y: float) -> void: _texto(dica, UiTema.Y1, y, nd)})
	if venceu and not _pagina_junta:
		var pagina := _texto_pagina()
		var cor: Color = UiTema.Y2 if str(p.get("comic_rare_new", "")) != "" else UiTema.Y1
		if pagina != "":
			r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(pagina, cor, y)})
	var fala := str(p.get("ally_line", "")).to_upper()
	if fala != "":
		var nome := UiTema.txt("capi_name", "CAPIVARÃO").to_upper()
		var nf := _linhas_de(fala)
		r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(nome, UiTema.Y1, y)})
		r.append({"h": 9.0 * float(nf) + 6.0, "f": func(y: float) -> void: _texto(fala, UiTema.CREAM, y, nf)})
	return r


var _pagina_junta := false


func _texto_pagina() -> String:
	var novas: Variant = _premio.get("comic_new", [])
	if novas is Array and (novas as Array).size() > 1:  # 10c1: o capítulo final dá 2 páginas de uma vez
		var rara := str(_premio.get("comic_rare_new", "")) != ""
		return UiTema.txt("world_pages_new", "{n} PÁGINAS NOVAS NO ÁLBUM", {"n": (novas as Array).size()}).to_upper() + ("  +  " + UiTema.txt("world_page_rare", "PÁGINA RARA NO ÁLBUM").to_upper() if rara else "")
	if str(_premio.get("comic_rare_new", "")) != "":
		return UiTema.txt("world_page_rare", "PÁGINA RARA NO ÁLBUM").to_upper()
	if str(_premio.get("comic_page_new", "")) != "":
		return UiTema.txt("world_page_new", "PÁGINA NOVA NO ÁLBUM").to_upper()
	return ""


## O que o chefe dá: o capacete (a lâmpada acesa no raro), as linhas do troféu, do título da imprensa e do cartaz do menu.
func _linhas_chefe() -> Array:
	var p := _premio
	var r: Array = []
	var trofeu := str(p.get("trophy_new", ""))
	if trofeu != "":
		var spr := ""
		var meu := _id_do_trofeu()
		var nome_t := ""
		var tw: Variant = p.get("trophy", {})
		if _mundo() and tw is Dictionary and not (tw as Dictionary).is_empty():  # 10b: o troféu do Cornélio vem no próprio prêmio (lugar 2)
			var rare := trofeu == "rare"
			spr = str(tw.get("sprite_rare" if rare else "sprite", ""))
			nome_t = UiTema.txt(str(tw.get("name_rare" if rare else "name", "")), "").to_upper()
			meu = str(tw.get("id", ""))
		for t in GameState.esconderijo().get("trophies", []):
			if spr != "" and _mundo():
				break
			if str(t.get("state", "empty")) != "empty" and (str(t.get("id", "")) == meu or spr == ""):  # 8b4: o do id novo (a prateleira tem 2 lugares ocupados)
				spr = str(t.get("sprite", ""))
				nome_t = str(t.get("name", "")).to_upper()
				if meu != "" and str(t.get("id", "")) == meu:
					break
		if spr != "" and not UiTema.sprite(spr).is_empty():
			r.append({"h": UiTema.tamanho_quadro(spr).y + 1.0, "f": func(y: float) -> void: _capacete(spr, y)})
			if nome_t != "" and meu != "" and not (_mundo() and trofeu == "rare") and not str(p.get("trophy_rare_line", "")).to_upper().contains(nome_t):  # a linha do raro já diz o nome  # 8b4: o nome do troféu do Ringue embaixo dele
				r.append({"h": 11.0, "f": func(y: float) -> void: _linha_centrada(nome_t, UiTema.Y2, y)})
	var ordem := ["trophy_line", "trophy_rare_line", "press_title_line", "cover_stamp_line", "poster_line", "menu_mark_text", "hood_line"]
	var p2: Dictionary = p.duplicate()
	if _mundo():  # 10b: as linhas do chefe da chave (o prêmio traz os ids; os textos saem daqui): troféu, título, parede do menu e o golpe da noite
		p2["trophy_line"] = UiTema.txt("alley_trophy_new", "") if trofeu == "normal" else ""
		p2["trophy_rare_line"] = UiTema.txt("world_trophy_rare", "") if trofeu == "rare" else ""
		p2["press_title_line"] = UiTema.txt("alley_press_title_new", "", {"titulo": str(p.get("press_title", ""))}) if bool(p.get("press_title_new", false)) else ""
		var parede := UiTema.txt("world_final_menu_mark" if bool(p.get("final", false)) else "world_menu_mark", "") if str(p.get("menu_layer", "")) != "" else ""
		p2["cover_stamp_line"] = UiTema.txt("world_cover_stamp_new", "CARIMBO FIM DA LENDA NA CAPA DO ÁLBUM") if bool(p.get("cover_stamp_new", false)) else ""
		var golpe := UiTema.txt("night_move_new", "") if bool(p.get("night_move_new", false)) else ""
		if parede != "" and golpe != "" and UiTema.largura_visivel(parede.to_upper() + "  -  " + golpe.to_upper()) <= 260.0:
			parede = parede + "  -  " + golpe  # as duas numa linha, se couberem (a janela cabe na tela)
			golpe = ""
		p2["menu_mark_text"] = parede
		p2["hood_line"] = golpe
	var t1 := str(p2.get("trophy_line", "")).to_upper()
	var t2 := str(p2.get("trophy_rare_line", "")).to_upper()
	var troferus_juntos := t1 != "" and t2 != "" and UiTema.largura_visivel(t1 + "  -  " + t2) <= 260.0  # 8b4: troféu novo + raro numa linha só
	if troferus_juntos:
		var jt := t1 + "  -  " + t2
		r.append({"h": 11.0, "f": func(y: float) -> void: _texto(jt, UiTema.Y2, y, 1)})
		ordem.erase("trophy_line")
		ordem.erase("trophy_rare_line")
	for k in ordem:
		var tx := str(p2.get(k, "")).to_upper()
		if tx == "":
			continue
		var n := _linhas_de(tx)
		var cor: Color = UiTema.Y2 if k == "trophy_rare_line" else UiTema.Y1
		r.append({"h": 9.0 * float(n) + 2.0, "f": func(y: float) -> void: _texto(tx, cor, y, n)})
	if not r.is_empty():
		r.append({"h": 0.0, "f": func(_y: float) -> void: pass})  # ar entre o bloco do chefe e as bolinhas da lenda
	return r


## 8b4: o id do troféu do lutador desta noite (o campeão do Ringue tem o dele no ronda.json); "" = o do chefe do beco.
func _id_do_trofeu() -> String:
	if str(_premio.get("night", "")) != "ringue":
		return ""
	for b in (GameState.ronda_cfg.noites.get("ringue", {}).get("fighters", []) as Array):
		if str(b.id) == str(_premio.get("fighter", "")) and b.get("trophy", {}) is Dictionary:
			return str((b.trophy as Dictionary).get("id", ""))
	return ""


func _capacete(spr: String, y: float) -> void:
	var q := UiTema.tamanho_quadro(spr)
	var t := UiTema.textura_rect(painel, spr, roundf(320.0 - q.x / 2.0), y)
	UiTema.alinhar(t, "center_h")


## 10c2: o ícone do capuz (9x9) + o aviso, o grupo centralizado na linha.
func _linha_aviso_arte(texto: String, y: float) -> void:
	var ic := "art_gato_preto_9"
	var tem := not UiTema.sprite(ic).is_empty()
	var grupo := UiTema.largura_visivel(texto) + (12.0 if tem else 0.0)
	var gx := roundf(320.0 - grupo / 2.0)
	var linha := Control.new()
	linha.name = "AvisoArte"
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.position = Vector2(gx, y)
	linha.size = Vector2(grupo, 9)
	linha.set_meta("ui_pos", "center_h")
	painel.add_child(linha)
	if tem:
		UiTema.textura_rect(linha, ic, 0, 0)
	UiTema.rotulo(linha, texto, UiTema.Y1, 12.0 if tem else 0.0, 0)


## Faixa vermelha "DESAFIO CUMPRIDO" com o gato, no meio da janela (fundo escuro: texto cream).
func _faixa_desafio(y: float) -> void:
	var texto := str(_premio.get("challenge_line", "")).to_upper()
	var iw := 9.0
	var grupo := iw + 4.0 + UiTema.largura_visivel(texto)
	var w := roundf(grupo + 24.0)
	if int(w) % 2 != 0:
		w += 1.0
	var faixa := UiTema.nine_patch(painel, "c_carimbo_moldura", Rect2(320.0 - w / 2.0, y, w, 16))
	faixa.set_meta("ui_pos", "center_h")
	var area := UiTema.area_nove("c_carimbo_moldura", Vector2(w, 16))
	var gx := roundf(area.position.x + (area.size.x - grupo) / 2.0)
	UiTema.textura_rect(faixa, "icon_region_black_cat_9", gx, UiTema.y_imagem(area, 9.0))
	UiTema.rotulo(faixa, texto, UiTema.R1, gx + iw + 4.0, UiTema.y_texto(area))


## Carimbo REVANCHE (a marca que fica no quadro depois da derrota).
func _carimbo_revanche(y: float) -> void:
	var texto := UiTema.txt("alley_revenge_mark", "REVANCHE")
	var w := roundf(UiTema.largura_visivel(texto)) + 14.0
	if int(w) % 2 != 0:
		w += 1.0
	var c := UiTema.nine_patch(painel, "c_carimbo_moldura", Rect2(320.0 - w / 2.0, y, w, 16))
	c.set_meta("ui_pos", "center_h")
	UiTema.rotulo_centrado(c, UiTema.area_nove("c_carimbo_moldura", Vector2(w, 16)), texto, UiTema.R1, 1, false, "center")
