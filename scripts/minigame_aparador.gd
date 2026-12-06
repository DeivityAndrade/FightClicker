class_name AparadorLogica
extends RefCounted
## Polimento 2d: lógica pura do Aparador (Muay Thai). Sem tela, sem GameState.
## O seu Osmar levanta um aparador por vez; clicar NELE antes de ele baixar é acerto. O lugar diz o golpe.
## Referência exata das contas: classe Aparador de tools/sim/polimento2d_sim.py; números em data/minigames.json (bloco pads).
## A sequência de aparadores é sorteada na criação com o rng recebido (ou vem pronta em `seq`, para os testes).
## A UI NÃO chama `passo`: quem faz o tempo passar é o tick do GameState. O teste de clique (onde caiu) é da tela:
## ela acha o aparador levantado sob o mouse e chama bater(id), ou bater("") se o clique caiu fora (ver polimento2d-api.md).

const PASSO := 0.02
const EPS := 1.0e-9

var nivel := 0
var fase := "contagem"  # "contagem" | "jogando" | "fim"
var momento := "espera"  # "espera" (nenhum aparador levantado) | "alvo"
var tempo := 0.0  # segundos de jogo decorridos (sem a contagem)
var contagem := 0.0
var alvo: Dictionary = {}  # {target, gold} do aparador levantado; {} na espera
var alvo_ate := 0.0
var vida := 0.0  # vida do aparador atual (antes do 1,25 da 1ª vez)
var prox_em := 0.0
var indice := 0  # quantos aparadores já subiram
var combo := 0
var melhor := 0
var marcas := 0
var pontos := 0
var acertos := 0
var foras := 0
var perdidos := 0
var ouros := 0
var rodados := 0
var por_alvo: Dictionary = {}
var saiu := false
var ultimo_golpe: Dictionary = {}  # do último clique que valeu: {target, strike, pts, gold, rodado, fora}

var _c: Dictionary  # bloco pads do JSON
var _seq: Array = []
var _slow := 1.0
var _primeira_vez := false
var _eventos: Array = []
var _acc := 0.0
var _golpes: Dictionary = {}  # id do alvo -> golpe (strike)


func _init(pads: Dictionary, nivel_jogo: int, rng: RandomNumberGenerator, primeira_vez: bool = false, seq: Array = []) -> void:
	_c = pads
	nivel = clampi(nivel_jogo, 0, _c.levels.size() - 1)
	_primeira_vez = primeira_vez
	_slow = float(_c.first_time.slow_mult) if primeira_vez else 1.0
	contagem = float(_c.countdown_s)
	for t in _c.targets:
		por_alvo[str(t.id)] = 0
		_golpes[str(t.id)] = str(t.strike)
	_seq = seq if not seq.is_empty() else sequencia_de(_c, rng)


## Sequência de `seq_drawn` alvos [{target, gold}]. O 1º é o first_pad (peito, sem sorteio e sem ouro). Do 2º em diante,
## DOIS randf() por alvo, nesta ordem: u1 = posição (pesos sem o anterior), u2 = ouro (índice >= gold_after e u2 < gold_chance).
static func sequencia_de(pads: Dictionary, rng: RandomNumberGenerator) -> Array:
	var alvos: Array = pads.targets
	var ant := str(pads.first_pad.target)
	var seq: Array = [{"target": ant, "gold": false}]
	for i in range(1, int(pads.seq_drawn)):
		var u1 := rng.randf() if rng != null else 0.5
		var u2 := rng.randf() if rng != null else 0.5
		var esc := posicao_de(alvos, u1, ant)
		seq.append({"target": esc, "gold": i >= int(pads.gold_after) and u2 < float(pads.gold_chance)})
		ant = esc
	return seq


## Alvo sorteado por u1 (0..1), pelos pesos dos alvos SEM o anterior, acumulados na ordem da lista.
static func posicao_de(alvos: Array, u1: float, anterior: String) -> String:
	var total := 0.0
	for t in alvos:
		if str(t.id) != anterior:
			total += float(t.weight)
	var x := u1 * total
	var acc := 0.0
	var ultimo := ""
	for t in alvos:
		if str(t.id) == anterior:
			continue
		ultimo = str(t.id)
		acc += float(t.weight)
		if x < acc:
			return ultimo
	return ultimo


## Linha das faixas da sequência: a de maior `combo` <= c (índice).
func tier_indice(c: int) -> int:
	var r := 0
	var tiers: Array = _c.tiers
	for i in tiers.size():
		if c >= int(tiers[i].combo):
			r = i
	return r


func tier(c: int) -> Dictionary:
	return _c.tiers[tier_indice(c)]


# ---------------- entradas ----------------
## Clique do jogador. `id` = aparador clicado, ou "" = o clique caiu fora de todos. Devolve o evento:
## "" (ignorado: sem aparador levantado ou fora de `jogando`), "fora", "acerto", "ouro" ou "rodado".
func bater(id: String) -> String:
	if fase != "jogando" or momento != "alvo":
		return ""
	var alvo_id := str(alvo.target)
	var ouro := bool(alvo.gold)
	if id != alvo_id:
		foras += 1
		combo = 0
		marcas = 0
		ultimo_golpe = {"target": alvo_id, "strike": str(_golpes.get(alvo_id, "")), "pts": 0, "gold": ouro, "rodado": false, "fora": true}
		_eventos.append("fora")
		_esperar(float(_c.miss_gap_s))  # o Osmar baixa o aparador: esse já era
		return "fora"
	combo += 1
	melhor = maxi(melhor, combo)
	var pts := (int(_c.gold_points) if ouro else int(_c.hit_points)) + int(tier(combo).bonus)
	var ev := "acerto"
	var rodado := false
	if id == "low":
		marcas += 1
		if marcas >= int(_c.spin_marks):
			pts += int(_c.spin_bonus)
			marcas = 0
			rodados += 1
			rodado = true
			ev = "rodado"
	if ouro:
		ouros += 1
		if ev == "acerto":
			ev = "ouro"
	acertos += 1
	por_alvo[id] = int(por_alvo.get(id, 0)) + 1
	pontos += pts
	ultimo_golpe = {"target": id, "strike": str(_golpes.get(id, "")), "pts": pts, "gold": ouro, "rodado": rodado, "fora": false}
	_eventos.append(ev)
	_esperar(float(tier(combo).gap_s))
	return ev


## SAIR: encerra já com o que foi feito (vale na contagem também).
func sair() -> void:
	if fase != "fim":
		saiu = true
		fase = "fim"
		momento = "espera"
		alvo = {}
		_eventos.append("fim")


func _esperar(gap: float) -> void:
	momento = "espera"
	alvo = {}
	prox_em = tempo + gap * _slow


func _subir() -> void:
	alvo = _seq[indice % _seq.size()]
	if indice == 0:
		vida = float(_c.first_pad.life_s)
	else:
		vida = float(_c.levels[nivel].life_s) * float(tier(combo).life_mult)
	alvo_ate = tempo + vida * _slow
	momento = "alvo"
	indice += 1
	_eventos.append("sobe")


# ---------------- tempo ----------------
func passo(delta: float) -> void:
	if fase == "fim" or delta <= 0.0 or not is_finite(delta):
		return
	_acc += delta
	while _acc >= PASSO - 1.0e-12 and fase != "fim":
		_acc -= PASSO
		_passo_fixo()


func _passo_fixo() -> void:
	if fase == "contagem":
		contagem -= PASSO
		if contagem <= EPS:
			fase = "jogando"
			_esperar(float(_c.start_gap_s) / _slow)  # a espera inicial não fica mais lenta
		return
	tempo += PASSO
	if tempo >= float(_c.duration_s) - EPS:
		fase = "fim"  # aparador levantado quando o tempo acaba não conta
		momento = "espera"
		alvo = {}
		_eventos.append("fim")
		return
	if momento == "alvo" and tempo >= alvo_ate - EPS:
		perdidos += 1
		combo = 0
		marcas = 0
		_eventos.append("passou")
		_esperar(float(_c.tiers[0].gap_s))
	if momento == "espera" and tempo >= prox_em - EPS:
		_subir()


# ---------------- leitura ----------------
func venceu() -> bool:
	return pontos >= int(_c.goal)


## 0,25 + 0,75 x min(1, pontos / meta).
func nota() -> float:
	var pis := float(_c.reward.floor)
	return pis + (1.0 - pis) * minf(1.0, float(pontos) / float(_c.goal))


## Tudo que a tela precisa. `alvo` = id do aparador levantado ("" na espera); `alvo_frac` 1 -> 0 (anel que encolhe);
## `aula` = o 1º aparador da partida está levantado (pulsa).
func estado() -> Dictionary:
	var frac := 0.0
	if momento == "alvo" and vida > 0.0:
		frac = clampf((alvo_ate - tempo) / (vida * _slow), 0.0, 1.0)
	return {"fase": fase, "contagem": maxf(contagem, 0.0), "tempo": tempo, "restante": maxf(float(_c.duration_s) - tempo, 0.0),
		"momento": momento, "alvo": str(alvo.target) if momento == "alvo" else "", "ouro": momento == "alvo" and bool(alvo.gold),
		"alvo_frac": frac, "combo": combo, "tier": tier_indice(combo), "marcas": marcas, "marcas_max": int(_c.spin_marks),
		"pontos": pontos, "meta": int(_c.goal), "acertos": acertos, "foras": foras, "perdidos": perdidos, "ouros": ouros,
		"rodados": rodados, "melhor": melhor, "nivel": nivel, "aula": indice == 1 and momento == "alvo",
		"primeira_vez": _primeira_vez, "ultimo_golpe": ultimo_golpe}


## Eventos desde a última chamada (e esvazia): "sobe", "acerto", "ouro", "rodado", "fora", "passou", "fim".
func pegar_eventos() -> Array:
	var e := _eventos
	_eventos = []
	return e


func resultado() -> Dictionary:
	return {"pontos": pontos, "meta": int(_c.goal), "acertos": acertos, "foras": foras, "perdidos": perdidos, "ouros": ouros,
		"rodados": rodados, "melhor": melhor, "nota": nota(), "venceu": venceu(), "saiu": saiu, "nivel": nivel,
		"por_alvo": por_alvo.duplicate()}
