extends "res://tests/test_base.gd"
## QA 9c2: a campanha que comeca no CENTRO (degrau 2) consegue passar do Tank para o Tonhao (opp_gym_1, location "gym")?
const GameStateScript := preload("res://scripts/game_state.gd")

func _com_nos(nome: String, nos: Array) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["skill_nodes"] = nos.duplicate()
	gs._carreira._reiniciar_campanha()
	gs.escolher_arte("boxing", 1)
	return gs

func rodar_testes() -> void:
	for nos in [["ctr_start_gym"], ["ctr_start_gym", "elt_start_center"]]:
		var gs := _com_nos("qa92_trava%d" % nos.size(), nos)
		var nome: String = "degrau %d (%s)" % [nos.size(), gs.local_id]
		gs.atributos = {"strength": 9.0e30, "agility": 9.0e30, "endurance": 9.0e30}
		# vence os 4 da garagem (location padrao: luta em qualquer local)
		for i in 4:
			gs.fight_day = -1
			var r: Dictionary = gs.lutar()
			checar(not r.is_empty(), "%s: luta %d (%s) comeca" % [nome, i, gs.proximo_adversario().get("id", "?")])
			gs.concluir_luta()
		var prox: Dictionary = gs.proximo_adversario()
		print("INFO %s: proximo = %s location=%s estado_escada=%s estado_mudanca=%s pode_lutar=%s" % [nome, prox.get("id"), prox.get("location"), gs.estado_escada(), gs.estado_mudanca(), gs.pode_lutar()])
		gs.dinheiro = 1.0e15
		gs.fight_day = -1
		var r2: Dictionary = gs.lutar()
		checar(gs.estado_escada() == "fight" or gs.estado_mudanca() == "ready", "%s: depois do Tank o jogador pode lutar ou mudar (escada=%s, mudar=%s)" % [nome, gs.estado_escada(), gs.estado_mudanca()])
		checar(not r2.is_empty(), "%s: lutar() contra %s funciona" % [nome, prox.get("id")])
		gs.aguardar_motivo()
		gs.free()
	_com_remendo_de_teste()


## Simula a correcao possivel (adversarios de "gym" liberados no centro) so no dado em memoria, para ver se o resto da escada anda no centro.
func _com_remendo_de_teste() -> void:
	var gs := _com_nos("qa92_trava_remendo", ["ctr_start_gym", "elt_start_center"])
	for o in gs.lutas.adversarios:
		if str(o.get("location", "")) == "gym":
			o["location"] = "center"
	gs.atributos = {"strength": 9.0e30, "agility": 9.0e30, "endurance": 9.0e30}
	var ids: Array = []
	for i in 40:
		gs.fight_day = -1
		if gs.estado_escada() == "move":
			gs.dinheiro = 1.0e15
			ids.append("MOVE?" + gs.estado_mudanca())
			if not gs.mudar():
				break
			continue
		if gs.estado_escada() == "end":
			ids.append("END")
			break
		var oid: String = str(gs.proximo_adversario().get("id", ""))
		var r: Dictionary = gs.lutar()
		if r.is_empty():
			ids.append("LUTAR_VAZIO:" + oid)
			break
		ids.append(oid)
		gs.concluir_luta()
		if not gs.fim.is_empty():
			ids.append("FIM")
			break
	print("INFO remendo (location gym -> center) escada no centro: ", ids, " local=", gs.local_id, " reg=", gs.cinturao_regional(), " nac=", gs.cinturao_nacional())
	gs.aguardar_motivo()
	gs.free()

