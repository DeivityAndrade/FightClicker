class_name JanelaFim
extends JanelaBase
## Tela de fim de carreira, em dois modos:
##  - derrota ("FIM DE CARREIRA", moldura de concreto com fita vermelha): quem venceu e quando, o motivo principal
##    com número ("FALTARAM {n} DE ..."), a estatística da luta, a dica de ação, o resumo, Legado ganho e total;
##  - aposentadoria ("SAIU POR CIMA", moldura roxa com cantos dourados): luvas penduradas (e o cinturão, se houver).
## Só mostra o que o GameState já decidiu (`fim`, `textos_fim()`). Dois botões: ÁRVORE (gastar o Legado, Fase 4) e NOVA CARREIRA.

signal nova_carreira_pedido
signal arvore_pedido
signal mural_pedido  # 6c2: o botão MURAL abre o mural (onde o hall compra)

## Borda direita dos números (a moldura vai de 110 a 530: 20 px de margem dos dois lados do conteúdo).
const BORDA_DIR := 510.0

var sfx: Sfx
var _botao_arvore: Button
var _arvore_chamando := false  # há nó para comprar: o botão ÁRVORE respira para chamar o clique
var _botao_mural: Button
var _mural_chamando := false  # há nó do hall que a Honra paga: o botão MURAL respira
var _t := 0.0
var _legado_ganho: Label
var _legado_total: Label
var _ganho := 0
var _contar := false
var _total := 0
var _reabrindo := false  # voltando do mapa da árvore: mostra os valores finais, sem contar de novo


func abrir_com(fim: Dictionary, tocar_som: bool, reabrindo: bool = false) -> void:
	_reabrindo = reabrindo
	sfx = Sfx.new()
	add_child(sfx)
	var retire := str(fim.kind) == "retire"
	var textos: Dictionary = GameState.textos_fim(fim)
	if retire:
		_montar_retire(fim, textos)
	else:
		_montar_derrota(fim, textos)
	animar_entrada()
	if tocar_som:
		if retire:
			sfx.vitoria()
		else:
			sfx.derrota()
	_animar_legado()


# --- Derrota ---

func _montar_derrota(f: Dictionary, t_: Dictionary) -> void:
	var t := t_
	# 8a1 (B3 do QA): "A GUARDA SEGUROU 0% ..." não diz nada: sem a nota do Blindado (e sem a dica dela) quando o número é 0.
	if str(t.get("opp_note_id", "")) in ["adv_blindado", "adv_acougueiro"] and not RegEx.create_from_string("(^|[^0-9])[1-9][0-9]*%").search(str(t.get("opp_note", ""))):
		t = t_.duplicate()
		for k in ["opp_note", "opp_note_tip", "opp_note_id", "passive_note", "passive_note_tip", "passive_note_id"]:
			t.erase(k)
	# 10d1: derrota para o urso: o motivo é a nota dele (a patada, os arranhões, a queda ou o pelo) e a dica é a dela; a nota da passiva e a dica
	# genérica não repetem o que a nota já diz.
	if (str(t.get("opp_note_id", "")).begins_with("adv_urso_") or str(t.get("opp_note_id", "")).begins_with("adv_cib_") or str(t.get("opp_note_id", "")).begins_with("adv_mestre_") or str(t.get("opp_note_id", "")).begins_with("adv_dono_")) and str(t.get("opp_note", "")) != "":
		t = t.duplicate()
		t["reason"] = str(t.opp_note)
		t["tip"] = str(t.get("opp_note_tip", ""))
		for k in ["passive_note", "passive_note_tip", "passive_note_id", "tip_extra", "tip_tactic", "stat"]:
			t.erase(k) if k in ["passive_note", "passive_note_tip", "passive_note_id"] else t.set(k, "")
	moldura("ui_end_frame_defeat", Rect2(110, 10, 420, 326))
	faixa_titulo("defeat", Rect2(150, 20, 340, 22), str(t.title).to_upper(), UiTema.WHITE, 2)
	var apoio := str(t.support)
	if bool(GameState.lutas.adversario(str(f.get("opponent", ""))).get("world_belt", false)):
		apoio = UiTema.txt("belt_world_lost", apoio)  # 9b: perdeu para o campeão mundial
	elif bool(GameState.lutas.adversario(str(f.get("opponent", ""))).get("national_belt", false)):
		apoio = UiTema.txt("belt_national_lost", apoio)  # 8b1: perdeu para o campeão nacional
	elif bool(GameState.lutas.adversario(str(f.get("opponent", ""))).get("regional_belt", false)):
		apoio = UiTema.txt("belt_regional_lost", apoio)  # 8a1: perdeu para o dono do Cinturão do Vale
	UiTema.rotulo_centro(painel, apoio.to_upper(), UiTema.G2, 320.0, 48.0)
	var quem := UiTema.singular(str(t.who).to_upper())
	var opp_fim: Dictionary = GameState.lutas.adversario(str(f.get("opponent", "")))
	if NomeAdv.anonimo(opp_fim):  # 10d1: o urso perde o nome até a 1ª vitória: "O INSCRITO Nº 12 VENCEU..."
		quem = quem.replace(str(opp_fim.get("name", "")).to_upper(), NomeAdv.de(opp_fim).to_upper())
	UiTema.rotulo_centro(painel, quem, UiTema.WHITE, 320.0, 62.0)

	# Motivo principal com número + estatística + dica (a dica sempre bate com o atributo decisivo).
	var linhas: Array = []
	linhas.append({"texto": UiTema.singular(str(t.reason).to_upper()), "cor": UiTema.WHITE})
	if str(t.get("defeat_phase_text", "")) != "":  # 10e2: o dono: em que fase caiu (1ª: o caçador; 2ª: o credor) e, na 2ª, o aviso da alma devolvida
		linhas.append({"texto": str(t.defeat_phase_text).to_upper(), "cor": UiTema.CREAM})
	if str(t.get("defeat_soul_text", "")) != "":
		linhas.append({"texto": str(t.defeat_soul_text).to_upper(), "cor": UiTema.Y1})
	if str(t.stat) != "":
		linhas.append({"texto": UiTema.singular(str(t.stat).to_upper()), "cor": UiTema.G3})
	if str(t.tip) != "":
		linhas.append({"texto": str(t.tip).to_upper(), "cor": UiTema.Y1, "sep": 3})
	if str(t.tip_tactic) != "":
		var extra := str(t.tip_tactic).to_upper()
		if str(t.tactic_name) != "":
			extra += ": " + str(t.tactic_name).to_upper()
		linhas.append({"texto": extra, "cor": UiTema.Y1})
	# Quando lutar (Fase 4): "VOLTE A ENFRENTAR ELE QUANDO A PRÉVIA FICAR VERDE". Vazio na derrota por azar.
	# 9c1: com a 3ª dica do Bento a caixa já tem 7 linhas: "ESPERE O VERDE" (a prévia já mostra a cor) cede o lugar.
	if str(t.get("wait_green", "")) != "" and str(t.get("bento_tip", "")) == "":
		linhas.append({"texto": str(t.wait_green).to_upper(), "cor": UiTema.GR3, "sep": 3})
	# Fase 5: dica extra (derrota na academia / com arte): mais uma linha na caixa, só se o rodapé ainda couber nos botões.
	if str(t.get("tip_extra", "")) != "":
		linhas.append({"texto": str(t.tip_extra).to_upper(), "cor": UiTema.Y1})
	# 9c1: derrota para o Bento: a 3ª dica, a 2ª arte que ajuda mais contra ele (só texto)
	if str(t.get("bento_tip", "")) != "":
		linhas.append({"texto": str(t.bento_tip).to_upper(), "cor": UiTema.Y1})
	# 7a1: nota da passiva da arte (só com arte e quando a passiva pesou) + a dica dela, logo depois da estatística.
	# A caixa só tem espaço para ~6 linhas sem encostar nos botões: com a nota, a dica genérica de atributo e a dica extra da
	# arte (que dizem o mesmo por outro caminho) cedem o lugar; a nota e a dica dela são mais específicas.
	if str(t.get("passive_note", "")) != "":
		var nova: Array = []
		for l in linhas:
			if l.texto == UiTema.singular(str(t.reason).to_upper()) or l.texto == UiTema.singular(str(t.stat).to_upper()):
				nova.append(l)
		var nota := {"texto": str(t.passive_note).to_upper(), "cor": UiTema.CREAM, "sep": 3}
		nova.append(nota)
		if str(t.get("passive_note_tip", "")) != "":
			nova.append({"texto": str(t.passive_note_tip).to_upper(), "cor": UiTema.Y1})
		for l in linhas:
			if not (l in nova) and str(l.texto) != str(t.tip).to_upper() and str(l.texto) != str(t.get("tip_extra", "")).to_upper():
				nova.append(l)
		linhas = nova
	# 10d2: dica comprida (a da PRENSA tem 62 colunas) não passa da caixa: quebra em mais linhas, em vez de cortar.
	var quebradas: Array = []
	for l in linhas:
		if UiTema.largura(str(l.texto)) > 345.0:
			var partes := _quebrar(str(l.texto), 345.0)
			for k in partes.size():
				var nova_l: Dictionary = (l as Dictionary).duplicate()
				nova_l["texto"] = str(partes[k])
				if k > 0:
					nova_l["sep"] = 0
				quebradas.append(nova_l)
		else:
			quebradas.append(l)
	linhas = quebradas
	var altura := 10.0
	for l in linhas:
		altura += 11.0 + float(l.get("sep", 0))
	var caixa := fundo_cor(Rect2(126, 76, 388, altura), UiTema.R0, true)  # caixa escura: o texto dentro fica claro
	var listra := ColorRect.new()
	listra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	listra.color = UiTema.R2
	listra.size = Vector2(3, altura)
	caixa.add_child(listra)
	# Azar (attribute == ""): sem ícone de atributo; o texto continua vindo só de textos_fim().
	var atr := str(f.reason.get("attribute", ""))
	if atr != "":
		UiTema.textura_rect(caixa, "icon_" + atr, 9, 5)
	var y := 5.0
	for l in linhas:
		y += float(l.get("sep", 0))
		var lr := UiTema.rotulo(caixa, l.texto, l.cor, 23, y, 360)
		UiTema.alinhar_motivo(lr, "left", "lista de motivos da derrota, alinhada à esquerda ao lado do ícone, na caixa escura")
		y += 11.0
	# Com 6 linhas ou mais (arte + nota da passiva) o respiro abaixo da caixa encolhe para o rodapé não encostar nos botões.
	var topo := 76.0 + altura + (3.0 if linhas.size() >= 6 else 8.0)

	var mais := _resumo(f, topo, true)
	_rodape(f, topo + 78.0 + mais, false, "")


## Quebra por palavra em linhas de até `larg` px (10d2: dicas compridas na caixa de motivos).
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


# --- Aposentadoria ---

func _montar_retire(f: Dictionary, t: Dictionary) -> void:
	moldura("ui_end_frame_retire", Rect2(110, 10, 420, 326))
	faixa_titulo("retire", Rect2(150, 20, 340, 22), str(t.title).to_upper(), UiTema.WHITE, 2)
	UiTema.rotulo_centro(painel, str(t.support).to_upper(), UiTema.P2, 320.0, 48.0)
	var belts := int(f.summary.get("belts", 0))
	var cinturao := belts > 0
	var regional := GameState.cinturao_regional()
	var nacional := GameState.has_method("cinturao_nacional") and GameState.cinturao_nacional()  # 8b1 (design: cinturao_nacional())
	var mundial := GameState.has_method("cinturao_mundial") and GameState.cinturao_mundial()  # 9b
	var amador := belts - (1 if regional else 0) - (1 if nacional else 0) - (1 if mundial else 0) > 0
	var luvas := UiTema.nome_luvas_penduradas()
	if GameState.campanha_completa():
		# Passou o posto depois de vencer o Kid: o selo da campanha completa fica preso no canto da moldura (como a folhinha do dia).
		var selo := UiTema.textura_rect(painel, "seal_campaign_complete", 108.0, 4.0)
		selo.name = "SeloCampanha"
	if mundial:
		# 9b: 4 cinturões não cabem grandes nos 420 px da moldura: o mundial vai grande (animado) e os 3 de antes viram ícones 16x16 ao lado.
		var itens_m: Array = []
		for par in [[amador, "icon_belt_amateur"], [regional, "icon_belt_regional"], [nacional, "icon_belt_national"]]:
			if bool(par[0]):
				itens_m.append({"nome": str(par[1]), "anim": false})
		itens_m.append({"nome": "belt_world_big", "anim": true})
		var total_m := 12.0 * float(itens_m.size() - 1)
		for it in itens_m:
			total_m += UiTema.tamanho_quadro(str(it.nome)).x
		var xm := roundf(320.0 - total_m / 2.0)
		for it in itens_m:
			var nm := str(it.nome)
			var qm := UiTema.tamanho_quadro(nm)
			if bool(it.anim):
				var cm := AnimSprite.new()
				cm.definir(nm)
				cm.position = Vector2(xm + UiTema.pivo(nm).x, 62.0 + 24.0 + (UiTema.pivo(nm).y - 24.0))
				cm.tocar([0, 1, 2], 6.0, true)
				painel.add_child(cm)
			else:
				UiTema.textura_rect(painel, nm, xm, 62.0 + roundf((52.0 - qm.y) / 2.0))
			xm += qm.x + 12.0
		UiTema.rotulo_centro(painel, UiTema.txt("belt_world_unlock", "VOCÊ ESTÁ NO TOPO DA LIGA").to_upper(), UiTema.Y1, 320.0, 115.0)
	elif amador or regional or nacional:
		# Luvas e cinturões lado a lado (8a1: o Cinturão do Vale também), o grupo centralizado na janela (o AnimSprite é desenhado a partir do pivô).
		# 8b1: com o cinturão nacional são 3 cinturões grandes (352 px): as luvas saem da fileira para tudo caber nos 420 px da moldura.
		var itens: Array = [] if nacional else [{"nome": luvas, "anim": false}]
		if amador:
			itens.append({"nome": "belt_amateur_big", "anim": true})
		if regional:
			itens.append({"nome": "belt_regional_big", "anim": true})
		if nacional:
			itens.append({"nome": "belt_national_big", "anim": true})
		var folga := 24.0 if itens.size() < 3 else (16.0 if not nacional else 12.0)
		var total := folga * float(itens.size() - 1)
		for it in itens:
			total += UiTema.tamanho_quadro(str(it.nome)).x
		var x := roundf(320.0 - total / 2.0)
		for it in itens:
			var nome_it := str(it.nome)
			var q := UiTema.tamanho_quadro(nome_it)
			if bool(it.anim):
				var cint := AnimSprite.new()
				cint.definir(nome_it)
				cint.position = Vector2(x + UiTema.pivo(nome_it).x, 62.0 + 24.0 + (UiTema.pivo(nome_it).y - 24.0))
				cint.tocar([0, 1, 2], 6.0, true)
				painel.add_child(cint)
			else:
				UiTema.textura_rect(painel, nome_it, x, 62)
			x += q.x + folga
		if nacional:
			UiTema.rotulo_centro(painel, UiTema.txt("belt_national_unlock", "COMPLEXO DE ELITE LIBERADO").to_upper(), UiTema.Y1, 320.0, 115.0)
		elif regional:
			UiTema.rotulo_centro(painel, UiTema.txt("belt_regional_unlock_done" if bool(GameState.permanente.get("center_reached", false)) else "belt_regional_unlock", "CENTRO DE TREINAMENTO LIBERADO").to_upper(), UiTema.Y1, 320.0, 115.0)
	else:
		# Luvas no meio da janela.
		var luvas_rect := UiTema.textura_rect(painel, luvas, roundf(320.0 - UiTema.tamanho_quadro(luvas).x / 2.0), 62)
		luvas_rect.set_meta("ui_pos", "center_h")
	var mais_r := _resumo(f, 126.0, false)
	_rodape(f, 126.0 + 78.0 + mais_r, cinturao, str(t.get("tip_extra", "")), regional)


# --- Partes comuns ---

func _resumo(f: Dictionary, y: float, com_retrato: bool) -> float:
	var s: Dictionary = f.summary
	var x := 172.0 if com_retrato else 150.0
	var borda := BORDA_DIR if com_retrato else BORDA_DIR - 20.0  # sem retrato o bloco é recuado 20 px dos dois lados
	if com_retrato:
		retrato(UiTema.nome_retrato_jogador(), "ui_portrait_frame", 130, y + 2, false)
	UiTema.rotulo(painel, GameState.titulo_resumo(), UiTema.CREAM, x, y)  # Fase 6b1: "RESUMO DE {NOME}"
	var linhas := [
		[UiTema.txt("sum_wins", "VITÓRIAS"), str(int(s.wins)), UiTema.WHITE],
		[UiTema.txt("sum_belts", "CINTURÕES"), str(int(s.belts)), UiTema.WHITE],
		[UiTema.txt("sum_fame", "FAMA"), str(int(s.fame)), UiTema.P2],
		[UiTema.txt("sum_money", "DINHEIRO GANHO"), UiTema.dinheiro(float(s.money_earned)), UiTema.Y1],
		[UiTema.txt("sum_time", "TEMPO DE JOGO"), UiTema.tempo(float(s.play_seconds)), UiTema.WHITE],
	]
	var yy := y + 14.0
	for l in linhas:
		UiTema.rotulo(painel, l[0], UiTema.G3, x, yy)
		var v := UiTema.rotulo(painel, l[1], l[2], 0, yy)
		v.position.x = roundf(borda - UiTema.largura_visivel(l[1]))
		yy += 11.0
	# Fase 5: a arte da carreira (sum_art), só quando houve uma. Devolve os px a mais que o resumo ocupou.
	var arte := str(s.get("art", ""))
	if arte != "":
		UiTema.rotulo(painel, UiTema.txt("sum_art", "ARTE"), UiTema.G3, x, yy)
		var nome_arte := GameState.nome_arte(arte).to_upper()
		var va := UiTema.rotulo(painel, nome_arte, UiTema.P2, 0, yy)
		va.position.x = roundf(borda - UiTema.largura_visivel(nome_arte))
		return 11.0
	return 0.0


func _rodape(f: Dictionary, y_: float, cinturao: bool, dica_extra: String, regional: bool = false) -> void:
	var y := y_ - (4.0 if str(GameState.textos_fim(f).get("dojo_lap_line", "")) != "" else 0.0)  # 10f1: com a linha da volta o rodapé sobe 4 px
	divisor(126, y, 388)
	UiTema.textura_rect(painel, "icon_legacy_16", 130, y + 6)
	UiTema.rotulo(painel, UiTema.txt("sum_legacy_gain", "LEGADO GANHO"), UiTema.P2, 152, y + 10)
	_legado_ganho = UiTema.rotulo(painel, "+0", UiTema.P2, 0, y + 8)
	_legado_ganho.scale = Vector2(2, 2)
	_ganho = int(f.legacy_gained)
	_total = int(f.legacy_total)
	# Ganhos pequenos (< 5) já aparecem no valor final; só os maiores contam de 0 até o valor.
	_contar = _ganho >= 5 and not _reabrindo
	_posicionar_ganho("+%d" % (0 if _contar else _ganho))
	var yy := y + 28.0
	UiTema.rotulo(painel, UiTema.txt("sum_legacy_total", "LEGADO TOTAL"), UiTema.WHITE, 152, yy)
	var total_ini := _total - _ganho if _contar else _total
	_legado_total = UiTema.rotulo(painel, str(total_ini), UiTema.WHITE, 0, yy)
	_posicionar_total(str(total_ini))
	yy += 12.0
	if cinturao:
		var bonus := int(GameState.previa_aposentar().get("bonus", 0))
		if bonus > 0:
			UiTema.rotulo(painel, UiTema.txt("retire_confirm_bonus", "INCLUI +{n} POR SAIR COM O CINTURÃO", {"n": bonus}),
				UiTema.Y1, 152, yy)
			yy += 11.0
	var linha_dojo := str(GameState.textos_fim(f).get("dojo_lap_line", ""))  # 10f1: "VOLTA DA VITÓRIA: +n" (só quem passou o posto no dojo)
	if linha_dojo != "":
		linha_dojo = UiTema.txt("dojo_lap_end_line", linha_dojo, {"n": str(int(f.summary.get("dojo_lap", 0)))})  # inteiro, como o LEGADO GANHO ao lado
	if linha_dojo != "":
		var l_dojo := UiTema.rotulo(painel, linha_dojo.to_upper(), UiTema.CREAM, 152, yy)
		l_dojo.name = "VoltaDaVitoria"
		UiTema.alinhar_motivo(l_dojo, "left", "linha da conta do Legado, alinhada com as outras linhas do rodapé")
		yy += 14.0  # respiro antes da HONRA e dos botões
	if dica_extra != "":
		UiTema.rotulo(painel, dica_extra.to_upper(), UiTema.Y1, 152, yy)
		yy += 11.0
	# 8a2: a linha "a mudança chega na próxima versão" saiu da tela de fim: o texto agora é "USE O MUDAR" (vale só no HUD, antes de passar o posto).
	var retire := str(f.kind) == "retire"
	if retire:
		_linha_honra(f, yy)  # 6c2: "+N HONRA" (nunca na derrota; nunca no HUD)
	# Três botões na largura útil (130..510), 4 px entre eles: ÁRVORE (gastar o Legado) e MURAL (gastar a Honra no hall), pequenos,
	# e o principal RECEBER NOVO DISCÍPULO, maior. Quem não quer comprar nada clica 1 vez no principal e já está na garagem.
	# A fileira tem 1 botão largo de propósito (ui_align_row = free).
	UiTema.fileira_livre(painel, "ÁRVORE e MURAL são pequenos e RECEBER NOVO DISCÍPULO é o botão principal, maior de propósito")
	_arvore_chamando = GameState.ha_no_compravel()
	_botao_arvore = UiTema.botao(painel, Rect2(130, 290, 94, 32), "c_btn_papel_normal")
	_botao_arvore.name = "BotaoArvore"
	UiTema.botao_conteudo(_botao_arvore, UiTema.txt("tree_button", "ÁRVORE"), UiTema.BR1 if _arvore_chamando else UiTema.INK, 1,
		"icon_skill_map", 5.0)
	_botao_arvore.pressed.connect(func() -> void: arvore_pedido.emit())
	for n in GameState.hall_lista():
		if str(n.state) == "buyable":
			_mural_chamando = true
	_botao_mural = UiTema.botao(painel, Rect2(228, 290, 94, 32), "c_btn_papel_normal")
	_botao_mural.name = "BotaoMural"
	UiTema.botao_conteudo(_botao_mural, UiTema.txt("mural_button", "MURAL"), UiTema.P0 if _mural_chamando else UiTema.INK, 1,
		"icon_honor_16", 5.0)
	_botao_mural.pressed.connect(func() -> void: mural_pedido.emit())
	# Fase 6b1: RECEBER NOVO DISCÍPULO (22 letras). Em escala 2 não cabe nos 184 px do botão: usa NOVO DISCÍPULO (plano B do Roteirista).
	var texto_botao := UiTema.txt("new_disciple_button", "RECEBER NOVO DISCÍPULO")
	if UiTema.largura_visivel(texto_botao) * 2.0 > 184.0 - 12.0:
		texto_botao = UiTema.txt("new_disciple_button_short", "NOVO DISCÍPULO")
	var b := botao_texto(Rect2(326, 290, 184, 32), texto_botao, UiTema.WHITE, "ui_button_normal", 2, "", true)
	b.name = "BotaoNovoDiscipulo"
	b.pressed.connect(func() -> void: nova_carreira_pedido.emit())


## Honra da saída (design 6c2 §2.3): "+N HONRA" com a roseta e o saldo à direita; com 0 vitórias, o aviso `retire_no_honor`.
func _linha_honra(f: Dictionary, y: float) -> void:
	var ganho := int(f.get("honor_gained", 0))
	if ganho <= 0:
		UiTema.rotulo(painel, UiTema.txt("retire_no_honor", "HONRA SÓ COM 1 VITÓRIA"), UiTema.G2, 152, y)
		return
	var icone := UiTema.textura_rect(painel, "icon_honor", 152, y)
	icone.name = "IconeHonra"
	var texto := UiTema.txt("end_honor_gain", "+{n} HONRA", {"n": NumberFormat.fmt(float(ganho))})
	var l := UiTema.rotulo(painel, texto, UiTema.COL_HONOR, 164, y)
	l.name = "HonraGanha"
	var saldo := UiTema.txt("mural_honor_balance", "HONRA: {n}", {"n": NumberFormat.fmt(float(GameState.honra()))})
	var s := UiTema.rotulo(painel, saldo, UiTema.G3, 0, y)
	s.position.x = roundf(BORDA_DIR - UiTema.largura_visivel(saldo))
	if not _reabrindo:
		l.modulate = Color(1.8, 1.8, 1.8)
		l.create_tween().tween_property(l, "modulate", Color.WHITE, 0.5)


func _process(delta: float) -> void:
	_t += delta
	if _botao_arvore != null and _arvore_chamando:
		var k := 0.5 + 0.5 * sin(_t * 4.0)
		_botao_arvore.modulate = Color.WHITE.lerp(Color(1.2, 1.15, 1.0), k)
	if _botao_mural != null and _mural_chamando:
		_botao_mural.modulate = Color.WHITE.lerp(Color(1.2, 1.2, 1.25), 0.5 + 0.5 * sin(_t * 4.0))


func _posicionar_ganho(texto: String) -> void:
	_legado_ganho.text = texto
	_legado_ganho.position.x = roundf(BORDA_DIR - UiTema.largura_visivel(texto) * 2.0)


func _posicionar_total(texto: String) -> void:
	_legado_total.text = texto
	_legado_total.position.x = roundf(BORDA_DIR - UiTema.largura_visivel(texto))


# Contagem: o Legado ganho sobe até o valor e o total acompanha (já foi somado pelo GameState).
func _animar_legado() -> void:
	if not _contar:
		return
	var tw := create_tween()
	tw.tween_interval(0.3)
	tw.tween_method(func(p: float) -> void:
		var parte := int(floorf(_ganho * p + 0.0001))
		_posicionar_ganho("+%d" % parte)
		_posicionar_total(str(_total - _ganho + parte)), 0.0, 1.0, 0.7)
	tw.tween_callback(func() -> void:
		_posicionar_ganho("+%d" % _ganho)
		_posicionar_total(str(_total))
		if _ganho > 0:
			_legado_ganho.modulate = Color(1.8, 1.8, 1.8)
			_legado_ganho.create_tween().tween_property(_legado_ganho, "modulate", Color.WHITE, 0.35)
			sfx.moeda())
