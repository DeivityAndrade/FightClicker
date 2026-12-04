extends "res://tests/test_base.gd"
const GS := preload("res://scripts/game_state.gd")


func rodar_testes() -> void:
	var gs: Node = GS.new()
	gs.inicializar(pasta_limpa("qa_volta"), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.pular_abertura()
	gs.permanente["career_number"] = 12
	gs.permanente["regional_belts"] = 1
	gs.permanente["national_belts"] = 1
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	gs.escola.milestones["regional_league_opened"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	gs.permanente["black_cat"] = {"legend": 120, "rounds": 20, "scares": 9, "shown_level": 6, "open_campaign": 3, "alley": alley,
		"boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}}
	var t := 0
	while t < 3000 and not gs.capuz_info().get("clickable", false):
		gs.tick(1.0)
		t += 1
	print("capuz 1o em %d s" % t)
	gs.ronda_ir("ringue", "opp_ringue_lobo")
	gs.ronda_jogo().sustos = 1
	gs.ronda_jogo().fase = "fim"
	gs.tick(0.01)
	gs.atributos = {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	var r: Dictionary = gs.briga_lutar(str(gs.lutas.taticas[0].id))
	gs.ronda_voltar()
	t = 0
	while t < 3000 and not gs.capuz_info().get("clickable", false):
		gs.tick(1.0)
		t += 1
	print("capuz volta apos derrota em %d s (lost=%s, win=%s)" % [t, str(gs.permanente.black_cat.ringue.opp_ringue_lobo.lost), str(r.night_prize.win)])
	gs.aguardar_motivo()
	gs.free()
