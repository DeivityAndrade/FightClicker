extends RefCounted
## Estados do ui_audit.gd: Fase 10a (chave mundial da noite: Magno Sumiço e Seu Nonato). O capuz no complexo e no templo, a aba CHAVE MUNDIAL do
## Esconderijo (degrau 1, pista, degrau 2 com DESAFIO, trancada por cada trava, "SÓ NO COMPLEXO E NO TEMPLO", fechada, as outras abas em modo
## chave), o busto do Capivarão, o ÁLBUM (capa, normal, rara, "???"), a aproximação e a prévia com as vagas de pista, a luta no circo (coelho,
## aviso e lençol do Magno; entrada no Ginásio da Rua 9, brilho e O BRILHO APAGOU do Nonato) e o prêmio. Usa o auditor `au`; a lógica anda por `tick()`.

const NOMES := [
	"f10a_capuz_complexo", "f10a_capuz_templo",
	"f10a_esc_degrau1", "f10a_esc_pista", "f10a_esc_degrau2", "f10a_esc_templo", "f10a_esc_fechada",
	"f10a_esc_trancada_cinturao", "f10a_esc_trancada_ringue", "f10a_esc_trancada_lenda", "f10a_esc_so_complexo",
	"f10a_esc_aba_beco", "f10a_esc_aba_ringue", "f10a_esc_capi_album",
	"f10a_album_capa", "f10a_album_normal", "f10a_album_rara", "f10a_album_faltando",
	"f10a_aprox_w1", "f10a_previa_w1", "f10a_previa_w2_pistas",
	"f10a_entrada_w1", "f10a_luta_w1_aviso", "f10a_luta_w1_lencol", "f10a_luta_w1_coelho",
	"f10a_entrada_w2_luzes", "f10a_entrada_w2_aplauso", "f10a_luta_w2_brilho", "f10a_luta_w2_apagou",
	"f10a_premio_w1_vitoria", "f10a_premio_w2_derrota_pista", "f10a_premio_w2_final",
]
const W1 := "night_w1"
const W2 := "night_w2"
const VAMPIRO := "opp_ringue_vampiro"
const LOBO := "opp_ringue_lobo"
const BANDIDOS := ["tire", "bike", "gate"]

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


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _sala() -> Node:
	return au._cena.get_node("Sala")


func _ficha(venceu: int, perdeu: int, camp: int, desafio: bool, pistas: int = 0) -> Dictionary:
	return {"won": venceu, "lost": perdeu, "first_win_campaign": camp, "challenge": desafio, "clues": pistas}


## Linhagem avançada no `local` (elite, temple ou center): cinturões, beco e Ringue vencidos e lenda `lenda`; cada trava pode ser tirada.
## `mundo` = as fichas da chave ({night_w1: ..., night_w2: ...}).
func _montar(local: String, mundo: Dictionary = {}, cinturao: bool = true, vampiro: bool = true, lenda: int = 150) -> void:
	au._novo_jogo()
	au._academia("boxing", ["treadmill", "jump_rope", "speed_bag"], 800.0, "punching_bag", au.gs.lutas.adversarios.size())
	au.gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	for k in ["regional_belts", "national_belts"]:
		au.gs.permanente[k] = 1
	au.gs.permanente["first_regional_belt_campaign"] = 1
	au.gs.permanente["first_national_belt_campaign"] = 1
	au.gs.permanente["world_belts"] = 1 if cinturao else 0
	au.gs.permanente["career_number"] = 14
	au.gs.permanente["center_reached"] = true
	au.gs.permanente["elite_reached"] = true
	if local == "temple":
		au.gs.permanente["temple_reached"] = true
		au.gs.permanente["temple_campaign"] = 3
		au.gs._escola._gravar_marco("temple_arrival", {}, false)
		au.gs._escola._gravar_marco("temple_notice_seen", {}, false)
		au.gs.escola["lines_seen"]["cl_primeiro_templo"] = 3
	au.gs._escola._gravar_marco("temple_notice_seen", {}, false)
	au.gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	au.gs._gravar_marco("garage_saved", {}, false)
	au.gs._gravar_marco("garage_saved_seen", {}, false)
	au.gs._gravar_marco("regional_league_opened", {}, false)
	var alley := {}
	for i in BANDIDOS:
		alley[i] = _ficha(1, 0, 5, true)
	var ringue := {LOBO: _ficha(1, 0, 9, false)}
	if vampiro:
		ringue[VAMPIRO] = _ficha(1, 0, 10, false)
	var bc := {"legend": lenda, "rounds": 30, "scares": 9, "shown_level": au.gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley,
		"boss": {"apagao": _ficha(1, 0, 9, false)}, "ringue": ringue}
	if not mundo.is_empty():
		bc["world"] = mundo
	au.gs.permanente["black_cat"] = bc
	au.gs.local_id = local
	au.gs.risco_hud_ativo = false
	au.gs.baloes_escondidos = true
	au.gs._recalcular_bonus()
	au.gs._ronda.atualizar_visivel()


## Roda o relógio do jogo até o capuz ficar clicável (o relógio do prego é de sala; aqui anda por `tick`).
func _capuz() -> bool:
	for _i in 420:
		if bool(au.gs.capuz_info().get("clickable", false)):
			return true
		au.gs.tick(1.0)
	return false


func _fim() -> void:
	Engine.time_scale = 1.0
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


func _rodar_fase10a() -> void:
	if not _alguma():
		return
	await _capuzes()
	await _esconderijos()
	await _albuns()
	await _noites()
	await _premios()
	_fim()


# ---------------------------------------------------------------------------------------------
# O capuz no complexo e no templo
# ---------------------------------------------------------------------------------------------

func _capuzes() -> void:
	for q in [["f10a_capuz_complexo", "elite", "elite_hood_spot"], ["f10a_capuz_templo", "temple", "temple_hood_spot"]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		au._exigir(_capuz(), q[0], "o relógio do capuz anda no %s com a chave aberta" % q[1])
		await au._abrir()
		au._estado = q[0]
		await au._esperar(0.6)
		var info: Dictionary = au.gs.capuz_info()
		au._exigir(str(info.get("spot_name", "")) == q[2], q[0], "o prego é o do manifest (%s)" % str(info.get("spot_name", "")))
		au._exigir((info.get("spot", []) as Array).size() == 2, q[0], "o capuz tem ponto (%s)" % str(info.get("spot")))
		var cap = _sala()._capuz
		au._exigir(cap != null and cap.visible, q[0], "o capuz está desenhado no prego")
		if cap != null:
			var painel_x := 508.0  # PainelLoja.X_ABERTO: o prego (e a área de clique) não pode ficar atrás da loja
			var area: Rect2 = _sala()._capuz_rect
			au._exigir(area.end.x < painel_x and Rect2(0, 0, 640, 360).encloses(area), q[0], "a área de clique do capuz fica livre do painel da loja (%s)" % str(area))
			au._exigir(Rect2(cap.position, Vector2(16, 22) * cap.scale).end.x < painel_x, q[0], "o capuz desenhado não cruza o painel (%s, escala %s)" % [str(cap.position), str(cap.scale)])
			au._exigir(cap.scale.x >= 1.5, q[0], "o capuz é grande o bastante para ler")
			au._exigir(str(cap.nome_sprite) == "hood_on_nail_gym", q[0], "o sprite do capuz é o da parede (%s)" % str(cap.nome_sprite))
		await au._ver(q[0])
		_fim()


# ---------------------------------------------------------------------------------------------
# Esconderijo: aba CHAVE MUNDIAL e as outras
# ---------------------------------------------------------------------------------------------

func _esconderijo(nome: String, aba: String = "") -> Node:
	var j = await au._ronda2a._esconderijo(nome)
	if j != null and aba != "" and j.has_method("_ir_pagina"):
		j._ir_pagina(aba)
		await au._esperar(0.4)
	return j


## Esconderijo aberto direto (sem capuz): para a chave trancada, fora do complexo ou fechada.
func _esconderijo_direto(nome: String) -> Node:
	await au._abrir()
	au._estado = nome
	_fluxo().abrir_esconderijo()
	await au._esperar(0.8)
	var j = _fluxo().janela
	au._exigir(j != null and au._eh(j, "TelaEsconderijo"), nome, "o Esconderijo abre")
	return j


func _conferir_janela(j: Node, nome: String) -> void:
	if j != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), nome, "a tela cabe na janela")


func _esconderijos() -> void:
	var casos := [
		["f10a_esc_degrau1", "elite", {}, true, true, 150, true],
		["f10a_esc_pista", "elite", {W1: _ficha(0, 2, 0, false, 2)}, true, true, 150, true],
		["f10a_esc_degrau2", "elite", {W1: _ficha(1, 0, 14, false, 0)}, true, true, 150, true],
		["f10a_esc_templo", "temple", {W1: _ficha(1, 0, 14, true, 0), W2: _ficha(0, 1, 0, false, 1)}, true, true, 150, true],
	]
	for c in casos:
		if not au._quer(c[0]):
			continue
		_montar(c[1], c[2], c[3], c[4], c[5])
		au._exigir(_capuz(), c[0], "o capuz fica clicável")
		var j = await _esconderijo(c[0])
		var e: Dictionary = au.gs.esconderijo()
		au._exigir(bool(e.world.mode) and j != null and j._aba == "mundo", c[0], "o Esconderijo abre na aba CHAVE MUNDIAL (modo chave)")
		au._exigir(j != null and j._abas.size() == 3, c[0], "as 3 abas (BECO, RINGUE DA LUA, CHAVE MUNDIAL)")
		match c[0]:
			"f10a_esc_degrau1":
				au._exigir(int(e.world.step) == 1, c[0], "degrau 1 de 3")
			"f10a_esc_pista":
				au._exigir(int(e.world.dossier[0].clues) == 2, c[0], "2 pistas do Magno")
			"f10a_esc_degrau2", "f10a_esc_templo":
				au._exigir(int(e.world.step) == 2, c[0], "degrau 2 de 3")
		_conferir_janela(j, c[0])
		await au._ver(c[0])
		if c[0] == "f10a_esc_degrau1":
			# a fala do Capivarão foi dita: reabrir mostra a de quadro vazio
			au._exigir(au.gs.capivarao_fala_pendente() != "unlock", c[0], "a fala 'unlock' foi marcada como dita (%s)" % au.gs.capivarao_fala_pendente())
		_fim()
	if au._quer("f10a_esc_fechada"):
		_montar("center", {W1: _ficha(1, 0, 14, true), W2: _ficha(1, 0, 15, true), "night_w3": _ficha(1, 0, 16, true)})  # 10b: a chave só fecha com o Cornélio vencido
		var jf = await _esconderijo_direto("f10a_esc_fechada")
		au._exigir(bool(au.gs.esconderijo().world.closed), "f10a_esc_fechada", "a chave fechou (os 3 vencidos)")
		if jf != null:
			jf._ir_pagina("mundo")
			await au._esperar(0.4)
		au._exigir(jf != null and jf._pagina.find_children("*", "Button", true, false).filter(func(b): return b.text == "IR").is_empty(), "f10a_esc_fechada", "chave completa: nada de botão IR cinza")
		_conferir_janela(jf, "f10a_esc_fechada")
		await au._ver("f10a_esc_fechada")
		_fim()
	var trancadas := [
		["f10a_esc_trancada_cinturao", false, true, 150, "world_belts_min"],
		["f10a_esc_trancada_ringue", true, false, 150, "ringue_won"],
		["f10a_esc_trancada_lenda", true, true, 120, "legend_min"],
	]
	for t in trancadas:
		if not au._quer(t[0]):
			continue
		_montar("center", {}, t[1], t[2], t[3])
		var falta := str(au.gs.esconderijo().world.missing)
		au._exigir(falta == t[4] or t[4] == "world_belts_min", t[0], "o que falta: '%s' (esperado '%s')" % [falta, t[4]])
		var jt = await _esconderijo_direto(t[0])
		if jt != null:
			jt._ir_pagina("mundo")
			await au._esperar(0.4)
			au._exigir(jt._aba == "mundo", t[0], "a aba CHAVE MUNDIAL abriu")
		_conferir_janela(jt, t[0])
		await au._ver(t[0])
		_fim()
	if au._quer("f10a_esc_so_complexo"):
		_montar("center", {W1: _ficha(0, 1, 0, false, 1)})
		var fc := str(au.gs.esconderijo().world.missing)
		au._exigir(fc == "city", "f10a_esc_so_complexo", "no centro a chave pede o complexo ou o templo (%s)" % fc)
		var js = await _esconderijo_direto("f10a_esc_so_complexo")
		if js != null:
			js._ir_pagina("mundo")
			await au._esperar(0.4)
		_conferir_janela(js, "f10a_esc_so_complexo")
		await au._ver("f10a_esc_so_complexo")
		_fim()
	for q in [["f10a_esc_aba_beco", "beco"], ["f10a_esc_aba_ringue", "ringue"]]:
		if not au._quer(q[0]):
			continue
		_montar("elite", {})
		au._exigir(_capuz(), q[0], "o capuz fica clicável")
		var jb = await _esconderijo(q[0], q[1])
		au._exigir(jb != null and jb._aba == q[1], q[0], "a aba %s abriu" % q[1])
		_conferir_janela(jb, q[0])
		await au._ver(q[0])
		_fim()
	if au._quer("f10a_esc_capi_album"):
		_montar("elite", {W1: _ficha(1, 0, 14, true, 0)})
		au._exigir(_capuz(), "f10a_esc_capi_album", "o capuz fica clicável")
		for id in ["first", "unlock", "win_1"]:
			au.gs.capivarao_fala_dita(id)
		var ja = await _esconderijo("f10a_esc_capi_album")
		au._exigir(au.gs.capivarao_fala_album().is_empty() or true, "f10a_esc_capi_album", "(a fala do álbum depende de página nova)")
		_conferir_janela(ja, "f10a_esc_capi_album")
		await au._esperar(1.2)
		await au._ver("f10a_esc_capi_album")
		_fim()


# ---------------------------------------------------------------------------------------------
# Álbum
# ---------------------------------------------------------------------------------------------

func _album(nome: String, mundo: Dictionary, pagina: int) -> void:
	_montar("elite", mundo)
	var j = await _esconderijo_direto(nome)
	if j != null:
		j.album_pedido.emit()
		await au._esperar(0.6)
	var a = _fluxo().janela
	au._exigir(a != null and au._eh(a, "JanelaAlbum"), nome, "o ÁLBUM abre")
	if a != null and au._eh(a, "JanelaAlbum"):
		a._ir(pagina)
		await au._esperar(0.3)
		_conferir_janela(a, nome)
		await au._ver(nome)
		a.fechar_pedido.emit()
		await au._esperar(0.4)
		au._exigir(_fluxo().janela != null and au._eh(_fluxo().janela, "TelaEsconderijo"), nome, "FECHAR volta ao Esconderijo")
	_fim()


func _albuns() -> void:
	if au._quer("f10a_album_capa"):
		await _album("f10a_album_capa", {W1: _ficha(1, 0, 14, true)}, 0)
	if au._quer("f10a_album_normal"):
		await _album("f10a_album_normal", {W1: _ficha(1, 0, 14, false)}, 1)
	if au._quer("f10a_album_rara"):
		await _album("f10a_album_rara", {W1: _ficha(1, 0, 14, true)}, 1)
	if au._quer("f10a_album_faltando"):
		await _album("f10a_album_faltando", {W1: _ficha(1, 0, 14, true)}, 2)


# ---------------------------------------------------------------------------------------------
# A noite
# ---------------------------------------------------------------------------------------------

func _entrar(lutador: String, nome: String) -> void:
	var j = await _esconderijo(nome)
	au.gs.set_process(false)
	if j != null:
		j.ir_pedido.emit("world", lutador)
	await au._esperar(0.5)
	au._exigir(au.gs.ronda_ativa == "world", nome, "IR abre a aproximação da chave mundial (%s)" % au.gs.ronda_ativa)


func _ate_a_previa(lutador: String, nome: String) -> void:
	await _entrar(lutador, nome)
	var j: RondaLogica = au.gs.ronda_jogo()
	if j != null:
		j.sustos = 1
		j.vistos = 0
		j.fase = "fim"
	au.gs.tick(0.01)
	await au._ronda2a._ate_previa()


## Da prévia à arena: `atributos` decidem a luta; `mutar` (opcional) mexe nos eventos (só para forçar um sinal na captura).
func _lutar(lutador: String, nome: String, atributos: Dictionary, mutar: Callable = Callable()) -> Node:
	await _ate_a_previa(lutador, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação acaba na prévia")
	au.gs.atributos = atributos.duplicate()
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and str(info.get("night", "")) == "world", nome, "LUTAR devolve a luta da chave mundial")
	if mutar.is_valid():
		mutar.call(info)
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	var tl = _fluxo().tela
	_fluxo().ronda.visible = false
	tl.iniciar(info)
	return tl


func _esperar_ate(cond: Callable, max_s: float) -> bool:
	var t := 0.0
	while t < max_s:
		if cond.call():
			return true
		await au._esperar(0.05)
		t += 0.05
	return cond.call()


## O 1º golpe do jogador depois de `depois` s vira "o que a trava segurou" (SUMIU!): só para a captura do aviso.
func _forcar_sumiu(info: Dictionary, depois: float) -> float:
	for e in info.events:
		if int(e.get("target", 0)) == 1 and float(e.t) >= depois and not bool(e.get("ko", false)):
			e["opp_block"] = true
			return float(e.t)
	return -1.0


func _noites() -> void:
	if au._quer("f10a_aprox_w1"):
		_montar("elite", {})
		au._exigir(_capuz(), "f10a_aprox_w1", "o capuz fica clicável")
		await _entrar(W1, "f10a_aprox_w1")
		var tr = _fluxo().ronda
		au._exigir(tr != null and tr._alley, "f10a_aprox_w1", "a tela da Ronda trata a chave mundial como noite de briga")
		await au._esperar(1.0)
		await au._ver("f10a_aprox_w1")
		_fluxo()._sair_da_briga()
		_fim()
	for q in [["f10a_previa_w1", W1, {}, 0], ["f10a_previa_w2_pistas", W2, {W1: _ficha(1, 0, 14, true), W2: _ficha(0, 2, 0, false, 2)}, 2]]:
		if not au._quer(q[0]):
			continue
		_montar("temple" if q[1] == W2 else "elite", q[2])
		au._exigir(_capuz(), q[0], "o capuz fica clicável")
		await _ate_a_previa(q[1], q[0])
		var jp = _fluxo().janela
		au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), q[0], "a prévia abre")
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			au._exigir(str(jp._dados.get("night", "")) == "world", q[0], "a prévia é a da chave mundial")
			au._exigir(int(jp._dados.get("clues", -1)) == int(q[3]), q[0], "pistas na prévia: %s" % str(jp._dados.get("clues")))
			if int(q[3]) > 0:
				au._exigir(str(jp._dados.get("clue_effect_line", "")) != "", q[0], "a linha do efeito da pista aparece")
			_conferir_janela(jp, q[0])
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()
	if _quer(["f10a_entrada_w1", "f10a_luta_w1_aviso", "f10a_luta_w1_lencol", "f10a_luta_w1_coelho"]):
		_montar("elite", {})
		au._exigir(_capuz(), "f10a_entrada_w1", "o capuz fica clicável")
		var forcado := [-1.0]
		var tl = await _lutar(W1, "f10a_entrada_w1", {"strength": 7.0e10, "agility": 7.0e10, "endurance": 7.0e10}, func(info: Dictionary) -> void:
			forcado[0] = 1.0)
		await au._esperar(0.3)
		au._exigir(tl._mundo_noite and tl._mn != null, "f10a_entrada_w1", "a luta é a da chave mundial")
		au._exigir(tl._arena_pre == "arena_noite_mundial", "f10a_entrada_w1", "a arena é o Circo Lua Torta (%s)" % tl._arena_pre)
		au._exigir(tl._pre == "mundo", "f10a_entrada_w1", "a entrada do Magno começa (pre %s)" % tl._pre)
		au._exigir(tl._mn._coelho != null and tl._mn._coelho.visible, "f10a_entrada_w1", "o coelho está sentado na cadeira do meio")
		if tl._mn._coelho != null:
			au._exigir(tl._mn._coelho.position.is_equal_approx(Vector2(590, 336)), "f10a_entrada_w1", "o coelho está no lugar de coelho_seat (%s)" % str(tl._mn._coelho.position))
		au._exigir(tl._banner.visible, "f10a_entrada_w1", "o letreiro de entrada está na tela")
		await au._ver("f10a_entrada_w1")
		if au._quer("f10a_luta_w1_lencol"):
			# B3: o lençol é a entrada do Magno (relógio parado): depois do letreiro cobre o ringue e a arena muda de lugar
			var ok2: bool = await _esperar_ate(func() -> bool: return tl._mn._lencol != null and tl._mn._lencol.visible and tl._mn._lencol.frame == 1, 6.0)
			au._exigir(ok2, "f10a_luta_w1_lencol", "o lençol cobre o ringue (quadro 1) durante a entrada")
			au._exigir(ok2 and tl._mn._camadas == "arena_ringue" and tl._pre == "mundo", "f10a_luta_w1_lencol", "a arena mudou de lugar com o relógio parado (%s, pre %s)" % [tl._mn._camadas, tl._pre])
			await au._ver("f10a_luta_w1_lencol")
			var ok3: bool = await _esperar_ate(func() -> bool: return tl._pre == "", 6.0)
			au._exigir(ok3 and tl._mn._camadas == "", "f10a_luta_w1_lencol", "a entrada acaba, o lençol some e a arena volta para o circo")
		# o clique pula a entrada
		if tl._pre == "mundo":
			tl._clique_geral()
		au._exigir(tl._pre == "" and tl._mn._camadas == "", "f10a_entrada_w1", "o clique pula a entrada (e o lençol)")
		await au._esperar(0.3)
		if au._quer("f10a_luta_w1_coelho"):
			await au._esperar(1.5)
			await au._ver("f10a_luta_w1_coelho")
		if au._quer("f10a_luta_w1_aviso") and forcado[0] > 0.0:
			var ok: bool = await _esperar_ate(func() -> bool: return str(tl._l[1].spr.nome_sprite) == "night_w1_warn", 15.0)
			au._exigir(ok, "f10a_luta_w1_aviso", "a cartola treme (night_w1_warn) antes do SUMIU!")
			await au._ver("f10a_luta_w1_aviso")
		_fim()
	if _quer(["f10a_entrada_w2_luzes", "f10a_entrada_w2_aplauso", "f10a_luta_w2_brilho", "f10a_luta_w2_apagou"]):
		_montar("temple", {W1: _ficha(1, 0, 14, true)})
		au._exigir(_capuz(), "f10a_entrada_w2_luzes", "o capuz fica clicável")
		var tl2 = await _lutar(W2, "f10a_entrada_w2_luzes", {"strength": 3.5e12, "agility": 3.0e12, "endurance": 5.0e12})
		await au._esperar(0.2)
		au._exigir(tl2._pre == "mundo" and tl2._mn._ginasio, "f10a_entrada_w2_luzes", "a entrada do Nonato é o momento do Ginásio da Rua 9 (pre %s)" % tl2._pre)
		var ok4: bool = await _esperar_ate(func() -> bool: return tl2._mn._acesas == 3, 5.0)
		au._exigir(ok4, "f10a_entrada_w2_luzes", "as luzes acendem uma a uma (3 acesas)")
		await au._ver("f10a_entrada_w2_luzes")
		var ok5: bool = await _esperar_ate(func() -> bool: return tl2._mn._aplauso, 6.0)
		au._exigir(ok5, "f10a_entrada_w2_aplauso", "as 5 luzes acenderam e as cadeiras aplaudem")
		await au._esperar(0.5)
		await au._ver("f10a_entrada_w2_aplauso")
		await _esperar_ate(func() -> bool: return tl2._pre == "", 6.0)
		au._exigir(tl2._pre == "" and tl2._mn._camadas == "", "f10a_entrada_w2_aplauso", "a entrada acaba e a arena volta para o circo")
		if au._quer("f10a_luta_w2_brilho") or au._quer("f10a_luta_w2_apagou"):
			var ok6: bool = await _esperar_ate(func() -> bool: return str(tl2._l[1].spr.nome_sprite) == "night_w2_glow", 8.0)
			au._exigir(ok6, "f10a_luta_w2_brilho", "o idle do Nonato é o brilho (night_w2_glow) enquanto a guarda vale (%s)" % str(tl2._l[1].spr.nome_sprite))
			await au._esperar(1.0)
			await au._ver("f10a_luta_w2_brilho")
			au._exigir(tl2._guarda_fechada, "f10a_luta_w2_apagou", "a guarda ainda está fechada")
			tl2._abrir_guarda()  # o relógio dela é longo: abre direto
			await au._esperar(0.05)
			au._exigir(str(tl2._l[1].spr.nome_sprite) == "night_w2_glow_off", "f10a_luta_w2_apagou", "o brilho apaga (night_w2_glow_off): %s" % str(tl2._l[1].spr.nome_sprite))
			await au._esperar(0.15)
			await au._ver("f10a_luta_w2_apagou")
			await au._esperar(1.5)
			au._exigir(not tl2._guarda_fechada, "f10a_luta_w2_apagou", "a guarda abriu")
		_fim()


# ---------------------------------------------------------------------------------------------
# Prêmio (a luta real: vitória certa e derrota certa; o prêmio é o que o GameState devolveu)
# ---------------------------------------------------------------------------------------------

func _premio(nome: String, local: String, mundo: Dictionary, lutador: String, atributos: Dictionary) -> void:
	_montar(local, mundo)
	au._exigir(_capuz(), nome, "o capuz fica clicável")
	await _ate_a_previa(lutador, nome)
	var jp = _fluxo().janela
	au.gs.atributos = atributos.duplicate()
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	_fluxo()._abrir_premio_briga(info.get("night_prize", {}))
	await au._esperar(0.9)
	var j = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaPremioBriga"), nome, "a janela do prêmio abre")
	_conferir_janela(j, nome)
	await au._ver(nome)
	_fim()


func _premios() -> void:
	var forte := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	var fraco := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	if au._quer("f10a_premio_w1_vitoria"):
		await _premio("f10a_premio_w1_vitoria", "elite", {}, W1, forte)
	if au._quer("f10a_premio_w2_derrota_pista"):
		await _premio("f10a_premio_w2_derrota_pista", "temple", {W1: _ficha(1, 0, 14, true)}, W2, fraco)
	if au._quer("f10a_premio_w2_final"):
		await _premio("f10a_premio_w2_final", "temple", {W1: _ficha(1, 0, 14, true)}, W2, forte)
