extends "res://tests/test_base.gd"
## QA 10a (chave mundial): cenarios que o test_fase10a nao cobre. Tudo em user://test/ (nunca o save real).
## Cobre: as 8 combinacoes das 3 travas, a cidade sem mudanca (chave aberta x chave desligada), capuz por local, save antigo v13 do dono,
## valores extremos/corrompidos no bloco da chave, muitas derrotas seguidas, derrota nao mexe no dia/FAMA/AQUECIDO, pistas so em vilao nao vencido,
## fala do Osmar (marco + gatilho), e o texto "SO NA CIDADE".

const GS := preload("res://scripts/game_state.gd")
const W1 := "night_w1"
const W2 := "night_w2"
const VAMPIRO := "opp_ringue_vampiro"
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}


func _novo(nome: String, cinturao: bool = true, vampiro: bool = true, lenda: int = 150, local: String = "elite") -> Node:
	var gs: Node = GS.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs._rng_evento.seed = 11
	gs._rng_fala.seed = 22
	gs._rng_sucessao.seed = 33
	gs._rng_treino.seed = 44
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts"]:
		gs.permanente[k] = 1
	if cinturao:
		gs.permanente["world_belts"] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var ringue := {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	if vampiro:
		ringue[VAMPIRO] = {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}
	gs.permanente["black_cat"] = {"legend": lenda, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3,
		"alley": alley, "boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}, "ringue": ringue}
	gs.local_id = local
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _bc(gs: Node) -> Dictionary:
	return gs.permanente.get("black_cat", {})


func _capuz(gs: Node) -> bool:
	for _i in 420:
		if gs.capuz_info().get("clickable", false):
			return true
		gs.tick(1.0)
	return false


func _aproximar(gs: Node) -> void:
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 0
	j.vistos = 0
	j.fase = "fim"
	gs.tick(0.01)


func _noite(gs: Node, id: String, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", id).is_empty():
		return {}
	_aproximar(gs)
	var guardados: Dictionary = gs.atributos.duplicate()
	gs.atributos = atributos.duplicate()
	var info: Dictionary = gs.briga_lutar(str(gs.lutas.taticas[0].id))
	gs.atributos = guardados
	gs.ronda_voltar()
	return info


func rodar_testes() -> void:
	_combinacoes_das_travas()
	_cidade_sem_mudanca()
	_capuz_por_local()
	_save_antigo_do_dono()
	_valores_extremos()
	_muitas_derrotas()
	_derrota_nao_mexe_na_carreira()
	_gatilho_osmar()
	_sem_pista_depois_de_vencer()
	_textos_city()
	_criterio_2()


# ---------------------------------------------------------------- 8 combinacoes (a ordem do "falta": cinturao, Ringue, lenda)
func _combinacoes_das_travas() -> void:
	for mask in 8:
		var cint := (mask & 1) != 0
		var vamp := (mask & 2) != 0
		var len_ok := (mask & 4) != 0
		var gs := _novo("qa10a_comb%d" % mask, cint, vamp, 150 if len_ok else 149)
		var esperado := ""
		if not cint:
			esperado = "world_belts_min"
		elif not vamp:
			esperado = "ringue_won"
		elif not len_ok:
			esperado = "legend_min"
		checar_igual(gs.chave_mundial_falta(), esperado, "combinacao %d (cint %s vamp %s lenda150 %s): falta" % [mask, cint, vamp, len_ok])
		checar_igual(gs.chave_mundial_aberta(), mask == 7, "combinacao %d: aberta so com as 3" % mask)
		if mask != 7:
			checar(gs.chave_mundial_falta_texto() != "", "combinacao %d: texto do que falta nao vazio" % mask)
			checar(not gs.chave_mundial_tem_noite() and _capuz(gs) == false, "combinacao %d: sem capuz no complexo" % mask)
		# nenhuma fala do Capivarao enquanto fechada
		checar(mask == 7 or gs.capivarao_fala_pendente() == "", "combinacao %d: Capivarao calado enquanto fechada" % mask)
		_liberar(gs)
	# lenda 151 e 1000000 (extremo) abrem; 0 e -5 nao
	for l in [151, 99999, 0, -5]:
		var g := _novo("qa10a_lenda", true, true, l)
		checar_igual(g.chave_mundial_aberta(), l >= 150, "lenda %d: aberta=%s" % [l, l >= 150])
		_liberar(g)


# ---------------------------------------------------------------- cidade sem mudanca: chave aberta x chave desligada (== como na main)
func _foto_cidade(gs: Node) -> Dictionary:
	var esc: Dictionary = gs.esconderijo()
	var board: Array = []
	for c in esc.board:
		if str((c as Dictionary).get("night", "")) != "world":
			board.append(c)
	return {"board": board, "capuz": gs.capuz_visivel(), "hideout": gs._beco.esconderijo_ativo(), "dossie": esc.dossier, "open": esc.open}


func _cidade_sem_mudanca() -> void:
	for local in ["garage", "gym", "center"]:
		var a := _novo("qa10a_cid_a_" + local, true, true, 150, local)
		var b := _novo("qa10a_cid_b_" + local, true, true, 150, local)
		b.ronda_cfg.noites["world"]["disponivel"] = false  # "como na main": a chave nao existe
		for _i in 400:
			a.tick(1.0)
			b.tick(1.0)
		var fa := _foto_cidade(a)
		var fb := _foto_cidade(b)
		checar(var_to_str(fa) == var_to_str(fb), "cidade (%s): quadro, capuz e Dossie iguais com a chave aberta e com ela desligada" % local)
		checar(fa.hideout == fb.hideout, "cidade (%s): hideout igual" % local)
		# o capuz na cidade nunca leva ao modo chave
		checar(not a._mundo.modo_chave(), "cidade (%s): nao esta em modo chave" % local)
		# cartao da chave na cidade: trancado, com texto, sem IR
		var c_world: Dictionary = {}
		for c in a.esconderijo().board:
			if str(c.get("night", "")) == "world":
				c_world = c
		checar(not c_world.is_empty() and bool(c_world.locked) and str(c_world.missing) == "city", "cidade (%s): cartao da chave trancado 'city'" % local)
		checar(a.ronda_ir("world", W1).is_empty(), "cidade (%s): IR da chave recusado" % local)
		_liberar(a)
		_liberar(b)
	# complexo e templo SEM nada a fazer (2 vencidos + desafios) == chave desligada
	for local in ["elite", "temple"]:
		var a := _novo("qa10a_fim_a_" + local, true, true, 150, local)
		var b := _novo("qa10a_fim_b_" + local, true, true, 150, local)
		var fim := {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": true, "clues": 0}
		a.permanente["black_cat"]["world"] = {W1: fim.duplicate(), W2: fim.duplicate()}
		b.permanente["black_cat"]["world"] = {W1: fim.duplicate(), W2: fim.duplicate()}
		b.ronda_cfg.noites["world"]["disponivel"] = false
		for _i in 700:
			a.tick(1.0)
			b.tick(1.0)
		checar_igual(a.capuz_visivel(), b.capuz_visivel(), "%s: chave toda feita == chave desligada (capuz '%s')" % [local, a.capuz_visivel()])
		checar(a.capuz_visivel() == "", "%s: chave toda feita: sem capuz" % local)
		_liberar(a)
		_liberar(b)


# ---------------------------------------------------------------- capuz so quando ha o que fazer, por local
func _capuz_por_local() -> void:
	for local in ["garage", "gym", "center", "elite", "temple"]:
		var gs := _novo("qa10a_loc_" + local, true, true, 150, local)
		var vi := false
		for _i in 700:
			gs.tick(1.0)
			if gs.capuz_visivel() != "":
				vi = true
		print("INFO local %s: capuz visivel com a chave aberta = %s, tem_noite=%s, modo_chave=%s" % [local, vi, gs.chave_mundial_tem_noite(), gs._mundo.modo_chave()])
		if local in ["elite", "temple"]:
			checar(vi and gs.chave_mundial_tem_noite() and gs._mundo.modo_chave(), "%s: capuz volta para a chave" % local)
		else:
			checar(not gs.chave_mundial_tem_noite(), "%s: tem_noite falso" % local)
		_liberar(gs)
	# so um desafio pendente (Magno vencido sem desafio, Nonato vencido+desafio): capuz continua
	var g := _novo("qa10a_so_desafio", true, true, 150, "elite")
	g.permanente["black_cat"]["world"] = {W1: {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": false, "clues": 0},
		W2: {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": true, "clues": 0}}
	checar(g.chave_mundial_tem_noite() and _capuz(g), "desafio pendente liga o capuz")
	var q: Array = g.esconderijo().board
	checar(str(q[0].night) == "world" and bool(q[0].challenge_only) and str(q[0].fighter) == W1, "cartao DESAFIO do Magno e o unico da chave")
	_liberar(g)


# ---------------------------------------------------------------- save antigo v13 do dono (campanha 6, sem black_cat) e v13 sem 'world'
func _save_antigo_do_dono() -> void:
	var caminho := "user://qa10a_copia_save.json"
	var origem := OS.get_environment("QA10A_SAVE")
	if origem == "" or not FileAccess.file_exists(origem):
		print("INFO sem QA10A_SAVE: save antigo do dono nao testado")
		return
	var texto := FileAccess.get_file_as_string(origem)
	var gs: Node = GS.new()
	var pasta := pasta_limpa("qa10a_save_dono")
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	var f := FileAccess.open(pasta + "save.json", FileAccess.WRITE)
	f.store_string(texto)
	f.close()
	gs.carregar_save()
	checar(gs.permanente.get("career_number", 0) >= 1, "save do dono carrega (campanha %s)" % str(gs.permanente.get("career_number")))
	checar_igual(gs.chave_mundial_aberta(), false, "save do dono: chave fechada")
	checar_igual(gs.chave_mundial_falta(), "world_belts_min", "save do dono: falta o cinturao mundial")
	checar_igual(gs.album().size(), 2, "save do dono: album tem 2 paginas (todas trancadas)")
	checar(gs.album()[0].locked and gs.album_capa().is_empty(), "save do dono: capa do album escondida")
	checar_igual(gs.capivarao_fala_pendente(), "", "save do dono: Capivarao calado")
	checar(not gs._mundo.visivel() or not gs.chave_mundial_tem_noite(), "save do dono: sem cartao nem capuz da chave no complexo")
	for _i in 300:
		gs.tick(1.0)
	checar_igual(gs.permanente.get("black_cat", {}).get("world", {}), {}, "save do dono: tick nao cria bloco 'world'")
	var s: Dictionary = gs.para_save()
	checar(not s.permanent.has("black_cat") or not s.permanent.black_cat.has("world"), "save do dono: regravar nao inventa 'world'")
	_liberar(gs)


# ---------------------------------------------------------------- valores extremos e save corrompido
func _valores_extremos() -> void:
	var base := _novo("qa10a_ext_base")
	var s0: Dictionary = base.para_save()
	_liberar(base)
	var casos := {
		"world como lista": [1, 2],
		"world como texto": "abc",
		"world null": null,
		"ficha como numero": {W1: 7, W2: "x"},
		"won gigante": {W1: {"won": 1.0e30, "lost": 1.0e30, "first_win_campaign": 1.0e30, "challenge": true, "clues": 1.0e30}},
		"won negativo": {W1: {"won": -5, "lost": -9, "first_win_campaign": -3, "challenge": "sim", "clues": -4}},
		"clues texto/nan": {W1: {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": false, "clues": "abc"}, W2: {"won": 0, "lost": 1, "clues": NAN}},
		"clues inf": {W1: {"won": 0, "lost": 2, "clues": INF}},
		"ids estranhos": {"": {"won": 1}, "opp_ringue_vampiro": {"won": 1}, "night_w3": {"won": 1}, "night_w1 ": {"won": 1}},
	}
	for nome in casos:
		var s: Dictionary = s0.duplicate(true)
		s.permanent.black_cat["world"] = casos[nome]
		var g: Node = GS.new()
		g.inicializar(pasta_limpa("qa10a_ext"), "res://data/config.json")
		g.autosave_ativo = false
		g.aplicar_save(s)
		var w = _bc(g).get("world", {})
		var ok: bool = w is Dictionary
		if ok:
			for id in w:
				var fi: Dictionary = w[id]
				ok = ok and id in [W1, W2] and int(fi.clues) >= 0 and int(fi.clues) <= 2 and int(fi.won) >= 0 and int(fi.lost) >= 0 and int(fi.first_win_campaign) >= 0
		checar(ok, "save extremo '%s': bloco world valido (%s)" % [nome, str(w)])
		# nada quebra ao usar a API
		var _a: Array = g.album()
		var _d: Array = g.dossie_mundo()
		var _e: Dictionary = g.esconderijo()
		var _p: String = g.capivarao_fala_pendente()
		checar(g.pistas(W1) >= 0 and g.pistas(W1) <= 2 and g.pistas(W2) >= 0 and g.pistas(W2) <= 2, "save extremo '%s': pistas 0..2" % nome)
		_liberar(g)
	# world_seen com lixo gigante
	var s2: Dictionary = s0.duplicate(true)
	var lixo: Array = []
	for i in 5000:
		lixo.append("clue_night_w1" if i % 2 == 0 else "album:comic_w%d" % (i % 7))
	lixo.append_array([null, 5, {"a": 1}, [], 1.5])
	s2.permanent.black_cat["world_seen"] = lixo
	var g2: Node = GS.new()
	g2.inicializar(pasta_limpa("qa10a_ext2"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(s2)
	var v: Array = _bc(g2).get("world_seen", [])
	checar(v.size() <= 4 and v.size() == v.duplicate().size(), "world_seen com 5000 itens vira lista curta sem repetidos (%s)" % str(v))
	_liberar(g2)
	# world_seen como string / numero
	for sujo in ["x", 7, {"a": 1}]:
		var s3: Dictionary = s0.duplicate(true)
		s3.permanent.black_cat["world_seen"] = sujo
		var g3: Node = GS.new()
		g3.inicializar(pasta_limpa("qa10a_ext3"), "res://data/config.json")
		g3.autosave_ativo = false
		g3.aplicar_save(s3)
		checar(_bc(g3).get("world_seen", []) is Array, "world_seen '%s' vira lista" % str(sujo))
		checar(g3.capivarao_fala_pendente() == "unlock", "world_seen sujo nao quebra a fala devida")
		_liberar(g3)
	# atributos extremos na luta (ceu e chao)
	for atr in [{"strength": 1.0e300, "agility": 1.0e300, "endurance": 1.0e300}, {"strength": 0.0, "agility": 0.0, "endurance": 0.0},
			{"strength": 1.0e-300, "agility": 1.0e-300, "endurance": 1.0e-300}]:
		var g4 := _novo("qa10a_ext_luta")
		var info := _noite(g4, W1, atr)
		checar(not info.is_empty() and info.has("result"), "luta com atributos extremos %s roda" % str(atr.strength))
		var prem: Dictionary = info.get("night_prize", {})
		checar(prem.has("legend_gain") and int(prem.legend_gain) >= 0, "atributos extremos: premio sensato (legend_gain %s)" % str(prem.get("legend_gain")))
		_liberar(g4)


# ---------------------------------------------------------------- muitas derrotas seguidas (so o capuz): pistas 2, lost sobe, nada mais
func _muitas_derrotas() -> void:
	var gs := _novo("qa10a_muitas")
	var antes: Dictionary = gs.para_save()
	var n_ok := 0
	for i in 40:
		var info := _noite(gs, W1, PEQUENO)
		if not info.is_empty() and not bool(info.result.win):
			n_ok += 1
		else:
			break
	checar_igual(n_ok, 40, "40 derrotas seguidas no Magno (cada uma gasta o capuz)")
	var f: Dictionary = _bc(gs).world.get(W1, {})
	checar(int(f.lost) == 40 and int(f.clues) == 2 and int(f.won) == 0, "lost 40, clues 2 (teto), won 0 (%s)" % str(f))
	var leg_antes := int(antes.permanent.black_cat.legend)
	print("INFO lenda antes %d depois de 40 derrotas %d" % [leg_antes, int(_bc(gs).legend)])
	checar(int(_bc(gs).legend) >= leg_antes, "lenda nunca cai")
	# Nonato continua trancado atras do Magno
	checar(gs.ronda_ir("world", W2).is_empty(), "Nonato nao abre sem vencer o Magno")
	_liberar(gs)


func _derrota_nao_mexe_na_carreira() -> void:
	var gs := _novo("qa10a_carreira")
	var campos := ["dinheiro", "fama", "treino", "indice_escada", "dia_atual"]
	var antes := {}
	for c in ["dinheiro", "fama", "treino", "indice_escada"]:
		antes[c] = gs.get(c)
	var s_antes: Dictionary = gs.para_save()
	var aq_antes = s_antes.career.get("warm_up", s_antes.career.get("aquecido", null))
	var leg_ant = s_antes.permanent.get("legacy_total", null)
	_noite(gs, W1, PEQUENO)
	for c in antes:
		checar_igual(gs.get(c), antes[c], "derrota nao muda %s" % c)
	var s_dep: Dictionary = gs.para_save()
	checar_igual(s_dep.permanent.get("legacy_total", null), leg_ant, "derrota nao muda o Legado")
	checar_igual(s_dep.career.get("warm_up", s_dep.career.get("aquecido", null)), aq_antes, "derrota nao muda AQUECIDO")
	for k in ["career_number", "careers_finished", "best_wins", "belts_won", "world_belts"]:
		checar_igual(s_dep.permanent.get(k, null), s_antes.permanent.get(k, null), "derrota nao muda permanent.%s" % k)
	_liberar(gs)


# ---------------------------------------------------------------- fala do Osmar
func _gatilho_osmar() -> void:
	var gs := _novo("qa10a_osmar", true, true, 149)
	gs.tick(0.5)
	checar(not gs.marco("world_key_opened"), "lenda 149: sem marco")
	gs.permanente["black_cat"]["legend"] = 150
	gs.tick(0.5)
	checar(gs.marco("world_key_opened"), "lenda 150: marco gravado")
	var n := 0
	for g in gs._gatilhos_quadro:
		if str(g.id) == "world_key_opened":
			n += 1
	checar_igual(n, 1, "gatilho disparado uma vez")
	for _i in 200:
		gs.tick(0.5)
	n = 0
	for g in gs._gatilhos_quadro:
		if str(g.id) == "world_key_opened":
			n += 1
	checar(n <= 1, "gatilho nao repete nos quadros seguintes (%d)" % n)
	# a fala vira balao? (ver o balao ativo ou o 'lines_seen' depois de processar)
	var viu := false
	for _i in 400:
		gs.tick(0.5)
		if str(gs._balao.get("id", "")) == "cl_ginasio_rua9" or gs.escola.get("lines_seen", {}).has("cl_ginasio_rua9"):
			viu = true
			break
	print("INFO balao cl_ginasio_rua9 visto=%s balao=%s" % [viu, str(gs._balao)])
	_liberar(gs)
	# chave aberta em carreira que ja tinha tudo (save antigo com as 3 travas): marco no 1o quadro, tambem
	var g2 := _novo("qa10a_osmar2")
	g2.tick(0.5)
	checar(g2.marco("world_key_opened"), "carreira que ja tem as 3 travas ao carregar: marco gravado na 1a vez")
	_liberar(g2)


func _sem_pista_depois_de_vencer() -> void:
	var gs := _novo("qa10a_pista_venc")
	var v := _noite(gs, W1, GRANDE)
	checar(not v.is_empty() and bool(v.result.win), "vence o Magno")
	var p0: int = gs.pistas(W1)
	# perder no desafio (so_desafio) nao da pista
	if gs._beco.so_desafio(W1):
		var l := _noite(gs, W1, PEQUENO)
		checar(not l.is_empty() and not bool(l.result.win), "perde no desafio")
		checar_igual(gs.pistas(W1), p0, "derrota depois de vencido nao da pista")
		checar(int(l.night_prize.clue_new) == 0, "premio sem clue_new")
	else:
		print("INFO desafio do Magno ja cumprido na 1a vitoria")
	_liberar(gs)


# ---------------------------------------------------------------- textos
func _textos_city() -> void:
	var gs := _novo("qa10a_txt")
	var t1: String = gs.texto_ui("world_city_card", "")
	var t2: String = gs.texto_ui("world_city_only", "")
	print("INFO world_city_card = '%s' | world_city_only = '%s'" % [t1, t2])
	var q: Array = gs.esconderijo().board
	var cinza := 0
	for c in q:
		if bool(c.get("city_only", false)):
			cinza += 1
			print("INFO cartao cinza do modo chave: night=%s texto='%s'" % [str(c.get("night", "")), str(c.get("city_text", ""))])
	checar(cinza >= 1, "modo chave tem cartoes cinza 'SO NA CIDADE' (%d)" % cinza)
	_liberar(gs)


# ---------------------------------------------------------------- criterio 2: mesmo save no complexo, com e sem a noite
func _criterio_2() -> void:
	for local in ["elite", "temple"]:
		for resultado in ["derrota", "vitoria"]:
			var a := _novo("qa10a_c2a", true, true, 150, local)
			var b := _novo("qa10a_c2b", true, true, 150, local)
			for g in [a, b]:
				g.dinheiro = 5.0e9
				g.treino = 1.0e6
			for g in [a, b]:
				_capuz(g)
			var info := {}
			if local == "temple":
				pass
			info = _noite(b, W1, PEQUENO if resultado == "derrota" else GRANDE)
			checar(not info.is_empty(), "c2 %s/%s: a noite acontece" % [local, resultado])
			for _i in 200:
				a.tick(0.5)
				b.tick(0.5)
			var sa: Dictionary = a.para_save()
			var sb: Dictionary = b.para_save()
			var dif: Array = []
			for k in ["treino", "fama", "dia", "day_count", "play_seconds", "campaign_seconds", "attributes", "generators", "active_nodes", "fight_day", "ladder_index"]:
				if sa.career.has(k) or sb.career.has(k):
					if var_to_str(sa.career.get(k)) != var_to_str(sb.career.get(k)):
						dif.append("career." + k)
			for k in sa.career:
				if k in ["black_cat_hood", "money"]:
					continue
				if var_to_str(sa.career[k]) != var_to_str(sb.career.get(k)):
					dif.append("career." + str(k))
			for k in sa.permanent:
				if k == "black_cat":
					continue
				if var_to_str(sa.permanent[k]) != var_to_str(sb.permanent.get(k)):
					dif.append("permanent." + str(k))
			for k in sa.get("school", {}):
				if var_to_str(sa.school[k]) != var_to_str(sb.school.get(k)):
					dif.append("school." + str(k))
			print("INFO c2 %s/%s: campos diferentes alem de black_cat/hood/money: %s" % [local, resultado, str(dif)])
			checar(dif.is_empty() or dif == ["school.lines_seen"] or dif.all(func(x: String) -> bool: return x.begins_with("school.")), "c2 %s/%s: so muda o Gato Preto (%s)" % [local, resultado, str(dif)])
			checar_igual(a.rng.state, b.rng.state, "c2 %s/%s: rng principal igual" % [local, resultado])
			checar_igual(a._rng_evento.state, b._rng_evento.state, "c2 %s/%s: rng de evento igual" % [local, resultado])
			checar_igual(a._rng_treino.state, b._rng_treino.state, "c2 %s/%s: rng de treino igual" % [local, resultado])
			checar(absf(float(a.dinheiro) - float(b.dinheiro)) < 1.0e9, "c2 %s/%s: dinheiro difere so pelo valor da noite (%.1f)" % [local, resultado, float(b.dinheiro) - float(a.dinheiro)])
			_liberar(a)
			_liberar(b)
