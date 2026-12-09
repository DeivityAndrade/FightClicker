class_name TemploData
extends EliteData
## Fase 9c1: conteúdo do Templo na Montanha (data/temple.json): o gerador que só existe lá (gente que sobe a serra), os 4 reforços dele,
## a 7ª melhoria dos aparelhos, a chegada, o anúncio, os objetos do Arco 5 e a dica de 2ª arte contra o campeão mundial.
## Reaproveita a leitura do EliteData/CentroData (geradores, melhorias, reforços). O local (locations.json) entra por fora.
## Arquivo ausente = jogo da 9b. Campo ruim sai com aviso (mesma regra de sempre).

const CAMINHO_TEMPLO := "res://data/temple.json"

var chegada: Dictionary = {}  # {milestone, permanent_flag, trigger, first_line, again_group, max_seconds}
var ciclo: Dictionary = {}  # {seconds, phases [ids]}: o céu do templo (só visual)
var anuncio: Dictionary = {}  # {title_key, line_key, notice_title_key, notice_line_key, notice_milestone}
var objetos: Array[Dictionary] = []  # [{id, spot, sprite, source_line, hover_key}]
var inicio: Dictionary = {}  # 9c2: {max_level, locations [{level, location, anchor_opponent, attr_share, apparatus_level, art_apparatus}]}; {} = sem degraus
var dica_bento: Dictionary = {}  # {opponent, by_type {tipo: {art, weak}}, line_key, line_weak_key, choice_tag_key, choice_requires_milestone}


static func carregar_templo(caminho: String = CAMINHO_TEMPLO) -> TemploData:
	var d := TemploData.new()
	if FileAccess.file_exists(caminho):
		var dados: Dictionary = TrainingData._ler_json(caminho)
		d._ler(dados)
		if d.ativo:
			var t := TrainingData.new()
			t._ler_reforcos(dados.get("crew_upgrades", []))
			d.reforcos = t.reforcos
			d.chegada = d._dict(dados.get("arrival", null))
			d.anuncio = d._dict(dados.get("announce", null))
			d.ciclo = d._ler_ciclo(dados.get("day_cycle", null))
			d.objetos = d._ler_objetos(dados.get("objects", []))
			d.dica_bento = d._ler_dica(dados.get("bento_plan_b_tip", null))
			d.inicio = d._ler_inicio(dados.get("start_ahead", null))
	return d


func validar_templo(dados: TrainingData, academia: GymData) -> void:
	validar_elite(dados, academia)
	if not ativo:
		chegada = {}
		anuncio = {}
		ciclo = {}
		objetos = []
		dica_bento = {}


func _dict(v: Variant) -> Dictionary:
	return (v as Dictionary).duplicate(true) if v is Dictionary else {}


func _ler_objetos(v: Variant) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	if not (v is Array):
		return r
	var ids := {}
	for item in v:
		if not (item is Dictionary):
			continue
		var id := str(item.get("id", ""))
		var hover := str(item.get("hover_key", ""))
		if id == "" or ids.has(id) or hover == "":
			push_warning("TemploData: objeto '%s' sem id/hover ou repetido: ignorado." % id)
			continue
		ids[id] = true
		r.append({"id": id, "spot": str(item.get("spot", "")), "sprite": str(item.get("sprite", id)),
			"source_line": str(item.get("source_line", "")), "hover_key": hover})
	return r


func _ler_dica(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var tabela := {}
	var bruto = v.get("by_type", {})
	if bruto is Dictionary:
		for tipo in bruto:
			var e = bruto[tipo]
			if e is Dictionary and str(e.get("art", "")) != "":
				tabela[str(tipo)] = {"art": str(e.art), "weak": bool(e.get("weak", false)) if typeof(e.get("weak", false)) == TYPE_BOOL else false}
	if tabela.is_empty():
		push_warning("TemploData: bento_plan_b_tip sem tabela: dica desligada.")
		return {}
	return {"opponent": str(v.get("opponent", "")), "by_type": tabela,
		"line_key": str(v.get("line_key", "bento_tip_line")), "line_weak_key": str(v.get("line_weak_key", "bento_tip_line_weak")),
		"choice_tag_key": str(v.get("choice_tag_key", "bento_tip_choice_tag")),
		"choice_requires_milestone": str(v.get("choice_requires_milestone", ""))}


## 9c2: "começar mais à frente". Degrau com campo ruim sai com aviso; os degraus ficam em ordem e sem buraco (1, 2, ...).
func _ler_inicio(v: Variant) -> Dictionary:
	if not (v is Dictionary) or not (v.get("locations", null) is Array):
		return {}
	var por_nivel := {}
	for item in v.locations:
		if not (item is Dictionary):
			continue
		var nivel := int(TrainingData._num(item, "level", 0.0, 0.0, 99.0, "start_ahead."))
		var local := str(item.get("location", ""))
		var ancora := str(item.get("anchor_opponent", ""))
		if nivel < 1 or local == "" or ancora == "" or por_nivel.has(nivel):
			push_warning("TemploData: degrau de começo inválido ou repetido (nível %d): ignorado." % nivel)
			continue
		por_nivel[nivel] = {"level": nivel, "location": local, "anchor_opponent": ancora,
			"attr_share": TrainingData._num(item, "attr_share", 0.0, 0.0, 1.0, "start_ahead."),
			"apparatus_level": int(TrainingData._num(item, "apparatus_level", 0.0, 0.0, 7.0, "start_ahead.")),
			"art_apparatus": bool(item.get("art_apparatus", false)) if typeof(item.get("art_apparatus", false)) == TYPE_BOOL else false}
	var lista: Array = []
	var n := 1
	while por_nivel.has(n):
		lista.append(por_nivel[n])
		n += 1
	if lista.is_empty():
		return {}
	var teto := int(TrainingData._num(v, "max_level", float(lista.size()), 0.0, 99.0, "start_ahead."))
	return {"max_level": mini(teto, lista.size()), "locations": lista}


func _ler_ciclo(v: Variant) -> Dictionary:
	var fases: Array = []
	if v is Dictionary and v.get("phases", null) is Array:
		for f in v.phases:
			if f is String and f != "":
				fases.append(f)
	if fases.is_empty():
		fases = ["dawn", "morning", "noon", "afternoon", "sunset", "night"]
	var c := {"seconds": 720.0, "phases": fases, "start_phase": "afternoon", "hold_seconds": 72.0, "steps": 16, "step_seconds": 3.0}
	if v is Dictionary:
		c.seconds = TrainingData._num(v, "seconds", 720.0, 10.0, 86400.0, "day_cycle.")
		c.hold_seconds = TrainingData._num(v, "hold_seconds", 72.0, 0.0, 86400.0, "day_cycle.")
		c.steps = int(TrainingData._num(v, "steps", 16.0, 1.0, 256.0, "day_cycle."))
		c.step_seconds = TrainingData._num(v, "step_seconds", 3.0, 0.1, 3600.0, "day_cycle.")
		c.start_phase = str(v.get("start_phase", "afternoon"))
	if not (c.start_phase in fases):
		c.start_phase = fases[0]
	return c
