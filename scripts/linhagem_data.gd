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
	d.ativo = true
	return d
