extends "res://tests/test_base.gd"
## QA 10f1: o CHUTE RODADO (Muay Thai, marcas cheias) no dojo: rasga ou nao? Design diz "RODADO sem critico: nunca".
const GameStateScript := preload("res://scripts/game_state.gd")

func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("qa10f1_rodado"), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte("muay_thai", 1)
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.dinheiro = 1.0e6
	gs.fight_day = -1
	checar(gs.mudar(), "no dojo")
	var ev := []
	gs.dojo_rasgo.connect(func(i: Dictionary) -> void: ev.append(i))
	var textos := []
	gs.clicou.connect(func(_g: float, c: bool, _a: String, _b: String, t: String) -> void: textos.append([c, t]))
	var achou_rodado := false
	for foco in gs.dados.aparelhos_arte:
		gs.foco = str(foco.id)
		gs._aparelhos._trunfo_conferir()
		if gs._aparelhos.rodado_pronto() or str(gs._aparelhos._perk(gs.foco).get("type", "")) == "marks":
			gs.marcas = int(gs._aparelhos._perk(gs.foco).marks_max)
			var antes := ev.size()
			gs.rng.seed = 1
			var info: Dictionary = gs.clicar()
			print("  aparelho %s: rodado=%s critico=%s rasgos novos=%d" % [gs.foco, str(info.get("rodado")), str(info.get("critico")), ev.size() - antes])
			if bool(info.get("rodado", false)):
				achou_rodado = true
				checar(ev.size() - antes == (1 if bool(info.get("critico_real", false)) else 0), "CHUTE RODADO so rasga se o critico foi sorteado de verdade")
	checar(achou_rodado, "encontrei um CHUTE RODADO para testar")
	gs.aguardar_motivo()
	gs.free()
