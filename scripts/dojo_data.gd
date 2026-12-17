class_name DojoData
extends EliteData
## Fase 10f1: conteúdo do Dojo no fim da realidade (data/dojo.json): o local (6º, entra em `academia.locais` por fora), o gerador
## O COMPASSO e seus 4 reforços, a volta da vitória, o rasgo do crítico, o sinal do último desafio, a chegada e a vista do menu.
## Reaproveita a leitura do CentroData/EliteData (geradores e reforços). Arquivo ausente = jogo da 10e2. Campo ruim sai com aviso
## e usa o valor padrão do design (docs/fases/fase10f1-design.md §10.1).

const CAMINHO_DOJO := "res://data/dojo.json"

var local_dados: Dictionary = {}  # `location_data` cru (o GameState resolve os textos e entra em academia.locais)
var volta: Dictionary = {}  # {cap_share, half_life_s, end_s, hint_s, title, line, hint, done, help, end_line}
var rasgo: Dictionary = {}  # {only_crit, frames, tear_s, spots [ids], sprite}
var sinal: Dictionary = {}  # {id, spot, sprite, hover}
var chegada: Dictionary = {}  # {milestone, trigger, first, first_lines, again_group, max_seconds, view_hold_s}
var final_cru: Dictionary = {}  # 11a: bloco `final_fight` cru (o GameState valida com os validadores do FightData: `_dojo.final_dado()`)
var vista_menu: Dictionary = {}  # {requires, sprite}
var nomes_curtos: Dictionary = {}  # id do gerador -> chave de texto do nome curto (o gerador do TrainingData não guarda `short_name`)


static func carregar_dojo(caminho: String = CAMINHO_DOJO) -> DojoData:
	var d := DojoData.new()
	if FileAccess.file_exists(caminho):
		var dados: Dictionary = TrainingData._ler_json(caminho)
		d._ler(dados)
		if d.ativo:
			var t := TrainingData.new()
			t._ler_reforcos(dados.get("crew_upgrades", []))
			d.reforcos = t.reforcos
			for item in dados.get("generators", []):
				if item is Dictionary and str(item.get("short_name", "")) != "":
					d.nomes_curtos[str(item.get("id", ""))] = str(item.short_name)
			d.local_dados = d._ler_local(dados.get("location_data", null))
			d.volta = d._ler_volta(dados.get("victory_lap", null))
			d.rasgo = d._ler_rasgo(dados.get("crit_tear", null))
			d.sinal = d._ler_sinal(dados.get("sign", null))
			d.chegada = d._ler_chegada(dados.get("arrival", null))
			var ff = dados.get("final_fight", null)
			if ff is Dictionary:
				d.final_cru = (ff as Dictionary).duplicate(true)
			var m = dados.get("menu_view", null)
			if m is Dictionary:
				d.vista_menu = {"requires": str(m.get("requires", "dojo_reached")), "sprite": str(m.get("sprite", "menu_dojo_view"))}
			if d.local_dados.is_empty():
				push_warning("DojoData: dojo.json sem `location_data` válido: dojo desligado.")
				d.ativo = false
	return d


## Confere contra o resto: o local precisa estar em `academia.locais` (quem chama o põe antes). Sem ele, o dojo fica desligado.
func validar_dojo(dados: TrainingData, academia: GymData) -> void:
	validar_elite(dados, academia)
	if not ativo:
		local_dados = {}
		volta = {}
		rasgo = {}
		sinal = {}
		chegada = {}
		final_cru = {}
		vista_menu = {}


func _ler_local(v: Variant) -> Dictionary:
	if not (v is Dictionary) or str(v.get("id", "")) == "":
		return {}
	var r: Dictionary = (v as Dictionary).duplicate(true)
	var mv = r.get("move", null)
	if not (mv is Dictionary):
		push_warning("DojoData: location_data sem `move`: o dojo não pode ser comprado.")
		return {}
	return r


func _ler_volta(v: Variant) -> Dictionary:
	var b: Dictionary = v if v is Dictionary else {}
	var r := {
		"cap_share": TrainingData._num(b, "cap_share", 0.75, 1.0e-6, 1.0, "victory_lap."),
		"half_life_s": TrainingData._num(b, "half_life_s", 300.0, 1.0e-3, 1.0e7, "victory_lap."),
		"end_s": TrainingData._num(b, "end_s", 2400.0, 1.0, 1.0e7, "victory_lap."),
		"hint_s": TrainingData._num(b, "hint_s", 600.0, 0.0, 1.0e7, "victory_lap."),
		"title": TrainingData._txt(b, "title", "dojo_lap_title"), "line": TrainingData._txt(b, "line", "dojo_lap_line"),
		"hint": TrainingData._txt(b, "hint", "dojo_lap_hint"), "done": TrainingData._txt(b, "done", "dojo_lap_done"),
		"help": TrainingData._txt(b, "help", "dojo_lap_help"), "end_line": TrainingData._txt(b, "end_line", "dojo_lap_end_line"),
	}
	if float(r.hint_s) >= float(r.end_s):
		push_warning("DojoData: victory_lap.hint_s deve ser menor que end_s: usando 600 / 2400.")
		r.hint_s = 600.0
		r.end_s = 2400.0
	return r


func _ler_rasgo(v: Variant) -> Dictionary:
	var b: Dictionary = v if v is Dictionary else {}
	var spots: Array = []
	var bruto = b.get("spots", [])
	if bruto is Array:
		for s in bruto:
			if s is String and s != "" and not (s in spots):
				spots.append(s)
	if spots.is_empty():
		for i in range(1, 7):
			spots.append("dojo_tear_spot_%d" % i)
	return {"only_crit": true, "frames": int(TrainingData._num(b, "frames", 4.0, 2.0, 64.0, "crit_tear.")),
		"tear_s": TrainingData._num(b, "tear_s", 0.8, 0.05, 1.0, "crit_tear."), "spots": spots,
		"sprite": TrainingData._txt(b, "sprite", "fx_dojo_tear")}


func _ler_sinal(v: Variant) -> Dictionary:
	var b: Dictionary = v if v is Dictionary else {}
	return {"id": TrainingData._txt(b, "id", "dojo_sign"), "spot": TrainingData._txt(b, "spot", "dojo_sign_spot"),
		"sprite": TrainingData._txt(b, "sprite", "dojo_sign"), "hover": TrainingData._txt(b, "hover", "dojo_sign_hover")}


func _ler_chegada(v: Variant) -> Dictionary:
	var b: Dictionary = v if v is Dictionary else {}
	var linhas: Array = []
	var bruto = b.get("first_lines", [])
	if bruto is Array:
		for x in bruto:
			if x is String and x != "":
				linhas.append(x)
	var primeira := TrainingData._txt(b, "first", "cl_primeiro_dojo")
	if linhas.is_empty():
		linhas = [primeira]
	return {"milestone": TrainingData._txt(b, "milestone", "dojo_arrival"), "trigger": TrainingData._txt(b, "trigger", "dojo_arrival"),
		"first": primeira, "first_lines": linhas, "again_group": TrainingData._txt(b, "again_group", "dojo_volta"),
		"max_seconds": TrainingData._num(b, "max_seconds", 15.0, 1.0, 600.0, "arrival."),
		"view_hold_s": TrainingData._num(b, "view_hold_s", 1.5, 0.0, 30.0, "arrival.")}
