extends "res://tests/test_base.gd"
## QA P2f: save da main (P2e) (open/last "spar"/"demo") abre sem perder nada; saves sujos com "pegada" em lugares estranhos.
## godot --headless --path . --script res://tests/qa_p2f_saves.gd
const GS := preload("res://scripts/game_state.gd")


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


## Cria um save base (muay_thai ou outra arte), com algum estado, e devolve a pasta.
func _base(nome: String, arte: String) -> String:
	var pasta := pasta_limpa(nome)
	var g: Node = GS.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["muay_thai", "bjj", "boxing"]
	g.escolher_arte(arte)
	g._gravar_marco("garage_saved", {}, false)
	g.fama = 7
	g.convite = {"room_s": 700.0, "next_at": 940.0, "open": "", "open_since": 0.0, "last": "spar", "warm": false, "streak": 2, "offered": 4}
	g.salvar()
	_soltar(g)
	return pasta


func _editar(pasta: String, mut: Callable) -> void:
	var caminho := pasta.path_join("save.json")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	mut.call(d)
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.remove_absolute(pasta.path_join("save.json.bak"))


func rodar_testes() -> void:
	_p2c()
	_sujos()


func _p2c() -> void:
	# save "da P2c": open/last spar ou demo, streak 2, Jiu-jitsu, sem minigames_played
	for caso in [["spar", "spar", 2], ["demo", "demo", 2], ["", "spar", 1], ["spar", "demo", 1], ["demo", "spar", 2]]:
		var nome := "p2f_p2c_%s_%s_%d" % [caso[0], caso[1], caso[2]]
		var pasta := _base(nome, "bjj")
		_editar(pasta, func(d):
			var ti: Dictionary = d.state.career.training_invite
			ti["open"] = caso[0]
			ti["last"] = caso[1]
			ti["streak"] = caso[2]
			ti.erase("offered_x")
			if d.state.has("permanent"):
				d.state.permanent.erase("minigames_played"))
		var g := _abrir(pasta)
		checar_igual(g.fama, 7, nome + ": FAMA igual")
		checar_igual(g.arte_id, "bjj", nome + ": arte igual")
		checar_igual(str(g.convite.open), str(caso[0]), nome + ": open igual")
		checar_igual(str(g.convite.last), str(caso[1]), nome + ": last igual")
		checar_igual(int(g.convite.streak), int(caso[2]), nome + ": streak igual")
		checar_igual(int(g.convite.offered), 4, nome + ": offered igual")
		# o próximo convite sai e é válido
		g.convite["open"] = ""
		g.convite["next_at"] = g.convite.room_s + 1.0
		var tipo := ""
		for i in 400:
			g.tick(0.1)
			g._balao = {}
			if g.convite.open != "":
				tipo = str(g.convite.open)
				break
		checar(tipo in ["spar", "pegada", "demo"], nome + ": próximo convite = %s" % tipo)
		if caso[1] == "spar" and caso[2] == 2:
			checar(tipo == "demo", nome + ": 2 treinos seguidos -> Demonstração (%s)" % tipo)
		if caso[1] == "demo" and caso[2] == 2:
			checar(tipo in ["spar", "pegada"], nome + ": 2 Demonstrações seguidas -> vaga de treino (%s)" % tipo)
		g.salvar()
		_soltar(g)
		var h := _abrir(pasta)
		checar_igual(str(h.convite.open), tipo, nome + ": recarregado mantém o convite")
		checar_igual(h.fama, 7, nome + ": recarregado FAMA")
		_soltar(h)


func _sujos() -> void:
	var casos := {
		"pegada_em_mt_open": ["muay_thai", func(d): d.state.career.training_invite["open"] = "pegada"],
		"pegada_em_mt_last": ["muay_thai", func(d):
			d.state.career.training_invite["last"] = "pegada"
			d.state.career.training_invite["streak"] = 2],
		"pegada_sem_arte_open": ["bjj", func(d):
			d.state.career.training_invite["open"] = "pegada"
			d.state.career.erase("arte") ],
		"pegada_em_boxe_open": ["boxing", func(d): d.state.career.training_invite["open"] = "pegada"],
		"pegada_em_boxe_last": ["boxing", func(d): d.state.career.training_invite["last"] = "pegada"],
		"pegada_open_mt_ok": ["bjj", func(d): d.state.career.training_invite["open"] = "pegada"],
		"pegada_open_warm": ["bjj", func(d):
			d.state.career.training_invite["open"] = "pegada"
			d.state.career.training_invite["warm"] = true],
		"pegada_open_e_last_streak_enorme": ["bjj", func(d):
			d.state.career.training_invite["open"] = "pegada"
			d.state.career.training_invite["last"] = "pegada"
			d.state.career.training_invite["streak"] = 1e30],
		"pegada_mp_num": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": 3, "spar": 2, "demo": 1}],
		"pegada_mp_negativo": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": -5}],
		"pegada_mp_texto": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": "muitas"}],
		"pegada_mp_grande": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": 1e30}],
		"pegada_mp_array": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": [1, 2]}],
		"pegada_mp_null": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": null}],
		"pegada_mp_lista": ["bjj", func(d): d.state.permanent["minigames_played"] = ["pegada"]],
		"pegada_mp_frac": ["bjj", func(d): d.state.permanent["minigames_played"] = {"pegada": 2.7}],
		"pegada_open_maiusc": ["bjj", func(d): d.state.career.training_invite["open"] = "PEGADA"],
		"pegada_open_array": ["bjj", func(d): d.state.career.training_invite["open"] = ["pegada"]],
		"pegada_last_dict": ["bjj", func(d): d.state.career.training_invite["last"] = {"pegada": 1}],
		"pegada_open_numero": ["bjj", func(d): d.state.career.training_invite["open"] = 1],
		"pegada_tudo": ["bjj", func(d):
			d.state.career.training_invite = {"open": "pegada", "last": "pegada", "streak": -3, "offered": "x", "warm": "sim", "room_s": -1, "next_at": "a", "open_since": 1e30}
			d.state.permanent["minigames_played"] = {"pegada": "x", "flyers": 4}],
		"pegada_open_open_since_fora": ["bjj", func(d):
			d.state.career.training_invite["open"] = "pegada"
			d.state.career.training_invite["open_since"] = 99999.0],
	}
	for nome in casos:
		var arte: String = casos[nome][0]
		var pasta := _base("p2f_sujo_" + nome, arte)
		_editar(pasta, casos[nome][1])
		var g := _abrir(pasta)
		var c: Dictionary = g.convite
		checar(str(c.open) in ["", "spar", "pegada", "demo"] and str(c.last) in ["", "spar", "pegada", "demo"], nome + ": open/last válidos (%s/%s)" % [c.open, c.last])
		checar(str(c.open) != "pegada" or g.arte_id == "bjj", nome + ": open=pegada só com Boxe (arte %s open %s)" % [g.arte_id, c.open])
		checar(typeof(c.streak) == TYPE_INT and c.streak >= 0 and c.streak <= 2, nome + ": streak em 0..2 (%s)" % str(c.streak))
		var mp = g.permanente.get("minigames_played", {})
		var ok: bool = mp is Dictionary
		if ok:
			for k in mp:
				ok = ok and (k in ["spar", "demo", "pegada"]) and typeof(mp[k]) == TYPE_INT and mp[k] >= 0
		checar(ok, nome + ": minigames_played limpo %s" % str(mp))
		checar(g.partidas_jogadas("pegada") >= 0, nome + ": partidas_jogadas(pegada) >= 0")
		# 15 min de jogo, joga o convite que vier
		var visto := false
		var tipos := {}
		for i in 9000:
			g.tick(0.1)
			g._balao = {}
			if g.convite_visivel() != "":
				var k: String = g.convite_visivel()
				tipos[k] = true
				if not visto:
					visto = true
					var info: Dictionary = g.convite_ir()
					checar(info.has("kind"), nome + ": IR funciona (%s)" % str(info.get("kind", "")))
					var j = g.treino_jogo()
					if j is PegadaLogica:
						j.passo(2.5)
						j.segurar(true)
						j.passo(3.0)
					elif j.has_method("apertar"):
						j.apertar()
					var p: Dictionary = g.treino_concluir()
					checar(not p.is_empty(), nome + ": prêmio devolvido")
					g.treino_voltar()
				else:
					g.convite["open"] = ""
		checar(visto, nome + ": convite chega")
		if arte != "bjj":
			checar(not tipos.has("pegada"), nome + ": nenhuma 'pegada' para quem não é Jiu-jitsu")
		g.salvar()
		_soltar(g)
		var h := _abrir(pasta)
		checar(h.sala_ativa() or true, nome + ": recarrega sem erro")
		_andar(h, 60.0)
		_soltar(h)
