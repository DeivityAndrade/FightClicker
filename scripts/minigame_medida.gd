class_name MedidaLogica
extends RefCounted
## Polimento 2e: lógica pura do Na Medida (Boxe). Sem tela, sem GameState.
## Um ponteiro vai e volta numa barra; clicar com ele no verde (a brecha na guarda do parceiro) é soco limpo.
## Referência exata das contas: classe Medida de tools/sim/polimento2e_sim.py; números em data/minigames.json (bloco medida).
## As brechas são sorteadas na criação com o rng recebido (ou vêm prontas em `seq`, para os testes).
## A UI NÃO chama `passo`: quem faz o tempo passar é o tick do GameState. Qualquer clique na área de jogo chama bater().

const PASSO := 0.02
const EPS := 1.0e-9

var nivel := 0
var fase := "contagem"  # "contagem" | "jogando" | "intervalo" | "fim"
var troca := 1  # 1..rounds
var relogio := 0.0  # tempo da troca atual
var t := 0.0  # tempo de jogo (contagem e intervalos não contam)
var contagem := 0.0
var intervalo := 0.0
var p := 0.0  # ponteiro 0..1
var dir := 1
var momento := "brecha"  # "brecha" | "pausa" | "finta" | "queda"
var ate := 0.0  # fim da pausa / piscada / queda (em t)
var indice := 0  # brechas que já saíram
var b: Dictionary = {}  # {c, w, finta, fintou, c2}
var vista_desde := 0.0
var ultima_finta := false
var fintas_marcadas := 0
var marcas := 0
var pontos := 0
var verdes := 0
var jabs := 0
var bloqueios := 0
var perdidos := 0  # pontos tirados pelo vermelho
var diretos := 0
var fintas := 0  # fintas que aconteceram
var caiu_finta := 0
var por_troca: Array = []
var fintas_troca: Array = []
var saiu := false
var ultimo_golpe: Dictionary = {}  # {zona, strike, pts, c} do último clique que valeu

var _c: Dictionary  # bloco medida do JSON
var _seq: Array = []
var _slow := 1.0
var _primeira_vez := false
var _eventos: Array = []
var _acc := 0.0


func _init(medida: Dictionary, nivel_jogo: int, rng: RandomNumberGenerator, primeira_vez: bool = false, seq: Array = []) -> void:
	_c = medida
	nivel = clampi(nivel_jogo, 0, _c.levels.size() - 1)
	_primeira_vez = primeira_vez
	_slow = float(_c.first_time.slow_mult) if primeira_vez else 1.0
	contagem = float(_c.countdown_s)
	for i in int(_c.rounds):
		por_troca.append(0)
		fintas_troca.append(0)
	_seq = seq if not seq.is_empty() else brechas_de(_c, rng)
	_nova_brecha()  # a 1ª já fica à vista, parada, na contagem


## `gaps_drawn` brechas [{c, w, fu, c2, fixa}]. A 1ª é o first_gap (sem sorteio). Das outras, QUATRO randf() sempre, nesta ordem:
## u_c (centro, longe do anterior), u_w (largura base), u_f (finta, comparada na hora), u_c2 (centro depois da finta).
static func brechas_de(medida: Dictionary, rng: RandomNumberGenerator) -> Array:
	var f: Dictionary = medida.first_gap
	var seq: Array = [{"c": float(f.center), "w": float(f.width), "fu": 1.0, "c2": float(f.center), "fixa": true}]
	var ant := float(f.center)
	for i in range(1, int(medida.gaps_drawn)):
		var uc := rng.randf() if rng != null else 0.5
		var uw := rng.randf() if rng != null else 0.5
		var uf := rng.randf() if rng != null else 0.5
		var uc2 := rng.randf() if rng != null else 0.5
		var c := centro_de(medida, uc, ant)
		var w := float(medida.width_min) + uw * (float(medida.width_max) - float(medida.width_min))
		seq.append({"c": c, "w": w, "fu": uf, "c2": centro_de(medida, uc2, c), "fixa": false})
		ant = c
	return seq


## Centro em [center_min, center_max] a pelo menos min_shift do anterior (anterior < 0 = sem anterior).
## u (0..1) percorre o trecho livre, da esquerda para a direita; sem trecho livre, usa a faixa toda.
static func centro_de(medida: Dictionary, u: float, anterior: float) -> float:
	var lo := float(medida.center_min)
	var hi := float(medida.center_max)
	if anterior < 0.0:
		return lo + u * (hi - lo)
	var s := float(medida.min_shift)
	var a1 := lo
	var b1 := minf(hi, anterior - s)
	var a2 := maxf(lo, anterior + s)
	var b2 := hi
	var l1 := maxf(0.0, b1 - a1)
	var l2 := maxf(0.0, b2 - a2)
	if l1 + l2 <= EPS:
		return lo + u * (hi - lo)
	var x := u * (l1 + l2)
	return a1 + x if x < l1 else a2 + (x - l1)


# ---------------- leitura de apoio ----------------
func _rc() -> Dictionary:
	var rcs: Array = _c.round_cfg
	return rcs[mini(troca, rcs.size()) - 1]


func _vel() -> float:
	return 1.0 / (float(_c.levels[nivel].sweep_s) * float(_rc().sweep_mult) * _slow)


func _zona() -> String:
	if momento == "finta":
		return "finta"
	if momento != "brecha":
		return ""
	var d := absf(p - float(b.c))
	var meia := float(b.w) / 2.0
	if d <= meia + EPS:
		return "verde"
	if d <= meia + float(_c.yellow_pad) + EPS:
		return "amarelo"
	return "vermelho"


func _nova_brecha() -> void:
	var g: Dictionary = _seq[indice % _seq.size()]
	var rc := _rc()
	var lv: Dictionary = _c.levels[nivel]
	var w := float(g.w) if indice == 0 else float(g.w) * float(lv.width_mult) * float(rc.width_mult)
	var meia := w / 2.0 + float(_c.yellow_pad)
	var c := clampf(float(g.c), meia, 1.0 - meia)
	var c2 := clampf(float(g.c2), meia, 1.0 - meia)
	var finta: bool = indice > 0 and bool(rc.feints) and not ultima_finta and float(g.fu) < float(lv.feint_chance) \
		and (not _primeira_vez or fintas_marcadas < int(_c.first_time.max_feints))
	if finta:
		fintas_marcadas += 1
	b = {"c": c, "w": w, "finta": finta, "fintou": false, "c2": c2}
	ultima_finta = finta
	indice += 1
	momento = "brecha"
	vista_desde = t
	_eventos.append("brecha")


func _pausa(s: float) -> void:
	momento = "pausa"
	ate = t + s


func _somar(n: int) -> void:
	pontos += n
	por_troca[troca - 1] = int(por_troca[troca - 1]) + n


## O ponteiro, vindo na direção do verde, ACABOU de cruzar a marca feint.at antes da borda neste passo.
func _vindo() -> bool:
	var c := float(b.c)
	var meia := float(b.w) / 2.0
	var d: float
	if dir > 0 and p < c - meia:
		d = (c - meia) - p
	elif dir < 0 and p > c + meia:
		d = p - (c + meia)
	else:
		return false
	var at := float(_c.feint.at)
	return at - _vel() * PASSO < d and d <= at + EPS


func _estrategia_golpe(zona: String) -> String:
	var s: Dictionary = _c.get("strikes", {})
	match zona:
		"verde":
			return str(s.get("green_low", "")) if float(b.c) < 0.5 else str(s.get("green_high", ""))
		"direto":
			return str(s.get("direto", ""))
	return str(s.get("jab", ""))


# ---------------- entradas ----------------
## Clique do jogador (qualquer lugar da área de jogo). Devolve o evento: "" (ignorado), "verde", "carregou", "direto",
## "jab", "bloqueio" ou "fintou".
func bater() -> String:
	if fase != "jogando" or momento == "pausa" or momento == "queda":
		return ""
	var z := _zona()
	if z == "vermelho" or z == "finta":
		bloqueios += 1
		marcas = 0
		var ev := "bloqueio"
		if z == "finta":
			caiu_finta += 1
			ev = "fintou"
		# D5: o vermelho tira block_penalty ponto(s), com piso em 0 no total
		var perda := mini(int(_c.get("block_penalty", 0)), pontos)
		pontos -= perda
		por_troca[troca - 1] = int(por_troca[troca - 1]) - perda
		perdidos += perda
		ultimo_golpe = {"zona": "vermelho", "strike": _estrategia_golpe("vermelho"), "pts": -perda, "c": float(b.c)}
		_eventos.append(ev)
		_pausa(float(_c.block_s))
		return ev
	if z == "amarelo":
		jabs += 1
		marcas = 0
		_somar(int(_c.jab_points))
		ultimo_golpe = {"zona": "amarelo", "strike": _estrategia_golpe("amarelo"), "pts": int(_c.jab_points), "c": float(b.c)}
		_eventos.append("jab")
		_pausa(float(_c.jab_s))
		return "jab"
	verdes += 1
	if marcas >= int(_c.direto_marks):
		diretos += 1
		marcas = 0
		var pts := int(_c.green_points) + int(_c.direto_bonus)
		_somar(pts)
		ultimo_golpe = {"zona": "direto", "strike": _estrategia_golpe("direto"), "pts": pts, "c": float(b.c)}
		_eventos.append("direto")
		momento = "queda"
		ate = t + float(_c.knockdown_s)
		return "direto"
	marcas += 1
	_somar(int(_c.green_points))
	ultimo_golpe = {"zona": "verde", "strike": _estrategia_golpe("verde"), "pts": int(_c.green_points), "c": float(b.c)}
	var ev2 := "carregou" if marcas >= int(_c.direto_marks) else "verde"
	_eventos.append(ev2)
	_pausa(float(_c.hit_s))
	return ev2


## SAIR: encerra já com o que foi feito (vale na contagem também).
func sair() -> void:
	if fase != "fim":
		saiu = true
		fase = "fim"
		momento = "pausa"
		_eventos.append("fim")


# ---------------- tempo ----------------
func passo(delta: float) -> void:
	if fase == "fim" or delta <= 0.0 or not is_finite(delta):
		return
	_acc += delta
	while _acc >= PASSO - 1.0e-12 and fase != "fim":
		_acc -= PASSO
		_passo_fixo()


func _passo_fixo() -> void:
	if fase == "fim":
		return
	if fase == "contagem":
		contagem -= PASSO
		if contagem <= EPS:
			fase = "jogando"
		return
	if fase == "intervalo":
		intervalo -= PASSO
		if intervalo <= EPS:
			fase = "jogando"
		return
	t += PASSO
	relogio += PASSO
	if relogio >= float(_c.round_s) - EPS:
		_eventos.append("fim_troca")
		if troca >= int(_c.rounds):
			fase = "fim"
			momento = "pausa"
			_eventos.append("fim")
			return
		troca += 1
		relogio = 0.0
		p = 0.0
		dir = 1
		fase = "intervalo"
		intervalo = float(_c.break_s)
		_nova_brecha()  # a da troca nova fica parada à vista no intervalo
		return
	p += float(dir) * _vel() * PASSO
	if p > 1.0:
		p = 2.0 - p
		dir = -1
	elif p < 0.0:
		p = -p
		dir = 1
	if (momento == "pausa" or momento == "queda") and t >= ate - EPS:
		_nova_brecha()
	elif momento == "finta" and t >= ate - EPS:
		b["c"] = b.c2
		momento = "brecha"
		vista_desde = t
		_eventos.append("reaparece")
	elif momento == "brecha" and bool(b.finta) and not bool(b.fintou) and t - vista_desde >= float(_c.feint.min_s) - EPS and _vindo():
		b["fintou"] = true
		momento = "finta"
		ate = t + float(_c.feint.blink_s)
		fintas += 1
		fintas_troca[troca - 1] = int(fintas_troca[troca - 1]) + 1
		_eventos.append("finta")


# ---------------- leitura ----------------
func venceu() -> bool:
	return pontos >= int(_c.goal)


## 0,25 + 0,75 x min(1, pontos / meta).
func nota() -> float:
	var pis := float(_c.reward.floor)
	return pis + (1.0 - pis) * minf(1.0, float(pontos) / float(_c.goal))


func acertos() -> int:
	return verdes + jabs


## Tudo que a tela precisa. `restante` = da troca atual; `piscando` = o verde da finta está piscando; `aula` = a 1ª brecha da partida à vista.
func estado() -> Dictionary:
	return {"fase": fase, "troca": troca, "trocas": int(_c.rounds), "relogio": relogio,
		"restante": maxf(float(_c.round_s) - relogio, 0.0), "intervalo": maxf(intervalo, 0.0), "contagem": maxf(contagem, 0.0),
		"ponteiro": p, "dir": dir, "momento": momento,
		"brecha": {"c": float(b.c), "w": float(b.w), "amarelo": float(b.w) / 2.0 + float(_c.yellow_pad)},
		"piscando": momento == "finta", "marcas": marcas, "marcas_max": int(_c.direto_marks), "carregado": marcas >= int(_c.direto_marks),
		"pontos": pontos, "meta": int(_c.goal), "por_troca": por_troca.duplicate(), "verdes": verdes, "jabs": jabs,
		"bloqueios": bloqueios, "perdidos": perdidos, "diretos": diretos, "fintas": fintas, "caiu_finta": caiu_finta,
		"nivel": nivel, "primeira_vez": _primeira_vez, "aula": indice == 1 and momento == "brecha", "ultimo_golpe": ultimo_golpe}


## Eventos desde a última chamada (e esvazia): "brecha", "verde", "carregou", "direto", "jab", "bloqueio", "fintou", "finta",
## "reaparece", "fim_troca", "fim".
func pegar_eventos() -> Array:
	var e := _eventos
	_eventos = []
	return e


func resultado() -> Dictionary:
	return {"pontos": pontos, "meta": int(_c.goal), "verdes": verdes, "jabs": jabs, "bloqueios": bloqueios, "perdidos": perdidos,
		"diretos": diretos, "fintas": fintas, "caiu_finta": caiu_finta, "por_troca": por_troca.duplicate(), "nota": nota(),
		"venceu": venceu(), "saiu": saiu, "nivel": nivel}
