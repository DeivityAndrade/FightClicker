extends RefCounted
## Estados do ui_audit.gd: Fase 9b (liga mundial, Bento Arrimo, placa DIAS SEM CAIR, cinturão mundial). HUD da liga, prévia do Cadeado e do Bento
## (placa, falas do Osmar/James, PLANO B), telão ao vivo da arena mundial, a entrada do Bento (montagem no telão, a luz cai, placa, ele anda,
## banquinho; versão curta com os dias; pulada), fim da luta (fala dele, Seu Hermes, placa zerada) e as janelas (convite, cinturão mundial, de novo,
## fim de carreira com 4 cinturões, derrota para o Bento). Lutas pelo motor real (`lutar()`), achadas por semente. Roda com o auditor `au`.

const TODAS := ["boxing", "bjj", "muay_thai"]
const NOMES := [
	"f9b_hud_mundial_14", "f9b_hud_mundial_hoje",
	"f9b_previa_cadeado", "f9b_previa_bento", "f9b_previa_bento_depois", "f9b_previa_bento_plano_b",
	"f9b_luta_telao",
	"f9b_entrada_montagem", "f9b_entrada_placa", "f9b_entrada_anda", "f9b_entrada_banco", "f9b_entrada_curta", "f9b_entrada_dias", "f9b_placa_1dia", "f9b_entrada_pulada",
	"f9b_fim_hermes", "f9b_fim_placa_zero",
	"f9b_vitoria_convite", "f9b_vitoria_mundial", "f9b_vitoria_mundial_de_novo", "f9b_fim_retire_mundial", "f9b_fim_derrota_bento",
]
const VIDRO := Rect2(231, 57, 178, 56)

var au
var _placa_total := -1  # >= 0: a placa mostra exatamente esse total de dias (na campanha atual)
var _dias_marca := -1  # >= 0: o Bento já foi derrubado numa campanha anterior (a placa mostra os dias)


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer_prefixo(p: String) -> bool:
	for n in NOMES:
		if n.begins_with(p) and au._quer(n):
			return true
	return false


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _rodar_fase9b() -> void:
	if not _alguma():
		return
	await _huds()
	await _previas()
	await _luta_telao()
	await _entradas()
	await _fins_de_luta()
	await _janelas()


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

func _opp(idx: int) -> Dictionary:
	return au.gs.lutas.adversarios[idx]


## Carreira no complexo contra o adversário `idx` (14..17) com a arte, a 2ª arte e a passiva dadas; dia da luta. Antes de _abrir().
func _montar(arte: String, idx: int, passiva: int = 1, segunda: String = "") -> void:
	au._f8a1._montar(arte, idx, passiva)
	au.gs.permanente["national_belts"] = 1
	au.gs.local_id = "elite"
	au.gs.segunda_arte = segunda
	au.gs._academia._atualizar_passiva()
	au.gs.luta = {}
	au.gs.fight_day = 1
	au.gs.segundos_campanha = 1.0e9
	au.gs.risco_hud_ativo = false
	if _dias_marca >= 0:
		au.gs.permanente["world_champ_sign"] = {"campaign": 1, "day": 1, "banked": _dias_marca}
	if _placa_total >= 0:
		au.gs.permanente["world_champ_sign"] = {"campaign": au.gs.numero_carreira(), "day": au.gs.dia_campanha() - _placa_total, "banked": 0}


func _atr(idx: int, f: float) -> Dictionary:
	var o := _opp(idx)
	return {"strength": float(o.strength) * f, "agility": float(o.agility) * f, "endurance": float(o.endurance) * f}


## Procura (motor real, `lutar()` e volta atrás) um fator de atributos e uma semente em que o resultado é `vitoria`: {f, k} ou {}.
func _buscar(idx: int, vitoria: bool) -> Dictionary:
	for f in [1.0, 0.6, 1.5, 0.4, 2.5, 4.0]:
		au.gs.atributos = _atr(idx, f)
		var snap: Dictionary = au.gs.para_save()
		for k in range(1, 60):
			au.gs.rng.seed = k
			var info: Dictionary = au.gs.lutar()
			var ok := not info.is_empty() and bool(info.result.win) == vitoria
			au.gs.aplicar_save(snap.duplicate(true))
			if ok:
				return {"f": f, "k": k}
	return {}


## Abre a prévia e a luta contra `idx`; devolve a TelaLuta (parada na entrada) ou null.
func _lutar(nome: String, idx: int, vitoria: bool, arte: String = "boxing", segunda: String = "") -> Node:
	_montar(arte, idx, 1, segunda)
	var a := _buscar(idx, vitoria)
	if a.is_empty():
		au._problema("AUDIT", "estado " + nome, "não achei uma luta com win=%s contra o %d" % [str(vitoria), idx])
		return null
	_montar(arte, idx, 1, segunda)
	au.gs.atributos = _atr(idx, float(a.f))
	return await _abrir_luta(int(a.k))


func _abrir_luta(k: int) -> Node:
	await au._abrir()
	var fluxo := _fluxo()
	fluxo.abrir_previa()
	await au._esperar(0.3)
	au.gs.rng.seed = k
	fluxo.janela.lutar_pedido.emit()
	await au._esperar(0.25)
	return fluxo.tela


func _marca_dias(dias_antes: int) -> void:
	# Já derrubado numa campanha anterior: a placa mostra os dias (campanha 1 caiu, estamos na 2); vale até o próximo _marca_dias(-1)
	_dias_marca = dias_antes


# ---------------------------------------------------------------------------------------------
# HUD
# ---------------------------------------------------------------------------------------------

func _bloco() -> Node:
	for c in au._cena.find_children("*", "Control", true, false):
		if c.get_script() != null and str(c.get_script().get_global_name()) == "BlocoProxima":
			return c
	return null


func _hud(nome: String, dias: int) -> void:
	au._estado = nome
	au._novo_jogo()
	au.gs.indice_escada = 14
	au.gs.risco_hud_ativo = false
	au.gs.local_id = "elite"
	au.gs.cinturao = true
	au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
	au.gs.arte_id = "boxing"
	au.gs._atualizar_traco()
	var spd: float = au.gs._segundos_por_dia()
	au.gs.fight_day = 30
	au.gs.segundos_campanha = float(30 - dias - 1) * spd + 1.0
	au.gs._definir_risco_hud(str(au.gs.proximo_adversario().id), "even")
	await au._abrir()
	var bloco := _bloco()
	au._exigir(bloco != null, nome, "o bloco da próxima luta existe")
	if bloco != null:
		au._exigir(bloco._premio.visible and bloco._premio.text.begins_with("LIGA MUNDIAL"), nome, "o HUD mostra LIGA MUNDIAL abaixo da placa (%s)" % str(bloco._premio.text))
	await au._esperar(0.4)
	await au._ver(nome)


func _huds() -> void:
	if au._quer("f9b_hud_mundial_14"):
		await _hud("f9b_hud_mundial_14", 12)
	if au._quer("f9b_hud_mundial_hoje"):
		await _hud("f9b_hud_mundial_hoje", 0)


# ---------------------------------------------------------------------------------------------
# Prévias
# ---------------------------------------------------------------------------------------------

func _previa(nome: String, idx: int, arte: String, segunda: String = "") -> Node:
	_montar(arte, idx, 1, segunda)
	au.gs.atributos = _atr(idx, 0.9)
	au.gs.definir_tatica("aggressive")
	await au._abrir()
	_fluxo().abrir_previa()
	await au._esperar(0.5)
	au._estado = nome
	var j: Node = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaPrevia"), nome, "a prévia abre")
	return j


func _conferir_cartao(nome: String, j: Node) -> void:
	var card = j._cartao_adv
	au._exigir(card != null, nome, "a prévia tem o cartão da passiva dele")
	if card == null:
		return
	var r: Rect2 = card.get_global_rect()
	au._exigir(Rect2(0, 0, 640, 360).encloses(r), nome, "o cartão dele cabe na tela: %s" % au._fmt(r))
	au._exigir(r.end.x <= 152.0 + 0.5, nome, "o cartão dele não toca a janela (termina em x %.1f)" % r.end.x)
	if j._falas_bento != null:
		var rf: Rect2 = j._falas_bento.get_global_rect()
		au._exigir(Rect2(0, 0, 640, 360).encloses(rf), nome, "a caixa das falas cabe na tela: %s" % au._fmt(rf))
		au._exigir(rf.position.y >= r.end.y, nome, "a caixa das falas fica abaixo do cartão")


func _previas() -> void:
	_marca_dias(-1)
	if au._quer("f9b_previa_cadeado"):
		var j: Node = await _previa("f9b_previa_cadeado", 14, "boxing")
		if j != null:
			_conferir_cartao("f9b_previa_cadeado", j)
			au._exigir(str(j._dados.get("opp_passive_id", "")) == "adv_padlock", au._estado, "o Cadeado mostra a passiva dele")
			await au._ver("f9b_previa_cadeado")
	if au._quer("f9b_previa_bento"):
		var j2: Node = await _previa("f9b_previa_bento", 17, "bjj")
		if j2 != null:
			_conferir_cartao("f9b_previa_bento", j2)
			au._exigir(j2._cartao_adv != null and j2._cartao_adv.placa_rotulo != null, au._estado, "o cartão do Bento traz a placa")
			au._exigir(j2._falas_bento != null, au._estado, "a 1ª prévia do Bento traz a fala do Osmar")
			await au._ver("f9b_previa_bento")
	if au._quer("f9b_previa_bento_depois"):
		_marca_dias(1203)
		var j3: Node = await _previa("f9b_previa_bento_depois", 17, "boxing")
		if j3 != null:
			_conferir_cartao("f9b_previa_bento_depois", j3)
			await au._ver("f9b_previa_bento_depois")
	if au._quer("f9b_previa_bento_plano_b"):
		_marca_dias(-1)
		au.gs.escola["marks"] = {}
		var j4: Node = await _previa("f9b_previa_bento_plano_b", 17, "boxing", "muay_thai")
		if j4 != null:
			_conferir_cartao("f9b_previa_bento_plano_b", j4)
			await au._ver("f9b_previa_bento_plano_b")


# ---------------------------------------------------------------------------------------------
# Luta na arena mundial e a entrada do Bento
# ---------------------------------------------------------------------------------------------

func _luta_telao() -> void:
	_marca_dias(-1)
	if not au._quer("f9b_luta_telao"):
		return
	var tela: Node = await _lutar("f9b_luta_telao", 14, true)
	if tela == null:
		return
	au._estado = "f9b_luta_telao"
	au._exigir(str(tela.luta.arena) == "arena_mundial", au._estado, "a luta é na arena mundial (%s)" % str(tela.luta.arena))
	var t = tela._telao
	au._exigir(t != null, au._estado, "o telão ao vivo existe na arena mundial")
	if tela._pre == "entrada":
		tela._finalizar_entrada()
	if t != null:
		au._exigir(t.get_global_rect().is_equal_approx(VIDRO), au._estado, "o vidro está no glass_rect: %s" % au._fmt(t.get_global_rect()))
	await au._f8a1._ir_para(tela, 1.0, 0.3)
	await au._ver("f9b_luta_telao")


## Passo a passo da entrada do Bento: avança `_pre_t` por fases (a luz só cai ao passar da montagem).
func _tempo(tela: Node, t: float, espera: float = 0.3) -> void:
	tela._pre_t = t
	await au._esperar(espera)


func _entrada_pronta(nome: String, k_dias: int = -1) -> Node:
	_marca_dias(k_dias)
	var tela: Node = await _lutar(nome, 17, false, "bjj")
	au._estado = nome
	if tela != null:
		au._exigir(tela._pre == "bento", nome, "a luta contra o Bento abre a entrada dele (%s)" % str(tela._pre))
	return tela if tela != null and tela._pre == "bento" else null


func _entradas() -> void:
	_marca_dias(-1)
	if not _quer_prefixo("f9b_entrada_") and not au._quer("f9b_placa_1dia"):
		return
	if au._quer("f9b_entrada_montagem") or au._quer("f9b_entrada_placa") or au._quer("f9b_entrada_anda") or au._quer("f9b_entrada_banco") or au._quer("f9b_entrada_pulada"):
		var tela: Node = await _entrada_pronta("f9b_entrada_montagem")
		if tela != null:
			var m: Dictionary = tela._bm
			au._exigir(bool(m.full) and float(m.total_s) <= float(m.max_s), au._estado, "entrada cheia de até %s s" % str(m.max_s))
			au._exigir(tela._bm_telao != null and tela._bm_telao.get_global_rect().is_equal_approx(VIDRO), au._estado, "a montagem ocupa o vidro do telão")
			au._exigir(not (tela._l[1].spr as Node2D).visible, au._estado, "ele ainda não apareceu")
			if au._quer("f9b_entrada_montagem"):
				await _tempo(tela, 2.0)
				await au._ver("f9b_entrada_montagem")
			var t_mont: float = float(m.frames.size()) * float(m.frame_s)
			var claro_bg = tela._bg_spr.texture
			var claro_cordas = tela._ropes_side.texture
			await _tempo(tela, t_mont + 0.05, 0.5)
			au._exigir(tela._bm_escuro, au._estado, "a luz caiu")
			var d: Dictionary = tela._bm_cfg.dark
			au._exigir(tela._bg_spr.texture != claro_bg and tela._ropes_side.texture != claro_cordas, au._estado, "as camadas escuras entraram juntas (fundo e cordas)")
			au._exigir(tela._publico_tras.nome_sprite == str(d.crowd_back) and tela._publico_frente.nome_sprite == str(d.crowd_front), au._estado, "o público também")
			au._exigir(tela._bm_placa != null and tela._bm_placa.visible, au._estado, "a placa aparece no telão")
			if au._quer("f9b_entrada_placa"):
				await _tempo(tela, t_mont + 1.0, 0.4)
				await au._ver("f9b_entrada_placa")
			var t_placa: float = t_mont + float(m.sign_s)
			if au._quer("f9b_entrada_anda"):
				await _tempo(tela, t_placa + 0.1, 0.1)
				await _tempo(tela, t_placa + 1.4, 0.1)
				au._exigir(tela._bm_ov != null, au._estado, "a folha de entrada dele aparece")
				await au._ver("f9b_entrada_anda")
			if au._quer("f9b_entrada_banco"):
				await _tempo(tela, t_placa + 0.1, 0.1)
				await _tempo(tela, t_placa + float(m.walk_s) + 0.1, 0.1)
				await _tempo(tela, t_placa + float(m.walk_s) + 0.8, 0.8)
				au._exigir(tela._bm_banco != null and tela._bm_banco.visible, au._estado, "o banquinho está no canto")
				await au._ver("f9b_entrada_banco")
			if au._quer("f9b_entrada_pulada"):
				tela._clique_geral()
				await au._esperar(0.6)
				au._estado = "f9b_entrada_pulada"
				au._exigir(not tela._bm_escuro, au._estado, "pular devolve a luz")
				au._exigir(tela._bm_banco != null and tela._bm_banco.visible and (tela._bm_banco.position - Vector2(150, 334)).length() < 1.0, au._estado, "banquinho no canto")
				au._exigir((tela._l[1].spr as Node2D).visible and tela._bm_telao == null, au._estado, "ele está no lugar e o telão voltou a ser a luta")
				await au._ver("f9b_entrada_pulada")
	if au._quer("f9b_entrada_curta"):
		var t2: Node = await _entrada_pronta("f9b_entrada_curta", 1203)
		if t2 != null:
			au._exigir(not bool(t2._bm.full) and float(t2._bm.total_s) <= 6.6, au._estado, "entrada curta de 6,5 s")
			await _tempo(t2, 0.3, 0.4)
			await au._ver("f9b_entrada_curta")
	if au._quer("f9b_entrada_dias"):
		var t3: Node = await _entrada_pronta("f9b_entrada_dias", 1203)
		if t3 != null:
			await _tempo(t3, 0.05, 0.3)
			await _tempo(t3, 0.8, 0.4)
			au._exigir(t3._bm_placa != null and t3._bm_placa.get_child_count() > 3, au._estado, "a placa tem as plaquinhas dos dias")
			await au._ver("f9b_entrada_dias")
	if au._quer("f9b_placa_1dia"):
		_placa_total = 1
		var t4: Node = await _entrada_pronta("f9b_placa_1dia", 1)
		_placa_total = -1
		if t4 != null:
			await _tempo(t4, 0.05, 0.3)
			await _tempo(t4, 0.8, 0.4)
			au._exigir(t4._bm_placa != null and t4._bm_placa.get_child_count() >= 2, au._estado, "a placa de 1 dia tem a plaquinha do 1")
			au._exigir(t4._bm_placa.get_child_count() > 0 and (t4._bm_placa.get_child(0) as TextureRect).texture == load("res://assets/sprites/world/telao_bento_placa_base_1.png"), au._estado, "a placa usa a base singular (DIA SEM CAIR)")
			await au._ver("f9b_placa_1dia")


# ---------------------------------------------------------------------------------------------
# Fim da luta: Seu Hermes e placa zerada
# ---------------------------------------------------------------------------------------------

func _ao_fim(tela: Node, espera: float) -> void:
	if tela._pre == "bento":
		tela._finalizar_bento()
	if tela._pre == "falas":
		tela._encerrar_falas()
	await au._esperar(0.2)
	tela.set_process(true)
	tela._clock = tela._fim_total + 0.01
	await au._esperar(espera)


func _fins_de_luta() -> void:
	_marca_dias(-1)
	if au._quer("f9b_fim_hermes"):
		var tela: Node = await _lutar("f9b_fim_hermes", 17, false, "bjj")
		if tela != null:
			await _ao_fim(tela, 1.2)
			au._estado = "f9b_fim_hermes"
			au._exigir(str(tela.luta.get("hermes_line", "")) == "lg_hermes", au._estado, "a derrota traz a fala do Seu Hermes")
			await au._ver("f9b_fim_hermes_1")
			tela._clique_geral()
			await au._esperar(0.4)
			tela._clique_geral()
			await au._esperar(0.6)
			await au._ver("f9b_fim_hermes")
	if au._quer("f9b_fim_placa_zero"):
		var t2: Node = await _lutar("f9b_fim_placa_zero", 17, true, "bjj")
		if t2 != null:
			await _ao_fim(t2, 1.6)
			au._estado = "f9b_fim_placa_zero"
			au._exigir(t2._bm_placa != null and t2._bm_placa.visible, au._estado, "a placa está no telão")
			au._exigir(t2._bm_telao != null and t2._bm_telao.get_global_rect().is_equal_approx(VIDRO), au._estado, "a placa zerada ocupa o vidro")
			await au._ver("f9b_fim_placa_zero")


# ---------------------------------------------------------------------------------------------
# Janelas
# ---------------------------------------------------------------------------------------------

func _janela_vitoria(nome: String, idx: int, local: String, antes: Callable = Callable()) -> Node:
	_montar("bjj", idx, 1)
	au.gs.local_id = local
	au.gs.atributos = _atr(idx, 1.0)
	if antes.is_valid():
		antes.call()
	var a := _buscar(idx, true)
	if a.is_empty():
		au._problema("AUDIT", "estado " + nome, "não achei uma vitória contra o %d" % idx)
		return null
	au.gs.atributos = _atr(idx, float(a.f))
	au.gs.rng.seed = int(a.k)
	au.gs.lutar()
	var resumo: Dictionary = au.gs.concluir_luta()
	await au._abrir()
	au._estado = nome
	var fluxo := _fluxo()
	fluxo._fechar_tudo()
	fluxo._abrir_vitoria(resumo, false)
	await au._esperar(1.0)
	var jv: Node = fluxo.janela
	au._exigir(jv != null and jv.get_script() != null and str(jv.get_script().resource_path).ends_with("janela_vitoria.gd"), nome, "a janela de vitória abre")
	if jv != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(jv.painel.get_global_rect()), nome, "a janela cabe na tela: %s" % au._fmt(jv.painel.get_global_rect()))
	return jv


func _janelas() -> void:
	_marca_dias(-1)
	if au._quer("f9b_vitoria_convite"):
		var jc: Node = await _janela_vitoria("f9b_vitoria_convite", 13, "center")
		if jc != null:
			au._exigir(au.gs.cinturao_nacional(), au._estado, "vencer o Soberano dá o cinturão nacional")
			await au._ver("f9b_vitoria_convite")
	if au._quer("f9b_vitoria_mundial"):
		var jm: Node = await _janela_vitoria("f9b_vitoria_mundial", 17, "elite")
		if jm != null:
			au._exigir(au.gs.cinturao_mundial(), au._estado, "vencer o Bento dá o cinturão mundial")
			await au._ver("f9b_vitoria_mundial")
	if au._quer("f9b_vitoria_mundial_de_novo"):
		var jn: Node = await _janela_vitoria("f9b_vitoria_mundial_de_novo", 17, "elite",
			func() -> void: au.gs._escola._gravar_marco("world_belt_first", {}, false))
		if jn != null:
			await au._ver("f9b_vitoria_mundial_de_novo")
	if au._quer("f9b_fim_retire_mundial"):
		au._novo_jogo()
		au.gs.indice_escada = au.gs.lutas.adversarios.size()
		au.gs.cinturao = true
		au.gs.local_id = "elite"
		au.gs.fama = 9000
		au.gs.aposentar()
		await au._abrir()
		await au._esperar(0.9)
		au._estado = "f9b_fim_retire_mundial"
		au._exigir(au.gs.cinturao_mundial(), au._estado, "a escada passou do Bento")
		au._exigir(int(au.gs.fim.summary.get("belts", 0)) == 4, au._estado, "o resumo conta os 4 cinturões (%s)" % str(au.gs.fim.summary.get("belts", 0)))
		await au._ver("f9b_fim_retire_mundial")
	if au._quer("f9b_fim_derrota_bento"):
		_montar("bjj", 17, 1)
		var a := _buscar(17, false)
		if a.is_empty():
			au._problema("AUDIT", "estado f9b_fim_derrota_bento", "não achei uma derrota contra o Bento")
		else:
			au.gs.atributos = _atr(17, float(a.f))
			au.gs.rng.seed = int(a.k)
			au.gs.lutar()
			au.gs.aguardar_motivo()
			au.gs.concluir_luta()
			await au._abrir()
			await au._esperar(0.9)
			au._estado = "f9b_fim_derrota_bento"
			await au._ver("f9b_fim_derrota_bento")
