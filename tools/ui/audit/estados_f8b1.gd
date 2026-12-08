extends RefCounted
## Estados do ui_audit.gd: Fase 8b1 (liga nacional). Primeiro o telão ao vivo da arena nacional (recorte com zoom seguindo os dois,
## selo AO VIVO, replay em crítico e na queda, e a regional SEM telão). Depois HUD da data nacional, prévia dos 4 e do James,
## sinais novos, vitória e fim com o cinturão nacional, cartaz da liga no centro. Usa os ajudantes da 8a1 (au._f8a1).

const ZOOM_BASE := 1.3  # = TelaoAoVivo.ZOOM_BASE (o verificador compila antes dos autoloads: não pode carregar o script da tela)
const NOMES := [
	"f8b1_telao_ao_vivo", "f8b1_telao_replay_critico", "f8b1_telao_replay_queda", "f8b1_telao_so_na_nacional",
	"f8b1_hud_nacional_16", "f8b1_hud_nacional_hoje", "f8b1_hud_mudar", "f8b1_hud_campeao_completa",
	"f8b1_previa_nac1", "f8b1_previa_nac2", "f8b1_previa_james_nada", "f8b1_previa_james_estudou", "f8b1_previa_james_outro", "f8b1_previa_campeao",
	"f8b1_luta_leu_contra", "f8b1_luta_perna_de_pau", "f8b1_luta_campeao_chave",
	"f8b1_vitoria_convite", "f8b1_vitoria_cinturao_nacional", "f8b1_fim_retire_nacional", "f8b1_fim_derrota_campeao",
	"f8b1_cartaz_centro", "f8b1_cartaz_centro_zoom",
]

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _rodar_fase8b1() -> void:
	if not _alguma():
		return
	await _telao()
	await _huds()
	await _previas()
	await _sinais()
	await _fins()
	await _cartaz()


# ---------------------------------------------------------------------------------------------
# Telão ao vivo
# ---------------------------------------------------------------------------------------------

## Abre uma luta no centro contra o nacional `idx`; devolve a TelaLuta com a entrada no ringue já pulada, ou null.
func _luta_nacional(arte: String, idx: int, tat: String, pred: Callable, passiva: int = 1) -> Node:
	var f = au._f8a1
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	var achada: Dictionary = f._buscar(idx, tat, pred)
	if achada.is_empty():
		achada = {"atr": f._atr(f._adv(idx), [1.5, 1.5, 1.5]), "k": 7}
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	au.gs.atributos = achada.atr.duplicate()
	au.gs.definir_tatica(tat)
	await au._abrir()
	au.gs.rng.seed = int(achada.k)
	var fluxo: Node = au._cena.get_node("Fluxo")
	fluxo.abrir_previa()
	await au._esperar(0.3)
	fluxo.janela.lutar_pedido.emit()
	await au._esperar(0.25)
	var tela: Node = fluxo.tela
	await f._pular_pre(tela)
	return tela


func _telao() -> void:
	var pred := func(r: Dictionary) -> bool: return bool(r.win) and bool(r.ko)
	var tela: Node = await _luta_nacional("boxing", 10, "aggressive", pred)
	if tela == null:
		return
	var f = au._f8a1
	var luta: Dictionary = tela.luta
	au._estado = "f8b1_telao_ao_vivo"
	au._exigir(str(luta.arena) == "arena_nacional", au._estado, "a luta contra o Nacional 1 é na arena nacional (%s)" % str(luta.arena))
	var t = tela._telao
	au._exigir(t != null, au._estado, "o telão ao vivo existe na arena nacional")
	if t == null:
		return
	au._exigir(t.get_global_rect().is_equal_approx(Rect2(231, 57, 178, 56)), au._estado, "o vidro do telão está no glass_rect da arte: %s" % au._fmt(t.get_global_rect()))
	# 1) Ao vivo: o recorte segue os dois (o centro fica entre os lutadores, em pé) com o zoom base.
	await f._ir_para(tela, 1.0, 0.3)
	var meio: float = (tela._l[0].spr.position.x + tela._l[1].spr.position.x) / 2.0
	au._exigir(absf(t.centro_atual().x - meio) < 12.0, au._estado, "o recorte segue o meio da luta (centro x %.0f, meio %.0f)" % [t.centro_atual().x, meio])
	au._exigir(absf(t.zoom_atual() - ZOOM_BASE) < 0.15, au._estado, "zoom base (%.2f)" % t.zoom_atual())
	au._exigir(not t.em_replay(), au._estado, "sem replay no meio da luta tranquila")
	if au._quer("f8b1_telao_ao_vivo"):
		await au._ver("f8b1_telao_ao_vivo")
	# 2) Replay no crítico.
	var tc: float = f._t_evento(luta, func(e: Dictionary) -> bool: return str(e.get("kind", "")) == "crit" and int(e.who) == 0)
	if tc < 0.0:
		tc = f._t_evento(luta, func(e: Dictionary) -> bool: return str(e.get("kind", "")) == "crit")
	if au._quer("f8b1_telao_replay_critico"):
		au._estado = "f8b1_telao_replay_critico"
		if tc < 0.0:
			au._problema("AUDIT", "estado " + au._estado, "não achei crítico nesta luta para o replay")
		else:
			tela.set_process(true)
			tela._clock = tc + 0.01
			await au.process_frame
			await au.process_frame
			tela.set_process(false)
			await au._esperar(0.2)
			au._exigir(t.em_replay() and t.zoom_atual() > 1.8, au._estado, "o crítico dispara o replay com zoom (%.2f)" % t.zoom_atual())
			await au._ver("f8b1_telao_replay_critico")
			await au._esperar(0.7)
			au._exigir(not t.em_replay() and t.zoom_atual() < 1.5, au._estado, "o replay dura ~0,5 s e volta (zoom %.2f)" % t.zoom_atual())
	# 3) Replay na queda (K.O.).
	if au._quer("f8b1_telao_replay_queda"):
		au._estado = "f8b1_telao_replay_queda"
		var res: Dictionary = au.gs.luta.result
		tela.set_process(true)
		await f._ir_para(tela, float(res.t_ko) + 1.1, 0.0)
		tela.set_process(true)
		await au._esperar(0.15)
		tela.set_process(false)
		au._exigir(t.em_replay() or t.zoom_atual() > 1.4, au._estado, "a queda também dá replay (zoom %.2f)" % t.zoom_atual())
		await au._ver("f8b1_telao_replay_queda")
	# 4) Fora da arena nacional não há telão.
	if au._quer("f8b1_telao_so_na_nacional"):
		au._estado = "f8b1_telao_so_na_nacional"
		var f2 = au._f8a1
		var a: Dictionary = f2._buscar(6, "aggressive", func(r: Dictionary) -> bool: return bool(r.win))
		var t2: Node = await f2._lutar("boxing", 6, "aggressive", a)
		if t2 != null:
			au._exigir(t2._telao == null, au._estado, "na arena regional não há telão ao vivo")
			au._exigir(str(t2.luta.arena) == "arena_regional", au._estado, "a luta é na arena regional")
			await au._ver("f8b1_telao_so_na_nacional")


# ---------------------------------------------------------------------------------------------
# HUD da data nacional
# ---------------------------------------------------------------------------------------------

func _bloco() -> Node:
	for c in au._cena.find_children("*", "Control", true, false):
		if c.get_script() != null and str(c.get_script().get_global_name()) == "BlocoProxima":
			return c
	return null


func _hud_nac(nome: String, dias: int, idx: int) -> void:
	au._estado = nome
	au._novo_jogo()
	au.gs.indice_escada = idx
	au.gs.risco_hud_ativo = false
	au.gs.local_id = "center"
	au.gs.cinturao = true
	au.gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	au.gs.arte_id = "boxing"
	au.gs._atualizar_traco()
	var spd: float = au.gs._segundos_por_dia()
	au.gs.fight_day = 30
	au.gs.segundos_campanha = float(30 - dias - 1) * spd + 1.0
	au.gs._definir_risco_hud(str(au.gs.proximo_adversario().id), "even")
	await au._abrir()
	var bloco: Node = _bloco()
	au._exigir(bloco != null, nome, "o bloco da próxima luta existe")
	if bloco != null:
		au._exigir(bloco._premio.visible and bloco._premio.text.begins_with("LIGA NACIONAL"), nome, "o HUD mostra o nome da liga nacional abaixo da placa (%s)" % str(bloco._premio.text))
	await au._esperar(0.4)
	await au._ver(nome)


func _huds() -> void:
	if au._quer("f8b1_hud_nacional_16"):
		await _hud_nac("f8b1_hud_nacional_16", 16, 10)
	if au._quer("f8b1_hud_nacional_hoje"):
		await _hud_nac("f8b1_hud_nacional_hoje", 0, 12)
	if au._quer("f8b1_hud_mudar"):
		# Depois do James na academia: o HUD pede a mudança para o centro (a liga nacional espera lá).
		au._novo_jogo()
		au._academia("bjj", ["treadmill", "jump_rope"], 800.0, "punching_bag", 10)
		await au._abrir()
		au._estado = "f8b1_hud_mudar"
		await au._esperar(0.4)
		await au._ver("f8b1_hud_mudar")
	if au._quer("f8b1_hud_campeao_completa"):
		au._novo_jogo()
		au._academia("bjj", ["treadmill", "jump_rope"], 800.0, "punching_bag", au.gs.lutas.adversarios.size())
		au.gs.local_id = "center"
		await au._abrir()
		au._estado = "f8b1_hud_campeao_completa"
		await au._esperar(0.4)
		await au._ver("f8b1_hud_campeao_completa")


# ---------------------------------------------------------------------------------------------
# Prévia: linha da passiva dos 4 e as 3 versões do James
# ---------------------------------------------------------------------------------------------

## Abre a prévia contra `idx` no centro, com a arte/passiva dadas e (opcional) o placar `rival` do James.
func _abrir_previa_nac(arte: String, idx: int, passiva: int, tat: String, rival: Dictionary = {}) -> Node:
	var f = au._f8a1
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	if not rival.is_empty():
		au.gs.escola["rival"] = rival.duplicate()
	au.gs.atributos = f._atr(f._adv(idx), [1.0, 1.0, 1.0])
	au.gs.definir_tatica(tat)
	await au._abrir()
	au._cena.get_node("Fluxo").abrir_previa()
	await au._esperar(0.5)
	return au._cena.get_node("Fluxo").janela


func _conferir_previa_nac(nome: String, j: Node, texto_contem: String = "") -> void:
	au._estado = nome
	var card: Node = j._cartao_adv
	au._exigir(card != null, nome, "a prévia contra o nacional deveria ter o cartão da passiva dele")
	if card == null:
		return
	var r: Rect2 = card.get_global_rect()
	au._exigir(Rect2(0, 0, 640, 360).encloses(r), nome, "o cartão dele cabe na tela: %s" % au._fmt(r))
	au._exigir(r.end.x <= 152.0 + 0.5, nome, "o cartão dele não toca a janela (termina em x %.1f)" % r.end.x)
	au._exigir(str(j._dados.get("opp_passive_name", "")) != "" and str(j._dados.get("opp_passive_line", "")) != "", nome, "a prévia traz o nome e a linha da passiva dele")
	if texto_contem != "":
		var t := str(j._dados.get("opp_passive_hits_text", "")).to_upper()
		au._exigir(t.contains(texto_contem), nome, "a linha de 'atrapalha' diz '%s' (veio '%s')" % [texto_contem, t])


func _previas() -> void:
	var casos := [
		["f8b1_previa_nac1", "boxing", 10, 2, "counter", {}, ""],
		["f8b1_previa_nac2", "muay_thai", 11, 1, "aggressive", {}, ""],
		["f8b1_previa_james_nada", "boxing", 12, 1, "aggressive", {"met": 1, "school_wins": 1, "james_wins": 0}, ""],
		["f8b1_previa_james_estudou", "boxing", 12, 1, "aggressive", {"met": 2, "school_wins": 2, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 1}, "ESTUDOU"],
		["f8b1_previa_james_outro", "bjj", 12, 1, "aggressive", {"met": 2, "school_wins": 2, "james_wins": 0, "last_win_type": "fast_hands", "last_win_campaign": 1}, "MUDOU"],
		["f8b1_previa_campeao", "bjj", 13, 1, "aggressive", {}, ""],
	]
	for c in casos:
		var nome: String = c[0]
		if not au._quer(nome):
			continue
		var j: Node = await _abrir_previa_nac(str(c[1]), int(c[2]), int(c[3]), str(c[4]), c[5])
		_conferir_previa_nac(nome, j, str(c[6]))
		await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# Sinais novos (LEU O CONTRA, PERNA DE PAU, SAIU DA CHAVE)
# ---------------------------------------------------------------------------------------------

func _sinal(nome: String, arte: String, idx: int, passiva: int, tat: String, tipo: String) -> void:
	if not au._quer(nome):
		return
	var f = au._f8a1
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	var achada: Dictionary = f._buscar(idx, tat, func(r: Dictionary) -> bool: return int(r.get("opp_blocks", 0)) >= 1 and bool(r.win))
	if achada.is_empty():
		au._problema("AUDIT", "estado " + nome, "não achei uma luta com a trava segurando (adversário %d, %s)" % [idx, arte])
		return
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	au.gs.atributos = achada.atr.duplicate()
	au.gs.definir_tatica(tat)
	await au._abrir()
	au.gs.rng.seed = int(achada.k)
	var fluxo: Node = au._cena.get_node("Fluxo")
	fluxo.abrir_previa()
	await au._esperar(0.3)
	fluxo.janela.lutar_pedido.emit()
	await au._esperar(0.25)
	var tela: Node = fluxo.tela
	await f._pular_pre(tela)
	au._estado = nome
	au._exigir(tela._opp_icone != null and tela._opp_icone.visible, nome, "o ícone da passiva dele fica ao lado da vida dele")
	var tb: float = f._t_evento(tela.luta, func(e: Dictionary) -> bool: return bool(e.get("opp_block", false)))
	au._exigir(tb > 0.0, nome, "a luta tem um golpe que a trava segurou")
	await f._ir_para(tela, tb + 0.2)
	var sp: Sprite2D = tela._opp_sinais.get("block:" + tipo)
	if sp == null:
		sp = tela._opp_sinais.get("block")
	au._exigir(sp != null and sp.visible, nome, "o sinal da trava aparece sobre a cabeça dele (%s)" % tipo)
	await au._ver(nome)


func _sinais() -> void:
	await _sinal("f8b1_luta_leu_contra", "boxing", 10, 2, "counter", "counter_punch")
	await _sinal("f8b1_luta_perna_de_pau", "muay_thai", 11, 1, "aggressive", "shin")
	await _sinal("f8b1_luta_campeao_chave", "bjj", 13, 1, "aggressive", "submission")


# ---------------------------------------------------------------------------------------------
# Vitória (convite, cinturão nacional), fim de carreira e derrota
# ---------------------------------------------------------------------------------------------

func _fins() -> void:
	var f = au._f8a1
	if au._quer("f8b1_vitoria_convite"):
		var jc: Node = await f._vitoria("f8b1_vitoria_convite", "boxing", 9, 1, "aggressive")
		if jc != null:
			au._exigir(au.gs.cinturao_regional(), au._estado, "vencer o James regional dá o Cinturão do Vale")
			await au._ver("f8b1_vitoria_convite")
	if au._quer("f8b1_vitoria_cinturao_nacional"):
		var jn: Node = await _vitoria_centro("f8b1_vitoria_cinturao_nacional", "boxing", 13, 1, "aggressive")
		if jn != null:
			au._exigir(au.gs.has_method("cinturao_nacional") and au.gs.cinturao_nacional(), au._estado, "vencer o campeão dá o cinturão nacional")
			await au._ver("f8b1_vitoria_cinturao_nacional")
	if au._quer("f8b1_fim_retire_nacional"):
		au._novo_jogo()
		au.gs.indice_escada = au.gs.lutas.indice_cinturao_nacional() + 1  # 9b: depois do Soberano (a escada ganhou os mundiais)
		au.gs.cinturao = true
		au.gs.fama = 3900
		au.gs.aposentar()
		await au._abrir()
		await au._esperar(0.9)
		au._estado = "f8b1_fim_retire_nacional"
		au._exigir(au.gs.has_method("cinturao_nacional") and au.gs.cinturao_nacional(), au._estado, "a escada passou do campeão")
		au._exigir(int(au.gs.fim.summary.get("belts", 0)) == 3, au._estado, "o resumo conta os 3 cinturões (%s)" % str(au.gs.fim.summary.get("belts", 0)))
		await au._ver("f8b1_fim_retire_nacional")
	if au._quer("f8b1_fim_derrota_campeao"):
		f._montar("bjj", 13, 1)
		au.gs.local_id = "center"
		var achada: Dictionary = f._buscar(13, "aggressive", func(r: Dictionary) -> bool: return not bool(r.win),
			[[1.0, 1.0, 1.0], [0.9, 0.9, 0.9], [0.8, 0.8, 0.8], [0.6, 0.6, 0.6], [0.5, 0.5, 0.5]])
		if achada.is_empty():
			au._problema("AUDIT", "estado f8b1_fim_derrota_campeao", "não achei uma derrota contra o campeão")
		else:
			au.gs.atributos = achada.atr.duplicate()
			au.gs.definir_tatica("aggressive")
			au.gs.rng.seed = int(achada.k)
			au.gs.lutar()
			au.gs.aguardar_motivo()
			au.gs.concluir_luta()
			await au._abrir()
			await au._esperar(0.9)
			au._estado = "f8b1_fim_derrota_campeao"
			await au._ver("f8b1_fim_derrota_campeao")


# ---------------------------------------------------------------------------------------------
# Convite da liga na parede do centro
# ---------------------------------------------------------------------------------------------

func _cartaz() -> void:
	if not (au._quer("f8b1_cartaz_centro") or au._quer("f8b1_cartaz_centro_zoom")):
		return
	au._novo_jogo()
	au._academia("boxing", ["treadmill", "jump_rope"], 800.0, "punching_bag", 10)
	au.gs.local_id = "center"
	au.gs._escola._gravar_marco("national_league_opened", {}, false)
	await au._abrir()
	var sala: Node = au._cena.get_node("Sala")
	au._estado = "f8b1_cartaz_centro"
	au._exigir(sala._cartaz_n.visible and sala._cartaz_n_rect.size != Vector2.ZERO, au._estado, "depois do marco o convite aparece na parede do centro")
	if au._quer("f8b1_cartaz_centro"):
		await au._ver("f8b1_cartaz_centro")
	if au._quer("f8b1_cartaz_centro_zoom"):
		au._estado = "f8b1_cartaz_centro_zoom"
		sala._hover_em(sala._cartaz_n_rect.get_center())
		await au._esperar(0.5)
		au._exigir(sala._cartaz_zoom != null and sala._cartaz_zoom.visible, au._estado, "com o mouse em cima aparece o convite grande")
		if sala._cartaz_zoom != null:
			var rz: Rect2 = sala._cartaz_zoom.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(rz), au._estado, "o zoom cabe na tela: %s" % au._fmt(rz))
		await au._ver("f8b1_cartaz_centro_zoom")


## Como _vitoria da 8a1, mas no centro (as lutas nacionais só acontecem lá).
func _vitoria_centro(nome: String, arte: String, idx: int, passiva: int, tat: String) -> Node:
	var f = au._f8a1
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	var achada: Dictionary = f._buscar(idx, tat, func(r: Dictionary) -> bool: return bool(r.win))
	if achada.is_empty():
		au._problema("AUDIT", "estado " + nome, "não achei uma vitória contra o adversário %d" % idx)
		return null
	f._montar(arte, idx, passiva)
	au.gs.local_id = "center"
	au.gs.atributos = achada.atr.duplicate()
	au.gs.definir_tatica(tat)
	au.gs.rng.seed = int(achada.k)
	au.gs.lutar()
	var resumo: Dictionary = au.gs.concluir_luta()
	await au._abrir()
	au._estado = nome
	au._exigir(bool(resumo.get("win", false)), nome, "a luta montada é uma vitória")
	var fluxo: Node = au._cena.get_node("Fluxo")
	fluxo._fechar_tudo()
	fluxo._abrir_vitoria(resumo, false)
	await au._esperar(1.0)
	return fluxo.janela
