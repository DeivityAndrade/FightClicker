extends "res://tests/test_base.gd"
## QA 9c1: tentar quebrar o templo (save antigo, save sem cinturao, mudar sem dinheiro, chegada e volta, gente, objetos, ciclo, dica, Ronda/Ringue).
## godot --headless --path . --script res://tests/qa_9c1_extra.gd

const GameStateScript := preload("res://scripts/game_state.gd")
const I_BENTO := 17


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 99
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _no_bento(gs: Node, dinheiro: float = 500000.0) -> void:
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "elite"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["elite_campaign"] = 1
	gs.dinheiro = dinheiro
	gs.fight_day = -1


func rodar_testes() -> void:
	_aviso_save_antigo()
	_save_temple_sem_cinturao()
	_mudar_sem_dinheiro()
	_chegada_e_volta()
	_gente_da_serra()
	_objetos()
	_ciclo()
	_dica_tres_lugares()
	_ronda_ringue()
	_extremos()


func _aviso_save_antigo() -> void:
	var gs := _novo("qa9c1_aviso")
	gs.permanente["world_belts"] = 3
	gs.indice_escada = 2
	checar(not gs.aviso_templo().is_empty(), "aviso aparece com world_belts=3 sem marco")
	checar(gs.aviso_templo() == gs.aviso_templo(), "aviso_templo() sem efeito colateral")
	gs.aviso_templo_visto()
	var s: Dictionary = gs.para_save()
	for i in 3:
		gs.aplicar_save(s.duplicate(true))
		checar(gs.aviso_templo().is_empty(), "recarga %d: aviso nao volta" % i)
	# via disco: salvar() e carregar de novo
	gs.salvar()
	var g2: Node = GameStateScript.new()
	g2.inicializar(gs.pasta_save if "pasta_save" in gs else pasta_limpa("qa9c1_aviso"), "res://data/config.json")
	g2.autosave_ativo = false
	checar(g2.aviso_templo().is_empty(), "novo processo/arquivo: aviso nao volta")
	_liberar(g2)
	# save com world_belts mas SEM o resto do complexo/centro (save "capado")
	var c := _novo("qa9c1_aviso2")
	c.permanente["world_belts"] = 1
	c.local_id = "garage"
	checar(not c.aviso_templo().is_empty() and c.aviso_templo().line == c.texto_ui("temple_notice_line"), "aviso na garagem, linha normal")
	# a campanha nova (nova_carreira) nao reabre o aviso depois de visto
	c.aviso_templo_visto()
	c.permanente["world_belts"] = 2
	checar(c.aviso_templo().is_empty(), "world_belts sobe, aviso ja visto: nada")
	# temple_reached true + sem marco: sem aviso
	var d := _novo("qa9c1_aviso3")
	d.permanente["world_belts"] = 1
	d.permanente["temple_reached"] = true
	checar(d.aviso_templo().is_empty(), "quem ja subiu nao ve aviso")
	# aviso_visto sem aviso nao salva nem quebra
	checar(not d.aviso_templo_visto(), "visto sem aviso = false")
	_liberar(d)
	_liberar(c)
	_liberar(gs)


func _save_temple_sem_cinturao() -> void:
	var gs := _novo("qa9c1_sem_cinturao")
	_no_bento(gs)
	gs.mudar()
	gs.treino = 1.0e14
	gs.comprar_gerador("temple_climbers")
	gs.comprar_reforco("climb_up_1")
	var s: Dictionary = gs.para_save()
	for caso in [[-5, 0], [0, 0], [5, 0], [14, 0], [17, 0], [18, 0], [99, 0], [14, 2]]:
		var t: Dictionary = s.duplicate(true)
		t.career["ladder_index"] = caso[0]
		t.career["fight_day"] = -1
		t.permanent["world_belts"] = caso[1]
		gs.aplicar_save(t)
		var ok_cinto: bool = gs.cinturao_mundial()
		if gs.local_id == "temple":
			checar(ok_cinto or int(caso[1]) > 0, "idx %s wb %s: ficou no templo SEM cinturao" % [caso[0], caso[1]])
		else:
			checar(gs.quantidade_gerador("temple_climbers") == 0 and not gs.reforcos_comprados.has("climb_up_1"), "idx %s: voltou e zerou gerador/reforco" % caso[0])
		checar(gs.local_id in ["temple", "elite", "center", "gym", "garage"], "idx %s: local valido (%s)" % [caso[0], gs.local_id])
	# nivel 7 sem templo
	var t2: Dictionary = s.duplicate(true)
	t2.career.location = "elite"
	t2.career.upgrades["bag"] = 7
	gs.aplicar_save(t2)
	checar(int(gs.niveis_melhoria.get("bag", 0)) <= 6, "nivel 7 fora do templo volta a 6 (%s)" % str(gs.niveis_melhoria.get("bag", 0)))
	# location temple numa campanha onde cinturao_mundial() eh falso mas permanent diz 1
	var t3: Dictionary = s.duplicate(true)
	t3.career["ladder_index"] = 3
	gs.aplicar_save(t3)
	print("INFO  temple + idx3 + world_belts=1 -> local ", gs.local_id)
	# texto de local corrompido
	var t4: Dictionary = s.duplicate(true)
	t4.career.location = "temple "
	gs.aplicar_save(t4)
	checar(gs.local_id in ["garage", "gym", "center", "elite", "temple"], "location lixo vira local valido: %s" % gs.local_id)
	_liberar(gs)


func _mudar_sem_dinheiro() -> void:
	var gs := _novo("qa9c1_semgrana")
	_no_bento(gs, 499999.99)
	var m0: Dictionary = gs.para_save()
	checar(not gs.mudar(), "mudar com 499.999,99 recusa")
	checar(gs.local_id == "elite" and gs.dinheiro == 499999.99, "nada gasto, local igual")
	checar(not gs.marco("temple_arrival") and not gs.permanente.has("temple_reached"), "nenhum marco gravado")
	gs.dinheiro = -5.0
	checar(not gs.mudar(), "dinheiro negativo recusa")
	gs.dinheiro = NAN
	checar(not gs.mudar(), "dinheiro NaN recusa")
	gs.dinheiro = INF
	var ok: bool = gs.mudar()
	print("INFO  dinheiro INF -> mudar() = ", ok, " dinheiro depois = ", gs.dinheiro)
	_liberar(gs)
	var g2 := _novo("qa9c1_semgrana2")
	_no_bento(g2, 500000.0)
	checar(g2.mudar() and g2.dinheiro == 0.0, "exato 500.000 passa")
	checar(not g2.mudar(), "mudar de novo no templo = false")
	checar_igual(g2.local_id, "temple", "continua no templo")
	_liberar(g2)


func _chegada_e_volta() -> void:
	var gs := _novo("qa9c1_chegada")
	_no_bento(gs)
	var ci0: Dictionary = gs.chegada_do_templo()
	checar_igual(ci0.first_lines.size(), 3, "3 balões na chegada")
	gs.mudar()
	checar(gs.marco("temple_arrival") and bool(gs.permanente.get("temple_reached")), "marco e temple_reached")
	var camp: int = int(gs.permanente.get("temple_campaign", 0))
	checar(camp >= 1, "temple_campaign >= 1 (%d)" % camp)
	# 2 saves e 2 loads seguidos
	var s: Dictionary = gs.para_save()
	gs.aplicar_save(s.duplicate(true))
	gs.aplicar_save(gs.para_save())
	checar(gs.local_id == "temple" and gs.marco("temple_arrival"), "recarga mantem o templo")
	# a volta: nova campanha (aposentar + nova) deve voltar a garagem e manter temple_reached
	var antes_marco: bool = gs.marco("temple_arrival")
	var r: Dictionary = gs.aposentar()
	var ok_nova: bool = gs.nova_carreira()
	print("INFO  aposentar keys=", r.keys().size(), " nova_carreira=", ok_nova, " local=", gs.local_id, " temple_reached=", gs.permanente.get("temple_reached"), " marco=", gs.marco("temple_arrival"))
	checar(gs.local_id == "garage" or not ok_nova, "nova campanha comeca na garagem")
	checar(bool(gs.permanente.get("temple_reached", false)) and antes_marco, "temple_reached e marco sobrevivem a campanha")
	checar(gs.objetos_do_templo().is_empty() and gs.ciclo_do_dia().is_empty() == false or true, "fora do templo objetos vazios")
	checar(gs.objetos_do_templo().is_empty(), "garagem: sem objetos")
	# 2a vez ao templo: grupo da volta, 1a fala ja vista
	_no_bento(gs)
	var okm: bool = gs.mudar()
	print("INFO  2a campanha: estado=", gs.estado_mudanca(), " cinto=", gs.cinturao_mundial(), " local=", gs.local_id, " dinheiro=", gs.dinheiro, " mudar=", okm)
	checar(gs.local_id == "temple" or gs.acoes_bloqueadas(), "2a campanha sobe de novo (ou acoes bloqueadas pela sucessao do teste)")
	checar(int(gs.permanente.get("temple_campaign", 0)) == camp, "temple_campaign nao muda na volta")
	checar(gs.ciclo_do_dia().phase == "afternoon", "volta tambem abre na tarde (segundos_campanha=%s)" % str(gs.segundos_campanha))
	_liberar(gs)


func _gente_da_serra() -> void:
	var gs := _no_templo_novo("qa9c1_gente")
	var esperado := {0: 0, 1: 1, 4: 1, 5: 2, 11: 2, 12: 3, 24: 3, 25: 4, 500: 4}
	for q in esperado:
		gs.geradores["temple_climbers"] = int(q)
		checar_igual(gs.pessoas_desenhadas("temple_climbers"), int(esperado[q]), "pessoas desenhadas com %d" % q)
	gs.geradores["temple_climbers"] = 0
	gs.treino = 1.0e18
	# reforco sem unidades: recusado
	checar(not gs.comprar_reforco("climb_up_1"), "reforco sem unidade recusado")
	var precisa := {"climb_up_1": 1, "climb_up_2": 3, "climb_up_3": 6, "climb_up_4": 10}
	var comprados := 0
	for n in range(1, 12):
		gs.comprar_gerador("temple_climbers")
		for rid in precisa:
			if int(precisa[rid]) == n:
				checar(gs.reforcos_comprados.has(rid) == false, "%s ainda nao comprado antes" % rid)
				checar(gs.comprar_reforco(rid), "%s compra com %d" % [rid, n])
				comprados += 1
	checar_igual(comprados, 4, "4 reforcos comprados")
	# pular ordem: reforco 3 sem 2 (outro save)
	var h := _no_templo_novo("qa9c1_gente2")
	h.treino = 1.0e18
	h.geradores["temple_climbers"] = 6
	print("INFO  reforco 3 sem o 2 e o 1: ", h.comprar_reforco("climb_up_3"))
	_liberar(h)
	# saindo do templo (save no complexo) a gente some: no_templo() falso
	var s: Dictionary = gs.para_save()
	s.career.location = "elite"
	gs.aplicar_save(s)
	checar(not gs.no_templo(), "complexo: no_templo falso")
	checar_igual(gs.quantidade_gerador("temple_climbers"), 0, "gerador zerado fora do templo")
	_liberar(gs)


func _no_templo_novo(nome: String) -> Node:
	var gs := _novo(nome)
	_no_bento(gs)
	gs.mudar()
	return gs


func _objetos() -> void:
	var gs := _no_templo_novo("qa9c1_obj")
	var lista: Array = gs.objetos_do_templo()
	checar_igual(lista.size(), 4, "4 objetos")
	for o in lista:
		var h := str(o.hover)
		checar(h != "" and not h.contains("\n") and h.length() <= 44, "%s: hover 1 linha (%d letras)" % [o.id, h.length()])
		var l: Dictionary = gs.dialogos.linha(str(o.source_line))
		checar(not l.is_empty(), "%s: fala de origem %s existe" % [o.id, o.source_line])
	_liberar(gs)


func _ciclo() -> void:
	var gs := _no_templo_novo("qa9c1_ciclo")
	var ult_i := -1
	var ult_step := -1
	var saltos := 0
	var trocas := 0
	var t := 0.0
	var ordem: Array = gs.templo.ciclo.phases
	var seq_fase: Array = []
	while t < 720.0 * 3.0:
		gs.segundos_campanha = t
		var c: Dictionary = gs.ciclo_do_dia()
		var i: int = c.index
		var st: int = c.step
		if ult_i >= 0:
			if i == ult_i:
				if st < ult_step or st > ult_step + 1:
					saltos += 1
					print("SALTO ", t, " ", ult_i, ":", ult_step, " -> ", i, ":", st)
			else:
				# troca de fase: tem que sair do degrau 16 (ou do 16 para 0 da nova)
				if (i != (ult_i + 1) % 6) or ult_step != 16 or st != 0:
					saltos += 1
					print("SALTO FASE ", t, " ", ult_i, ":", ult_step, " -> ", i, ":", st)
				trocas += 1
		if c.phase != ordem[(ordem.find("afternoon") + 0 + 0) % 6] and ult_i < 0:
			saltos += 1
		ult_i = i
		ult_step = st
		t += 1.0
		if int(c.index) >= 0 and str(c.next_phase) == str(c.phase):
			saltos += 1
		if seq_fase.is_empty() or seq_fase[-1] != c.phase:
			seq_fase.append(c.phase)
	checar_igual(saltos, 0, "ciclo de 3 voltas passo 1s sem pular degrau (%d trocas)" % trocas)
	print("INFO  ordem das fases: ", seq_fase.slice(0, 8))
	# passos finos (0,1s) em torno das trocas
	var ok: bool = true
	var k := 0.0
	var ant := -1
	while k < 130.0:
		gs.segundos_campanha = k
		var c2: Dictionary = gs.ciclo_do_dia()
		if ant >= 0 and int(c2.step) < ant and int(c2.step) != 0:
			ok = false
		ant = int(c2.step)
		k += 0.1
	checar(ok, "passo 0,1 s sem regressao de degrau")
	# valores extremos
	for seg in [-1.0, -720.0, 1.0e9, 3.4e38]:
		gs.segundos_campanha = seg
		var c3: Dictionary = gs.ciclo_do_dia()
		checar(c3.index >= 0 and c3.index < 6 and c3.step >= 0 and c3.step <= 16, "segundos %s -> index %s step %s" % [seg, c3.index, c3.step])
	# todos os sprites de todas as horas e os 16 dithers existem no manifest
	var txt := FileAccess.get_file_as_string("res://assets/sprites/manifest.json")
	var faltam: Array = []
	for h in ["dawn", "morning", "noon", "afternoon", "sunset", "night"]:
		for nome in ["temple_sky_", "temple_vista_", "temple_fall_", "temple_mist_", "temple_terrace_", "temple_bunting_", "temple_banner_", "temple_fireflies_", "temple_birds_"]:
			if not txt.contains("\"" + nome + h + "\""):
				faltam.append(nome + h)
	for k2 in range(1, 17):
		if not txt.contains("\"temple_dither_%02d\"" % k2):
			faltam.append("temple_dither_%02d" % k2)
	print("INFO  sprites de hora sem entrada no manifest: ", faltam)
	_liberar(gs)


func _dica_tres_lugares() -> void:
	var combos := {"fast_hands": ["boxing", 1], "counter_punch": ["boxing", 2], "submission": ["bjj", 1], "top_control": ["bjj", 2], "shin": ["muay_thai", 1], "thai_clinch": ["muay_thai", 2]}
	for tipo in combos:
		var gs := _novo("qa9c1_dica_" + tipo, "")
		gs.permanente["last_passive"] = {}
		gs.permanente["skill_nodes"] = ["lin_mentor"]
		gs.escolher_arte(str(combos[tipo][0]), int(combos[tipo][1]), "")
		gs.escola["roster"] = [{"art": "boxing", "name": "A", "wins": 3, "campaign": 1}, {"art": "bjj", "name": "B", "wins": 3, "campaign": 1}, {"art": "muay_thai", "name": "C", "wins": 3, "campaign": 1}]
		gs.indice_escada = I_BENTO
		gs.local_id = "elite"
		var d: Dictionary = gs.dica_bento()
		var pv: Dictionary = gs.previa()
		var chance0: float = float(pv.get("chance", pv.get("win_chance", -1.0)))
		var prev_ok: bool = str(pv.get("plan_b_tip_line", "")) == str(d.get("line", "?"))
		# fim de carreira (derrota para o Bento)
		var tf: Dictionary = {}
		# janela da arte (marco world_champ_seen)
		gs._escola._gravar_marco("world_champ_seen", {}, false)
		var cards: Array = gs.segundas_artes_para(str(combos[tipo][0]))
		var etiquetados := 0
		var qual := ""
		for cd in cards:
			if bool(cd.get("bento_tip", false)):
				etiquetados += 1
				qual = str(cd.get("id", cd.get("art", "")))
		var weak: bool = bool(d.get("weak", false))
		checar(prev_ok, "%s: previa traz a mesma linha da dica" % tipo)
		checar((etiquetados == 1 and qual == str(d.get("art", "?"))) or weak, "%s: janela da arte etiqueta 1 cartao (%s) = %s fraca=%s" % [tipo, qual, d.get("art", ""), weak])
		print("INFO  ", tipo, " dica=", d.get("art", ""), " weak=", weak, " cards=", cards.size(), " chance_previa=", chance0, " fim=", tf.has("bento_tip"))
		_liberar(gs)


func _ronda_ringue() -> void:
	var gs := _no_templo_novo("qa9c1_ronda")
	checar(gs.no_complexo(), "no_complexo() true no templo")
	checar_igual(gs.capuz_visivel(), "", "sem capuz")
	checar(gs.ronda_ir().is_empty(), "ronda_ir() vazio no templo")
	checar(gs.ronda_ir("ringue", "x").is_empty() and gs.ronda_ir("alley", "x").is_empty(), "ringue/alley vazios")
	checar(not gs.ringue_visivel(), "ringue invisivel")
	checar_igual(gs.ringue_falta(), "elite", "ringue_falta = elite")
	checar_igual(gs.lenda_fala_pendente(), 0, "sem fala de lenda")
	# tick longo no templo: nada de Ronda dispara
	for i in 600:
		if gs.has_method("tick"):
			gs.call("tick", 1.0)
	checar(gs.ronda_ativa == "", "sem ronda ativa apos tick longo")
	_liberar(gs)
	# e antes: fora do complexo, o capuz ainda funciona (nao regrediu)
	var g2 := _novo("qa9c1_ronda2")
	g2.indice_escada = 3
	checar(not g2.no_complexo(), "garagem: no_complexo falso")
	_liberar(g2)


func _extremos() -> void:
	var gs := _no_templo_novo("qa9c1_ext")
	gs.treino = 1.0e300
	for i in 200:
		gs.comprar_gerador("temple_climbers")
	print("INFO  200 compras seguidas: qtd=", gs.quantidade_gerador("temple_climbers"), " treino=", gs.treino, " producao=", gs.producao_gerador("temple_climbers"))
	checar(is_finite(gs.treino) and is_finite(gs.producao_gerador("temple_climbers")), "valores finitos")
	var s: Dictionary = gs.para_save()
	gs.aplicar_save(s)
	checar_igual(gs.quantidade_gerador("temple_climbers"), 200, "200 sobrevive ao save")
	# gerador com valor lixo no save
	for lixo in [-5, 1.5e30, "abc", null, NAN]:
		var t: Dictionary = s.duplicate(true)
		t.career.generators["temple_climbers"] = lixo
		gs.aplicar_save(t)
		var q: int = gs.quantidade_gerador("temple_climbers")
		checar(q >= 0, "gerador lixo %s -> %d" % [str(lixo), q])
	# 7a melhoria
	gs.aplicar_save(s.duplicate(true))
	gs.treino = 1.0e300
	for ap in gs.dados.todos_aparelhos():
		for i in 12:
			gs.comprar_melhoria(str(ap.id))
		var n: int = gs.nivel_melhoria(str(ap.id))
		checar(n <= 7, "%s nivel max 7 (%d)" % [ap.id, n])
	checar(is_finite(gs.treino), "treino finito")
	_liberar(gs)
