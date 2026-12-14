extends "res://tests/qa_10d2_extra.gd"
## 10d2 B1: mede em quantas lutas com jeito travado o aviso da trava (NÃO DOBRA!/TRAVOU!) aparece ao menos 1 vez, pela regua de `LutaCiborgue.aviso_trava`
## (so o espacamento: >= 1,2 s do aviso de trava anterior). A regua antiga entra para comparar (nenhum EMPERROU! a menos de 1,9 s).
func rodar_testes() -> void:
	dados = FightData.carregar()
	var gs := _novo("qa_regua", true)
	var opp: Dictionary = gs.lutas.adversario(CIB)
	var adv: Array = gs._luta._array_adversario(opp)
	var lutas := 0
	var ok_novo := 0
	var ok_velho := 0
	for c in [["bjj", 1], ["bjj", 2], ["boxing", 1], ["boxing", 2], ["muay_thai", 1], ["muay_thai", 2]]:
		gs.arte_id = c[0]
		gs.passiva_carreira = c[1]
		gs._atualizar_passiva()
		for tat in ["aggressive", "defensive", "counter"]:
			var l_c := 0
			var n_c := 0
			var v_c := 0
			for s in range(1, 200):
				var jog: Array = [adv[0], adv[1], adv[2]]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				var rr := RandomNumberGenerator.new()
				rr.seed = s
				var res: Dictionary = mu.lutar(jog, adv, tat, int(rr.randi()), true)
				var jm: Array = res.get("bear", {}).get("jams", [])
				var bl: Array = []
				for e in res.get("events", []):
					if bool(e.get("opp_block", false)):
						bl.append(float(e.t))
				if bl.is_empty():
					continue
				l_c += 1
				for tb2 in bl:
					for j2 in jm:
						if float(j2) > tb2 + 0.02 and float(j2) < tb2 + 0.6:
							print("JUNTO ", c, tat, s, tb2, j2)
				var ult := -100.0
				var novo := false
				for tb in bl:
					if tb - ult >= 1.2:
						ult = tb
						novo = true
				var velho := false
				var ult_v := -100.0
				for tb in bl:
					var perto2 := false
					for j in jm:
						if float(j) > tb and float(j) < tb + 1.9:
							perto2 = true
					if tb - ult_v >= 1.9 and not perto2:  # (so o espacamento e o EMPERROU!; o banner do jogador tambem tirava mais)
						ult_v = tb
						velho = true
				n_c += 1 if novo else 0
				v_c += 1 if velho else 0
			print("REGUA %s pas=%d %s: lutas com bloqueio=%d  novo=%d (%.0f%%)  antigo(sem banner)=%d (%.0f%%)" % [c[0], c[1], tat, l_c, n_c, 100.0 * n_c / maxf(l_c, 1), v_c, 100.0 * v_c / maxf(l_c, 1)])
			lutas += l_c
			ok_novo += n_c
			ok_velho += v_c
	print("REGUA TOTAL lutas com bloqueio=%d  aparece(novo)=%d (%.1f%%)  aparece(antigo, sem contar banner)=%d (%.1f%%)" % [lutas, ok_novo, 100.0 * ok_novo / maxf(lutas, 1), ok_velho, 100.0 * ok_velho / maxf(lutas, 1)])
	_liberar(gs)
