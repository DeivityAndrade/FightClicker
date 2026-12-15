class_name RoteiroUrso
extends RefCounted
## 10d1: o roteiro de um adversário de ataques "em ordem" (o urso ARMANDO PARDO). 10d2: o ciborgue A PRENSA usa o mesmo formato com `heavy: "jam"`.
## Porta de `Urso` em tools/sim/fase10d1_sim.py. NÃO sorteia nada: só decide QUANDO ele ataca e QUANTO cada golpe vale.
## Quem usa é `scripts/luta.gd`, em 4 pontos de cada laço da luta: `ataque` (depois de agendar o próximo ataque normal dele),
## `numeros` (ao ler os números do golpe), `acerto` (golpe que entrou) e `resultado` (fim). Design: docs/fases/fase10d1-design.md §3.

var B: Dictionary  # passive.bear validado (ver FightData._validar_bear)
var c: Dictionary  # combate (round_length, time_limit, dodge_cap)
var order: Array
var k := 0
var primeiro := true  # o 1º ataque dele é só a SUBIDA (sem sorteio)
var cur := ""  # o ataque normal dele agora: paw | lost | scratch
var extra := false  # o próximo ataque é um arranhão a mais (a subida cairia no letreiro do round)
var paws: Array[float] = []  # horas das patadas que saíram
var log: Array = []  # [t, "paw"|"scratch"|"lost"] de cada ataque normal dele
var stands: Array = []  # [t_inicio, t_patada, perdida, causa] de cada subida que chegou ao fim
var pending: Array = []  # subida em andamento no último ataque: [t_inicio, t_patada] ([] = nenhuma)
var chao_em: Array = []  # Finalização: [ground_at_grip, t_cheia]; o 1º acerto seu com a pegada nessa marca leva a luta ao chão
var chao := false
var desde := 0.0  # Por cima: quando ele levantou pela última vez
var pulos := 0  # contragolpes dele que sumiram
var postura := ""  # do golpe seu deste evento: open | stand | on4 | held
var plog: Dictionary = {}  # "quem@t" -> [posturas] (só para marcar os eventos)
var paw_hits := 0  # patadas que ACERTARAM (desafio raro: vencer com 0)
var open_hits := 0  # golpes seus que caíram na janela aberta
var hits := 0
var paw_damage := 0.0
var scratch_damage := 0.0
var lost_vis := 0  # patadas perdidas com ele livre na hora
var empurros := 0
var extras := 0
var zonas: Array = []
var causa := ""  # por que a patada se perde neste jeito de lutar: ground (queda / chão) | clinch | cover (pano)
var jam := false  # 10d2: modo EMPERRA (ciborgue): `paw` não é golpe, é a prensa travando; `scratch` é o TIQUE
var jam_lost := 0  # emperra que não saiu (só com jam_free_only)
var eco := false  # 10e1: modo ECO (o vigia): `paw` = golpe forte (lanterna antes), a sombra repete o forte `echo_s` depois; `scratch` = jab
var pend := -1.0  # 10e1: hora do forte cujo eco ainda vem (-1 = nenhum)
var heavies: Array[float] = []  # 10e1: horas dos fortes que saíram
var lanterns: Array[float] = []  # 10e1: horas em que a lanterna acendeu (forte - lead_s)
var echo_hits := 0
var heavy_hits := 0
var echo_damage := 0.0
var heavy_damage := 0.0
var jan_hit: Dictionary = {}  # índices das janelas em que pelo menos 1 golpe seu entrou


func _init(bear: Dictionary, combate: Dictionary, chao_marca: Array = [], causa_perda: String = "") -> void:
	causa = causa_perda
	B = bear
	c = combate
	order = (bear.order as Array).duplicate()
	chao_em = chao_marca
	zonas = _faixas(bear.get("quiet", {}), combate)
	jam = str(bear.get("heavy", "")) == "jam"
	eco = str(bear.get("heavy", "")) == "echo"
	if jam or eco:
		primeiro = false  # sem subida: o 1º ataque dele é o 1º da ordem


## Faixas em que uma SUBIDA não pode começar (o texto do aviso não pode esbarrar no letreiro do round):
## antes de fight_sign_end_s + after_s, e (R - text_s, R + sign_s + after_s) para cada round R = k x round_length.
static func _faixas(q: Dictionary, combate: Dictionary) -> Array:
	var z: Array = []
	if q.is_empty():
		return z
	z.append([-1.0e9, float(q.fight_sign_end_s) + float(q.after_s)])
	var rl: float = combate.round_length
	var lim: float = combate.time_limit
	var kk := 1
	while float(kk) * rl < lim - 1.0e-9:
		var r := float(kk) * rl
		z.append([r - float(q.text_s), r + float(q.sign_s) + float(q.after_s)])
		kk += 1
	return z


func _fora_do_letreiro(s0: float) -> float:
	var s := s0
	for f in zonas:
		if float(f[0]) + 1.0e-9 < s and s < float(f[1]) - 1.0e-9:
			s = float(f[1])
	if s > s0 + 1.0e-9:
		empurros += 1
	return s


## Chamada logo depois de agendar o próximo ataque normal dele (`prox[1]` já tem t + intervalo de sempre). `livre` = ele está livre
## agora; `desde_` = livre desde quando. true = este ataque foi só a SUBIDA: o laço dá `continue` (nenhum sorteio).
func ataque(t: float, prox: Array, base: float, livre: bool, desde_: float) -> bool:
	if jam:
		return _ataque_jam(t, prox, base, livre)
	if eco:
		return _ataque_eco(t, prox, base)
	var stand: float = B.stand_s
	if primeiro:
		primeiro = false
		var s := _fora_do_letreiro(t)
		prox[1] = s + stand  # ele levanta agora (ou quando o letreiro deixa); a patada vem stand_s depois
		pending = [s, s + stand]
		return true
	var f: float = (prox[1] - t) / base  # fator de lentidão que o laço já aplicou (Canela)
	var tipo := "scratch" if extra else str(order[k % order.size()])
	var atual := ""
	if tipo == "paw":
		atual = "paw" if (livre and desde_ <= t - stand + 1.0e-9) else "lost"
	else:
		atual = "scratch"
	if not extra:
		k += 1
	extra = false
	var prox_tipo := str(order[k % order.size()])
	var g_sc: float = float(B.recover_s) if atual == "paw" else float(B.scratch_gap_s)
	pending = []
	if prox_tipo == "paw":
		prox[1] = t + (float(B.on4_s) + stand) * f
		var s0: float = prox[1] - stand
		var s1 := _fora_do_letreiro(s0)
		if s1 > s0 + 1.0e-9:
			if str(B.get("quiet", {}).get("fill", "scratch")) == "scratch":
				extra = true  # a subida cairia no letreiro: arranha mais uma vez e tenta de novo
				extras += 1
				prox[1] = t + g_sc * f
			else:
				prox[1] = s1 + stand  # espera de 4 até o letreiro deixar
				pending = [s1, s1 + stand]
		else:
			pending = [s0, prox[1]]
	else:
		prox[1] = t + g_sc * f
	cur = atual
	if atual == "lost" and livre:
		lost_vis += 1
	if atual == "paw":
		paws.append(t)
	if atual != "scratch":
		stands.append([t - stand, t, atual == "lost", causa if atual == "lost" else ""])
	log.append([t, atual])
	return false


func _na_faixa(t: float) -> bool:
	for f in zonas:
		if float(f[0]) + 1.0e-9 < t and t < float(f[1]) - 1.0e-9:
			return true
	return false


## 10d2: o ataque do ciborgue. `scratch` = TIQUE (golpe normal); `paw` = EMPERRA (não é golpe: nenhum sorteio, nenhum dano; a janela abre em t).
## true = foi o emperra: o laço dá `continue`. Se a vez do emperra cai no letreiro do round, sai um tique e a ordem não anda.
func _ataque_jam(t: float, prox: Array, base: float, livre: bool) -> bool:
	var f: float = (prox[1] - t) / base  # fator de lentidão que o laço já aplicou (Canela)
	var tipo := str(order[k % order.size()])
	var atual := "scratch"
	var anda := true
	if tipo == "paw":
		if _na_faixa(t):
			anda = false
			extras += 1
		elif livre or not bool(B.get("jam_free_only", false)):
			atual = "jam"
		else:
			jam_lost += 1
	if anda:
		k += 1
	var g: float
	if atual == "jam":
		g = float(B.recover_s)
	elif str(order[k % order.size()]) == "paw":
		g = float(B.on4_s)
	else:
		g = float(B.scratch_gap_s)
	prox[1] = t + g * f
	cur = atual
	log.append([t, atual])
	if atual == "jam":
		paws.append(t)  # a janela abre AGORA
		return true
	return false


## 10e1: o ataque do vigia. SEMPRE devolve false (todo ataque é golpe, com os 4 sorteios). Com um forte pendente, este ataque é o ECO da sombra
## (a janela abre agora). Senão: `paw` = forte (a lanterna acendeu `lead_s` antes; o eco vem `echo_s` depois, tempo FIXO, sem o fator da Canela) e
## `scratch` = jab. Se a lanterna cairia no letreiro do round, ou o eco não caberia no tempo, sai um jab e a ordem não anda.
func _ataque_eco(t: float, prox: Array, base: float) -> bool:
	var f: float = (prox[1] - t) / base  # fator de lentidão que o laço já aplicou (Canela)
	var cur_novo := ""
	if pend >= 0.0:
		cur_novo = "echo"
		pend = -1.0
		paws.append(t)  # a janela (t, t + open_s] abre no eco
		prox[1] = t + float(B.recover_s) * f
	else:
		var tipo := str(order[k % order.size()])
		cur_novo = "scratch"
		var anda := true
		if tipo == "paw":
			if _na_faixa(t - float(B.lead_s)) or t + float(B.echo_s) > float(c.time_limit) + 1.0e-9:
				anda = false
				extras += 1
			else:
				cur_novo = "paw"
		if anda:
			k += 1
		if cur_novo == "paw":
			pend = t
			heavies.append(t)
			lanterns.append(t - float(B.lead_s))
			prox[1] = t + float(B.echo_s)  # FIXO: a sombra repete sempre echo_s depois
		else:
			var g: float = float(B.on4_s) if str(order[k % order.size()]) == "paw" else float(B.scratch_gap_s)
			prox[1] = t + g * f
	cur = cur_novo
	log.append([t, cur])
	return false


## Ele está EM PÉ (aviso) em t: o próximo ataque normal dele é a patada, falta <= stand_s para ela e ele está livre desde o começo do aviso.
func em_pe(t: float, prox: Array, desde_: float) -> bool:
	if jam or eco:
		return false  # o emperra não avisa: a janela começa no gesto (o vigia avisa pela lanterna, só na tela)
	var stand: float = B.stand_s
	if extra or str(order[k % order.size()]) != "paw":
		return false
	var tp: float
	if primeiro:
		var n0 := empurros
		tp = _fora_do_letreiro(float(prox[1])) + stand
		empurros = n0
	else:
		tp = prox[1]
	return t >= tp - stand - 1.0e-9 and desde_ <= tp - stand + 1.0e-9


## Números [dano, crit, esq] do golpe deste evento. `n` = os de sempre; `tac` = [tática do jogador, dele].
func numeros(quem: int, t: float, n: Array, tac: Array, prox: Array, livre: bool, desde_: float) -> Array:
	if quem == 1:
		postura = ""
		if eco:
			if cur == "echo":
				var teto_e: float = float(B.get("echo_dodge_cap", c.dodge_cap))
				var esq_e := minf(teto_e, float(n[2]) + float(B.echo_dodge_add) * float(tac[0].dodge_mult))
				return [float(n[0]) * float(B.echo_mult), 1.0 if bool(B.get("echo_crit", false)) else float(n[1]), esq_e]
			if cur == "paw":
				return [float(n[0]) * float(B.paw_mult), n[1], n[2]]
			return [float(n[0]) * float(B.scratch_mult), n[1], n[2]]
		if cur == "paw":
			var teto: float = c.dodge_cap
			var esq := minf(teto, float(n[2]) + float(B.paw_dodge_add) * float(tac[0].dodge_mult))
			return [float(n[0]) * float(B.paw_mult), 1.0 if bool(B.paw_crit) else float(n[1]), esq]
		return [float(n[0]) * float(B.scratch_mult), n[1], n[2]]
	var m := 1.0
	if not paws.is_empty() and t > paws[-1] + 1.0e-9 and t <= paws[-1] + float(B.open_s) + 1.0e-9:
		postura = "open"
		m = float(B.open_mult)
	elif eco:
		postura = "guard" if livre else "held"
	elif livre and not em_pe(t, prox, desde_):
		postura = "on4"
	else:
		postura = "stand" if livre else "held"
	var chave := "0@%.9f" % t
	if not plog.has(chave):
		plog[chave] = []
	plog[chave].append(postura)
	return [float(n[0]) * m, n[1], n[2]]


## Um golpe entrou (`d` = o dano final). Quem == 1: dele; quem == 0: seu (marca o chão da Finalização e os golpes na janela).
func acerto(quem: int, t: float, d: float) -> void:
	if quem == 1:
		hits += 1
		if eco:
			if cur == "echo":
				echo_hits += 1
				echo_damage += d
			elif cur == "paw":
				heavy_hits += 1
				heavy_damage += d
			else:
				scratch_damage += d
			return
		if cur == "paw":
			paw_hits += 1
			paw_damage += d
		else:
			scratch_damage += d
		return
	if postura == "open":
		open_hits += 1
		if jam or eco:
			jan_hit[paws.size() - 1] = true
	if not chao_em.is_empty() and not chao:
		var pegada := minf(1.0, t / float(chao_em[1])) if float(chao_em[1]) > 0.0 else 0.0
		if pegada >= float(chao_em[0]):
			chao = true


## Levantou do chão (Por cima): quando ele ficou livre de novo.
func levantou(t: float) -> void:
	desde = t


func resultado() -> Dictionary:
	var paw_t: Array = []
	for p in paws:
		paw_t.append(p)
	return {"moves": log.duplicate(true), "paws": paw_t, "stands": stands.duplicate(true), "pending_stand": pending.duplicate(),
		"paw_hits": paw_hits, "open_hits": open_hits, "paw_damage": paw_damage, "scratch_damage": scratch_damage,
		"lost": lost_vis, "extras": extras, "dropped_counters": pulos,
		"jam": jam, "jams": paw_t.duplicate(), "jam_lost": jam_lost, "jam_windows_hit": jan_hit.size(),
		"echo": eco, "lanterns": lanterns.duplicate(), "heavies": heavies.duplicate(), "echoes": paw_t.duplicate(), "echo_hits": echo_hits,
		"heavy_hits": heavy_hits, "echo_damage": echo_damage, "heavy_damage": heavy_damage, "windows_hit": _janelas_com_golpe()}


func _janelas_com_golpe() -> Array:
	var r: Array = jan_hit.keys()
	r.sort()
	return r


## Marca os eventos (só no modo registro): dele `bear_move` (paw|scratch|lost); seus `posture` (open|stand|on4|held).
func anotar(eventos: Array) -> void:
	var moves := {}
	for m in log:
		moves["%.9f" % float(m[0])] = str(m[1])
	var pos := {}
	for kk in plog:
		pos[kk] = (plog[kk] as Array).duplicate()
	for e in eventos:
		var who := int(e.get("who", -1))
		if who < 0:
			continue
		var chave := "%d@%.9f" % [who, float(e.t)]
		if who == 1:
			if not bool(e.get("counter", false)):
				var mv := str(moves.get(chave.substr(2), ""))
				if eco:  # 10e1: heavy (o forte) | echo (a sombra) | jab
					mv = {"paw": "heavy", "scratch": "jab"}.get(mv, mv)
				e["bear_move"] = mv
		else:
			e["posture"] = ""
			if pos.has(chave) and not (pos[chave] as Array).is_empty():
				e["posture"] = str((pos[chave] as Array).pop_front())
