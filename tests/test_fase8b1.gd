extends "res://tests/test_fase8a1.gd"
## Fase 8b1 (liga nacional): escada com os 4 nacionais, casos exatos contra tools/sim/fase8b1_sim.py (192), sinais novos da trava,
## o James preparado (estudo da escola), cinturao nacional, save antigo. Reaproveita os auxiliares do teste da 8a1.
## Tudo em user://test/, nunca o save real. Design: docs/fases/fase8b1-design.md.

const CASOS_8B := "res://tests/data/fase8b1_casos.json"
const NACIONAIS := ["opp_nac_1", "opp_nac_2", "opp_james_nac", "opp_nac_champ"]
const TIPOS_ARTE := {"fast_hands": ["boxing", 1], "counter_punch": ["boxing", 2], "submission": ["bjj", 1],
	"top_control": ["bjj", 2], "shin": ["muay_thai", 1], "thai_clinch": ["muay_thai", 2]}


func rodar_testes() -> void:
	dados = FightData.carregar()
	gym = GymData.carregar()
	_teste_dados_8b()
	_teste_casos_exatos()
	_teste_sinais_novos()
	_teste_estudo()
	_teste_falas_e_placar()
	_teste_escada_ate_o_campeao()
	_teste_save_antigo_8b()


# adversario como o jogo monta: o James preparado leva guarda + a trava do jeito estudado (como PV[estudado] do simulador)
func _adv_estudo(id: String, estudado: String) -> Array:
	var o := dados.adversario(id)
	var a: Array = [o.strength, o.agility, o.endurance]
	var pv: Dictionary = o.get("passive", {})
	if pv.has("study"):
		var p := {"id": pv.id}
		if pv.has("guard"):
			p["guard"] = pv.guard
		if estudado != "" and pv.study.has(estudado):
			p["locks"] = {estudado: pv.study[estudado]}
		a.append(p)
	elif not pv.is_empty():
		a.append(pv)
	return a


func _gs_no_james(nome: String, arte: String, passiva: int) -> Node:
	var gs := _novo(nome, "")
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte(arte, passiva)
	gs.indice_escada = 12
	gs.local_id = "center"
	gs.permanente["career_number"] = 3
	gs.atributos = {"strength": 4.0e8, "agility": 1.28e9, "endurance": 1.84e9}
	gs.fight_day = 1
	gs.segundos_campanha = 1.0e9
	return gs


# --- Dados ---
func _teste_dados_8b() -> void:
	checar_igual(dados.adversarios.size(), 22, "escada = 6 + 4 regionais + 4 nacionais + 4 mundiais (9b) + o urso (10d1) + o ciborgue (10d2)")
	checar_igual(dados.adversarios.slice(10, 14).map(func(a: Dictionary) -> String: return a.id), NACIONAIS, "ordem da liga nacional")
	checar_igual(dados.ligas.size(), 4, "quatro ligas lidas (9b: a mundial; 10d1: a secreta)")
	checar_igual(dados.arena_da_liga(dados.adversario("opp_nac_1")), "arena_nacional", "arena nacional por liga")
	checar_igual(dados.arena_da_liga(dados.adversario("opp_reg_1")), "arena_regional", "arena regional continua")
	checar_igual(dados.indice_cinturao_nacional(), 13, "o campeao da o cinturao nacional")
	checar(dados.adversario("opp_nac_champ").national_belt and dados.adversario("opp_james_nac").rival == "james", "national_belt e rival lidos")
	checar(dados.adversario("opp_james_nac").passive.study.has("shin") and dados.adversario("opp_james_nac").passive.has("guard"), "passive.study lido")
	checar_igual(float(dados.adversario("opp_nac_champ").strength), 2.4e9, "campeao 9,2B (2,4B de forca)")
	checar_igual(int(dados.adversario("opp_james_nac").prep_days), 18, "James preparado: 18 dias")
	var sem := FightData.carregar(FightData.CAMINHO_LUTAS, FightData.CAMINHO_ADVERSARIOS, FightData.CAMINHO_LOJA, FightData.CAMINHO_CARREIRA,
		FightData.CAMINHO_ARVORE, "auto", "auto", "auto", "user://test/nao_existe.json")
	checar_igual(sem.adversarios.size(), 10, "arquivo nacional ausente = jogo da 8a2/8a1")


# --- Casos exatos contra o simulador ---
func _teste_casos_exatos() -> void:
	if not FileAccess.file_exists(CASOS_8B):
		checar(false, "tests/data/fase8b1_casos.json existe")
		return
	var casos: Array = JSON.parse_string(FileAccess.get_file_as_string(CASOS_8B)).exatos
	var iguais := 0
	var primeira := ""
	_soma_dif = 0.0
	_max_dif = 0.0
	for c in casos:
		var m := _motor(str(c.art), int(c.passive), float(c.extra))
		var adv := _adv_estudo(str(c.opponent_id), str(c.get("studied", "")))
		var r := m.lutar_com_sorteios(c.player, adv, c.tactic, PackedFloat64Array(c.draws), true)
		var erro := _comparar(m, r, c, adv)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s, %s, estudo '%s')" % [erro, c.opponent_id, c.art, c.tactic, str(c.get("studied", ""))]
	checar_igual(iguais, casos.size(), "GDScript = Python em %d lutas nacionais%s" % [casos.size(), "" if primeira == "" else " | 1a falha: " + primeira])
	checar_igual(casos.size(), 192, "192 casos exatos")
	checar(_soma_dif / casos.size() <= 0.04 and _max_dif <= 0.2, "chance de 200 lutas bate com o Python (media %.3f, max %.3f)" % [_soma_dif / casos.size(), _max_dif])


# --- Sinais novos (LEU O CONTRA, PERNA DE PAU, SAIU DA CHAVE) ---
func _teste_sinais_novos() -> void:
	# campeao: trava os 6 jeitos; o sinal aparece para cada um e os eventos marcados batem com opp_blocks
	var adv := _adv("opp_nac_champ")
	for tipo in TIPOS_ARTE:
		var m := _motor(str(TIPOS_ARTE[tipo][0]), int(TIPOS_ARTE[tipo][1]))
		var tot := 0
		var marcados_ok := true
		for s in range(1, 301):
			for tat in ["aggressive", "defensive", "counter"]:
				var r := m.lutar([adv[0] * 0.9, adv[1] * 0.9, adv[2] * 0.9], adv, tat, s, true)
				tot += int(r.opp_blocks)
				var n := 0
				for e in r.events:
					n += 1 if e.opp_block else 0
				if n != int(r.opp_blocks):
					marcados_ok = false
		checar(tot > 0, "campeao x %s: o sinal da trava aparece (%d em 300 lutas)" % [tipo, tot])
		checar(marcados_ok, "campeao x %s: eventos marcados = opp_blocks" % tipo)
	# Nacional 1 so trava o contragolpe, Nacional 2 so o rodado: os outros jeitos nao veem sinal
	for par in [["opp_nac_1", "boxing", 1], ["opp_nac_1", "muay_thai", 1], ["opp_nac_2", "bjj", 1], ["opp_nac_2", "boxing", 2]]:
		var mm := _motor(str(par[1]), int(par[2]))
		var a2 := _adv(str(par[0]))
		var tot2 := 0
		for s in range(1, 101):
			tot2 += int(mm.lutar([a2[0] * 1.5, a2[1] * 1.5, a2[2] * 1.5], a2, "aggressive", s, false).opp_blocks)
		checar_igual(tot2, 0, "%s x %s/%d: sem trava para o jeito, sem sinal" % [par[0], par[1], par[2]])
	# a trava muda o resultado so quando o sinal aparece: sem sinal, a luta e a mesma que sem a passiva dele
	var m3 := _motor("boxing", 2)
	var a3 := _adv("opp_nac_1")
	var a3s := [a3[0], a3[1], a3[2]]
	var iguais := true
	for s in range(1, 121):
		var jog := [a3[0] * 1.5, a3[1] * 1.5, a3[2] * 1.5]
		var com := m3.lutar(jog, a3, "aggressive", s, false)
		var sem := m3.lutar(jog, a3s, "aggressive", s, false)
		if int(com.opp_blocks) == 0 and (com.win != sem.win or com.ko != sem.ko):
			iguais = false
	checar(iguais, "Nacional 1: sem sinal = o mesmo resultado que sem a passiva (mesmo sorteio)")


# --- James preparado: o estudo ---
func _teste_estudo() -> void:
	var gs := _gs_no_james("f8b1_estudo", "boxing", 1)
	# treino com a chance so da guarda ja acima de 5% (a curva e um degrau: ~0 abaixo de x0,9 e ~92% em x1,0): procura a escala
	var base := _adv_estudo("opp_james_nac", "")
	var mb := _motor("boxing", 1)
	var s_ok := 1.0
	for k in 61:
		var s := 0.7 + 0.01 * k
		if mb.chance([base[0] * s, base[1] * s, base[2] * s], base, "aggressive", 200) >= 0.05:
			s_ok = s
			break
	gs.atributos = {"strength": base[0] * s_ok, "agility": base[1] * s_ok, "endurance": base[2] * s_ok}
	var opp: Dictionary = gs.proximo_adversario()
	checar_igual(str(opp.id), "opp_james_nac", "a 13a luta (indice 12) e o James preparado")
	# 1) nunca estudou (1a vez da linhagem / save antigo): so a guarda
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0}
	checar_igual(gs.james_estudou(), "", "sem vitoria anterior: nada estudado")
	var p0: Dictionary = gs.previa()
	checar(not gs.passiva_do_adversario(opp).has("locks") and gs.passiva_do_adversario(opp).has("guard"), "sem estudo: so a guarda")
	checar(str(p0.opp_studied) == "" and bool(p0.opp_passive_hits), "previa: opp_studied vazio e atrapalha pela guarda")
	checar_igual(str(p0.opp_passive_hits_text), gs.texto_ui("opp_passive_guard_hits", ""), "previa: linha da guarda")
	var chance_guarda: float = p0.risks.aggressive.chance
	# 2) vitoria de campanha anterior com o MESMO jeito: ele estudou o seu
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 2, "prev_win_type": ""}
	checar_igual(gs.james_estudou(), "fast_hands", "vitoria da campanha anterior: estudado")
	var p1: Dictionary = gs.previa()
	checar(gs.passiva_do_adversario(opp).locks.has("fast_hands"), "estudo: a trava do seu jeito entra")
	checar_igual(str(p1.opp_studied), "fast_hands", "previa: opp_studied = fast_hands")
	checar_igual(str(p1.opp_passive_hits_text), gs.preencher(gs.texto_ui("opp_passive_studied", ""), {"jeito": gs.texto_ui("passive_boxing_name", "MÃO RÁPIDA").to_upper()}), "previa: ELE ESTUDOU O SEU ...")
	checar(p1.risks.aggressive.chance < chance_guarda, "estudou o seu jeito: a chance cai (%.3f < %.3f)" % [p1.risks.aggressive.chance, chance_guarda])
	# a chance mostrada = a do motor com a passiva montada pelo simulador (honesta por construcao)
	var jog := [gs.atributos.strength, gs.atributos.agility, gs.atributos.endurance]
	var m := _motor("boxing", 1)
	checar_igual(snappedf(float(gs.motor.chance_detalhada(jog, _adv_estudo("opp_james_nac", "fast_hands"), "aggressive").chance), 1e-9),
		snappedf(float(p1.risks.aggressive.chance), 1e-9), "a luta usa a mesma passiva da previa (estudado)")
	# 3) estudou OUTRO jeito: so a guarda, com a linha "VOCE MUDOU"
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "thai_clinch", "last_win_campaign": 1, "prev_win_type": ""}
	var p2: Dictionary = gs.previa()
	checar_igual(str(p2.opp_studied), "thai_clinch", "outro jeito: opp_studied = thai_clinch")
	checar_igual(str(p2.opp_passive_hits_text), gs.preencher(gs.texto_ui("opp_passive_studied_other", ""), {"jeito": gs.texto_ui("passive_thai_clinch_name", "CLINCH").to_upper()}), "previa: VOCE MUDOU")
	checar_igual(snappedf(float(p2.risks.aggressive.chance), 1e-9), snappedf(chance_guarda, 1e-9), "outro jeito: a chance e a da guarda")
	# 4) vitoria na MESMA campanha nao conta: usa o `prev`
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 3, "prev_win_type": "shin"}
	checar_igual(gs.james_estudou(), "shin", "vitoria da mesma campanha: vale o prev")
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 3, "prev_win_type": ""}
	checar_igual(gs.james_estudou(), "", "so a vitoria da mesma campanha: nada estudado")
	# info da luta: block_kind, studied e read_tape
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 2, "prev_win_type": ""}
	var info: Dictionary = gs.lutar()
	checar(bool(info.opp_passive.read_tape) and str(info.opp_passive.studied) == "fast_hands" and str(info.opp_passive.block_kind) == "fast_hands", "info: read_tape, studied e block_kind")
	checar(str(info.opp_passive.block_text) != "", "info: texto do sinal da trava")
	checar(info.has("screen_marks"), "info: marcas do telao (%d)" % info.get("screen_marks", []).size())
	checar_igual(str(info.arena), "arena_nacional", "luta nacional na arena nacional")
	gs.concluir_luta()
	_liberar(gs)
	# o campeao: METADE; Nacional 1 contra quem nao e Contragolpista: nao atrapalha
	var g2 := _gs_no_james("f8b1_prev2", "boxing", 1)
	g2.indice_escada = 13
	var pc: Dictionary = g2.previa()
	checar(bool(pc.opp_passive_hits) and str(pc.opp_passive_hits_text).contains("METADE"), "campeao: ATRAPALHA ... (METADE)")
	g2.indice_escada = 10
	var pn: Dictionary = g2.previa()
	checar(not bool(pn.opp_passive_hits), "Nacional 1 nao atrapalha a Mao rapida")
	_liberar(g2)


# --- Falas do James preparado e placar nacional ---
func _teste_falas_e_placar() -> void:
	var gs := _gs_no_james("f8b1_falas", "boxing", 1)
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0}
	checar(gs.james_intro_pendente(), "James nacional: a apresentacao vale na 1a vez da campanha")
	checar_igual(gs._nacional.situacao_intro(), "first", "nada estudado: grupo first")
	gs.escola["rival"]["last_win_type"] = "fast_hands"
	gs.escola["rival"]["last_win_campaign"] = 1
	checar_igual(gs._nacional.situacao_intro(), "studied", "estudou o seu: grupo studied")
	gs.escola["rival"]["last_win_type"] = "shin"
	checar_igual(gs._nacional.situacao_intro(), "changed", "estudou outro: grupo changed")
	var info: Dictionary = gs.lutar()
	checar(info.intro_lines.size() >= 1, "lutar() traz as falas do James nacional")
	checar(gs.rival_spoke.before_nac and not gs.rival_spoke.before, "before_nac gravado; o `before` do regional intacto")
	checar(str(info.outro_line).begins_with("rival_jn_after_"), "fala de depois do grupo rival_jn_after")
	checar(gs.rival_spoke.after_nac, "after_nac gravado ao lutar")
	checar_igual(gs.luta_atual().get("intro_lines", []), [], "reabrir nao repete")
	var salvo: Dictionary = gs.para_save()
	checar(salvo.career.rival_spoke.before_nac and salvo.career.rival_spoke.after_nac, "o save leva before_nac / after_nac")
	checar(not gs.james_intro_pendente() and gs.fala_depois_james(true) == "", "2a vez na campanha: nada")
	var jogo := {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12}
	gs.luta["player"] = {"strength": jogo.strength, "agility": jogo.agility, "endurance": jogo.endurance}
	var r: Dictionary = gs.concluir_luta()
	var rv: Dictionary = gs.rival()
	checar_igual(int(rv.nac_met), 1, "placar nacional: 1 encontro")
	checar_igual(int(rv.met), 1, "placar regional nao mexe")
	if bool(r.win):
		checar_igual(int(rv.nac_school_wins), 1, "placar nacional: 1 vitoria")
		checar_igual(str(rv.last_win_type), "fast_hands", "vitoria grava o jeito da escola")
		checar_igual(int(rv.last_win_campaign), 3, "vitoria grava a campanha")
		checar_igual(str(rv.prev_win_type), "shin", "o ultimo anterior (outra campanha) passa para prev")
	_liberar(gs)
	# depois: grupos win/lose x first/many pelo placar nacional
	var g2 := _gs_no_james("f8b1_falas2", "boxing", 1)
	g2.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "nac_met": 0}
	checar_igual(g2.fala_depois_james(true), "rival_jn_after_lose_first_1", "James perdeu, 1a luta nacional")
	checar_igual(g2.fala_depois_james(false), "rival_jn_after_win_first_1", "James venceu, 1a luta nacional")
	g2.escola["rival"]["nac_met"] = 2
	checar_igual(g2.fala_depois_james(true), "rival_jn_after_lose_many_1", "James perdeu, ja se encontraram")
	checar_igual(g2.fala_depois_james(false), "rival_jn_after_win_many_1", "James venceu, ja se encontraram")
	_liberar(g2)
	# o James regional tambem grava o jeito
	var g3 := _novo("f8b1_regional", "boxing")
	g3.permanente["career_number"] = 2
	g3.indice_escada = 9
	g3.local_id = "gym"
	g3.fight_day = 1
	g3.segundos_campanha = 1.0e9
	g3.atributos = {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12}
	g3.lutar()
	g3.concluir_luta()
	checar_igual(str(g3.rival().last_win_type), "fast_hands", "vitoria sobre o James regional grava o jeito")
	checar_igual(int(g3.rival().last_win_campaign), 2, "...e a campanha")
	checar(gs_estado_escada_ok(g3), "depois do James regional: proximo e o Nacional 1 (centro): pede a mudanca")
	_liberar(g3)


func gs_estado_escada_ok(g: Node) -> bool:
	return g.estado_escada() == "move" and g.cinturao_regional() and g.liga_nacional_existe() and g.indice_escada == 10


# --- Escada ate o campeao: cinturao nacional e campos ---
func _teste_escada_ate_o_campeao() -> void:
	var gs := _gs_no_james("f8b1_escada", "boxing", 1)
	gs.indice_escada = 10
	gs.permanente["regional_belts"] = 1
	checar(gs.liga_nacional_aberta() and not gs.cinturao_nacional(), "liga nacional aberta, sem cinturao ainda")
	gs.atributos = {"strength": 1.0e13, "agility": 1.0e13, "endurance": 1.0e13}
	var vistos: Array = []
	var ultimo: Dictionary = {}
	for i in 4:
		var opp: Dictionary = gs.proximo_adversario()
		if opp.is_empty():
			break
		gs.fight_day = 1
		gs.segundos_campanha = 1.0e9
		gs.lutar()
		ultimo = gs.concluir_luta()
		vistos.append(str(opp.id))
		if not bool(ultimo.win):
			break
	checar_igual(vistos, NACIONAIS, "a escada termina no campeao nacional")
	checar(gs.estado_escada() == "move" and gs.cinturao_nacional(), "depois do campeao: cinturao nacional e a liga mundial pede o complexo (9b)")
	checar(bool(ultimo.get("national_belt", false)) and bool(ultimo.get("first_national_belt", false)), "resumo: national_belt e first_national_belt")
	checar_igual(int(gs.permanente.national_belts), 1, "linhagem: 1 cinturao nacional")
	checar_igual(int(gs.permanente.first_national_belt_campaign), gs.numero_carreira(), "linhagem: campanha do 1o cinturao nacional")
	checar(gs.marco("national_belt_first"), "marco do 1o cinturao nacional")
	gs.cinturao = true
	var fim: Dictionary = gs.aposentar()
	checar_igual(int(fim.summary.belts), 3, "summary.belts conta os 3 cinturoes")
	var roster: Array = gs.escola.get("roster", [])
	checar(roster.is_empty() or bool(roster.back().get("national_belt", false)), "roster com national_belt")
	# o save leva e valida os campos novos
	var salvo: Dictionary = gs.para_save()
	checar_igual(int(salvo.permanent.national_belts), 1, "save: national_belts")
	gs.aplicar_save(salvo)
	checar_igual(int(gs.permanente.national_belts), 1, "save recarregado: national_belts")
	_liberar(gs)
	# 1o discipulo com a fala de abertura da liga: marco ao mudar para o centro com a liga aberta
	var g2 := _novo("f8b1_mudar", "")
	g2.lutas.calendario["seconds_per_day"] = 30.0
	g2.indice_escada = 10
	g2.permanente["regional_belts"] = 1
	g2.local_id = "gym"
	g2.fight_day = -1
	g2.dinheiro = 1.0e12
	checar(g2.estado_escada() == "move", "depois do James: pede o centro")
	checar(g2.mudar(), "MUDAR para o centro")
	checar(g2.marco("national_league_opened"), "marco da liga nacional na chegada ao centro")
	checar(g2.fight_day > 0 and g2.fight_day - g2.dia_campanha() == int(dados.adversario("opp_nac_1").prep_days) + int(g2._arvore._b("prep_days_bonus")) + int(g2._arvore._b("league_prep_days_bonus")),
		"folga cheia (16 dias) para o Nacional 1 (fight_day %d, dia %d)" % [g2.fight_day, g2.dia_campanha()])
	_liberar(g2)


# --- Save antigo e validacao ---
func _teste_save_antigo_8b() -> void:
	# save antigo da 8a2 parado no centro com ladder_index 10 (o "fim" de antes): abre com o Nacional 1 e folga cheia
	var gs := _novo("f8b1_antigo", "boxing")
	gs.indice_escada = 10
	gs.local_id = "center"
	gs.permanente["regional_belts"] = 1
	gs.fight_day = -1
	var estado: Dictionary = gs.para_save()
	estado.career["ladder_index"] = 10
	estado.career["fight_day"] = -1
	estado.career.erase("rival_spoke")
	estado.school.erase("rival")
	estado.permanent.erase("national_belts")
	estado.school.milestones.erase("national_league_opened")
	gs.aplicar_save(estado)
	checar(not gs.escada_completa() and gs.proximo_adversario().id == "opp_nac_1", "save no centro com indice 10 abre com o Nacional 1")
	checar(gs.fight_day > 0 and gs.fight_day - gs.dia_campanha() == int(dados.adversario("opp_nac_1").prep_days) + int(gs._arvore._b("prep_days_bonus")) + int(gs._arvore._b("league_prep_days_bonus")),
		"folga cheia para o Nacional 1")
	checar(gs.marco("national_league_opened"), "marco da liga nacional gravado ao carregar")
	checar(gs.rival_spoke.has("before_nac") and not gs.rival_spoke.before_nac and gs.james_estudou() == "", "campos novos ausentes = padrao")
	# save antigo na academia depois do James: pede o MUDAR (o relogio nao conta ate chegar)
	gs.local_id = "gym"
	checar(gs.estado_escada() == "move", "na academia depois do James: pede a mudanca")
	# validacao: tipo desconhecido vira vazio; campanha maior que a atual e cortada; wins > met corrige
	var ruim: Dictionary = gs.para_save()
	ruim.school["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "nac_met": 1, "nac_school_wins": 4,
		"last_win_type": "capoeira", "prev_win_type": "shin", "last_win_campaign": 999}
	ruim.career["rival_spoke"] = {"before": false, "after": false, "before_nac": "sim", "after_nac": true}
	gs.aplicar_save(ruim)
	var rv: Dictionary = gs.rival()
	checar_igual(str(rv.last_win_type), "", "jeito desconhecido = vazio")
	checar_igual(str(rv.prev_win_type), "shin", "jeito valido mantido")
	checar_igual(int(rv.last_win_campaign), gs.numero_carreira(), "campanha da vitoria > atual = atual")
	checar_igual(int(rv.nac_met), 4, "nac_school_wins > nac_met corrige o nac_met")
	checar(not gs.rival_spoke.before_nac and gs.rival_spoke.after_nac, "rival_spoke: so booleano de verdade")
	_liberar(gs)
