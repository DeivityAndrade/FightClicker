extends RefCounted
## Estados do ui_audit.gd: Fase 8b3 (Ringue da Lua). Aba RINGUE DA LUA do Esconderijo (trancado por cada trava, degrau 1, revanche, degrau 2,
## chave completa), a aba BECO com as 2 abas, a ficha do Dossiê, a prévia, a entrada com transformação (humano, pico com balão, volta ao idle),
## a luta no Telhado da Caixa, o prêmio (degrau vencido / perdido), a personalização com os 2 estilos e o balão do Osmar da lenda.
## Usa o auditor `au` e os ajudantes de `estados_ronda2a.gd` (`au._ronda2a`). O relógio do GameState fica pausado: a lógica anda por `tick()`.

const NOMES := [
	"r3_esc_trancado_lenda", "r3_esc_trancado_apagao", "r3_esc_trancado_cinturao", "r3_esc_degrau1", "r3_esc_revanche",
	"r3_esc_degrau2", "r3_esc_chave_completa", "r3_esc_aba_beco", "r3_ficha_lobo",
	"r3_previa_lobo", "r3_previa_vampiro", "r3_entrada_humano", "r3_entrada_pico", "r3_entrada_volta", "r3_entrada_vampiro",
	"r3_luta_arena", "r3_premio_vitoria", "r3_premio_derrota", "r3_personalizacao", "r3_osmar_lenda", "r3_casamento",
]
const BANDIDOS := ["tire", "bike", "gate"]
const LOBO := "opp_ringue_lobo"
const VAMPIRO := "opp_ringue_vampiro"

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


func _a() -> Object:
	return au._ronda2a


func _fim() -> void:
	_a()._fim()


func _ficha(venceu: int, perdeu: int, camp: int, desafio: bool) -> Dictionary:
	return {"won": venceu, "lost": perdeu, "first_win_campaign": camp, "challenge": desafio}


func _t(chave: String, padrao: String = "", vars: Dictionary = {}) -> String:
	return au.gs.preencher(au.gs.texto_ui(chave, padrao), vars).to_upper()


## Linhagem no centro (nunca no complexo): lenda `lenda`, os 3 do beco vencidos, o Apagão vencido (ou não), cinturão nacional (ou não) e as fichas do Ringue.
func _montar(lenda: int, apagao: bool = true, nacional: bool = true, ringue: Dictionary = {}) -> void:
	au._ronda._montar("center", lenda)
	au.gs._gravar_marco("regional_league_opened", {}, false)
	au.gs.permanente["regional_belts"] = 1
	au.gs.permanente["national_belts"] = 1 if nacional else 0
	if nacional:
		au.gs.permanente["first_national_belt_campaign"] = 7
	var alley := {}
	for i in 3:
		alley[BANDIDOS[i]] = _ficha(1, 0, 5 + i, true)
	var bc: Dictionary = au.gs.permanente["black_cat"]
	bc["alley"] = alley
	if apagao:
		bc["boss"] = {"apagao": _ficha(1, 0, 9, false)}
	if not ringue.is_empty():
		bc["ringue"] = ringue
	if not nacional:
		au.gs.indice_escada = au.gs.lutas.indice_cinturao_nacional()  # o teste do MUDAR (escada passou do campeão) também fica falso
	au.gs._ronda.atualizar_visivel()


func _rodar_fase8b3() -> void:
	if not _alguma():
		return
	await _esconderijos()
	await _ficha_lobo()
	await _noite()
	await _premios()
	await _personalizacao()
	await _osmar()
	_casamento()
	_fim()


# ---------------------------------------------------------------------------------------------
# Esconderijo: aba RINGUE DA LUA
# ---------------------------------------------------------------------------------------------

func _esconderijo_ringue(nome: String, aba: String = "ringue") -> Node:
	var j = await _a()._esconderijo(nome)
	if j != null and j.has_method("_ir_pagina"):
		j._ir_pagina(aba)
		await au._esperar(0.3)
	return j


func _esconderijos() -> void:
	var lv: int = int(au.gs.ronda_cfg.niveis[5])  # lenda do nível 6
	var casos := [
		["r3_esc_trancado_lenda", lv - 1, true, true, {}, "legend_level"],
		["r3_esc_trancado_apagao", lv, false, true, {}, "boss_won"],
		["r3_esc_trancado_cinturao", lv, true, false, {}, "national_belts_min"],
		["r3_esc_degrau1", lv, true, true, {}, ""],
		["r3_esc_revanche", lv, true, true, {LOBO: _ficha(0, 1, 0, false)}, ""],
		["r3_esc_degrau2", lv, true, true, {LOBO: _ficha(1, 0, 9, false)}, ""],
		["r3_esc_chave_completa", lv, true, true, {LOBO: _ficha(1, 0, 9, true), VAMPIRO: _ficha(1, 0, 10, false)}, ""],
	]
	for c in casos:
		if not au._quer(c[0]):
			continue
		_montar(int(c[1]), bool(c[2]), bool(c[3]), c[4])
		au._exigir(au.gs.ringue_falta() == str(c[5]), c[0], "o que falta para o Ringue: '%s' (esperado '%s')" % [au.gs.ringue_falta(), str(c[5])])
		var j = await _esconderijo_ringue(c[0])
		var e: Dictionary = au.gs.esconderijo()
		au._exigir(bool(e.get("ringue", {}).get("visible", false)), c[0], "o Ringue está à vista no Esconderijo")
		match c[0]:
			"r3_esc_trancado_lenda", "r3_esc_trancado_apagao", "r3_esc_trancado_cinturao":
				var achou := false
				for k in e.board:
					if str(k.get("night", "")) == "ringue" and bool(k.get("locked", false)):
						achou = true
				au._exigir(achou, c[0], "o quadro tem o cartão do Ringue trancado (uma trava por vez: %s)" % str(e.ringue.get("missing_text", "")))
			"r3_esc_degrau1", "r3_esc_revanche":
				au._exigir(int(e.ringue.step) == 1, c[0], "degrau 1 de 3")
			"r3_esc_degrau2":
				au._exigir(int(e.ringue.step) == 2, c[0], "degrau 2 de 3")
			"r3_esc_chave_completa":
				au._exigir(int(e.ringue.step) == 3, c[0], "degrau 3 de 3 (o ???)")
		await au._ver(c[0])
		_fim()
	if au._quer("r3_esc_aba_beco"):
		_montar(int(au.gs.ronda_cfg.niveis[5]))
		var jb = await _esconderijo_ringue("r3_esc_aba_beco", "beco")
		au._exigir(jb != null and jb._aba == "beco" and jb._abas.size() >= 2, "r3_esc_aba_beco", "a aba BECO mostra a tela de sempre com as abas (BECO, RINGUE e, desde a 10a, MUNDIAL)")
		await au._ver("r3_esc_aba_beco")
		_fim()


func _ficha_lobo() -> void:
	if not au._quer("r3_ficha_lobo"):
		return
	_montar(int(au.gs.ronda_cfg.niveis[5]), true, true, {LOBO: _ficha(1, 0, 9, true)})
	var j = await _esconderijo_ringue("r3_ficha_lobo")
	if j != null:
		j.ficha_pedida.emit(LOBO)
		await au._esperar(0.5)
		au._exigir(_fluxo().janela != null and au._eh(_fluxo().janela, "JanelaFicha"), "r3_ficha_lobo", "LER abre a ficha do Lobo")
		await au._ver("r3_ficha_lobo")
	_fim()


# ---------------------------------------------------------------------------------------------
# A noite
# ---------------------------------------------------------------------------------------------

func _entrar(lutador: String, nome: String) -> void:
	var j = await _esconderijo_ringue(nome)
	au.gs.set_process(false)
	if j != null:
		j.ir_pedido.emit("ringue", lutador)
	await au._esperar(0.4)
	au._exigir(au.gs.ronda_ativa == "ringue", nome, "IR abre a aproximação do Ringue (%s)" % au.gs.ronda_ativa)


func _ate_a_previa(lutador: String, nome: String) -> void:
	await _entrar(lutador, nome)
	var j: RondaLogica = au.gs.ronda_jogo()
	if j != null:
		j.sustos = 1
		j.fase = "fim"
	au.gs.tick(0.01)
	await _a()._ate_previa()


func _lutar(lutador: String, nome: String, forte: bool = true) -> Node:
	await _ate_a_previa(lutador, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação do Ringue acaba na prévia")
	au.gs.atributos = {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12} if forte else {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and str(info.get("night", "")) == "ringue", nome, "LUTAR devolve a luta do Ringue")
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	var tl = _fluxo().tela
	_fluxo().ronda.visible = false
	tl.iniciar(info)
	await au._esperar(0.3)
	return tl


func _lenda() -> int:
	return int(au.gs.ronda_cfg.niveis[5])


func _noite() -> void:
	for q in [["r3_previa_lobo", LOBO, {}], ["r3_previa_vampiro", VAMPIRO, {LOBO: _ficha(1, 0, 9, true)}]]:
		if not au._quer(q[0]):
			continue
		_montar(_lenda(), true, true, q[2])
		await _ate_a_previa(q[1], q[0])
		var jp = _fluxo().janela
		au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), q[0], "a prévia do Ringue abre")
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			au._exigir(str(jp._dados.get("night", "")) == "ringue", q[0], "a prévia é a do Ringue")
			au._exigir(Rect2(0, 0, 640, 360).encloses(jp.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()
	if _quer(["r3_entrada_humano", "r3_entrada_pico", "r3_entrada_volta", "r3_luta_arena"]):
		_montar(_lenda())
		var tl = await _lutar(LOBO, "r3_entrada_humano")
		au._exigir(tl._pre == "ringue" and tl._rg_fase == "humano", "r3_entrada_humano", "a entrada começa humana (pre %s, fase %s)" % [tl._pre, tl._rg_fase])
		au._exigir(tl._rg_ov != null and not (tl._l[1].spr as Node2D).visible, "r3_entrada_humano", "a folha de entrada está no lugar do adversário")
		if tl._rg_ov != null:
			au._exigir((tl._rg_ov.position as Vector2).is_equal_approx(tl._l[1].base as Vector2), "r3_entrada_humano", "a folha de entrada está no chão do adversário (%s x %s)" % [str(tl._rg_ov.position), str(tl._l[1].base)])
		au._exigir(tl._banner.visible, "r3_entrada_humano", "o letreiro de entrada está na tela")
		await au._ver("r3_entrada_humano")
		# espera o pico (o balão da transformação aparece e a folha segura o peak_frame)
		for _i in 60:
			if tl._rg_fase == "pico":
				break
			await au._esperar(0.1)
		await au._esperar(0.5)
		au._exigir(tl._rg_fase == "pico" and tl._pre == "falas", "r3_entrada_pico", "o pico segura enquanto o balão fala (fase %s, pre %s)" % [tl._rg_fase, tl._pre])
		var pico := int(tl._rg_arte.get("peak_frame", 0))
		if tl._rg_ov != null:
			au._exigir(int(tl._rg_ov.frame) == pico, "r3_entrada_pico", "a folha está parada no peak_frame (%d x %d)" % [int(tl._rg_ov.frame), pico])
		au._exigir(tl._balao.ativo(), "r3_entrada_pico", "o balão da transformação está na tela")
		for _j in 80:  # a captura sai com a frase INTEIRA escrita (antes pegava a letra sendo digitada)
			if tl._balao.texto_completo():
				break
			await au._esperar(0.1)
		au._exigir(tl._balao.texto_completo(), "r3_entrada_pico", "o balão terminou de escrever a fala da transformação")
		await au._ver("r3_entrada_pico")
		await au._esperar(1.0)
		if tl._rg_ov != null:
			au._exigir(int(tl._rg_ov.frame) == pico, "r3_entrada_pico", "1 s depois, ainda no peak_frame com o balão aberto")
		tl._encerrar_falas()  # fecha o balão
		await au._esperar(1.0)
		au._exigir(tl._rg_ov == null and (tl._l[1].spr as Node2D).visible and tl._pre == "", "r3_entrada_volta", "a entrada acabou: o adversário voltou ao idle (ov %s, pre '%s')" % [str(tl._rg_ov), tl._pre])
		await au._esperar(2.2)
		au._exigir(tl._arena_pre == "arena_ringue", "r3_luta_arena", "a luta usa a arena_ringue (%s)" % tl._arena_pre)
		au._exigir(str(tl._l[1].spr.nome_sprite).begins_with("opp_ringue_lobo"), "r3_luta_arena", "o Lobo usa as folhas opp_ringue_lobo (%s)" % str(tl._l[1].spr.nome_sprite))
		if au._quer("r3_entrada_volta"):
			await au._ver("r3_entrada_volta")
		await au._ver("r3_luta_arena")
		_fim()
	if au._quer("r3_entrada_vampiro"):
		_montar(_lenda(), true, true, {LOBO: _ficha(1, 0, 9, true)})
		var tv = await _lutar(VAMPIRO, "r3_entrada_vampiro")
		au._exigir(tv._pre == "ringue", "r3_entrada_vampiro", "a entrada do Vampiro começa (pre %s)" % tv._pre)
		await au._esperar(0.5)
		await au._ver("r3_entrada_vampiro")
		tv._clique_geral()
		au._exigir(tv._pre == "" and tv._rg_ov == null, "r3_entrada_vampiro", "o clique pula a entrada")
		_fim()


# ---------------------------------------------------------------------------------------------
# Prêmio
# ---------------------------------------------------------------------------------------------

func _premio(venceu: bool) -> Dictionary:
	var p: Dictionary = _a()._premio_base(venceu)
	p["night"] = "ringue"
	p["bandit"] = LOBO
	p["fighter"] = LOBO
	if venceu:
		p["title"] = _t("ringue_win_title", "DEGRAU VENCIDO")
		p["line"] = _t("ringue_win_line", "O TELHADO FICOU QUIETO. A CHAVE AVANÇOU.")
		p["step_won"] = 1
		p["key_advanced"] = true
		p["dossier_new"] = true
		p["clipping_new"] = true
		p["dossier_line"] = _t("alley_dossier_new", "FICHA NOVA NO DOSSIÊ")
		p["clipping_line"] = _t("alley_clipping_new", "RECORTE NA PAREDE")
		p["headline"] = _t("ringue_lobo_headline", "")
		p["challenge_done"] = true
		p["challenge_ever"] = true
		p["style_unlocked"] = "ringue_rasgado"
		p["challenge_line"] = _t("alley_challenge_cleared", "DESAFIO CUMPRIDO")
		p["style_text"] = _t("alley_style_unlocked", "", {"estilo": au.gs.texto_ui("disc_opt_shorts_color_ringue_rasgado", "CALÇÃO RASGADO")})
		p["legend_gain"] = 4
		p["legend"] = 128
		p["level_before"] = 6
		p["level"] = 6
		p["max_level"] = true
	else:
		p["sub"] = _t("ringue_lose_sub", "")
		p["legend"] = 124
		p["level_before"] = 6
		p["level"] = 6
		p["max_level"] = true
	return p


func _premios() -> void:
	for q in [["r3_premio_vitoria", true], ["r3_premio_derrota", false]]:
		if not au._quer(q[0]):
			continue
		_montar(_lenda(), true, true, {LOBO: _ficha(1 if q[1] else 0, 0 if q[1] else 1, 9, q[1])})
		await au._abrir()
		au._estado = q[0]
		au.gs.set_process(false)
		_fluxo()._abrir_premio_briga(_premio(q[1]))
		await au._esperar(0.9)
		var j = _fluxo().janela
		au._exigir(j != null and au._eh(j, "JanelaPremioBriga"), q[0], "a janela do prêmio do Ringue abre")
		if j != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
		_fim()


# ---------------------------------------------------------------------------------------------
# Personalização e Osmar
# ---------------------------------------------------------------------------------------------

func _personalizacao() -> void:
	if not au._quer("r3_personalizacao"):
		return
	au._f6b1_fim("Tati Gancho", true)
	au.gs.permanente["black_cat"] = {"legend": 128, "shown_level": 6, "scares": 10, "rounds": 10, "open_campaign": 3,
		"alley": {"tire": _ficha(1, 0, 5, true), "bike": _ficha(1, 0, 6, true), "gate": _ficha(1, 0, 7, true)},
		"boss": {"apagao": _ficha(1, 0, 9, true)},
		"ringue": {LOBO: _ficha(1, 0, 9, true), VAMPIRO: _ficha(1, 0, 10, true)}}
	await au._abrir()
	au._estado = "r3_personalizacao"
	au._exigir(au.gs.receber_discipulo() and au.gs.sucessao_estado() == "creating", "r3_personalizacao", "a sucessão abre na criação (%s)" % au.gs.sucessao_estado())
	var tela: Node = await au._f6b1_janela_criar()
	au._exigir(tela != null, "r3_personalizacao", "a tela de criação abre")
	var calcao: Array = au.gs.disciples.opcoes_ativas("shorts_color")
	var faixa: Array = au.gs.disciples.opcoes_ativas("headband_color")
	au._exigir("ringue_rasgado" in calcao, "r3_personalizacao", "o CALÇÃO RASGADO está na lista (%s)" % str(calcao))
	au._exigir("ringue_vinho" in faixa, "r3_personalizacao", "a FAIXA VINHO está na lista (%s)" % str(faixa))
	au.gs.definir_rascunho("headband", "band")
	au.gs.definir_rascunho("headband_color", "ringue_vinho")
	au.gs.definir_rascunho("shorts_color", "ringue_rasgado")
	await au._esperar(0.6)
	var marcadas := 0
	for c in tela._campos:
		if (c.gato as Control).visible:
			marcadas += 1
	au._exigir(marcadas >= 2, "r3_personalizacao", "os 2 estilos novos mostram o gato (%d)" % marcadas)
	await au._ver("r3_personalizacao")
	_fim()


func _osmar() -> void:
	if not au._quer("r3_osmar_lenda"):
		return
	_montar(_lenda())
	au.gs.baloes_escondidos = false
	await au._abrir()
	au._estado = "r3_osmar_lenda"
	if not au.gs.has_method("lenda_fala_pendente"):
		au._exigir(false, "r3_osmar_lenda", "GameState.lenda_fala_pendente ainda não existe (API do Programador)")
		return
	au.gs.permanente["black_cat"]["legend_line_due"] = 6
	await au._esperar(1.0)
	var garagem: Node = au._cena
	au._exigir(garagem._lenda_n == 6 and garagem._balao.ativo(), "r3_osmar_lenda", "o balão do Osmar da lenda 6 está na tela")
	await au._ver("r3_osmar_lenda")
	_fim()


## O último quadro da transformação casa com o idle[0] da luta alinhados pelo pivô (conta os pixels diferentes).
func _casamento() -> void:
	if not au._quer("r3_casamento"):
		return
	for id in [LOBO, VAMPIRO]:
		var m = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
		var acoes: Dictionary = m.by_data_id[id].actions
		var st: Dictionary = m.sprites[acoes.transform]
		var si: Dictionary = m.sprites[acoes.idle]
		var it := Image.load_from_file(ProjectSettings.globalize_path(str(st.file)))
		var ii := Image.load_from_file(ProjectSettings.globalize_path(str(si.file)))
		var ft: Array = st.frame_size
		var fi: Array = si.frame_size
		var pt: Array = st.pivot
		var pi: Array = si.pivot
		var n := int(st.frames)
		var dif := 0
		var total := 0
		for y in int(fi[1]):
			for x in int(fi[0]):
				var cx := int(pt[0]) - int(pi[0]) + x
				var cy := int(pt[1]) - int(pi[1]) + y
				var a := ii.get_pixel(x, y)
				var b := Color(0, 0, 0, 0)
				if cx >= 0 and cy >= 0 and cx < int(ft[0]) and cy < int(ft[1]):
					b = it.get_pixel((n - 1) * int(ft[0]) + cx, cy)
				if a.a > 0.0 or b.a > 0.0:
					total += 1
					if absf(a.a - b.a) > 0.5 or (a.a > 0.5 and a.to_html(false) != b.to_html(false)):
						dif += 1
		au._exigir(total > 0 and float(dif) / float(total) < 0.02, "r3_casamento", "%s: o último quadro da transformação casa com o idle (%d de %d pixels diferentes)" % [id, dif, total])
	au.estados_feitos += 1
