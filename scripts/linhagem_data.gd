class_name LinhagemData
extends RefCounted
## Fase 9a2: dados da segunda arte (data/linhagem.json): plano B, mentor, minigame. A região LINHAGEM da árvore entra pelo FightData.
## Arquivo ausente ou inválido = `ativo` falso (jogo da P2f).

const CAMINHO := "res://data/linhagem.json"

var ativo := false
var base_mult := 0.6
var max_mult := 0.8
var campos: Dictionary = {}  # tipo da passiva -> campos enfraquecidos pelo plano B
var mentor_line_seconds := 4.0
var mentor_max_seconds := 15.0
var mentor_lines: Dictionary = {}  # arte -> [ids das falas]
var split := 0.5  # peso do minigame da 2ª arte na vaga train (a principal fica com 1 - split)
# 10c2: a arte do Gato Preto (O LENÇOL): {} = sem o bloco (jogo da 10c1). Chaves: id, won (vitórias do Visitante que liberam),
# teacher_text, name_text, icon, notice, passive (a passiva validada), sheet_view (tempos da tela do pano).
var black_cat: Dictionary = {}

const CAMPOS_PANO := {"damage_mult": [0.1, 2.0], "taken_mult": [0.1, 2.0], "interval_mult": [0.1, 3.0], "hits_to_fill": [1.0, 9.0],
	"launch_s": [0.0, 3.0], "cover_s": [0.2, 6.0], "cover_interval_mult": [0.1, 2.0], "min_cover_s": [0.0, 3.0], "round_wait_s": [0.0, 5.0],
	"ko_life_max": [0.0, 1.0], "ko_base": [0.0, 1.0], "ko_strength_min": [0.1, 5.0], "ko_strength_max": [0.1, 5.0], "ko_cap": [0.0, 1.0]}


static func carregar(caminho: String = CAMINHO) -> LinhagemData:
	var d := LinhagemData.new()
	if not FileAccess.file_exists(caminho):
		return d
	var j = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (j is Dictionary):
		push_warning("LinhagemData: arquivo inválido: sem 2ª arte.")
		return d
	var pb = j.get("plan_b", null)
	if not (pb is Dictionary) or not (pb.get("fields", null) is Dictionary):
		push_warning("LinhagemData: plan_b ausente: sem 2ª arte.")
		return d
	d.base_mult = clampf(float(pb.get("base_mult", 0.6)), 0.0, 1.0)
	d.max_mult = clampf(float(pb.get("max_mult", 0.8)), d.base_mult, 1.0)
	for tipo in pb.fields:
		if str(tipo) in FightData.TIPOS_PASSIVA_JOGADOR and pb.fields[tipo] is Array:
			d.campos[str(tipo)] = pb.fields[tipo].map(func(x): return str(x))
	var m = j.get("mentor", {})
	if m is Dictionary:
		d.mentor_line_seconds = clampf(float(m.get("line_seconds", 4.0)), 0.5, 60.0)
		d.mentor_max_seconds = clampf(float(m.get("max_seconds", 15.0)), 1.0, 600.0)
		var ln = m.get("lines", {})
		if ln is Dictionary:
			for a in ln:
				if ln[a] is Array:
					d.mentor_lines[str(a)] = ln[a].map(func(x): return str(x))
	var mg = j.get("minigame", {})
	if mg is Dictionary:
		d.split = clampf(float(mg.get("second_art_split", 0.5)), 0.0, 1.0)
	d.black_cat = _ler_gato_preto(j.get("black_cat_art", null))
	d.ativo = true
	return d


## 10c2: o bloco `black_cat_art`. Inválido = {} (sem a 3ª arte, com aviso).
static func _ler_gato_preto(b: Variant) -> Dictionary:
	if b == null:
		return {}
	if not (b is Dictionary) or str(b.get("id", "")) == "" or not (b.get("passive", null) is Dictionary):
		push_warning("LinhagemData: black_cat_art inválido; sem a arte do Gato Preto.")
		return {}
	var bp: Dictionary = b.passive
	if str(bp.get("type", "")) != "sheet":
		push_warning("LinhagemData: a passiva do Gato Preto precisa ser type sheet; sem a arte.")
		return {}
	var P := {"type": "sheet", "id": str(bp.get("id", "gato_preto_1")), "name": str(bp.get("name", "")), "line": str(bp.get("line", "")),
		"need_ahead": 0}
	for campo in CAMPOS_PANO:
		var v = bp.get(campo, null)
		if not (v is float or v is int) or float(v) < CAMPOS_PANO[campo][0] or float(v) > CAMPOS_PANO[campo][1]:
			push_warning("LinhagemData: passiva do Gato Preto: '%s' ausente ou fora do limite; sem a arte." % campo)
			return {}
		P[campo] = int(v) if campo == "hits_to_fill" else float(v)
	var taticas := {}
	var tt = bp.get("tactics", {})
	for id in ["aggressive", "defensive", "counter"]:
		taticas[id] = {"ko_mult": clampf(float(tt[id].get("ko_mult", 1.0)) if (tt is Dictionary and tt.get(id, null) is Dictionary) else 1.0, 0.0, 3.0)}
	P["tactics"] = taticas
	var vista = b.get("sheet_view", {})
	var sv := {"fly_s": 0.10, "cover_s": 0.10, "out_s": 0.20, "ko_out_s": 0.15, "wiggle_fps": 5, "sink_s": 0.10, "pips": int(P.hits_to_fill),
		"pip_drain": true, "size_by_height": [78, 96, 124]}
	if vista is Dictionary:
		for k in vista:
			if not sv.has(k):
				continue
			var num_ok: bool = (vista[k] is float or vista[k] is int) and (sv[k] is float or sv[k] is int)
			if num_ok or typeof(vista[k]) == typeof(sv[k]):
				sv[k] = vista[k]
	if int(sv.pips) != int(P.hits_to_fill):
		push_warning("LinhagemData: sheet_view.pips diferente de hits_to_fill; vale hits_to_fill.")
		sv["pips"] = int(P.hits_to_fill)
	var req = b.get("requires", {})
	return {"id": str(b.id), "won": maxi(1, int(req.get("night_final_won", 1))) if req is Dictionary else 1,
		"teacher_text": str(b.get("teacher_text", "")), "name_text": str(b.get("name_text", "")), "icon": str(b.get("icon", "")),
		"notice": str(b.get("notice", "")), "passive": P, "sheet_view": sv}
