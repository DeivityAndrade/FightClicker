class_name DemoLogica
extends RefCounted
## Polimento 2c: lógica pura da Demonstração na praça (no lugar da Panfletagem). Sem tela, sem GameState.
## Segurar carrega o ponteiro (0 a 1 em `fill` segundos); soltar na faixa [z0, z1] quebra a pilha. A pilha cresce a cada acerto.
## Referência exata das contas: classe Demo de tools/sim/polimento2c_sim.py; números em data/minigames.json (bloco demo).
## Os centros das faixas são sorteados na criação com o rng recebido (ou vêm prontos em `centros`, para os testes):
## mesma semente + mesmas entradas = mesmo resultado. A UI NÃO chama `passo`: quem faz o tempo passar é o tick do GameState.

const PASSO := 0.02

var nivel := 0
var fase := "contagem"  # "contagem" | "jogando" | "fim"
var momento := "pronto"  # "pronto" | "carregando" | "golpe"
var tempo := 0.0  # segundos de jogo decorridos (sem a contagem)
var p := 0.0  # ponteiro da barra, 0 a 1
var z0 := 0.0  # faixa verde: começo
var z1 := 0.0  # faixa verde: fim
var fill := 1.0  # segundos para o ponteiro ir de 0 a 1 nesta tentativa
var acertos := 0
var erros := 0
var cedo := 0
var tarde := 0
var tentativa := 0  # tentativas já julgadas (acerto ou erro)
var saiu := false
var segurando := false

var _c: Dictionary  # bloco demo do JSON
var _l: Dictionary  # linha do nível
var _centros: Array = []
var _primeira_vez := false
var _contagem := 0.0
var _golpe_ate := 0.0
var _eventos: Array = []
var _acc := 0.0


func _init(demo: Dictionary, nivel_jogo: int, rng: RandomNumberGenerator, primeira_vez: bool = false, centros: Array = []) -> void:
	_c = demo
	nivel = clampi(nivel_jogo, 0, _c.levels.size() - 1)
	_l = _c.levels[nivel]
	_primeira_vez = primeira_vez
	_contagem = float(_c.countdown_s)
	if not centros.is_empty():
		_centros = centros
	else:
		var lo := float(_c.center_min)
		var hi := float(_c.center_max)
		for i in int(_c.centers_drawn):
			_centros.append(rng.randf_range(lo, hi) if rng != null else (lo + hi) * 0.5)
	_preparar()


# Faixa e velocidade da tentativa que vai começar (design §2.2 e §2.4).
func _preparar() -> void:
	var piles: Array = _c.piles
	var pilha: Dictionary = piles[mini(acertos, piles.size() - 1)]
	var centro: float
	var largura: float
	var f: float
	if acertos == 0:  # 1ª tábua: sempre igual, em qualquer nível
		var fp: Dictionary = _c.first_plank
		centro = float(fp.center)
		largura = float(fp.width)
		f = float(fp.fill_s)
	else:
		centro = float(_centros[tentativa % _centros.size()])
		largura = float(pilha.width) * float(_l.width_mult)
		f = float(_l.fill_s)
	z0 = maxf(float(_c.zone_lo), centro - largura / 2.0)
	z1 = minf(float(_c.zone_hi), centro + largura / 2.0)
	if _primeira_vez:
		f *= float(_c.first_time.slow_mult)
	fill = f


# ---------------- entradas ----------------
## Botão apertado (clique ou espaço). Se está jogando e pronto, começa a carregar do zero.
## Apertado durante a pausa do golpe: começa a carregar sozinho quando a pausa acaba.
func apertar() -> void:
	if fase == "fim":
		return
	segurando = true
	if fase == "jogando" and momento == "pronto":
		momento = "carregando"
		p = 0.0


## Botão solto: se estava carregando, julga o golpe (CEDO | acerto | TARDE).
func soltar() -> void:
	segurando = false
	if fase == "jogando" and momento == "carregando":
		_resolver()


## SAIR: encerra já com o que foi feito (vale na contagem também).
func sair() -> void:
	if fase != "fim":
		saiu = true
		fase = "fim"
		_eventos.append("fim")


func _resolver() -> void:
	var r: String
	if p < z0 - 1.0e-9:
		r = "cedo"
	elif p <= z1 + 1.0e-9:
		r = "acerto"
	else:
		r = "tarde"
	tentativa += 1
	if r == "acerto":
		acertos += 1
		_golpe_ate = tempo + float(_c.hit_s)
	else:
		erros += 1
		if r == "cedo":
			cedo += 1
		else:
			tarde += 1
		_golpe_ate = tempo + float(_c.miss_s)
	momento = "golpe"
	_eventos.append(r)


func passo(delta: float) -> void:
	if fase == "fim" or delta <= 0.0 or not is_finite(delta):
		return
	_acc += delta
	while _acc >= PASSO - 1.0e-12 and fase != "fim":
		_acc -= PASSO
		_passo_fixo()


func _passo_fixo() -> void:
	if fase == "contagem":
		_contagem -= PASSO
		if _contagem <= 1.0e-9:
			fase = "jogando"
			if segurando:
				momento = "carregando"
				p = 0.0
		return
	tempo += PASSO
	if momento == "carregando":
		p = minf(1.0, p + PASSO / fill)
		if p >= 1.0 - 1.0e-9:
			_resolver()  # passou do ponto: TARDE automático
	elif momento == "golpe" and tempo >= _golpe_ate - 1.0e-9:
		momento = "pronto"
		_preparar()
		if segurando:
			momento = "carregando"
			p = 0.0
	if tempo >= float(_c.duration_s) - 1.0e-9:
		fase = "fim"
		_eventos.append("fim")


# ---------------- leitura ----------------
func _pilha_de(acertos_feitos: int) -> Dictionary:
	var piles: Array = _c.piles
	var l: Dictionary = piles[clampi(acertos_feitos, 0, piles.size() - 1)]
	return {"material": str(l.material), "count": int(l.count)}


## Tudo que a tela precisa: pilha = a que está para quebrar; proxima_pilha = a seguinte (para a faixa "AGORA, TELHA.");
## quebrada = a que o último acerto quebrou ({} sem acerto). Ponteiro p, faixa z0..z1 e `fill` valem para a tentativa atual.
func estado() -> Dictionary:
	return {"fase": fase, "contagem": maxf(_contagem, 0.0), "tempo": tempo, "restante": maxf(float(_c.duration_s) - tempo, 0.0),
		"estado": momento, "p": p, "z0": z0, "z1": z1, "fill": fill, "acertos": acertos, "erros": erros, "cedo": cedo, "tarde": tarde,
		"meta": int(_c.goal), "nivel": nivel, "pilha": _pilha_de(acertos), "proxima_pilha": _pilha_de(acertos + 1),
		"quebrada": _pilha_de(acertos - 1) if acertos > 0 else {}, "primeira_tabua": acertos == 0, "segurando": segurando,
		"primeira_vez": _primeira_vez}


## Eventos desde a última chamada (e esvazia): "acerto", "cedo", "tarde", "fim".
func pegar_eventos() -> Array:
	var e := _eventos
	_eventos = []
	return e


## 0,25 + 0,75 x min(1, acertos / meta).
func nota() -> float:
	var pis := float(_c.reward.floor)
	return pis + (1.0 - pis) * minf(1.0, float(acertos) / float(_c.goal))


## FAMA do prêmio: max(1, arredonda(max(min_fame, parte x FAMA da próxima luta) x nota)).
func fama(prize_fame_proximo: float) -> int:
	var r: Dictionary = _c.reward
	var maxima := maxf(float(r.min_fame), float(r.fame_share) * prize_fame_proximo)
	return maxi(1, int(floor(maxima * nota() + 0.5)))


## A maior pilha quebrada ({material, count}; {} sem acerto).
func pilha_max() -> Dictionary:
	return _pilha_de(acertos - 1) if acertos > 0 else {}


func resultado() -> Dictionary:
	return {"acertos": acertos, "erros": erros, "cedo": cedo, "tarde": tarde, "nota": nota(), "saiu": saiu, "nivel": nivel,
		"pilha_max": pilha_max()}
