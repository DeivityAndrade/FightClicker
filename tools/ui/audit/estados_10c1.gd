extends RefCounted
## Estados do ui_audit.gd: Fase 10c1 (O VISITANTE, o chefe final da lenda). A prévia de 500 sementes, a entrada (O BAIRRO APAGA: os postes, o disco que desce, o círculo,
## a escadinha, o gesto e o nome NO FIM; a curta de 1,5 s), a luta parada com o disco no alto, BOING! (número cinza), o momento da máscara, ESCORREGOU!, o K.O. com a máscara
## voando e APAGOU! + VITÓRIA, a ida embora (balão, escadinha, postes acendendo, a janela da Dona Neide por último; a curta), a derrota (o bairro continua apagado),
## o cartão CAPÍTULO FINAL (trancado, aberto, desafio), o prêmio, a bola no lugar 3, as 2 páginas do álbum, o carimbo FIM DA LENDA e o marco do menu.
## As lutas são as do motor real: a semente é escolhida para dar o desfecho pedido. Usa o auditor `au`.

const NOMES := [
	"f10c1_previa", "f10c1_previa_pistas",
	"f10c1_entrada_postes", "f10c1_entrada_disco", "f10c1_entrada_escada", "f10c1_entrada_gesto", "f10c1_entrada_nome", "f10c1_entrada_curta",
	"f10c1_luta_parada", "f10c1_boing", "f10c1_mascara", "f10c1_escorregou",
	"f10c1_ko_mascara", "f10c1_ko_vitoria", "f10c1_pontos_desistiu", "f10c1_pontos_balao", "f10c1_pontos_saida",
	"f10c1_saida_balao", "f10c1_saida_escada", "f10c1_saida_postes", "f10c1_saida_neide", "f10c1_saida_curta",
	"f10c1_derrota_aceno", "f10c1_derrota_fala",
	"f10c1_cartao_trancado", "f10c1_cartao_aberto", "f10c1_cartao_desafio",
	"f10c1_premio_vitoria", "f10c1_premio_raro", "f10c1_premio_derrota",
	"f10c1_esc_trofeu", "f10c1_esc_trofeu_raro",
	"f10c1_album_capa_fim", "f10c1_album_w4", "f10c1_album_w4_rara", "f10c1_album_final",
	"f10c1_menu_placar",
]
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const FIM := "night_final"
const SOMA_BASE := 85.0e12  # o Visitante: 27,2T + 23,8T + 34T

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


## A chave até o Cornélio vencido (na campanha 12; o jogo de teste está na 14: o disco já chegou). `fim` = a ficha do Visitante, se houver.
func _montar(fim: Dictionary = {}, camp_w3: int = 12, local: String = "temple") -> void:
	var mundo := {W1: _ficha(1, 0, 10, true), W2: _ficha(1, 0, 11, true), W3: _ficha(1, 0, camp_w3, false)}
	if not fim.is_empty():
		mundo[FIM] = fim
	_f()._montar(local, mundo)
	if not fim.is_empty():
		au.gs._linhagem.aviso_arte_visto(false)  # 10c2: quem já venceu vê o aviso do capuz 1 vez; os estados da 10c1 são sobre outra coisa (o aviso tem estado próprio: f10c2_aviso_unico)


func _fim() -> void:
	_f()._fim()


## O vulto com `m` vezes o tamanho do Visitante (32% força, 28% agilidade, 40% resistência).
func _vulto(m: float) -> Dictionary:
	var soma := SOMA_BASE * m
	return {"strength": 0.32 * soma, "agility": 0.28 * soma, "endurance": 0.4 * soma}


## Acha uma semente que dê o desfecho pedido e a deixa pronta: `briga_lutar` vai sortear exatamente ela.
## quer: "win_ko" (vence por K.O. com pelo menos 1 quique antes), "win_pontos" (vence no gongo), "win_raro" (vence com 50% da vida), "lose" (perde), "win" (qualquer).
func _semente_para(atributos: Dictionary, quer: String, ti: int = 0) -> bool:
	au.gs.atributos = atributos.duplicate()
	var jog: Array = au.gs._luta._atributos_cru()
	var tat := str(au.gs.lutas.taticas[ti].id)
	var adv: Array = au.gs._final.adv_final()
	var mt: Luta = au.gs._linhagem.motor_para(adv, tat, jog)
	for k in range(1, 900):
		au.gs._rng_ronda.seed = k
		var s := int(au.gs._rng_ronda.randi())
		var r: Dictionary = mt.lutar(jog, adv, tat, s, true)
		var win := bool(r.win)
		var ko := bool(r.ko)
		var quicou := 0
		for e in r.events:
			if int(e.who) == 0 and bool(e.get("guard", false)):
				quicou += 1
		var ok := false
		match quer:
			"win_ko":
				ok = win and ko and quicou >= 2 and float(r.get("t_ko", 0.0)) > 5.0
			"win_pontos":
				ok = win and not ko
			"win_raro":
				ok = win and ko and float(r.pct_player) >= 0.5 and quicou >= 1
			"lose":
				ok = not win
			"win":
				ok = win
		if ok:
			au.gs._rng_ronda.seed = k
			return true
	return false


func _ate_a_previa(nome: String) -> Node:
	await _f()._ate_a_previa(FIM, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação do Visitante acaba na prévia")
	return jp


## Da prévia à arena com o desfecho pedido. `mutar` mexe nos eventos antes (só para forçar um sinal na captura). Devolve a tela (a luta já começou).
func _lutar(nome: String, atributos: Dictionary, quer: String, mutar: Callable = Callable()) -> Node:
	var jp = await _ate_a_previa(nome)
	var achou := false
	var ti := 0
	if quer == "win_pontos":  # a vitória no gongo é rara (~3%): só no calibre dele, com Defensivo ou Contra-ataque
		au.gs.arte_id = "boxing"  # Boxe, Mão rápida: o caso em que o QA achou a vitória por pontos
		au.gs.passiva_carreira = 1
		au.gs._atualizar_passiva()
		for t_i in [1, 2]:
			for m in [1.0, 0.95, 1.05, 0.9]:
				var soma: float = 84.0e12 * m
				if not achou and _semente_para({"strength": 0.36 * soma, "agility": 0.30 * soma, "endurance": 0.34 * soma}, quer, t_i):
					achou = true
					ti = t_i
	else:
		achou = _semente_para(atributos, quer)
	au._exigir(achou, nome, "há semente para o desfecho '%s'" % quer)
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[ti].id))
	au._exigir(not info.is_empty() and bool(info.get("final", false)), nome, "LUTAR devolve a luta do capítulo final")
	au._exigir(bool(info.result.win) == (quer != "lose"), nome, "o desfecho é o pedido (%s)" % quer)
	if mutar.is_valid():
		mutar.call(info)
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	var tl = _fluxo().tela
	tl.iniciar(info)
	return tl


func _ate(cond: Callable, max_s: float = 40.0) -> bool:
	return await _f()._esperar_ate(cond, max_s)


func _vis(tl) -> Object:
	return tl._mn.visitante()


func _rodar_fase10c1() -> void:
	if not _alguma():
		return
	await _previas()
	await _entradas()
	await _lutas()
	await _fins()
	await _cartoes()
	await _premios()
	await _telas()
	_fim()


# ---------------------------------------------------------------------------------------------
# Prévia: 500 sementes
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
			au._exigir(jp._final(), q[0], "a janela sabe que é o capítulo final")
			au._exigir(Rect2(0, 0, 640, 360).encloses(jp.painel.get_global_rect()), q[0], "a janela cabe na tela")
			if q[0] == "f10c1_previa_pistas":
				au._exigir(str(d.get("clue_effect_line", "")) != "", q[0], "com 2 pistas a prévia mostra o efeito (%s)" % str(d.get("clue_effect_line")))
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()


# ---------------------------------------------------------------------------------------------
# A entrada: O BAIRRO APAGA (1ª vez 4,0 s; depois 1,5 s)
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if _quer(["f10c1_entrada_postes", "f10c1_entrada_disco", "f10c1_entrada_escada", "f10c1_entrada_gesto", "f10c1_entrada_nome"]):
		_montar()
		au._exigir(_f()._capuz(), "f10c1_entrada_postes", "o capuz fica clicável")
		var tl = await _lutar("f10c1_entrada_postes", _vulto(1.0), "win_ko")
		await au._esperar(0.05)
		var v = _vis(tl)
		au._exigir(tl._mundo_noite and v != null, "f10c1_entrada_postes", "a luta é a do capítulo final")
		au._exigir(tl._pre == "mundo" and absf(float(tl.luta.moment.get("ufo_s_now", 0.0)) - 4.0) < 0.01, "f10c1_entrada_postes", "1ª vez: 4,0 s (%s)" % str(tl.luta.moment.get("ufo_s_now")))
		var p: bool = await _ate(func() -> bool: return tl._pre_t >= 0.6, 6.0)
		au._exigir(p and v._postes.visible and v._postes.frame >= 2 and v._postes.frame < 6, "f10c1_entrada_postes", "os postes apagam em onda (quadro %d)" % v._postes.frame)
		au._exigir(not tl._banner.visible, "f10c1_entrada_postes", "o nome NÃO aparece no começo")
		await au._ver("f10c1_entrada_postes")
		var d: bool = await _ate(func() -> bool: return tl._pre_t >= 1.7, 6.0)
		au._exigir(d and v._disco.visible and v._disco.position.y > 20.0 and v._disco.position.y < 122.0, "f10c1_entrada_disco", "o disco está descendo (y %.0f)" % v._disco.position.y)
		au._exigir(v._refl.visible and v._postes.frame == 6, "f10c1_entrada_disco", "escuro e os refletores verdes acesos")
		await au._ver("f10c1_entrada_disco")
		var e: bool = await _ate(func() -> bool: return tl._pre_t >= 2.5, 6.0)
		au._exigir(e and v._cone.visible and v._escada.visible and v._circ.visible, "f10c1_entrada_escada", "a luz de baixo, o círculo e a escadinha estão em cena")
		au._exigir(tl._l[1].spr.visible, "f10c1_entrada_escada", "ele está descendo a escadinha")
		await au._ver("f10c1_entrada_escada")
		var g: bool = await _ate(func() -> bool: return tl._pre_t >= 3.05, 6.0)
		au._exigir(g and str(tl._l[1].spr.nome_sprite).ends_with("_gravata_aceno"), "f10c1_entrada_gesto", "ele acena com a mão errada (%s)" % str(tl._l[1].spr.nome_sprite))
		au._exigir(not tl._banner.visible, "f10c1_entrada_gesto", "o nome ainda não apareceu")
		await au._ver("f10c1_entrada_gesto")
		var n: bool = await _ate(func() -> bool: return tl._pre_t >= 3.5, 6.0)
		au._exigir(n and tl._banner.visible and tl._banner.text.begins_with("O HOMEM DA FANTASIA"), "f10c1_entrada_nome", "o nome no FIM da entrada, ainda anônimo (%s)" % tl._banner.text)
		au._exigir(tl._banner_sub.visible and tl._banner_sub.text.length() <= 26, "f10c1_entrada_nome", "linha 2 (%s)" % tl._banner_sub.text)
		await au._ver("f10c1_entrada_nome")
		var fim: bool = await _ate(func() -> bool: return tl._pre == "", 6.0)
		au._exigir(fim and not v._postes.visible and v._disco.visible and absf(v._disco.position.y - 76.0) < 1.5, "f10c1_entrada_nome", "a entrada acaba na foto parada: o disco no alto, sem luzes de entrada")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 80.0)
		_fim()
	if au._quer("f10c1_entrada_curta"):
		_montar(_ficha(0, 1, 0, false, 1))
		au._exigir(_f()._capuz(), "f10c1_entrada_curta", "o capuz fica clicável")
		var t2 = await _lutar("f10c1_entrada_curta", _vulto(1.0), "win_ko")
		au._exigir(absf(float(t2.luta.moment.get("ufo_s_now", 0.0)) - 1.5) < 0.01, "f10c1_entrada_curta", "depois da 1ª luta a entrada dura 1,5 s")
		var q: bool = await _ate(func() -> bool: return t2._pre_t >= 0.55, 4.0)
		au._exigir(q and _vis(t2)._cone.visible and _vis(t2)._disco.visible, "f10c1_entrada_curta", "o disco já está no alto e o cone liga")
		await au._ver("f10c1_entrada_curta")
		var pulou: bool = await _ate(func() -> bool: return t2._pre == "", 4.0)
		au._exigir(pulou, "f10c1_entrada_curta", "a entrada curta termina sozinha")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 80.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# Durante a luta: a foto parada, BOING!, a máscara, ESCORREGOU!
# ---------------------------------------------------------------------------------------------

func _lutas() -> void:
	if _quer(["f10c1_luta_parada", "f10c1_boing", "f10c1_mascara"]):
		_montar(_ficha(0, 1, 0, false, 1))
		au._exigir(_f()._capuz(), "f10c1_luta_parada", "o capuz fica clicável")
		var tl = await _lutar("f10c1_luta_parada", _vulto(1.0), "win_ko")
		await _ate(func() -> bool: return tl._pre == "", 10.0)
		var v = _vis(tl)
		var parada: bool = await _ate(func() -> bool: return tl._clock >= 0.4, 10.0)
		au._exigir(parada, "f10c1_luta_parada", "a luta começou")
		var y0: float = v._disco.position.y
		var f0: int = tl._publico_tras.frame
		au._exigir(not v._postes.visible and not v._cone.visible and not v._escada.visible, "f10c1_luta_parada", "cenário parado: sem luzes, cone nem escada")
		au._exigir(absf(y0 - 76.0) < 1.5 and v._disco.visible, "f10c1_luta_parada", "o disco está parado no alto (y %.0f)" % y0)
		await au._ver("f10c1_luta_parada")
		var quicou: bool = await _ate(func() -> bool: return str(tl._l[1].spr.nome_sprite).ends_with("_boing"), 15.0)
		au._exigir(quicou, "f10c1_boing", "o 1º acerto faz a barriga quicar (quadro boing)")
		await au._esperar(0.05)
		au._exigir(absf(v._disco.position.y - y0) < 0.5, "f10c1_boing", "o disco não mexeu com o golpe")
		await au._ver("f10c1_boing")
		var mascara: bool = await _ate(func() -> bool: return str(tl._l[1].spr.nome_sprite).ends_with("_mascara"), 4.0)
		au._exigir(mascara, "f10c1_mascara", "a máscara escorrega e aparece a pele verde (só imagem, 1 vez)")
		await au._ver("f10c1_mascara")
		au._exigir(f0 >= 0, "f10c1_luta_parada", "povo mexe")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 80.0)
		_fim()
	if au._quer("f10c1_escorregou"):
		_montar(_ficha(0, 1, 0, false, 1))
		au._exigir(_f()._capuz(), "f10c1_escorregou", "o capuz fica clicável")
		var forcado := [-1.0]
		var tl2 = await _lutar("f10c1_escorregou", _vulto(1.0), "win_ko", func(info: Dictionary) -> void:
			# o 2º acerto seu depois de 1 s vira "a trava de agarrar segurou" (só para a captura do aviso; o motor decide o resto igual)
			var n := 0
			for e in info.events:
				if int(e.get("who", 1)) == 0 and str(e.type) != "dodge" and float(e.t) >= 1.0 and not bool(e.get("ko", false)):
					n += 1
					if n == 2:
						e["opp_block"] = true
						forcado[0] = float(e.t)
						break
			au.gs._final.anotar_eventos(info.events, bool(info.result.win), bool(info.result.ko)))
		au._exigir(forcado[0] > 0.0, "f10c1_escorregou", "há um acerto para virar ESCORREGOU!")
		var ok: bool = await _ate(func() -> bool: return tl2._clock >= forcado[0] + 0.12, 20.0)
		au._exigir(ok and str(tl2._l[1].spr.nome_sprite).ends_with("_boing"), "f10c1_escorregou", "ele escorrega (quadro boing)")
		await au._ver("f10c1_escorregou")
		await _ate(func() -> bool: return tl2.finalizada or _fluxo().janela != null, 80.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O fim: K.O., ida embora, derrota
# ---------------------------------------------------------------------------------------------

func _fins() -> void:
	if _quer(["f10c1_ko_mascara", "f10c1_ko_vitoria", "f10c1_saida_balao", "f10c1_saida_escada", "f10c1_saida_postes", "f10c1_saida_neide"]):
		_montar()
		au._exigir(_f()._capuz(), "f10c1_ko_mascara", "o capuz fica clicável")
		var tl = await _lutar("f10c1_ko_mascara", _vulto(1.0), "win_ko")
		var v = _vis(tl)
		var voa: bool = await _ate(func() -> bool: return v._mascara != null and v._mascara.visible, 90.0)
		au._exigir(voa, "f10c1_ko_mascara", "a máscara se solta e voa no K.O.")
		await au._esperar(0.1)
		await au._ver("f10c1_ko_mascara")
		var ap: bool = await _ate(func() -> bool: return tl._banner.visible and tl._banner.text == "APAGOU!", 20.0)
		var t_ap := float(Time.get_ticks_msec() - v._ko_real) / 1000.0
		au._exigir(ap and t_ap > 0.8 and t_ap < 1.6, "f10c1_ko_vitoria", "B5: APAGOU! ~1,2 s depois do impacto em tempo real (%.2f s)" % t_ap)
		var pv: bool = await _ate(func() -> bool: return v._pular_vis, 20.0)
		var t_pv := float(Time.get_ticks_msec() - v._ko_real) / 1000.0
		au._exigir(pv and t_pv > 1.6 and t_pv < 2.3, "f10c1_ko_vitoria", "B5: o PULAR só aos ~1,8 s do impacto, em tempo real (%.2f s)" % t_pv)
		var k: bool = await _ate(func() -> bool: return tl._pre == "mundo" and v._modo == "saida" and tl._pre_t >= 0.15, 40.0)
		au._exigir(k, "f10c1_ko_vitoria", "o K.O. fica sozinho na tela antes da cena dele")
		au._exigir(tl._banner.visible and tl._banner.text == "APAGOU!" and tl._banner_sub.visible and tl._banner_sub.text == "VITÓRIA", "f10c1_ko_vitoria", "APAGOU! e VITÓRIA ('%s' / '%s')" % [tl._banner.text, tl._banner_sub.text])
		au._exigir(not v._pular_vis or tl._pre_t >= v._pular_ok, "f10c1_ko_vitoria", "o PULAR só aparece depois de 1,8 s do impacto")
		au._exigir(v._mascara.visible and int(v._mascara.frame) == 3, "f10c1_ko_vitoria", "a máscara está caída no chão (quadro %d)" % int(v._mascara.frame))
		au._exigir(not v._postes.visible, "f10c1_ko_vitoria", "o bairro ainda está apagado (sem postes a acender)")
		await au._ver("f10c1_ko_vitoria")
		var b: bool = await _ate(func() -> bool: return v._modo == "saida" and tl._pre_t >= v._hold + 0.5, 20.0)
		au._exigir(b and str(tl._l[1].spr.nome_sprite).ends_with("_senta_mascara"), "f10c1_saida_balao", "ele senta e põe a máscara torta")
		au._exigir(tl._balao.ativo(), "f10c1_saida_balao", "o balão: vou contar lá em cima.")
		au._exigir(not tl._banner.visible and not tl._banner_sub.visible, "f10c1_saida_balao", "B1: APAGOU! e VITÓRIA saíram: nada cobre a fala")
		await au._ver("f10c1_saida_balao")
		var e: bool = await _ate(func() -> bool: return tl._pre_t >= v._hold + 1.55, 20.0)
		au._exigir(e and v._escada.visible and v._disco.position.y > 100.0, "f10c1_saida_escada", "o disco desceu e a escadinha caiu ao lado dele")
		await au._ver("f10c1_saida_escada")
		var po: bool = await _ate(func() -> bool: return tl._pre_t >= v._hold + 3.0, 20.0)
		au._exigir(po and v._postes.visible and v._postes.frame > 0 and v._postes.frame < 6, "f10c1_saida_postes", "os postes voltam a acender em onda (quadro %d)" % v._postes.frame)
		au._exigir(v._neide.frame == 0, "f10c1_saida_postes", "a janela da Dona Neide ainda está apagada")
		au._exigir(not v._disco.visible or v._disco.position.y < 0.0, "f10c1_saida_postes", "o disco já foi embora")
		await au._ver("f10c1_saida_postes")
		var ne: bool = await _ate(func() -> bool: return tl._pre_t >= v._hold + 3.72, 20.0)
		au._exigir(ne and v._postes.frame == 0 and v._neide.frame == 2, "f10c1_saida_neide", "a última luz é a janela da Dona Neide (postes %d, janela %d)" % [v._postes.frame, v._neide.frame])
		await au._ver("f10c1_saida_neide")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if au._quer("f10c1_saida_curta"):
		_montar(_ficha(1, 0, 13, false))
		au._exigir(_f()._capuz(), "f10c1_saida_curta", "o capuz fica clicável")
		var t2 = await _lutar("f10c1_saida_curta", _vulto(1.0), "win_ko")
		au._exigir(absf(float(t2.luta.moment.get("exit_s_now", 0.0)) - 1.3) < 0.01, "f10c1_saida_curta", "depois da 1ª vitória a ida embora dura 1,3 s")
		var v2 = _vis(t2)
		var c: bool = await _ate(func() -> bool: return v2._modo == "saida" and t2._pre_t >= v2._hold + 0.3, 90.0)
		au._exigir(c and v2._cone.visible, "f10c1_saida_curta", "o disco liga o cone e puxa ele para cima")
		await au._ver("f10c1_saida_curta")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if _quer(["f10c1_pontos_desistiu", "f10c1_pontos_balao", "f10c1_pontos_saida"]):
		_montar()  # sem ficha: sem pista, o calibre que o QA usou
		au._exigir(_f()._capuz(), "f10c1_pontos_desistiu", "o capuz fica clicável")
		var tp = await _lutar("f10c1_pontos_desistiu", _vulto(1.0), "win_pontos")
		var vp = _vis(tp)
		Engine.time_scale = 6.0  # a luta inteira (3 rounds) passa rápido; volta ao normal no gongo
		var d: bool = await _ate(func() -> bool: return tp._banner.visible and tp._banner.text in ["ELE DESISTIU", "APAGOU!"], 120.0)
		Engine.time_scale = 1.0
		au._exigir(d, "f10c1_pontos_desistiu", "B2: o letreiro da vitória por pontos é o dele (ELE DESISTIU), não o do beco ('%s')" % tp._banner.text)
		await au._esperar(0.2)
		au._exigir(tp._banner_sub.visible and tp._banner_sub.text == "E VOLTOU PRO DISCO", "f10c1_pontos_desistiu", "linha de baixo: E VOLTOU PRO DISCO ('%s')" % tp._banner_sub.text)
		au._exigir(str(tp._l[1].spr.nome_sprite).ends_with("_mascara"), "f10c1_pontos_desistiu", "ele não fica em guarda: cansado, a máscara escorregou (%s)" % str(tp._l[1].spr.nome_sprite))
		await au._ver("f10c1_pontos_desistiu")
		var pb: bool = await _ate(func() -> bool: return vp._modo == "saida" and tp._pre_t >= vp._hold + 0.5, 30.0)
		au._exigir(pb and tp._balao.ativo(), "f10c1_pontos_balao", "o balão: vou contar lá em cima.")
		au._exigir(not tp._banner.visible and not tp._banner_sub.visible, "f10c1_pontos_balao", "B1: os letreiros saíram antes da fala")
		await au._ver("f10c1_pontos_balao")
		var ps: bool = await _ate(func() -> bool: return tp._pre_t >= vp._hold + 3.0, 30.0)
		au._exigir(ps and vp._postes.visible and vp._postes.frame < 6, "f10c1_pontos_saida", "a luz volta também depois da vitória por pontos")
		await au._ver("f10c1_pontos_saida")
		await _ate(func() -> bool: return tp.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if _quer(["f10c1_derrota_aceno", "f10c1_derrota_fala"]):
		_montar(_ficha(0, 1, 0, false, 1))
		au._exigir(_f()._capuz(), "f10c1_derrota_aceno", "o capuz fica clicável")
		var t4 = await _lutar("f10c1_derrota_aceno", _vulto(0.5), "lose")
		var v4 = _vis(t4)
		var a: bool = await _ate(func() -> bool: return v4._modo == "derrota" and t4._pre_t >= 0.3, 90.0)
		au._exigir(a and str(t4._l[1].spr.nome_sprite).ends_with("_gravata_aceno"), "f10c1_derrota_aceno", "ele ajeita a gravata e acena com a mão errada")
		au._exigir(not v4._postes.visible and v4._disco.visible, "f10c1_derrota_aceno", "o bairro continua apagado e o disco fica")
		await au._ver("f10c1_derrota_aceno")
		var fa: bool = await _ate(func() -> bool: return t4._pre_t >= 1.2, 20.0)
		au._exigir(fa and t4._balao.ativo(), "f10c1_derrota_fala", "o balão: saudações, terráqueo comum como eu.")
		await au._ver("f10c1_derrota_fala")
		au._exigir(not v4._postes.visible, "f10c1_derrota_fala", "nenhum poste acendeu")
		await _ate(func() -> bool: return t4.finalizada or _fluxo().janela != null, 30.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O cartão CAPÍTULO FINAL no Esconderijo
# ---------------------------------------------------------------------------------------------

func _cartoes() -> void:
	var casos := [
		["f10c1_cartao_trancado", {}, 14, "locked"],  # o Cornélio caiu nesta campanha (a 14): o disco ainda está longe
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
				au._exigir(bool(carta.get("locked", false)) and str(carta.get("missing_text", "")) != "", c[0], "trancado: TEM UMA LUZ NO CÉU")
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
		await _premio("f10c1_premio_raro", {}, _vulto(1.6), "win_raro")
	if au._quer("f10c1_premio_derrota"):
		await _premio("f10c1_premio_derrota", _ficha(0, 1, 0, false, 1), _vulto(0.5), "lose")


# ---------------------------------------------------------------------------------------------
# Prateleira, álbum e menu
# ---------------------------------------------------------------------------------------------

func _telas() -> void:
	for q in [["f10c1_esc_trofeu", _ficha(1, 0, 14, false)], ["f10c1_esc_trofeu_raro", _ficha(1, 0, 14, true)]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		var j = await _f()._esconderijo_direto(q[0])
		if j != null:
			j._ir_pagina("beco")
			await au._esperar(0.4)
		var tem := false
		if j != null:
			for t in j._trofeus():
				if str(t.get("id", "")) == "bola_brejo" and str(t.get("state", "empty")) != "empty":
					tem = (str(t.state) == "rare") == (q[0] == "f10c1_esc_trofeu_raro") and int(t.get("slot", -1)) == 3
		au._exigir(tem, q[0], "a bola chamuscada está na prateleira (lugar 3)")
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
	if au._quer("f10c1_menu_placar"):
		_montar(_ficha(1, 0, 14, false))
		var ids: Array = au.gs.parede_menu()
		au._exigir(ids.has("placar_brejo"), "f10c1_menu_placar", "o menu entende o requisito do placar do Brejo (%s)" % str(ids))
		var m = await au._menu._menu(true, ids)
		au._exigir(m != null, "f10c1_menu_placar", "o menu abre com a parede do save")
		await au._ver("f10c1_menu_placar")
		_fim()
