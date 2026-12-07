extends "res://tests/test_base.gd"
## Fase 9a2 (docs/fases/fase9a-design.md): segunda arte (plano B), LINHAGEM, mentor, prévia honesta, minigame com 2 artes, save e T14 final.
## godot --headless --path . --script res://tests/test_fase9a2.gd

const GameStateScript := preload("res://scripts/game_state.gd")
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
const ARTES := ["boxing", "bjj", "muay_thai"]
const PASTA := "f9a2"

var gs: Node
var gym: GymData


func rodar_testes() -> void:
	gs = GameStateScript.new()
	gs.inicializar(pasta_limpa(PASTA), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gym = GymData.carregar()
	_preparar()
	_teste_dados_e_arvore()
	_teste_casos()
	_teste_obs3()
	_teste_mentor()
	_teste_previa_e_luta()
	_teste_minigame()
	_teste_save()
	_teste_t14()
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- preparo
func _preparar() -> void:
	gs.permanente["arts_unlocked"] = ARTES.duplicate()
	gs.escola["roster"] = [
		{"campaign": 1, "kind": "first", "name": "JOHN", "look": null, "end": "retire", "wins": 3, "art": ""},
		{"campaign": 2, "kind": "disciple", "name": "ANA", "look": null, "end": "retire", "wins": 5, "art": "boxing"},
		{"campaign": 3, "kind": "disciple", "name": "BETO", "look": null, "end": "retire", "wins": 2, "art": "bjj"},
		{"campaign": 4, "kind": "disciple", "name": "CAIO", "look": null, "end": "retire", "wins": 5, "art": "boxing"},
	]


func _comprar_no_no_estado(ids: Array) -> void:
	gs.permanente["skill_nodes"] = ids.duplicate()
	gs.nos_ativos_ids = ids.duplicate()
	gs._arvore._recalcular_bonus()
	gs._academia._atualizar_passiva()


func _estado(arte: String, pas: int, seg: String) -> void:
	gs.arte_id = arte
	gs.passiva_carreira = pas
	gs.segunda_arte = seg
	gs._academia._atualizar_passiva()


func _campeao() -> Dictionary:
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			return f
	return {}


func _adv_do_caso(c: Dictionary) -> Array:
	var id := str(c.opponent)
	if id == "opp_ringue_campeao":
		var cp := _campeao()
		return [cp.strength, cp.agility, cp.endurance, cp.passive]
	if id == "opp_james_nac":
		gs.escola["rival"] = {"met": 0, "school_wins": 0, "james_wins": 0, "nac_met": 0, "nac_school_wins": 0,
			"last_win_type": str(c.get("studied", "")), "prev_win_type": "", "last_win_campaign": 0}
	return gs._luta._array_adversario(gs.lutas.adversario(id))


# ---------------------------------------------------------------- dados e LINHAGEM
func _teste_dados_e_arvore() -> void:
	checar(gs.linhagem.ativo and absf(gs.linhagem.base_mult - 0.6) < 1e-9 and absf(gs.linhagem.max_mult - 0.8) < 1e-9, "linhagem.json lido (0,6 a 0,8)")
	var total := 0
	for id in ["lin_mentor", "lin_cruzado", "lin_escola", "lin_raizes"]:
		var n: Dictionary = gs.lutas.no_da_arvore(id)
		checar(not n.is_empty() and n.lock == "lineage", "nó %s existe com a trava lineage" % id)
		total += int(n.get("cost", 0))
	checar(total == 33000, "LINHAGEM custa 33.000 no total (%d)" % total)
	checar("lin_mentor" in gs.lutas.no_da_arvore("ctr_metro_8").neighbors, "ctr_metro_8 ganhou a vizinhança lin_mentor")
	checar(not gs.lutas.no_da_arvore("lin_mentor").name.begins_with("[TXT"), "nome do nó sem marcador [TXT]")
	# antes do cinturão nacional: tudo escondido; sem nenhuma chave nova em bonus_ativos
	gs.permanente["national_belts"] = 0
	checar(gs._arvore.estado_mapa("lin_mentor") == "hidden" and not gs._arvore.trava_aberta("lineage"), "sem o cinturão nacional a região não aparece")
	checar(not gs.bonus_ativos().has("plan_b_bonus") and not gs.bonus_ativos().has("second_art"), "sem nós da LINHAGEM, bonus_ativos não ganha chaves")
	gs.permanente["national_belts"] = 1
	checar(gs._arvore.trava_aberta("lineage") and gs._arvore.estado_mapa("lin_mentor") == "visible", "com o cinturão nacional a raiz fica à vista")
	checar(gs._arvore.estado_mapa("lin_cruzado") == "hidden", "o resto da região espera a raiz")
	# força do plano B por nós
	_estado("boxing", 1, "bjj")
	var esperado := [[[], 0.6], [["lin_mentor"], 0.6], [["lin_mentor", "lin_cruzado"], 0.7], [["lin_mentor", "lin_cruzado", "lin_raizes"], 0.8],
		[["lin_mentor", "lin_cruzado", "lin_raizes", "lin_escola"], 0.8]]
	for e in esperado:
		_comprar_no_no_estado(e[0])
		_estado("boxing", 1, "bjj")
		checar(absf(gs._linhagem.mult_plano_b() - float(e[1])) < 1e-9, "mult do plano B com %s = %s" % [str(e[0]), str(e[1])])
	_comprar_no_no_estado(["lin_mentor", "lin_cruzado", "lin_raizes"])
	_estado("bjj", 1, "boxing")
	var pb: Dictionary = gs.motor_b.passiva
	checar(absf(float(pb.ko_per_streak) - 0.016) < 1e-9 and absf(float(pb.ko_cap) - 0.40) < 1e-9, "plano B a 0,8: Mão rápida 0,016 / 0,40")
	checar(float(pb.damage_mult) == float(gym.arte("boxing").passive.damage_mult), "plano B: dano e ritmo ficam inteiros")
	checar(gs.motor_b.extra_passiva == 0.0, "plano B não usa o extra dos nós de arte")
	_comprar_no_no_estado(["lin_mentor"])
	_estado("boxing", 1, "muay_thai")
	checar(absf(float(gs.motor_b.passiva.spin_ko) - 0.39) < 1e-9 and absf(float(gs.motor_b.passiva.crit_per_mark) - 0.036) < 1e-9, "plano B a 0,6: Canela 0,39 / 0,036")
	_estado("boxing", 1, "bjj")
	checar(absf(float(gs.motor_b.passiva.sub_base) - 0.18) < 1e-9 and absf(float(gs.motor_b.passiva.sub_cap) - 0.36) < 1e-9, "plano B a 0,6: Finalização 0,18 / 0,36")
	# comprar de verdade pelo mapa (campanha viva): plan_b_bonus vale na hora
	gs.permanente["legacy_total"] = 100000
	gs.fim = {}
	gs.luta = {}
	gs.sucessao = "none"
	var ok1: bool = gs._arvore.comprar_no("lin_cruzado") if gs._arvore.estado_mapa("lin_cruzado") == "visible" else false
	checar(ok1 and absf(gs._linhagem.mult_plano_b() - 0.7) < 1e-9, "comprar lin_cruzado: o plano B vale 0,7 na hora (motor B refeito)")
	checar(absf(float(gs.motor_b.passiva.sub_base) - 0.21) < 1e-9, "motor B refeito com 0,7 (sub_base 0,21)")
	gs.permanente["legacy_total"] = 0


# ---------------------------------------------------------------- 180 casos da regra
func _teste_casos() -> void:
	_comprar_no_no_estado(["lin_mentor"])
	var f := FileAccess.open("res://tests/data/fase9a_casos.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var regra: Array = d.rule
	checar(regra.size() == 180, "180 casos")
	var erros := 0
	var sim := 0
	var acougueiro := 0
	for c in regra:
		_estado(str(c.art), int(c.passive), str(c.second_art))
		var adv := _adv_do_caso(c)
		var got: bool = gs._linhagem.usa_b(adv)
		sim += int(got)
		if str(c.opponent) == "opp_ringue_campeao" and got:
			acougueiro += 1
		if got != bool(c.plan_b):
			erros += 1
			print("  caso diferente: ", JSON.stringify(c), " obtido ", got)
		# quando a regra não abre o plano B, o motor é sempre o principal
		if not got:
			checar_motor(adv, c)
	checar(erros == 0, "regra de trava no jogo real: os 180 casos batem (erros %d)" % erros)
	checar(sim == 22, "22 casos 'sim' (obtido %d)" % sim)
	checar(acougueiro == 0, "contra o Açougueiro o plano B nunca entra")
	gs.escola.erase("rival")


func checar_motor(adv: Array, c: Dictionary) -> void:
	var m: Luta = gs.motor_para(adv, "aggressive", [1.0e9, 1.0e9, 1.0e9])
	if m != gs.motor:
		checar(false, "sem trava o motor é o principal: " + JSON.stringify(c))


# ---------------------------------------------------------------- OBS-3 e "trava os dois"
func _teste_obs3() -> void:
	var cp := _campeao()
	var opp := {"id": "opp_ringue_campeao", "passive": cp.passive, "strength": cp.strength, "agility": cp.agility, "endurance": cp.endurance}
	checar(gs.trava_ativa(cp.passive, "fast_hands") and not gs.trava_ativa(cp.passive, "submission") and gs.trava_ativa(cp.passive, "thai_clinch"),
		"trava_ativa: Mão rápida e Clinch sim, Finalização (x1,25) não")
	_estado("bjj", 1, "")
	var r: Dictionary = gs._liga.chaves_previa(opp)
	checar(str(r.opp_passive_line) == gs.texto_ui("opp_passive_adv_acougueiro_line_open"), "OBS-3: Finalização lê a linha _line_open (sem 'pela metade')")
	checar(str(r.get("opp_passive_open_text", "")) != "", "OBS-3: Finalização ganha opp_passive_open_text")
	checar(gs._liga.info_luta(opp).block_kind == "", "OBS-3: Finalização: sem sinal de trava na luta")
	_estado("boxing", 1, "")
	r = gs._liga.chaves_previa(opp)
	checar(str(r.opp_passive_line) == gs.texto_ui("opp_passive_adv_acougueiro_line") and not r.has("opp_passive_open_text"), "Mão rápida: linha normal")
	checar(gs._liga.info_luta(opp).block_kind == "fast_hands", "Mão rápida: sinal de trava continua")
	checar("PELA METADE" not in gs.texto_ui("opp_passive_adv_acougueiro_line"), "linha do Açougueiro sem 'pela metade'")
	# trava os dois
	for seg in ["bjj", "muay_thai"]:
		_estado("boxing", 1, seg)
		var adv: Array = [cp.strength, cp.agility, cp.endurance, cp.passive]
		var info: Dictionary = gs.plano_b_info(adv)
		checar(bool(info.get("both_locked", false)) and info.line == gs.texto_ui("plan_b_both_locked"), "Açougueiro: ELE TRAVA OS DOIS JEITOS (boxe + %s)" % seg)
		checar(gs.motor_para(adv, "aggressive", [1.0e9, 1.0e9, 1.0e9]) == gs.motor, "Açougueiro: motor principal")
	# Soberano
	var sob: Dictionary = gs.lutas.adversario("opp_nac_champ")
	_estado("boxing", 1, "bjj")
	checar(bool(gs.plano_b_info(gs._luta._array_adversario(sob)).get("both_locked", false)), "Soberano: trava os dois")


# ---------------------------------------------------------------- mentor
func _teste_mentor() -> void:
	_comprar_no_no_estado([])
	checar(gs.segundas_artes_para("muay_thai").is_empty() and not gs.segunda_arte_liberada(), "sem o nó lin_mentor não há 2ª arte")
	_comprar_no_no_estado(["lin_mentor"])
	checar(gs.segunda_arte_liberada(), "com o nó lin_mentor a 2ª arte libera")
	var m: Dictionary = gs.mentor_da_arte("boxing")
	checar(str(m.name) == "CAIO", "mentor de boxe = mais vitórias, empate = o mais recente (CAIO)")
	checar(str(gs.mentor_da_arte("bjj").name) == "BETO" and gs.mentor_da_arte("muay_thai").is_empty(), "BETO ensina Jiu-jitsu; ninguém ensina Muay Thai")
	var ops: Array = gs.segundas_artes_para("boxing")
	checar(ops.size() == 1 and ops[0].id == "bjj" and str(ops[0].mentor_name) == "BETO", "boxe: só o Jiu-jitsu (artes de mentor)")
	ops = gs.segundas_artes_para("muay_thai")
	checar(ops.size() == 2, "Muay Thai principal: boxe e Jiu-jitsu")
	checar(gs.segundas_artes_para("bjj").size() == 1 and gs.segundas_artes_para("bjj")[0].id == "boxing", "Jiu-jitsu principal: só boxe (a 2ª nunca é a principal)")
	# escolher
	gs.arte_id = ""
	gs.segunda_arte = ""
	gs.fim = {}
	gs.sucessao = "none"
	gs.cena_sala = ""
	checar(gs.escolha_arte_pendente(), "escolha de arte pendente")
	checar(not gs.escolher_arte("boxing", 1, "muay_thai"), "2ª arte sem mentor: recusada")
	checar(gs.arte_id == "", "recusada não muda nada")
	checar(not gs.escolher_arte("boxing", 1, "boxing"), "2ª arte igual à principal: recusada")
	checar(gs.escolher_arte("boxing", 1, "bjj") and gs.segunda_arte == "bjj" and gs.motor_b != null, "escolher boxe + 2ª arte Jiu-jitsu")
	checar(str(gs.permanente.get("last_second_art", "")) == "bjj", "last_second_art gravado")
	checar(gs.fala_mentor_pendente() == "bjj", "fala do mentor pendente")
	var fala: Dictionary = gs.fala_mentor("bjj")
	checar(fala.lines.size() == 2 and "{discipulo}" not in str(fala.lines[0].text) and float(fala.max_seconds) == 15.0 and fala.mentor.name == "BETO",
		"fala do mentor: 2 balões, {discipulo} preenchido, 15 s, mentor BETO")
	gs.fala_mentor_dita("bjj")
	checar(gs.fala_mentor_pendente() == "" and gs.marco("second_art_bjj_taught"), "fala dita: marco gravado (1 vez por arte)")
	# próxima carreira: "auto" repete a última; sem a 2ª arte "" zera
	gs.arte_id = ""
	gs.segunda_arte = ""
	checar(gs.escolher_arte("boxing") and gs.segunda_arte == "bjj", "auto: pré-seleciona a última 2ª arte")
	gs.arte_id = ""
	checar(gs.escolher_arte("boxing", 1, "") and gs.segunda_arte == "" and gs.motor_b == null, "2ª arte NENHUMA: sem motor B")
	gs.arte_id = ""
	checar(gs.escolher_arte("bjj", 1, "auto") and gs.segunda_arte == "", "auto com a última inválida (= principal ou sem mentor) vira nenhuma")
	# mural
	var mural: Dictionary = gs.mural()
	var marcas := 0
	for e in mural.entries:
		if bool(e.get("teaches", false)):
			marcas += 1
	checar(marcas == 2, "mural: ENSINA só no mentor de cada arte (2 marcas, o empate vai para o CAIO)")
	# sem o nó o mural não ganha chaves
	_comprar_no_no_estado([])
	checar(not gs.mural().entries[1].has("teaches"), "sem o nó, o mural não tem a marca")
	_comprar_no_no_estado(["lin_mentor"])


# ---------------------------------------------------------------- prévia honesta e luta
func _achar_adv(tipo: String) -> Dictionary:
	for a in gs.lutas.adversarios:
		var pv = a.get("passive", {})
		if pv is Dictionary and pv.get("locks", {}) is Dictionary and pv.get("locks", {}).has(tipo) and not pv.has("study") and str(a.get("league", "")) != "":
			return a
	return {}


func _teste_previa_e_luta() -> void:
	_comprar_no_no_estado(["lin_mentor"])
	var casos := [["muay_thai", "boxing"], ["boxing", "muay_thai"], ["boxing", "bjj"], ["bjj", "muay_thai"], ["muay_thai", "bjj"], ["bjj", "boxing"]]
	var pior := 0.0
	var achou_b := 0
	var linhas := 0
	for cs in casos:
		_estado(str(cs[0]), 1, str(cs[1]))
		var tipo := str(gym.arte(str(cs[0])).passive.type)
		var opp := _achar_adv(tipo)
		if opp.is_empty():
			continue
		var adv: Array = gs._luta._array_adversario(opp)
		for esc in [0.7, 1.0]:
			var base := [float(opp.strength), float(opp.agility), float(opp.endurance)]
			var jog := [base[0] * esc, base[1] * esc, base[2] * esc]
			for t in gs.lutas.taticas:
				var mt: Luta = gs.motor_para(adv, str(t.id), jog)
				var pc: float = mt.chance(jog, adv, str(t.id))
				var pm: float = gs.motor.chance(jog, adv, str(t.id))
				checar(pc >= pm - 1e-9, "%s+%s x%.1f %s: a prévia nunca piora com o plano B" % [cs[0], cs[1], esc, t.id])
				if mt == gs.motor_b:
					achou_b += 1
				var w := 0
				var n := 1500
				for s in n:
					if bool(mt.lutar(jog, adv, str(t.id), 100000 + s).win):
						w += 1
				var dif := absf(float(w) / n - pc)
				pior = maxf(pior, dif)
				linhas += 1
	checar(linhas >= 12, "prévia x luta: %d linhas medidas" % linhas)
	checar(pior <= 0.05, "prévia x luta com o plano B: pior diferença %.1f ponto(s) (<= 5)" % (100.0 * pior))
	checar(achou_b > 0, "o plano B entrou em %d das linhas medidas" % achou_b)
	# fluxo real: previa() e lutar() com o mesmo motor
	var opp1: Dictionary = {}
	var base2 := [0.0, 0.0, 0.0]
	var escolhido := 1.0
	var tatica_b := ""
	var par_b := ["", ""]
	for cs in casos:
		var op := _achar_adv(str(gym.arte(str(cs[0])).passive.type))
		if op.is_empty() or tatica_b != "":
			continue
		_estado(str(cs[0]), 1, str(cs[1]))
		gs.local_id = str(op.get("location", "gym"))
		gs.indice_escada = gs.lutas.indice_adversario(str(op.id))
		gs.luta = {}
		gs.fight_day = 1
		gs.segundos_campanha = 1.0e9
		var bs := [float(op.strength), float(op.agility), float(op.endurance)]
		for esc in [0.55, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.1, 1.2]:
			gs.atributos = {"strength": bs[0] * esc, "agility": bs[1] * esc, "endurance": bs[2] * esc}
			var adv2: Array = gs._luta._array_adversario(op)
			for t in gs.lutas.taticas:
				if gs.motor_para(adv2, str(t.id)) == gs.motor_b:
					tatica_b = str(t.id)
					break
			if tatica_b != "":
				escolhido = esc
				opp1 = op
				base2 = bs
				par_b = [str(cs[0]), str(cs[1])]
				break
	checar(tatica_b != "", "existe atributo/tática em que o plano B entra (achado entre as 6 combinações)")
	if tatica_b != "":
		gs.atributos = {"strength": base2[0] * escolhido, "agility": base2[1] * escolhido, "endurance": base2[2] * escolhido}
		gs.definir_tatica(tatica_b)
		var pv: Dictionary = gs.previa()
		checar(bool(pv.get("plan_b", false)) and bool(pv.plan_b_tactics[tatica_b]) and str(pv.plan_b_line).begins_with("PLANO B:"), "prévia: PLANO B na tática escolhida")
		checar(str(pv.passive_name) == str(gs._textos.passiva_da_previa(gs.motor_b.estado_passiva([gs.atributos.strength, gs.atributos.agility, gs.atributos.endurance], gs._luta._array_adversario(opp1), tatica_b), {"wins": 1}, tatica_b, gs.motor_b).get("name", "?")), "prévia: o cartão da passiva é o do plano B")
		var info: Dictionary = gs.lutar()
		checar(not info.is_empty() and bool(info.get("plan_b", false)) and str(info.plan_b_banner) == "PLANO B!" and str(info.passive) == str(gs.motor_b.passiva.type) and int(info.art_passive) == 1,
			"lutar(): plan_b, banner e passiva da 2ª arte")
		checar(bool(gs.luta.get("plan_b", false)) and bool(gs.luta_atual().get("plan_b", false)), "luta gravada com plan_b e reaberta igual")
		var venceu: bool = bool(info.result.win)
		var chance: float = float(pv.risks[tatica_b].chance)
		checar(absf(chance - gs.motor_b.chance([gs.atributos.strength, gs.atributos.agility, gs.atributos.endurance], gs._luta._array_adversario(opp1), tatica_b)) < 1e-9,
			"a chance da prévia é a do motor B")
		gs.aguardar_motivo()
		var antes: int = int(gs.permanente.get("passive_wins", {}).get(par_b[0], 0))
		var res: Dictionary = gs.concluir_luta()
		var depois: int = int(gs.permanente.get("passive_wins", {}).get(par_b[0], 0))
		checar(depois == antes, "vitória/derrota no plano B não conta para a meta da 2ª passiva")
		if venceu:
			checar(str(res.get("plan_b_win_line", "")) == "VENCEU NO PLANO B", "vitória: VENCEU NO PLANO B")
	# identidade: sem 2ª arte, a luta é a de sempre (mesma semente, mesmo resultado)
	_estado("boxing", 1, "")
	var opp2 := _achar_adv("shin")
	var adv3: Array = gs._luta._array_adversario(opp2)
	var jog3 := [1.0e9, 1.0e9, 1.0e9]
	var igual := true
	for t in gs.lutas.taticas:
		igual = igual and gs.motor_para(adv3, str(t.id), jog3) == gs.motor
	checar(igual and gs.motor_b == null, "sem 2ª arte: sempre o motor principal")
	# o James estuda o jeito do plano B
	gs.escola["rival"] = {"met": 0, "school_wins": 0, "james_wins": 0, "nac_met": 0, "nac_school_wins": 0, "last_win_type": "", "prev_win_type": "", "last_win_campaign": 0}
	_estado("boxing", 1, "bjj")
	var opp_j: Dictionary = gs.lutas.adversario("opp_james_nac")
	gs.indice_escada = gs.lutas.indice_adversario("opp_james_nac")
	gs.luta = {"opponent": "opp_james_nac", "tactic": "defensive", "seed": 5, "plan_b": true,
		"player": {"strength": 1.0, "agility": 1.0, "endurance": 1.0},
		"result": {"win": true, "ko": true, "t_ko": 8.0, "t_end": 8.0, "round": 2, "pct_player": 0.9, "pct_opponent": 0.0, "finish": "submission"}}
	gs.concluir_luta()
	checar(str(gs.escola.rival.get("last_win_type", "")) == "submission", "vitória no plano B: o James passa a estudar o jeito do plano B (submission)")
	checar(not opp_j.is_empty(), "James nacional existe")


# ---------------------------------------------------------------- minigame com 2 artes
func _eleg() -> Array:
	var r: Array = []
	for k in gs.minigames.draw.kinds:
		if gs._treino._elegivel(str(k)):
			r.append(str(k))
	return r


func _simular(n: int, semente: int) -> Dictionary:
	var rg := RandomNumberGenerator.new()
	rg.seed = semente
	var cont := {}
	var ultimo := ""
	var seg := 0
	var tres := 0
	var ult2 := ""
	var rep_id := 0
	for i in n:
		var eleg := _eleg()
		var k: String = gs._treino.sortear(eleg, ultimo, seg if ultimo != "" else 0, false, rg.randf())
		seg = mini(seg + 1, 2) if gs._treino.slot_de(k) == gs._treino.slot_de(ultimo) else 1
		if k == ultimo and k == ult2:
			rep_id += 1
		if seg > 2:
			tres += 1
		cont[k] = int(cont.get(k, 0)) + 1
		ult2 = ultimo
		ultimo = k
	cont["_tres"] = tres + rep_id
	return cont


func _teste_minigame() -> void:
	gs._escola._gravar_marco("garage_saved", {}, false)
	_comprar_no_no_estado(["lin_mentor"])
	_estado("boxing", 1, "")
	var a := _eleg()
	checar("medida" in a and not ("pads" in a) and not ("pegada" in a), "sem 2ª arte: só o minigame da principal entra")
	var sem := _simular(20000, 7)
	_estado("boxing", 1, "muay_thai")
	var b := _eleg()
	checar("medida" in b and "pads" in b and not ("pegada" in b), "com 2ª arte: os minigames das duas entram")
	# sem 2ª arte com a LINHAGEM ligada ou desligada: sorteio idêntico
	_estado("boxing", 1, "")
	gs.linhagem.ativo = false
	var sem_off := _simular(20000, 7)
	gs.linhagem.ativo = true
	checar(JSON.stringify(sem) == JSON.stringify(sem_off), "quem não tem 2ª arte sorteia idêntico (mesma semente, mesmas contagens)")
	var ps := float(sem.get("spar", 0)) / 20000.0
	var pm := float(sem.get("medida", 0)) / 20000.0
	checar(absf(ps - 0.246) < 0.02 and absf(pm - 0.254) < 0.02, "sem 2ª arte: Choque %.1f%% e Na Medida %.1f%% (~25%%)" % [100.0 * ps, 100.0 * pm])
	_estado("boxing", 1, "muay_thai")
	var com := _simular(30000, 11)
	var s1 := float(com.get("spar", 0)) / 30000.0
	var s2 := float(com.get("medida", 0)) / 30000.0
	var s3 := float(com.get("pads", 0)) / 30000.0
	checar(absf(s1 - 0.241) < 0.02 and absf(s2 - 0.131) < 0.02 and absf(s3 - 0.128) < 0.02,
		"com 2ª arte: Choque %.1f%% / principal %.1f%% / 2ª %.1f%% (24/13/13)" % [100.0 * s1, 100.0 * s2, 100.0 * s3])
	checar(int(com["_tres"]) == 0 and int(sem["_tres"]) == 0, "nunca 3 iguais seguidos (vaga train no máximo 2)")
	# prêmio e aparelho: sempre o da principal (a conta não olha a 2ª arte)
	checar(str(gs.academia.arte(gs.arte_id).get("apparatus", "")) != str(gs.academia.arte("muay_thai").get("apparatus", "")), "aparelhos das duas artes são diferentes (o prêmio usa o da principal)")


# ---------------------------------------------------------------- save
func _teste_save() -> void:
	var versao_ok: bool = SaveStore.VERSAO_ATUAL == 13
	checar(versao_ok, "o save continua v13")
	_comprar_no_no_estado(["lin_mentor"])
	_estado("boxing", 1, "bjj")
	gs.permanente["last_second_art"] = "bjj"
	gs.fim = {}
	gs.sucessao = "none"
	gs.luta = {}
	var j: Dictionary = gs.para_save()
	checar(str(j.career.get("second_art", "")) == "bjj" and str(j.permanent.get("last_second_art", "")) == "bjj", "para_save: second_art e last_second_art")
	_estado("boxing", 1, "")
	checar(not gs.para_save().career.has("second_art"), "sem 2ª arte o campo nem existe no save")
	var cj: Dictionary = j.duplicate(true)
	# válido
	gs.aplicar_save(cj)
	checar(gs.segunda_arte == "" or gs.segunda_arte == "bjj", "aplicar_save roda")
	# aplicar_save zera a escola quando falta: reconstroi o roster e repete
	cj.school = {"roster": gs.escola.get("roster", []).duplicate(true)}
	_preparar()
	cj.school = {"roster": gs.escola.roster.duplicate(true)}
	cj.career.art = "boxing"
	cj.permanent.arts_unlocked = ARTES.duplicate()
	cj.permanent.skill_nodes = ["lin_mentor"]
	cj.career.active_nodes = ["lin_mentor"]
	gs.aplicar_save(cj)
	checar(gs.segunda_arte == "bjj" and gs.motor_b != null, "carga válida: 2ª arte Jiu-jitsu mantida")
	var ruim := cj.duplicate(true)
	ruim.career.second_art = "boxing"
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "2ª arte igual à principal: removida")
	ruim = cj.duplicate(true)
	ruim.career.second_art = "muay_thai"
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "2ª arte sem mentor no mural: removida")
	ruim = cj.duplicate(true)
	ruim.career.second_art = "xyz"
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "2ª arte desconhecida: removida")
	ruim = cj.duplicate(true)
	ruim.permanent.skill_nodes = []
	ruim.career.active_nodes = []
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "2ª arte sem o nó lin_mentor: removida")
	ruim = cj.duplicate(true)
	ruim.career.art = ""
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "2ª arte sem arte principal: removida")
	ruim = cj.duplicate(true)
	ruim.permanent.last_second_art = "xyz"
	gs.aplicar_save(ruim)
	checar(not gs.permanente.has("last_second_art"), "last_second_art inválido some")
	# sem nenhum campo novo: save antigo abre igual
	var velho := cj.duplicate(true)
	velho.career.erase("second_art")
	velho.permanent.erase("last_second_art")
	gs.aplicar_save(velho)
	checar(gs.segunda_arte == "" and gs.motor_b == null, "save sem os campos novos: sem 2ª arte")
	# luta gravada com plan_b sobrevive à carga
	gs.aplicar_save(cj)
	var opp1 := _achar_adv("shin")
	gs.local_id = str(opp1.get("location", "gym"))
	var luta := {"opponent": str(opp1.id), "tactic": "aggressive", "seed": 9, "plan_b": true,
		"player": {"strength": 1.0e6, "agility": 1.0e6, "endurance": 1.0e6},
		"result": {"win": false, "ko": false, "t_ko": -1.0, "t_end": 16.0, "round": 3, "pct_player": 0.2, "pct_opponent": 0.5}}
	var cl := cj.duplicate(true)
	cl.career.fight = luta
	cl.career.ladder_index = gs.lutas.indice_adversario(str(opp1.id))
	cl.career.location = str(opp1.get("location", "gym"))
	gs.aplicar_save(cl)
	checar(bool(gs.luta.get("plan_b", false)), "career.fight.plan_b é mantido na carga")
	gs.luta = {}


# ---------------------------------------------------------------- T14 final (2.500 sementes), com e sem 2ª arte
func _melhor(m: Luta, jog: Array, adv: Array, n: int, usar_para: bool) -> float:
	var melhor := 0.0
	for t in gs.lutas.taticas:
		var mt: Luta = gs.motor_para(adv, str(t.id), jog) if usar_para else m
		var w := 0
		for s in range(1, n + 1):
			if bool(mt.lutar(jog, adv, str(t.id), s).win):
				w += 1
		melhor = maxf(melhor, w / float(n))
	return melhor


func _teste_t14() -> void:
	_comprar_no_no_estado(["lin_mentor"])
	var cp := _campeao()
	var adv: Array = [cp.strength, cp.agility, cp.endurance, cp.passive]
	var n := 2500
	var sem := {}
	for rg in REGRAS:
		var chave := "%s|%d" % [rg[0], rg[1]]
		_estado(str(rg[0]), int(rg[1]), "")
		sem[chave] = _melhor(gs.motor, VETOR[chave], adv, n, false)
		print("  T14 final %-12s sem 2a arte: %.1f%%" % [chave, 100.0 * sem[chave]])
		if rg[0] != "":
			checar(sem[chave] >= 0.29 and sem[chave] <= 0.51, "T14 %s: %.1f%% entre 29%% e 51%%" % [chave, 100.0 * sem[chave]])
			# com cada 2ª arte possível: o plano B nunca entra, o motor é o principal em toda tática
			for seg in ARTES:
				if seg == rg[0]:
					continue
				_estado(str(rg[0]), int(rg[1]), seg)
				var todos := true
				for t in gs.lutas.taticas:
					todos = todos and gs.motor_para(adv, str(t.id), VETOR[chave]) == gs.motor
				checar(todos, "T14 %s + 2ª %s: motor principal em todas as táticas (números idênticos)" % [chave, seg])
	_estado("boxing", 2, "bjj")
	var com := _melhor(gs.motor, VETOR["boxing|2"], adv, n, true)
	checar(absf(com - float(sem["boxing|2"])) < 1e-9, "T14 Contragolpista com 2ª arte = sem (%.1f%%)" % (100.0 * com))
	var canela: float = sem["muay_thai|1"]
	print("  T14 final Canela (2.500 sementes): %.1f%% (vigia: < 29%% = avisar o Designer)" % (100.0 * canela))
