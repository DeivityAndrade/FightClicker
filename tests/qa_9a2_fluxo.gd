extends "res://tests/test_base.gd"
## QA 9a2: tentar quebrar (save velho, NENHUMA, trocar tática, Açougueiro, nó comprado/não comprado).
const GS := preload("res://scripts/game_state.gd")
const ARTES := ["boxing", "bjj", "muay_thai"]
var gs: Node

func _novo(p: String) -> void:
	if gs != null:
		gs.free()
	gs = GS.new()
	gs.inicializar(pasta_limpa(p), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.permanente["arts_unlocked"] = ARTES.duplicate()
	gs.escola["roster"] = [
		{"campaign": 2, "kind": "disciple", "name": "ANA", "look": null, "end": "retire", "wins": 5, "art": "boxing"},
		{"campaign": 3, "kind": "disciple", "name": "BETO", "look": null, "end": "retire", "wins": 2, "art": "bjj"}]

func _nos(ids: Array) -> void:
	gs.permanente["skill_nodes"] = ids.duplicate()
	gs.nos_ativos_ids = ids.duplicate()
	gs._arvore._recalcular_bonus()
	gs._academia._atualizar_passiva()

func rodar_testes() -> void:
	# 1) sem o nó: nada aparece, escolher com segunda inválida falha sem mudar nada
	_novo("qa9a2_a")
	checar(not gs.segunda_arte_liberada() and gs.segundas_artes_para("muay_thai").is_empty(), "sem o nó: fileira não existe")
	checar(not gs.escolher_arte("muay_thai", 1, "boxing") and gs.arte_id == "", "sem o nó: 2ª arte forçada é recusada e nada muda")
	checar(gs.escolher_arte("muay_thai", 1) and gs.segunda_arte == "", "sem o nó: escolher normal funciona, sem 2ª arte")
	checar(not gs.mural().entries.is_empty() and not gs.mural().entries[0].has("teaches"), "sem o nó: mural sem 'teaches'")
	checar(gs.fala_mentor_pendente() == "", "sem 2ª arte: sem fala")
	# 2) com o nó: NENHUMA, auto, lista
	_novo("qa9a2_b")
	_nos(["lin_mentor"])
	var op: Array = gs.segundas_artes_para("muay_thai")
	checar(op.size() == 2 and not bool(op[0].selected) and not bool(op[1].selected), "com o nó: 2 opções, nenhuma marcada de início")
	checar(gs.segundas_artes_para("boxing").size() == 1, "boxe principal: só o bjj tem mentor (a própria arte fora)")
	checar(gs.escolher_arte("muay_thai", 1, "") and gs.segunda_arte == "" and str(gs.permanente.get("last_second_art", "x")) == "", "NENHUMA: segunda vazia e lembrada")
	checar(gs.fala_mentor_pendente() == "", "NENHUMA: sem fala")
	var j: Dictionary = gs.para_save()
	checar(not j.career.has("second_art"), "NENHUMA: save sem campo")
	gs.arte_id = ""
	checar(gs.escolher_arte("muay_thai", 1, "muay_thai") == false, "2ª igual à principal recusada")
	checar(gs.escolher_arte("muay_thai", 1, "xyz") == false, "2ª inexistente recusada")
	checar(gs.escolher_arte("muay_thai", 1, "boxing") and gs.segunda_arte == "boxing", "escolhe boxe como 2ª")
	checar(gs.fala_mentor_pendente() == "boxing", "fala pendente de boxe")
	var fm: Dictionary = gs.fala_mentor("boxing")
	checar(fm.lines.size() == 2 and "{" not in str(fm.lines[0].text) and "{" not in str(fm.lines[1].text), "fala: 2 balões, sem {} sobrando")
	for l in fm.lines:
		checar(str(l.text).length() <= 50, "balão <= 50 chars: " + str(l.text).replace("\n", "|"))
	gs.fala_mentor_dita("boxing")
	checar(gs.fala_mentor_pendente() == "", "fala dita some")
	# auto = última válida
	gs.arte_id = ""
	checar(gs.escolher_arte("muay_thai", 1) and gs.segunda_arte == "boxing", "auto lembra a última")
	gs.arte_id = ""
	checar(gs.escolher_arte("boxing", 1) and gs.segunda_arte == "", "auto com última inválida (boxe=principal) vira nenhuma")
	# 3) save velho v13 sem campos novos, roundtrip em disco
	var s: Dictionary = gs.para_save()
	s.career.erase("second_art"); s.permanent.erase("last_second_art")
	if s.career.get("fight") is Dictionary: s.career.fight.erase("plan_b")
	gs.aplicar_save(s)
	checar(gs.segunda_arte == "" and gs.motor_b == null, "save velho: abre sem 2ª arte")
	gs.arte_id = ""; gs.escolher_arte("bjj", 1, "boxing")
	gs.autosave_ativo = true
	checar(gs.salvar(), "salvar em disco")
	gs.carregar_save()
	checar(gs.segunda_arte == "boxing" and gs.motor_b != null, "roundtrip em disco mantém 2ª arte")
	gs.autosave_ativo = false
	# 4) tirar o nó depois de escolher: save carrega sem 2ª arte
	var s2: Dictionary = gs.para_save()
	s2.permanent.skill_nodes = []; s2.career.active_nodes = []
	gs.aplicar_save(s2)
	checar(gs.segunda_arte == "" and gs.motor_b == null, "nó removido: 2ª arte descartada")
	# 5) luta + trocar tática + Açougueiro
	_novo("qa9a2_c")
	_nos(["lin_mentor"])
	gs.escolher_arte("muay_thai", 1, "boxing")
	var ac: Dictionary = gs.lutas.adversario("opp_ringue_campeao") if not gs.lutas.adversario("opp_ringue_campeao").is_empty() else {}
	var campeao: Dictionary = {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao": campeao = f
	var adv := [campeao.strength, campeao.agility, campeao.endurance, campeao.passive]
	var info: Dictionary = gs.plano_b_info(adv)
	checar(bool(info.get("both_locked", false)), "Açougueiro: trava os dois jeitos")
	for t in gs.lutas.taticas:
		checar(gs.motor_para(adv, str(t.id), [1e9, 1e9, 1e9]) == gs.motor, "Açougueiro: motor principal em " + str(t.id))
	# sem arte principal boxe e 2ª bjj também
	gs.arte_id = "boxing"; gs.segunda_arte = "bjj"; gs._academia._atualizar_passiva()
	checar(bool(gs.plano_b_info(adv).get("both_locked", false)), "Açougueiro x boxe+bjj: trava os dois")
	# trocar de tática com luta pronta
	var opp: Dictionary = gs.proximo_adversario()
	checar(not opp.is_empty(), "há próximo adversário")
	gs.arte_id = "muay_thai"; gs.segunda_arte = "boxing"; gs._academia._atualizar_passiva()
	for t in gs.lutas.taticas:
		gs.definir_tatica(str(t.id))
		var pv: Dictionary = gs.previa()
		checar(not pv.is_empty() and (not pv.has("plan_b_tactics") or pv.plan_b_tactics.size() == gs.lutas.taticas.size()), "prévia com tática " + str(t.id))
		var r: Dictionary = gs.risco_tatica()
		checar(r.has("label"), "risco_tatica " + str(t.id))
	var inf: Dictionary = gs.lutar()
	checar(not inf.is_empty(), "lutar() devolve info")
	var antes := str(gs.luta_atual().get("tactic", ""))
	var outra := "aggressive" if gs.tatica != "aggressive" else "defensive"
	gs.definir_tatica(outra)
	var depois: Dictionary = gs.luta_atual()
	checar(str(depois.get("tactic", "")) == antes and bool(depois.get("plan_b", false)) == bool(inf.get("plan_b", false)), "trocar tática com luta gravada não muda a luta nem o plano B")
	gs.aguardar_motivo()
	var res: Dictionary = gs.concluir_luta()
	checar(not res.is_empty(), "concluir_luta ok")
	# 6) muitas escolhas seguidas
	for i in 200:
		gs.arte_id = ""
		var a: String = ARTES[i % 3]
		gs.escolher_arte(a, 1, ["", "auto", "boxing", "bjj", "muay_thai"][i % 5])
		if gs.segunda_arte == gs.arte_id and gs.segunda_arte != "":
			checar(false, "invariante 2a != principal i=%d" % i)
	# 7) região LINHAGEM aberta/fechada
	gs.permanente["national_belts"] = 0
	var m0: Dictionary = gs.arvore_mapa_info()
	var fechada := false
	for r in m0.regions:
		if str(r.get("id", "")) == "lineage": fechada = not bool(r.get("open", true))
	checar(fechada, "LINHAGEM fechada sem cinturão nacional")
	gs.permanente["national_belts"] = 1
	var m1: Dictionary = gs.arvore_mapa_info()
	var aberta := false
	for r in m1.regions:
		if str(r.get("id", "")) == "lineage": aberta = bool(r.get("open", false))
	checar(aberta, "LINHAGEM aberta com cinturão nacional")
	# comprar sem dinheiro
	gs.permanente["legacy_total"] = 0
	_nos([])
	checar(not gs.comprar_no("lin_mentor"), "comprar lin_mentor sem herança falha")
	gs.permanente["legacy_total"] = 100000
	var gasto0 = gs.permanente.get("legacy_total", 0)
	var comprou: bool = gs.comprar_no("lin_mentor")
	print("INFO comprar lin_mentor com herança: ", comprou, " saldo ", gasto0, "->", gs.permanente.get("legacy_total", 0))
	gs.free(); gs = null
