extends "res://tests/test_base.gd"
## QA P2c, critério 4: 3 saves antigos (gerados pelo código da main, com a Panfletagem) abrem na Demonstração sem perder nada;
## saves sujos (open/last/streak/offered/minigames_played com tipos errados) não quebram.
## Os saves antigos vêm de user://test/qa_old_N e do esperado em user://test/esperado_antigos.json (feitos por
## o script do QA rodando NA MAIN). Se não existirem, o teste avisa e pula essa parte.
const GS := preload("res://scripts/game_state.gd")


func _copiar(origem: String, nome: String) -> String:
	var pasta := pasta_limpa(nome)
	for f in DirAccess.get_files_at(origem):
		DirAccess.copy_absolute(origem.path_join(f), pasta.path_join(f))
	return pasta


func _abrir(pasta: String) -> Node:
	var g: Node = GS.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	return g


func _soltar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _andar(g: Node, s: float) -> void:
	for i in int(round(s / 0.1)):
		g.tick(0.1)
		g._balao = {}


func rodar_testes() -> void:
	_antigos()
	_sujos()


func _antigos() -> void:
	var f := FileAccess.open("user://test/esperado_antigos.json", FileAccess.READ)
	if f == null:
		checar(false, "faltou user://test/esperado_antigos.json (rode o script da main)")
		return
	var esp: Dictionary = JSON.parse_string(f.get_as_text())
	for nome in ["qa_old_1", "qa_old_2", "qa_old_3"]:
		var e: Dictionary = esp[nome]
		var pasta := _copiar("user://test/" + nome, nome + "_w")
		var g := _abrir(pasta)
		checar_igual(g.fama, int(e.fama), nome + ": FAMA igual")
		checar_igual(g.indice_escada, int(e.escada), nome + ": nível (escada) igual")
		checar_igual(int(g.permanente.get("career_number", 1)), int(e.camp), nome + ": campanha igual")
		checar_igual(g.marco("black_cat_rumor_heard"), bool(e.pista), nome + ": marco da pista igual")
		checar_igual(g.arte_id, str(e.arte), nome + ": arte igual")
		var esperado_open := "demo" if str(e.open) == "flyers" else str(e.open)
		var esperado_last := "demo" if str(e.last) == "flyers" else str(e.last)
		checar_igual(str(g.convite.open), esperado_open, nome + ": open migrado")
		checar_igual(str(g.convite.last), esperado_last, nome + ": last migrado")
		checar(g.convite.streak >= 0 and g.convite.streak <= 2 and g.convite.offered == 0, nome + ": streak/offered padrão")
		checar(not g.permanente.has("minigames_played"), nome + ": minigames_played não inventado")
		checar(g.treino_fora == "" and g.sala_ativa(), nome + ": abre na sala")
		# o balão aberto vira o da Demonstração e dá para jogar tudo
		_andar(g, 5.0)
		if g.convite_visivel() != "":
			checar_igual(g.convite_visivel(), "demo", nome + ": balão aberto é da Demonstração")
		else:
			# o balão não estava aberto: espera o próximo sem erro
			var visto := false
			for i in 30000:
				g.tick(0.1)
				g._balao = {}
				if g.convite_visivel() != "":
					visto = true
					break
			checar(visto, nome + ": o próximo convite chega")
		var kind: String = g.convite_visivel()
		if kind == "spar":
			g.convite["open"] = "demo"
		var info: Dictionary = g.convite_ir()
		checar(info.get("kind", "") == "demo", nome + ": IR leva à Demonstração")
		var rumor_devido := (int(e.camp) >= 2) and not bool(e.pista) and int(g.escola.get("first_fighter_campaign", 0)) >= 0
		checar(not (bool(e.pista) and bool(info.get("rumor_crowd", false))), nome + ": quem já ouviu a pista não ouve de novo")
		var j: DemoLogica = g.treino_jogo()
		checar(j != null, nome + ": DemoLogica criada")
		var fama0: int = g.fama
		j.acertos = 5
		var p: Dictionary = g.treino_concluir()
		checar(p.kind == "demo" and p.fama >= 1 and g.fama == fama0 + int(p.fama), nome + ": prêmio aplicado, FAMA soma (%d -> %d)" % [fama0, g.fama])
		g.treino_voltar()
		checar_igual(g.partidas_jogadas("demo"), 1, nome + ": 1 partida contada")
		g.salvar()
		_soltar(g)
		var h := _abrir(pasta)
		checar(h.fama == fama0 + int(p.fama) and h.partidas_jogadas("demo") == 1, nome + ": recarregado mantém FAMA e partidas")
		_andar(h, 600.0)
		checar(h.sala_ativa(), nome + ": 10 min de jogo depois sem problema")
		_soltar(h)


# Muda o save em disco (JSON) com `mut` e abre. Devolve o Node.
func _sujar(nome: String, mut: Callable) -> Node:
	var pasta := _copiar("user://test/qa_old_3", nome)
	var caminho := pasta.path_join("save.json")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	mut.call(d)
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.remove_absolute(pasta.path_join("save.json.bak"))
	return _abrir(pasta)


func _confere(g: Node, nome: String) -> void:
	var c: Dictionary = g.convite
	checar(str(c.open) in ["", "spar", "demo"] and str(c.last) in ["", "spar", "demo"], nome + ": open/last válidos (%s/%s)" % [c.open, c.last])
	checar(typeof(c.streak) == TYPE_INT and c.streak >= 0 and c.streak <= 2, nome + ": streak em 0..2 (%s)" % str(c.streak))
	checar(typeof(c.offered) == TYPE_INT and c.offered >= 0, nome + ": offered >= 0 (%s)" % str(c.offered))
	var mp = g.permanente.get("minigames_played", {})
	var ok := mp is Dictionary
	if ok:
		for k in mp:
			ok = ok and (k in ["spar", "demo"]) and typeof(mp[k]) == TYPE_INT and mp[k] >= 0
	checar(ok, nome + ": minigames_played limpo %s" % str(mp))
	checar(g.partidas_jogadas("demo") >= 0, nome + ": partidas_jogadas >= 0")
	# anda 15 minutos com convites de verdade (sem erro) e joga um
	var visto := false
	for i in 9000:
		g.tick(0.1)
		g._balao = {}
		if not visto and g.convite_visivel() != "":
			visto = true
			var info: Dictionary = g.convite_ir()
			checar(info.has("kind"), nome + ": IR funciona depois do save sujo")
			g.treino_jogo().apertar()
			g.treino_concluir()
			g.treino_voltar()
	checar(visto, nome + ": convite chega depois do save sujo")
	g.salvar()


func _sujos() -> void:
	var casos := {
		"open_num": func(d): d.state.career.training_invite["open"] = 5,
		"open_arr": func(d): d.state.career.training_invite["open"] = ["demo"],
		"open_dict": func(d): d.state.career.training_invite["open"] = {"a": 1},
		"open_null": func(d): d.state.career.training_invite["open"] = null,
		"open_maius": func(d): d.state.career.training_invite["open"] = "DEMO",
		"open_flyers": func(d): d.state.career.training_invite["open"] = "flyers",
		"last_num": func(d): d.state.career.training_invite["last"] = 3.5,
		"last_arr": func(d): d.state.career.training_invite["last"] = [],
		"streak_neg": func(d): d.state.career.training_invite["streak"] = -5,
		"streak_grande": func(d): d.state.career.training_invite["streak"] = 1.0e30,
		"streak_txt": func(d): d.state.career.training_invite["streak"] = "2",
		"streak_null": func(d): d.state.career.training_invite["streak"] = null,
		"streak_bool": func(d): d.state.career.training_invite["streak"] = true,
		"streak_frac": func(d): d.state.career.training_invite["streak"] = 1.7,
		"streak_arr": func(d): d.state.career.training_invite["streak"] = [1],
		"offered_neg": func(d): d.state.career.training_invite["offered"] = -9,
		"offered_grande": func(d): d.state.career.training_invite["offered"] = 1.0e30,
		"offered_txt": func(d): d.state.career.training_invite["offered"] = "x",
		"offered_frac": func(d): d.state.career.training_invite["offered"] = 3.5,
		"offered_dict": func(d): d.state.career.training_invite["offered"] = {},
		"mp_neg": func(d): d.state.permanent["minigames_played"] = {"demo": -5, "spar": -1},
		"mp_txt": func(d): d.state.permanent["minigames_played"] = {"demo": "muitas"},
		"mp_grande": func(d): d.state.permanent["minigames_played"] = {"demo": 1.0e30},
		"mp_frac": func(d): d.state.permanent["minigames_played"] = {"demo": 2.5},
		"mp_str": func(d): d.state.permanent["minigames_played"] = "texto",
		"mp_arr": func(d): d.state.permanent["minigames_played"] = [1, 2],
		"mp_null": func(d): d.state.permanent["minigames_played"] = null,
		"mp_flyers": func(d): d.state.permanent["minigames_played"] = {"flyers": 4, "demo": 3},
		"mp_vazio": func(d): d.state.permanent["minigames_played"] = {},
		"mp_null_val": func(d): d.state.permanent["minigames_played"] = {"demo": null, "spar": [1]},
		"invite_str": func(d): d.state.career["training_invite"] = "oi",
		"invite_arr": func(d): d.state.career["training_invite"] = [],
		"invite_null": func(d): d.state.career["training_invite"] = null,
		"tudo_junto": func(d): (d.state.career.training_invite.merge({"open": 7, "last": {}, "streak": "a", "offered": [], "room_s": -3, "next_at": "q", "warm": "sim"}, true)),
	}
	for nome in casos:
		var g := await _sujar("qa_sujo_" + nome, casos[nome])
		if g.fama < 0:
			checar(false, nome + ": não abriu")
			continue
		checar(g.fama >= 0, "sujo[%s]: abriu (fama %d)" % [nome, g.fama])
		_confere(g, "sujo[%s]" % nome)
		_soltar(g)
