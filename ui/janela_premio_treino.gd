class_name JanelaPremioTreino
extends JanelaBase
## Fase 7a2: tela de prêmio do treino fora de hora (Choque ou Demonstração). Grande e sem pressa: não tem tempo mínimo na lógica,
## só um respiro de 0,5 s contra o clique dobrado de quem estava martelando o botão quando o tempo acabou.
## Choque: VENCEU!/NÃO DEU/EMPATE, placar, "+N FORÇA +N AGILIDADE +N RESISTÊNCIA" e a linha do AQUECIDO.
## Demonstração: título pela pilha, "N QUEBRADOS", "+N FAMA" e a nota. Só lê o prêmio que o GameState devolveu em `treino_concluir()`.

signal voltar_pedido

const RESPIRO := 0.5

var _t := 0.0


## `premio` = o que `GameState.treino_concluir()` devolveu; `meta` = acertos para o prêmio cheio (Demonstração).
func abrir_com(premio: Dictionary, meta: int = 11) -> void:
	var tipo := str(premio.get("kind", ""))
	if tipo == "spar":
		_montar_choque(premio)
	elif tipo == "pads":
		_montar_pads(premio)
	elif tipo == "medida":
		_montar_medida(premio)
	elif tipo == "pegada":
		_montar_pegada(premio)
	else:
		_montar_demo(premio, meta)
	animar_entrada()


func _process(delta: float) -> void:
	_t += delta


## Moldura centralizada na altura da tela, com a faixa de título; devolve o y do primeiro conteúdo.
func _moldura(altura: float, variante: String, titulo: String, cor: Color, escala: int) -> float:
	var topo := roundf((360.0 - altura) / 2.0)
	moldura("ui_window", Rect2(176, topo, 288, altura))
	faixa_titulo(variante, Rect2(182, topo + 6.0, 276, 22), titulo, cor, escala)
	return topo + 36.0


func _montar_choque(p: Dictionary) -> void:
	var venceu := bool(p.get("venceu", false))
	var pontos := int(p.get("pontos", 0))
	var dele := int(p.get("pontos_dele", 0))
	var titulo := UiTema.txt("spar_won", "VENCEU!")
	var variante := "victory"
	var cor := UiTema.Y2
	if not venceu:
		if pontos == dele:
			titulo = UiTema.txt("spar_draw", "EMPATE")
			variante = "neutral"
			cor = UiTema.WHITE
		else:
			titulo = UiTema.txt("spar_lost", "NÃO DEU")
			variante = "neutral"
			cor = UiTema.G3
	var attrs: Dictionary = p.get("atributos", {})
	var linhas_attr := maxi(1, attrs.size())
	var warm := bool(p.get("aquecido", false)) or bool(p.get("sem_luta", false)) or bool(p.get("aquecido_ja", false))  # D8 (P2e): "já guardado" também no Choque
	var altura := 36.0 + 12.0 + 12.0 + 8.0 + 9.0 + 20.0 * float(linhas_attr) + 8.0 + (24.0 if warm else 0.0) + 8.0 + 28.0 + 12.0
	var y := _moldura(altura, variante, titulo, cor, 2)
	# Subtítulo: o nome do treino (CHOQUE) e o placar.
	rotulo_c(UiTema.txt("spar_reward_title", "TREINO FEITO"), UiTema.CREAM, y)
	y += 12.0
	rotulo_c(UiTema.txt("spar_score", "VOCÊ {a} X {b} ELE", {"a": pontos, "b": dele}), UiTema.WHITE, y)
	y += 12.0
	rotulo_c(UiTema.txt("spar_result_line", "{n} PONTOS", {"n": pontos}), UiTema.G3, y)
	y += 12.0
	divisor(188, y, 264)
	y += 8.0
	# Os ganhos grandes (escala 2), um por atributo da divisão do aparelho da arte.
	var ordem := ["strength", "agility", "endurance"]
	var n_lin := 0
	for id in ordem:
		if not attrs.has(id):
			continue
		_linha_ganho("icon_" + id, UiTema.txt("spar_reward_attr", "+{n} {atributo}", {"n": NumberFormat.fmt(float(attrs[id]), NumberFormat.TRUNCAR),
			"atributo": str(GameState.dados.atributo_info(id).get("name", id))}), UiTema.cor_atributo(id), y)
		y += 20.0
		n_lin += 1
	if n_lin == 0:
		rotulo_c("+0", UiTema.G2, y)
		y += 20.0
	y += 8.0
	if warm:
		y = _linha_aquecido(p, y)
	_botao_voltar(y + 8.0)


## P2d: Aparador. Título pela partida (APARADOR LIMPO na meta, O APARADOR SOBREVIVEU sem acerto), "N PONTOS, N ACERTOS", os ganhos e a
## linha do AQUECIDO (novo, sem luta marcada ou já guardado: o mesmo AQUECIDO do Choque, que não acumula).
func _montar_pads(p: Dictionary) -> void:
	var venceu := bool(p.get("venceu", false))
	var titulo := UiTema.txt("pads_reward_title", "APARADOR EM DIA")
	var variante := "neutral"
	var cor := UiTema.WHITE
	if venceu:
		titulo = UiTema.txt("pads_reward_title_meta", "APARADOR LIMPO")
		variante = "victory"
		cor = UiTema.Y2
	elif int(p.get("acertos", 0)) == 0:
		titulo = UiTema.txt("pads_reward_title_zero", "O APARADOR SOBREVIVEU")
		cor = UiTema.G3
	var attrs: Dictionary = p.get("atributos", {})
	var linhas_attr := maxi(1, attrs.size())
	var novo := bool(p.get("aquecido", false))
	var sem_luta := bool(p.get("sem_luta", false))
	var guardado := bool(p.get("aquecido_ja", false))
	var warm := novo or sem_luta or guardado
	var altura := 36.0 + 12.0 + 12.0 + 8.0 + 9.0 + 20.0 * float(linhas_attr) + 8.0 + (24.0 if warm else 0.0) + 8.0 + 28.0 + 12.0
	var y := _moldura(altura, variante, titulo, cor, 2)
	rotulo_c(UiTema.txt("pads_name", "APARADOR"), UiTema.CREAM, y)
	y += 12.0
	rotulo_c(UiTema.singular(UiTema.txt("pads_result_line", "{n} PONTOS, {a} ACERTOS", {"n": int(p.get("pontos", 0)), "a": int(p.get("acertos", 0))})), UiTema.WHITE, y)
	y += 12.0
	divisor(188, y, 264)
	y += 8.0
	var n_lin := 0
	for id in ["strength", "agility", "endurance"]:
		if not attrs.has(id):
			continue
		_linha_ganho("icon_" + id, UiTema.txt("spar_reward_attr", "+{n} {atributo}", {"n": NumberFormat.fmt(float(attrs[id]), NumberFormat.TRUNCAR),
			"atributo": str(GameState.dados.atributo_info(id).get("name", id))}), UiTema.cor_atributo(id), y)
		y += 20.0
		n_lin += 1
	if n_lin == 0:
		rotulo_c("+0", UiTema.G2, y)
		y += 20.0
	y += 8.0
	if warm:
		y = _linha_aquecido(p, y)
	_botao_voltar(y + 8.0)


## P2e: Na Medida. Título pela partida (NA MEDIDA na meta, O PARCEIRO NEM SUOU com 0 pontos), "PONTOS n, NA MEDIDA v, DIRETOS d", os ganhos e
## a linha do AQUECIDO (novo, sem luta marcada ou já guardado: o mesmo AQUECIDO do Choque, que não acumula).
func _montar_medida(p: Dictionary) -> void:
	var venceu := bool(p.get("venceu", false))
	var titulo := UiTema.txt("medida_reward_title", "TROCAS EM DIA")
	var variante := "neutral"
	var cor := UiTema.WHITE
	if venceu:
		titulo = UiTema.txt("medida_reward_title_meta", "NA MEDIDA")
		variante = "victory"
		cor = UiTema.Y2
	elif int(p.get("pontos", 0)) == 0:
		titulo = UiTema.txt("medida_reward_title_zero", "O PARCEIRO NEM SUOU")
		cor = UiTema.G3
	var attrs: Dictionary = p.get("atributos", {})
	var linhas_attr := maxi(1, attrs.size())
	var warm := bool(p.get("aquecido", false)) or bool(p.get("sem_luta", false)) or bool(p.get("aquecido_ja", false))
	var altura := 36.0 + 12.0 + 12.0 + 8.0 + 9.0 + 20.0 * float(linhas_attr) + 8.0 + (24.0 if warm else 0.0) + 8.0 + 28.0 + 12.0
	var y := _moldura(altura, variante, titulo, cor, 2)
	rotulo_c(UiTema.txt("medida_name", "NA MEDIDA"), UiTema.CREAM, y)
	y += 12.0
	rotulo_c(UiTema.txt("medida_result_line", "PONTOS {n}, NA MEDIDA {v}, DIRETOS {d}", {"n": int(p.get("pontos", 0)), "v": int(p.get("verdes", 0)), "d": int(p.get("diretos", 0))}), UiTema.WHITE, y)
	y += 12.0
	y = _ganhos(attrs, y)
	if warm:
		y = _linha_aquecido(p, y)
	_botao_voltar(y + 8.0)


## P2f: Pegada. Título pela partida (MANGA NA MÃO ao vencer a melhor de 3, ESCORREGADIO DEMAIS com 0 pontos), o nome PEGADA uma vez (subtítulo),
## "PLACAR v A d, CHAVES f, RASPADAS r", os ganhos e a linha do AQUECIDO (o mesmo do Choque, que não acumula).
func _montar_pegada(p: Dictionary) -> void:
	var venceu := bool(p.get("venceu", false))
	var titulo := UiTema.txt("pegada_reward_title", "TATAME EM DIA")
	var variante := "neutral"
	var cor := UiTema.WHITE
	if venceu:
		titulo = UiTema.txt("pegada_reward_title_meta", "MANGA NA MÃO")
		variante = "victory"
		cor = UiTema.Y2
	elif int(p.get("pontos", 0)) == 0:
		titulo = UiTema.txt("pegada_reward_title_zero", "ESCORREGADIO DEMAIS")
		cor = UiTema.G3
	var attrs: Dictionary = p.get("atributos", {})
	var linhas_attr := maxi(1, attrs.size())
	var warm := bool(p.get("aquecido", false)) or bool(p.get("sem_luta", false)) or bool(p.get("aquecido_ja", false))
	var altura := 36.0 + 12.0 + 12.0 + 8.0 + 9.0 + 20.0 * float(linhas_attr) + 8.0 + (24.0 if warm else 0.0) + 8.0 + 28.0 + 12.0
	var y := _moldura(altura, variante, titulo, cor, 2)
	rotulo_c(UiTema.txt("pegada_name", "PEGADA"), UiTema.CREAM, y)
	y += 12.0
	rotulo_c(UiTema.txt("pegada_result_line", "PLACAR {v} A {d}, CHAVES {f}, RASPADAS {r}", {"v": int(p.get("vitorias", 0)), "d": int(p.get("derrotas", 0)),
		"f": int(p.get("finalizacoes", 0)), "r": int(p.get("raspadas", 0))}), UiTema.WHITE, y)
	y += 12.0
	y = _ganhos(attrs, y)
	if warm:
		y = _linha_aquecido(p, y)
	_botao_voltar(y + 8.0)


## Divisor e os ganhos grandes (escala 2), um por atributo da divisão do aparelho da arte; devolve o y depois deles.
func _ganhos(attrs: Dictionary, y: float) -> float:
	divisor(188, y, 264)
	y += 8.0
	var n_lin := 0
	for id in ["strength", "agility", "endurance"]:
		if not attrs.has(id):
			continue
		_linha_ganho("icon_" + id, UiTema.txt("spar_reward_attr", "+{n} {atributo}", {"n": NumberFormat.fmt(float(attrs[id]), NumberFormat.TRUNCAR),
			"atributo": str(GameState.dados.atributo_info(id).get("name", id))}), UiTema.cor_atributo(id), y)
		y += 20.0
		n_lin += 1
	if n_lin == 0:
		rotulo_c("+0", UiTema.G2, y)
		y += 20.0
	return y + 8.0


## A linha do AQUECIDO (novo, sem luta marcada ou já guardado: apagado, "AQUECIDO JÁ GUARDADO"); devolve o y depois dela.
func _linha_aquecido(p: Dictionary, y: float) -> float:
	var novo := bool(p.get("aquecido", false))
	var sem_luta := bool(p.get("sem_luta", false))
	divisor(188, y - 4.0, 264)
	var texto := UiTema.txt("spar_warm_gain", "AQUECIDO PARA A PRÓXIMA LUTA")
	var cor_w := UiTema.Y1
	var apagado := false
	if not novo and sem_luta:
		texto = UiTema.txt("spar_warm_none", "SEM LUTA MARCADA")
		cor_w = UiTema.G2
	elif not novo:
		texto = UiTema.txt("warm_kept", "AQUECIDO JÁ GUARDADO")
		cor_w = UiTema.G2
		apagado = true
	var linha := _linha_icone_centrada("" if (not novo and sem_luta) else "icon_warm_16", texto, cor_w, y, 16.0)
	if apagado and linha.get_child_count() > 1:
		(linha.get_child(0) as CanvasItem).modulate = Color(1, 1, 1, 0.45)  # o ícone do AQUECIDO apagado: já estava guardado
	return y + 24.0


func _montar_demo(p: Dictionary, _meta: int) -> void:
	var acertos := int(p.get("acertos", 0))
	var titulo_chave := "demo_reward_title"
	var cor_t := UiTema.WHITE
	match str(p.get("titulo", "")):
		"zero":
			titulo_chave = "demo_reward_title_zero"
			cor_t = UiTema.G3
		"brick":
			titulo_chave = "demo_reward_title_brick"
			cor_t = UiTema.Y2
	var nota := UiTema.txt("demo_reward_note_zero", "") if acertos == 0 else _item_nota()
	var altura := 36.0 + 12.0 + 12.0 + 8.0 + 28.0 + 8.0 + 12.0 + 8.0 + 28.0
	var y := _moldura(altura, "victory" if str(p.get("titulo", "")) == "brick" else "neutral", UiTema.txt(titulo_chave, "PRAÇA CUMPRIDA"), cor_t, 2)
	rotulo_c(UiTema.txt("demo_name", "DEMONSTRAÇÃO"), UiTema.CREAM, y)
	y += 12.0
	rotulo_c(UiTema.txt("demo_result_line", "{n} QUEBRADOS", {"n": acertos}), UiTema.WHITE, y)
	y += 12.0
	divisor(188, y, 264)
	y += 8.0
	_linha_icone_centrada("icon_fame_16", UiTema.txt("demo_reward_fame", "+{n} FAMA", {"n": int(p.get("fama", 0))}), UiTema.COL_FAME, y, 16.0, 2)
	y += 28.0
	rotulo_c(nota, UiTema.G2, y)
	y += 12.0
	_botao_voltar(y + 8.0)


func _item_nota() -> String:
	var lista: Array = GameState.lista_ui("demo_reward_note")
	return "" if lista.is_empty() else str(lista[0])


## Texto de uma linha centralizado na janela (escala 1).
func rotulo_c(texto: String, cor: Color, y: float) -> void:
	UiTema.rotulo_centro(painel, texto, cor, 320.0, y)


## Linha de ganho em escala 2: ícone 9 px + texto, o grupo no meio da janela.
func _linha_ganho(icone: String, texto: String, cor: Color, y: float) -> void:
	_linha_icone_centrada(icone, texto, cor, y, 9.0, 2)


## Ícone (de `alt` px) + texto numa linha só, o grupo centralizado na janela (largura par). Sem `icone`, só o texto.
func _linha_icone_centrada(icone: String, texto: String, cor: Color, y: float, alt: float, escala: int = 1) -> Control:
	var lt := UiTema.largura_visivel(texto) * float(escala)
	var iw := UiTema.tamanho_quadro(icone).x if icone != "" else 0.0
	var gw := lt + (iw + 4.0 if icone != "" else 0.0)
	var w := ceilf(gw)
	if int(w) % 2 != 0:
		w += 1.0
	var linha := Control.new()
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var altura := maxf(alt, 7.0 * float(escala))
	linha.position = Vector2(320.0 - w / 2.0, y)
	linha.size = Vector2(w, altura)
	UiTema.alinhar(linha, "center_h")
	painel.add_child(linha)
	var x := roundf((w - gw) / 2.0)
	if icone != "":
		UiTema.textura_rect(linha, icone, x, roundf((altura - UiTema.tamanho_quadro(icone).y) / 2.0))
		x += iw + 4.0
	var l := UiTema.rotulo(linha, texto, cor, x, roundf((altura - 7.0 * float(escala)) / 2.0) - 2.0 * float(escala))
	l.scale = Vector2(escala, escala)
	return linha


func _botao_voltar(y: float) -> void:
	var b := botao_texto(Rect2(240, y, 160, 28), UiTema.txt("mini_back", "VOLTAR"), UiTema.WHITE, "ui_button_normal", 1, "", true)
	b.pressed.connect(func() -> void:
		if _t >= RESPIRO:
			voltar_pedido.emit())
