class_name FightData
extends RefCounted
## Definições da Fase 3 lidas de data/*.json: combate, táticas, risco, adversários, loja e Legado.
## Mesma regra da Fase 2: campo faltando, tipo errado ou fora da faixa usa o padrão e avisa no console;
## campo desconhecido é ignorado; item com id vazio ou repetido é ignorado.

const CAMINHO_LUTAS := "res://data/fights.json"
const CAMINHO_ADVERSARIOS := "res://data/opponents.json"
const CAMINHO_LIGA := "res://data/league_regional.json"  # 8a1: a liga regional entra na escada depois do Kid
const CAMINHO_LIGA_NACIONAL := "res://data/league_national.json"  # 8b1: a liga nacional entra depois dos regionais
const CAMINHO_LIGA_MUNDIAL := "res://data/league_world.json"  # 9b: a liga mundial entra depois da nacional
const CAMINHO_LIGA_SECRETA := "res://data/league_secret.json"  # 10d1: o torneio secreto (o urso) entra depois do campeão mundial
const TIPOS_PASSIVA_JOGADOR := ["fast_hands", "submission", "shin", "counter_punch", "top_control", "thai_clinch", "sheet"]  # 10c2: sheet = O LENÇOL (só plano B)
const CAMINHO_LOJA := "res://data/shop.json"
const CAMINHO_CARREIRA := "res://data/career.json"
const CAMINHO_ARVORE := "res://data/skill_tree.json"
const CAMINHO_CENTRO := "res://data/center.json"  # 8a2: região CENTRO e nós da árvore
const CAMINHO_ELITE := "res://data/elite.json"  # 8b2: região ELITE e nós da árvore
const CAMINHO_LINHAGEM := "res://data/linhagem.json"  # 9a2: região LINHAGEM e nós da árvore
const CAMINHO_RONDA := "res://data/ronda.json"  # Ronda: região GATO PRETO e nós da árvore
const CAMINHO_DOJO := "res://data/dojo.json"  # 10f2: região DOJO (bloco skill_tree do dojo.json)
const CAMINHO_TEMPLO := "res://data/temple.json"  # 9c2: região TEMPLO e os 2 degraus de "começar mais à frente"

# Tipos de efeito da árvore (Fase 4). Tipo desconhecido: nó ignorado.
const TIPOS_EFEITO := ["click_bonus", "passive_bonus", "money_bonus", "fame_bonus", "defeat_share_bonus", "metronome_start", "preview_percent", "art_rule_bonus",
		# Fase 5.4
		"rope_installed", "start_generator", "prep_days_bonus", "crew_click_bonus", "gym_training_bonus", "art_fight_bonus", "legacy_bonus",
			# Ronda Noturna: dias de preparo só nas lutas da liga regional
			"league_prep_days_bonus",
			# Polimento 1 P1d: nós do fim de ramo
			"frenzy_bonus", "sponsor_early", "crew_tier_mult", "start_money", "arrival_generator", "perk_bonus", "metronome_cap", "night_money",
				# 9a2: LINHAGEM (segunda arte e força do plano B)
				"second_art", "plan_b_bonus",
					# 9c2: cada degrau comprado adianta o começo da campanha em um local
					"start_location"]
# 9a2: tipos que só aparecem em `bonus_ativos()` quando algum nó deles vale (a foto de quem não compra fica igual à da main)
const TIPOS_EFEITO_9A := ["second_art", "plan_b_bonus", "start_location"]
# Intervalo mínimo do Metrônomo (garante <= 1,5 soco/s mesmo com dado errado) e máximo.
const METRONOMO_INTERVALO_MIN := 0.3
const METRONOMO_INTERVALO_MAX := 60.0

# chave -> [padrão, mínimo, máximo]
const PADRAO_COMBATE := {
	"general_share": [0.10, 0.0, 1.0],
	"life_base": [100.0, 0.0, 1.0e12], "life_per_endurance": [5.0, 0.0, 1.0e12],
	"damage_base": [10.0, 0.0, 1.0e12], "damage_per_strength": [1.0, 0.0, 1.0e12],
	"reduction_max": [0.5, 0.0, 1.0],
	"crit_base": [0.05, 0.0, 1.0], "crit_gain": [0.50, 0.0, 1.0], "crit_multiplier": [2.0, 0.0, 1.0e6],
	"dodge_base": [0.03, 0.0, 1.0], "dodge_gain": [0.50, 0.0, 1.0], "dodge_cap": [0.75, 0.0, 1.0],
	"damage_spread": [0.15, 0.0, 1.0],
	"first_attack": [0.9, 0.0, 1.0e6], "attack_interval": [1.8, 0.001, 1.0e6], "counter_delay": [0.5, 0.0, 1.0e6],
	"time_limit": [16.0, 0.0, 1.0e6], "min_ko_time": [5.0, 0.0, 1.0e6], "round_length": [6.0, 0.001, 1.0e6],
	"intro_seconds": [1.5, 0.0, 1.0e6], "outro_seconds": [1.5, 0.0, 1.0e6],
}
const PADRAO_TATICAS := [
	{"id": "aggressive", "damage_mult": 1.35, "taken_mult": 1.25, "pierce": 0.5, "counter_mult": 0.0, "crit_guard": 0.0},
	{"id": "defensive", "damage_mult": 0.85, "taken_mult": 0.85, "crit_guard": 1.0, "block": true},
	{"id": "counter", "damage_mult": 0.90, "dodge_mult": 2.0, "counter_mult": 1.0},
]
const PADRAO_TATICA := "defensive"
const PADRAO_ADVERSARIOS := [
	{"id": "opp_warmup", "strength": 1200, "agility": 100, "endurance": 800, "prize_money": 50, "prize_fame": 10, "belt": false},
	{"id": "opp_strong", "strength": 27000, "agility": 1400, "endurance": 5400, "prize_money": 150, "prize_fame": 30, "belt": false},
	{"id": "opp_fast", "strength": 20000, "agility": 110000, "endurance": 6000, "prize_money": 800, "prize_fame": 60, "belt": false},
	{"id": "opp_tank", "strength": 78000, "agility": 58000, "endurance": 490000, "prize_money": 1000, "prize_fame": 100, "belt": true},
]
const PADRAO_GERADORES_PAGOS := [
	{"id": "gen_paid_1", "base_cost": 50, "growth": 1.6, "production": 25, "draw_thresholds": [1, 4]},
]
const PADRAO_LUVAS := [
	{"id": "glove_l1", "cost": 120, "click_multiplier": 2},
	{"id": "glove_l2", "cost": 500, "click_multiplier": 2},
	{"id": "glove_l3", "cost": 1200, "click_multiplier": 2},
	{"id": "glove_l4", "cost": 2500, "click_multiplier": 2},
]
const PADRAO_CARREIRA := {"legacy_per_fame": 2.0, "belt_legacy_bonus": 100, "defeat_share": 0.5,
	"retire_share": 1.0, "retire_belt_bonus_share": 0.5}

var combate: Dictionary = {}
var taticas: Array[Dictionary] = []
var tatica_padrao := PADRAO_TATICA
var risco: Dictionary = {}
var motivo: Dictionary = {}
var adversarios: Array[Dictionary] = []
var liga: Dictionary = {}  # 8a1: {id, after, location, fight_arena} da liga regional ({} = sem liga)
var ligas: Array[Dictionary] = []  # 8b1: todas as ligas lidas, na ordem (regional, nacional); cada uma com a sua fight_arena
var geradores_pagos: Array[Dictionary] = []
var luva_id := "glove_shop"
var luva_base: Dictionary = {}
var luvas: Array[Dictionary] = []
var carreira: Dictionary = {}
var calendario: Dictionary = {}  # Fase 5.3: career.json -> calendar (seconds_per_day 0 = sem calendário)
# Visual: golpes seguidos para encher a barra de ESPECIAL (fights.json -> presentation.special_hits)
var golpes_especial := 5
# Fase 4
var ramos: Array[Dictionary] = []  # {id, name}
var arvore: Array[Dictionary] = []  # nós válidos, na ordem do arquivo
var regioes: Array[Dictionary] = []  # Fase 5.4: {id, name, lock, icon}
var mapa_arvore: Dictionary = {"unit_px": 40.0}  # Fase 5.4: bloco "map" do skill_tree.json
var school_gear: Dictionary = {}  # P1d: Material da escolinha (loja em $); {} = não existe
var school_class: Dictionary = {}  # P1d: Aula na escolinha (em Treino); {} = não existe
var metronomo: Dictionary = {}  # {id, name, description, appears_as, levels: [...]} (levels vazio = sem Metrônomo)
var crew_click: Dictionary = {}  # Fase 5.2: {id, cost, crew_share, icon, name, description, appears_as} ({} = sem a melhoria)


static func carregar(caminho_lutas: String = CAMINHO_LUTAS, caminho_adversarios: String = CAMINHO_ADVERSARIOS,
		caminho_loja: String = CAMINHO_LOJA, caminho_carreira: String = CAMINHO_CARREIRA, caminho_arvore: String = CAMINHO_ARVORE,
		caminho_liga: String = "auto", caminho_centro: String = "auto", caminho_ronda: String = "auto",
		caminho_liga_nacional: String = "auto", caminho_elite: String = "auto", caminho_linhagem: String = "auto", caminho_liga_mundial: String = "auto", caminho_templo: String = "auto", caminho_liga_secreta: String = "auto", caminho_dojo: String = "auto") -> FightData:
	var d := FightData.new()
	d._ler_lutas(TrainingData._ler_json(caminho_lutas))
	d._ler_adversarios(TrainingData._ler_json(caminho_adversarios))
	# 8a1: a liga entra no fim da escada. "auto" = só com o arquivo de adversários de sempre (testes com outro arquivo seguem sem liga).
	# 8b1: a liga nacional só entra com a regional de sempre (caminho_liga "auto" e o arquivo lido); depois dos 4 regionais.
	var liga_auto := caminho_liga == "auto"
	if caminho_liga == "auto":
		caminho_liga = CAMINHO_LIGA if caminho_adversarios == CAMINHO_ADVERSARIOS else ""
	if caminho_liga != "" and FileAccess.file_exists(caminho_liga):
		d._ler_liga(TrainingData._ler_json(caminho_liga))
		if caminho_liga_nacional == "auto":
			caminho_liga_nacional = CAMINHO_LIGA_NACIONAL if liga_auto else ""
		if caminho_liga_nacional != "" and FileAccess.file_exists(caminho_liga_nacional) and not d.liga.is_empty():
			d._ler_liga(TrainingData._ler_json(caminho_liga_nacional))
			# 9b: a liga mundial só entra com a nacional lida (o `after` dela é o campeão nacional); arquivo ausente = jogo da 9a
			if caminho_liga_mundial == "auto":
				caminho_liga_mundial = CAMINHO_LIGA_MUNDIAL if caminho_liga_nacional == CAMINHO_LIGA_NACIONAL else ""
			if caminho_liga_mundial != "" and FileAccess.file_exists(caminho_liga_mundial) and d.ligas.size() >= 2:
				d._ler_liga(TrainingData._ler_json(caminho_liga_mundial))
				# 10d1: o torneio secreto só entra com a mundial lida; arquivo ausente = jogo da 10c2
				if caminho_liga_secreta == "auto":
					caminho_liga_secreta = CAMINHO_LIGA_SECRETA if caminho_liga_mundial == CAMINHO_LIGA_MUNDIAL else ""
				if caminho_liga_secreta != "" and FileAccess.file_exists(caminho_liga_secreta) and d.ligas.size() >= 3:
					d._ler_liga(TrainingData._ler_json(caminho_liga_secreta))
	d._ler_loja(TrainingData._ler_json(caminho_loja))
	d._ler_carreira(TrainingData._ler_json(caminho_carreira))
	# 8a2: a região CENTRO e os 3 nós vêm de data/center.json (só com a árvore de sempre; arquivo ausente = árvore da 8a1).
	if caminho_centro == "auto":
		caminho_centro = CAMINHO_CENTRO if caminho_arvore == CAMINHO_ARVORE else ""
	# Ronda: a região GATO PRETO e os 3 nós vêm de data/ronda.json (mesma regra; arquivo ausente = árvore da 8a2).
	if caminho_ronda == "auto":
		caminho_ronda = CAMINHO_RONDA if caminho_arvore == CAMINHO_ARVORE else ""
	# 8b2: a região ELITE e os 4 nós vêm de data/elite.json (mesma regra; arquivo ausente = árvore da 8b1). Completa a vizinhança de `ctr_metro_8`.
	if caminho_elite == "auto":
		caminho_elite = CAMINHO_ELITE if caminho_arvore == CAMINHO_ARVORE else ""
	if caminho_linhagem == "auto":  # 9a2: região LINHAGEM (completa a vizinhança de `ctr_metro_8`)
		caminho_linhagem = CAMINHO_LINHAGEM if caminho_arvore == CAMINHO_ARVORE else ""
	if caminho_templo == "auto":  # 9c2: região TEMPLO e os degraus (completam a vizinhança de `ctr_metro_8` e `elt_pico`); arquivo ausente = árvore da 9c1
		caminho_templo = CAMINHO_TEMPLO if caminho_arvore == CAMINHO_ARVORE else ""
	if caminho_dojo == "auto":  # 10f2: região DOJO (completa a vizinhança de `tpl_bell`); só com o templo lido; arquivo ou bloco ausente = árvore da 10f1
		caminho_dojo = CAMINHO_DOJO if caminho_templo == CAMINHO_TEMPLO else ""
	d._ler_arvore(_arvore_com_centro(_arvore_com_centro(_arvore_com_centro(_arvore_com_centro(_arvore_com_centro(_arvore_com_centro(TrainingData._ler_json(caminho_arvore), caminho_centro), caminho_ronda), caminho_elite), caminho_linhagem), caminho_templo), caminho_dojo))
	return d


## 8a2: junta `skill_tree.region` e `skill_tree.nodes` do center.json à árvore lida (a região no fim das regiões, os nós no fim da lista).
static func _arvore_com_centro(arvore_json: Dictionary, caminho_centro: String) -> Dictionary:
	if caminho_centro == "" or not FileAccess.file_exists(caminho_centro) or arvore_json.is_empty():
		return arvore_json
	var st = TrainingData._ler_json(caminho_centro).get("skill_tree", null)
	if not (st is Dictionary):
		return arvore_json
	var r: Dictionary = arvore_json.duplicate(true)
	var regs = r.get("regions", [])
	var nos = r.get("nodes", [])
	if not (regs is Array) or not (nos is Array):
		return arvore_json
	if st.get("region", null) is Dictionary:
		regs.append(st.region)
	if st.get("nodes", null) is Array:
		# vizinho de um nó antigo ganha a volta no dado (a árvore de antes não é editada em disco)
		for novo in st.nodes:
			if not (novo is Dictionary) or not (novo.get("neighbors", null) is Array):
				continue
			for v in novo.neighbors:
				for antigo in nos:
					if antigo is Dictionary and str(antigo.get("id", "")) == str(v) and antigo.get("neighbors", null) is Array \
							and not (str(novo.get("id", "")) in antigo.neighbors):
						antigo.neighbors.append(str(novo.get("id", "")))
		nos.append_array(st.nodes)
	r["regions"] = regs
	r["nodes"] = nos
	return r


func tatica(id: String) -> Dictionary:
	for t in taticas:
		if t.id == id:
			return t
	return {}


func adversario(id: String) -> Dictionary:
	for a in adversarios:
		if a.id == id:
			return a
	return {}


## Índice do adversário que dá o cinturão (o 1º com `belt`), -1 se nenhum. Cinturão = a escada passou dele.
func indice_cinturao() -> int:
	for i in adversarios.size():
		if adversarios[i].belt:
			return i
	return -1


## 8a1: índice do adversário que dá o cinturão regional (o 1º com `regional_belt`), -1 se não há liga.
func indice_cinturao_regional() -> int:
	for i in adversarios.size():
		if adversarios[i].get("regional_belt", false):
			return i
	return -1


## 8a1: indice do ultimo adversario de fora da liga (o Kid): a escada de antes da liga termina nele.
func indice_do_kid() -> int:
	var k := adversarios.size() - 1
	while k > 0 and str(adversarios[k].get("league", "")) != "":
		k -= 1
	return k


## 8a1: arena da liga do adversário ("" se ele não é da liga).
func arena_da_liga(opp: Dictionary) -> String:
	var id := str(opp.get("league", ""))
	if id == "":
		return ""
	for l in ligas:
		if str(l.id) == id:
			return str(l.fight_arena)
	return ""


## 8b1: a liga com esse id ({} se não existe).
func liga_por_id(id: String) -> Dictionary:
	for l in ligas:
		if str(l.id) == id:
			return l
	return {}


## 8b1: índice do campeão nacional (o 1º com `national_belt`), -1 se não há liga nacional.
func indice_cinturao_nacional() -> int:
	for i in adversarios.size():
		if adversarios[i].get("national_belt", false):
			return i
	return -1


## 9b: índice do campeão mundial (o 1º com `world_belt`), -1 se não há liga mundial.
func indice_cinturao_mundial() -> int:
	for i in adversarios.size():
		if adversarios[i].get("world_belt", false):
			return i
	return -1


## Índice do 1º adversário que só luta em `local_id` (ex.: "gym"), -1 se nenhum.
func indice_primeiro_do_local(local_id: String) -> int:
	for i in adversarios.size():
		if adversarios[i].location == local_id:
			return i
	return -1


func indice_adversario(id: String) -> int:
	for i in adversarios.size():
		if adversarios[i].id == id:
			return i
	return -1


func gerador_pago(id: String) -> Dictionary:
	for g in geradores_pagos:
		if g.id == id:
			return g
	return {}


# --- Combate, táticas, risco, motivo ---

func _ler_lutas(dados: Dictionary) -> void:
	var c = dados.get("combat", {})
	if not (c is Dictionary):
		c = {}
	for chave in PADRAO_COMBATE:
		var p: Array = PADRAO_COMBATE[chave]
		combate[chave] = TrainingData._num(c, chave, p[0], p[1], p[2], "combat.")
	# Relações entre campos: se quebrarem, o bloco volta aos padrões.
	if not (combate.time_limit > combate.min_ko_time and combate.min_ko_time > 0.0):
		push_warning("FightData: time_limit deve ser > min_ko_time > 0; usando os padrões de tempo.")
		combate.time_limit = PADRAO_COMBATE.time_limit[0]
		combate.min_ko_time = PADRAO_COMBATE.min_ko_time[0]

	var pr = dados.get("presentation", {})
	if not (pr is Dictionary):
		pr = {}
	golpes_especial = int(TrainingData._num(pr, "special_hits", 5.0, 1.0, 50.0, "presentation."))

	var lista = dados.get("tactics", [])
	if not (lista is Array):
		lista = []
	var ids := {}
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: tática com id vazio ou repetido ('%s') ignorada." % id)
			continue
		ids[id] = true
		taticas.append(_montar_tatica(item, id))
	if taticas.is_empty():
		push_warning("FightData: nenhuma tática válida, usando as padrões.")
		for item in PADRAO_TATICAS:
			taticas.append(_montar_tatica(item, item.id))

	var padrao := str(dados.get("default_tactic", PADRAO_TATICA))
	if tatica(padrao).is_empty():
		if dados.has("default_tactic"):
			push_warning("FightData: default_tactic '%s' não existe, usando o padrão." % padrao)
		padrao = PADRAO_TATICA if not tatica(PADRAO_TATICA).is_empty() else taticas[0].id
	tatica_padrao = padrao

	var r = dados.get("risk", {})
	if not (r is Dictionary):
		r = {}
	risco = {
		"samples": int(_inteiro_faixa(r, "samples", 200, 20, 2000, "risk.")),
		"easy_min": TrainingData._num(r, "easy_min", 0.90, 0.0, 1.0, "risk."),
		"even_min": TrainingData._num(r, "even_min", 0.40, 0.0, 1.0, "risk."),
		"hud_refresh_seconds": TrainingData._num(r, "hud_refresh_seconds", 1.0, 0.05, 3600.0, "risk."),
	}
	if risco.easy_min <= risco.even_min:
		push_warning("FightData: risk.easy_min deve ser > risk.even_min; usando 0.90 / 0.40.")
		risco.easy_min = 0.90
		risco.even_min = 0.40

	var m = dados.get("reason", {})
	if not (m is Dictionary):
		m = {}
	motivo = {
		"delta_share": TrainingData._num(m, "delta_share", 0.25, 0.0, 1.0e6, "reason."),
		"delta_min": TrainingData._num(m, "delta_min", 10.0, 0.0, 1.0e12, "reason."),
		"target": TrainingData._num(m, "target", 0.90, 0.0, 1.0, "reason."),
		"search_steps": int(_inteiro_faixa(m, "search_steps", 14, 1, 40, "reason.")),
		"search_max_share": TrainingData._num(m, "search_max_share", 16.0, 0.0, 1.0e6, "reason."),
		"tactic_tip_gap": TrainingData._num(m, "tactic_tip_gap", 0.25, 0.0, 1.0, "reason."),
		"lead_ratio": TrainingData._num(m, "lead_ratio", 2.0, 1.0, 1.0e6, "reason."),
		# Pós-QA (design §16.5)
		"search_opp_share": TrainingData._num(m, "search_opp_share", 4.0, 0.0, 1.0e6, "reason."),
		"luck_min": TrainingData._num(m, "luck_min", 0.90, 0.0, 1.0, "reason."),
		"far_min_ratio": TrainingData._num(m, "far_min_ratio", 2.0, 1.0, 1.0e9, "reason."),
		"stat_life_min_pct": TrainingData._num(m, "stat_life_min_pct", 10.0, 0.0, 100.0, "reason."),
		"stat_stronger_min_ratio": TrainingData._num(m, "stat_stronger_min_ratio", 1.2, 1.0, 1.0e9, "reason."),
		"stat_stronger_x_ratio": TrainingData._num(m, "stat_stronger_x_ratio", 2.0, 1.0, 1.0e9, "reason."),
		"stat_stronger_cap_ratio": TrainingData._num(m, "stat_stronger_cap_ratio", 10.0, 1.0, 1.0e9, "reason."),
		"stat_dodge_min_pct": TrainingData._num(m, "stat_dodge_min_pct", 20.0, 0.0, 100.0, "reason."),
		"stat_dodge_min_attacks": TrainingData._num(m, "stat_dodge_min_attacks", 3.0, 0.0, 1000.0, "reason."),
		"stat_crits_min": TrainingData._num(m, "stat_crits_min", 2.0, 0.0, 1000.0, "reason."),
	}


func _montar_tatica(item: Dictionary, id: String) -> Dictionary:
	var t := {"id": id, "name": TrainingData._txt(item, "name", id.to_upper()), "hint": TrainingData._txt(item, "hint", "")}
	for chave in ["damage_mult", "taken_mult", "dodge_mult"]:
		t[chave] = _opcional(item, chave, 1.0, 0.0, 1.0e6, id)
	t["counter_mult"] = _opcional(item, "counter_mult", 0.0, 0.0, 1.0e6, id)
	for chave in ["pierce", "crit_guard", "dodge_bonus"]:
		t[chave] = _opcional(item, chave, 0.0, 0.0, 1.0, id)
	t["block"] = item.get("block", false) == true
	return t


# Campo opcional de tática: ausente usa o padrão em silêncio; inválido avisa.
func _opcional(d: Dictionary, chave: String, padrao: float, minimo: float, maximo: float, id: String) -> float:
	if not d.has(chave):
		return padrao
	return TrainingData._num(d, chave, padrao, minimo, maximo, id + ".")


static func _inteiro_faixa(d: Dictionary, chave: String, padrao: int, minimo: int, maximo: int, prefixo: String) -> float:
	var v := TrainingData._num(d, chave, float(padrao), float(minimo), float(maximo), prefixo)
	if v != floorf(v):
		push_warning("FightData: '%s%s' deve ser inteiro, usando %d." % [prefixo, chave, padrao])
		return float(padrao)
	return v


# --- Adversários ---

func _ler_adversarios(dados: Dictionary) -> void:
	var lista = dados.get("opponents", [])
	if not (lista is Array):
		lista = []
	var ids := {}
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: adversário com id vazio ou repetido ('%s') ignorado." % id)
			continue
		ids[id] = true
		adversarios.append(_montar_adversario(item, id, _padrao_adversario(id)))
	_avisar_ordem_de_locais()
	if adversarios.is_empty():
		push_warning("FightData: nenhum adversário válido, usando os padrões.")
		for item in PADRAO_ADVERSARIOS:
			adversarios.append(_montar_adversario(item, item.id, item))


# 8a1: liga regional. Arquivo inválido ou sem adversário bom = sem liga (a escada é a de antes). Adversário ruim sai com aviso.
func _ler_liga(dados: Dictionary) -> void:
	var lista = dados.get("opponents", [])
	if not (lista is Array) or adversarios.is_empty():
		return
	var liga_id := TrainingData._txt(dados, "id", "regional")
	var ids := {}
	for a in adversarios:
		ids[a.id] = true
	var novos: Array[Dictionary] = []
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: adversário da liga com id vazio ou repetido ('%s') ignorado." % id)
			continue
		ids[id] = true
		var a := _montar_adversario(item, id, _padrao_adversario(id))
		a["league"] = liga_id
		a["regional_belt"] = item.get("regional_belt", false) == true
		a["national_belt"] = item.get("national_belt", false) == true  # 8b1: o campeão nacional
		a["rival"] = str(item.get("rival", "")) if str(item.get("rival", "")) == "james" else ""  # 8b1: o James preparado
		a["passive"] = _validar_passiva_adv(item.get("passive", null), id)
		if liga_id == "world":  # 9b: campos só da liga mundial (o campeão); o resto da escada não ganha chave nova
			_campos_mundiais(a, item, id)
		if liga_id == "secret":  # 10d1: campos só do torneio secreto (o urso); o resto da escada não ganha chave nova
			_campos_secretos(a, item, id)
		novos.append(a)
	if novos.is_empty():
		return
	var depois := TrainingData._txt(dados, "after", "")
	if not ligas.is_empty() and indice_adversario(depois) < 0:
		push_warning("FightData: a liga '%s' abre depois de '%s', que não existe: ignorada." % [liga_id, depois])
		return
	adversarios.append_array(novos)
	var nova := {"id": liga_id, "after": depois, "location": TrainingData._txt(dados, "location", "gym"),
		"fight_arena": TrainingData._txt(dados, "fight_arena", "arena")}
	if liga_id == "secret":  # 10d1: nomes, arena e o convite (ids de texto; só apresentação)
		for chave in ["name", "short_name", "arena_name", "arena_line", "arena_rules_hover"]:
			nova[chave] = TrainingData._txt(dados, chave, "")
		var inv = dados.get("invite", null)
		if inv is Dictionary:
			var paper: Array = []
			for p in inv.get("paper", []):
				paper.append(str(p))
			nova["invite"] = {"object": TrainingData._txt(inv, "object", "secret_invite"), "on_object": TrainingData._txt(inv, "on_object", ""),
				"title": TrainingData._txt(inv, "title", ""), "line": TrainingData._txt(inv, "line", ""), "paper": paper,
				"next_label": TrainingData._txt(inv, "next_label", "secret_next"), "hover": TrainingData._txt(inv, "hover", ""),
				"coach_line": TrainingData._txt(inv, "coach_line", ""), "milestone": TrainingData._txt(inv, "milestone", "secret_invite_seen")}
	ligas.append(nova)
	if liga.is_empty():
		liga = nova


## 9b: campos do campeão mundial: world_belt, entry_again, falas do Osmar/James, `moment` e `sign` (só apresentação).
func _campos_mundiais(a: Dictionary, item: Dictionary, id: String) -> void:
	a["world_belt"] = item.get("world_belt", false) == true
	for chave in ["entry_again", "coach_preview_line", "coach_win_line", "james_preview_line"]:
		if str(item.get(chave, "")) != "":
			a[chave] = str(item[chave])
	var m = item.get("moment", null)
	if m is Dictionary:
		var frames: Array = []
		for f in m.get("montage_frames", []):
			frames.append(str(f))
		a["moment"] = {"id": TrainingData._txt(m, "id", "legend_entrance"), "montage_frames": frames,
			"frame_s": TrainingData._num(m, "frame_s", 1.5, 0.1, 10.0, id + ".moment."), "sign_s": TrainingData._num(m, "sign_s", 2.0, 0.1, 10.0, id + ".moment."),
			"walk_s": TrainingData._num(m, "walk_s", 3.0, 0.1, 10.0, id + ".moment."), "stool_s": TrainingData._num(m, "stool_s", 1.5, 0.1, 10.0, id + ".moment."),
			"max_s": TrainingData._num(m, "max_s", 12.0, 1.0, 30.0, id + ".moment."), "zero_s": TrainingData._num(m, "zero_s", 2.5, 0.1, 10.0, id + ".moment."),
			"loss_pose": TrainingData._txt(m, "loss_pose", "")}
	var sg = item.get("sign", null)
	if sg is Dictionary:
		a["sign"] = {"legend_days": int(TrainingData._num(sg, "legend_days", 14976.0, 0.0, 99999.0, id + ".sign.")),
			"cap": int(TrainingData._num(sg, "cap", 99999.0, 1.0, 9999999.0, id + ".sign."))}


## 10d1: campos do urso: textos (ids), vinheta do banco (`moment`), tempos de tela, desafio raro, troféu e o parceiro do templo.
## Tudo só apresentação ou prêmio visual; nenhum número daqui entra na luta (o roteiro mora em `passive.bear`).
func _campos_secretos(a: Dictionary, item: Dictionary, id: String) -> void:
	for chave in ["nick", "anon_name", "entry_anon", "fight_line", "bench_line", "clipping", "prize_title", "prize_line", "press_title", "menu_mark",
			"next_line", "close_line"]:  # 10d2: a chegada do próximo inscrito e o fecho da 10d
		a[chave] = TrainingData._txt(item, chave, "")
	var d = item.get("dossier", null)
	if d is Dictionary:
		a["dossier"] = {"rap_sheet": TrainingData._txt(d, "rap_sheet", ""), "headline": TrainingData._txt(d, "headline", ""), "witness": TrainingData._txt(d, "witness", "")}
	var m = item.get("moment", null)
	if m is Dictionary:
		var marcos: Array = []
		for x in m.get("full", []):
			if x is Dictionary:
				marcos.append({"t": float(x.get("t", 0.0)), "step": str(x.get("step", "")), "judge_line": str(x.get("judge_line", ""))})
		a["moment"] = {"id": TrainingData._txt(m, "id", "bench_break"), "full": marcos,
			"full_s": TrainingData._num(m, "full_s", 3.6, 0.1, 30.0, id + ".moment."), "short_s": TrainingData._num(m, "short_s", 1.2, 0.1, 30.0, id + ".moment."),
			"skip_after_s": TrainingData._num(m, "skip_after_s", 0.3, 0.0, 30.0, id + ".moment."), "skippable": m.get("skippable", true) == true,
			"debris_stack_max": int(TrainingData._num(m, "debris_stack_max", 3.0, 0.0, 20.0, id + ".moment."))}
	var bs = item.get("bear_screen", null)
	if bs is Dictionary:
		var t := {}
		for chave in bs:
			if str(chave).begins_with("_"):
				continue
			t[str(chave)] = bs[chave] if bs[chave] is String else float(bs[chave])
		a["bear_screen"] = t
	var tp = item.get("temple_partner", null)
	if tp is Dictionary:
		a["temple_partner"] = {"spot": TrainingData._txt(tp, "spot", ""), "idle_anim": TrainingData._txt(tp, "idle_anim", ""),
			"crit_anim": TrainingData._txt(tp, "crit_anim", ""), "hover": TrainingData._txt(tp, "hover", "")}
	var bt = item.get("block_texts", null)  # 10d2: o sinal da trava com texto próprio {tipo da passiva do jogador: id de texto}
	if bt is Dictionary:
		var tb := {}
		for chave in bt:
			tb[str(chave)] = str(bt[chave])
		a["block_texts"] = tb
	var cs = item.get("cyborg_screen", null)  # 10d2: tempos e folhas da tela do ciborgue (só apresentação)
	if cs is Dictionary:
		var t2 := {}
		for chave in cs:
			if str(chave).begins_with("_"):
				continue
			if cs[chave] is Dictionary:
				t2[str(chave)] = (cs[chave] as Dictionary).duplicate()
			else:
				t2[str(chave)] = cs[chave] if cs[chave] is String else float(cs[chave])
		a["cyborg_screen"] = t2
	var ms = item.get("mestre_screen", null)  # 10e1: folhas e tempos da tela do vigia (só apresentação; copia como está, sem os "_doc")
	if ms is Dictionary:
		var t3 := {}
		for chave in ms:
			if not str(chave).begins_with("_"):
				t3[str(chave)] = (ms[chave].duplicate(true) if (ms[chave] is Dictionary) else ms[chave])
		a["mestre_screen"] = t3
	_campos_dono(a, item, id)
	var ch = item.get("challenge", null)
	if ch is Dictionary and str(ch.get("type", "")) == "no_paw":
		a["challenge"] = {"type": "no_paw", "min_life": TrainingData._num(ch, "min_life", 0.9, 0.0, 1.0, id + ".challenge."), "text": TrainingData._txt(ch, "text", "")}
	elif ch is Dictionary and str(ch.get("type", "")) == "no_heavy":  # 10e1: vencer sem golpe forte (nem o dele nem o da sombra)
		a["challenge"] = {"type": "no_heavy", "text": TrainingData._txt(ch, "text", "")}
	elif ch is Dictionary and str(ch.get("type", "")) == "ko_soul":  # 10e2: o dono: o K.O. final cai dentro da janela da alma
		a["challenge"] = {"type": "ko_soul", "text": TrainingData._txt(ch, "text", "")}
	elif ch is Dictionary and str(ch.get("type", "")) == "ko_open":  # 10d2: vencer antes do fim com o golpe final dentro da janela
		a["challenge"] = {"type": "ko_open", "text": TrainingData._txt(ch, "text", "")}
	var tr = item.get("trophy", null)
	if tr is Dictionary:
		a["trophy"] = {"id": TrainingData._txt(tr, "id", "urso_claw"), "sprite": TrainingData._txt(tr, "sprite", ""), "sprite_rare": TrainingData._txt(tr, "sprite_rare", ""),
			"name": TrainingData._txt(tr, "name", ""), "name_rare": TrainingData._txt(tr, "name_rare", "")}


## 10e2: campos do dono do torneio (só o que tem `phase1`): a fase 1 (o caçador, com o roteiro `draw`), a troca, a tela, o cartaz, o verso, o dojo e a fala do Osmar.
## Tudo o que não é F/A/R e roteiro é só apresentação. `phase1` inválida = o dono luta só a fase 2, com aviso.
func _campos_dono(a: Dictionary, item: Dictionary, id: String) -> void:
	for chave in ["name_f2", "verso", "dojo_line", "osmar_line"]:
		a[chave] = TrainingData._txt(item, chave, "")
	var w = item.get("wanted", null)
	if w is Dictionary:
		a["wanted"] = {"title": TrainingData._txt(w, "title", ""), "reward": TrainingData._txt(w, "reward", ""), "paid": TrainingData._txt(w, "paid", "")}
	var ds = item.get("dono_screen", null)
	if ds is Dictionary:
		var t := {}
		for chave in ds:
			if not str(chave).begins_with("_"):
				t[str(chave)] = (ds[chave].duplicate(true) if (ds[chave] is Dictionary or ds[chave] is Array) else ds[chave])
		a["dono_screen"] = t
	var p1 = item.get("phase1", null)
	if not (p1 is Dictionary):
		return
	var pv := _validar_passiva_adv(p1.get("passive", null), id + ".phase1")
	var ok: bool = pv.has("bear") and str(pv.bear.get("heavy", "")) == "draw"
	var f1 := {"name": TrainingData._txt(p1, "name", "")}
	for chave in ["strength", "agility", "endurance"]:
		var v = p1.get(chave, null)
		if not (v is float or v is int) or float(v) <= 0.0:
			ok = false
		else:
			f1[chave] = float(v)
	var b = item.get("between", {})
	var entre := {"carry_life": true, "heal": 0.0, "turn_s": 3.0, "turn_s_short": 1.0, "skip_after_s": 0.3}
	if b is Dictionary:
		entre["carry_life"] = b.get("carry_life", true) != false
		entre["heal"] = TrainingData._num(b, "heal", 0.0, 0.0, 1.0, id + ".between.")
		entre["turn_s"] = TrainingData._num(b, "turn_s", 3.0, 0.5, 3.0, id + ".between.")
		entre["turn_s_short"] = TrainingData._num(b, "turn_s_short", 1.0, 0.2, 1.0, id + ".between.")
		entre["skip_after_s"] = TrainingData._num(b, "skip_after_s", 0.3, 0.0, 3.0, id + ".between.")
	if not ok:
		push_warning("FightData: phase1 de '%s' inválida (F/A/R > 0 e passive.bear com heavy \"draw\"); o dono luta só a fase 2." % id)
		return
	f1["passive"] = pv
	a["phase1"] = f1
	a["between"] = entre


## 10d1: passive.bear (design §10.2). Qualquer campo fora da faixa = o roteiro todo é descartado, com aviso ({} = sem roteiro).
func _validar_bear(b: Variant, id: String) -> Dictionary:
	if not (b is Dictionary):
		push_warning("FightData: passive.bear de '%s' não é um bloco; sem roteiro." % id)
		return {}
	var ord = b.get("order", null)
	var ordem: Array = []
	if ord is Array and ord.size() >= 1 and ord.size() <= 6:
		for x in ord:
			if str(x) != "paw" and str(x) != "scratch":
				ordem = []
				break
			ordem.append(str(x))
	if ordem.is_empty() or not ordem.has("paw"):
		push_warning("FightData: passive.bear.order de '%s' inválido (1-6 de paw/scratch, com ao menos 1 paw); sem roteiro." % id)
		return {}
	var heavy := str(b.get("heavy", ""))
	if heavy != "" and heavy != "jam" and heavy != "echo" and heavy != "draw" and heavy != "soul":
		push_warning("FightData: passive.bear.heavy de '%s' inválido (só \"jam\", \"echo\", \"draw\" ou \"soul\"); sem roteiro." % id)
		return {}
	var faixas := {"stand_s": [0.8, 2.0], "on4_s": [0.0, 3.0], "recover_s": [0.0, 60.0], "scratch_gap_s": [0.5, 3.0], "paw_mult": [0.0, 5.0],
		"paw_dodge_add": [0.0, 1.0], "scratch_mult": [0.0, 2.0], "open_s": [0.0, 3.0], "open_mult": [1.0, 3.0]}
	if heavy == "jam" or heavy == "echo":  # 10d2: o ciborgue: a janela começa no gesto (stand_s = 0); o tique antes do emperra é um golpe de 0,5 a 3 s
		faixas["stand_s"] = [0.0, 0.0]
		faixas["on4_s"] = [0.5, 3.0]
	if heavy == "echo":  # 10e1: o vigia: a lanterna acende lead_s antes do forte e a sombra repete echo_s depois (sinal total >= 0,8 s)
		faixas["lead_s"] = [0.1, 0.6]
		faixas["echo_s"] = [0.3, 1.0]
		faixas["echo_mult"] = [0.0, 3.0]
		faixas["echo_dodge_add"] = [0.0, 0.5]
		faixas["open_s"] = [0.3, 1.0]
		var seguidos := false  # sem 2 golpes fortes seguidos (em ciclo): a lanterna nunca fica sem o jab entre eles
		for i in ordem.size():
			if ordem[i] == "paw" and ordem[(i + 1) % ordem.size()] == "paw":
				seguidos = true
		if seguidos:
			push_warning("FightData: passive.bear.order de '%s' com 2 paw seguidos; sem roteiro." % id)
			return {}
	if heavy == "draw" or heavy == "soul":  # 10e2: o dono do torneio: o aviso (a mão no coldre / a mão em brasa) dura >= 0,8 s; a janela de 0,3 a 2 s
		faixas["open_s"] = [0.3, 2.0]
	var r := {"order": ordem}
	if heavy == "draw" or heavy == "soul":
		r["heavy"] = heavy
	if heavy == "jam":
		r["heavy"] = "jam"
		r["jam_free_only"] = b.get("jam_free_only", false) == true
	if heavy == "echo":
		r["heavy"] = "echo"
		r["jam_free_only"] = b.get("jam_free_only", false) == true
		r["echo_crit"] = b.get("echo_crit", false) == true
	for chave in faixas:
		var v = b.get(chave, null)
		if not (v is float or v is int) or float(v) < float(faixas[chave][0]) or float(v) > float(faixas[chave][1]):
			push_warning("FightData: passive.bear.%s de '%s' fora de %s-%s; sem roteiro." % [chave, id, str(faixas[chave][0]), str(faixas[chave][1])])
			return {}
		r[chave] = float(v)
	if heavy == "echo" and float(r.lead_s) + float(r.echo_s) < 0.8 - 1.0e-9:
		push_warning("FightData: passive.bear de '%s': lead_s + echo_s menor que 0,8 s; sem roteiro." % id)
		return {}
	if heavy == "echo" and b.get("echo_dodge_cap", null) != null:
		var ec = b.get("echo_dodge_cap")
		if not (ec is float or ec is int) or float(ec) < 0.0 or float(ec) > 1.0:
			push_warning("FightData: passive.bear.echo_dodge_cap de '%s' inválido; sem roteiro." % id)
			return {}
		r["echo_dodge_cap"] = float(ec)
	if heavy == "draw":  # o duelo cortado: depois do corte ele só ataca depois de `break_recover_s` (>= a janela e >= o aviso); `break_tactics` = táticas que cortam com qualquer golpe
		var br = b.get("break_recover_s", null)
		if not (br is float or br is int) or float(br) < float(r.open_s) - 1.0e-9 or float(br) < float(r.stand_s) - 1.0e-9 or float(br) > 10.0:
			push_warning("FightData: passive.bear.break_recover_s de '%s' inválido (>= open_s e >= stand_s); sem roteiro." % id)
			return {}
		r["break_recover_s"] = float(br)
		var bt = b.get("break_tactics", [])
		var lista: Array = []
		if not (bt is Array):
			push_warning("FightData: passive.bear.break_tactics de '%s' inválido; sem roteiro." % id)
			return {}
		for x in bt:
			if tatica(str(x)).is_empty():
				push_warning("FightData: passive.bear.break_tactics de '%s' com tática desconhecida; sem roteiro." % id)
				return {}
			lista.append(str(x))
		r["break_tactics"] = lista
	if heavy == "soul":  # a alma: a barra dele sobe `soul_heal` (0-0,3) da vida dele; no máximo `soul_max` (1-3) por luta
		var sh = b.get("soul_heal", null)
		var sm = b.get("soul_max", null)
		if not (sh is float or sh is int) or float(sh) < 0.0 or float(sh) > 0.3:
			push_warning("FightData: passive.bear.soul_heal de '%s' fora de 0-0,3; sem roteiro." % id)
			return {}
		if not (sm is float or sm is int) or float(sm) < 1.0 or float(sm) > 3.0 or float(sm) != floorf(float(sm)):
			push_warning("FightData: passive.bear.soul_max de '%s' fora de 1-3 (inteiro); sem roteiro." % id)
			return {}
		r["soul_heal"] = float(sh)
		r["soul_max"] = int(sm)
	if heavy != "draw" and float(r.recover_s) < float(r.open_s):
		push_warning("FightData: passive.bear.recover_s de '%s' menor que open_s; sem roteiro." % id)
		return {}
	r["paw_crit"] = b.get("paw_crit", true) != false
	var q = b.get("quiet", null)
	if q is Dictionary:
		var rq := {}
		for chave in ["fight_sign_end_s", "sign_s", "text_s", "after_s"]:
			var v = q.get(chave, null)
			if not (v is float or v is int) or float(v) < 0.0 or float(v) > 10.0:
				push_warning("FightData: passive.bear.quiet.%s de '%s' inválido; sem roteiro." % [chave, id])
				return {}
			rq[chave] = float(v)
		rq["fill"] = "wait" if str(q.get("fill", "scratch")) == "wait" else "scratch"
		r["quiet"] = rq
	return r


## Passiva do adversário: {id, locks {tipo: {campo: mult 0-5}}, guard {rounds 1-3, taken_mult 0-1}}. Inválida = {} (sem passiva, com aviso).
func _validar_passiva_adv(v: Variant, id: String) -> Dictionary:
	if v == null:
		return {}
	if not (v is Dictionary) or str(v.get("id", "")).is_empty():
		push_warning("FightData: passiva de '%s' inválida; sem passiva." % id)
		return {}
	var r := {"id": str(v.id)}
	var ok := _validar_travas(v.get("locks", {}), id)
	if not ok.is_empty():
		r["locks"] = ok
	var leitura := _validar_travas(v.get("read", {}), id)  # 9b: só o campeão mundial; na luta vira `locks` do tipo principal do jogador
	if not leitura.is_empty():
		r["read"] = leitura
	if v.has("bear"):  # 10d1: o roteiro do urso (4 patas, EM PÉ, PATADA, arranhões); inválido = sem roteiro, com aviso
		var bear := _validar_bear(v.bear, id)
		if not bear.is_empty():
			r["bear"] = bear
	var estudo := _validar_travas(v.get("study", {}), id)  # 8b1: só o James preparado; na luta vira `locks` do tipo estudado
	if not estudo.is_empty():
		r["study"] = estudo
	var g = v.get("guard", null)
	if g is Dictionary:
		var rounds = g.get("rounds", null)
		var tm = g.get("taken_mult", null)
		if (rounds is float or rounds is int) and float(rounds) >= 1.0 and float(rounds) <= 3.0 and float(rounds) == floorf(float(rounds)) 				and (tm is float or tm is int) and float(tm) >= 0.0 and float(tm) <= 1.0:
			r["guard"] = {"rounds": int(rounds), "taken_mult": float(tm)}
		else:
			push_warning("FightData: guarda de '%s' inválida; ignorada." % id)
	if not r.has("locks") and not r.has("guard") and not r.has("study") and not r.has("read") and not r.has("bear"):
		push_warning("FightData: passiva '%s' de '%s' sem trava nem guarda; sem passiva." % [r.id, id])
		return {}
	return r


## {tipo: {campo: mult 0-5}}; tipo fora dos 6 ou valor fora de 0-5 sai com aviso.
func _validar_travas(locks: Variant, id: String) -> Dictionary:
	var ok := {}
	if not (locks is Dictionary):
		return ok
	for tipo in locks:
		if not (str(tipo) in TIPOS_PASSIVA_JOGADOR) or not (locks[tipo] is Dictionary):
			push_warning("FightData: trava '%s' de '%s' ignorada." % [str(tipo), id])
			continue
		var campos := {}
		for campo in locks[tipo]:
			var m = locks[tipo][campo]
			if (m is float or m is int) and float(m) >= 0.0 and float(m) <= 5.0:
				campos[str(campo)] = float(m)
			else:
				push_warning("FightData: trava %s.%s de '%s' fora de 0-5; ignorada." % [str(tipo), str(campo), id])
		if not campos.is_empty():
			ok[str(tipo)] = campos
	return ok


# Fase 5: adversário de outro local antes de um da garagem trava a escada na garagem.
func _avisar_ordem_de_locais() -> void:
	var viu_outro := false
	for a in adversarios:
		if a.location != "garage":
			viu_outro = true
		elif viu_outro:
			push_warning("FightData: adversário da garagem ('%s') depois de um de outro local: a escada fica travada." % a.id)


func _padrao_adversario(id: String) -> Dictionary:
	for p in PADRAO_ADVERSARIOS:
		if p.id == id:
			return p
	return {"strength": 0, "agility": 0, "endurance": 0, "prize_money": 0, "prize_fame": 0}


func _montar_adversario(item: Dictionary, id: String, pad: Dictionary) -> Dictionary:
	var a := {"id": id}
	for chave in ["strength", "agility", "endurance", "prize_money", "prize_fame"]:
		a[chave] = TrainingData._num(item, chave, float(pad.get(chave, 0)), 0.0, 1.0e300, id + ".")
	a["prep_days"] = int(TrainingData._num(item, "prep_days", 14.0, 1.0, 999.0, id + "."))  # Fase 5.3: folga em dias
	a["belt"] = item.get("belt", false) == true
	a["location"] = TrainingData._txt(item, "location", "garage")  # Fase 5: onde ele luta; ausente = garagem
	for chave in ["name", "description", "profile", "entry", "wins_line", "loses_line"]:
		a[chave] = TrainingData._txt(item, chave, id if chave == "name" else "")
	return a


# --- Loja ---

func _ler_loja(dados: Dictionary) -> void:
	var lista = dados.get("paid_generators", [])
	if not (lista is Array):
		lista = []
	var ids := {}
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: gerador pago com id vazio ou repetido ('%s') ignorado." % id)
			continue
		ids[id] = true
		geradores_pagos.append(_montar_gerador_pago(item, id))
	if geradores_pagos.is_empty():
		push_warning("FightData: nenhum gerador pago válido, usando os padrões.")
		for item in PADRAO_GERADORES_PAGOS:
			geradores_pagos.append(_montar_gerador_pago(item, item.id))

	var g = dados.get("gloves", {})
	if not (g is Dictionary):
		g = {}
	luva_id = TrainingData._txt(g, "id", "glove_shop")
	var base = g.get("base", {})
	if not (base is Dictionary):
		base = {}
	luva_base = {"id": TrainingData._txt(base, "id", "glove_old"), "name": TrainingData._txt(base, "name", "Luva velha"),
		"sprite_suffix": str(base.get("sprite_suffix", "")), "click_multiplier": 1.0, "cost": 0.0, "level": 0,
		"description": TrainingData._txt(base, "description", "")}
	var niveis = g.get("levels", [])
	if not (niveis is Array):
		niveis = []
	var ids_luva := {}
	for item in niveis:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids_luva.has(id):
			push_warning("FightData: luva com id vazio ou repetido ('%s') ignorada." % id)
			continue
		ids_luva[id] = true
		luvas.append(_montar_luva(item, id, luvas.size() + 1, _padrao_luva(id)))
	if luvas.is_empty():
		push_warning("FightData: nenhuma luva válida, usando as padrões.")
		for item in PADRAO_LUVAS:
			luvas.append(_montar_luva(item, item.id, luvas.size() + 1, item))
	_ler_metronomo(dados.get("metronome", {}))
	_ler_crew_click(dados.get("crew_click", null))
	school_gear = _ler_item_escola(dados.get("school_gear", null), "school_gear")
	school_class = _ler_item_escola(dados.get("school_class", null), "school_class")


func _padrao_luva(id: String) -> Dictionary:
	for p in PADRAO_LUVAS:
		if p.id == id:
			return p
	return {"cost": 120.0, "click_multiplier": 2.0}


func _montar_luva(item: Dictionary, id: String, nivel: int, pad: Dictionary) -> Dictionary:
	return {
		"id": id, "level": nivel,
		"cost": TrainingData._num(item, "cost", float(pad.cost), 1.0e-12, 1.0e300, id + "."),
		"click_multiplier": TrainingData._num(item, "click_multiplier", float(pad.click_multiplier), 1.0, 1.0e300, id + "."),
		"sprite_suffix": str(item.get("sprite_suffix", "")),
		"name": TrainingData._txt(item, "name", id), "description": TrainingData._txt(item, "description", ""),
	}


func _montar_gerador_pago(item: Dictionary, id: String) -> Dictionary:
	var pad := {"base_cost": 50.0, "growth": 1.6, "production": 25.0}
	for p in PADRAO_GERADORES_PAGOS:
		if p.id == id:
			pad = p
	var limites: Array[int] = []
	var ok: bool = item.get("draw_thresholds", [1]) is Array and not item.get("draw_thresholds", [1]).is_empty()
	if ok:
		var anterior := 0
		for x in item.get("draw_thresholds", [1]):
			if (typeof(x) != TYPE_FLOAT and typeof(x) != TYPE_INT) or float(x) != floorf(float(x)) or int(x) <= anterior:
				ok = false
				break
			anterior = int(x)
			limites.append(anterior)
	if not ok:
		push_warning("FightData: draw_thresholds inválido em '%s', usando [1]." % id)
		limites = [1]
	return {
		"id": id,
		"base_cost": TrainingData._num(item, "base_cost", float(pad.base_cost), 1.0e-12, 1.0e300, id + "."),
		"growth": TrainingData._num(item, "growth", float(pad.growth), 1.0, 10.0, id + "."),
		"production": TrainingData._num(item, "production", float(pad.production), 0.0, 1.0e300, id + "."),
		"draw_thresholds": limites,
		"name": TrainingData._txt(item, "name", id),
		"description": TrainingData._txt(item, "description", ""),
		"appears_as": TrainingData._txt(item, "appears_as", ""),
	}


# --- Legado ---

func _ler_carreira(dados: Dictionary) -> void:
	carreira = {
		"legacy_per_fame": TrainingData._num(dados, "legacy_per_fame", 2.0, 0.0, 1.0e6, "career."),
		"belt_legacy_bonus": TrainingData._num(dados, "belt_legacy_bonus", 100.0, 0.0, 1.0e12, "career."),
		"defeat_share": TrainingData._num(dados, "defeat_share", 0.5, 0.0, 1.0e6, "career."),
		"retire_share": TrainingData._num(dados, "retire_share", 1.0, 0.0, 1.0e6, "career."),
		"retire_belt_bonus_share": TrainingData._num(dados, "retire_belt_bonus_share", 0.5, 0.0, 1.0e6, "career."),
		# Fase 5: segundos de PERIGOSO na academia até aparecer a dica "APOSENTAR AGORA LEVA {n} DE LEGADO"
		"gym_retire_hint_seconds": TrainingData._num(dados, "gym_retire_hint_seconds", 300.0, 0.0, 1.0e6, "career."),
	}
	_ler_calendario(dados.get("calendar", null))
	# Regra "aposentar rende mais que perder" não pode quebrar por dado.
	if carreira.defeat_share >= carreira.retire_share:
		push_warning("FightData: defeat_share deve ser < retire_share; usando 0.5 / 1.0.")
		carreira.defeat_share = 0.5
		carreira.retire_share = 1.0


# Fase 5.3: calendário da campanha. Bloco ausente = sem calendário (jogo da 5.2).
func _ler_calendario(v: Variant) -> void:
	var b: Dictionary = v if v is Dictionary else {}
	var spd := 0.0
	if v is Dictionary:
		spd = TrainingData._num(b, "seconds_per_day", 0.0, 0.0, 3600.0, "calendar.")
		if spd > 0.0 and spd < 5.0:
			push_warning("FightData: calendar.seconds_per_day fora de 5-3600; calendário desligado.")
			spd = 0.0
	calendario = {
		"seconds_per_day": spd,
		"warn_days": int(TrainingData._num(b, "warn_days", 3.0, 0.0, 30.0, "calendar.")),
		"warn_sound_days": int(TrainingData._num(b, "warn_sound_days", 1.0, 0.0, 30.0, "calendar.")),
		"retire_hint_days": int(TrainingData._num(b, "retire_hint_days", 3.0, 0.0, 30.0, "calendar.")),
		"offline_stops_at_fight_day": b.get("offline_stops_at_fight_day", true) != false,
	}


# --- Fase 4: Metrônomo (loja) ---

func _ler_metronomo(m: Variant) -> void:
	metronomo = {"id": "metronome", "name": "Metrônomo", "description": "", "appears_as": "", "levels": []}
	if not (m is Dictionary):
		return  # sem bloco: sem Metrônomo na loja
	metronomo.id = TrainingData._txt(m, "id", "metronome")
	metronomo.name = TrainingData._txt(m, "name", "Metrônomo")
	metronomo.description = TrainingData._txt(m, "description", "")
	metronomo.appears_as = TrainingData._txt(m, "appears_as", "")
	var lista = m.get("levels", [])
	if not (lista is Array):
		lista = []
	var ids := {}
	var anterior := INF
	var niveis: Array = []
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: nível do Metrônomo com id vazio ou repetido ('%s') ignorado." % id)
			continue
		var custo = item.get("cost", null)
		var intervalo = item.get("interval", null)
		if (typeof(custo) != TYPE_FLOAT and typeof(custo) != TYPE_INT) or not is_finite(float(custo)) or float(custo) <= 0.0:
			push_warning("FightData: nível '%s' do Metrônomo com custo inválido: ignorado." % id)
			continue
		if (typeof(intervalo) != TYPE_FLOAT and typeof(intervalo) != TYPE_INT) or not is_finite(float(intervalo)):
			push_warning("FightData: nível '%s' do Metrônomo com intervalo inválido: ignorado." % id)
			continue
		var iv := float(intervalo)
		if iv < METRONOMO_INTERVALO_MIN or iv > METRONOMO_INTERVALO_MAX:
			push_warning("FightData: intervalo %s do Metrônomo '%s' fora de [%s, %s]: recortado." % [str(iv), id,
				str(METRONOMO_INTERVALO_MIN), str(METRONOMO_INTERVALO_MAX)])
			iv = clampf(iv, METRONOMO_INTERVALO_MIN, METRONOMO_INTERVALO_MAX)
		if iv >= anterior:
			push_warning("FightData: nível '%s' do Metrônomo não é mais rápido que o anterior: ignorado." % id)
			continue
		ids[id] = true
		anterior = iv
		niveis.append({"id": id, "level": niveis.size() + 1, "cost": float(custo), "interval": iv,
			"name": TrainingData._txt(item, "name", id), "description": TrainingData._txt(item, "description", ""),
			"appears_as": TrainingData._txt(item, "appears_as", ""),
			"min_location": str(item.get("min_location", ""))})  # P1d: "" = qualquer local; "center" = só a loja do centro
	metronomo.levels = niveis


# --- Fase 4: árvore de habilidades ---

func no_da_arvore(id: String) -> Dictionary:
	for n in arvore:
		if n.id == id:
			return n
	return {}


func ramo(id: String) -> Dictionary:
	for r in ramos:
		if r.id == id:
			return r
	return {}


func regiao(id: String) -> Dictionary:
	for r in regioes:
		if r.id == id:
			return r
	return {}


func _ler_arvore(dados: Dictionary) -> void:
	var m = dados.get("map", {})
	if m is Dictionary:
		mapa_arvore = {"unit_px": clampf(float(m.get("unit_px", 40.0)), 8.0, 400.0)}
	var rg = dados.get("regions", [])
	if rg is Array:
		for item in rg:
			if item is Dictionary and not str(item.get("id", "")).is_empty() and regiao(str(item.id)).is_empty():
				regioes.append({"id": str(item.id), "name": str(item.get("name", "")), "lock": str(item.get("lock", "")),
					"icon": str(item.get("icon", ""))})
	var rs = dados.get("branches", [])
	if not (rs is Array):
		rs = []
	for item in rs:
		if item is Dictionary and not str(item.get("id", "")).is_empty() and ramo(str(item.id)).is_empty():
			ramos.append({"id": str(item.id), "name": TrainingData._txt(item, "name", str(item.id).to_upper()),
				"requires_arts_unlocked": item.get("requires_arts_unlocked", false) == true})
	if ramos.is_empty() and regioes.is_empty():
		push_warning("FightData: skill_tree.json sem ramos válidos: árvore vazia.")
		return
	var lista = dados.get("nodes", [])
	if not (lista is Array):
		lista = []
	var ids := {}
	for item in lista:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or ids.has(id):
			push_warning("FightData: nó da árvore com id vazio ou repetido ('%s') ignorado." % id)
			continue
		var r := str(item.get("branch", ""))
		var reg := str(item.get("region", r))
		# Fase 5.4: nó novo não tem ramo (só região); nó antigo precisa de ramo válido.
		if (r != "" and ramo(r).is_empty()) or (r == "" and regiao(reg).is_empty()):
			push_warning("FightData: nó '%s' com ramo/região desconhecido ('%s'): ignorado." % [id, r if r != "" else reg])
			continue
		var pos = item.get("pos", null)
		if not regioes.is_empty() and (not (pos is Array) or pos.size() != 2 \
				or not (typeof(pos[0]) in [TYPE_INT, TYPE_FLOAT]) or not (typeof(pos[1]) in [TYPE_INT, TYPE_FLOAT])):
			push_warning("FightData: nó '%s' sem posição válida: ignorado." % id)
			continue
		var custo = item.get("cost", null)
		if (typeof(custo) != TYPE_FLOAT and typeof(custo) != TYPE_INT) or not is_finite(float(custo)) or float(custo) < 1.0 \
				or float(custo) != floorf(float(custo)):
			push_warning("FightData: nó '%s' com custo inválido (inteiro >= 1): ignorado." % id)
			continue
		var ef = item.get("effect", null)
		if not (ef is Dictionary) or not (str(ef.get("type", "")) in TIPOS_EFEITO):
			push_warning("FightData: nó '%s' com efeito desconhecido: ignorado." % id)
			continue
		var valor = ef.get("value", null)
		if (typeof(valor) != TYPE_FLOAT and typeof(valor) != TYPE_INT) or not is_finite(float(valor)) or float(valor) < 0.0:
			push_warning("FightData: nó '%s' com valor de efeito inválido: ignorado." % id)
			continue
		var alvo := str(ef.get("target", ""))
		if str(ef.type) == "start_generator" and alvo == "":
			push_warning("FightData: nó '%s' start_generator sem target: ignorado." % id)
			continue
		# P1d: `targets` (crew_tier_mult), `target` (arrival_generator) e `requires_art` (perk_bonus) são obrigatórios nesses tipos.
		var alvos: Array = []
		var bruto_alvos = ef.get("targets", [])
		if bruto_alvos is Array:
			for a in bruto_alvos:
				alvos.append(str(a))
		if (str(ef.type) == "crew_tier_mult" and alvos.is_empty()) or (str(ef.type) == "arrival_generator" and alvo == "") \
				or (str(ef.type) == "perk_bonus" and str(item.get("requires_art", "")) == ""):
			push_warning("FightData: nó '%s' do tipo %s sem targets/target/requires_art: ignorado." % [id, str(ef.type)])
			continue
		ids[id] = true
		var vizinhos: Array = []
		var bruto = item.get("neighbors", [])
		if bruto is Array:
			for v in bruto:
				vizinhos.append(str(v))
		var trava := str(item.get("lock", str(regiao(reg).get("lock", ""))))
		arvore.append({
			"id": id, "branch": r, "requires": str(item.get("requires", "")), "cost": int(custo),
			"region": reg, "kind": str(item.get("kind", "small")), "root": item.get("root", false) == true,
			"pos": Vector2(float(pos[0]), float(pos[1])) if pos is Array and pos.size() == 2 else Vector2.ZERO,
			"neighbors": vizinhos, "lock": trava,
			"requires_art": str(item.get("requires_art", "")),
			"effect_type": str(ef.type), "effect_value": float(valor), "effect_target": alvo, "effect_targets": alvos,
			"name": TrainingData._txt(item, "name", id), "description": TrainingData._txt(item, "description", ""),
			"effect_text": TrainingData._txt(item, "effect_text", ""), "icon": TrainingData._txt(item, "icon", ""),
			"effect_text_2": TrainingData._txt(item, "effect_text_2", ""),  # 7b2: texto do nó com a 2ª passiva escolhida ("" = o de sempre)
		})
	# `requires`: tem de existir, ser do mesmo ramo e não formar ciclo; senão vira "" (nó raiz).
	for n in arvore:
		if n.requires == "":
			continue
		var pai := no_da_arvore(n.requires)
		if pai.is_empty() or pai.branch != n.branch or n.requires == n.id:
			push_warning("FightData: 'requires' de '%s' inválido ('%s'): vira vazio." % [n.id, n.requires])
			n.requires = ""
	for n in arvore:
		var passos := 0
		var atual: Dictionary = n
		while atual.requires != "" and passos <= arvore.size():
			atual = no_da_arvore(atual.requires)
			passos += 1
		if passos > arvore.size():
			push_warning("FightData: ciclo em 'requires' de '%s': vira vazio." % n.id)
			n.requires = ""
	_validar_vizinhos()


# Fase 5.4: vizinhos conhecidos e simétricos; avisa nó inalcançável (sem raiz e sem caminho até uma).
func _validar_vizinhos() -> void:
	if regioes.is_empty():
		# Arquivo v1 (sem mapa): raiz = nó sem `requires`; vizinhos = pai e filhos; ESTILO pede a arte.
		for n in arvore:
			n.root = n.requires == ""
			n.neighbors = [n.requires] if n.requires != "" else []
			if n.requires_art != "":
				n.lock = "art:" + n.requires_art
		for n in arvore:
			if n.requires != "":
				no_da_arvore(n.requires).neighbors.append(n.id)
	for n in arvore:
		var ok: Array = []
		for v in n.neighbors:
			if no_da_arvore(str(v)).is_empty() or v == n.id:
				push_warning("FightData: vizinho '%s' de '%s' desconhecido: removido." % [v, n.id])
			elif not (v in ok):
				ok.append(v)
		n.neighbors = ok
	for n in arvore:
		for v in n.neighbors:
			var o := no_da_arvore(str(v))
			if not (n.id in o.neighbors):
				push_warning("FightData: vizinhança '%s' -> '%s' sem volta: completada." % [n.id, v])
				o.neighbors.append(n.id)
	if regioes.is_empty():
		return
	var vistos := {}
	var fila: Array = []
	for n in arvore:
		if n.root:
			vistos[n.id] = true
			fila.append(n.id)
	while not fila.is_empty():
		var atual: Dictionary = no_da_arvore(str(fila.pop_back()))
		for v in atual.neighbors:
			if not vistos.has(v):
				vistos[v] = true
				fila.append(v)
	for n in arvore:
		if not vistos.has(n.id):
			push_warning("FightData: nó '%s' inalcançável (sem raiz no caminho)." % n.id)


# --- Fase 5.2: Grito da equipe (loja, em $) ---

func _ler_crew_click(v: Variant) -> void:
	crew_click = {}
	if v == null:
		return  # ausente: a melhoria não existe
	if not (v is Dictionary):
		push_warning("FightData: bloco 'crew_click' inválido: melhoria desligada.")
		return
	var custo = v.get("cost", null)
	var parte = v.get("crew_share", null)
	if (typeof(custo) != TYPE_FLOAT and typeof(custo) != TYPE_INT) or not is_finite(float(custo)) or float(custo) <= 0.0:
		push_warning("FightData: crew_click com custo inválido: melhoria desligada.")
		return
	if (typeof(parte) != TYPE_FLOAT and typeof(parte) != TYPE_INT) or not is_finite(float(parte)) \
			or float(parte) < 0.0 or float(parte) > 100.0:
		push_warning("FightData: crew_click com crew_share fora de [0, 100]: melhoria desligada.")
		return
	crew_click = {"id": TrainingData._txt(v, "id", "crew_click"), "cost": float(custo), "crew_share": float(parte),
		"icon": TrainingData._txt(v, "icon", ""), "name": TrainingData._txt(v, "name", "Grito da equipe"),
		"description": TrainingData._txt(v, "description", ""), "appears_as": TrainingData._txt(v, "appears_as", ""),
		"upgrades": _ler_upgrades_grito(v.get("upgrades", []))}


# P1d: melhorias do Grito (Megafone). Cada uma soma `share` segundos de equipe por clique; lista na ordem do arquivo.
func _ler_upgrades_grito(v: Variant) -> Array:
	var r: Array = []
	if not (v is Array):
		return r
	var ids := {}
	for item in v:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		var custo = item.get("cost", null)
		var parte = item.get("share", null)
		if id == "" or ids.has(id) or (typeof(custo) != TYPE_FLOAT and typeof(custo) != TYPE_INT) or float(custo) <= 0.0 \
				or (typeof(parte) != TYPE_FLOAT and typeof(parte) != TYPE_INT) or float(parte) < 0.0 or float(parte) > 100.0:
			push_warning("FightData: melhoria do Grito '%s' inválida: ignorada." % id)
			continue
		ids[id] = true
		r.append({"id": id, "cost": float(custo), "share": float(parte), "min_location": str(item.get("min_location", "")),
			"icon": TrainingData._txt(item, "icon", ""), "name": TrainingData._txt(item, "name", id),
			"description": TrainingData._txt(item, "description", ""), "effect_text": TrainingData._txt(item, "effect_text", ""),
			"appears_as": TrainingData._txt(item, "appears_as", "")})
	return r


# P1d: Material da escolinha e Aula na escolinha: custo base x crescimento^n, `legacy` de Legado por unidade, vendido de `min_location` em diante.
func _ler_item_escola(v: Variant, padrao_id: String) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var base = v.get("base_cost", null)
	var cresc = v.get("growth", null)
	var legado = v.get("legacy", null)
	if (typeof(base) != TYPE_FLOAT and typeof(base) != TYPE_INT) or float(base) <= 0.0 \
			or (typeof(cresc) != TYPE_FLOAT and typeof(cresc) != TYPE_INT) or float(cresc) < 1.0 or float(cresc) > 10.0 \
			or (typeof(legado) != TYPE_FLOAT and typeof(legado) != TYPE_INT) or float(legado) < 0.0 or float(legado) != floorf(float(legado)):
		push_warning("FightData: bloco '%s' inválido: desligado." % padrao_id)
		return {}
	return {"id": TrainingData._txt(v, "id", padrao_id), "base_cost": float(base), "growth": float(cresc), "legacy": int(legado),
		"min_location": str(v.get("min_location", "")), "icon": TrainingData._txt(v, "icon", ""),
		"name": TrainingData._txt(v, "name", padrao_id), "description": TrainingData._txt(v, "description", ""),
		"effect_text": TrainingData._txt(v, "effect_text", ""), "appears_as": TrainingData._txt(v, "appears_as", "")}
