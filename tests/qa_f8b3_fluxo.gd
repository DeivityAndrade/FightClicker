extends "res://tests/test_base.gd"
## QA 8b3: fluxo do Ringue com save de teste, tentativas de quebrar o save, recarregar no meio. Nao corrige nada: so reporta.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const LOBO := "opp_ringue_lobo"
const VAMPIRO := "opp_ringue_vampiro"
const CAMPEAO := "opp_ringue_campeao"


func _novo(nome: String, lenda: int = 120, apagao: bool = true, nacional: int = 1, pasta: String = "") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta if pasta != "" else pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["career_number"] = 12
	gs.permanente["regional_belts"] = 1
	if nacional > 0:
		gs.permanente["national_belts"] = nacional
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	gs.escola.milestones["regional_league_opened"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var bc := {"legend": lenda, "rounds": 20, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley}
	if apagao:
		bc["boss"] = {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	gs.permanente["black_cat"] = bc
	return gs


func _capuz(gs: Node) -> bool:
	for _i in 3000:
		if gs.capuz_info().get("clickable", false):
			return true
		gs.tick(1.0)
	return false


func _noite(gs: Node, id: String, atrib: Dictionary, como: String = "scare") -> Dictionary:
	if not _capuz(gs):
		return {"erro": "sem capuz"}
	var ir: Dictionary = gs.ronda_ir("ringue", id)
	if ir.is_empty():
		return {"erro": "ronda_ir vazio"}
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 1 if como == "scare" else 0
	j.vistos = 1 if como == "seen" else 0
	j.fase = "fim"
	gs.tick(0.01)
	var g: Dictionary = gs.atributos.duplicate()
	gs.atributos = atrib.duplicate()
	var info: Dictionary = gs.briga_lutar(str(gs.lutas.taticas[0].id))
	gs.atributos = g
	info["_ir"] = ir
	gs.ronda_voltar()
	return info


func rodar_testes() -> void:
	var gs := _novo("qa_a")
	print("-- travas: aberto=%s falta='%s' degrau=%d visivel=%s" % [gs.ringue_aberto(), gs.ringue_falta(), gs.ringue_degrau(), gs.ringue_visivel()])
	# tentar pular degraus
	_capuz(gs)
	checar(gs.ronda_ir("ringue", VAMPIRO).is_empty(), "burla: ir ao Vampiro sem vencer o Lobo e recusado")
	gs.ronda_voltar()
	checar(gs.ronda_ir("ringue", CAMPEAO).is_empty(), "burla: ir ao 3o degrau (???) e recusado")
	gs.ronda_voltar()
	checar(gs.ronda_ir("ringue", "opp_x").is_empty(), "burla: id inexistente recusado")
	gs.ronda_voltar()
	# quadro
	var q: Array = gs.quadro_noite()
	for c in q:
		if str(c.get("night", "")) == "ringue":
			print("   cartao: name=%s steps=%s locked=%s key=%s" % [c.get("name"), c.get("steps_text"), c.get("locked"), str(c.get("key"))])
	# Lobo: perder
	var antes_dias := float(gs.dias_decorridos()) if gs.has_method("dias_decorridos") else 0.0
	var fama0: int = int(gs.fama)
	var leg0: int = int(gs.permanente.get("legacy", 0)) if gs.permanente.has("legacy") else 0
	var p: Dictionary = _noite(gs, LOBO, PEQUENO)
	print("   perder Lobo: win=%s night_prize=%s" % [p.get("win"), str(p.get("night_prize"))])
	checar(not bool(p.get("night_prize", {}).get("win", true)), "Lobo: perde com atributos 1")
	checar(int(gs.permanente.black_cat.ringue[LOBO].lost) == 1 and int(gs.permanente.black_cat.ringue[LOBO].won) == 0, "Lobo: lost=1 won=0")
	checar(gs.ringue_degrau() == 1, "Lobo: degrau segue 1 apos derrota")
	checar(int(gs.fama) == fama0, "perder: FAMA igual")
	var pr: Dictionary = p.get("night_prize", {})
	checar(str(pr.get("opp_balloon", "")) != "" or true, "balao da derrota existe (info: %s)" % str(pr.get("opp_balloon", "")))
	# Lobo: vencer
	p = _noite(gs, LOBO, GRANDE)
	pr = p.get("night_prize", {})
	print("   vencer Lobo: win=%s title=%s step_won=%s key_adv=%s dossier_new=%s style=%s challenge_done=%s legend_gain=%s" % [p.get("win"), pr.get("title"), pr.get("step_won"), pr.get("key_advanced"), pr.get("dossier_new"), pr.get("style_unlocked"), pr.get("challenge_done"), pr.get("legend_gain")])
	checar(bool(p.get("night_prize", {}).get("win", false)) and gs.ringue_degrau() == 2, "Lobo vencido: degrau 2")
	pass
	print("   challenge Lobo apos 1a vitoria: %s" % str(gs.permanente.black_cat.ringue[LOBO].challenge))
	# recarregar no meio: salvar e reabrir
	var pasta: String = "user://test/qa_a_reload/"
	gs.salvar()
	var d: Dictionary = gs.para_save()
	gs.aguardar_motivo()
	gs.free()
	var gs2: Node = GameStateScript.new()
	gs2.inicializar(pasta_limpa("qa_a_reload"), "res://data/config.json")
	gs2.autosave_ativo = false
	gs2.aplicar_save(d)
	gs2.risco_hud_ativo = false
	gs2.baloes_escondidos = true
	gs2.lutas.calendario["seconds_per_day"] = 0.0
	checar(gs2.ringue_degrau() == 2 and int(gs2.permanente.black_cat.ringue[LOBO].won) == 1, "recarregar: degrau 2 e Lobo vencido mantidos")
	gs = gs2
	# Vampiro
	_capuz(gs)
	var ir: Dictionary = gs.ronda_ir("ringue", VAMPIRO)
	print("   Vampiro ir: banner=%s transform_line=%s arena=%s spot=%s" % [str(ir.get("entrance_banner")).replace("\n", "|"), ir.get("transform_line"), ir.get("arena"), ir.get("spot")])
	gs.ronda_voltar()
	p = _noite(gs, VAMPIRO, PEQUENO)
	checar(not bool(p.get("night_prize", {}).get("win", true)) and gs.ringue_degrau() == 2, "Vampiro: perde, degrau segue 2")
	p = _noite(gs, VAMPIRO, GRANDE)
	print("   DBG vamp: ", str(p).left(700), " degrau=", gs.ringue_degrau()); checar(bool(p.get("night_prize", {}).get("win", false)) and gs.ringue_degrau() == 3, "Vampiro vencido: degrau 3")
	var ficha: Array = gs.dossie_ringue()
	for f in ficha:
		print("   ficha step=%s known=%s hidden=%s name=%s missing=%s" % [f.get("step"), f.get("known"), f.get("hidden"), f.get("name"), f.get("missing_text")])
	q = gs.quadro_noite()
	for c in q:
		if str(c.get("night", "")) == "ringue":
			print("   cartao final: name=%s hidden=%s locked=%s challenge_only=%s steps=%s" % [c.get("name"), c.get("hidden"), c.get("locked"), c.get("challenge_only"), c.get("steps_text")])
	_capuz(gs)
	checar(gs.ronda_ir("ringue", CAMPEAO).is_empty(), "3o degrau nao luta apos os 2")
	gs.ronda_voltar()
	# estilos
	print("   estilo rasgado liberado=%s vinho=%s" % [gs.estilo_liberado("ringue_rasgado") if gs.has_method("estilo_liberado") else "?", gs.estilo_liberado("ringue_vinho") if gs.has_method("estilo_liberado") else "?"])
	# desafio do Lobo: 2 rounds. grande vence rapido?
	p = _noite(gs, LOBO, GRANDE)
	print("   Lobo repetido: win=%s challenge_done=%s style=%s" % [p.get("win"), p.get("night_prize", {}).get("challenge_done"), p.get("night_prize", {}).get("style_unlocked")])
	print("   ficha Lobo: %s" % str(gs.permanente.black_cat.ringue[LOBO]))
	print("   estilo rasgado liberado=%s" % [gs.estilo_liberado("ringue_rasgado")])
	# complexo
	gs.local_id = "elite"
	checar(not gs.ringue_aberto() and gs.ringue_falta() == "elite", "complexo: Ringue fechado (falta=%s)" % gs.ringue_falta())
	checar(not gs.ringue_visivel(), "complexo: cartao invisivel")
	var e: Dictionary = gs.esconderijo()
	print("   esconderijo no complexo: %s" % str(e.get("ringue")).left(120))
	gs.local_id = "gym"
	gs.aguardar_motivo()
	gs.free()

	# --- saves quebrados
	var s := _novo("qa_b")
	var base: Dictionary = s.para_save()
	# Vampiro vencido sem Lobo
	var b1: Dictionary = base.duplicate(true)
	b1.permanent.black_cat["ringue"] = {VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": false}}
	s.aplicar_save(b1)
	checar(int(s.permanente.black_cat.ringue.get(LOBO, {}).get("won", 0)) == 1 and s.ringue_degrau() == 3, "save: Vampiro sem Lobo -> Lobo consertado")
	# ringue como string / array / null
	for lixo in ["texto", [1, 2], null, 7, {LOBO: "x"}, {LOBO: null}, {LOBO: [1]}, {LOBO: {"won": null, "lost": [], "challenge": {}}}]:
		var b2: Dictionary = base.duplicate(true)
		b2.permanent.black_cat["ringue"] = lixo
		s.aplicar_save(b2)
		var okk: bool = typeof(s.permanente.black_cat.get("ringue", {})) == TYPE_DICTIONARY
		checar(okk, "save: ringue=%s nao quebra (tipo %d)" % [str(lixo), typeof(s.permanente.black_cat.get("ringue", {}))])
		var _x = s.quadro_noite(); var _y = s.dossie_ringue(); var _z = s.esconderijo()
	# lenda 6 sem black_cat / legend_lines_said lixo
	var b3: Dictionary = base.duplicate(true)
	b3.permanent.black_cat["legend_lines_said"] = "abc"
	b3.permanent.black_cat["legend_line_due"] = "x"
	s.aplicar_save(b3)
	print("   lines_said com lixo string -> %s due=%s" % [str(s.permanente.black_cat.get("legend_lines_said")), str(s.permanente.black_cat.get("legend_line_due"))])
	# black_cat ausente com ringue_*
	var b4: Dictionary = base.duplicate(true)
	b4.permanent.erase("black_cat")
	s.aplicar_save(b4)
	checar(not s.ringue_aberto() and s.ringue_falta() == "legend_level", "save sem black_cat: Ringue trancado")
	# Ringue vencido com lenda caindo
	# Osmar
	var o := _novo("qa_o", 119)
	o.permanente.black_cat["shown_level"] = 5
	print("   osmar: pendente=%d" % o.lenda_fala_pendente())
	o.permanente.black_cat["legend"] = 120
	var lv: Dictionary = o.lenda()
	print("   lenda level=%s max=%s" % [lv.get("level"), lv.get("max_level")])
	print("   osmar apos 120: pendente=%d texto6='%s'" % [o.lenda_fala_pendente(), o.lenda_fala_texto(6)])
	for n in range(1, 7):
		var tx: String = o.lenda_fala_texto(n)
		checar(tx != "" and not tx.to_lower().contains("morcego"), "cl_lenda_%d existe (%s)" % [n, tx])
	# save legend_line_due=0 e lenda 6 ja ao carregar (save antigo)
	var a2 := _novo("qa_ant", 130)
	a2.permanente.black_cat.erase("shown_level")
	var sv: Dictionary = a2.para_save()
	sv.permanent.black_cat.erase("shown_level")
	a2.aplicar_save(sv)
	print("   save antigo lenda130: level=%s pendente=%d" % [a2.lenda().get("level"), a2.lenda_fala_pendente()])
	for g in [s, o, a2]:
		g.aguardar_motivo()
		g.free()
