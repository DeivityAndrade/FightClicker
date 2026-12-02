extends SceneTree
## QA Fase 5.4 (adaptado do qa_f53_play2): joga do zero pela UI com entrada sintetica (sem F12), numa janela real.
## Uso: godot --path . --resolution 1280x720 --script res://tests/qa_f53_play.gd -- <prefixo> <semente> <escala> <cps> [max_carreiras]
## Salva em user://test/autoload/ (nunca no save real). Imagens em OUT.

const OUT := "C:/Users/deivi/AppData/Local/Temp/claude/4ea5d9e6a0b1fa65/ba632f0d-dc81-4067-8465-81b47bdd6b21/scratchpad/qa54play/"
const PONTO := Vector2(336, 222)

var gs: Node
var cena: Control
var sala
var fluxo
var barra
var pre := "p"
var cps := 4.5
var escala := 3.0
var relogio := 0.0  # tempo de jogo percorrido (s), inclusive telas
var acc_clique := 0.0
var t_compra := 0.0
var t_risco := 0.0
var t_foco := 0.0
var n_clicou := 0
var n_sem_numero := 0
var carreira_atual := 1
var marcos: Array = []
var total_jogo := 0.0
var shots_feitos := {}
var box_t := 1.0
var maos_caixa := 0.0
var max_juntas := 0
var caixas_abertas := 0
var ev_frenzy := 0
var ev_crew := 0
var ev_perdidos := 0
var ev_em_janela := 0
var bolsa_ganhos: Array = []
var ultimo_ev_visto := false
var viol_relogio := 0
var viol_treino := 0
var ultimo_clock := 0.0
var ultimo_treino := 0.0
var ultimo_ativa := true
var n_dia := 0
var n_luta_inic := 0
var n_lutar_click := 0
var dias_log: Array = []
var avisos_log: Array = []
var escolhas_dia: Array = []
var maior_parada := 0.0
var parada_atual := 0.0
var t_mapa := 0.0
var fim_visitado := -1
var n_mapa_sala := 0
var n_mapa_fim := 0
var n_compras_mapa := 0
var bugs54: Array = []


func win(p: Vector2) -> Vector2:
	return root.get_final_transform() * p


func mover(p: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = win(p)
	ev.global_position = ev.position
	Input.parse_input_event(ev)


func clicar(p: Vector2) -> void:
	mover(p)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = win(p)
	ev.global_position = ev.position
	ev.pressed = true
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(ev)
	var ev2 := ev.duplicate() as InputEventMouseButton
	ev2.pressed = false
	ev2.button_mask = 0
	Input.parse_input_event(ev2)


func shot(nome: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(OUT + pre + "_" + nome + ".png")


func shot_uma_vez(nome: String) -> void:
	if not shots_feitos.has(nome):
		shots_feitos[nome] = true
		shot(nome)


func p(s: String) -> void:
	print("QA| ", s)


func marco(s: String) -> void:
	var linha := "[carreira %d, jogo %s, relogio %s] %s" % [carreira_atual, fmt(gs.tempo_jogo), fmt(relogio), s]
	marcos.append(linha)
	p(linha)


func fmt(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]


func frames(n: int) -> void:
	for i in n:
		await process_frame


# espera por tempo REAL (s)
func esperar(seg: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < seg * 1000.0:
		await process_frame


func achar_botao(raiz: Node, texto: String) -> Button:
	if raiz is Button and raiz.visible:
		var b := raiz as Button
		if b.text == texto:
			return b
		for c in b.get_children():
			if c is Label and c.text == texto:
				return b
	for c in raiz.get_children():
		var r := achar_botao(c, texto)
		if r != null:
			return r
	return null


func clicar_botao(b: Button) -> void:
	var r := b.get_global_rect()
	clicar(r.get_center())


func numero_novo() -> Object:
	var m = null
	for n in sala._numeros:
		if n.ativo and (m == null or n._t < m._t):
			m = n
	return m


func on_clicou(_g: float, _c: bool, _a: String, _at: String, _t: String) -> void:
	n_clicou += 1


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	pre = args[0] if args.size() > 0 else "p"
	var semente := int(args[1]) if args.size() > 1 else 1
	escala = float(args[2]) if args.size() > 2 else 3.0
	cps = float(args[3]) if args.size() > 3 else 4.5
	var max_carreiras := int(args[4]) if args.size() > 4 else 2
	passivo = args.size() > 6 and args[6] == "passivo"
	gs = root.get_node("GameState")
	gs.autosave_ativo = false
	gs.rng.seed = semente
	cena = load("res://scenes/garagem.tscn").instantiate()
	root.add_child(cena)
	sala = cena.get_node("Sala")
	fluxo = cena.get_node("Fluxo")
	barra = cena.get_node("BarraBaixo")
	gs.clicou.connect(on_clicou)
	gs.dia_da_luta_chegou.connect(func() -> void: n_dia += 1; dias_log.append("dia da luta: carreira %d, dia %d, escada %d, risco %s" % [carreira_atual, gs.dia_campanha(), gs.indice_escada, str(gs._risco_hud.rotulo)]))
	gs.aviso_data.connect(func(d: int) -> void: avisos_log.append("aviso %d dias, dia %d, carreira %d" % [d, gs.dia_campanha(), carreira_atual]))
	gs.luta_iniciada.connect(func(_i: Dictionary) -> void: n_luta_inic += 1)
	gs.bolsa_paga.connect(func(g: float) -> void: bolsa_ganhos.append(g))
	await frames(20)
	gs.apagar_save()
	gs.definir_assistido(true)
	if args.size() > 5 and args[5] == "gym":
		gs.indice_escada = 4
		gs.cinturao = true
		gs.local_id = "gym"
		gs.permanente["arts_unlocked"] = ["boxing", "bjj"]
		gs.permanente["last_art"] = "boxing"
		gs.arte_id = ""
		gs.arte_segundos = 0.0
		gs._atualizar_traco()
		for ap in gs.dados.todos_aparelhos():
			if gs.aparelho_existe(ap.id) and not gs.aparelho_montado(ap.id):
				gs.aparelhos_montados_ids.append(ap.id)
		gs.nivel_luva = 2
		gs.atributos["strength"] = 1500000.0
		gs.atributos["agility"] = 900000.0
		gs.atributos["endurance"] = 3000000.0
		gs.treino = 100000.0
		gs.dinheiro = 1500.0
		gs.EVENTO_ESPERA_MIN = 15.0
		gs.EVENTO_ESPERA_MAX = 25.0
		gs._emitir_tudo(false)
		gs.permanente_mudou.emit()
		p("GYM: na academia com cinturao, $1500, Tonhao na frente")
	if args.size() > 5 and args[5] == "boost":
		gs.dinheiro = 7000.0
		gs.EVENTO_ESPERA_MIN = 12.0
		gs.EVENTO_ESPERA_MAX = 20.0
		gs.geradores[gs.dados.geradores[1].id] = 30
		p("BOOST: dinheiro 7000, eventos a cada 12-20 s, 30 Tios")
	await frames(3)
	p("janela=%s escala=%s cps=%s semente=%s carreira=%s legado=%s" % [root.size, escala, cps, semente, gs.numero_carreira(), gs.permanente.legacy_total])
	Engine.time_scale = escala
	await jogar(max_carreiras)
	Engine.time_scale = 1.0
	p("== MARCOS ==")
	for m in marcos:
		p(m)
	p("caixas_abertas=%d mao_na_caixa=%.0fs max_juntas=%d" % [caixas_abertas, maos_caixa, max_juntas])
	p("eventos: luva x7=%d bolsa=%d bolsas_pagas=%s" % [ev_frenzy, ev_crew, str(bolsa_ganhos.size())])
	p("VIOLACOES relogio=%d treino=%d | dias de luta=%d | lutas iniciadas=%d cliques LUTAR=%d | maior parada(s)=%.1f" % [viol_relogio, viol_treino, n_dia, n_luta_inic, n_lutar_click, maior_parada])
	for d in dias_log: p(d)
	for a in avisos_log: p(a)
	for e in escolhas_dia: p("escolha no dia: " + e)
	p("MAPA: aberto da sala %d vezes, do fim %d vezes, %d compras pelo mapa" % [n_mapa_sala, n_mapa_fim, n_compras_mapa])
	for b in bugs54: p("BUG54: " + b)
	p("nos finais=%d legado=%d" % [gs.nos_comprados().size(), gs.legado_disponivel()])
	p("cliques=%d sem_numero=%d avisos=%s" % [n_clicou, n_sem_numero, gs.avisos])
	quit(0)


func jogar(max_carreiras: int) -> void:
	var ultimo := Time.get_ticks_usec()
	var gastos_fim := 0.0
	var primeira_vitoria_marcada := {}
	var limite_real := Time.get_ticks_msec() + 25 * 60 * 1000
	var tinha_fim := false
	var algoz_ant := ""
	var vit_antes := 0
	while Time.get_ticks_msec() < limite_real:
		await process_frame
		var agora := Time.get_ticks_usec()
		var dt := float(agora - ultimo) / 1e6 * escala
		ultimo = agora
		relogio += dt
		var ativa: bool = gs.sala_ativa()
		if not ativa and not ultimo_ativa:
			if gs.segundos_campanha - ultimo_clock > 1e-9:
				viol_relogio += 1
				p("VIOLACAO: relogio andou com a sala parada (%.3f -> %.3f)" % [ultimo_clock, gs.segundos_campanha])
		if not ativa:
			parada_atual += dt
			maior_parada = maxf(maior_parada, parada_atual)
		else:
			parada_atual = 0.0
		ultimo_ativa = ativa
		ultimo_clock = gs.segundos_campanha
		if gs.numero_carreira() != carreira_atual:
			carreira_atual = gs.numero_carreira()
			marco("NOVA CARREIRA iniciada. legado=%d nos=%s metronomo=%d algoz=%s" % [gs.permanente.legacy_total, str(gs.nos_comprados()), gs.nivel_metronomo, gs.algoz()])
			if carreira_atual > max_carreiras:
				return
			vit_antes = 0
		var jan = fluxo.janela
		# --- telas ---
		if jan != null:
			await tratar_janela(jan)
			continue
		if fluxo.tela.visible:
			continue
		if fluxo.cartao != null:
			shot_uma_vez("cartao_c%d" % carreira_atual)
			clicar(PONTO)  # 1 clique fecha o cartao (nao gasta: pode ser o clique que fecha)
			await frames(3)
			continue
		# --- garagem livre ---
		var tc0 := n_clicou
		if gs.evento_dourado_restante > 0.0 and sala._evento_rect.size != Vector2.ZERO:
			var tipo: String = gs.evento_dourado_tipo
			var t_antes: float = gs.treino
			var vb: float = gs.valor_bolsa()
			var fr0: float = gs.frenesi_restante
			clicar(sala._evento_rect.get_center())
			await process_frame
			if tipo == "crew":
				ev_crew += 1
				marco("BOLSA pega: treino %s -> %s (valor_bolsa previsto %s) frenesi=%s" % [NumberFormat.fmt(t_antes), NumberFormat.fmt(gs.treino), NumberFormat.fmt(vb), gs.frenesi_restante > fr0])
			else:
				ev_frenzy += 1
				marco("LUVA x7 pega: frenesi=%.1f s" % gs.frenesi_restante)
		if gs.evento_dourado_restante <= 0.0 and ultimo_ev_visto:
			pass
		var cxs: Array = gs.caixas()
		if cxs.size() > 0:
			maos_caixa += dt
			box_t += dt
			max_juntas = maxi(max_juntas, cxs.size())
			var it := str(cxs[0].item)
			var cx = sala._caixas.get(it)
			if box_t >= 1.0 and cx != null and not cx.abrindo:
				box_t = 1.0 - 1.0 / cps
				var tr0: float = gs.treino
				var h0: int = int(cxs[0].hits)
				clicar(cx.area().get_center())
				await process_frame
				if n_clicou != tc0:
					marco("BUG: clique na caixa treinou")
				if h0 == 2:
					caixas_abertas += 1
					box_t = -1.2
					marco("caixa %s aberta (hits=3, aparelho=%s, foco=%s)" % [it, gs.aparelho_montado(it), gs.foco])
			acc_clique = 0.0
		else:
			box_t = 0.0
			acc_clique += dt * cps
		while acc_clique >= 1.0:
			acc_clique -= 1.0
			var antes := n_clicou
			clicar(PONTO)
			await process_frame
			if n_clicou == antes + 1:
				var n = numero_novo()
				if n == null or n._t > 0.2:
					n_sem_numero += 1
		t_mapa += dt
		if t_mapa >= 20.0:
			t_mapa = 0.0
			var bm = cena.find_child("BotaoMapa", true, false)
			if bm != null:
				var brilha_gs: bool = gs.ha_no_compravel()
				await esperar(0.35)
				marco("botao da arvore: brilhando=%s ha_no_compravel=%s pode_abrir=%s compraveis=%d legado=%d" % [bm.brilhando(), brilha_gs, gs.pode_abrir_arvore(), gs.nos_compraveis(), gs.legado_disponivel()])
				if bm.brilhando() != gs.ha_no_compravel():
					bugs54.append("brilho do botao diferente de ha_no_compravel (c%d)" % carreira_atual)
				if gs.ha_no_compravel() and gs.pode_abrir_arvore():
					n_mapa_sala += 1
					clicar_botao(bm)
					await esperar(0.8)
					if not (fluxo.janela != null and nome_nj(fluxo.janela) == "JanelaMapa"):
						bugs54.append("clique no botao nao abriu o mapa (c%d)" % carreira_atual)
		t_compra += dt
		if t_compra >= 1.0:
			t_compra = 0.0
			comprar_tudo()
		t_foco += dt
		t_risco += dt
		if t_foco >= 60.0:
			t_foco = 0.0
			ajustar_foco()
		if t_risco >= 8.0:
			t_risco = 0.0
			await decidir_luta()
		if gs.tempo_jogo > 62.0 * 60.0 and gs.pode_aposentar():
			marco("62 min sem fim: aposentar")
			await aposentar_clicando()
	marco("TEMPO REAL ESGOTADO")


func ajustar_foco() -> void:
	var opp: Dictionary = gs.proximo_adversario()
	if opp.is_empty() or gs.indice_escada == 0:
		return
	var atr: String = gs.motor.destaque(gs._atributos_array(), gs._array_adversario(opp))
	var mapa := {"strength": "punching_bag", "agility": "jump_rope", "endurance": "treadmill"}
	if gs.aparelho_montado("speed_bag") and gs.foco != "speed_bag" and randf() < 0.5:
		gs.definir_foco("speed_bag")
		return
	if gs.aparelho_montado("grappling_dummy") and gs.foco != "grappling_dummy" and randf() < 0.5:
		gs.definir_foco("grappling_dummy")
		return
	if atr != "" and atr != "strength":
		var alvo: String = mapa[atr]
		gs.definir_foco(alvo if gs.foco == "punching_bag" else "punching_bag")
	else:
		gs.definir_foco("punching_bag")


func comprar_tudo() -> void:
	var tentativas := 0
	var comprou := true
	while comprou and tentativas < 30:
		comprou = false
		tentativas += 1
		for ap in ["treadmill", "jump_rope", "speed_bag", "grappling_dummy"]:
			if not gs.aparelho_existe(ap):
				continue
			if gs.pode_comprar_aparelho(ap) and gs.comprar_aparelho(ap):
				marco("comprou aparelho %s (treino sobrou %s)" % [ap, NumberFormat.fmt(gs.treino)])
				comprou = true
		if gs.pode_comprar_luva():
			var prox: Dictionary = gs.proxima_luva()
			if gs.comprar_luva():
				marco("comprou luva nivel %d" % gs.nivel_luva)
				comprou = true
				continue
		if gs.pode_comprar_crew_click():
			if gs.comprar_crew_click():
				marco("comprou Grito da equipe (clique agora %s, equipe %s/s)" % [NumberFormat.fmt(gs.por_clique()), NumberFormat.fmt(gs.producao_total())])
				comprou = true
				continue
		if gs.pode_comprar_metronomo():
			if gs.comprar_metronomo():
				marco("comprou Metronomo nivel %d (money=%d)" % [gs.nivel_metronomo, gs.dinheiro])
				comprou = true
				continue
		if gs.pode_comprar_gerador_pago("gen_paid_1"):
			if gs.comprar_gerador_pago("gen_paid_1"):
				marco("comprou Prof. Nelson #%d" % gs.geradores_pagos["gen_paid_1"])
				comprou = true
				continue
		# treino: melhoria do foco, tio, vizinho, pela razao ganho/custo
		var foco: String = gs.foco
		var m: Dictionary = gs.proxima_melhoria(foco)
		var custo_m: float = float(m.cost) if not m.is_empty() else INF
		var custo_t: float = gs.custo_gerador("retired_uncle")
		var custo_v: float = gs.custo_gerador("neighbor_kid")
		var ganho_m := 0.0
		if not m.is_empty():
			ganho_m = (float(m.multiplier) - 1.0) * gs.por_clique() * cps * 1.2
		var r_m := ganho_m / custo_m if not m.is_empty() else 0.0
		var r_t := 8.0 / custo_t
		var r_v := 1.0 / custo_v
		var melhor := "m" if (r_m >= r_t and r_m >= r_v) else ("t" if r_t >= r_v else "v")
		if melhor == "m" and gs.comprar_melhoria(foco):
			comprou = true
		elif melhor == "t" and gs.comprar_gerador("retired_uncle"):
			comprou = true
			if gs.quantidade_gerador("retired_uncle") == 1:
				marco("comprou o 1o Tio aposentado (renda passiva %s/s, pessoas na garagem=%d)" % [NumberFormat.fmt(gs.producao_total()), gs.pessoas_desenhadas("retired_uncle")])
		elif melhor == "v" and gs.comprar_gerador("neighbor_kid"):
			comprou = true
			if gs.quantidade_gerador("neighbor_kid") == 1:
				marco("comprou o 1o Vizinho (renda passiva %s/s, pessoas na garagem=%d)" % [NumberFormat.fmt(gs.producao_total()), gs.pessoas_desenhadas("neighbor_kid")])


func melhor_tatica() -> String:
	var melhor := ""
	var mp := -1.0
	for t in gs.lutas.taticas:
		var r: Dictionary = gs.risco_tatica(t.id)
		if float(r.chance) > mp:
			mp = float(r.chance)
			melhor = t.id
	return melhor


var perigo_t := 0.0
var mudou_marco := false


func clicar_mudar() -> void:
	for b in cena_painel_atributos().find_children("*", "Button", true, false):
		if not b.disabled and b.visible:
			clicar_botao(b)
			return


func cena_painel_atributos() -> Node:
	return cena.get_node("PainelAtributos")


func decidir_luta() -> void:
	var est: String = gs.estado_escada()
	if est == "move":
		if gs.estado_mudanca() == "ready":
			marco("MUDAR (dinheiro %d)" % gs.dinheiro)
			clicar_mudar()
			await esperar(0.8)
		return
	if est == "end" and gs.pode_aposentar():
		marco("escada da academia completa: aposentar")
		await aposentar_clicando()
		return
	if gs.em_academia() and gs.pode_aposentar() and not gs.proximo_adversario().is_empty():
		var mr: Dictionary = gs.risco_tatica(melhor_tatica())
		if str(mr.label) == "danger":
			perigo_t += 8.0
		else:
			perigo_t = 0.0
		if false and perigo_t >= 480.0:
			marco("academia: 8 min no vermelho, aposentar (legado %s)" % gs.previa_aposentar().total)
			perigo_t = 0.0
			await aposentar_clicando()
			return
	await decidir_luta_antiga()


var passivo := false


func decidir_luta_antiga() -> void:
	if passivo:
		return
	if not gs.pode_lutar():
		return
	var opp: Dictionary = gs.proximo_adversario()
	if opp.is_empty():
		# cinturao: aposenta
		if gs.pode_aposentar():
			marco("escada completa: aposentar")
			await aposentar_clicando()
		return
	var t := melhor_tatica()
	var r: Dictionary = gs.risco_tatica(t)
	var rot := str(r.label)
	var quer := false
	if gs.algoz() != "":
		quer = (rot == "easy")  # algoz e quem vem antes: so no verde (dica da tela de fim)
	else:
		quer = (rot == "easy" or rot == "even")
	if not quer:
		return
	gs.definir_tatica(t)
	await abrir_previa_e_lutar(opp, rot)


func abrir_previa_e_lutar(opp: Dictionary, rot: String) -> void:
	var b: Button = barra._lutar
	clicar_botao(b)
	var t0 := Time.get_ticks_msec()
	while fluxo.janela == null and Time.get_ticks_msec() - t0 < 4000:
		await process_frame
	if fluxo.janela == null:
		marco("ERRO: previa nao abriu ao clicar LUTAR!")
		return
	await esperar(1.2)
	marco("previa de %s: risco=%s revenge=%s wait_green=%s" % [opp.id, rot, gs.previa().revenge, gs.previa().wait_green])
	shot_uma_vez("previa_%s_c%d" % [opp.id, carreira_atual])
	var lutar := achar_botao(fluxo.janela, "LUTAR!")
	if lutar == null:
		marco("ERRO: botao LUTAR! da previa nao achado")
		return
	n_lutar_click += 1
	clicar_botao(lutar)
	await frames(5)


func tratar_janela(jan) -> void:
	await esperar(1.0 / maxf(escala, 1.0) + 0.6)
	if jan != fluxo.janela:
		return
	if nome_janela(jan) == "JanelaArte":
		shot_uma_vez("arte_c%d" % carreira_atual)
		marco("JanelaArte aberta (primeira=%s)" % gs.escolha_arte_primeira())
		var alvo := 0 if (carreira_atual % 2) == 1 else 1
		var bs: Array = []
		for b in jan.find_children("*", "Button", true, false):
			if b.visible and b.size.x > 40 and b.size.y < 30:
				bs.append(b)
		clicar_botao(bs[alvo] if bs.size() > alvo else bs[0])
		await frames(5)
		marco("arte escolhida: %s" % gs.arte_id)
	elif nome_janela(jan) == "JanelaVitoria":
		shot_uma_vez("vitoria_c%d_i%d" % [carreira_atual, gs.indice_escada])
		var res: Dictionary = {}
		marco("VITORIA (escada=%d, money=%d, fama=%d, legado em jogo=%d)" % [gs.indice_escada, gs.dinheiro, gs.fama, gs.legado_em_jogo()])
		var b := achar_botao(jan, "CONTINUAR")
		if b != null:
			clicar_botao(b)
		await frames(5)
	elif nome_janela(jan) == "JanelaFim":
		shot_uma_vez("fim_c%d" % carreira_atual)
		var f: Dictionary = gs.fim
		marco("FIM DE CARREIRA kind=%s legado ganho=%s total=%s algoz=%s tempo=%s" % [f.kind, f.legacy_gained, f.legacy_total, gs.algoz(), fmt(gs.tempo_jogo)])
		var textos: Dictionary = gs.textos_fim(f)
		marco("  textos fim: reason=%s | tip=%s | wait_green=%s" % [textos.reason, textos.tip, textos.get("wait_green", "")])
		# a dica do atributo: foco na carreira seguinte (o jogador le a tela)
		var arvore := achar_botao(jan, "ÁRVORE")
		if arvore != null and gs.legado_disponivel() > 0 and fim_visitado != carreira_atual:
			fim_visitado = carreira_atual
			clicar_botao(arvore)
			await esperar(1.0)
		else:
			var nc := achar_botao(jan, "NOVA CAMPANHA")
			clicar_botao(nc)
			await frames(5)
	elif nome_janela(jan) == "JanelaMapa":
		await tratar_mapa(jan)
	elif nome_janela(jan) == "JanelaPrevia" and jan.dia_da_luta:
		await tratar_dia(jan)
	else:
		# previa ou confirmacao fora do fluxo: fecha
		var b := achar_botao(jan, "VOLTAR A TREINAR")
		if b != null:
			clicar_botao(b)
		await frames(5)


const ORDEM_DICA := ["body_jab", "career_purse", "body_muscle_memory", "career_scouting", "body_crew",
	"career_crowd", "body_heavy_hands", "career_purse_2", "body_crew_2", "career_good_loser"]


func comprar_nos_clicando(jan) -> void:
	var seguir := true
	var guarda := 0
	while seguir and guarda < 12:
		guarda += 1
		seguir = false
		for id in ORDEM_DICA:
			if gs.estado_no(id) == "buyable":
				var cel: Control = jan._celulas[id].cel
				clicar(cel.get_global_rect().get_center())
				await esperar(0.6)
				marco("comprou no '%s' (legado agora %d)" % [id, gs.legado_disponivel()])
				seguir = true
				break
	shot_uma_vez("arvore_depois_c%d" % carreira_atual)


func aposentar_clicando() -> void:
	clicar_botao(barra._aposentar)
	await esperar(0.8)
	if fluxo.janela != null:
		var b := achar_botao(fluxo.janela, "PASSAR")
		if b != null:
			clicar_botao(b)
	await frames(5)


func nome_nj(j) -> String:
	return nome_janela(j)


func esc() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.physical_keycode = KEY_ESCAPE
	ev.pressed = true
	Input.parse_input_event(ev)
	var ev2 := ev.duplicate() as InputEventKey
	ev2.pressed = false
	Input.parse_input_event(ev2)


func tratar_mapa(jan) -> void:
	var do_fim: bool = gs.tem_fim_pendente()
	if do_fim:
		n_mapa_fim += 1
	marco("MAPA aberto (%s) legado=%d compraveis=%d nos=%d ativos=%d" % ["do fim" if do_fim else "da sala", gs.legado_disponivel(), gs.nos_compraveis(), gs.nos_comprados().size(), gs.nos_ativos().size()])
	shot_uma_vez("mapa_%s_c%d" % ["fim" if do_fim else "sala", carreira_atual])
	var diag: Array = jan.diagnostico()
	if not diag.is_empty():
		bugs54.append("diagnostico do mapa c%d: %s" % [carreira_atual, str(diag).left(200)])
	var c0: float = gs.segundos_campanha
	var t0: float = gs.treino
	var cl0 := n_clicou
	clicar(PONTO)  # clique no centro da tela do mapa nao deve treinar
	await esperar(1.5)
	if absf(gs.segundos_campanha - c0) > 1e-9 or absf(gs.treino - t0) > 1e-9 or n_clicou != cl0:
		bugs54.append("com o mapa aberto relogio/treino/clique andaram (c%d): clock %.3f treino %.3f cliques %d" % [carreira_atual, gs.segundos_campanha - c0, gs.treino - t0, n_clicou - cl0])
	var por_clique0: float = gs.por_clique()
	var prod0: float = gs.producao_total()
	var compras := 0
	while compras < 8:
		var lista: Array = gs.arvore_mapa().filter(func(x): return x.can_buy)
		if lista.is_empty():
			break
		lista.sort_custom(func(a, b): return a.cost < b.cost)
		var id: String = lista[0].id
		jan.ir_para(id)
		await frames(4)
		var pos: Vector2 = jan.centro_na_tela(id)
		if pos.x < 0:
			bugs54.append("no %s a vista mas fora da janela depois de ir_para" % id)
			break
		mover(pos)
		await esperar(0.4)
		if jan.cartao_aberto() != id:
			bugs54.append("cartao nao abriu ao passar o mouse em %s (abriu '%s')" % [id, jan.cartao_aberto()])
		var leg0: int = gs.legado_disponivel()
		clicar(pos)
		await esperar(0.7)
		if not gs.tem_no(id) or gs.legado_disponivel() != leg0 - int(lista[0].cost):
			bugs54.append("clique no no %s nao comprou direito (legado %d -> %d)" % [id, leg0, gs.legado_disponivel()])
			break
		compras += 1
		n_compras_mapa += 1
		var item: Dictionary = gs.arvore_mapa().filter(func(x): return x.id == id)[0]
		# P1c: na tela de fim o nó vale no próximo discípulo; na sala (campanha viva) vale na hora
		if do_fim and (not item.next_campaign or id in gs.nos_ativos()):
			bugs54.append("no %s comprado no fim ja esta ativo / sem 'vale no proximo'" % id)
		if not do_fim and (item.next_campaign or not (id in gs.nos_ativos())):
			bugs54.append("no %s comprado na sala nao ficou ativo na hora" % id)
		marco("  comprou %s por %d (legado %d)" % [id, lista[0].cost, gs.legado_disponivel()])
	if do_fim and (absf(gs.por_clique() - por_clique0) > 1e-9 or absf(gs.producao_total() - prod0) > 1e-9):
		bugs54.append("compra mudou por_clique/producao na campanha atual (c%d)" % carreira_atual)
	shot_uma_vez("mapa_depois_%s_c%d" % ["fim" if do_fim else "sala", carreira_atual])
	esc()
	await esperar(0.8)
	var j2 = fluxo.janela
	if do_fim:
		if nome_nj(j2) != "JanelaFim":
			bugs54.append("Esc no mapa do fim nao voltou para a tela de fim (c%d, janela=%s)" % [carreira_atual, nome_nj(j2) if j2 != null else "nenhuma"])
		else:
			marco("  Esc voltou para a tela de fim (Legado total exibido na tela: %s, gs=%d)" % [str(gs.fim.get("legacy_total", "?")), gs.legado_disponivel()])
	else:
		if j2 != null:
			bugs54.append("Esc no mapa da sala nao fechou (c%d, janela=%s)" % [carreira_atual, nome_nj(j2)])
	await frames(3)


func nome_janela(j) -> String:
	var s = j.get_script()
	return str(s.get_global_name()) if s != null else ""


var dia_n := 0


func tratar_dia(jan) -> void:
	dia_n += 1
	var modo: int = (dia_n - 1) % 4
	shot_uma_vez("dia_%d" % dia_n)
	var tem_voltar: bool = achar_botao(jan, "VOLTAR A TREINAR") != null
	marco("PREVIA DO DIA #%d (modo %d) escada=%d risco=%s sala_ativa=%s tem_voltar_a_treinar=%s clock=%.1f" % [dia_n, modo, gs.indice_escada, str(gs.previa().get("label", "?")), gs.sala_ativa(), tem_voltar, gs.segundos_campanha])
	if tem_voltar:
		marco("BUG: previa do dia tem VOLTAR A TREINAR")
	var lutar_btn := achar_botao(jan, "LUTAR!")
	var passar_btn := achar_botao(jan, "PASSAR O POSTO")
	if lutar_btn == null or passar_btn == null:
		marco("BUG: previa do dia sem os 2 botoes (lutar=%s passar=%s)" % [lutar_btn != null, passar_btn != null])
		return
	if modo == 3:
		var c0: float = gs.segundos_campanha
		var t0: float = gs.treino
		await esperar(10.0)
		marco("10 s reais parado no dia (x%s): relogio +%.3f treino +%.3f luta_vazia=%s janela_ainda=%s" % [escala, gs.segundos_campanha - c0, gs.treino - t0, gs.luta.is_empty(), fluxo.janela == jan])
		escolhas_dia.append("#%d: esperou 10 s reais parado, relogio +%.3f, treino +%.3f" % [dia_n, gs.segundos_campanha - c0, gs.treino - t0])
	if modo == 0 or modo == 1:
		clicar_botao(passar_btn)
		await esperar(0.8)
		var conf = fluxo.janela
		if nome_janela(conf) != "JanelaAposentar":
			marco("BUG: PASSAR O POSTO nao abriu a confirmacao")
			return
		shot_uma_vez("dia_confirma_%d" % dia_n)
		if modo == 1:
			var leg0: int = int(gs.permanente.legacy_total)
			var previsto: int = int(gs.previa_aposentar().total)
			var yes := achar_botao(conf, "PASSAR")
			clicar_botao(yes)
			await esperar(0.8)
			var ganho: int = int(gs.permanente.legacy_total) - leg0
			marco("PASSOU O POSTO no dia: legado previsto=%d ganho=%d fim=%s" % [previsto, ganho, str(gs.fim.get("kind", "-"))])
			escolhas_dia.append("#%d: PASSAR O POSTO + confirmar (legado %d de %d previsto)" % [dia_n, ganho, previsto])
			return
		var no := achar_botao(conf, "VOLTAR")
		clicar_botao(no)
		await esperar(0.9)
		var j2 = fluxo.janela
		var voltou: bool = nome_janela(j2) == "JanelaPrevia" and j2.dia_da_luta
		marco("VOLTAR da confirmacao no dia -> previa do dia = %s" % voltou)
		escolhas_dia.append("#%d: PASSAR -> VOLTAR devolveu a previa do dia: %s" % [dia_n, voltou])
		if not voltou:
			return
		lutar_btn = achar_botao(j2, "LUTAR!")
	escolhas_dia.append("#%d: LUTAR (modo %d)" % [dia_n, modo])
	n_lutar_click += 1
	clicar_botao(lutar_btn)
	await frames(5)
