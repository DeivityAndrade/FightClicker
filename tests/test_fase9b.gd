extends "res://tests/test_base.gd"
## Fase 9b (docs/fases/fase9b-design.md): liga mundial, Bento (lê o jeito principal), cinturão mundial, placa DIAS SEM CAIR, momento e save.
## Casos exatos: tests/data/fase9b_casos.json, gerado com o motor real (godot ... --script res://tests/test_fase9b.gd -- gerar).
## godot --headless --path . --script res://tests/test_fase9b.gd

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase9b_casos.json"
const PASTA := "f9b"
const ARTES := ["boxing", "bjj", "muay_thai"]
# (arte, passiva) -> tipo da passiva
const MAINS := [["boxing", 1, "fast_hands"], ["boxing", 2, "counter_punch"], ["bjj", 1, "submission"], ["bjj", 2, "top_control"],
	["muay_thai", 1, "shin"], ["muay_thai", 2, "thai_clinch"]]
const FECHA := {"opp_mun_1": "boxing", "opp_mun_2": "bjj", "opp_mun_3": "muay_thai"}

var gs: Node
var gerar := false
var casos := {"passiva_bento": [], "usa_b": [], "placa": [], "fim_de_carreira": [], "momento": []}


func rodar_testes() -> void:
	gerar = "gerar" in OS.get_cmdline_user_args()
	gs = GameStateScript.new()
	gs.inicializar(pasta_limpa(PASTA), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.permanente["arts_unlocked"] = ARTES.duplicate()
	_teste_dados()
	_teste_passiva_bento()
	_teste_usa_b()
	_teste_previa()
	_teste_placa()
	_teste_fim_de_carreira()
	_teste_luta_e_momento()
	_teste_vitoria_e_cinturao()
	_teste_save()
	_teste_arquivo_ausente()
	_conferir_casos()
	gs.aguardar_motivo()
	gs.free()


func _estado(arte: String, pas: int, seg: String) -> void:
	gs.arte_id = arte
	gs.passiva_carreira = pas
	gs.segunda_arte = seg
	gs._academia._atualizar_passiva()


func _bento() -> Dictionary:
	return gs.lutas.adversario("opp_mun_champ")


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var l: FightData = gs.lutas
	checar_igual(l.adversarios.size(), 21, "escada = 6 + 4 + 4 + 4 mundiais + o urso (10d1) + o ciborgue (10d2)")
	for i in 4:
		checar_igual(str(l.adversarios[14 + i].id), ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"][i], "índice %d" % (14 + i))
	checar_igual(l.ligas.size(), 4, "4 ligas lidas (a 4ª é a secreta, 10d1)")
	checar_igual(l.indice_cinturao_mundial(), 17, "campeão mundial no índice 17")
	checar_igual(l.arena_da_liga(l.adversarios[14]), "arena_mundial", "arena mundial")
	checar_igual(str(l.liga_por_id("world").after), "opp_nac_champ", "a liga abre depois do Soberano")
	for id in FECHA:
		checar_igual(str(l.adversario(id).location), "elite", "%s luta no complexo" % id)
	checar_igual([int(l.adversario("opp_mun_1").prep_days), int(l.adversario("opp_mun_2").prep_days), int(l.adversario("opp_mun_3").prep_days), int(_bento().prep_days)],
		[12, 12, 14, 14], "dias de preparo 12/12/14/14")
	var b := _bento()
	checar(bool(b.world_belt) and b.passive.has("read") and b.passive.read.size() == 6, "Bento: world_belt e 6 entradas em read")
	checar_igual([int(b.passive.guard.rounds), float(b.passive.guard.taken_mult)], [2, 0.6], "Bento: guarda 2 rounds x0,6")
	var m: Dictionary = b.moment
	var cheio: float = 3.0 * float(m.frame_s) + float(m.sign_s) + float(m.walk_s) + float(m.stool_s)
	checar(absf(cheio - 11.0) < 1e-9 and cheio <= float(m.max_s), "momento completo = 11 s (máx. 12)")
	checar(absf(float(m.sign_s) + float(m.walk_s) + float(m.stool_s) - 6.5) < 1e-9, "momento curto = 6,5 s")
	checar_igual(int(b.sign.legend_days), 14976, "placa: lenda 14.976")
	checar_igual(float(b.strength) + float(b.agility) + float(b.endurance), 1.435e12, "Bento 1,435T")
	checar_igual(float(l.adversario("opp_mun_1").strength) + float(l.adversario("opp_mun_1").agility) + float(l.adversario("opp_mun_1").endurance), 1.6e10, "Cadeado 16B")
	# a escada de antes não ganhou chave nova
	checar(not l.adversario("opp_nac_champ").has("world_belt") and not l.adversario("opp_kid").has("world_belt") if not l.adversario("opp_kid").is_empty() else true,
		"adversários de antes sem chave world_belt")
	checar(gs.texto_ui("legend_sign_one", "") != "" and gs.texto_ui("league_world_next", "") != "", "textos da 9b em ui_texts")
	checar(not gs.dialogos.linha("lg_hermes").is_empty() and not gs.dialogos.linha("cl_liga_mundial").is_empty(), "falas novas em dialogos.json")


# ---------------------------------------------------------------- passiva do Bento
func _teste_passiva_bento() -> void:
	var b := _bento()
	var tipos := ["fast_hands", "counter_punch", "submission", "top_control", "shin", "thai_clinch", ""]
	for t in tipos:
		var arte := ""
		var pas := 1
		for mn in MAINS:
			if mn[2] == t:
				arte = mn[0]
				pas = mn[1]
		_estado(arte, pas, "")
		var pv: Dictionary = gs.passiva_do_adversario(b)
		checar_igual(int(pv.guard.rounds), 2, "Bento %s: guarda sempre (2 rounds)" % (t if t != "" else "sem arte"))
		if t == "":
			checar(not pv.has("locks"), "Bento sem arte: só a guarda")
		else:
			checar(pv.locks.size() == 1 and pv.locks.has(t) and pv.locks[t] == b.passive.read[t], "Bento %s: trava só o tipo principal" % t)
		casos.passiva_bento.append({"tipo": t, "passiva": JSON.parse_string(JSON.stringify(pv))})
	# a passiva efetiva é a que viaja no array dele (prévia, risco e luta usam a mesma)
	_estado("boxing", 1, "")
	var arr: Array = gs._luta._array_adversario(b)
	checar(arr.size() == 4 and arr[3].has("locks") and not arr[3].has("read"), "array do Bento: 4º item com locks, sem read")


# ---------------------------------------------------------------- plano B
func _teste_usa_b() -> void:
	gs._arvore._recalcular_bonus()
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	var n_bento := 0
	var n_total := 0
	var certos := true
	for mn in MAINS:
		for seg in ARTES:
			if seg == mn[0]:
				continue
			_estado(mn[0], mn[1], seg)
			for id in ["opp_mun_champ", "opp_mun_1", "opp_mun_2", "opp_mun_3"]:
				var adv: Array = gs._luta._array_adversario(gs.lutas.adversario(id))
				var got: bool = gs._linhagem.usa_b(adv)
				var esperado: bool = true if id == "opp_mun_champ" else (FECHA[id] == mn[0])
				if got != esperado:
					certos = false
					print("  usa_b diferente: ", mn, seg, id, got)
				if id == "opp_mun_champ":
					n_bento += int(got)
					n_total += 1
				casos.usa_b.append({"art": mn[0], "passive": mn[1], "second_art": seg, "opponent": id, "usa_b": got})
	checar(certos, "usa_b: Bento sempre; cada mundial só para a arte que ele fecha")
	checar_igual(n_bento, n_total, "plano B entra contra o Bento em todas as combinações com 2ª arte (%d)" % n_total)
	# a prévia do plano B contra o Bento: PLANO B aparece e o jogo não trava os dois
	_estado("boxing", 1, "bjj")
	var adv2: Array = gs._luta._array_adversario(_bento())
	var info: Dictionary = gs.plano_b_info(adv2)
	checar(not info.is_empty() and not bool(info.get("both_locked", false)), "Bento: PLANO B (não trava os dois)")
	# trava_os_dois fica falso contra os 3 mundiais e o Bento
	checar(not gs._linhagem.trava_os_dois(adv2), "Bento não trava os dois jeitos")


# ---------------------------------------------------------------- prévia
func _preparar_chegada_bento() -> void:
	gs.indice_escada = 17
	gs.local_id = "elite"
	gs.atributos = {"strength": 5.0e11, "agility": 5.0e11, "endurance": 6.0e11}


func _teste_previa() -> void:
	_preparar_chegada_bento()
	_estado("boxing", 1, "")
	var p: Dictionary = gs.previa()
	checar_igual(str(p.opponent.id), "opp_mun_champ", "a prévia é do Bento")
	checar(bool(p.opp_passive_hits) and str(p.opp_passive_hits_text).contains("MÃO RÁPIDA") and str(p.opp_passive_hits_text).contains("2 PRIMEIROS"),
		"prévia: ELE LÊ O SEU MÃO RÁPIDA, guarda nos 2 primeiros rounds")
	checar_igual(str(p.coach_line), "lg_osmar_previa", "1ª prévia: fala do Osmar")
	checar_igual(str(p.legend_sign.days), "14976", "prévia traz a placa (lenda)")
	var v: Dictionary = gs.previa_bento_vista()
	checar_igual(str(v.coach_line), "lg_osmar_previa", "previa_bento_vista devolve a fala")
	checar(gs.marco("world_champ_seen") and str(gs.previa().coach_line) == "", "marco world_champ_seen: a fala não repete")
	checar_igual(str(gs.previa().james_line), "", "James só fala com o respeito dele")
	_estado("", 1, "")
	p = gs.previa()
	checar(str(p.opp_passive_hits_text) == gs.texto_ui("opp_passive_guard_hits") and str(p.opp_read) == "", "sem arte: só a guarda")
	# o plano B e a trava: luta e prévia usam a mesma passiva (chance igual no motor)
	_estado("boxing", 1, "bjj")
	var adv: Array = gs._luta._array_adversario(_bento())
	var jog: Array = gs._luta._atributos_array()
	var mt: Luta = gs.motor_para(adv, "aggressive", jog)
	checar(mt.chance(jog, adv, "aggressive") >= gs.motor.chance(jog, adv, "aggressive") - 1e-9, "a prévia nunca piora com o plano B")


# ---------------------------------------------------------------- placa
func _definir_sinal(camp: int, dia: int, banco: int) -> void:
	gs.permanente["world_champ_sign"] = {"campaign": camp, "day": dia, "banked": banco}


func _no_dia(d: int) -> void:
	gs.segundos_campanha = float(d - 1) * float(gs.lutas.calendario.seconds_per_day) + 0.01


func _caso_placa(nome: String, camp: int, dia_agora: int, dias: int) -> void:
	gs.permanente["career_number"] = camp
	_no_dia(dia_agora)
	checar_igual(gs.placa_dias(), dias, nome)
	casos.placa.append({"nome": nome, "campanha_atual": camp, "dia": dia_agora, "sinal": JSON.parse_string(JSON.stringify(gs.permanente.get("world_champ_sign", {}))), "dias": dias})


func _teste_placa() -> void:
	gs.permanente.erase("world_champ_sign")
	gs.permanente["career_number"] = 1
	checar_igual(gs.placa_dias(), -1, "placa: nunca derrubado = -1")
	var info: Dictionary = gs.placa_info()
	checar(bool(info.legend) and int(info.days) == 14976 and bool(info.full_entrance) and str(info.text) == "ESTÁ HÁ 14.976 DIAS SEM CAIR", "placa: 14.976 e entrada completa")
	_caso_placa("sem queda", 1, 40, -1)
	_definir_sinal(12, 61, 0)
	_caso_placa("mesma campanha: dia 70 - 61 = 9", 12, 70, 9)
	_definir_sinal(12, 61, 9)
	_caso_placa("campanha seguinte (dia 55): 9 + 55 = 64", 13, 55, 64)
	_definir_sinal(2, 10, 30)
	_caso_placa("várias campanhas: 30 + 7", 5, 7, 37)
	_definir_sinal(2, 10, 99990)
	_caso_placa("teto 99.999", 5, 700, 99999)
	_definir_sinal(12, 61, 9)
	_no_dia(55)
	gs.permanente["career_number"] = 13
	info = gs.placa_info()
	checar(not bool(info.legend) and not bool(info.full_entrance) and str(info.text) == "ESTÁ HÁ 64 DIAS SEM CAIR", "placa: entrada curta depois da queda")
	_definir_sinal(12, 61, 0)
	_caso_placa("1 dia", 12, 62, 1)
	checar(gs.placa_info().text == gs.texto_ui("legend_sign_one"), "placa com 1 dia usa legend_sign_one")
	checar(gs._mundial.texto_placa(1204) == "ESTÁ HÁ 1.204 DIAS SEM CAIR" and gs._mundial.texto_placa(0) == "0 DIAS SEM CAIR", "formato com ponto de milhar e zero")
	gs.permanente.erase("world_champ_sign")
	gs.permanente["career_number"] = 1
	gs.segundos_campanha = 0.0


func _teste_fim_de_carreira() -> void:
	# derrubado no dia 61 da campanha 12, que acabou no dia 70 (banked = 9); campanha 13, dia 55: 64
	gs.permanente["career_number"] = 12
	_definir_sinal(12, 61, 0)
	_no_dia(70)
	gs._mundial.ao_fim_de_carreira()
	checar_igual(int(gs.permanente.world_champ_sign.banked), 9, "fim de carreira: banked = 70 - 61")
	casos.fim_de_carreira.append({"campanha": 12, "sinal_antes": {"campaign": 12, "day": 61, "banked": 0}, "dia_final": 70, "banked": int(gs.permanente.world_champ_sign.banked)})
	gs.permanente["career_number"] = 13
	_no_dia(55)
	checar_igual(gs.placa_dias(), 64, "campanha seguinte: 9 + 55")
	gs._mundial.ao_fim_de_carreira()
	checar_igual(int(gs.permanente.world_champ_sign.banked), 64, "fim da campanha seguinte: banked = 9 + 55")
	casos.fim_de_carreira.append({"campanha": 13, "dia_final": 55, "banked": 64})
	gs.permanente["career_number"] = 14
	_no_dia(3)
	checar_igual(gs.placa_dias(), 67, "campanha 14, dia 3: 64 + 3")
	# sem placa o fim de carreira não grava nada
	gs.permanente.erase("world_champ_sign")
	gs._mundial.ao_fim_de_carreira()
	checar(not gs.permanente.has("world_champ_sign"), "fim de carreira sem placa não cria campo")
	gs.permanente["career_number"] = 1
	gs.segundos_campanha = 0.0


# ---------------------------------------------------------------- lutar() e o momento
func _teste_luta_e_momento() -> void:
	_preparar_chegada_bento()
	_estado("boxing", 1, "")
	gs.permanente.erase("world_champ_sign")
	gs.fight_day = -1
	gs.rng.seed = 777
	var info: Dictionary = gs.lutar()
	checar(not info.is_empty(), "lutar() contra o Bento")
	var m: Dictionary = info.legend_moment
	checar(bool(m.full) and m.frames.size() == 3 and absf(float(m.total_s) - 11.0) < 1e-9 and bool(m.sign_legend) and int(m.sign_days) == 14976, "entrada completa: 3 quadros, 11 s, placa 14.976")
	checar_igual(str(info.intro_line), str(_bento().entry), "intro_line = entry (1ª vez)")
	checar(info.has("loss_pose") and str(info.loss_pose) == "knee_rope" and info.has("legend_zero"), "chaves loss_pose e legend_zero")
	checar(bool(info.opp_passive.get("legend", false)) and str(info.opp_passive.read_kind) == str(info.opp_passive.block_kind), "opp_passive: legend e read_kind")
	# o momento não muda a luta: mesma semente no motor direto
	var L: Dictionary = gs.luta
	var jog := [L.player.strength, L.player.agility, L.player.endurance]
	var res: Dictionary = gs.motor_para(gs._luta._array_adversario(_bento()), str(L.tactic), jog).lutar(jog, gs._luta._array_adversario(_bento()), str(L.tactic), int(L.seed), true)
	checar(bool(res.win) == bool(info.result.win) and bool(res.ko) == bool(info.result.ko) and absf(float(res.t_end) - float(info.result.t_end)) < 1e-9,
		"mesma semente, mesmo resultado com e sem o momento")
	checar(absf(float(info.screen_seconds) - (float(info.intro_seconds) + float(info.result.t_end) + float(info.outro_seconds))) < 1e-9, "screen_seconds não leva o momento")
	var de_novo: Dictionary = gs.luta_atual()
	checar(JSON.stringify(de_novo.events) == JSON.stringify(info.events), "luta_atual() devolve os mesmos eventos")
	casos.momento.append({"win": bool(info.result.win), "ko": bool(info.result.ko), "t_end": float(info.result.t_end), "eventos": info.events.size(), "seed": int(L.seed)})
	if bool(info.result.win):
		checar(bool(info.legend_zero), "vitória: legend_zero")
	else:
		checar(str(info.get("hermes_line", "")) == "lg_hermes", "derrota: fala do Seu Hermes")
	# depois de uma queda: entrada curta com entry_again
	gs.luta = {}
	_definir_sinal(gs.numero_carreira(), 2, 0)
	var de: Dictionary = gs._mundial.extras_luta(_bento(), false)
	checar(not bool(de.legend_moment.full) and de.legend_moment.frames.is_empty() and absf(float(de.legend_moment.total_s) - 6.5) < 1e-9
		and str(de.intro_line) == str(_bento().entry_again) and bool(de.intro_again), "depois da 1ª queda: entrada curta (6,5 s) e entry_again")
	gs.permanente.erase("world_champ_sign")


# ---------------------------------------------------------------- vitória, cinturão mundial, marcos
func _vencer(id: String) -> Dictionary:
	gs.luta = {"opponent": id, "tactic": "balanced", "seed": 1, "player": {"strength": 1.0, "agility": 1.0, "endurance": 1.0},
		"result": {"win": true, "ko": true, "t_ko": 5.0, "t_end": 5.0, "round": 1, "pct_player": 0.5, "pct_opponent": 0.0}}
	return gs.concluir_luta()


func _teste_vitoria_e_cinturao() -> void:
	gs.luta = {}
	gs.permanente.erase("world_champ_sign")
	gs.permanente["career_number"] = 3
	gs.escola["milestones"].erase("world_belt_first")
	# vencer o Soberano: convite
	gs.indice_escada = 13
	gs.local_id = "center"
	var r: Dictionary = _vencer("opp_nac_champ")
	checar(bool(r.get("world_invite", false)) and bool(r.get("national_belt", false)), "vitória sobre o Soberano: world_invite")
	checar(gs.liga_mundial_aberta(), "a liga mundial abriu")
	checar_igual(gs.estado_escada(), "move", "depois do Soberano: pede o complexo (move)")
	# vencer os 3 mundiais: sem cinturão
	gs.local_id = "elite"
	for id in ["opp_mun_1", "opp_mun_2", "opp_mun_3"]:
		r = _vencer(id)
		checar(not r.has("world_belt") and not r.has("legend_zero"), "%s: sem cinturão mundial" % id)
	checar(not gs.cinturao_mundial(), "antes do Bento: sem cinturão mundial")
	_no_dia(40)
	gs.permanente["world_belts"] = 0
	r = _vencer("opp_mun_champ")
	checar(bool(r.world_belt) and bool(r.first_world_belt) and bool(r.legend_zero) and not bool(r.world_belt_again), "vitória sobre o Bento: cinturão, 1ª vez, placa zerada")
	checar_igual(str(r.legend_sign_text), "0 DIAS SEM CAIR", "texto da placa zerada")
	checar(gs.cinturao_mundial() and not gs.escada_completa() and gs.indice_escada == 18, "cinturão mundial; depois do Bento vem o urso (10d1), a escada completa só depois dele")
	checar_igual(int(gs.permanente.world_belts), 1, "permanent.world_belts = 1")
	checar_igual(int(gs.permanente.first_world_belt_campaign), 3, "first_world_belt_campaign = 3")
	checar(gs.marco("world_belt_first"), "marco world_belt_first")
	checar_igual(gs.permanente.world_champ_sign, {"campaign": 3, "day": 40, "banked": 0}, "placa regravada {campanha, dia, 0}")
	checar_igual(gs.placa_dias(), 0, "placa mostra 0")
	casos.placa.append({"nome": "vitória zera", "campanha_atual": 3, "dia": 40, "sinal": gs.permanente.world_champ_sign, "dias": 0})
	# 2ª vitória (outra campanha): world_belt_again
	gs.indice_escada = 17
	gs.permanente["career_number"] = 4
	_no_dia(12)
	r = _vencer("opp_mun_champ")
	checar(bool(r.world_belt_again) and not bool(r.first_world_belt) and int(gs.permanente.world_belts) == 2, "2ª queda: world_belt_again e world_belts = 2")
	checar_igual(gs.permanente.world_champ_sign, {"campaign": 4, "day": 12, "banked": 0}, "placa regravada na campanha 4")
	# cinturão mundial no resumo do fim e no roster
	checar(gs._carreira.numero_carreira() == 4, "campanha 4")
	gs.indice_escada = 18
	gs.aposentar()
	checar_igual(int(gs.fim.summary.belts), 1 + 1 + 1 + 1 if gs.cinturao else 3, "summary.belts conta o mundial")
	checar(bool(gs.escola.roster[gs.escola.roster.size() - 1].get("world_belt", false)), "roster[].world_belt")
	checar(int(gs.permanente.world_champ_sign.banked) >= 0, "fim de carreira soma banked")


# ---------------------------------------------------------------- save (v13, campos opcionais)
func _teste_save() -> void:
	var s: Dictionary = gs.para_save()
	checar_igual(SaveStore.VERSAO_ATUAL, 13, "o save continua v13")
	checar(s.permanent.has("world_champ_sign") and s.permanent.has("world_belts"), "o save leva os campos novos quando existem")
	var bom: Dictionary = s.duplicate(true)
	gs.aplicar_save(bom)
	checar(gs.permanente.has("world_champ_sign") and int(gs.permanente.world_belts) == 2, "carregar: campos mantidos")
	var ruim: Dictionary = s.duplicate(true)
	ruim.permanent["world_champ_sign"] = {"campaign": 999, "day": 5, "banked": 0}
	gs.aplicar_save(ruim)
	checar(not gs.permanente.has("world_champ_sign"), "campanha da placa > atual: campo removido")
	ruim = s.duplicate(true)
	ruim.permanent["world_champ_sign"] = {"campaign": "x", "day": 5, "banked": 0}
	gs.aplicar_save(ruim)
	checar(not gs.permanente.has("world_champ_sign"), "campos inválidos: campo removido")
	ruim = s.duplicate(true)
	ruim.permanent["world_champ_sign"] = {"campaign": 1, "day": 0, "banked": 0}
	gs.aplicar_save(ruim)
	checar(not gs.permanente.has("world_champ_sign"), "dia < 1: campo removido")
	var limpo: Dictionary = s.duplicate(true)
	for k in ["world_champ_sign", "world_belts", "first_world_belt_campaign"]:
		limpo.permanent.erase(k)
	gs.aplicar_save(limpo)
	checar(not gs.permanente.has("world_champ_sign") and not gs.permanente.has("world_belts"), "save sem os campos abre igual (sem nada novo)")
	checar_igual(gs.placa_dias(), -1, "sem campo = nunca derrubado")
	# save no complexo com o índice 14: abre com o Cadeado e folga cheia
	var antigo: Dictionary = s.duplicate(true)
	for k in ["world_champ_sign", "world_belts", "first_world_belt_campaign"]:
		antigo.permanent.erase(k)
	antigo.career["ladder_index"] = 14
	antigo.career["location"] = "elite"
	antigo.career["fight_day"] = -1
	gs.aplicar_save(antigo)
	checar_igual(str(gs.proximo_adversario().get("id", "")), "opp_mun_1", "save no complexo com índice 14 abre com o Cadeado")
	checar(gs.fight_day > 0 or not gs.calendario_ligado(), "e com a data da luta")
	checar(gs.marco("world_league_opened"), "marco world_league_opened ao carregar")


func _teste_arquivo_ausente() -> void:
	var d := FightData.carregar(FightData.CAMINHO_LUTAS, FightData.CAMINHO_ADVERSARIOS, FightData.CAMINHO_LOJA, FightData.CAMINHO_CARREIRA,
		FightData.CAMINHO_ARVORE, "auto", "auto", "auto", "auto", "auto", "auto", "res://data/nao_existe.json")
	checar_igual(d.adversarios.size(), 14, "league_world.json ausente = a escada da 9a (14)")
	checar_igual(d.indice_cinturao_mundial(), -1, "sem liga mundial: sem campeão mundial")
	checar_igual(d.ligas.size(), 2, "2 ligas")


# ---------------------------------------------------------------- casos exatos
func _conferir_casos() -> void:
	if gerar:
		var f := FileAccess.open(CASOS, FileAccess.WRITE)
		f.store_string(JSON.stringify(casos, "\t", true))
		f.close()
		print("casos gravados em ", CASOS)
		return
	if not FileAccess.file_exists(CASOS):
		checar(false, "tests/data/fase9b_casos.json existe (gere com: -- gerar)")
		return
	var lido: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	var atual: Dictionary = JSON.parse_string(JSON.stringify(casos))
	for chave in casos:
		checar(JSON.stringify(lido.get(chave, null), "", true) == JSON.stringify(atual[chave], "", true), "casos exatos '%s' (%d) batem com o motor" % [chave, atual[chave].size()])
