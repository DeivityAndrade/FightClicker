extends "res://tests/test_base.gd"
## QA 10e2 / D12: o JJ (bjj, as 2 passivas) contra o dono com o vetor mediano do design (15,6-16,9T / 9,5-10,2T / 37,8-40,7T) e com +/-15%:
## chance real (1000 sementes), passa da fase 1, duracao da tela (intro + f1 + troca 3 s + f2 + saida), lutas que passam de 30 s, cortes de duelo, almas.
const GameStateScript := preload("res://scripts/game_state.gd")
const DONO := "opp_sec_demonio"


func _mediana(a: Array) -> float:
	var b := a.duplicate()
	b.sort()
	return float(b[b.size() / 2]) if not b.is_empty() else -1.0


func _p(a: Array, q: float) -> float:
	var b := a.duplicate()
	b.sort()
	return float(b[mini(int(q * b.size()), b.size() - 1)]) if not b.is_empty() else -1.0


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("qa10e2_jj"), "res://data/config.json")
	gs.autosave_ativo = false
	gs.pular_abertura()
	var opp: Dictionary = gs.lutas.adversario(DONO)
	var adv: Array = gs._luta._array_adversario(opp)
	var intro: float = float(dados_combate().intro_seconds)
	var outro: float = float(dados_combate().outro_seconds)
	for arte in [["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["boxing", 1]]:
		gs.arte_id = arte[0]
		gs.passiva_carreira = arte[1]
		gs._atualizar_passiva()
		var vet: Array = [16.2e12, 9.8e12, 39.0e12] if arte[0] == "bjj" else ([32.0e12, 22.0e12, 15.0e12] if arte[0] == "muay_thai" else [24.5e12, 27.5e12, 14.4e12])
		for fator in [0.85, 1.0, 1.15]:
			for tat in ["aggressive", "defensive", "counter"]:
				var jog: Array = [vet[0] * fator, vet[1] * fator, vet[2] * fator]
				var vit := 0
				var p1 := 0
				var telas: Array = []
				var longas := 0
				var cortes := 0
				var n := 600
				for s in n:
					var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
					var r: Dictionary = mu.lutar(jog, adv, tat, 777 + s, true)
					if bool(r.win):
						vit += 1
					if (r.phases as Array).size() == 2:
						p1 += 1
					var soma := intro + outro
					for ri in r.phases:
						soma += float(ri.t_ko) if bool(ri.ko) else float(ri.t_end)
						cortes += (ri.bear.breaks as Array).size()
					if (r.phases as Array).size() == 2:
						soma += 3.0
					telas.append(soma)
					if soma > 30.0:
						longas += 1
				print("%s%d x%.2f %-10s: vence %5.1f%%  passa f1 %5.1f%%  tela med %.1f p90 %.1f max %.1f  >30s: %.1f%%  cortes/luta %.2f" % [arte[0], arte[1], fator, tat, 100.0 * vit / n, 100.0 * p1 / n,
					_mediana(telas), _p(telas, 0.9), (telas.max()), 100.0 * longas / n, float(cortes) / n])
	_volta(gs, adv)
	gs.free()


func dados_combate() -> Dictionary:
	return FightData.carregar().combate


## A alma que volta cedo demais para o fio da tela: atraso entre o agarrao (T) e o golpe seu que a devolve. A tela leva 0,3 s (fio de ida) + 0,12 s (faisca)
## para acender o relicario; se a volta chega antes, o relicario acende DEPOIS da volta e fica aceso ate o fim (bug visual).
func _volta(gs: Node, adv: Array) -> void:
	var atrasos: Array = []
	var cedo := 0
	var total := 0
	var com_alma := 0
	for arte in [["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["boxing", 1]]:
		gs.arte_id = arte[0]
		gs.passiva_carreira = arte[1]
		gs._atualizar_passiva()
		var vet: Array = [16.2e12, 9.8e12, 39.0e12] if arte[0] == "bjj" else ([32.0e12, 22.0e12, 15.0e12] if arte[0] == "muay_thai" else [24.5e12, 27.5e12, 14.4e12])
		for tat in ["aggressive", "defensive", "counter"]:
			for s in 300:
				var mu: Luta = gs._linhagem.motor_para(adv, tat, vet)
				var r: Dictionary = mu.lutar(vet, adv, tat, 31000 + s, true)
				if (r.phases as Array).size() < 2:
					continue
				var tem := false
				for a in r.phases[1].bear.souls:
					total += 1
					tem = true
					if float(a[3]) >= 0.0:
						var dt := float(a[3]) - float(a[0])
						atrasos.append(dt)
						if dt < 0.42:
							cedo += 1
				if tem:
					com_alma += 1
	print("ALMAS: %d no total, %d voltaram; atraso agarrao->volta: mediana %.2f s, minimo %.2f s; voltaram em menos de 0,42 s (relicario acende depois da volta): %d (%.1f%% das que voltaram)" % [total, atrasos.size(), _mediana(atrasos),
		(atrasos.min() if not atrasos.is_empty() else -1.0), cedo, 100.0 * cedo / maxf(atrasos.size(), 1)])
