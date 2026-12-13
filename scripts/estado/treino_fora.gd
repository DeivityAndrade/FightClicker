extends RefCounted
## Fase 7a2 (Treino fora de hora): convite do seu Osmar, estado "treino fora", prêmios do Choque e da Demonstração,
## AQUECIDO e a semente do Gato Preto. Design: docs/fases/fase7a2-design.md; números: data/minigames.json.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.
## Não usa nenhum sorteio do jogo (rng, _rng_evento, _rng_fala, _rng_sucessao): o convite só depende de relógio e regras;
## o minigame usa o `_rng_treino`, que não vai para o save.

const _TEMPO_MAX_PREMIO := 120.0  # trava de segurança: a tela de prêmio nunca prende a sala para sempre

var gs: EstadoJogo  # o GameState (autoload)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- estado do convite (save: career.training_invite)
func _padrao() -> Dictionary:
	var primeiro := float(gs.minigames.invite.first_after_s) if gs.minigames != null and not gs.minigames.vazio else 300.0
	return {"room_s": 0.0, "next_at": primeiro, "open": "", "open_since": 0.0, "last": "", "warm": false, "streak": 0, "offered": 0}


## Nova campanha (e carga sem o campo): tudo volta ao padrão, e o minigame em andamento some.
func zerar() -> void:
	gs.convite = _padrao()
	gs.treino_fora = ""
	gs._treino_jogo = null
	gs._treino_premio = {}
	gs._convite_vis = ""
	gs._convite_local = gs.local_id


## Valida o campo do save. Ausente = padrão; número ruim = padrão; `open`/`last` fora da lista = ""; `warm` só com arte e luta pela frente.
func validar(v: Variant) -> Dictionary:
	var r := _padrao()
	if not (v is Dictionary):
		return r
	var room := gs._numero_valido(v.get("room_s", 0.0))
	r["room_s"] = room
	var na = v.get("next_at", null)
	if (typeof(na) == TYPE_FLOAT or typeof(na) == TYPE_INT) and is_finite(float(na)) and float(na) >= 0.0:
		r["next_at"] = minf(float(na), gs.VALOR_MAXIMO)
	var op := _migrar_tipo(v.get("open", ""))  # P2c: "flyers" (Panfletagem) vira "demo"
	r["open"] = op if op != "" and _elegivel(op) else ""
	var desde = v.get("open_since", 0.0)
	r["open_since"] = clampf(gs._numero_valido(desde), 0.0, room) if r.open != "" else 0.0
	r["last"] = _migrar_tipo(v.get("last", ""))
	r["warm"] = typeof(v.get("warm", false)) == TYPE_BOOL and bool(v.get("warm", false)) and gs.arte_id != "" and not gs.escada_completa()
	# P2c: seguidos (ausente = 1 com `last`, senão 0; recortado em 0..max_repeat) e convites já oferecidos (semente do sorteio)
	var teto_seg := _draw_int("max_repeat", 2)
	var seg = v.get("streak", null)
	var seg_ok := (typeof(seg) == TYPE_INT or typeof(seg) == TYPE_FLOAT) and is_finite(float(seg))
	var s := int(clampf(float(seg), 0.0, float(teto_seg))) if seg_ok else 1
	r["streak"] = clampi(s, 1, teto_seg) if r.last != "" else 0
	var of = v.get("offered", null)
	r["offered"] = int(clampf(float(of), 0.0, 1.0e6)) if (typeof(of) == TYPE_INT or typeof(of) == TYPE_FLOAT) and is_finite(float(of)) else 0
	return r


## "flyers" (save da Panfletagem) vira "demo"; qualquer coisa fora da lista de convites vira "".
func _migrar_tipo(v: Variant) -> String:
	if not (v is String):
		return ""
	var k := "demo" if str(v) == "flyers" else str(v)
	return k if gs.minigames != null and not gs.minigames.vazio and gs.minigames.invite.kinds.has(k) else ""


func _draw_int(chave: String, padrao: int) -> int:
	if gs.minigames == null or gs.minigames.draw.is_empty():
		return padrao
	return int(gs.minigames.draw.get(chave, padrao))


# ---------------------------------------------------------------- partidas jogadas na vida (save: permanent.minigames_played)
## {id: n} só com algo dentro; chave fora da lista de minigames é descartada, valor ruim vira 0. Ausente = nada.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var v = p.get("minigames_played", null)
	if not (v is Dictionary) or gs.minigames == null or gs.minigames.vazio:
		return
	var d := {}
	for k in v:
		var id := str(k)
		if not gs.minigames.invite.kinds.has(id):
			continue
		var x = v[k]
		var n := int(clampf(float(x), 0.0, 1.0e9)) if (typeof(x) == TYPE_INT or typeof(x) == TYPE_FLOAT) and is_finite(float(x)) else 0
		d[id] = n
	if not d.is_empty():
		r["minigames_played"] = d


## Partidas já jogadas (fim ou SAIR) deste minigame, na vida do save.
func partidas_jogadas(kind: String) -> int:
	var d = gs.permanente.get("minigames_played", {})
	return int(d.get(kind, 0)) if d is Dictionary else 0


# ---------------------------------------------------------------- regras do convite
func _kind_cfg(kind: String) -> Dictionary:
	var k = gs.minigames.invite.kinds.get(kind, {})
	return k if k is Dictionary else {}


func _elegivel(kind: String) -> bool:
	if gs.minigames == null or gs.minigames.vazio:
		return false
	var bloco := _bloco_do(kind)
	if bloco.is_empty():
		return false
	var k := _kind_cfg(kind)
	if bool(k.get("requires_art", false)) and gs.arte_id == "":
		return false
	var art := str(k.get("art", ""))  # P2d: só quem tem esta arte ("" = qualquer)
	if art != "" and gs.arte_id != art and not (gs.segunda_arte != "" and gs.segunda_arte == art):  # 9a2: o minigame da 2ª arte também
		return false
	var m := str(k.get("requires_milestone", ""))
	return m == "" or gs.marco(m)


## O bloco de dados do minigame do convite ({} = não existe, então não é elegível). P2d: os minigames das artes entram aqui.
func _bloco_do(kind: String) -> Dictionary:
	match kind:
		"spar":
			return gs.minigames.spar
		"demo":
			return gs.minigames.demo
		"pads":
			return gs.minigames.pads
		"medida":
			return gs.minigames.medida
		"pegada":
			return gs.minigames.pegada
	return {}


## P2d: a vaga do convite (kinds[id].slot, ou o próprio id). "" = nenhum.
func slot_de(id: String) -> String:
	if id == "":
		return ""
	var k = gs.minigames.draw.kinds.get(id, {})
	var s := str(k.get("slot", "")) if k is Dictionary else ""
	return s if s != "" else id


## Peso da vaga: slots[vaga].weight; sem entrada, o weight do id de exemplo.
func _peso_vaga(vaga: String, exemplo: String) -> float:
	var sl: Dictionary = gs.minigames.draw.get("slots", {})
	if sl.has(vaga):
		return float(sl[vaga].get("weight", 1.0))
	return float(gs.minigames.draw.kinds.get(exemplo, {}).get("weight", 1.0))


## Semente do sorteio do convite: seed_a x campanha + seed_b x convites já oferecidos nesta campanha + seed_c (design §4.2).
func semente_convite(campanha: int, oferecidos: int) -> int:
	var d: Dictionary = gs.minigames.draw
	return int(d.seed_a) * campanha + int(d.seed_b) * oferecidos + int(d.seed_c)


## Regra pura do sorteio (design §4.2). `eleg` na ordem do data; `u` em [0, 1).
## 1) o último que já saiu max_repeat vezes seguidas sai da lista (se sobrar outro); 2) com AQUECIDO guardado saem os que dão
## AQUECIDO (se sobrar outro); 3) um só = esse; senão peso = weight, e o último oferecido vale weight x last_mult.
func sortear(eleg: Array, ultimo: String, seguidos: int, warm: bool, u: float) -> String:
	var d: Dictionary = gs.minigames.draw
	var kinds: Dictionary = d.kinds
	var lista := eleg.duplicate()
	if lista.is_empty():
		return ""
	var vaga_ult := slot_de(ultimo)
	if ultimo != "" and seguidos >= int(d.max_repeat):  # P2d: a VAGA do último, não só o id
		var sem := lista.filter(func(k): return slot_de(str(k)) != vaga_ult)
		if not sem.is_empty():
			lista = sem
	if warm and bool(d.warm_excludes):
		var sem2 := lista.filter(func(k): return not bool(kinds.get(str(k), {}).get("gives_warm", false)))
		if not sem2.is_empty():
			lista = sem2
	if lista.size() == 1:
		return str(lista[0])
	# agrupa por vaga, na ordem da 1ª aparição
	var vagas: Array = []  # [{slot, ids}]
	for k in lista:
		var s := slot_de(str(k))
		var achou := false
		for v in vagas:
			if v.slot == s:
				v.ids.append(str(k))
				achou = true
				break
		if not achou:
			vagas.append({"slot": s, "ids": [str(k)]})
	var pesos: Array = []
	var total := 0.0
	for v in vagas:
		var w := _peso_vaga(str(v.slot), str(v.ids[0]))
		if ultimo != "" and v.slot == vaga_ult:
			w *= float(d.last_mult)
		pesos.append(w)
		total += w
	if total <= 0.0:
		return str(lista[0])
	var x := u * total
	var acc := 0.0
	var esc := vagas.size() - 1
	var dentro := 1.0 - 1.0e-12
	for i in vagas.size():
		if x < acc + float(pesos[i]):
			esc = i
			dentro = (x - acc) / float(pesos[i]) if float(pesos[i]) > 0.0 else 0.0
			break
		acc += float(pesos[i])
	var ids: Array = vagas[esc].ids
	if ids.size() == 1:
		return str(ids[0])
	# dentro da vaga, com o mesmo u: o próprio último vale x last_mult
	var pk: Array = []
	var tk := 0.0
	for k in ids:
		var w := float(kinds.get(str(k), {}).get("weight", 1.0)) * _fator_arte(str(k))
		if str(k) == ultimo:
			w *= float(d.last_mult)
		pk.append(w)
		tk += w
	if tk <= 0.0:
		return str(ids[0])
	var y := dentro * tk
	var acc2 := 0.0
	for i in ids.size():
		acc2 += float(pk[i])
		if y < acc2:
			return str(ids[i])
	return str(ids[-1])


## 9a2: fator do peso de um minigame de arte na vaga train quando há 2ª arte: a principal fica com (1 - split), a 2ª com split.
## Sem 2ª arte (ou o minigame sem arte, como o Choque) o fator é 1: o sorteio é idêntico ao da P2f.
func _fator_arte(id: String) -> float:
	if gs.segunda_arte == "" or not gs.linhagem.ativo:
		return 1.0
	var art := str(_kind_cfg(id).get("art", ""))
	if art == "":
		return 1.0
	if art == gs.segunda_arte:
		return gs.linhagem.split
	if art == gs.arte_id:
		if not _segunda_tem_minigame():  # 10c2: O LENÇOL não tem minigame: o sorteio fica idêntico ao de quem não tem 2ª arte
			return 1.0
		return 1.0 - gs.linhagem.split
	return 1.0


## Algum minigame do convite (invite.kinds[*].art) é da 2ª arte?
func _segunda_tem_minigame() -> bool:
	for k in gs.minigames.invite.kinds:
		if str(_kind_cfg(str(k)).get("art", "")) == gs.segunda_arte:
			return true
	return false


## Qual convite abre agora (sorteio com semente própria: não toca em nenhum sorteio do jogo e reabrir o jogo dá o mesmo).
func _escolher() -> String:
	var eleg: Array = []
	for k in gs.minigames.draw.kinds:  # ordem do arquivo
		if _elegivel(str(k)):
			eleg.append(str(k))
	if eleg.is_empty():
		return ""
	var r := RandomNumberGenerator.new()
	r.seed = semente_convite(gs.numero_carreira(), int(gs.convite.get("offered", 0)))
	return sortear(eleg, str(gs.convite.last), int(gs.convite.get("streak", 0)) if str(gs.convite.last) != "" else 0, bool(gs.convite.warm), r.randf())


## Algo na sala está falando, gesticulando ou abrindo: o balão do convite espera (e o tempo dele para).
func _escondido() -> bool:
	if not gs._balao.is_empty() or gs._abertura != "over" or gs._saida_tocando or not gs._toques.is_empty():
		return true
	return not gs._gesto.is_empty() and str(gs._gesto.get("momento", "")) == "glove"


func _fechar() -> void:
	gs.convite["open"] = ""
	gs.convite["open_since"] = 0.0


## Chamado todo quadro dentro do bloco de tick da carreira. `dt` = tempo de sala deste quadro (0 com a sala parada).
func tick(delta: float, dt: float) -> void:
	if gs.minigames == null or gs.minigames.vazio:
		return
	var c: Dictionary = gs.convite
	if gs.treino_fora != "":
		_tick_fora(delta)
		return
	# fecha em silêncio: dia da luta e MUDAR
	if str(c.open) != "" and (gs.no_dia_da_luta() or gs.local_id != gs._convite_local):
		_fechar()
	gs._convite_local = gs.local_id
	if dt <= 0.0 or not gs.coach_presente():
		return
	c["room_s"] = float(c.room_s) + dt
	var inv: Dictionary = gs.minigames.invite
	if str(c.open) != "":
		if _escondido():
			c["open_since"] = float(c.open_since) + dt  # escondido: o tempo do balão para
		elif float(c.room_s) - float(c.open_since) >= float(inv.visible_s) - 1.0e-6:
			_fechar()  # ignorado: some sozinho
	elif float(c.room_s) >= float(c.next_at) - 1.0e-6 and not _escondido():
		var kind := _escolher()
		if kind != "":
			c["streak"] = mini(int(c.streak) + 1, _draw_int("max_repeat", 2)) if slot_de(kind) == slot_de(str(c.last)) else 1  # P2d: conta a vaga
			c["offered"] = mini(int(c.offered) + 1, 1000000)
			c["open"] = kind
			c["open_since"] = float(c.room_s)
			c["last"] = kind
			c["next_at"] = float(c.room_s) + float(inv.interval_s)


## Chamado no fim do tick: avisa a UI quando o balão aparece ou some.
func atualizar_visivel() -> void:
	var v := convite_visivel()
	if v != gs._convite_vis:
		gs._convite_vis = v
		gs.convite_mudou.emit(v)


## Tipo do convite que a UI deve desenhar agora ("" = nenhum balão): "spar" | "pads" | "medida" | "pegada" | "demo".
func convite_visivel() -> String:
	if gs.minigames == null or gs.minigames.vazio or str(gs.convite.open) == "" or gs.treino_fora != "":
		return ""
	if not gs.sala_ativa() or not gs.coach_presente() or _escondido():
		return ""
	return str(gs.convite.open)


## Para a UI: {kind, restante_s (segundos de sala até sumir), proximo_em_s}. {} sem balão.
func convite_info() -> Dictionary:
	var k := convite_visivel()
	if k == "":
		return {}
	var rest := float(gs.minigames.invite.visible_s) - (float(gs.convite.room_s) - float(gs.convite.open_since))
	return {"kind": k, "restante_s": maxf(rest, 0.0), "proximo_em_s": maxf(float(gs.convite.next_at) - float(gs.convite.room_s), 0.0)}


# ---------------------------------------------------------------- IR, jogo e prêmio
func nivel_treino() -> int:
	return clampi(gs.indice_escada, 0, int(gs.minigames.nivel_max))


## Clicou em IR (ou no Osmar com o balão aberto). Consome o convite, salva e abre o minigame.
## Devolve {} se não havia convite visível; senão {kind, art, level, variant, rumor_text, countdown_s, duration_s}.
func convite_ir() -> Dictionary:
	var kind := convite_visivel()
	if kind == "":
		return {}
	_fechar()
	gs.treino_fora = kind
	gs._treino_premio = {}
	gs._treino_fim_t = 0.0
	gs._rng_treino.randomize()
	var info := {"kind": kind, "art": gs.arte_id, "level": nivel_treino(), "rumor_text": "", "rumor_crowd": false}
	if kind == "spar":
		gs._treino_jogo = ChoqueLogica.new(gs.minigames.spar, gs.arte_id, nivel_treino(), gs._rng_treino)
		info["variant"] = gs.arte_id
		info["countdown_s"] = gs.minigames.spar.countdown_s
		info["duration_s"] = gs.minigames.spar.duration_s
	elif kind == "pads":  # P2d: Aparador (Muay Thai)
		var P: Dictionary = gs.minigames.pads
		var prim := partidas_jogadas("pads") == 0
		gs._treino_jogo = AparadorLogica.new(P, nivel_treino(), gs._rng_treino, prim)
		info["variant"] = "pads"
		info["countdown_s"] = P.countdown_s
		info["duration_s"] = P.duration_s
		info["goal"] = P.goal
		info["first_time"] = prim
		var alvos: Array = []
		for t in P.targets:
			alvos.append({"id": t.id, "strike": t.strike, "radius_px": t.radius_px})
		info["targets"] = alvos
	elif kind == "medida":  # P2e: Na Medida (Boxe)
		var Md: Dictionary = gs.minigames.medida
		var prim_m := partidas_jogadas("medida") == 0
		gs._treino_jogo = MedidaLogica.new(Md, nivel_treino(), gs._rng_treino, prim_m)
		info["variant"] = "medida"
		info["countdown_s"] = Md.countdown_s
		info["rounds"] = Md.rounds
		info["round_s"] = Md.round_s
		info["duration_s"] = float(Md.rounds) * float(Md.round_s)
		info["goal"] = Md.goal
		info["first_time"] = prim_m
	elif kind == "pegada":  # P2f: Pegada (Jiu-jitsu)
		var Pg: Dictionary = gs.minigames.pegada
		var prim_p := partidas_jogadas("pegada") == 0
		gs._treino_jogo = PegadaLogica.new(Pg, nivel_treino(), gs._rng_treino, prim_p)
		info["variant"] = "pegada"
		info["countdown_s"] = Pg.countdown_s
		info["rounds"] = Pg.rounds
		info["round_s"] = Pg.round_s
		info["wins_needed"] = Pg.wins_needed
		info["duration_s"] = float(Pg.countdown_s) + float(Pg.rounds) * float(Pg.round_s) + float(Pg.rounds - 1) * float(Pg.break_s)
		info["first_time"] = prim_p
	else:
		var primeira := partidas_jogadas("demo") == 0  # a 1ª partida da vida é 25% mais lenta
		gs._treino_jogo = DemoLogica.new(gs.minigames.demo, nivel_treino(), gs._rng_treino, primeira)
		info["variant"] = "demo"
		info["countdown_s"] = gs.minigames.demo.countdown_s
		info["duration_s"] = gs.minigames.demo.duration_s
		info["first_time"] = primeira
		if _rumor_devido():  # a pista do vulto: fala do Osmar + vulto de capuz no fundo do público (só nesta partida)
			var chave := str(gs.minigames.black_cat.get("rumor", {}).get("text_key", "black_cat_rumor_demo"))
			info["rumor_text"] = gs.texto_ui(chave, "aquele de capuz ali no fundo...\nnão vi chegar. nem sair.")
			info["rumor_crowd"] = true
			gs._escola._gravar_marco(str(gs.minigames.black_cat.rumor.get("milestone", "black_cat_rumor_heard")), {}, false)
	gs.salvar()
	gs.convite_mudou.emit("")
	gs._convite_vis = ""
	gs.treino_fora_mudou.emit(kind)
	return info


func _tick_fora(delta: float) -> void:
	# Relógio da campanha parado (sala_ativa falso); só a equipe produz, indo para o foco atual.
	# A equipe só produz enquanto o minigame roda: parado na tela de prêmio, não rende nada (teto de 10%).
	var j = gs._treino_jogo
	var prod := gs.producao_total() if (j == null or j.fase != "fim") else 0.0
	if prod > 0.0:
		gs._ganhar(prod * delta)
	if j != null:
		j.passo(delta)
		if j.fase == "fim":
			gs._treino_fim_t += delta
			if gs._treino_fim_t > _TEMPO_MAX_PREMIO:
				treino_voltar()  # a tela de prêmio nunca chegou a fechar: devolve a sala


## O minigame em andamento (ChoqueLogica | DemoLogica) ou null. A UI lê `estado()` e manda as entradas; quem
## faz passar o tempo é o tick do GameState (a UI NÃO chama `passo`).
func treino_jogo() -> Variant:
	return gs._treino_jogo


## Fim do jogo ou SAIR: aplica o prêmio de uma vez, salva e devolve o prêmio. Pode ser chamada de novo (devolve o mesmo).
func treino_concluir() -> Dictionary:
	if gs.treino_fora == "" or gs._treino_jogo == null:
		return {}
	if not gs._treino_premio.is_empty():
		return gs._treino_premio
	var j = gs._treino_jogo
	if j.fase != "fim":
		j.sair()
	var p: Dictionary
	match gs.treino_fora:
		"spar":
			p = _premio_spar(j)
		"pads":
			p = _premio_pads(j)
		"medida":
			p = _premio_medida(j)
		"pegada":
			p = _premio_pegada(j)
		_:
			p = _premio_demo(j)
	_contar_partida(gs.treino_fora)
	gs._treino_premio = p
	gs.salvar()
	return p


func _premio_spar(j: ChoqueLogica) -> Dictionary:
	var S: Dictionary = gs.minigames.spar
	var b := _treino_e_aquecido(float(S.reward.max_seconds), j.nota(), j.venceu())
	return {"kind": "spar", "pontos": j.pontos, "pontos_dele": j.pontos_dele, "nota": j.nota(), "venceu": j.venceu(), "saiu": j.saiu,
		"treino": b.treino, "atributos": b.atributos, "fama": 0, "aquecido": b.aquecido, "aquecido_ja": b.aquecido_ja, "sem_luta": b.sem_luta}


## P2d: prêmio do Aparador, igual ao do Choque (treino pela nota + AQUECIDO se bater a meta; não acumula).
func _premio_pads(j: AparadorLogica) -> Dictionary:
	var b := _treino_e_aquecido(float(gs.minigames.pads.reward.max_seconds), j.nota(), j.venceu())
	return {"kind": "pads", "pontos": j.pontos, "meta": int(gs.minigames.pads.goal), "acertos": j.acertos, "foras": j.foras,
		"perdidos": j.perdidos, "ouros": j.ouros, "rodados": j.rodados, "melhor": j.melhor, "nota": j.nota(), "venceu": j.venceu(),
		"saiu": j.saiu, "treino": b.treino, "atributos": b.atributos, "fama": 0, "aquecido": b.aquecido, "aquecido_ja": b.aquecido_ja,
		"sem_luta": b.sem_luta}


## P2e: prêmio do Na Medida, igual ao do Choque e do Aparador.
func _premio_medida(j: MedidaLogica) -> Dictionary:
	var b := _treino_e_aquecido(float(gs.minigames.medida.reward.max_seconds), j.nota(), j.venceu())
	return {"kind": "medida", "pontos": j.pontos, "meta": int(gs.minigames.medida.goal), "verdes": j.verdes, "jabs": j.jabs,
		"bloqueios": j.bloqueios, "perdidos": j.perdidos, "diretos": j.diretos, "fintas": j.fintas, "caiu_finta": j.caiu_finta,
		"por_troca": j.por_troca.duplicate(), "nota": j.nota(), "venceu": j.venceu(), "saiu": j.saiu, "treino": b.treino,
		"atributos": b.atributos, "fama": 0, "aquecido": b.aquecido, "aquecido_ja": b.aquecido_ja, "sem_luta": b.sem_luta}


## P2f: prêmio da Pegada, igual ao do Na Medida (META = vencer a melhor de 3).
func _premio_pegada(j: PegadaLogica) -> Dictionary:
	var b := _treino_e_aquecido(float(gs.minigames.pegada.reward.max_seconds), j.nota(), j.venceu())
	return {"kind": "pegada", "pontos": j.pontos(), "meta": int(gs.minigames.pegada.wins_needed), "vitorias": j.vitorias, "derrotas": j.derrotas,
		"resultado_rod": j.resultado_rod.duplicate(), "subidas": j.subidas, "raspadas": j.raspadas, "finalizacoes": j.finalizacoes,
		"nota": j.nota(), "venceu": j.venceu(), "saiu": j.saiu, "treino": b.treino, "atributos": b.atributos, "fama": 0,
		"aquecido": b.aquecido, "aquecido_ja": b.aquecido_ja, "sem_luta": b.sem_luta}


## Treino = max_seconds x referência x nota (pela divisão do aparelho da arte) e o AQUECIDO de quem bateu a meta.
## Devolve {treino, atributos, aquecido (novo), aquecido_ja, sem_luta}. Comum ao Choque e ao Aparador.
func _treino_e_aquecido(max_seconds: float, nota: float, venceu: bool) -> Dictionary:
	var ref := gs.producao_total() + gs.minigames.ref_clicks_per_s * gs.por_clique()
	var treino := max_seconds * ref * nota
	var antes := gs.atributos.duplicate()
	var ap := str(gs.academia.arte(gs.arte_id).get("apparatus", ""))
	gs._ganhar(treino, ap)
	var delta := {}
	for id in gs.atributos:
		var d := float(gs.atributos[id]) - float(antes.get(id, 0.0))
		if d > 0.0:
			delta[id] = d
	var novo := false
	var ja := false
	var sem_luta := false
	if venceu:
		if gs.escada_completa():
			sem_luta = true
		elif bool(gs.convite.warm):
			ja = true
		else:
			gs.convite["warm"] = true
			novo = true
	if novo:
		gs.atualizar_risco_hud()
		gs.aquecido_mudou.emit(true)
	return {"treino": treino, "atributos": delta, "aquecido": novo, "aquecido_ja": ja, "sem_luta": sem_luta}


## FAMA da Demonstração: a mesma conta da Panfletagem (design §3.1). Liga e escada completa usam o Kid (8a1).
func _premio_demo(j: DemoLogica) -> Dictionary:
	var i := mini(gs.indice_escada, gs.lutas.indice_do_kid())
	var f := j.fama(float(gs.lutas.adversarios[i].prize_fame))
	gs.fama = clampi(gs.fama + f, 0, int(1.0e15))
	gs.fama_mudou.emit(gs.fama)
	gs.escada_mudou.emit()  # o Legado em jogo depende da fama
	gs.economia_mudou.emit()
	var pm := j.pilha_max()
	var titulo := "zero" if j.acertos == 0 else ("brick" if str(pm.get("material", "")) == "brick" else "")
	return {"kind": "demo", "acertos": j.acertos, "erros": j.erros, "cedo": j.cedo, "tarde": j.tarde, "nota": j.nota(), "saiu": j.saiu,
		"pilha_max": pm, "titulo": titulo, "meta": int(gs.minigames.demo.goal),
		"treino": 0.0, "atributos": {}, "fama": f, "venceu": false, "aquecido": false, "aquecido_ja": false, "sem_luta": false}


## +1 partida jogada na vida (fim ou SAIR; o IR sozinho não conta). Só grava a chave quando há algo dentro.
func _contar_partida(kind: String) -> void:
	var d: Dictionary = gs.permanente.get("minigames_played", {}).duplicate() if gs.permanente.get("minigames_played", {}) is Dictionary else {}
	d[kind] = mini(int(d.get(kind, 0)) + 1, 1000000000)
	gs.permanente["minigames_played"] = d


## VOLTAR (fecha a tela de prêmio) ou depois do SAIR: devolve a sala. O próximo convite espera `min_after_return_s` de sala.
func treino_voltar() -> void:
	if gs.treino_fora == "":
		return
	if gs._treino_premio.is_empty():
		treino_concluir()
	var c: Dictionary = gs.convite
	c["next_at"] = maxf(float(c.next_at), float(c.room_s) + float(gs.minigames.invite.min_after_return_s))
	gs.treino_fora = ""
	gs._treino_jogo = null
	gs._treino_premio = {}
	gs._treino_fim_t = 0.0
	gs.treino_fora_mudou.emit("")


# ---------------------------------------------------------------- AQUECIDO
## AQUECIDO guardado e valendo para a próxima luta (precisa de arte e de luta pela frente).
func aquecido() -> bool:
	return bool(gs.convite.get("warm", false)) and gs.arte_id != "" and not gs.escada_completa()


## Fator dos atributos do jogador na luta: 1 + attr_bonus com AQUECIDO, senão 1. A MESMA conta na prévia, no risco, no motor.
func mult_aquecido() -> float:
	if not aquecido() or gs.minigames.spar.is_empty():
		return 1.0
	return 1.0 + float(gs.minigames.spar.warm.attr_bonus)


## Gasto quando a luta começa (ganhe ou perca).
func gastar_aquecido() -> void:
	if bool(gs.convite.get("warm", false)):
		gs.convite["warm"] = false
		gs.aquecido_mudou.emit(false)


## Chaves extras da prévia (só existem com AQUECIDO): warm, warm_pct, warm_gain (da tática escolhida), warm_gains (por tática), warm_line.
func extras_previa(riscos: Dictionary, cru: Array, adv: Array, com_passiva: bool) -> Dictionary:
	var ganhos := {}
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, t.id)  # 9a2: o mesmo motor da prévia (com AQUECIDO)
		var sem: float = mt.chance_detalhada(cru, adv, t.id).chance if com_passiva else mt.chance(cru, adv, t.id)
		ganhos[t.id] = int(riscos[t.id].percent) - int(gs._textos._porcentagem(sem))
	var pct := int(round(100.0 * float(gs.minigames.spar.warm.attr_bonus)))
	var atual: int = int(ganhos.get(gs.tatica, 0))
	return {"warm": true, "warm_pct": pct, "warm_gain": atual, "warm_gains": ganhos,
		"warm_line": gs.preencher(gs.texto_ui("warm_preview_line", "AQUECIDO: +{pct}% NOS ATRIBUTOS (+{n} NA CHANCE)"), {"pct": pct, "n": atual})}


# ---------------------------------------------------------------- Gato Preto (só a semente)
func _clipping() -> Dictionary:
	if gs.minigames == null or gs.minigames.vazio:
		return {}
	var s = gs.minigames.black_cat.get("clipping", {})
	return s if s is Dictionary else {}


# As condições do recorte (sem olhar o manifest): marco, campanha e marco do local.
func _recorte_condicoes() -> bool:
	var s := _clipping()
	if s.is_empty():
		return false
	var req := str(s.get("requires_milestone", ""))
	if req != "" and not gs.marco(req):
		return false
	if gs.numero_carreira() < int(s.get("min_campaign", 2)):
		return false
	var por_local = s.get("requires_milestone_by_location", {})
	var rl := str(por_local.get(gs.local_id, "")) if por_local is Dictionary else ""
	return rl == "" or gs.marco(rl)


## O recorte de jornal do local atual: {spot [x, y], object_text} ou {} (campanha 1, sem o marco, ou sem ponto no manifest).
func recorte_gato_preto() -> Dictionary:
	if not _recorte_condicoes():
		return {}
	var s := _clipping()
	var spots = s.get("spot_by_location", {})
	var nome := str(spots.get(gs.local_id, "")) if spots is Dictionary else ""
	if nome == "":
		return {}
	var p: Array = gs._casa._cena_dados_pontos().ponto_caminho(nome)
	if p.is_empty():
		return {}
	var chave := gs._ronda.chave_recorte()  # Ronda: a manchete muda a cada nível da lenda (nível 0 = a de sempre)
	return {"spot": p, "object_text": chave if chave != "" else str(s.get("object_text", "black_cat_clipping"))}


func _rumor_devido() -> bool:
	var r = gs.minigames.black_cat.get("rumor", {})
	if not (r is Dictionary):
		return false
	var m := str(r.get("milestone", "black_cat_rumor_heard"))
	return _recorte_condicoes() and not gs.marco(m)
