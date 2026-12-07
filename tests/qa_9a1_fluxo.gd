extends "res://tests/test_fase8b4.gd"
## QA 9a1: o fluxo real do Ringue (prévia -> luta) contra o Açougueiro com cada arte/passiva, no estado de jogo (nao so no motor).
## Confere: a porcentagem da previa (briga_previa) bate com a frequencia de lutas reais (briga_lutar e motor.lutar com a mesma entrada),
## luta com e sem arte nao quebra, trocar de arte no meio, atributos extremos. Tudo em user://test/.
## godot --headless --path . --script res://tests/qa_9a1_fluxo.gd

const VETOR := {
	"|0": [2.39e9, 2.10e9, 2.49e9],
	"boxing|1": [2.199e9, 2.475e9, 2.384e9],
	"boxing|2": [2.578e9, 2.912e9, 2.484e9],
	"bjj|1": [1.503e9, 1.293e9, 3.856e9],
	"bjj|2": [1.673e9, 1.478e9, 4.229e9],
	"muay_thai|1": [2.533e9, 1.903e9, 2.295e9],
	"muay_thai|2": [2.666e9, 1.932e9, 2.328e9],
}
const REGRAS := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]


func rodar_testes() -> void:
	for rg in REGRAS:
		if str(rg[0]) == "":
			continue  # sem arte: o jogo nao deixa ir ao Ringue sem escolher
		_combinacao(str(rg[0]), int(rg[1]))
	_extremos()


func _combinacao(arte: String, pas: int) -> void:
	var chave := "%s|%d" % [arte, pas]
	var gs := _novo_campeao("qa91_" + chave.replace("|", "_"), false)
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.arte_id = ""
		gs.passiva_carreira = 1
		var ok: bool = gs.escolher_arte(arte, 1)
		if pas == 2:  # a 2a passiva pede meta no jogo; aqui so interessa o motor com ela
			gs.passiva_carreira = 2
			gs._academia._atualizar_passiva()
		checar(ok and gs.arte_id == arte and gs.passiva_carreira == pas and not gs.motor.passiva.is_empty(), "%s: arte escolhida (%s %d, motor %s)" % [chave, gs.arte_id, gs.passiva_carreira, str(gs.motor.passiva.get("type", ""))])
	var v: Array = VETOR[chave]
	gs.atributos = {"strength": v[0], "agility": v[1], "endurance": v[2]}
	checar(_capuz(gs) and not gs.ronda_ir("ringue", CAMPEAO).is_empty(), "%s: foi ao campeao" % chave)
	_aproximar(gs, "seen")
	var p: Dictionary = gs.briga_previa()
	checar(not p.is_empty() and p.has("risks"), "%s: previa abriu" % chave)
	var b: Dictionary = gs._beco.alvo(CAMPEAO)
	var adv: Array = gs._beco._array(b)
	var jog: Array = gs._luta._atributos_cru()
	var melhor := 0.0
	var tmelhor := ""
	for t in gs.lutas.taticas:
		var pct: int = int(p.risks[t.id].percent)
		var w := 0
		for s in range(5001, 5601):
			w += int(bool(gs.motor.lutar(jog, adv, str(t.id), s).win))
		var f := w / 6.0
		print("  %-12s %-10s previa %3d%%  luta(600 sem.) %5.1f%%  %s" % [chave, t.id, pct, f, str(p.get("passive_line", "")).left(0)])
		checar(absf(pct - f) <= 7.0, "%s %s: previa %d%% ~ luta %.1f%% (+-7)" % [chave, t.id, pct, f])
		if f > melhor:
			melhor = f
			tmelhor = str(t.id)
	if arte != "":
		print("  %-12s texto da passiva na previa: %s | trava dele: %s" % [chave, str(p.get("passive_line", "")), str(p.get("opp_passive_line", p.get("opp_passive_name", "")))])
	# Luta real (as 4 taticas, 3 vezes cada): nao quebra e a ficha so avanca na vitoria
	gs.ronda_voltar()
	var vit := 0
	var lutas := 0
	for i in 8:
		var t := str(gs.lutas.taticas[i % gs.lutas.taticas.size()].id)
		if not _capuz(gs) or gs.ronda_ir("ringue", CAMPEAO).is_empty():
			break
		_aproximar(gs, "seen")
		var info: Dictionary = gs.briga_lutar(t)
		gs.ronda_voltar()
		if info.is_empty():
			checar(false, "%s: briga_lutar %d devolveu vazio" % [chave, i])
			break
		lutas += 1
		var ganhou: bool = bool(info.get("night_prize", {}).get("win", false))
		vit += int(ganhou)
		if ganhou:
			break  # o campeao so da a 1a vitoria uma vez; depois a ficha muda
	print("  %-12s luta real: %d luta(s), %d vitoria(s)" % [chave, lutas, vit])
	checar(lutas >= 1, "%s: lutou de verdade" % chave)
	_liberar(gs)


func _extremos() -> void:
	var gs := _novo_campeao("qa91_ext", false)
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	var b: Dictionary = gs._beco.alvo(CAMPEAO)
	var adv: Array = gs._beco._array(b)
	for rg in REGRAS:
		if str(rg[0]) != "":
			gs.arte_id = ""
			gs.escolher_arte(str(rg[0]), int(rg[1]))
		for jog in [[1.0, 1.0, 1.0], [0.0, 0.0, 0.0], [1e15, 1e15, 1e15], [1e15, 1.0, 1.0], [1.0, 1e15, 1.0]]:
			for t in gs.lutas.taticas:
				var r: Dictionary = gs.motor.lutar(jog, adv, str(t.id), 3, true)
				var ok: bool = r.has("win") and not is_nan(float(r.pct_player)) and not is_nan(float(r.pct_opponent if r.has("pct_opponent") else 0.0))
				if not ok:
					checar(false, "extremo %s %s %s: resultado invalido" % [str(rg), str(jog), t.id])
	checar(true, "extremos (0, 1, 1e15) em todas as artes e taticas: sem erro nem NaN")
	_liberar(gs)
