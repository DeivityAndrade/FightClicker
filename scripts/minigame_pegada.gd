class_name PegadaLogica
extends RefCounted
## Polimento 2f: lógica pura da Pegada (Jiu-jitsu). Sem tela, sem GameState.
## Uma barra vertical (0 = pé, 1 = topo): a sua FAIXA sobe com o botão apertado e cai solto; o ENCAIXE anda sozinho e foge da faixa.
## Encaixe dentro da faixa por grip_s seguidos enche a posição; fora, esvazia. Cheia sobe (guarda, passagem, montada, finalização);
## vazia = ele raspa (volta uma posição, sem perder ponto). Melhor de 3 rodadas.
## Referência exata das contas: classe Pegada de tools/sim/polimento2f_sim.py; números em data/minigames.json (bloco pegada).
## Os movimentos do encaixe são sorteados na criação com o rng recebido (ou vêm prontos em `seq`, para os testes).
## A UI NÃO chama `passo`: quem faz o tempo passar é o tick do GameState. A UI chama segurar(true/false) no aperto/soltura do botão.

const PASSO := 0.02
const EPS := 1.0e-9

var nivel := 0
var fase := "contagem"  # "contagem" | "jogando" | "intervalo" | "fim"
var rodada := 1  # 1..rounds
var relogio := 0.0  # tempo da rodada atual
var t := 0.0  # tempo de jogo (contagem e intervalos não contam)
var contagem := 0.0
var intervalo := 0.0
var segurando := false
var m := 0.0  # o encaixe (0..1)
var m_estado := "aula"  # "aula" | "indo" | "parado"
var m_ate := 0.0  # fim da aula / da espera parada (em t)
var mov: Dictionary = {}  # {alvo, dart, ud}
var indice := 0  # movimentos já começados
var y := 0.0  # pé da faixa
var v := 0.0  # velocidade da faixa
var h := 0.0  # altura da faixa
var pos := 0  # 0 guarda, 1 passagem, 2 montada
var barra := 0.0
var firme := 0.0  # segundos seguidos com o encaixe dentro da faixa
var momento := "luta"  # "luta" | "passou" | "raspou"
var ate := 0.0  # fim da pausa (em t)
var vitorias := 0
var derrotas := 0
var melhor_rod: Array = []
var resultado_rod: Array = []  # "" | "sua" | "dele"
var subidas := 0
var raspadas := 0
var finalizacoes := 0
var escapadas := 0
var dentro_s := 0.0
var saiu := false

var _c: Dictionary  # bloco pegada do JSON
var _l: Dictionary  # linha do nível
var _seq: Array = []
var _slow := 1.0
var _primeira_vez := false
var _eventos: Array = []
var _acc := 0.0
var _rodada_fechada := 0  # última rodada que acabou (1-based, 0 = nenhuma)
var _ultimo_dono := ""


func _init(pegada: Dictionary, nivel_jogo: int, rng: RandomNumberGenerator, primeira_vez: bool = false, seq: Array = []) -> void:
	_c = pegada
	nivel = clampi(nivel_jogo, 0, _c.levels.size() - 1)
	_l = _c.levels[nivel]
	_primeira_vez = primeira_vez
	_slow = float(_c.first_time.slow_mult) if primeira_vez else 1.0
	h = float(_l.band_h)
	contagem = float(_c.countdown_s)
	for i in int(_c.rounds):
		melhor_rod.append(0)
		resultado_rod.append("")
	_seq = seq if not seq.is_empty() else movimentos_de(_c, rng)
	m = float(_c.aula.center)
	m_estado = "aula"
	m_ate = float(_c.aula.hold_s)
	_centrar_faixa()
	barra = float(_c.start_fill)


## `moves_drawn` movimentos [{ut, ud, ux}]. TRÊS randf() por movimento, sempre nesta ordem: u_t (para onde foge),
## u_d (fração da espera), u_x (escapada?). O alvo sai na hora do movimento (centro_de com o centro da faixa de então).
static func movimentos_de(pegada: Dictionary, rng: RandomNumberGenerator) -> Array:
	var seq: Array = []
	for i in int(pegada.moves_drawn):
		var ut := rng.randf() if rng != null else 0.5
		var ud := rng.randf() if rng != null else 0.5
		var ux := rng.randf() if rng != null else 0.5
		seq.append({"ut": ut, "ud": ud, "ux": ux})
	return seq


## Alvo em [m_min, m_max] a pelo menos min_shift do anterior (anterior < 0 = sem anterior). Mesma conta do Na Medida.
static func centro_de(pegada: Dictionary, u: float, anterior: float) -> float:
	var lo := float(pegada.m_min)
	var hi := float(pegada.m_max)
	if anterior < 0.0:
		return lo + u * (hi - lo)
	var s := float(pegada.min_shift)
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
func _centro_faixa() -> float:
	return y + h / 2.0


func _dentro() -> bool:
	return absf(m - _centro_faixa()) <= h / 2.0 + EPS


func _vel_m(dart: bool) -> float:
	var ps: Array = _c.pos_speed
	var vv := float(_l.speed) * float(ps[mini(pos, ps.size() - 1)]) / _slow
	return vv * (float(_c.dart_mult) if dart else 1.0)


func _centrar_faixa() -> void:
	y = clampf(m - h / 2.0, 0.0, 1.0 - h)
	v = 0.0


func _ev(e: String) -> void:
	_eventos.append(e)


# ---------------- entradas ----------------
## Botão apertado (true) ou solto (false). Só vale com a partida rodando; a tela pode chamar sempre.
func segurar(sim: bool) -> void:
	if fase != "jogando":
		return
	segurando = sim


## SAIR: encerra já com o que foi feito (vale na contagem também).
func sair() -> void:
	if fase != "fim":
		saiu = true
		fase = "fim"
		_ev("fim")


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
		_ev("tempo")
		_fim_rodada("dele")
		return
	if momento != "luta":
		if t >= ate - EPS:
			momento = "luta"
		return  # tudo parado na pausa (animação da passagem / da raspada)
	_mover_encaixe()
	_mover_faixa()
	if _dentro():
		dentro_s += PASSO
		firme += PASSO
		if firme >= float(_c.grip_s) - EPS:
			barra += PASSO / float(_c.fill_s)
	else:
		firme = 0.0
		barra -= PASSO / float(_c.drain_s)
	if barra >= 1.0 - EPS:
		pos += 1
		subidas += 1
		if pos >= int(_c.positions):
			finalizacoes += 1
			_ev("finalizou")
			_fim_rodada("sua")
			return
		melhor_rod[rodada - 1] = maxi(int(melhor_rod[rodada - 1]), pos)
		barra = float(_c.start_fill)
		firme = 0.0
		momento = "passou"
		ate = t + float(_c.pass_s)
		v = 0.0
		_mexer_ja(ate)
		_ev("subiu")
	elif barra <= EPS:
		raspadas += 1
		pos = maxi(0, pos - 1)
		barra = float(_c.start_fill)
		firme = 0.0
		momento = "raspou"
		ate = t + float(_c.sweep_s)
		v = 0.0
		_mexer_ja(ate)
		_ev("raspou")


func _proximo_mov() -> void:
	var g: Dictionary = _seq[indice % _seq.size()]
	var dart := float(g.ux) < float(_l.dart_chance)
	mov = {"alvo": centro_de(_c, float(g.ut), _centro_faixa()), "dart": dart, "ud": float(g.ud)}
	indice += 1
	m_estado = "indo"
	if dart:
		escapadas += 1
		_ev("escapada")


func _mover_encaixe() -> void:
	if m_estado == "aula" or m_estado == "parado":
		if t >= m_ate - EPS:
			_proximo_mov()
		else:
			return
	var a := float(mov.alvo)
	var d := _vel_m(bool(mov.dart)) * PASSO
	if absf(a - m) <= d + EPS:
		m = a
		m_estado = "parado"
		var dw := float(_l.dwell_min) + float(mov.ud) * (float(_l.dwell_max) - float(_l.dwell_min))
		m_ate = t + dw * _slow
	else:
		m += d if a > m else -d


func _mover_faixa() -> void:
	if segurando:
		v = minf(v + float(_c.up_acc) * PASSO, float(_c.v_max))
	else:
		v = maxf(v - float(_c.down_acc) * PASSO, -float(_c.v_max))
	y += v * PASSO
	if y < 0.0:
		y = 0.0
		v = 0.0
	elif y > 1.0 - h:
		y = 1.0 - h
		v = 0.0


## Depois de toda mudança de posição (subiu, raspou, rodada nova) o encaixe sai assim que a pausa acaba.
## Um movimento já em curso continua. Também encerra a aula.
func _mexer_ja(quando: float) -> void:
	if m_estado == "indo":
		return
	m_estado = "parado"
	m_ate = quando


func _fim_rodada(dono: String) -> void:
	var r := rodada - 1
	resultado_rod[r] = dono
	_rodada_fechada = rodada
	_ultimo_dono = dono
	if dono == "sua":
		vitorias += 1
		melhor_rod[r] = int(_c.positions)
	else:
		derrotas += 1
	_ev("rodada_" + ("sua" if dono == "sua" else "dele"))
	var need := int(_c.wins_needed)
	if vitorias >= need or derrotas >= need or rodada >= int(_c.rounds):
		fase = "fim"
		_ev("fim")
		return
	rodada += 1
	relogio = 0.0
	fase = "intervalo"
	intervalo = float(_c.break_s)
	pos = 0
	barra = float(_c.start_fill)
	firme = 0.0
	momento = "luta"
	segurando = false
	y = 0.0
	v = 0.0
	_mexer_ja(t)


# ---------------- leitura ----------------
func venceu() -> bool:
	return vitorias >= int(_c.wins_needed)


func pontos() -> int:
	var s := 0
	for x in melhor_rod:
		s += int(x)
	return s


## 0,25 + 0,75 x min(1, pontos / meta).
func nota() -> float:
	var pis := float(_c.reward.floor)
	return pis + (1.0 - pis) * minf(1.0, float(pontos()) / float(_c.goal))


## Tudo que a tela precisa. `restante` = da rodada atual; `aula` = o encaixe ainda parado esperando (1ª posição da partida);
## `rodada_fechada` (1-based, 0 = nenhuma) e `ultimo_dono` ("sua" | "dele" | "") = a última rodada que acabou (para o letreiro e as poses).
func estado() -> Dictionary:
	return {"fase": fase, "rodada": rodada, "rodadas": int(_c.rounds), "relogio": relogio,
		"restante": maxf(float(_c.round_s) - relogio, 0.0), "intervalo": maxf(intervalo, 0.0), "contagem": maxf(contagem, 0.0),
		"segurando": segurando, "encaixe": m, "encaixe_estado": m_estado, "faixa": {"y": y, "h": h, "v": v},
		"dentro": _dentro(), "encaixou": firme >= float(_c.grip_s) - EPS, "barra": barra, "posicao": pos, "posicoes": int(_c.positions),
		"momento": momento, "vitorias": vitorias, "derrotas": derrotas, "resultado_rod": resultado_rod.duplicate(),
		"pontos": pontos(), "meta": int(_c.wins_needed), "subidas": subidas, "raspadas": raspadas, "finalizacoes": finalizacoes,
		"escapadas": escapadas, "nivel": nivel, "primeira_vez": _primeira_vez, "aula": m_estado == "aula",
		"rodada_fechada": _rodada_fechada, "ultimo_dono": _ultimo_dono}


## Eventos desde a última chamada (e esvazia): "subiu", "finalizou", "raspou", "escapada", "tempo", "rodada_sua", "rodada_dele", "fim".
func pegar_eventos() -> Array:
	var e := _eventos
	_eventos = []
	return e


func resultado() -> Dictionary:
	return {"pontos": pontos(), "meta": int(_c.wins_needed), "vitorias": vitorias, "derrotas": derrotas, "resultado_rod": resultado_rod.duplicate(),
		"subidas": subidas, "raspadas": raspadas, "finalizacoes": finalizacoes, "escapadas": escapadas, "dentro_s": dentro_s,
		"nota": nota(), "venceu": venceu(), "saiu": saiu, "nivel": nivel}
