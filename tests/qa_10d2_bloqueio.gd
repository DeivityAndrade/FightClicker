extends "res://tests/qa_10d2_extra.gd"
## QA 10d2: acha sementes em que a trava (NAO DOBRA! / TRAVOU!) acende (evento opp_block) contra A PRENSA, para conferir a tela em jogo.
func rodar_testes() -> void:
	dados = FightData.carregar()
	var gs := _novo("qa_bloq", true)
	var opp: Dictionary = gs.lutas.adversario(CIB)
	var adv: Array = gs._luta._array_adversario(opp)
	var tot_b := 0
	var sup_b := 0
	var lutas_b := 0
	for c in [["bjj", 1], ["boxing", 2]]:
		gs.arte_id = c[0]
		gs.passiva_carreira = c[1]
		gs._atualizar_passiva()
		for tat in ["aggressive", "defensive", "counter"]:
			var achou := 0
			for s in range(1, 400):
				var jog: Array = [adv[0], adv[1], adv[2]]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				var rr := RandomNumberGenerator.new()
				rr.seed = s
				var fs := int(rr.randi())
				var res: Dictionary = mu.lutar(jog, adv, tat, fs, true)
				var jm: Array = res.get("bear", {}).get("jams", [])
				var evs: Array = res.get("events", [])
				for e in evs:
					if bool(e.get("opp_block", false)):
						tot_b += 1
						for j in jm:
							if float(e.t) > float(j) - 1.9 and float(e.t) < float(j) + 1.9:
								sup_b += 1
								break
				var n := 0
				var t0 := -1.0
				for e in evs:
					if bool(e.get("opp_block", false)):
						n += 1
						if t0 < 0.0:
							t0 = float(e.t)
				if n > 0 and achou < 3:
					achou += 1
					print("BLOQUEIO arte=%s pas=%d tat=%s F=1.0 SEM=%d eventos=%d primeiro_em=%.2f win=%s t_end=%.2f" % [c[0], c[1], tat, s, n, t0, str(res.win), float(res.t_end)])
	print("BLOCOS total=%d suprimidos_pela_regua_do_EMPERROU=%d (%.0f%%)" % [tot_b, sup_b, 100.0 * sup_b / maxf(tot_b, 1)])
	_liberar(gs)
