class_name RondaData
extends RefCounted
## Ronda Noturna do Gato Preto: lê e valida data/ronda.json (capuz, tipos de noite, lenda). Arquivo ausente = `vazio`
## (o jogo segue como a 8a2: sem capuz, sem lenda). A região e os nós da árvore entram pelo FightData.
## Número fora da faixa volta ao padrão com aviso; tipo de noite com `kind` desconhecido sai com aviso.

const CAMINHO := "res://data/ronda.json"
const KINDS := ["stealth_scare", "alley_fight", "ringue_fight", "world_fight"]  # lógicas de noite que existem (SUSTO, briga de beco 2a1, Ringue da Lua 8b3)
const DESAFIOS := ["surprise", "early_finish", "clean_win", "surprise_early", "no_wave"]  # tipos de desafio dos bandidos
const REQUISITOS := ["legend_level", "milestone"]  # chaves aceitas em `requires` da briga
const REQUISITOS_RINGUE := ["legend_level", "boss_won", "national_belts_min"]  # chaves aceitas em `requires` do Ringue (8b3)
const REQUISITOS_MUNDO := ["world_belts_min", "ringue_won", "legend_min"]  # chaves aceitas em `requires` da chave mundial (10a)
const REQUISITOS_CHEFE := ["legend_level", "all_bandits", "regional_belts_min", "legend_min"]  # chaves aceitas em `requires` do chefe (2a2)

var vazio := true
var abertura := {"requires_milestone": "black_cat_rumor_heard", "campaigns_after_rumor": 1, "min_campaign": 3, "no_rumor_from_campaign": 5}
var capuz := {"first_after_s": 180.0, "interval_s": 300.0, "spot_by_location": {}, "hover_text": "hood_hover", "night_choice": "first_available", "hideout_from": ""}
var ordem: Array[String] = []  # night_order (só as noites válidas)
var noites: Dictionary = {}  # id -> bloco (números já validados)
var niveis: Array[int] = [1, 10, 24, 42, 64, 120]
var recortes: Array[String] = []  # chave de texto por nível (0..5)
var camadas: Array = []  # camadas da rua por nível (0..5)
var avisos: Array[String] = []


static func carregar(caminho: String = CAMINHO) -> RondaData:
	var r := RondaData.new()
	if not FileAccess.file_exists(caminho):
		return r
	var bruto = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (bruto is Dictionary):
		r._aviso("ronda.json ilegível: sem Ronda.")
		return r
	r._ler(bruto)
	return r


func _aviso(m: String) -> void:
	avisos.append(m)
	push_warning("RondaData: " + m)


## Número da chave na faixa; ausente/ruim = padrão (com aviso); fora da faixa é recortado.
func _num(d: Dictionary, chave: String, padrao: float, lo: float, hi: float, prefixo: String = "") -> float:
	var v = d.get(chave, null)
	if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT or not is_finite(float(v)):
		_aviso("%s%s ausente ou inválido: padrão %s." % [prefixo, chave, str(padrao)])
		return padrao
	return clampf(float(v), lo, hi)


func _ler(d: Dictionary) -> void:
	var o = d.get("opening", {})
	if o is Dictionary:
		abertura["requires_milestone"] = str(o.get("requires_milestone", abertura.requires_milestone))
		abertura["campaigns_after_rumor"] = int(_num(o, "campaigns_after_rumor", 1.0, 0.0, 99.0, "opening."))
		abertura["min_campaign"] = int(_num(o, "min_campaign", 3.0, 1.0, 999.0, "opening."))
		# Rede de segurança (decisão do dono): sem o boato até a campanha anterior, o capuz aparece a partir desta. Opcional.
		abertura["no_rumor_from_campaign"] = int(clampf(float(o.get("no_rumor_from_campaign", 5.0)), 1.0, 999.0)) if typeof(o.get("no_rumor_from_campaign", 5)) in [TYPE_INT, TYPE_FLOAT] else 5
	var h = d.get("hood", {})
	if h is Dictionary:
		capuz["first_after_s"] = _num(h, "first_after_s", 180.0, 1.0, 1.0e6, "hood.")
		capuz["interval_s"] = _num(h, "interval_s", 300.0, 1.0, 1.0e6, "hood.")
		var sp = h.get("spot_by_location", {})
		capuz["spot_by_location"] = sp.duplicate() if sp is Dictionary else {}
		capuz["hover_text"] = str(h.get("hover_text", "hood_hover"))
		capuz["night_choice"] = str(h.get("night_choice", "first_available"))
		capuz["hideout_from"] = str(h.get("hideout_from", ""))  # 2a1: noite que, disponível, faz o capuz abrir o Esconderijo
	var nn = d.get("nights", {})
	var ordem_bruta = d.get("night_order", [])
	if nn is Dictionary and ordem_bruta is Array:
		for id in ordem_bruta:
			var b = nn.get(str(id), null)
			if not (b is Dictionary):
				_aviso("night_order: noite '%s' não existe." % id)
				continue
			var n := _noite(str(id), b, nn)
			if n.is_empty():
				continue
			noites[str(id)] = n
			ordem.append(str(id))
			if str(id) == "world":  # 10a: os pontos do prego no complexo e no templo entram junto dos de sempre
				for k in n.hood_spot_by_location:
					if not capuz.spot_by_location.has(k):
						capuz.spot_by_location[k] = n.hood_spot_by_location[k]
	var lg = d.get("legend", {})
	if lg is Dictionary:
		var lv = lg.get("levels", null)
		var ok: Array[int] = []
		if lv is Array:
			for x in lv:
				if typeof(x) in [TYPE_INT, TYPE_FLOAT] and int(x) > (ok[-1] if not ok.is_empty() else 0):
					ok.append(int(x))
				else:
					ok = []
					break
		if not ok.is_empty():
			niveis = ok
		else:
			_aviso("legend.levels inválido (precisa crescer): padrão 1/10/24/42/64/120.")
		var rc = lg.get("clipping_text_by_level", [])
		for x in (rc if rc is Array else []):
			recortes.append(str(x))
		camadas = (lg.get("street_layers_by_level", []) as Array).duplicate(true) if lg.get("street_layers_by_level", []) is Array else []
	vazio = ordem.is_empty()


func _noite(id: String, b: Dictionary, todas: Dictionary = {}) -> Dictionary:
	var kind := str(b.get("kind", ""))
	if not (kind in KINDS):
		_aviso("noite '%s' com kind desconhecido ('%s'): ignorada." % [id, kind])
		return {}
	if kind == "ringue_fight":
		return _noite_ringue(id, b)
	if kind == "world_fight":
		return _noite_mundo(id, b)
	if kind == "alley_fight":
		return _noite_beco(id, b, todas.get("scare", {}) if todas.get("scare", {}) is Dictionary else {})
	var p := "nights.%s." % id
	var r := {"id": id, "kind": kind, "name": str(b.get("name", "")), "tip": str(b.get("tip", "")),
		"requires": (b.get("requires", {}) as Dictionary).duplicate() if b.get("requires", {}) is Dictionary else {},
		"countdown_s": _num(b, "countdown_s", 2.0, 0.0, 60.0, p), "night_s": _num(b, "night_s", 34.0, 1.0, 600.0, p),
		"intro_s": _num(b, "intro_s", 0.8, 0.0, 60.0, p), "advance_per_s": _num(b, "advance_per_s", 0.25, 0.01, 10.0, p),
		"scare_zone": _num(b, "scare_zone", 0.8, 0.0, 1.0, p), "grace_s": _num(b, "grace_s", 0.2, 0.0, 5.0, p),
		"scare_anim_s": _num(b, "scare_anim_s", 1.6, 0.0, 60.0, p), "seen_anim_s": _num(b, "seen_anim_s", 1.2, 0.0, 60.0, p),
		"hold_hint_s": _quieto(b, "hold_hint_s", 0.6, 0.0, 60.0)}  # D2: opcional (ausente = 0,6 s), sem aviso
	var oc: Array = []
	var lista = b.get("occurrences", [])
	for item in (lista if lista is Array else []):
		if not (item is Dictionary) or str(item.get("id", "")) == "":
			continue
		oc.append(_ocorrencia(item, p + "occurrences."))
	if oc.is_empty():
		_aviso("noite '%s' sem ocorrências: ignorada." % id)
		return {}
	r["occurrences"] = oc
	var lg = b.get("legend", {})
	r["legend"] = {"floor": int(_num(lg if lg is Dictionary else {}, "floor", 1.0, 0.0, 100.0, p + "legend.")),
		"per_scare": int(_num(lg if lg is Dictionary else {}, "per_scare", 1.0, 0.0, 100.0, p + "legend.")),
		"clean_bonus": int(_num(lg if lg is Dictionary else {}, "clean_bonus", 1.0, 0.0, 100.0, p + "legend."))}
	return r


## Número opcional: ausente ou ruim = padrão, sem aviso; fora da faixa é recortado.
func _quieto(d: Dictionary, chave: String, padrao: float, lo: float, hi: float) -> float:
	var v = d.get(chave, null)
	if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT or not is_finite(float(v)):
		return padrao
	return clampf(float(v), lo, hi)


## Uma ocorrência (ladrão/bandido): ciclo gap -> aviso -> olhando. Mesmo formato na Ronda 1 e na aproximação da briga.
func _ocorrencia(item: Dictionary, q: String) -> Dictionary:
	var a := _num(item, "gap_min", 2.0, 0.1, 60.0, q)
	var z := _num(item, "gap_max", 3.0, 0.1, 60.0, q)
	if a > z:
		var t := a
		a = z
		z = t
	return {"id": str(item.id), "spot": str(item.get("spot", "")), "name": str(item.get("name", "")), "gap_min": a, "gap_max": z,
		"warn_s": _num(item, "warn_s", 0.8, 0.0, 10.0, q), "look_s": _num(item, "look_s", 1.2, 0.0, 10.0, q),
		"fake_warn": _num(item, "fake_warn", 0.0, 0.0, 1.0, q)}


## Noite de briga de beco (Ronda 2a1): aproximação com os tempos da `scare` (`scare_b`) + bandidos. Sem bandido válido = ignorada.
func _noite_beco(id: String, b: Dictionary, scare_b: Dictionary) -> Dictionary:
	var p := "nights.%s." % id
	var rq: Dictionary = {}
	var ok_rq := true
	var rb = b.get("requires", {})
	if rb is Dictionary:
		for k in rb:
			if not (str(k) in REQUISITOS):
				_aviso("%srequires.%s desconhecido: noite indisponível." % [p, str(k)])
				ok_rq = false
		rq = {"legend_level": int(_quieto(rb, "legend_level", 0.0, 0.0, 99.0)), "milestone": str(rb.get("milestone", ""))}
	else:
		ok_rq = false
	var r := {"id": id, "kind": "alley_fight", "name": str(b.get("name", "")), "tip": str(b.get("tip", "")), "requires": rq, "disponivel": ok_rq,
		"countdown_s": _num(b, "countdown_s", 2.0, 0.0, 60.0, p), "approach_s": _num(b, "approach_s", 8.0, 1.0, 120.0, p),
		"prize_s": _num(b, "prize_s", 3.0, 0.0, 60.0, p),
		"intro_s": _quieto(scare_b, "intro_s", 0.8, 0.0, 60.0), "advance_per_s": _quieto(scare_b, "advance_per_s", 0.25, 0.01, 10.0),
		"scare_zone": _quieto(scare_b, "scare_zone", 0.8, 0.0, 1.0), "grace_s": _quieto(scare_b, "grace_s", 0.2, 0.0, 5.0),
		"scare_anim_s": _quieto(scare_b, "scare_anim_s", 1.6, 0.0, 60.0), "seen_anim_s": _quieto(scare_b, "seen_anim_s", 1.2, 0.0, 60.0),
		"hold_hint_s": _quieto(scare_b, "hold_hint_s", 0.6, 0.0, 60.0)}
	r["night_s"] = r.approach_s
	var lg = b.get("legend", {})
	var lgd: Dictionary = lg if lg is Dictionary else {}
	r["legend"] = {"floor": int(_num(lgd, "floor", 1.0, 0.0, 100.0, p + "legend.")), "per_scare": int(_num(lgd, "per_scare", 1.0, 0.0, 100.0, p + "legend.")),
		"win": int(_num(lgd, "win", 2.0, 0.0, 100.0, p + "legend.")), "clean_bonus": 0}
	var bandidos: Array = []
	var vistos: Array[String] = []
	var lista = b.get("bandits", [])
	for item in (lista if lista is Array else []):
		var bd := _bandido(item, p + "bandits.", vistos)
		if not bd.is_empty():
			bandidos.append(bd)
			vistos.append(str(bd.id))
	if bandidos.is_empty():
		_aviso("noite '%s' sem bandidos válidos: ignorada." % id)
		return {}
	r["bandits"] = bandidos
	r["boss"] = _chefe(b.get("boss", null), p + "boss.", vistos)  # 2a2: {} = sem chefe (a ficha "???" da 2a1 continua)
	r["occurrences"] = bandidos.map(func(x: Dictionary) -> Dictionary: return x.approach)
	return r


## Ringue da Lua (8b3): a noite da briga (tempos e lenda herdados da `alley` já lida) em chave de degraus. Sem a `alley` ou sem lutador = ignorada.
func _noite_ringue(id: String, b: Dictionary) -> Dictionary:
	var p := "nights.%s." % id
	var beco: Dictionary = noites.get("alley", {})
	if beco.is_empty():
		_aviso("%s: precisa da noite 'alley' antes dela em night_order: ignorada." % p)
		return {}
	var rq := {"legend_level": 0, "boss_won": "", "national_belts_min": 0}
	var ok_rq := true
	var rb = b.get("requires", null)
	if rb is Dictionary:
		for k in rb:
			if not (str(k) in REQUISITOS_RINGUE):
				_aviso("%srequires.%s desconhecido: Ringue indisponível." % [p, str(k)])
				ok_rq = false
		rq = {"legend_level": int(_quieto(rb, "legend_level", 0.0, 0.0, 99.0)), "boss_won": str(rb.get("boss_won", "")),
			"national_belts_min": int(_quieto(rb, "national_belts_min", 0.0, 0.0, 999.0))}
	else:
		ok_rq = false
	var r := beco.duplicate(true)
	r.erase("bandits")
	r.erase("boss")
	r.merge({"id": id, "kind": "ringue_fight", "name": str(b.get("name", "")), "arena": str(b.get("arena", "arena_ringue")), "requires": rq,
		"disponivel": ok_rq, "entrance_s": _quieto(b, "entrance_s", 1.5, 0.0, 30.0), "tip": str(b.get("tip", beco.get("tip", "")))}, true)
	var lutadores: Array = []
	var vistos: Array[String] = []
	var lista = b.get("fighters", [])
	for item in (lista if lista is Array else []):
		if not (item is Dictionary) or str(item.get("id", "")) == "":
			_aviso("%sfighters: lutador sem id: ignorado." % p)
			continue
		var passo := int(_quieto(item, "step", 0.0, 0.0, 99.0))
		var d: Dictionary
		if item.get("hidden", false) == true:
			d = {"id": str(item.id), "hidden": true, "style": {}, "challenge": {}, "passive": {}}
		else:
			d = _bandido(item, p + "fighters.", vistos)
			if d.is_empty():
				continue
			d["hidden"] = false
			d["anon"] = str(item.get("anon", ""))
			d["entrance_banner"] = str(item.get("entrance_banner", ""))
			d["transform_line"] = str(item.get("transform_line", ""))
			_extras_ringue(item, d)
		d["step"] = passo if passo > 0 else lutadores.size() + 1
		vistos.append(str(d.id))
		lutadores.append(d)
	lutadores.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.step) < int(y.step))
	var tem_lutador := false
	for d in lutadores:
		tem_lutador = tem_lutador or not bool(d.hidden)
	if not tem_lutador:
		_aviso("noite '%s' sem lutador válido: ignorada." % id)
		return {}
	r["fighters"] = lutadores
	r["occurrences"] = lutadores.filter(func(x: Dictionary) -> bool: return not bool(x.hidden)).map(func(x: Dictionary) -> Dictionary: return x.approach)
	return r


## Chave mundial (10a): a noite da briga em chave de degraus, só no complexo e no templo. Sem a `alley` ou sem vilão = ignorada.
func _noite_mundo(id: String, b: Dictionary) -> Dictionary:
	var p := "nights.%s." % id
	var beco: Dictionary = noites.get("alley", {})
	if beco.is_empty():
		_aviso("%s: precisa da noite 'alley' antes dela em night_order: ignorada." % p)
		return {}
	var rq := {"world_belts_min": 0, "ringue_won": "", "legend_min": 0}
	var ok_rq := true
	var rb = b.get("requires", null)
	if rb is Dictionary:
		for k in rb:
			if not (str(k) in REQUISITOS_MUNDO):
				_aviso("%srequires.%s desconhecido: chave indisponível." % [p, str(k)])
				ok_rq = false
		rq = {"world_belts_min": int(_quieto(rb, "world_belts_min", 0.0, 0.0, 999.0)), "ringue_won": str(rb.get("ringue_won", "")),
			"legend_min": int(_quieto(rb, "legend_min", 0.0, 0.0, 1.0e9))}
	else:
		ok_rq = false
	var r := beco.duplicate(true)
	r.erase("bandits")
	r.erase("boss")
	var locais: Array = []
	for x in (b.get("locations", []) if b.get("locations", []) is Array else []):
		locais.append(str(x))
	var pist = b.get("clues", {})
	var pd: Dictionary = pist if pist is Dictionary else {}
	var cap = b.get("capivarao", {})
	var cd: Dictionary = cap if cap is Dictionary else {}
	var lin: Dictionary = {}
	for k in (cd.get("lines", {}) if cd.get("lines", {}) is Dictionary else {}):
		lin[str(k)] = str(cd.lines[k])
	var com = b.get("comic", {})
	var cmd: Dictionary = com if com is Dictionary else {}
	var capa = cmd.get("cover", {})
	var paginas: Array = []
	for pg in (cmd.get("pages", []) if cmd.get("pages", []) is Array else []):
		if pg is Dictionary and str(pg.get("id", "")) != "":
			paginas.append({"id": str(pg.id), "fighter": str(pg.get("fighter", "")), "image": str(pg.get("image", "")),
				"image_rare": str(pg.get("image_rare", "")), "title": str(pg.get("title", "")), "artist": str(pg.get("artist", "")),
				"caption": str(pg.get("caption", ""))})
	var spots := {}
	var hs = b.get("hood_spot_by_location", {})
	for k in (hs if hs is Dictionary else {}):
		spots[str(k)] = str(hs[k])
	r.merge({"id": id, "kind": "world_fight", "name": str(b.get("name", "")), "arena": str(b.get("arena", "arena_noite_mundial")), "requires": rq,
		"disponivel": ok_rq and not locais.is_empty(), "entrance_s": _quieto(b, "entrance_s", 1.5, 0.0, 30.0), "tip": str(b.get("tip", beco.get("tip", ""))),
		"locations": locais, "hood_spot_by_location": spots,
		"clues": {"ally": str(pd.get("ally", "")), "max": int(_quieto(pd, "max", 2.0, 0.0, 9.0)), "guard_add": _quieto(pd, "guard_add", 0.1, 0.0, 1.0),
			"lock_add": _quieto(pd, "lock_add", 0.2, 0.0, 1.0)},
		"capivarao": {"bust": str(cd.get("bust", "")), "lines": lin},
		"comic": {"cover": {"id": str(capa.get("id", "")), "image": str(capa.get("image", "")), "title": str(capa.get("title", ""))} if capa is Dictionary else {},
			"pages": paginas}}, true)
	var lutadores: Array = []
	var vistos: Array[String] = []
	var lista = b.get("fighters", [])
	for item in (lista if lista is Array else []):
		if not (item is Dictionary) or str(item.get("id", "")) == "":
			_aviso("%sfighters: lutador sem id: ignorado." % p)
			continue
		var passo := int(_quieto(item, "step", 0.0, 0.0, 99.0))
		var d: Dictionary
		if item.get("hidden", false) == true:
			d = {"id": str(item.id), "hidden": true, "style": {}, "challenge": {}, "passive": {}}
		else:
			d = _bandido(item, p + "fighters.", vistos)
			if d.is_empty():
				continue
			d["hidden"] = false
			d["anon"] = str(item.get("anon", ""))
			d["entrance_banner"] = str(item.get("entrance_banner", ""))
			var cl: Array = []
			for x in (item.get("clue_lines", []) if item.get("clue_lines", []) is Array else []):
				cl.append(str(x))
			d["clue_lines"] = cl
			d["moment"] = (item.moment as Dictionary).duplicate(true) if item.get("moment", null) is Dictionary else {}
			d["clue"] = {"agility_cut": _quieto(item.clue, "agility_cut", 0.0, 0.0, 1.0)} if item.get("clue", null) is Dictionary else {}  # B3: pista tira agilidade
			d["signal"] = (item.signal as Dictionary).duplicate(true) if item.get("signal", null) is Dictionary else {}
			_extras_chefe_mundo(item, d, p + "fighters." + str(d.id) + ".")
		d["step"] = passo if passo > 0 else lutadores.size() + 1
		vistos.append(str(d.id))
		lutadores.append(d)
	lutadores.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.step) < int(y.step))
	if not lutadores.any(func(x: Dictionary) -> bool: return not bool(x.hidden)):
		_aviso("noite '%s' sem lutador válido: ignorada." % id)
		return {}
	for x in lutadores:  # 10b: o 1º lutador de uma fase 1 precisa de uma passiva para copiar (`passive_from`), senão vira luta de 1 fase
		if x.has("phase1") and not (x.phase1 as Dictionary).is_empty():
			var de := str(x.phase1.passive_from)
			if de != "" and not lutadores.any(func(y: Dictionary) -> bool: return str(y.id) == de and not bool(y.hidden)):
				_aviso("%sfighters.%s.phase1.passive_from '%s' não existe: luta de 1 fase só." % [p, x.id, de])
				x["phase1"] = {}
	r["fighters"] = lutadores
	r["occurrences"] = lutadores.filter(func(x: Dictionary) -> bool: return not bool(x.hidden)).map(func(x: Dictionary) -> Dictionary: return x.approach)
	r["final"] = _final_mundo(b.get("final", null), p + "final.")
	return r


## 10c1: o capítulo final (Capitão Naufrágio). `hidden` verdadeiro (ou ausente) = {} (o jogo não lê nada do bloco). Fica FORA de `fighters`.
## Ruim (sem lutador válido) = {} com aviso.
func _final_mundo(fb: Variant, p: String) -> Dictionary:
	if not (fb is Dictionary) or fb.get("hidden", true) != false:
		return {}
	var item = fb.get("fighter", null)
	var d := _bandido(item, p + "fighter.", [])
	if d.is_empty():
		_aviso("%s sem lutador válido: capítulo final desligado." % p)
		return {}
	d["hidden"] = false
	d["step"] = 4
	d["anon"] = str(item.get("anon", ""))
	d["entrance_banner"] = str(item.get("entrance_banner", ""))
	var cl: Array = []
	for x in (item.get("clue_lines", []) if item.get("clue_lines", []) is Array else []):
		cl.append(str(x))
	d["clue_lines"] = cl
	d["moment"] = (item.moment as Dictionary).duplicate(true) if item.get("moment", null) is Dictionary else {}
	var passos: Array = []
	var cd = item.get("clue", {})
	for x in (cd.get("steps", []) if cd is Dictionary and cd.get("steps", []) is Array else []):
		if x is Dictionary:
			passos.append({"wave_mult": _quieto(x, "wave_mult", 0.0, -99.0, 99.0), "low_s": _quieto(x, "low_s", 0.0, -99.0, 99.0)})
	d["clue"] = {"agility_cut": 0.0, "steps": passos}
	d["signal"] = (item.signal as Dictionary).duplicate(true) if item.get("signal", null) is Dictionary else {}
	d["preview_samples"] = int(_quieto(item, "preview_samples", 500.0, 10.0, 5000.0))
	_extras_chefe_mundo(item, d, p + "fighter.")
	var rq = fb.get("requires", {})
	var rqd: Dictionary = rq if rq is Dictionary else {}
	var paginas: Array = []
	for pg in (fb.get("comic_pages", []) if fb.get("comic_pages", []) is Array else []):
		if pg is Dictionary and str(pg.get("id", "")) != "":
			paginas.append({"id": str(pg.id), "fighter": str(pg.get("fighter", "")), "image": str(pg.get("image", "")),
				"image_rare": str(pg.get("image_rare", "")), "title": str(pg.get("title", "")), "artist": str(pg.get("artist", "")),
				"caption": str(pg.get("caption", "")), "panels": int(_quieto(pg, "panels", 0.0, 0.0, 99.0))})
	var carimbo = fb.get("cover_stamp", {})
	var lin: Dictionary = {}
	var cap = fb.get("capivarao_lines", {})
	for k in (cap if cap is Dictionary else {}):
		lin[str(k)] = str(cap[k])
	var osm = fb.get("osmar_line", {})
	var cartao = fb.get("card", {})
	return {"requires": {"won": str(rqd.get("won", "")), "after_campaigns": int(_quieto(rqd, "after_campaigns", 0.0, 0.0, 99.0))},
		"card": {"title": str(cartao.get("title", "")), "subtitle": str(cartao.get("subtitle", "")), "art": str(cartao.get("art", ""))} if cartao is Dictionary else {},
		"comic_pages": paginas,
		"cover_stamp": {"id": str(carimbo.get("id", "")), "image": str(carimbo.get("image", "")), "text": str(carimbo.get("text", ""))} if carimbo is Dictionary else {},
		"capivarao_lines": lin,
		"osmar_line": {"id": str(osm.get("id", "")), "trigger": str(osm.get("trigger", "")), "repeat": str(osm.get("repeat", "once"))} if osm is Dictionary else {},
		"fighter": d}


## 10b: campos opcionais do chefe de 2 fases (Cornélio): `phase1` (o Magno "com tudo"), `between` (a virada), `lines`, `night_move`,
## troféu, título da imprensa, camada do menu, letreiro da fase 2. Ausente/ruim = vazio (o vilão luta como os outros).
func _extras_chefe_mundo(item: Dictionary, d: Dictionary, q: String) -> void:
	var f1 = item.get("phase1", null)
	d["phase1"] = {}
	if f1 is Dictionary:
		var fo := _quieto(f1, "strength", 0.0, 0.0, 1.0e15)
		var ag := _quieto(f1, "agility", 0.0, 0.0, 1.0e15)
		var re := _quieto(f1, "endurance", 0.0, 0.0, 1.0e15)
		if fo > 0.0 and ag > 0.0 and re > 0.0 and str(f1.get("passive_from", "")) != "":
			d["phase1"] = {"id": str(f1.get("id", str(d.id) + "_p1")), "passive_from": str(f1.passive_from), "name": str(f1.get("name", "")),
				"nickname": str(f1.get("nickname", "")), "profile": str(f1.get("profile", "")), "strength": fo, "agility": ag, "endurance": re,
				"look": str(f1.get("look", ""))}
		else:
			_aviso("%sphase1 sem atributo positivo ou sem passive_from: luta de 1 fase só." % q)
	var bt = item.get("between", null)
	var bd: Dictionary = bt if bt is Dictionary else {}
	d["between"] = {"carry_life": bool(bd.get("carry_life", true)), "heal": _quieto(bd, "heal", 0.0, 0.0, 1.0), "turn_s": _quieto(bd, "turn_s", 5.0, 0.0, 60.0),
		"turn_s_short": _quieto(bd, "turn_s_short", 2.0, 0.0, 60.0), "banner": str(bd.get("banner", ""))}
	for k in ["lines", "night_move", "trophy"]:
		var v = item.get(k, null)
		d[k] = (v as Dictionary).duplicate(true) if v is Dictionary else {}
	for k in ["press_title", "menu_layer", "phase2_banner"]:
		d[k] = str(item.get(k, ""))


## Todos os lutadores com luta (bandidos, chefe, Ringue e chave mundial): para a validação e a aproximação.
func _todos_lutadores() -> Array:
	var beco: Dictionary = noites.get("alley", {})
	var todos: Array = beco.get("bandits", []).duplicate()
	if not beco.get("boss", {}).is_empty():
		todos.append(beco.boss)
	for rf in noites.get("ringue", {}).get("fighters", []):
		if not bool(rf.hidden):
			todos.append(rf)
	for wf in noites.get("world", {}).get("fighters", []):
		if not bool(wf.hidden):
			todos.append(wf)
	var fin: Dictionary = noites.get("world", {}).get("final", {})
	if not fin.is_empty():
		todos.append(fin.fighter)  # 10c1: o Capitão Naufrágio (fora de `fighters`)
	return todos


## 8b4: campos opcionais do campeão do Ringue (momento, troféu, título, camada do menu, capuz de viseira, falas do Osmar e do James).
## Ausente = o degrau não tem prêmio (Lobo e Vampiro seguem como na 8b3).
func _extras_ringue(item: Dictionary, d: Dictionary) -> void:
	var bo = item.get("blackout", null)
	if bo is Dictionary:
		d["blackout"] = {"after_round": int(_quieto(bo, "after_round", 1.0, 1.0, 99.0)), "dark_s": _quieto(bo, "dark_s", 1.0, 0.0, 10.0),
			"visual_only": true, "chains": bo.get("chains", false) == true, "closer": bo.get("closer", false) == true}
	var tr = item.get("trophy", null)
	if tr is Dictionary:
		d["trophy"] = {"id": str(tr.get("id", "")), "slot": int(_quieto(tr, "slot", 0.0, 0.0, 3.0)), "sprite": str(tr.get("sprite", "")),
			"sprite_rare": str(tr.get("sprite_rare", "")), "name": str(tr.get("name", "")), "name_rare": str(tr.get("name_rare", ""))}
	d["press_title"] = str(item.get("press_title", ""))
	d["menu_layer"] = str(item.get("menu_layer", ""))
	var hv = item.get("hood_variant", null)
	if hv is Dictionary and str(hv.get("id", "")) != "":
		d["hood_variant"] = {"id": str(hv.id), "sprite_suffix": str(hv.get("sprite_suffix", "")), "text": str(hv.get("text", ""))}
	var ol = item.get("osmar_lines", null)
	if ol is Dictionary:
		d["osmar_lines"] = {"win": int(_quieto(ol, "win", 0.0, 0.0, 99.0)), "challenge": int(_quieto(ol, "challenge", 0.0, 0.0, 99.0))}
	var jl = item.get("james_line", null)
	if jl is Dictionary and str(jl.get("line", "")) != "":
		d["james_line"] = {"line": str(jl.line), "clipping_headline": str(jl.get("clipping_headline", "")), "clipping_source": str(jl.get("clipping_source", ""))}


func _bandido(item: Variant, p: String, vistos: Array[String]) -> Dictionary:
	if not (item is Dictionary) or str(item.get("id", "")) == "" or str(item.id) in vistos:
		_aviso("%s: bandido sem id ou repetido: ignorado." % p)
		return {}
	var id := str(item.id)
	var q := "%s%s." % [p, id]
	var ap = item.get("approach", null)
	var f := _quieto(item, "strength", 0.0, 0.0, 1.0e15)
	var a := _quieto(item, "agility", 0.0, 0.0, 1.0e15)
	var r := _quieto(item, "endurance", 0.0, 0.0, 1.0e15)
	if not (ap is Dictionary) or f <= 0.0 or a <= 0.0 or r <= 0.0:
		_aviso("%s: sem aproximação ou atributo não positivo: bandido ignorado." % q)
		return {}
	var ap2: Dictionary = (ap as Dictionary).duplicate()
	if str(ap2.get("id", "")) == "":
		ap2["id"] = id
	var d := {"id": id, "approach": _ocorrencia(ap2, q + "approach."), "name": str(item.get("name", "")), "nickname": str(item.get("nickname", "")),
		"profile": str(item.get("profile", "")), "strength": f, "agility": a, "endurance": r,
		"passive": (item.get("passive", {}) as Dictionary).duplicate(true) if item.get("passive", {}) is Dictionary else {},
		"clipping": str(item.get("clipping", "")), "style": {}, "challenge": {}, "dossier": {}}
	var ds = item.get("dossier", {})
	if ds is Dictionary:
		d["dossier"] = {"portrait": str(ds.get("portrait", "")), "rap_sheet": str(ds.get("rap_sheet", "")),
			"headline": str(ds.get("headline", "")), "witness": str(ds.get("witness", ""))}
	var ch = item.get("challenge", null)
	if ch is Dictionary and str(ch.get("type", "")) in DESAFIOS:
		d["challenge"] = {"type": str(ch.type), "text": str(ch.get("text", "")),
			"max_round": int(_quieto(ch, "max_round", 2.0, 1.0, 9.0)), "min_life": _quieto(ch, "min_life", 0.6, 0.0, 1.0)}
		var st = item.get("style", null)
		if st is Dictionary and str(st.get("id", "")) != "":
			d["style"] = {"id": str(st.id), "field": str(st.get("field", "")), "option": str(st.get("option", ""))}
	else:
		_aviso("%s: desafio ausente ou com tipo desconhecido: bandido sem desafio e sem estilo." % q)
	return d


## O chefe (2a2): um bandido com extras (arena, letreiro, apagão, troféu, título, camada do menu). Ausente/ruim = {}.
func _chefe(item: Variant, p: String, vistos: Array[String]) -> Dictionary:
	if item == null:
		return {}
	var d := _bandido(item, p, vistos)
	if d.is_empty():
		return {}
	var rq := {"legend_level": 0, "all_bandits": false, "regional_belts_min": 0, "legend_min": 0}
	var ok_rq := true
	var rb = item.get("requires", null)
	if rb is Dictionary:
		for k in rb:
			if not (str(k) in REQUISITOS_CHEFE):
				_aviso("%srequires.%s desconhecido: chefe indisponível." % [p, str(k)])
				ok_rq = false
		rq = {"legend_level": int(_quieto(rb, "legend_level", 0.0, 0.0, 99.0)), "all_bandits": bool(rb.get("all_bandits", false)),
			"regional_belts_min": int(_quieto(rb, "regional_belts_min", 0.0, 0.0, 999.0)),
			"legend_min": int(_quieto(rb, "legend_min", 0.0, 0.0, 1.0e9))}  # P1d: lenda (o número) mínima do chefe
	else:
		ok_rq = false
	d["requires"] = rq
	d["disponivel"] = ok_rq
	d["arena"] = str(item.get("arena", "arena_alley"))
	d["entrance_banner"] = str(item.get("entrance_banner", ""))
	d["entrance_s"] = _quieto(item, "entrance_s", 1.5, 0.0, 30.0)
	var bo = item.get("blackout", {})
	var bod: Dictionary = bo if bo is Dictionary else {}
	d["blackout"] = {"after_round": int(_quieto(bod, "after_round", 2.0, 1.0, 99.0)), "dark_s": _quieto(bod, "dark_s", 1.0, 0.0, 10.0), "visual_only": true}
	var tr = item.get("trophy", {})
	var trd: Dictionary = tr if tr is Dictionary else {}
	d["trophy"] = {"id": str(trd.get("id", "")), "slot": int(_quieto(trd, "slot", 0.0, 0.0, 3.0)), "sprite": str(trd.get("sprite", "")),
		"sprite_rare": str(trd.get("sprite_rare", "")), "name": str(trd.get("name", "")), "name_rare": str(trd.get("name_rare", ""))}
	d["press_title"] = str(item.get("press_title", ""))
	d["menu_layer"] = str(item.get("menu_layer", ""))
	return d


## Termina a validação com os dados do jogo: passiva do bandido (a mesma regra da liga) e estilo (a opção tem de existir no
## disciples.json, com `requires` igual a "black_cat_style:<id>"). Inválido = sem passiva / sem estilo, com aviso.
func validar_com(lutas: FightData, disc: DiscipulosData) -> void:
	for b in _todos_lutadores():
		if not b.passive.is_empty() and lutas != null:
			b["passive"] = lutas._validar_passiva_adv(b.passive, str(b.id))
		var st: Dictionary = b.style
		if st.is_empty() or disc == null:
			continue
		var o: Dictionary = disc._opcao(str(st.field), str(st.option))
		if o.is_empty() or str(o.get("requires", "")) != "black_cat_style:%s" % st.id:
			_aviso("bandido '%s': estilo '%s' não existe no disciples.json (ou o requires não bate): sem estilo." % [b.id, st.id])
			b["style"] = {}


## Bloco da aproximação de um bandido, no formato que a RondaLogica lê (1 ocorrência, night_s = approach_s). {} se o id não existe.
func cfg_aproximacao(bandido_id: String) -> Dictionary:
	var beco: Dictionary = noites.get("alley", {})
	for b in _todos_lutadores():
		if str(b.id) == bandido_id:
			var c := beco.duplicate()
			c["occurrences"] = [b.approach]
			c["night_s"] = beco.approach_s
			return c
	return {}


## Nível (0 a niveis.size()) de uma lenda.
func nivel_de(lenda: int) -> int:
	var n := 0
	for x in niveis:
		if lenda >= x:
			n += 1
	return n


## Chave de texto do recorte do nível (nível 0 = o de sempre).
func chave_recorte(nivel: int) -> String:
	if nivel >= 0 and nivel < recortes.size():
		return recortes[nivel]
	return "black_cat_clipping"
