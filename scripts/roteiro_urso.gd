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
# 10e2: o dono do torneio. `draw` (fase 1, o caçador: SAQUE com aviso, duelo cortado) e `soul` (fase 2, o demônio: AGARRÃO e a alma).
var draw := false
var soul := false
var saque_em := -1.0  # hora T do próximo saque/agarrão agendado (o aviso começa em T - stand_s); -1 = o próximo ataque não é um
var quebra := -1.0  # hora do golpe seu que cortou o duelo do aviso atual (-1 = nenhum)
var quebras: Array[float] = []  # início de cada janela do duelo cortado
var avisos: Array = []  # [S, T, "paw"|"broken"|"lost"]
var saque_hits := 0
var saque_dano := 0.0
var dano_dele := 0.0  # todo o dano que ele te deu (para o motivo da derrota)
var almas: Array = []  # [{t, d, heal, back}] agarrões que acertaram (back = hora da volta, -1 = ficou com ele)
var agarroes := 0
var liv0 := false  # o golpe seu deste evento caiu com ele livre desde o começo do aviso
var inicios: Array[float] = []  # começo de cada aviso agendado


func _init(bear: Dictionary, combate: Dictionary, chao_marca: Array = [], causa_perda: String = "") -> void:
	causa = causa_perda
	B = bear
	c = combate
	order = (bear.order as Array).duplicate()
	chao_em = chao_marca
	zonas = _faixas(bear.get("quiet", {}), combate)
	jam = str(bear.get("heavy", "")) == "jam"
	eco = str(bear.get("heavy", "")) == "echo"
	draw = str(bear.get("heavy", "")) == "draw"
	soul = str(bear.get("heavy", "")) == "soul"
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
	if draw or soul:
		return _ataque_duelo(t, prox, base, livre, desde_)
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


func _soul_cheio() -> bool:
	return soul and almas.size() >= int(B.get("soul_max", 99))


## 10e2: o ataque do dono. `paw` = SAQUE (draw) ou AGARRÃO (soul), com aviso de `stand_s` antes; `scratch` = jab / direto. No 1º ataque só começa o aviso
## (como a subida do urso). Duelo cortado (`broken`): o saque não sai, nenhum sorteio (devolve true: o laço dá `continue`). Preso, no chão ou coberto no
## aviso: sai um golpe comum (`lost`). Soul com `soul_max` almas: só diretos.
func _ataque_duelo(t: float, prox: Array, base: float, livre: bool, desde_: float) -> bool:
	var stand: float = B.stand_s
	var n := order.size()
	if primeiro:
		primeiro = false
		prox[1] = _fora_do_letreiro(t) + stand  # o aviso começa no horário do 1º ataque; o saque/agarrão vem stand_s depois
		saque_em = prox[1]
		inicios.append(prox[1] - stand)
		return true
	var f: float = (prox[1] - t) / base  # fator de lentidão que o laço já aplicou (Canela)
	var tipo := "scratch" if extra else str(order[k % n])
	if tipo == "paw" and _soul_cheio():
		tipo = "scratch"
	var atual := "scratch"
	if tipo == "paw":
		if draw and quebra >= 0.0:
			atual = "broken"
		elif livre and desde_ <= t - stand + 1.0e-9:
			atual = "paw"
		else:
			atual = "lost"
		avisos.append([t - stand, t, atual])
	if not extra:
		k += 1
	extra = false
	var t0 := t
	var g: float
	if atual == "broken":
		t0 = quebra
		g = float(B.break_recover_s)
		quebra = -1.0
	elif atual == "paw":
		g = float(B.recover_s)
	else:
		g = float(B.scratch_gap_s)
	saque_em = -1.0
	if str(order[k % n]) == "paw" and not _soul_cheio():
		prox[1] = t + (float(B.on4_s) + stand) * f
		var s0: float = prox[1] - stand
		var s1 := _fora_do_letreiro(s0)
		if s1 > s0 + 1.0e-9:
			if str(B.get("quiet", {}).get("fill", "scratch")) == "scratch":
				extra = true  # o aviso cairia no letreiro do round: mais um golpe comum antes
				extras += 1
				prox[1] = maxf(t + 0.05, t0 + g * f)
			else:
				prox[1] = s1 + stand
		if not extra:
			saque_em = prox[1]
			inicios.append(prox[1] - stand)
	else:
		prox[1] = maxf(t + 0.05, t0 + g * f)
	cur = atual
	log.append([t, atual])
	if atual == "paw":
		paws.append(t)
		if soul:
			agarroes += 1
	return atual == "broken"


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
	if jam or eco or draw or soul:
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
	if draw or soul:
		liv0 = livre and saque_em >= 0.0 and desde_ <= saque_em - float(B.stand_s) + 1.0e-9
		var abre := -1.0
		if draw and not quebras.is_empty():
			abre = quebras[-1]
		elif soul and not almas.is_empty():
			abre = float(almas[-1].t)
		if abre >= 0.0 and abre + 1.0e-9 < t and t <= abre + float(B.open_s) + 1.0e-9:
			postura = "open"
			m = float(B.open_mult)
		else:
			postura = "guard" if livre else "held"
		var ch := "0@%.9f" % t
		if not plog.has(ch):
			plog[ch] = []
		plog[ch].append(postura)
		return [float(n[0]) * m, n[1], n[2]]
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
func acerto(quem: int, t: float, d: float, e_crit: bool = false, contra: bool = false, tatica_id: String = "", vida: Array = [], vmax: Array = []) -> void:
	if quem == 1:
		hits += 1
		if draw or soul:
			dano_dele += d
			if cur == "paw":
				if draw:
					saque_hits += 1
					saque_dano += d
				else:
					var cura := maxf(0.0, minf(float(vmax[1]) - float(vida[1]), float(B.soul_heal) * float(vmax[1])))
					vida[1] += cura  # a barra dele SOBE
					almas.append({"t": t, "d": d, "heal": cura, "back": -1.0})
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
	if draw or soul:
		_acerto_seu_duelo(t, d, e_crit, contra, tatica_id, vida, vmax)


## 10e2: um golpe SEU entrou. Draw: golpe forte (crítico, contragolpe ou tática de `break_tactics`) no aviso, com ele livre desde o começo dele, corta o duelo.
## Dentro de uma janela aberta marca a janela como "com golpe"; no soul o 1º golpe da janela solta a alma (a sua vida volta, a dele desce).
func _acerto_seu_duelo(t: float, d: float, e_crit: bool, contra: bool, tatica_id: String, vida: Array, vmax: Array) -> void:
	if draw:
		var forte := e_crit or contra or (B.get("break_tactics", []) as Array).has(tatica_id)
		if forte and quebra < 0.0 and saque_em >= 0.0 and liv0 and saque_em - float(B.stand_s) - 1.0e-9 <= t and t <= saque_em + 1.0e-9:
			quebra = t  # duelo cortado: você sacou primeiro
			quebras.append(t)
	if postura == "open":
		if draw:
			jan_hit[quebras.size() - 1] = true
		else:
			var a: Dictionary = almas[-1]
			jan_hit[almas.size() - 1] = true
			if float(a.back) < 0.0:  # a alma volta
				vida[0] = minf(float(vmax[0]), float(vida[0]) + float(a.d))
				vida[1] = float(vida[1]) - float(a.heal)
				a["back"] = t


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
		"heavy_hits": heavy_hits, "echo_damage": echo_damage, "heavy_damage": heavy_damage, "windows_hit": _janelas_com_golpe(),
		"draw": draw, "soul": soul, "warnings": avisos.duplicate(true), "warning_starts": inicios.duplicate(), "breaks": quebras.duplicate(), "draw_hits": saque_hits,
		"draw_damage": saque_dano, "damage_taken": dano_dele, "souls": _almas_lista(), "grabs": agarroes}


## [[t, vida tirada, cura dele, hora da volta (-1 = ficou com ele)]] de cada alma.
func _almas_lista() -> Array:
	var r: Array = []
	for a in almas:
		r.append([a.t, a.d, a.heal, a.back])
	return r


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
				elif draw:  # 10e2: draw (o saque) | jab (o jab, ou o saque que virou golpe comum)
					mv = {"paw": "draw", "scratch": "jab", "lost": "jab"}.get(mv, mv)
				elif soul:  # 10e2: grab (o agarrão) | punch (o direto)
					mv = {"paw": "grab", "scratch": "punch", "lost": "punch"}.get(mv, mv)
				e["bear_move"] = mv
				if soul and mv == "grab" and str(e.get("type", "")) != "dodge":
					for a in almas:
						if absf(float(a.t) - float(e.t)) < 1.0e-9:
							e["soul_take"] = {"heal": a.heal, "damage": a.d}
		else:
			e["posture"] = ""
			if pos.has(chave) and not (pos[chave] as Array).is_empty():
				e["posture"] = str((pos[chave] as Array).pop_front())
			if soul and str(e.get("type", "")) != "dodge":
				for a in almas:
					if float(a.back) >= 0.0 and absf(float(a.back) - float(e.t)) < 1.0e-9:
						e["soul_back"] = {"player_gain": a.d, "opp_loss": a.heal}
			if draw and str(e.get("type", "")) != "dodge":
				for q in quebras:
					if absf(float(q) - float(e.t)) < 1.0e-9:
						e["draw_broken"] = true
