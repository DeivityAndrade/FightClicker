extends "res://tests/test_fase11a.gd"
## Fase 11b (o fim: vitória final, foto, créditos, revanche): k da revanche (20 casos), disponibilidade e botão grande (9), validação da foto (7),
## contador (3), créditos (9), custo zero da revanche, homogeneidade e chance da regra no motor, pendência ao carregar, os passos novos do player
## de cena (stage_cut, paper_wipe, photo, credits, next_scene) e o validador. Casos: tests/data/fase11b_casos.json (gerado por
## tools/sim/fase11b_sim.py). Reaproveita os ajudantes do test_fase11a.gd. Tudo em user://test/, nunca o save real.

const CASOS_B := "res://tests/data/fase11b_casos.json"
const MARCO := "cena_vitoria_final"
var cb: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	if not FileAccess.file_exists(CASOS_B) or casos.is_empty():
		checar(false, "tests/data/fase11b_casos.json e fase11a_casos.json existem")
		return
	cb = JSON.parse_string(FileAccess.get_file_as_string(CASOS_B))
	_teste_dados_b()
	_teste_k_da_revanche()
	_teste_disponibilidade()
	_teste_validacao_da_foto()
	_teste_creditos()
	_teste_contador()
	_teste_primeira_vitoria_e_foto()
	_teste_custo_zero_revanche()
	_teste_motor_homogeneo_e_chance()
	_teste_pendencia_ao_carregar()
	_teste_mural_e_foto_na_sala()
	_teste_save_roundtrip()
	_teste_passos_do_player()
	_teste_validador_e_sons()
	_teste_cadeia_e_tipos()


func _vitoria(gs: Node, campanha_vitoria: int = -1, com_marco: bool = true) -> void:
	var c: int = campanha_vitoria if campanha_vitoria > 0 else int(gs.numero_carreira())
	gs.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": c,
		"photo": {"campaign": c, "name": "TITO", "look": gs.disciples.look_padrao.duplicate(), "art": "boxing"}}
	if com_marco:
		gs._escola._gravar_marco(MARCO, {}, false)


# ---------------------------------------------------------------- dados
func _teste_dados_b() -> void:
	var gs := _novo("f11b_dados")
	var rc: Dictionary = gs._ultima.rematch_dado()
	checar(not rc.is_empty(), "final_fight.rematch lido e válido")
	checar_igual(float(rc.ratio), 0.96, "ratio da revanche 0,96")
	checar_igual(float(cb.rematch.ratio), float(rc.ratio), "ratio = o do simulador")
	checar(not gs._ultima.credits_dado().is_empty(), "final_fight.credits lido e válido")
	checar_igual(gs._ultima.victory_marco(), MARCO, "marco da cena = cena_vitoria_final")
	checar(gs.escola_cfg.get("final_photo", {}).get("spot_by_location", {}).has("dojo"), "escola.json: final_photo com ponto no dojo")
	for k in ["dojo_john_hover", "final_photo_hover", "rematch_title", "rematch_line", "rematch_count", "rematch_preview_trained", "rematch_win_title",
			"rematch_win_1", "rematch_win_2", "rematch_win_3", "mural_school_title", "mural_beat_john", "credits_name_1", "credits_role_3", "credits_godot",
			"credits_school", "title_until", "credits_thanks", "fim_ensinei", "fim_ensinou"]:
		checar(gs.texto_ui(k, "") != "", "texto %s existe" % k)
	var sem := _novo("f11b_dados_sem")
	sem.dojo.final_cru.erase("rematch")
	checar(sem._ultima.rematch_dado().is_empty() and not sem.revanche_disponivel(), "sem o bloco rematch: sem revanche (jogo da 11a)")
	var ruim := _novo("f11b_dados_ruim")
	ruim.dojo.final_cru["rematch"]["ratio"] = -1.0
	checar(ruim._ultima.rematch_dado().is_empty(), "ratio inválido = sem revanche")
	for g in [gs, sem, ruim]:
		_liberar(g)


# ---------------------------------------------------------------- k e o vetor do John da revanche
func _teste_k_da_revanche() -> void:
	var gs := _novo("f11b_k")
	var certos := 0
	var primeiro := ""
	for c in cb.rematch_k:
		var r: Dictionary = gs.revanche_para(c.player, str(c.art))
		var ok := _aprox(float(r.k), float(c.k), 1.0e-6)
		for i in 3:
			ok = ok and _aprox(float(r.john[i]), float(c.john[i]), 1.0e-6)
		if ok:
			certos += 1
		elif primeiro == "":
			primeiro = "%s/%s: %s x %s" % [str(c.art), str(c.label), str(r), str(c.k)]
	checar_igual(certos, (cb.rematch_k as Array).size(), "rematch_k: %d casos %s" % [(cb.rematch_k as Array).size(), primeiro])
	checar_igual((cb.rematch_k as Array).size(), 20, "20 casos de k")
	# o piso: abaixo da razão, o John é o da 1ª luta
	var r1: Dictionary = gs.revanche_para([1.0, 1.0, 1.0], "bjj")
	checar_igual(float(r1.k), 1.0, "piso: k = 1")
	checar(_aprox(float(r1.john[0]), 250000000000000.0, 1e-9), "piso: John igual ao da 1ª luta (bjj x1,0)")
	# adversario(k) usa o mesmo vetor
	var a: Dictionary = gs._ultima.adversario(3.0)
	checar(_aprox(float(a.strength), 250000000000000.0 * 0.9 * 3.0, 1e-9), "adversario(k): vetor x art_mult x k (boxe)")
	_liberar(gs)


# ---------------------------------------------------------------- disponibilidade e botão grande
func _teste_disponibilidade() -> void:
	var certos := 0
	var primeiro := ""
	for i in (cb.availability as Array).size():
		var c: Dictionary = cb.availability[i]
		var gs: Node
		if bool(c.in_dojo):
			gs = _no_dojo("f11b_av_%d" % i, int(c.campaign))
			gs.dojo_estado["s"] = float(c.s)
		else:
			gs = _novo("f11b_av_%d" % i)
			gs.permanente["career_number"] = int(c.campaign)
			gs.local_id = "temple"
		if int(c.won) > 0:
			gs.permanente["final_john"] = {"won": int(c.won), "lost": 0, "first_win_campaign": int(c.first_win_campaign)}
		if bool(c.cena_vitoria_final):
			gs._escola._gravar_marco(MARCO, {}, false)
		var a: Dictionary = gs.acao_principal()
		var ex: Dictionary = c.expect
		var ok: bool = gs.final_disponivel() == bool(ex.final_disponivel) and gs.revanche_disponivel() == bool(ex.revanche_disponivel) \
			and str(a.mode) == str(ex.mode) and bool(a.highlight) == bool(ex.highlight)
		if ok:
			certos += 1
		elif primeiro == "":
			primeiro = "%s: final=%s revanche=%s %s" % [str(c.label), str(gs.final_disponivel()), str(gs.revanche_disponivel()), str(a)]
		_liberar(gs)
	checar_igual(certos, (cb.availability as Array).size(), "availability: %d casos %s" % [(cb.availability as Array).size(), primeiro])
	# o John na esteirinha
	var g := _no_dojo("f11b_esteira", 12)
	checar(g.john_na_esteirinha().is_empty(), "antes da vitória: esteirinha vazia (o sinal da 10f1 fica)")
	_vitoria(g)
	var j: Dictionary = g.john_na_esteirinha()
	checar(not j.is_empty() and str(j.spot) == "dojo_sign_spot" and str(j.hover) != "" and bool(j.clickable), "depois da vitória e da cena: o John na esteirinha, clicável")
	g.fim = {"x": 1}
	checar(not g.john_na_esteirinha().is_empty() and not bool(g.john_na_esteirinha().clickable), "com janela/fim aberto: ele aparece mas não clica")
	g.fim = {}
	var h := _no_dojo("f11b_esteira1", 1)
	_vitoria(h, 12)
	checar(h.john_na_esteirinha().is_empty() and not h.revanche_disponivel(), "Carreira 1 (lutador = John): nem revanche nem esteirinha")
	_liberar(g)
	_liberar(h)


# ---------------------------------------------------------------- validação da foto
func _teste_validacao_da_foto() -> void:
	for c in cb.photo_validation:
		var rotulo := str(c.label)
		var gs := _no_dojo("f11b_foto_%s" % rotulo, int(c.get("current_campaign", 13)))
		var avisos0: int = gs.avisos.size()
		var perm := {}
		if c.final_john != null:
			perm["final_john"] = (c.final_john as Dictionary).duplicate(true)
		var r := {"dojo_reached": true}
		gs._ultima.validar_permanente(perm, r)
		var ex: Dictionary = c.expect
		if str(rotulo) == "sem_ficha":
			checar(not r.has("final_john"), "%s: nada" % rotulo)
		else:
			var f: Dictionary = r.get("final_john", {})
			checar_igual(int(f.get("won", -1)), int(ex.get("won", c.final_john.won)), "%s: won" % rotulo)
			if ex.has("photo") and ex.photo == null:
				checar(not f.has("photo"), "%s: sem foto" % rotulo)
			if ex.has("photo_campaign") and not ex.has("photo_from"):
				checar_igual(int(f.photo.campaign), int(ex.photo_campaign), "%s: campanha da foto corrigida" % rotulo)
			if ex.has("photo_name"):
				checar_igual(str(f.photo.name), gs.limpar_nome("  ti@to "), "%s: nome limpo" % rotulo)
				checar(f.photo.look is Dictionary, "%s: look válido (o padrão)" % rotulo)
			if ex.has("photo_from"):
				gs.permanente["final_john"] = f
				if c.has("roster_has_campaign"):
					gs.escola.roster.append({"campaign": int(c.roster_has_campaign), "kind": "disciple", "name": "MARTA", "look": null, "art": "bjj"})
				gs._ultima.completar_foto()
				var p: Dictionary = gs.permanente.final_john.photo
				var esperada: int = int(ex.photo_campaign) if ex.has("photo_campaign") else int(ex.photo.campaign)
				checar_igual(int(p.campaign), esperada, "%s: foto refeita (campanha)" % rotulo)
				match str(ex.photo_from):
					"roster":
						checar_igual(str(p.name), "MARTA", "%s: do roster" % rotulo)
					"current":
						checar_igual(str(p.name), gs.limpar_nome(gs.nome_lutador()), "%s: do discípulo atual" % rotulo)
					"fallback":
						checar(str(p.name) == "" and p.look == null and str(p.art) == "", "%s: foto sem nome" % rotulo)
			if ex.has("warn"):
				checar_igual(gs.avisos.size() > avisos0, bool(ex.warn), "%s: aviso" % rotulo)
		_liberar(gs)


# ---------------------------------------------------------------- créditos
func _teste_creditos() -> void:
	var gs := _novo("f11b_creditos")
	var certos := 0
	for c in cb.credits:
		var r: Dictionary = gs.creditos_para(int(c.generations))
		if int(r.page_size) == int(c.page_size) and int(r.pages) == int(c.pages) and absf(float(r.seconds) - float(c.seconds)) < 0.011:
			certos += 1
		else:
			print("   creditos %s x %s" % [str(r), str(c)])
		checar(float(r.seconds) <= 33.0 + 1e-6, "créditos de %d gerações: teto de 33 s (%s)" % [int(c.generations), str(r.seconds)])
	checar_igual(certos, (cb.credits as Array).size(), "credits: %d casos" % (cb.credits as Array).size())
	_liberar(gs)
	# créditos reais: John + 4 do roster + o atual (quem venceu)
	var g := _no_dojo("f11b_creditos_reais", 7)
	for i in 5:
		g.escola.roster.append({"campaign": i + 1, "kind": "first" if i == 0 else "disciple", "name": "N%d" % i, "look": null, "art": "boxing"})
	checar(g.creditos().is_empty(), "antes da vitória: sem créditos")
	g.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": 7,
		"photo": {"campaign": 7, "name": "VENCEDOR", "look": g.disciples.look_padrao.duplicate(), "art": "bjj"}}
	var cr: Dictionary = g.creditos()
	var ger: Array = cr.generations
	checar_igual(ger.size(), 6, "créditos: 6 gerações reais (5 do roster + o atual)")
	checar_igual(str(ger[0].kind), "first", "a 1ª geração é o John")
	checar(bool(ger[ger.size() - 1].beat_john) and str(ger[ger.size() - 1].name) == "VENCEDOR", "a última é quem venceu o John (selo)")
	checar_igual(cr.pages, 1, "6 gerações = 1 página")
	var tipos := []
	var soma := 0.0
	for b in cr.blocks:
		tipos.append(str(b.kind))
		soma += float(b.seconds)
	checar_igual(tipos, ["intro", "page", "person", "person", "person", "tool", "end"], "blocos dos créditos")
	checar(absf(soma - float(cr.seconds)) < 0.011, "a soma dos blocos = seconds (%s)" % str(soma))
	checar_igual(str(cr.blocks[2].name), "DEIVITY ANDRADE", "nome 1 dos créditos")
	checar_igual(str(cr.blocks[4].name), "MATHEUS CARDOSO", "nome 3 dos créditos")
	checar_igual(str(cr.blocks[6].text), "ATÉ ONDE CHEGAMOS", "fim: ATÉ ONDE CHEGAMOS")
	checar(str(cr.school_text).find("6") >= 0, "texto da escola traz o número de gerações")
	_liberar(g)


# ---------------------------------------------------------------- contador (1ª vitória + revanches)
func _lutar_forcando(gs: Node, vencer: bool, revanche: bool) -> Dictionary:
	var v := 1.0e20 if vencer else 10.0
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = v
	var info: Dictionary = gs.revanche_lutar("aggressive") if revanche else gs.final_lutar("aggressive")
	gs.final_voltar()
	return info


func _teste_contador() -> void:
	# 1ª vitória e 1ª derrota (forçadas)
	var gs := _no_dojo("f11b_cont", 12)
	var c0: Dictionary = cb.counter[0]
	gs.permanente["final_john"] = {"won": int(c0.before.won), "lost": int(c0.before.lost), "first_win_campaign": int(c0.before.first_win_campaign)}
	var info := _lutar_forcando(gs, true, false)
	checar(bool(info.final.win) and bool(info.final.first_win) and str(info.final.kind) == "final", "1ª vitória: kind final, first_win")
	var f: Dictionary = gs.permanente.final_john
	checar_igual([int(f.won), int(f.lost), int(f.first_win_campaign), int(f.photo.campaign)], [1, 4, 12, 12], "counter 1a_vitoria")
	# revanches (a chance não é 100%: confere a soma, não cada resultado)
	var antes_foto := JSON.stringify(f.photo)
	gs._escola._gravar_marco(MARCO, {}, false)
	gs.permanente["career_number"] = 15
	var vit := 0
	var der := 0
	for i in 14:
		var r := _lutar_forcando(gs, i % 2 == 0, true)
		checar_igual(str(r.final.kind), "rematch", "revanche %d: kind rematch" % i)
		checar(not bool(r.final.first_win), "revanche %d: nunca é a 1ª vitória" % i)
		if bool(r.final.win):
			vit += 1
			checar(str(r.final.win_title) != "" and str(r.final.win_text) != "" and str(r.final.win_count_text).find(str(int(r.final.won))) >= 0, "revanche vencida: título, fala e contagem")
			checar(not r.final.has("prize_title"), "revanche vencida: sem janela de prêmio")
		else:
			der += 1
			checar(str(r.final.short.text) != "" and str(r.final.reason.text) != "" and str(r.final.defeat_line) == "", "revanche perdida: faltou, motivo, sem fala")
	f = gs.permanente.final_john
	checar_igual([int(f.won), int(f.lost)], [1 + vit, 4 + der], "revanches: só won/lost mudam (%d vitórias, %d derrotas)" % [vit, der])
	checar_igual([int(f.first_win_campaign), JSON.stringify(f.photo)], [12, antes_foto], "revanche nunca troca a foto nem first_win_campaign")
	# rodízio da fala: pelo `won` antes
	var falas := {}
	for n in range(1, 7):
		gs.permanente["final_john"]["won"] = n
		var lutou := _lutar_forcando(gs, true, true)
		if bool(lutou.final.win):
			falas[n] = str(lutou.final.win_line)
	for n in falas:
		checar_igual(str(falas[n]), "rematch_win_%d" % (((int(n) - 1) % 3) + 1), "fala da vitória com won antes = %d" % int(n))
	_liberar(gs)


# ---------------------------------------------------------------- 1ª vitória: foto e cena
func _teste_primeira_vitoria_e_foto() -> void:
	var gs := _no_dojo("f11b_primeira", 5)
	gs.discipulo = {"name": "Bia Souza", "look": gs.disciples.look_padrao.duplicate(), "campaign": 5}
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = 1.0e20
	checar(not gs.revanche_disponivel() and gs.foto_final().is_empty(), "antes: sem revanche, sem foto")
	checar(not gs.vitoria_final_pendente(), "antes: nenhuma cena pendente")
	var d0 := JSON.stringify([gs.atributos, gs.treino, gs.dinheiro, gs.fama, gs.fight_day, gs.legado_em_jogo()])
	var info: Dictionary = gs.final_lutar("aggressive")
	gs.final_voltar()
	checar(bool(info.final.victory_scene), "1ª vitória: a tela vai para a cena (victory_scene)")
	var ph: Dictionary = gs.permanente.final_john.photo
	checar_igual([int(ph.campaign), str(ph.name), str(ph.art)], [5, gs.limpar_nome("Bia Souza"), "boxing"], "foto gravada na própria luta: campanha, nome, arte")
	checar(ph.look is Dictionary and (ph.look as Dictionary).size() >= 1, "foto traz o visual do discípulo")
	var ff: Dictionary = gs.foto_final()
	checar(not ff.is_empty() and int(ff.won) == 1 and str(ff.hover_text).find("BIA") >= 0, "foto_final(): hover com o nome e as vitórias (%s)" % str(ff.get("hover_text", "")))
	checar(gs.vitoria_final_pendente(), "sem o marco: a cena está pendente")
	checar(not gs.revanche_disponivel(), "sem o marco: a revanche não abre")
	# pular a cena no 1º quadro: o marco e a foto já estão (critério 9)
	checar(gs.marcar_vitoria_final(), "marcar_vitoria_final grava o marco")
	checar(not gs.marcar_vitoria_final(), "e só uma vez")
	checar(not gs.vitoria_final_pendente() and gs.marco(MARCO), "depois do marco: nada pendente")
	checar(gs._ultima.ativa(), "a sala fica parada até a volta ao dojo")
	gs.vitoria_final_terminou()
	checar(not gs._ultima.ativa(), "vitoria_final_terminou(): a sala volta a andar")
	checar_igual(JSON.stringify([gs.atributos, gs.treino, gs.dinheiro, gs.fama, gs.fight_day, gs.legado_em_jogo()]), d0, "1ª vitória e cena: nada de poder mudou")
	var a: Dictionary = gs.acao_principal()
	checar(str(a.mode) == "retire" and bool(a.highlight), "PASSAR O POSTO em destaque na campanha da vitória (mesmo antes dos 10 min)")
	checar(gs.revanche_disponivel(), "depois da cena a revanche abre")
	_liberar(gs)


# ---------------------------------------------------------------- custo zero da revanche (critério 12)
func _teste_custo_zero_revanche() -> void:
	var gs := _no_dojo("f11b_custo", 12)
	_vitoria(gs)
	gs.atributos["strength"] = 10.0
	gs.atributos["agility"] = 10.0
	gs.atributos["endurance"] = 10.0
	var perfil := func() -> String:
		return JSON.stringify({"a": gs.atributos, "t": gs.treino, "d": gs.dinheiro, "f": gs.fama, "dia": gs.fight_day, "i": gs.indice_escada,
			"legado": gs.legado_em_jogo(), "c": gs.cinturao, "honra": gs.honra(), "nos": gs.nos_ativos_ids, "pw": gs.permanente.get("passive_wins", {}),
			"num": gs.numero_carreira(), "leg_total": gs.permanente.get("legacy_total", 0), "foto": gs.permanente.final_john.photo,
			"fwc": gs.permanente.final_john.first_win_campaign})
	var antes: String = perfil.call()
	var w0 := int(gs.final_info().won)
	var l0 := int(gs.final_info().lost)
	# a prévia da revanche (tiny): não treinou, k = 1
	var pv: Dictionary = gs.revanche_previa()
	checar(not pv.is_empty() and bool(pv.rematch) and not bool(pv.trained) and str(pv.rematch_title) == "REVANCHE", "prévia da revanche: título e sem 'treinou' no piso")
	checar(str(pv.rematch_count).find("1") >= 0, "prévia: VITÓRIAS SOBRE O JOHN: n")
	for i in 3:
		var r := _lutar_forcando(gs, false, true)
		checar(not r.is_empty() and not bool(r.final.win), "derrota %d da revanche (fraco)" % (i + 1))
	var vitorias := 0
	var derrotas_extra := 0
	var tent := 0
	while vitorias < 2 and tent < 80:
		tent += 1
		var r2 := _lutar_forcando(gs, true, true)
		if bool(r2.final.win):
			vitorias += 1
		else:
			derrotas_extra += 1
	checar_igual(vitorias, 2, "2 revanches vencidas (em %d tentativas)" % tent)
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = 10.0
	checar_igual(perfil.call(), antes, "revanche: atributos, treino, dinheiro, fama, dia, legado, honra, nós, metas e foto iguais")
	checar_igual(int(gs.final_info().won), w0 + 2, "só won +2")
	checar_igual(int(gs.final_info().lost), l0 + 3 + derrotas_extra, "só lost +3 (e as derrotas extras)")
	# treinou: com atributo enorme a prévia mostra "ELE TAMBÉM TREINOU." e a chance fica parada
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = 1.0e20
	var forte: Dictionary = gs.revanche_previa()
	checar(bool(forte.trained) and str(forte.trained_text) == "ELE TAMBÉM TREINOU.", "prévia com k > 1: ELE TAMBÉM TREINOU.")
	var melhor := 0
	for t in forte.risks:
		melhor = maxi(melhor, int(forte.risks[t].percent))
	var k1: float = gs.revanche_fator()
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = 1.0e24
	var forte2: Dictionary = gs.revanche_previa()
	var melhor2 := 0
	for t in forte2.risks:
		melhor2 = maxi(melhor2, int(forte2.risks[t].percent))
	checar(melhor >= 30 and melhor <= 99, "chance da revanche com treino forte não é passeio nem impossível (%d%%)" % melhor)
	checar(absi(melhor - melhor2) <= 1, "treinar 10 mil vezes mais não muda a chance (%d%% x %d%%)" % [melhor, melhor2])
	checar(gs.revanche_fator() > k1 * 1000.0, "k cresce com a força")
	_liberar(gs)


# ---------------------------------------------------------------- homogeneidade do motor e a chance da regra
func _combos() -> Dictionary:
	var por_combo := {}
	for c in casos.cases:
		var partes: PackedStringArray = str(c.label).rsplit("_", true, 2)
		por_combo[partes[0] + "@" + partes[1]] = c.passive
	return por_combo


func _melhor_chance(m: Luta, jog: Array, adv: Array) -> float:
	var b := 0.0
	for t in ["aggressive", "defensive", "counter"]:
		var mt: Luta = m
		var det: Dictionary = mt.chance_detalhada(jog, adv, t)
		b = maxf(b, float(det.chance))
	return b


func _teste_motor_homogeneo_e_chance() -> void:
	var gs := _novo("f11b_motor")
	var combos := _combos()
	var cj: Dictionary = casos.john
	var nomes := combos.keys()
	var homog := 0
	for i in 3:
		var chave: String = nomes[i]
		var arte := chave.get_slice("@", 0)
		var m := Luta.new(dados)
		m.passiva = (combos[chave] as Dictionary).duplicate(true)
		var mult := float(cj.art_mult[arte])
		var jog: Array = casos.fight_points[chave]
		var adv := [float(cj.strength) * mult, float(cj.agility) * mult, float(cj.endurance) * mult, (cj.passive as Dictionary).duplicate(true)]
		var p1 := _melhor_chance(m, jog, adv)
		var jog2 := [float(jog[0]) * 1000.0, float(jog[1]) * 1000.0, float(jog[2]) * 1000.0]
		var adv2 := [float(adv[0]) * 1000.0, float(adv[1]) * 1000.0, float(adv[2]) * 1000.0, adv[3]]
		var p2 := _melhor_chance(m, jog2, adv2)
		if absf(p1 - p2) < 1.0e-9:
			homog += 1
		else:
			print("   homogeneidade %s: %s x %s" % [chave, str(p1), str(p2)])
	checar_igual(homog, 3, "o motor é homogêneo: jogador e John x1000 = mesma chance (3 combinações)")
	# a regra no motor: S_jog = 0,96 x S_J x 10 (k = 10)
	var fora := []
	for chave in nomes:
		var arte := str(chave).get_slice("@", 0)
		var m := Luta.new(dados)
		m.passiva = (combos[chave] as Dictionary).duplicate(true)
		var base: Array = casos.fight_points[chave]
		var soma := float(base[0]) + float(base[1]) + float(base[2])
		var sj := (float(cj.strength) + float(cj.agility) + float(cj.endurance)) * float(cj.art_mult[arte])
		var esc := 0.96 * sj * 10.0 / soma
		var jog := [float(base[0]) * esc, float(base[1]) * esc, float(base[2]) * esc]
		var rv: Dictionary = gs.revanche_para(jog, arte)
		var adv := [rv.john[0], rv.john[1], rv.john[2], (cj.passive as Dictionary).duplicate(true)]
		var p := _melhor_chance(m, jog, adv)
		if absf(float(rv.k) - 10.0) > 1.0e-6 or p < 0.60 or p > 0.92:
			fora.append("%s k=%s p=%s" % [str(chave), str(rv.k), str(p)])
	checar_igual(fora.size(), 0, "a chance da regra fica entre 60%% e 92%% nas 6 combinações %s" % str(fora))
	_liberar(gs)


# ---------------------------------------------------------------- pendência ao carregar
func _teste_pendencia_ao_carregar() -> void:
	var gs := _no_dojo("f11b_pend", 9)
	gs.permanente["final_john"] = {"won": 1, "lost": 1, "first_win_campaign": 9,
		"photo": {"campaign": 9, "name": "ANA", "look": gs.disciples.look_padrao.duplicate(), "art": "bjj"}}
	gs.salvar()
	_liberar(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar("user://test/f11b_pend/", "res://data/config.json")
	g2.autosave_ativo = false
	checar(g2.vitoria_final_pendente(), "fechou entre o K.O. e o 1º quadro: a cena toca ao abrir")
	checar_igual(str(g2.foto_final().name), "ANA", "a foto sobreviveu ao fechar o jogo")
	var antes := JSON.stringify(g2.permanente.final_john)
	g2.marcar_vitoria_final()
	g2.vitoria_final_terminou()
	checar(not g2.vitoria_final_pendente(), "depois do marco: não pende mais")
	checar_igual(JSON.stringify(g2.permanente.final_john), antes, "marcar não mexe na ficha nem na foto")
	g2.salvar()
	_liberar(g2)
	var g3: Node = GameStateScript.new()
	g3.inicializar("user://test/f11b_pend/", "res://data/config.json")
	g3.autosave_ativo = false
	checar(not g3.vitoria_final_pendente() and g3.marco(MARCO), "o marco volta do save")
	checar(g3.revanche_disponivel(), "com o marco gravado a revanche está disponível (no dojo)")
	_liberar(g3)


# ---------------------------------------------------------------- mural e foto na sala
func _teste_mural_e_foto_na_sala() -> void:
	var gs := _no_dojo("f11b_mural", 5)
	gs.escola.roster.append({"campaign": 4, "kind": "disciple", "name": "ZE", "look": null, "end": "retire", "wins": 3, "belt": false, "art": "boxing",
		"opponent": "", "legacy_gained": 0, "honor": 0})
	var m0: Dictionary = gs.mural()
	checar(str(m0.school_title) == "" and (m0.final_photo as Dictionary).is_empty(), "mural antes da vitória: sem título e sem foto")
	gs.escola.roster.append({"campaign": 5, "kind": "disciple", "name": "BIA", "look": null, "end": "retire", "wins": 9, "belt": true, "art": "boxing",
		"opponent": "", "legacy_gained": 0, "honor": 0})
	_vitoria(gs, 5)
	var m: Dictionary = gs.mural()
	checar_igual(str(m.school_title), "ATÉ ONDE CHEGAMOS", "mural: faixa ATÉ ONDE CHEGAMOS")
	checar(not (m.final_photo as Dictionary).is_empty(), "mural: a foto final vem junto")
	var selos := 0
	for e in m.entries:
		if bool(e.beat_john):
			selos += 1
			checar_igual(str(e.extra_key), "mural_beat_john", "o retrato de quem venceu ganha VENCEU O JOHN")
			checar_igual(int(e.campaign), 5, "e é o da campanha da vitória")
	checar_igual(selos, 1, "um só selo no mural")
	# foto na sala: dojo tem ponto; sem o marco nada
	var s: Dictionary = gs.foto_final_na_sala()
	checar(not s.is_empty() and str(s.spot_name) == "dojo_final_photo_spot", "foto na sala do dojo (ponto %s)" % str(s.get("spot_name", "")))
	checar(s.has("spot") and s.spot is Array, "spot é lista (vazia enquanto o manifest não tem o ponto)")
	for loc in ["garage", "gym", "center", "elite", "temple"]:
		gs.local_id = loc
		checar(not gs.foto_final_na_sala().is_empty(), "foto na sala em %s" % loc)
	gs.escola.milestones.erase(MARCO)
	checar(gs.foto_final_na_sala().is_empty(), "sem o marco a foto não está na sala")
	_liberar(gs)


# ---------------------------------------------------------------- save
func _teste_save_roundtrip() -> void:
	var gs := _no_dojo("f11b_save", 8)
	_vitoria(gs)
	gs.permanente["final_john"]["photo"]["name"] = "Lia Mar"
	gs.salvar()
	_liberar(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar("user://test/f11b_save/", "res://data/config.json")
	g2.autosave_ativo = false
	var f: Dictionary = g2.foto_final()
	checar_igual([str(f.name), int(f.campaign), str(f.art)], [g2.limpar_nome("Lia Mar"), 8, "boxing"], "save: foto volta (nome, campanha, arte)")
	checar(f.look is Dictionary, "save: o visual volta")
	checar(g2.marco(MARCO), "save: o marco volta")
	_liberar(g2)
	# save antigo (11a, sem foto nem marco): abre igual, foto refeita sem erro
	var g3 := _no_dojo("f11b_save_antigo", 8)
	g3.permanente["final_john"] = {"won": 1, "lost": 2, "first_win_campaign": 8}
	g3.salvar()
	_liberar(g3)
	var g4: Node = GameStateScript.new()
	g4.inicializar("user://test/f11b_save_antigo/", "res://data/config.json")
	g4.autosave_ativo = false
	checar(not g4.foto_final().is_empty() and int(g4.foto_final().campaign) == 8, "save da 11a (vitória sem foto): foto refeita do discípulo atual")
	checar(g4.vitoria_final_pendente(), "e a cena ainda pende")
	_liberar(g4)


# ---------------------------------------------------------------- passos novos do player de cena
func _tocar_cena(cena: Dictionary, segundos: float = 20.0) -> Dictionary:
	var p := CenaPlayer.new(null, CenaDados.novo())
	p.ler_teclado = false
	p.automatico = false
	p.cena = cena
	p.comp = p.dados.compilar(cena, {})
	p._mundo = p._mundo_inicial()
	p.ativa = true
	var eventos := []
	var estado := {"proxima": [], "terminou": 0, "controle": 0}
	p.evento.connect(func(ev: Dictionary) -> void: eventos.append(ev))
	p.proxima_cena.connect(func(id: String) -> void: estado["proxima"].append(id))
	p.cena_terminada.connect(func(_pulada: bool) -> void: estado["terminou"] = int(estado["terminou"]) + 1)
	p.controle_devolvido.connect(func() -> void: estado["controle"] = int(estado["controle"]) + 1)
	var t := 0.0
	while t < segundos:
		p.avancar(0.05)
		t += 0.05
	var r := {"eventos": eventos, "mundo": p.mundo(), "estado": estado, "player": p}
	return r


func _cena_fim(passos: Array) -> Dictionary:
	return {"id": "t11b_cena", "version": 1, "milestone": "t11b_marco", "once": true, "blocking": true, "register": "espetaculo", "max_seconds": 60,
		"trigger": {"event": "fight_won", "requires": {"opponent": "opp_final_john"}}, "grants": [],
		"stage": {"view": "room", "location": "dojo", "window": [0, 0, 640, 360]}, "actors": {}, "lines": {}, "steps": passos, "reactions": [], "end_state": {}}


func _teste_passos_do_player() -> void:
	var cena := _cena_fim([
		{"type": "wait", "seconds": 0.5},
		{"type": "stage_cut", "view": "room", "location": "garage", "camera": {"scale": 2, "rect": [172, 48, 192, 136]}},
		{"type": "photo", "id": "final_photo", "wall": "garage", "slot": "garage_final_photo_spot", "subjects": ["current_player", "first_fighter_old"]},
		{"type": "wait", "seconds": 1.0},
		{"type": "paper_wipe", "dir": "in", "seconds": 0.8},
		{"type": "credits", "seconds": 2.0, "lines": [{"key": "credits_name_1", "at": 0.0, "seconds": 1.0}]},
		{"type": "next_scene", "scene": "creditos"},
		{"type": "return_control"}])
	var r := _tocar_cena(cena, 8.0)
	var tipos := []
	for ev in r.eventos:
		tipos.append(str(ev.tipo))
	for t in ["stage_cut", "photo", "paper_wipe", "credits"]:
		checar(t in tipos, "player: evento %s chegou à interface" % t)
	var m: Dictionary = r.mundo
	checar_igual([str(m.vista), str(m.local), int(m.camera.scale)], ["room", "garage", 2], "stage_cut: vista, local e câmera 2x")
	checar_igual(str(m.papel), "in", "paper_wipe: o papel come a cor")
	checar(m.fotos.has("final_photo") and str(m.fotos.final_photo.slot) == "garage_final_photo_spot", "photo: a foto presa no ponto")
	checar(bool(m.creditos), "credits: o fio dos créditos está tocando")
	checar_igual(r.estado.proxima, ["creditos"], "next_scene: pede a cena seguinte uma vez, no fim")
	checar_igual(r.estado.terminou, 1, "a cena terminou uma vez")
	var cred_ev := {}
	for ev in r.eventos:
		if str(ev.tipo) == "credits":
			cred_ev = ev
	checar(cred_ev.has("dados"), "o evento credits traz `dados` (vazio sem o jogo)")
	# duração: wait 0.5 + 1.0 + wipe 0.8 + credits 2.0 = 4.3 s presos
	var comp: Dictionary = (r.player as CenaPlayer).comp
	checar(absf(float(comp.duracao_presa) - 4.3) < 1.0e-6, "duração presa = 4,3 s (%s)" % str(comp.duracao_presa))
	(r.player as CenaPlayer).free()
	# pular uma cena que encadeia outra: pede a próxima, não devolve o controle
	var p2 := CenaPlayer.new(null, CenaDados.novo())
	p2.ler_teclado = false
	p2.automatico = false
	p2.cena = cena
	p2.comp = p2.dados.compilar(cena, {})
	p2._mundo = p2._mundo_inicial()
	p2.ativa = true
	var cont := [0]
	var pro := []
	p2.controle_devolvido.connect(func() -> void: cont[0] += 1)
	p2.proxima_cena.connect(func(id: String) -> void: pro.append(id))
	p2._aplicar_final()
	checar_igual(pro, ["creditos"], "pular: a próxima cena é pedida (uma vez)")
	checar_igual(cont[0], 0, "pular uma cena encadeada não devolve o controle")
	checar_igual(p2.proxima_da_cena(), "creditos", "proxima_da_cena()")
	p2.free()
	# a última da corrente devolve
	var ultima := _cena_fim([{"type": "wait", "seconds": 0.3}, {"type": "return_control"}])
	var p3 := CenaPlayer.new(null, CenaDados.novo())
	p3.ler_teclado = false
	p3.automatico = false
	p3.cena = ultima
	p3.comp = p3.dados.compilar(ultima, {})
	p3._mundo = p3._mundo_inicial()
	p3.ativa = true
	var cont3 := [0]
	p3.controle_devolvido.connect(func() -> void: cont3[0] += 1)
	p3._aplicar_final()
	checar_igual(cont3[0], 1, "pular a última cena devolve o controle")
	p3.free()


func _teste_validador_e_sons() -> void:
	var pasta := "user://test/f11b_cenas/"
	DirAccess.make_dir_recursive_absolute(pasta)
	var cena := _cena_fim([
		{"type": "stage_cut", "view": "room", "location": "garage", "camera": {"scale": 2, "rect": [172, 48, 192, 136]}},
		{"type": "sound", "id": "breath_old", "volume": 0.5},
		{"type": "sound", "id": "post_thud", "volume": 0.5},
		{"type": "sound", "id": "pencil_scratch", "volume": 0.5},
		{"type": "paper_wipe", "dir": "in", "seconds": 0.8},
		{"type": "credits", "seconds": 2.0},
		{"type": "next_scene", "scene": "creditos_que_ainda_nao_existe"},
		{"type": "return_control"}])
	var f := FileAccess.open(pasta + "t11b_cena.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(cena))
	f.close()
	var v := CenaValidador.novo()
	var rel: Dictionary = v.validar_caminho(pasta + "t11b_cena.json", "t11b_cena")
	checar_igual(rel.erros, [], "validador: passos novos e sons do gancho sem erro")
	var pend: String = str(rel.pendencias)
	for s in ["breath_old", "post_thud", "pencil_scratch"]:
		checar(FileAccess.file_exists("res://assets/sfx/%s.wav" % s) or pend.find(s) >= 0, "som %s: arquivo ou pendência registrada" % s)
	# erros: dir, view, next_scene para si mesma
	var ruim := _cena_fim([{"type": "paper_wipe", "dir": "cima", "seconds": 1.0}, {"type": "stage_cut", "view": "x", "location": ""},
		{"type": "next_scene", "scene": "t11b_cena"}, {"type": "credits", "seconds": 0}, {"type": "return_control"}])
	var f2 := FileAccess.open(pasta + "t11b_ruim.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(ruim))
	f2.close()
	ruim["id"] = "t11b_ruim"
	f2 = FileAccess.open(pasta + "t11b_ruim.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(ruim))
	f2.close()
	var rel2: Dictionary = v.validar_caminho(pasta + "t11b_ruim.json", "t11b_ruim")
	checar((rel2.erros as Array).size() >= 4, "validador: dir, view, location, next_scene e credits ruins são erros (%d)" % (rel2.erros as Array).size())
	# o texto do marco do menu continua valendo (parede_menu lê requires.milestone)
	var gs := _no_dojo("f11b_menu", 4)
	var antes: Array = gs.parede_menu()
	_vitoria(gs)
	checar(gs.parede_menu().size() >= antes.size(), "parede do menu: com o marco nada some")
	_liberar(gs)


# ---------------------------------------------------------------- cadeia natural e condição por tipo de vitória
func _tocar_real(id: String, ctx: Dictionary) -> Dictionary:
	var cena := CenaDados.carregar_cena(id)
	var r := _tocar_cena(cena, 40.0) if ctx.is_empty() else _tocar_com_ctx(cena, ctx)
	return r


func _tocar_com_ctx(cena: Dictionary, ctx: Dictionary) -> Dictionary:
	var p := CenaPlayer.new(null, CenaDados.novo())
	p.ler_teclado = false
	p.automatico = false
	p.cena = cena
	p.comp = p.dados.compilar(cena, ctx)
	p._mundo = p._mundo_inicial()
	p.ativa = true
	var eventos := []
	var estado := {"proxima": [], "controle": 0}
	p.evento.connect(func(ev: Dictionary) -> void: eventos.append(ev))
	p.proxima_cena.connect(func(id: String) -> void: estado["proxima"].append(id))
	p.controle_devolvido.connect(func() -> void: estado["controle"] = int(estado["controle"]) + 1)
	var t := 0.0
	while t < 40.0 and p.ativa:
		p.avancar(0.05)
		t += 0.05
	return {"eventos": eventos, "estado": estado, "player": p}


func _teste_cadeia_e_tipos() -> void:
	# fim natural: vitoria_final -> creditos -> fim_epilogo; o controle volta uma vez, só na última
	var total := 0
	var id := "vitoria_final"
	var passos := []
	while id != "" and passos.size() < 5:
		var r := _tocar_real(id, {"final_kind": "ko"})
		passos.append(id)
		total += int(r.estado.controle)
		if id != "fim_epilogo":
			checar_igual(int(r.estado.controle), 0, "cadeia natural: %s não devolve o controle" % id)
		id = str(r.estado.proxima[0]) if not r.estado.proxima.is_empty() else ""
		(r.player as CenaPlayer).free()
	checar_igual(passos, ["vitoria_final", "creditos", "fim_epilogo"], "cadeia natural: as 3 cenas em ordem")
	checar_igual(total, 1, "cadeia natural: controle_devolvido sai 1 vez, no fim")
	# condição por tipo de vitória: poses do John e do discípulo
	var esperado := {
		"ko": {"first": ["ko_sit_hold", "ko_sit_look", "sit_reach", "rise_pulled", "handclasp"], "frames_offer": [0, 1]},
		"submission": {"first": ["ground_to_sit", "ko_sit_hold", "ko_sit_look", "sit_reach", "rise_pulled", "handclasp"], "frames_offer": [0, 1]},
		"points": {"first": ["stand_arms_low", "handclasp"], "frames_offer": [2, 2]}}
	for k in esperado:
		var r2 := _tocar_real("vitoria_final", {"final_kind": k})
		var poses := []
		var offer := []
		for ev in r2.eventos:
			if str(ev.tipo) == "pose" and str(ev.ator) == "first" and not (str(ev.anim) in poses):
				poses.append(str(ev.anim))
			if str(ev.tipo) == "pose" and str(ev.ator) == "player" and str(ev.anim) == "offer_hand":
				offer = [int(ev.frames[0]), int(ev.frames[1])]
		checar_igual(poses, esperado[k].first, "vitória %s: poses do John" % k)
		checar_igual(offer, esperado[k].frames_offer, "vitória %s: quadros da mão do discípulo" % k)
		checar(not ("pull_up" in str(r2.eventos)) or k != "points", "vitória %s: só levanta se não for pontos" % k)
		(r2.player as CenaPlayer).free()
	# o tipo da vitória vem do `finish` e fica na ficha (campo opcional do save)
	var gs := _no_dojo("f11b_tipo", 8)
	checar_igual(gs._ultima.tipo_da_vitoria({"finish": "submission"}), "submission", "tipo: finalização")
	checar_igual(gs._ultima.tipo_da_vitoria({"finish": "points"}), "points", "tipo: pontos")
	checar_igual(gs._ultima.tipo_da_vitoria({"finish": "knockout"}), "ko", "tipo: K.O.")
	checar_igual(gs.final_tipo_vitoria(), "ko", "sem ficha: ko")
	_liberar(gs)
	var g5 := _no_dojo("f11b_tipo2", 8)
	_vitoria(g5)
	g5.permanente["final_john"]["win_kind"] = "points"
	g5.salvar()
	_liberar(g5)
	var g6: Node = GameStateScript.new()
	g6.inicializar("user://test/f11b_tipo2/", "res://data/config.json")
	g6.autosave_ativo = false
	checar_igual(g6.final_tipo_vitoria(), "points", "save: o tipo da vitória volta")
	_liberar(g6)
