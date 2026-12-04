class_name EliteData
extends CentroData
## Fase 8b2: conteúdo do Complexo Pico Azul (data/elite.json): o gerador que só existe lá (Comissão técnica), a 6ª melhoria dos
## aparelhos, os 5 reforços da Comissão e o respeito do James. O local (locations.json) e a região da árvore (FightData) entram
## por fora. Reaproveita a leitura do CentroData (geradores e melhorias). Arquivo ausente = jogo da 8b1.

const CAMINHO_ELITE := "res://data/elite.json"
const SEGUNDOS_BALAO := 3.5  # padrão (o json pode trazer `balloon_seconds`)

var reforcos: Array[Dictionary] = []  # `crew_upgrades` (mesma forma dos reforços do P1d)
var respeito: Dictionary = {}  # {} = sem o respeito do James


static func carregar_elite(caminho: String = CAMINHO_ELITE) -> EliteData:
	var d := EliteData.new()
	if FileAccess.file_exists(caminho):
		var dados: Dictionary = TrainingData._ler_json(caminho)
		d._ler(dados)
		if d.ativo:
			var t := TrainingData.new()
			t._ler_reforcos(dados.get("crew_upgrades", []))
			d.reforcos = t.reforcos
			d.respeito = d._ler_respeito(dados.get("rival_respect", null))
	return d


func validar_elite(dados: TrainingData, academia: GymData) -> void:
	validar(dados, academia)
	if not ativo:
		reforcos = []
		respeito = {}
		return
	for r in reforcos.duplicate():
		if gerador(str(r.generator)).is_empty():
			push_warning("EliteData: reforço '%s' de gerador desconhecido: ignorado." % r.id)
			reforcos.erase(r)


func _ler_respeito(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var linhas: Array = []
	var bruto = v.get("lines", [])
	if bruto is Array:
		for x in bruto:
			if x is String and x != "":
				linhas.append(x)
	var milestone := str(v.get("milestone", ""))
	if linhas.is_empty() or milestone == "":
		push_warning("EliteData: rival_respect sem falas ou sem marco: desligado.")
		return {}
	var cartaz = v.get("poster", {})
	if not (cartaz is Dictionary):
		cartaz = {}
	return {
		"opponent": str(v.get("opponent", "")), "milestone": milestone, "lines": linhas,
		"max_seconds": TrainingData._num(v, "max_seconds", 20.0, 1.0, 600.0, "rival_respect."),
		"balloon_seconds": TrainingData._num(v, "balloon_seconds", SEGUNDOS_BALAO, 0.5, 60.0, "rival_respect."),
		"poster": {"spot": str(cartaz.get("spot", "")), "text_key": str(cartaz.get("text_key", "")), "hover_key": str(cartaz.get("hover_key", ""))},
	}
