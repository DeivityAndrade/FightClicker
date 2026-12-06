class_name MinigamesData
extends RefCounted
## Fase 7a2: lê e valida data/minigames.json (convite do Osmar, Choque, Demonstração (P2c, no lugar da Panfletagem), semente do Gato Preto).
## Arquivo ausente ou ilegível = `vazio` (o jogo segue sem convites, igual à 7a1).
## Número fora da faixa é recortado; campo faltando desliga só o bloco dele (Choque ou Demonstração).

const CAMINHO := "res://data/minigames.json"
const NIVEIS := 6

var vazio := true
var invite: Dictionary = {}
var nivel_max := 5
var ref_clicks_per_s := 3.0
var spar: Dictionary = {}  # {} = Choque desligado
var demo: Dictionary = {}  # P2c: {} = Demonstração desligada
var pads: Dictionary = {}  # P2d: {} = Aparador desligado (Muay Thai)
var medida: Dictionary = {}  # P2e: {} = Na Medida desligado (Boxe)
var pegada: Dictionary = {}  # P2f: {} = Pegada desligada (Jiu-jitsu)
var draw: Dictionary = {}  # P2c: regra do sorteio do convite (invite.draw)
var black_cat: Dictionary = {}
var avisos: Array[String] = []


static func carregar(caminho: String = CAMINHO) -> MinigamesData:
	var r := MinigamesData.new()
	if not FileAccess.file_exists(caminho):
		return r
	var bruto = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (bruto is Dictionary):
		r.avisos.append("minigames.json ilegível: sem convites.")
		return r
	r._ler(bruto)
	return r


func _ler(d: Dictionary) -> void:
	invite = _bloco_convite(d.get("invite", null))
	if invite.is_empty():
		avisos.append("minigames.json: bloco invite inválido: sem convites.")
		return
	var nv = d.get("level", {})
	nivel_max = clampi(int(nv.get("max", 5)) if nv is Dictionary else 5, 0, 99)
	var rr = d.get("reward_ref", {})
	ref_clicks_per_s = clampf(float(rr.get("ref_clicks_per_s", 3.0)) if rr is Dictionary else 3.0, 0.0, 100.0)
	spar = _bloco_choque(d.get("spar", null))
	demo = _bloco_demo(d.get("demo", null))
	pads = _bloco_pads(d.get("pads", null))
	medida = _bloco_medida(d.get("medida", null))
	pegada = _bloco_pegada(d.get("pegada", null))
	draw = _bloco_sorteio(invite.get("draw_raw", null), invite.kinds)
	var gc = d.get("black_cat_seed", {})
	black_cat = gc if gc is Dictionary else {}
	vazio = spar.is_empty() and demo.is_empty()


# ---- ajuda ----
# Número da chave recortado na faixa; ausente ou não numérico vira NAN (o bloco inteiro é recusado).
func _n(d: Dictionary, chave: String, lo: float, hi: float) -> float:
	var v = d.get(chave, null)
	if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT:
		return NAN
	var x := float(v)
	if not is_finite(x):
		return NAN
	return clampf(x, lo, hi)


# Copia as chaves numéricas pedidas {chave: [lo, hi]} de `d`; devolve {} se alguma faltar.
func _numeros(d: Dictionary, faixas: Dictionary) -> Dictionary:
	var r := {}
	for k in faixas:
		var x := _n(d, str(k), float(faixas[k][0]), float(faixas[k][1]))
		if is_nan(x):
			avisos.append("minigames.json: '%s' ausente ou inválido." % k)
			return {}
		r[k] = x
	return r


func _niveis(v: Variant, faixas: Dictionary) -> Array:
	if not (v is Array) or v.is_empty():
		return []
	var out: Array = []
	for item in v:
		if not (item is Dictionary):
			return []
		var n := _numeros(item, faixas)
		if n.is_empty():
			return []
		out.append(n)
	while out.size() < NIVEIS:
		out.append(out[-1].duplicate())  # menos de 6 linhas: repete a última
	return out


func _bloco_convite(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"first_after_s": [0.1, 36000.0], "interval_s": [0.1, 36000.0], "visible_s": [0.1, 36000.0],
		"min_after_return_s": [0.0, 36000.0]})
	if r.is_empty():
		return {}
	var kinds = v.get("kinds", {})
	r["kinds"] = kinds if kinds is Dictionary else {}
	r["draw_raw"] = v.get("draw", null)  # lido em _bloco_sorteio (P2c)
	return r


func _bloco_choque(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"countdown_s": [0.0, 120.0], "duration_s": [0.1, 120.0], "points_goal": [1.0, 99.0],
		"reset_s": [0.0, 120.0], "counter_mult": [1.0, 100.0], "read_mult": [0.0, 1.0], "hold_is_guard_s": [0.0, 5.0]})
	if r.is_empty():
		return {}
	r["points_goal"] = int(r["points_goal"])
	var vs = v.get("variants", null)
	if not (vs is Dictionary) or not (vs.get("boxing", null) is Dictionary) or not (vs.get("bjj", null) is Dictionary):
		return {}
	var bx := _numeros(vs.boxing, {"push_per_click": [0.001, 1.0], "breath_cost_per_click": [0.0, 1.0],
		"breath_recover_per_s": [0.0, 10.0], "weak_min": [0.0, 1.0]})
	var jj := _numeros(vs.bjj, {"pull_per_s": [0.001, 10.0], "breath_drain_per_s": [0.0, 10.0],
		"breath_recover_per_s": [0.0, 10.0], "weak_min": [0.0, 1.0], "burst_hold_drain_mult": [1.0, 20.0]})
	if bx.is_empty() or jj.is_empty():
		return {}
	r["variants"] = {"boxing": bx, "bjj": jj}
	# 7b1: variante do Muay Thai (batida). Ausente ou inválida = só Boxe e Jiu-jitsu (o Muay Thai joga com a variante do Boxe).
	var mt = vs.get("muay_thai", null)
	if mt is Dictionary:
		var mtn := _numeros(mt, {"beat_s": [0.1, 5.0], "window_s": [0.01, 1.0], "combo_kick": [2.0, 10.0], "push_on_beat": [0.001, 1.0],
			"push_kick": [0.001, 2.0], "push_off_beat": [0.0, 1.0], "breath_cost_per_click": [0.0, 1.0], "breath_cost_kick": [0.0, 1.0],
			"breath_recover_per_s": [0.0, 10.0], "weak_min": [0.0, 1.0]})
		if not mtn.is_empty():
			r["variants"]["muay_thai"] = mtn
	var lv := _niveis(v.get("levels", null), {"base_push": [0.0, 5.0], "burst_push": [0.0, 10.0], "burst_s": [0.1, 20.0],
		"warn_s": [0.1, 20.0], "pause_s": [0.1, 20.0], "pause_warn_s": [0.1, 20.0], "feint_pause_s": [0.1, 20.0],
		"gap_min": [0.1, 60.0], "gap_max": [0.1, 60.0], "w_burst": [0.0, 100.0], "w_pause": [0.0, 100.0], "w_feint": [0.0, 100.0]})
	if lv.is_empty():
		return {}
	for l in lv:
		l["gap_max"] = maxf(l.gap_max, l.gap_min)
	r["levels"] = lv
	var rw = v.get("reward", null)
	var rr := _numeros(rw, {"max_seconds": [0.0, 600.0], "floor": [0.0, 1.0]}) if rw is Dictionary else {}
	var w = v.get("warm", null)
	var ww := _numeros(w, {"attr_bonus": [0.0, 1.0]}) if w is Dictionary else {}
	if rr.is_empty() or ww.is_empty():
		return {}
	r["reward"] = rr
	r["warm"] = ww
	return r


## P2c: Demonstração na praça (design §2 e §6.1). Campo faltando ou fora de regra desliga só a Demonstração.
func _bloco_demo(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"countdown_s": [0.0, 120.0], "duration_s": [0.1, 120.0], "goal": [1.0, 99.0],
		"hit_s": [0.0, 120.0], "miss_s": [0.0, 120.0], "center_min": [0.0, 1.0], "center_max": [0.0, 1.0],
		"zone_lo": [0.0, 1.0], "zone_hi": [0.0, 1.0], "centers_drawn": [1.0, 999.0]})
	if r.is_empty():
		return {}
	r["goal"] = int(r["goal"])
	r["centers_drawn"] = int(r["centers_drawn"])
	r["center_max"] = maxf(r.center_max, r.center_min)
	if r.zone_lo >= r.zone_hi:
		avisos.append("minigames.json: demo.zone_lo precisa ser menor que zone_hi.")
		return {}
	var fp = v.get("first_plank", null)
	var fpn := _numeros(fp, {"center": [0.0, 1.0], "width": [0.01, 1.0], "fill_s": [0.1, 10.0]}) if fp is Dictionary else {}
	var ft = v.get("first_time", null)
	var ftn := _numeros(ft, {"slow_mult": [1.0, 5.0]}) if ft is Dictionary else {}
	if fpn.is_empty() or ftn.is_empty():
		return {}
	r["first_plank"] = fpn
	r["first_time"] = ftn
	var pilhas = v.get("piles", null)
	if not (pilhas is Array) or pilhas.is_empty():
		return {}
	var pl: Array = []
	for item in pilhas:
		if not (item is Dictionary) or not (str(item.get("material", "")) in ["plank", "tile", "brick"]):
			return {}
		var n := _numeros(item, {"count": [1.0, 3.0], "width": [0.01, 1.0]})
		if n.is_empty():
			return {}
		n["count"] = int(n["count"])
		n["material"] = str(item.material)
		pl.append(n)
	r["piles"] = pl
	var lv := _niveis(v.get("levels", null), {"fill_s": [0.1, 10.0], "width_mult": [0.1, 2.0]})
	if lv.is_empty():
		return {}
	r["levels"] = lv
	var rw = v.get("reward", null)
	var rr := _numeros(rw, {"fame_share": [0.0, 10.0], "min_fame": [0.0, 1.0e6], "floor": [0.0, 1.0]}) if rw is Dictionary else {}
	if rr.is_empty():
		return {}
	r["reward"] = rr
	return r


## P2d: Aparador (design §6.1). Campo faltando ou fora de regra desliga só o Aparador.
func _bloco_pads(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"countdown_s": [0.0, 120.0], "duration_s": [0.1, 120.0], "goal": [1.0, 999.0],
		"start_gap_s": [0.0, 120.0], "miss_gap_s": [0.0, 120.0], "hit_points": [0.0, 99.0], "gold_points": [0.0, 99.0],
		"gold_chance": [0.0, 1.0], "gold_after": [0.0, 999.0], "spin_marks": [1.0, 9.0], "spin_bonus": [0.0, 99.0],
		"seq_drawn": [1.0, 999.0]})
	if r.is_empty():
		return {}
	for k in ["goal", "hit_points", "gold_points", "gold_after", "spin_marks", "spin_bonus", "seq_drawn"]:
		r[k] = int(r[k])
	# alvos: >= 2 linhas, ids únicos
	var ts = v.get("targets", null)
	if not (ts is Array) or ts.size() < 2:
		return {}
	var alvos: Array = []
	var ids := {}
	for item in ts:
		if not (item is Dictionary) or str(item.get("id", "")) == "" or ids.has(str(item.id)):
			return {}
		var n := _numeros(item, {"weight": [0.0, 100.0], "radius_px": [4.0, 80.0]})
		if n.is_empty():
			return {}
		n["id"] = str(item.id)
		n["strike"] = str(item.get("strike", ""))
		ids[n.id] = true
		alvos.append(n)
	r["targets"] = alvos
	var fp = v.get("first_pad", null)
	var fpn := _numeros(fp, {"life_s": [0.1, 10.0]}) if fp is Dictionary else {}
	if fpn.is_empty() or not ids.has(str(fp.get("target", ""))):
		return {}
	fpn["target"] = str(fp.target)
	r["first_pad"] = fpn
	var ft = v.get("first_time", null)
	var ftn := _numeros(ft, {"slow_mult": [1.0, 5.0]}) if ft is Dictionary else {}
	if ftn.is_empty():
		return {}
	r["first_time"] = ftn
	var tr = v.get("tiers", null)
	if not (tr is Array) or tr.is_empty():
		return {}
	var tiers: Array = []
	for item in tr:
		if not (item is Dictionary):
			return {}
		var n := _numeros(item, {"combo": [0.0, 999.0], "life_mult": [0.1, 3.0], "gap_s": [0.0, 5.0], "bonus": [0.0, 99.0]})
		if n.is_empty():
			return {}
		n["combo"] = int(n["combo"])
		n["bonus"] = int(n["bonus"])
		if (tiers.is_empty() and n.combo != 0) or (not tiers.is_empty() and n.combo <= int(tiers[-1].combo)):
			avisos.append("minigames.json: pads.tiers precisa começar em combo 0 e crescer.")
			return {}
		tiers.append(n)
	r["tiers"] = tiers
	var lv := _niveis(v.get("levels", null), {"life_s": [0.1, 10.0]})
	if lv.is_empty():
		return {}
	r["levels"] = lv
	var rw = v.get("reward", null)
	var rr := _numeros(rw, {"max_seconds": [0.0, 600.0], "floor": [0.0, 1.0]}) if rw is Dictionary else {}
	if rr.is_empty():
		return {}
	r["reward"] = rr
	return r


## P2e: Na Medida (design §6.1). Campo faltando ou fora de regra desliga só o Na Medida.
func _bloco_medida(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"countdown_s": [0.0, 120.0], "rounds": [1.0, 9.0], "round_s": [0.0, 120.0], "break_s": [0.0, 120.0],
		"goal": [1.0, 999.0], "green_points": [0.0, 99.0], "jab_points": [0.0, 99.0], "direto_marks": [1.0, 9.0],
		"direto_bonus": [0.0, 99.0], "hit_s": [0.0, 120.0], "jab_s": [0.0, 120.0], "block_s": [0.0, 120.0],
		"knockdown_s": [0.0, 120.0], "yellow_pad": [0.0, 1.0], "center_min": [0.0, 1.0], "center_max": [0.0, 1.0],
		"min_shift": [0.0, 1.0], "width_min": [0.0, 1.0], "width_max": [0.0, 1.0], "gaps_drawn": [1.0, 999.0]})
	if r.is_empty():
		return {}
	# block_penalty: ausente = 0 (D5)
	var bp := _n(v, "block_penalty", 0.0, 99.0)
	r["block_penalty"] = 0 if is_nan(bp) else int(bp)
	for k in ["rounds", "goal", "green_points", "jab_points", "direto_marks", "direto_bonus", "gaps_drawn"]:
		r[k] = int(r[k])
	if r.center_min >= r.center_max:
		avisos.append("minigames.json: medida.center_min precisa ser menor que center_max.")
		return {}
	if r.width_min > r.width_max:
		avisos.append("minigames.json: medida.width_min precisa ser <= width_max.")
		return {}
	var fg = v.get("first_gap", null)
	var fgn := _numeros(fg, {"center": [0.0, 1.0], "width": [0.0, 1.0]}) if fg is Dictionary else {}
	var ft = v.get("first_time", null)
	var ftn := _numeros(ft, {"slow_mult": [1.0, 5.0], "max_feints": [0.0, 99.0]}) if ft is Dictionary else {}
	var fe = v.get("feint", null)
	var fen := _numeros(fe, {"at": [0.0, 1.0], "min_s": [0.0, 10.0], "blink_s": [0.0, 10.0]}) if fe is Dictionary else {}
	if fgn.is_empty() or ftn.is_empty() or fen.is_empty():
		return {}
	ftn["max_feints"] = int(ftn["max_feints"])
	r["first_gap"] = fgn
	r["first_time"] = ftn
	r["feint"] = fen
	# uma linha por troca, na ordem
	var rcs = v.get("round_cfg", null)
	if not (rcs is Array) or rcs.size() < int(r.rounds):
		return {}
	var rc: Array = []
	for item in rcs:
		if not (item is Dictionary) or typeof(item.get("feints", null)) != TYPE_BOOL:
			return {}
		var n := _numeros(item, {"width_mult": [0.1, 3.0], "sweep_mult": [0.1, 3.0]})
		if n.is_empty():
			return {}
		n["feints"] = bool(item.feints)
		rc.append(n)
	r["round_cfg"] = rc
	var lv := _niveis(v.get("levels", null), {"sweep_s": [0.1, 10.0], "width_mult": [0.1, 3.0], "feint_chance": [0.0, 1.0]})
	if lv.is_empty():
		return {}
	r["levels"] = lv
	# golpes só visuais: ids de moves.json (texto livre aqui)
	var st = v.get("strikes", {})
	var sd := {}
	for k in ["green_low", "green_high", "jab", "direto"]:
		sd[k] = str(st.get(k, "")) if st is Dictionary else ""
	r["strikes"] = sd
	var rw = v.get("reward", null)
	var rr := _numeros(rw, {"max_seconds": [0.0, 600.0], "floor": [0.0, 1.0]}) if rw is Dictionary else {}
	if rr.is_empty():
		return {}
	r["reward"] = rr
	return r


## P2f: Pegada (design §6.1). Campo faltando ou fora de regra desliga só a Pegada.
func _bloco_pegada(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var r := _numeros(v, {"countdown_s": [0.0, 120.0], "rounds": [1.0, 9.0], "wins_needed": [1.0, 9.0], "round_s": [0.0, 120.0],
		"break_s": [0.0, 120.0], "goal": [1.0, 99.0], "positions": [1.0, 9.0], "start_fill": [0.0, 1.0], "grip_s": [0.0, 120.0],
		"fill_s": [0.001, 120.0], "drain_s": [0.001, 120.0], "pass_s": [0.0, 120.0], "sweep_s": [0.0, 120.0],
		"up_acc": [0.1, 100.0], "down_acc": [0.1, 100.0], "v_max": [0.01, 10.0], "m_min": [0.0, 1.0], "m_max": [0.0, 1.0],
		"min_shift": [0.0, 1.0], "moves_drawn": [1.0, 999.0], "dart_mult": [0.1, 10.0]})
	if r.is_empty():
		return {}
	for k in ["rounds", "wins_needed", "goal", "positions", "moves_drawn"]:
		r[k] = int(r[k])
	r["wins_needed"] = clampi(int(r.wins_needed), 1, int(r.rounds))
	# B6: valor fora do razoável (olhando o número cru, antes do recorte) volta ao padrão do design
	for par in [["round_s", 12.0, 1.0, 120.0], ["countdown_s", 2.0, 0.0, 10.0], ["break_s", 1.5, 0.0, 10.0]]:
		var cru = v.get(par[0], null)
		var x := float(cru)
		if x < float(par[2]) or x > float(par[3]):
			avisos.append("minigames.json: pegada.%s fora de %s a %s: usando %s." % [par[0], par[2], par[3], par[1]])
			r[par[0]] = float(par[1])
	if r.m_min >= r.m_max:
		avisos.append("minigames.json: pegada.m_min precisa ser menor que m_max.")
		return {}
	var ps = v.get("pos_speed", null)
	if not (ps is Array) or ps.size() < int(r.positions):
		return {}
	var psl: Array = []
	for x in ps:
		if typeof(x) != TYPE_FLOAT and typeof(x) != TYPE_INT:
			return {}
		psl.append(clampf(float(x), 0.1, 5.0))
	r["pos_speed"] = psl
	var au = v.get("aula", null)
	var aun := _numeros(au, {"center": [0.0, 1.0], "hold_s": [0.0, 30.0]}) if au is Dictionary else {}
	var ft = v.get("first_time", null)
	var ftn := _numeros(ft, {"slow_mult": [1.0, 5.0]}) if ft is Dictionary else {}
	if aun.is_empty() or ftn.is_empty():
		return {}
	r["aula"] = aun
	r["first_time"] = ftn
	var lv := _niveis(v.get("levels", null), {"band_h": [0.05, 0.9], "speed": [0.01, 5.0], "dwell_min": [0.0, 10.0],
		"dwell_max": [0.0, 10.0], "dart_chance": [0.0, 1.0]})
	if lv.is_empty():
		return {}
	for l in lv:
		l["dwell_max"] = maxf(l.dwell_max, l.dwell_min)
	r["levels"] = lv
	var rw = v.get("reward", null)
	var rr := _numeros(rw, {"max_seconds": [0.0, 600.0], "floor": [0.0, 1.0]}) if rw is Dictionary else {}
	if rr.is_empty():
		return {}
	r["reward"] = rr
	return r


## P2c: o sorteio do convite (invite.draw). Ausente ou ruim = os padrões do design §6.1 (spar e demo com peso 1).
## Devolve {last_mult, max_repeat, warm_excludes, seed_a, seed_b, seed_c, kinds: {id: {weight, gives_warm}}} (kinds em ordem do arquivo).
func _bloco_sorteio(v: Variant, kinds_convite: Dictionary) -> Dictionary:
	var d: Dictionary = v if v is Dictionary else {}
	var r := {"last_mult": 0.5, "max_repeat": 2, "warm_excludes": true, "seed_a": 1000003, "seed_b": 7919, "seed_c": 17, "kinds": {}, "slots": {}}
	# P2d: vagas {slot: {weight}} (ausente = {}: cada id é a sua vaga)
	var sl = d.get("slots", null)
	if sl is Dictionary:
		for s in sl:
			if sl[s] is Dictionary:
				var sw := _n(sl[s], "weight", 0.0, 100.0)
				r.slots[str(s)] = {"weight": 1.0 if is_nan(sw) else sw}
	for chave in ["last_mult", "max_repeat"]:
		var x := _n(d, chave, 0.0 if chave == "last_mult" else 1.0, 1.0 if chave == "last_mult" else 9.0)
		if not is_nan(x):
			r[chave] = int(x) if chave == "max_repeat" else x
	if typeof(d.get("warm_excludes", null)) == TYPE_BOOL:
		r["warm_excludes"] = d.warm_excludes
	for chave in ["seed_a", "seed_b", "seed_c"]:
		var x := _n(d, chave, 0.0, 1.0e9)
		if not is_nan(x):
			r[chave] = int(x)
	var ks = d.get("kinds", null)
	if ks is Dictionary and not ks.is_empty():
		for id in ks:
			var k = ks[id]
			if not (k is Dictionary):
				continue
			var w := _n(k, "weight", 0.0, 100.0)
			var entrada := {"weight": 1.0 if is_nan(w) else w, "gives_warm": typeof(k.get("gives_warm", null)) == TYPE_BOOL and bool(k.gives_warm)}
			if k.get("slot", null) is String and str(k.slot) != "":
				entrada["slot"] = str(k.slot)
			r.kinds[str(id)] = entrada
	else:  # sem bloco: spar e demo, como no design
		r.kinds = {"spar": {"weight": 1.0, "gives_warm": true}, "demo": {"weight": 1.0, "gives_warm": false}}
	return r
