extends "res://tests/qa_10d2_extra.gd"
## QA 10d2: acha sementes em que o JJ vence A PRENSA por finalizacao (tap_out) e por Por cima (ground_stop), para conferir a tela em jogo.
func rodar_testes() -> void:
	dados = FightData.carregar()
	var gs := _novo("qa_fim", true)
	var opp: Dictionary = gs.lutas.adversario(CIB)
	var adv: Array = gs._luta._array_adversario(opp)
	gs.arte_id = "bjj"
	gs.passiva_carreira = 1
	gs._atualizar_passiva()
	var cont := {}
	for tat in ["aggressive", "defensive", "counter"]:
		for f in [1.0, 1.2]:
			for s in range(1, 120):
				var jog: Array = [adv[0] * f, adv[1] * f, adv[2] * f]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				var rr := RandomNumberGenerator.new()
				rr.seed = s
				var res: Dictionary = mu.lutar(jog, adv, tat, int(rr.randi()), false)
				var k := "%s/%s" % [str(res.get("finish", "")), str(res.win)]
				cont[k] = int(cont.get(k, 0)) + 1
				if str(res.get("finish", "")) == "submission" and int(cont.get("print_sub", 0)) < 4:
					cont["print_sub"] = int(cont.get("print_sub", 0)) + 1
					print("SUB tat=%s F=%.1f SEM=%d t_end=%.2f" % [tat, f, s, float(res.t_end)])
	print("FINS ", cont)
	_liberar(gs)
