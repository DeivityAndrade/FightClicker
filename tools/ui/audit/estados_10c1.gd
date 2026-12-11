extends RefCounted
## Estados do ui_audit.gd: Fase 10c1 (o CAPITÃO NAUFRÁGIO, o capítulo final). A prévia de 500 sementes com a linha da maré por tática, a entrada (A AVENIDA
## VIRA RIO: o convés parado, a água subindo, "rio à vista!"), o navio navegando ("abaixa o mastro!" no viaduto), MARÉ SOBE!, a ONDA (com o aviso), a MARÉ BAIXA,
## o fim (a vela vira lençol e o navio assenta na frente da padaria; a derrota reencalha), o cartão CAPÍTULO FINAL (trancado, aberto, desafio), o prêmio
## (vitória, vitória rara, derrota), a prateleira (a âncora no lugar 3), o álbum (a página do Seu Amadeu, "A CIDADE DESENHOU" e o carimbo FIM DA LENDA).
## As lutas são as do motor real: a semente é escolhida para dar o desfecho pedido. Usa o auditor `au`.

const NOMES := [
	"f10c1_previa", "f10c1_previa_pistas",
	"f10c1_entrada_parada", "f10c1_entrada_rio", "f10c1_entrada_fala", "f10c1_entrada_curta",
	"f10c1_nav", "f10c1_nav_ponte", "f10c1_mare_sobe", "f10c1_onda_aviso", "f10c1_onda", "f10c1_mare_baixa", "f10c1_queda_cedo",
	"f10c1_fim_vela", "f10c1_fim_padaria", "f10c1_fim_derrota",
	"f10c1_cartao_trancado", "f10c1_cartao_aberto", "f10c1_cartao_desafio",
	"f10c1_premio_vitoria", "f10c1_premio_raro", "f10c1_premio_derrota",
	"f10c1_esc_trofeu", "f10c1_esc_trofeu_raro",
	"f10c1_album_capa_fim", "f10c1_album_w4", "f10c1_album_w4_rara", "f10c1_album_final",
]
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const FIM := "night_final"
const SOMA_BASE := 90.0e12  # o Capitão: 40T + 18T + 32T

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer(lista: Array) -> bool:
	for n in lista:
		if au._quer(n):
			return true
	return false


func _f() -> Object:
	return au._f10a


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _ficha(venceu: int, perdeu: int, camp: int, desafio: bool, pistas: int = 0) -> Dictionary:
	return {"won": venceu, "lost": perdeu, "first_win_campaign": camp, "challenge": desafio, "clues": pistas}


## A chave até o Cornélio vencido (na campanha 12; o jogo de teste está na 14: o navio já terminou de subir o rio). `fim` = a ficha do capitão, se houver.
func _montar(fim: Dictionary = {}, camp_w3: int = 12, local: String = "temple") -> void:
	var mundo := {W1: _ficha(1, 0, 10, true), W2: _ficha(1, 0, 11, true), W3: _ficha(1, 0, camp_w3, false)}
	if not fim.is_empty():
		mundo[FIM] = fim
	_f()._montar(local, mundo)


func _fim() -> void:
	_f()._fim()


## O vulto com `m` vezes o tamanho do Capitão (40% força, 20% agilidade, 40% resistência).
func _vulto(m: float) -> Dictionary:
	var soma := SOMA_BASE * m
	return {"strength": 0.4 * soma, "agility": 0.2 * soma, "endurance": 0.4 * soma}


## Acha uma semente que dê o desfecho pedido para estes atributos e a deixa pronta: `briga_lutar` vai sortear exatamente ela.
## quer: "win_onda" (vence depois de pelo menos 1 ONDA acertar), "win_esq" (vence e a ONDA passou esquivada), "win_cedo" (vence antes de ele atacar),
## "win_baixa" (vence com a maré baixa no meio), "lose" (perde com pelo menos 1 ONDA), "win" (qualquer vitória).
func _semente_para(atributos: Dictionary, quer: String) -> bool:
	au.gs.atributos = atributos.duplicate()
	var jog: Array = au.gs._luta._atributos_cru()
	var tat := str(au.gs.lutas.taticas[0].id)
	var adv: Array = au.gs._final.adv_final()
	var mt: Luta = au.gs._linhagem.motor_para(adv, tat, jog)
	for k in range(1, 800):
		au.gs._rng_ronda.seed = k
		var s := int(au.gs._rng_ronda.randi())
		var r: Dictionary = mt.lutar(jog, adv, tat, s, true)
		var win := bool(r.win)
		var ondas := int(r.get("waves", 0))
		var acertos := int(r.get("wave_hits", 0))
		var ataques := 0
		var baixa := false
		for e in r.events:
			if int(e.who) == 1 and int(e.get("tide_level", -1)) >= 0:
				ataques += 1
			if bool(e.get("low_tide", false)):
				baixa = true
		var ok := false
		match quer:
			"win_onda":
				ok = win and ondas >= 1 and acertos >= 1
			"win_esq":
				ok = win and ondas >= 1 and acertos == 0
			"win_cedo":
				ok = win and ataques == 0
			"win_baixa":
				ok = win and ondas >= 1 and baixa
			"lose":
				ok = not win and ondas >= 1
			"win":
				ok = win
		if ok:
			au.gs._rng_ronda.seed = k
			return true
	return false


func _ate_a_previa(nome: String) -> Node:
	await _f()._ate_a_previa(FIM, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação do Capitão acaba na prévia")
	return jp


## Da prévia à arena com o desfecho pedido. Devolve a tela (a luta já começou).
func _lutar(nome: String, atributos: Dictionary, quer: String) -> Node:
	var jp = await _ate_a_previa(nome)
	var achou := _semente_para(atributos, quer)
	au._exigir(achou, nome, "há semente para o desfecho '%s'" % quer)
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and bool(info.get("final", false)), nome, "LUTAR devolve a luta do capítulo final")
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	var tl = _fluxo().tela
	tl.iniciar(info)
	return tl


func _ate(cond: Callable, max_s: float = 40.0) -> bool:
	return await _f()._esperar_ate(cond, max_s)


func _nf(tl) -> Object:
	return tl._mn._nf


func _rodar_fase10c1() -> void:
	if not _alguma():
		return
	await _previas()
	await _entradas()
	await _navegando()
	await _fins()
	await _cartoes()
	await _premios()
	await _telas()
	_fim()


# ---------------------------------------------------------------------------------------------
# Prévia: 500 sementes, uma linha da maré por tática
# ---------------------------------------------------------------------------------------------

func _previas() -> void:
	for q in [["f10c1_previa", {}], ["f10c1_previa_pistas", _ficha(0, 2, 0, false, 2)]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		au.gs.atributos = _vulto(1.0)
		au._exigir(_f()._capuz(), q[0], "o capuz fica clicável")
		var jp = await _ate_a_previa(q[0])
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			var d: Dictionary = jp._dados
			au._exigir(int(d.get("preview_n", 0)) == 500, q[0], "a prévia usa 500 sementes (%s)" % str(d.get("preview_n")))
			au._exigir(jp._final() and jp._linhas_mare.size() == 3, q[0], "a linha da maré aparece nas 3 táticas")
			au._exigir(str(d.get("tide_line", "")) != "", q[0], "o texto da maré vem do jogo")
			if q[0] == "f10c1_previa_pistas":
				au._exigir(str(d.get("clue_effect_line", "")) != "", q[0], "com 2 pistas a prévia mostra o efeito (%s)" % str(d.get("clue_effect_line")))
			au._exigir(Rect2(0, 0, 640, 360).encloses(jp.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()


# ---------------------------------------------------------------------------------------------
# A entrada: A AVENIDA VIRA RIO
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if _quer(["f10c1_entrada_parada", "f10c1_entrada_rio", "f10c1_entrada_fala"]):
		_montar()
		au._exigir(_f()._capuz(), "f10c1_entrada_parada", "o capuz fica clicável")
		var tl = await _lutar("f10c1_entrada_parada", _vulto(1.0), "win_onda")
		await au._esperar(0.2)
		au._exigir(tl._mundo_noite and tl._mn != null and _nf(tl) != null, "f10c1_entrada_parada", "a luta é a do capítulo final")
		au._exigir(tl._pre == "mundo" and _nf(tl)._arena == "parada", "f10c1_entrada_parada", "a entrada começa no convés parado")
		au._exigir(tl._banner.visible and tl._banner.text.begins_with("O CAPITÃO VEIO"), "f10c1_entrada_parada", "o letreiro: %s" % tl._banner.text)
		au._exigir(float(tl.luta.moment.get("river_s_now", 0.0)) == 6.0, "f10c1_entrada_parada", "1ª vez: 6,0 s (%s)" % str(tl.luta.moment.get("river_s_now")))
		await au._ver("f10c1_entrada_parada")
		var rio: bool = await _ate(func() -> bool: return _nf(tl)._q_ult == 3, 10.0)
		au._exigir(rio and _nf(tl)._arena == "rio" and tl._pre == "mundo", "f10c1_entrada_rio", "a avenida vira rio (o relógio parado)")
		await au._esperar(0.1)
		await au._ver("f10c1_entrada_rio")
		var fala: bool = await _ate(func() -> bool: return _nf(tl)._q_ult == 5, 10.0)
		au._exigir(fala and tl._banner_sub.visible and tl._banner_sub.text == "rio à vista!", "f10c1_entrada_fala", "'rio à vista!' no quadro 5 ('%s')" % tl._banner_sub.text)
		await au._esperar(0.15)
		await au._ver("f10c1_entrada_fala")
		var nav: bool = await _ate(func() -> bool: return tl._pre == "", 10.0)
		au._exigir(nav and _nf(tl)._arena == "nav", "f10c1_entrada_fala", "a entrada acaba no navio navegando")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 80.0)
		_fim()
	if au._quer("f10c1_entrada_curta"):
		_montar(_ficha(1, 0, 14, false))
		au._exigir(_f()._capuz(), "f10c1_entrada_curta", "o capuz fica clicável")
		var t2 = await _lutar("f10c1_entrada_curta", _vulto(1.0), "win")
		au._exigir(absf(float(t2.luta.moment.get("river_s_now", 0.0)) - 2.0) < 0.01, "f10c1_entrada_curta", "depois da 1ª luta a entrada dura 2,0 s")
		var q: bool = await _ate(func() -> bool: return _nf(t2)._q_ult >= 3, 6.0)
		au._exigir(q and _nf(t2)._arena == "rio", "f10c1_entrada_curta", "a entrada curta pula para o rio")
		await au._ver("f10c1_entrada_curta")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 80.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# Navegando: o fundo anda, o viaduto, a água e os sinais
# ---------------------------------------------------------------------------------------------

func _navegando() -> void:
	if _quer(["f10c1_nav", "f10c1_nav_ponte", "f10c1_mare_sobe", "f10c1_onda_aviso", "f10c1_onda", "f10c1_mare_baixa"]):
		_montar(_ficha(1, 0, 14, false))  # já viu a entrada: a curta
		au._exigir(_f()._capuz(), "f10c1_nav", "o capuz fica clicável")
		var tl = await _lutar("f10c1_nav", _vulto(1.0), "win_baixa")
		await _ate(func() -> bool: return tl._pre == "", 10.0)
		au._exigir(_nf(tl)._arena == "nav", "f10c1_nav", "navegando")
		await au._esperar(0.4)
		var x0: float = _nf(tl)._fach[0].position.x
		await au._esperar(0.3)
		au._exigir(_nf(tl)._fach[0].position.x < x0, "f10c1_nav", "o fundo anda (%.0f -> %.0f)" % [x0, _nf(tl)._fach[0].position.x])
		au._exigir(_nf(tl)._ancora != null and _nf(tl)._ancora.visible and _nf(tl)._pombo != null, "f10c1_nav", "a âncora (e o pombo) estão em camada")
		await au._ver("f10c1_nav")
		var ponte: bool = await _ate(func() -> bool: return _nf(tl)._k_visto >= 0 and _nf(tl)._viaduto.visible, 12.0)
		au._exigir(ponte, "f10c1_nav_ponte", "o viaduto passa")
		if ponte:
			await _ate(func() -> bool: return _nf(tl)._viaduto.position.x < 300.0, 8.0)
			au._exigir(_nf(tl)._navio.frame == 1, "f10c1_nav_ponte", "o mastro está abaixado")
			await au._ver("f10c1_nav_ponte")
		var sobe: bool = await _ate(func() -> bool: return tl._banner.visible and tl._banner.text == "MARÉ SOBE!", 25.0)
		au._exigir(sobe, "f10c1_mare_sobe", "MARÉ SOBE! no 1º ataque dele")
		if sobe:
			await au._esperar(0.3)
			au._exigir(_nf(tl)._nivel >= 1, "f10c1_mare_sobe", "a água subiu (degrau %d)" % _nf(tl)._nivel)
			await au._ver("f10c1_mare_sobe")
		var aviso: bool = await _ate(func() -> bool: return str(tl._l[1].spr.nome_sprite).ends_with("_wave_rise") or str(tl._l[1].spr.nome_sprite).ends_with("_tide_call"), 25.0)
		au._exigir(aviso, "f10c1_onda_aviso", "ele levanta a âncora antes da ONDA")
		if aviso:
			await au._esperar(0.25)
			await au._ver("f10c1_onda_aviso")
		var onda: bool = await _ate(func() -> bool: return tl._banner.visible and tl._banner.text == "ONDA!", 25.0)
		au._exigir(onda, "f10c1_onda", "ONDA!")
		if onda:
			await au._esperar(0.12)
			au._exigir(_nf(tl)._nivel == 2, "f10c1_onda", "a água está no degrau 3")
			await au._ver("f10c1_onda")
		var baixa: bool = await _ate(func() -> bool: return tl._banner.visible and tl._banner.text == "MARÉ BAIXA", 25.0)
		au._exigir(baixa, "f10c1_mare_baixa", "MARÉ BAIXA depois da ONDA")
		if baixa:
			await au._esperar(0.35)
			au._exigir(str(tl._l[1].spr.nome_sprite).ends_with("_low_tide") or not tl._l[1].spr.visible or tl._outro != 0, "f10c1_mare_baixa", "ele puxa a âncora de volta")
			await au._ver("f10c1_mare_baixa")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 80.0)
		_fim()
	if au._quer("f10c1_queda_cedo"):
		_montar(_ficha(1, 0, 14, false))
		au._exigir(_f()._capuz(), "f10c1_queda_cedo", "o capuz fica clicável")
		var t2 = await _lutar("f10c1_queda_cedo", _vulto(3.0), "win_cedo")
		var s2: bool = await _ate(func() -> bool: return t2._banner.visible and t2._banner.text == "MARÉ SOBE!", 30.0)
		au._exigir(s2, "f10c1_queda_cedo", "se ele cai antes de atacar, a queda levanta a onda: MARÉ SOBE! (R5)")
		if s2:
			await au._esperar(0.2)
			await au._ver("f10c1_queda_cedo")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 80.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O fim: a vela vira lençol / o navio reencalha
# ---------------------------------------------------------------------------------------------

func _fins() -> void:
	if _quer(["f10c1_fim_vela", "f10c1_fim_padaria"]):
		_montar(_ficha(1, 0, 14, false))
		au._exigir(_f()._capuz(), "f10c1_fim_vela", "o capuz fica clicável")
		var tl = await _lutar("f10c1_fim_vela", _vulto(1.0), "win")
		var f: bool = await _ate(func() -> bool: return _nf(tl)._modo == "final" and tl._pre_t >= 1.0, 90.0)
		au._exigir(f and tl._pre == "mundo", "f10c1_fim_vela", "o fim da vitória começa (o relógio parado)")
		if f:
			au._exigir(_nf(tl)._vela != null and _nf(tl)._vela.visible, "f10c1_fim_vela", "a vela cobre o navio")
			await au._ver("f10c1_fim_vela")
			var p: bool = await _ate(func() -> bool: return _nf(tl)._arena == "vitoria" and tl._pre_t >= 3.9, 8.0)
			au._exigir(p and not tl._l[0].spr.visible, "f10c1_fim_padaria", "o vulto sumiu e o navio assentou na frente da padaria")
			au._exigir(tl._banner_sub.visible and tl._banner_sub.text.begins_with("isso aqui"), "f10c1_fim_padaria", "'isso aqui é terra firme?' ('%s')" % tl._banner_sub.text)
			await au._ver("f10c1_fim_padaria")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if au._quer("f10c1_fim_derrota"):
		_montar(_ficha(0, 1, 0, false, 1))
		au._exigir(_f()._capuz(), "f10c1_fim_derrota", "o capuz fica clicável")
		var t2 = await _lutar("f10c1_fim_derrota", _vulto(0.6), "lose")
		var f2: bool = await _ate(func() -> bool: return _nf(t2)._modo == "final" and t2._pre_t >= 1.6, 90.0)
		au._exigir(f2 and not _nf(t2)._venceu, "f10c1_fim_derrota", "o fim da derrota: meia-volta")
		if f2:
			await au._ver("f10c1_fim_derrota")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 30.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O cartão CAPÍTULO FINAL no Esconderijo
# ---------------------------------------------------------------------------------------------

func _cartoes() -> void:
	var casos := [
		["f10c1_cartao_trancado", {}, 14, "locked"],  # o Cornélio caiu nesta campanha (a 14): o navio ainda sobe o rio
		["f10c1_cartao_aberto", {}, 12, "open"],
		["f10c1_cartao_desafio", _ficha(1, 0, 14, false), 12, "challenge"],
	]
	for c in casos:
		if not au._quer(c[0]):
			continue
		_montar(c[1], int(c[2]))
		au._exigir(_f()._capuz(), c[0], "o capuz fica clicável")
		var j = await _f()._esconderijo(c[0])
		var e: Dictionary = au.gs.esconderijo()
		var carta: Dictionary = {}
		for k in e.get("board", []):
			if bool(k.get("final", false)):
				carta = k
		au._exigir(not carta.is_empty(), c[0], "o quadro tem o cartão CAPÍTULO FINAL")
		match str(c[3]):
			"locked":
				au._exigir(bool(carta.get("locked", false)) and str(carta.get("missing_text", "")) != "", c[0], "trancado: O NAVIO AINDA ESTÁ SUBINDO O RIO")
			"open":
				au._exigir(not bool(carta.get("locked", false)) and not bool(carta.get("challenge_only", false)), c[0], "aberto: IR")
			"challenge":
				au._exigir(bool(carta.get("challenge_only", false)), c[0], "vencido: só o DESAFIO")
		if j != null:
			j._ir_pagina("mundo")
			await au._esperar(0.4)
		au._exigir(j != null and j._aba == "mundo", c[0], "o Esconderijo abre na chave mundial")
		_f()._conferir_janela(j, c[0])
		await au._ver(c[0])
		_fim()


# ---------------------------------------------------------------------------------------------
# Prêmios
# ---------------------------------------------------------------------------------------------

func _premio(nome: String, fim: Dictionary, atributos: Dictionary, quer: String) -> void:
	_montar(fim)
	au._exigir(_f()._capuz(), nome, "o capuz fica clicável")
	var jp = await _ate_a_previa(nome)
	au._exigir(_semente_para(atributos, quer), nome, "há semente para o desfecho '%s'" % quer)
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	_fluxo()._abrir_premio_briga(info.get("night_prize", {}))
	await au._esperar(0.9)
	var j = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaPremioBriga"), nome, "a janela do prêmio abre")
	if j != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), nome, "a janela do prêmio cabe na tela (%s)" % str(j.painel.get_global_rect()))
	await au._ver(nome)
	_fim()


func _premios() -> void:
	if au._quer("f10c1_premio_vitoria"):
		await _premio("f10c1_premio_vitoria", {}, _vulto(1.0), "win")
	if au._quer("f10c1_premio_raro"):
		await _premio("f10c1_premio_raro", {}, _vulto(1.0), "win_esq")
	if au._quer("f10c1_premio_derrota"):
		await _premio("f10c1_premio_derrota", _ficha(0, 1, 0, false, 1), _vulto(0.6), "lose")


# ---------------------------------------------------------------------------------------------
# Prateleira e álbum
# ---------------------------------------------------------------------------------------------

func _telas() -> void:
	for q in [["f10c1_esc_trofeu", _ficha(1, 0, 14, false)], ["f10c1_esc_trofeu_raro", _ficha(1, 0, 14, true)]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		var j = await _f()._esconderijo_direto(q[0])
		if j != null:
			j._ir_pagina("mundo")
			await au._esperar(0.4)
		var tem := false
		if j != null:
			for t in j._trofeus():
				if str(t.get("id", "")) == "ancora_interrogacao" and str(t.get("state", "empty")) != "empty":
					tem = (str(t.state) == "rare") == (q[0] == "f10c1_esc_trofeu_raro")
		au._exigir(tem, q[0], "a âncora está na prateleira (lugar 3)")
		_f()._conferir_janela(j, q[0])
		await au._ver(q[0])
		_fim()
	for q in [["f10c1_album_capa_fim", 0, false], ["f10c1_album_w4", 4, false], ["f10c1_album_w4_rara", 4, true], ["f10c1_album_final", 5, false]]:
		if not au._quer(q[0]):
			continue
		_montar(_ficha(1, 0, 14, bool(q[2])))
		var j = await _f()._esconderijo_direto(q[0])
		if j != null:
			j.album_pedido.emit()
			await au._esperar(0.6)
		var a = _fluxo().janela
		au._exigir(a != null and au._eh(a, "JanelaAlbum"), q[0], "o ÁLBUM abre")
		if a != null and au._eh(a, "JanelaAlbum"):
			a._ir(int(q[1]))
			await au._esperar(0.4)
			_f()._conferir_janela(a, q[0])
			await au._ver(q[0])
			a.fechar_pedido.emit()
			await au._esperar(0.3)
		_fim()
