class_name LutaMundo
extends RefCounted
## Fase 10a: o que só a luta da CHAVE MUNDIAL da noite tem na tela (tudo visual; os eventos e o resultado são os de sempre):
## - arena do Circo Lua Torta (por dentro da lona), com o COELHO sentado na cadeira do meio (Magno) e as lampadinhas da placa correndo em laço;
## - Magno Sumiço: a cartola treme (`night_w1_warn`) 1 s antes de cada SUMIU!, e o LENÇOL cobre o ringue por 1 s (a arena muda de lugar);
## - Seu Nonato: o idle vira `night_w2_glow` enquanto a guarda vale, depois `glow_off` e O BRILHO APAGOU; na entrada, o GINÁSIO DA RUA 9 acende
##   uma lâmpada por vez e as cadeiras vazias aplaudem (mais curto depois da 1ª vitória);
## - os sinais (SUMIU! / ATRAVESSOU / O BRILHO APAGOU) com o ícone da passiva.
## Fase 10b (o chefe CORNÉLIO, 2 fases na mesma luta): a fase 1 é o Magno dourado (lençol de entrada, sumiços, o coelho na cadeira); quando ele cai vem a
## VIRADA (o coelho guarda o Magno na cartola, a lona sobe, a Lua Torta acende), a CARTA da fase 2 (o golpe do vulto), a fase 2 (arena sem lona,
## JÁ VI! no 1º golpe e a cada 3, a barra do vulto começa na vida que sobrou) e o fim (Lua Torta apaga e a lua de verdade volta; ou ele aplaude/senta).
## Tudo é imagem e tempo com o relógio da luta parado: os eventos e o resultado das duas fases já vêm decididos de `luta_atual()`.
## A tela (`TelaLuta`) chama os ganchos; aqui só se mexe em nós e em tempo, nunca em regra.

const ARENA := "arena_noite_mundial"
const GINASIO := "arena_ginasio_rua9"
const BANDEJA_Z := 45
const LUZES_N := 5
const BULBO_S := 0.15
const F2 := "arena_noite_mundial_f2"
const LONA := "arena_noite_mundial_lona_sobe"
const LUA_TORTA := "arena_noite_mundial_f2_lua_torta"
const LUA_REAL := "arena_noite_mundial_f2_lua_real"
const CARTA_Z := 2600  # dentro do mundo: acima dos números, sinais e letreiros da luta
const CARTA_ESCALA := 2.0

var t  # a TelaLuta (sem tipo: os membros são dela)
var lutador := ""
var momento: Dictionary = {}
var _coelho: AnimSprite
var _luzes_arena: AnimSprite
var _camadas := ""  # prefixo das camadas da arena agora ("" = a do circo)
# entrada
var _ov: AnimSprite
var _luzes: AnimSprite
var _bulbo: AnimSprite
var _dur := 1.5
var _dt := 0.5
var _acesas := -1
var _aplauso := false
var _ginasio := false
# lençol
var _lencol: AnimSprite
var _lencol_id := 0
var _sheet_ini := 0.0  # o lençol começa quando o letreiro acaba (relógio da entrada)
var _sheet_dur := 0.0
var _sheet_ok := false
# 10b: o chefe de 2 fases
var chefe := false
var fase := 1
var cfg: Dictionary = {}  # os dados completos da luta de 2 fases (turn, card_lines, phase2_banner...)
var _modo := ""  # "" | "virada" | "carta" | "final"
var _final_tipo := ""  # nao_ainda | vitoria | derrota
var _fim_feito := false
var _etapa := 0
var _q_dur := 0.0
var _ov_t: AnimSprite  # o momento (transform) / a carta do coelho
var _lona: AnimSprite
var _lua: AnimSprite  # a Lua Torta
var _lua_real: AnimSprite  # a lua de verdade, solta, subindo
var _lua_ceu: AnimSprite  # a lua de verdade no céu
var _carta_no: Node2D
var _carta_ate := -10.0
var _t_pos := Vector2.ZERO
# 10c1: o capítulo final (o Capitão Naufrágio): arena do rio, água em 3 degraus, âncora e pombo em camadas (ui/luta_naufragio.gd)
var _nf: LutaNaufragio


func _init(tela) -> void:
	t = tela
	lutador = str(tela.luta.get("fighter", ""))
	momento = tela.luta.get("moment", {}) if tela.luta.get("moment", {}) is Dictionary else {}
	_nf = LutaNaufragio.new(tela, self) if bool(tela.luta.get("final", false)) else null


static func e_da_chave(luta: Dictionary) -> bool:
	return str(luta.get("night", "")) == "world"


## 10b: a luta é a do chefe de 2 fases (o Cornélio).
static func e_chefe(luta: Dictionary) -> bool:
	return str(luta.get("night", "")) == "world" and int(luta.get("phases", 1)) == 2 and luta.get("phase_infos", []) is Array \
		and not (luta.get("phase_infos", []) as Array).is_empty()


## 10b: os dados da luta que a tela toca na FASE 1 (o Magno dourado): eventos e resultado da fase 1 e a arte, o sinal e o momento dele. O resto
## (turn, card_lines, night_prize, arena...) segue o da luta inteira.
static func dados_da_fase1(o: Dictionary) -> Dictionary:
	var d := o.duplicate()
	var infos: Array = o.get("phase_infos", [])
	if infos.is_empty():
		return d
	var p1: Dictionary = infos[0]
	for k in ["plan_b", "plan_b_art", "plan_b_banner"]:
		d.erase(k)  # o Magno nunca usa o plano B
	for k in p1:
		if str(k) in ["opponent", "tactic", "seed", "player", "arena"]:
			continue
		d[k] = p1[k]
	var ph: Dictionary = o.get("opp_phase1", {})
	var id1 := str(ph.get("id", "night_w3_p1"))
	var acoes: Dictionary = UiTema.manifest().get("by_data_id", {}).get(id1, {}).get("actions", {})
	var art: Dictionary = (o.get("art", {}) as Dictionary).duplicate()
	art["opponent"] = id1
	art["portrait"] = "portrait_" + id1
	art["silhouette"] = "portrait_%s_silhouette" % id1
	art["entrance"] = str(acoes.get("entrance", id1 + "_entrance"))
	d["art"] = art
	if ph.get("signal", {}) is Dictionary:
		d["signal"] = (ph.signal as Dictionary).duplicate()
	if ph.get("moment", {}) is Dictionary:
		d["moment"] = (ph.moment as Dictionary).duplicate()
	return d


# ---------------------------------------------------------------- arena
## Depois que a tela montou as camadas da arena: o coelho (só no Magno) e as lampadinhas em laço.
func montar() -> void:
	if _nf != null:
		_nf.montar()  # 10c1
		return
	var lay: Dictionary = UiTema.manifest().get("fight_layout", {}).get("arenas", {}).get(ARENA, {})
	var seat: Dictionary = lay.get("coelho_seat", {})
	_coelho = null  # a tela refez a cena: os nós antigos já se foram
	_luzes_arena = null
	_ov = null
	_luzes = null
	_bulbo = null
	_lencol = null
	_ov_t = null
	_lona = null
	_lua = null
	_lua_real = null
	_lua_ceu = null
	_carta_no = null
	if chefe and fase == 2:
		_montar_fase2()
		return
	if _magno() and not UiTema.sprite("night_w1_rabbit").is_empty() and not seat.is_empty():
		_coelho = AnimSprite.new()
		_coelho.definir("night_w1_rabbit")
		_coelho.position = Vector2(float(seat.get("chair_x0", 582)) + 8.0, float(seat.get("floor_y", 336)))  # pivô = o chão no meio da cadeira
		_coelho.z_index = BANDEJA_Z
		t._mundo.add_child(_coelho)
		var s := UiTema.sprite("night_w1_rabbit")
		_coelho.tocar(range(int(s.get("frames", 1))), float(s.get("fps", 2)), true)
	if not UiTema.sprite(ARENA + "_luzes").is_empty():
		_luzes_arena = AnimSprite.new()
		_luzes_arena.definir(ARENA + "_luzes")
		_luzes_arena.position = UiTema.pos(ARENA + "_luzes")
		_luzes_arena.z_index = -99
		t._mundo.add_child(_luzes_arena)
		var sl := UiTema.sprite(ARENA + "_luzes")
		_luzes_arena.tocar(range(int(sl.get("frames", 1))), float(sl.get("fps", 3.0)), true)


## Todo quadro: as lampadinhas correm sozinhas (laço do AnimSprite); nada a fazer aqui.
func passo_arena(delta: float) -> void:
	if _nf != null:
		_nf.passo_arena(delta)  # 10c1: o fundo que anda, a água e as camadas do capitão


## Troca as 4 camadas da arena de uma vez (convenção `_dark_` das outras arenas: sem modulate). "" = o circo.
func camadas(prefixo: String, parado: bool = false) -> void:
	var pre := prefixo if prefixo != "" else ARENA
	_camadas = "" if prefixo == "" else prefixo
	t._bg_spr.texture = UiTema.textura(pre + "_bg")
	for par in [[t._publico_tras, "crowd_back"], [t._publico_frente, "crowd_front"]]:
		var a: AnimSprite = par[0]
		var nome: String = pre + "_" + str(par[1])
		a.definir(nome)
		a.position = UiTema.pos(nome)
		if parado:
			a.parar(0)
		else:
			a.tocar([0, 1], float(UiTema.sprite(nome).get("fps", 2.0)), true)
	if t._ropes_side != null:
		var nr := pre + "_ropes_side"
		if not UiTema.sprite(nr).is_empty():
			t._ropes_side.texture = UiTema.textura(nr)
			t._ropes_side.position = UiTema.pos(nr)
	var noite_arena := prefixo == ""
	if _coelho != null:
		_coelho.visible = noite_arena
	if _luzes_arena != null:
		_luzes_arena.visible = noite_arena


# ---------------------------------------------------------------- entrada
## O letreiro de entrada com a folha `entrance` no lugar dele. Nonato: o ginásio acende uma lâmpada por vez. `true` = a tela fica em "mundo".
func entrada(dados: Dictionary) -> bool:
	if _nf != null:
		return _nf.entrada(dados)  # 10c1: A AVENIDA VIRA RIO
	if TelaLuta.pular_entrada or str(dados.get("entrance_banner", "")) == "" or float(dados.get("entrance_s", 0.0)) <= 0.0:
		return false
	t._pre = "mundo"
	t._pre_t = 0.0
	t.sfx.publico(-16.0)
	var linhas := str(dados.entrance_banner).to_upper().split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	_dur = float(dados.get("entrance_s", 1.5))
	var l: Dictionary = t._l[1]
	var folha: String = str(t._arte_noite.get("entrance", ""))
	if folha != "" and not UiTema.sprite(folha).is_empty():
		(l.spr as AnimSprite).visible = false
		_ov = AnimSprite.new()
		_ov.definir(folha)
		_ov.position = l.base
		_ov.z_index = TelaLuta.Z_LUTADOR
		t._mundo.add_child(_ov)
		_ov.tocar([0, 1], float(UiTema.sprite(folha).get("fps", 3.0)), true)
	_ginasio = str(momento.get("id", "")) == "lights_1961" and not UiTema.sprite("ginasio_rua9_lights").is_empty()
	if _ginasio:
		var curto := bool(t._bandido_conhecido())
		_dur = float(momento.get("short_s" if curto else "max_s", 4.0 if not curto else 2.0))
		_dt = maxf((_dur - 0.9) / float(LUZES_N), 0.2)
		_acesas = -1
		_aplauso = false
		camadas(GINASIO + "_dark", true)
		_luzes = AnimSprite.new()
		_luzes.definir("ginasio_rua9_lights")
		_luzes.position = UiTema.pos("ginasio_rua9_lights")
		_luzes.z_index = -99
		t._mundo.add_child(_luzes)
		_luzes.parar(0)
		_bulbo = AnimSprite.new()
		_bulbo.definir("ginasio_rua9_bulb")
		_bulbo.z_index = -98
		_bulbo.visible = false
		t._mundo.add_child(_bulbo)
	_sheet_dur = 0.0
	_sheet_ok = false
	if _magno() and str(momento.get("when", "")) == "entrance" and not UiTema.sprite("fx_world_sheet").is_empty():
		# B3: o lençol é a entrada do Magno (relógio parado): depois do letreiro, 1 s (0,6 s se já foi vencido); o clique pula
		_sheet_dur = float(momento.get("sheet_s_short" if bool(t._bandido_conhecido()) else "sheet_s", 1.0))
		_sheet_ini = _dur
		_dur = _sheet_ini + _sheet_dur + 0.65
	t._mostrar_pular(true)
	return true


func passo(delta: float) -> void:
	if _nf != null:
		_nf.passo(delta)
		return
	t._pre_t += delta
	var tt: float = t._pre_t
	match _modo:
		"virada":
			_passo_virada(tt)
			return
		"carta":
			_passo_carta(tt)
			return
		"final":
			_passo_final(tt)
			return
	if _ginasio and _luzes != null and is_instance_valid(_luzes):
		var acesas := 0
		var piscando := -1
		for i in LUZES_N:
			var ini := float(i) * _dt
			if tt >= ini + BULBO_S:
				acesas = i + 1
			elif tt >= ini and piscando < 0:
				piscando = i
		if acesas != _acesas:
			_acesas = acesas
			_luzes.parar(acesas)
			t.sfx.por_id("ring_clink", 0.5)
			if acesas >= LUZES_N and not _aplauso:
				_aplauso = true
				camadas(GINASIO)  # as cadeiras aparecem em fileira e começam a aplaudir
				_luzes.visible = false
				t.sfx.publico(-10.0)
		var spots: Array = UiTema.sprite("ginasio_rua9_bulb").get("spots", [])
		if piscando >= 0 and piscando < spots.size() and acesas < LUZES_N:
			_bulbo.visible = true
			_bulbo.position = Vector2(float(spots[piscando][0]), float(spots[piscando][1]))
			_bulbo.parar(1)
		elif _bulbo != null:
			_bulbo.visible = false
	if _sheet_dur > 0.0 and not _sheet_ok and tt >= _sheet_ini:
		_sheet_ok = true
		_lencol_comeca(_sheet_dur, true)
	if tt >= _dur:
		terminar()


## Acabou (ou o clique/ESC pulou): a arena volta para o circo e ele entra em cena no idle (Nonato: já brilhando).
func terminar() -> void:
	if t._pre != "mundo":
		return
	if _nf != null:
		_nf.terminar()
		return
	match _modo:
		"virada":
			_virada_fim()
			return
		"carta":
			_carta_fim()
			return
		"final":
			_final_fim()
			return
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	t._mostrar_pular(false)
	_lencol_id += 1  # pulou no meio do lençol: apaga ele e devolve a arena
	if _lencol != null and is_instance_valid(_lencol):
		_lencol.visible = false
	if _camadas != "" and not _ginasio:
		camadas("")
	if _ginasio:
		camadas("")
		t._flash_tela(0.3)
	for n in [_ov, _luzes, _bulbo]:
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()
	_ov = null
	_luzes = null
	_bulbo = null
	_ginasio = false
	(t._l[1].spr as AnimSprite).visible = true
	t._guarda_fechada = t._guarda_do_adv()
	t._repouso(1)
	t._soltar_gesto()


# ---------------------------------------------------------------- Magno: aviso e lençol
## B3: a lista de SUMIÇOS do Magno, montada dos eventos da luta (só visual: o resultado é o de sempre). Entram: o 1º ataque dele, 1 a cada
## `trick_every` ataques (truque de ritmo), toda esquiva dele e toda vez que a trava segura um golpe. A cartola treme `tell_s` antes de cada um
## (se cai antes de 1 s, o tremor começa já no começo da luta). Truque de ritmo a menos de 1,2 s de outro sumiço é pulado.
func agendar() -> void:
	if _nf != null:
		_nf.agendar()  # 10c1: MARÉ SOBE! / ONDA! / MARÉ BAIXA
		return
	if chefe and fase == 2:
		_agendar_ja_vi()
		return
	if not _magno():
		return
	var sg: Dictionary = t.luta.get("signal", {}) if t.luta.get("signal", {}) is Dictionary else {}
	var cada := maxi(int(sg.get("trick_every", 3)), 1)
	var abre := bool(sg.get("opening_trick", true))
	var esquiva := bool(sg.get("dodge_is_vanish", true))
	var fixos: Array = []  # [t, tipo]
	var ritmo: Array = []  # [t, evento]
	var n := 0
	for e in t.luta.events:
		var eh_esq: bool = str(e.get("type", "")) == "dodge" or str(e.get("kind", "")) == "dodge"
		if eh_esq:
			if int(e.target) == 1 and esquiva:
				fixos.append([float(e.t), "dodge"])
		elif int(e.who) == 1 and not bool(e.get("blocked", false)):
			if (n == 0 and abre) or (n > 0 and n % cada == 0):
				ritmo.append([float(e.t), e])
			n += 1
		elif int(e.target) == 1 and bool(e.get("opp_block", false)):
			fixos.append([float(e.t), "block"])
	var aceitos: Array = []
	for f in fixos:
		aceitos.append(float(f[0]))
	for r in ritmo:
		var perto := false
		for x in aceitos:
			if absf(float(r[0]) - float(x)) < 1.2:
				perto = true
		if perto:
			continue
		aceitos.append(float(r[0]))
		(r[1] as Dictionary)["truque_visual"] = true
		_sumico(float(r[0]), "ritmo")
	for f in fixos:
		_sumico(float(f[0]), str(f[1]))
	if chefe and aceitos.is_empty():
		_sumico_na_queda()  # R5 (10b): o jogador forte demais acaba a fase 1 antes do 1º ataque dele: o golpe final acerta fumaça


func _sumico(t_s: float, tipo: String) -> void:
	var tell := float(t.luta.get("signal", {}).get("tell_s", 1.0))
	if t._existe_anim(1, "warn"):
		t._cue(maxf(t_s - tell, 0.0), func() -> void:
			if str(t._l[1].estado) in ["ko", "preso"] or t._mm_ativo or t._outro != 0:
				return
			var spr: AnimSprite = t._l[1].spr
			spr.definir(t._nome(1, "warn"))
			spr.tocar(range(spr.hframes), float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), true))
		t._cue(t_s + 0.08, func() -> void:  # o tremor acaba com o sumiço (o golpe seguinte já trocou a pose; aqui só tira o que sobrou)
			var spr2: AnimSprite = t._l[1].spr
			if str(spr2.nome_sprite).ends_with("_warn") and str(t._l[1].estado) == "idle":
				t._repouso(1))
	if tipo != "block":  # a trava já mostra o SUMIU! pelo golpe; esquiva e truque de ritmo mostram aqui
		t._cue(t_s, func() -> void:
			if t._outro == 0 and str(t._l[1].estado) != "ko":
				sinal("block")
				t._flash_tela(0.12))


## O golpe do truque (só imagem): ele reaparece do outro lado do jogador por 0,25 s.
func truque() -> void:
	var spr: AnimSprite = t._l[1].spr
	if spr == null or not is_instance_valid(spr) or t._outro != 0 or str(t._l[1].estado) == "ko":
		return
	var px: float = (t._l[0].base as Vector2).x
	var x0 := spr.position.x
	var s0 := spr.scale.x
	spr.position.x = 2.0 * px - x0
	spr.scale.x = -s0
	t._apos(0.25, func() -> void:
		if is_instance_valid(spr):
			spr.position.x = x0
			spr.scale.x = s0)


func _lencol_comeca(dur: float, na_entrada: bool = false) -> void:
	if t._outro != 0 or (t._pre != "" and not na_entrada):
		return
	_lencol_id += 1
	var id := _lencol_id
	if _lencol == null or not is_instance_valid(_lencol):
		_lencol = AnimSprite.new()
		_lencol.definir("fx_world_sheet")
		_lencol.position = UiTema.pos("fx_world_sheet")
		_lencol.z_index = int(UiTema.sprite("fx_world_sheet").get("z", 340))
		t._mundo.add_child(_lencol)
	_lencol.visible = true
	_lencol.parar(0)
	t.sfx.por_id("strap_rip", 0.6)
	t._apos(0.15, func() -> void:
		if id != _lencol_id:
			return
		_lencol.parar(1)
		camadas("arena_ringue")  # o lençol cobre tudo: a arena muda de lugar (RINGUE DA LUA)
		t._tremer(1, 0.15)
		t._apos(dur, func() -> void:
			if id != _lencol_id:
				return
			_lencol.parar(2)
			camadas("")
			t.sfx.por_id("strap_rip", 0.5)
			t._apos(0.15, func() -> void:
				if id != _lencol_id:
					return
				_lencol.parar(3)
				t._apos(0.2, func() -> void:
					if id == _lencol_id and _lencol != null and is_instance_valid(_lencol):
						_lencol.visible = false))))


# ---------------------------------------------------------------- sinais (ícone + texto)
## SUMIU! / ATRAVESSOU / O BRILHO APAGOU: o ícone da passiva sobe junto com o texto sobre a cabeça dele. `true` = tratado aqui.
func sinal(chave: String) -> bool:
	var pass_id := str(t._opp_pass.get("id", ""))
	if pass_id == "adv_ja_vi":  # 10b: o acerto que a leitura segurou: a carta erguida e JÁ VI!
		if chave == "block":
			carta_ja_vi()
		return true
	if pass_id not in ["adv_sumico", "adv_brilho"]:
		return false
	var texto := ""
	var cor: Color = UiTema.WHITE
	var icone := str(t._icone_passiva_adv(false))
	match chave:
		"block":
			texto = str(t._opp_pass.get("block_text", ""))
		"closed":
			texto = str(t._opp_pass.get("guard_closed_text", ""))
			cor = UiTema.G3
		"open":
			texto = str(t._opp_pass.get("guard_open_text", ""))
			cor = UiTema.Y1
			icone = str(t._icone_passiva_adv(true))
	if texto == "":
		return true
	t._numero_aviso(texto.to_upper(), cor)
	var arte := icone.trim_suffix("_9")  # o ícone 16x16 (o 9x9 só vai no HUD)
	if UiTema.sprite(arte).is_empty():
		arte = icone
	if UiTema.sprite(arte).is_empty():
		return true
	var sp := Sprite2D.new()
	sp.texture = UiTema.textura(arte)
	sp.z_index = TelaLuta.ZSINAL_OPP
	var p: Vector2 = t._ponto_cabeca(1) + Vector2(0, -34)
	sp.position = Vector2(roundf(p.x), roundf(p.y))
	t._mundo.add_child(sp)
	var tw: Tween = sp.create_tween()
	tw.tween_property(sp, "position:y", sp.position.y - 8.0, 0.7)
	tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.7).set_delay(0.35)
	tw.tween_callback(sp.queue_free)
	return true


# ================================================================ 10b: o chefe CORNÉLIO (2 fases)
func configurar_chefe(dados: Dictionary) -> void:
	chefe = true
	fase = 1
	cfg = dados
	_fim_feito = false


## A fase 2 começa: a tela vai refazer a cena (`montar()` monta a arena sem a lona).
func entrar_fase2(dados: Dictionary) -> void:
	fase = 2
	_fim_feito = false
	_modo = ""
	_camadas = ""
	momento = dados.get("moment", {}) if dados.get("moment", {}) is Dictionary else {}


## 10c1: o golpe dele na ONDA usa a folha `wave_break` (o contato é o hit_frame dela).
func anim_do_golpe(quem: int, e: Dictionary, anim: String) -> String:
	return _nf.anim_do_golpe(quem, e, anim) if _nf != null else anim


func e_fase1_do_chefe() -> bool:
	return chefe and fase == 1


## O Magno (o do Magno Sumiço e o "com tudo" do chefe): coelho na cadeira, lençol de entrada, cartola que treme e sumiços.
func _magno() -> bool:
	return lutador == "night_w1" or (chefe and fase == 1)


func _base_f2() -> Vector2:
	var lay: Dictionary = UiTema.manifest().get("fight_layout", {})
	var po: Array = lay.get("opponent_pos", [346, 318])
	var dx := float(UiTema.manifest().get("by_data_id", {}).get("night_w3", {}).get("fight_dx", 0.0))
	return Vector2(float(po[0]) + dx, float(po[1]))


## A arena da fase 2: o mesmo picadeiro sem a lona, as lampadinhas da placa, a Lua Torta acesa e o coelho (guardado) para a derrota do vulto.
func _montar_fase2() -> void:
	camadas(F2)
	var lf := F2 + "_luzes"
	if not UiTema.sprite(lf).is_empty():
		_luzes_arena = AnimSprite.new()
		_luzes_arena.definir(lf)
		_luzes_arena.position = UiTema.pos(lf)
		_luzes_arena.z_index = -99
		t._mundo.add_child(_luzes_arena)
		_luzes_arena.tocar([0, 1], float(UiTema.sprite(lf).get("fps", 3.0)), true)
	if not UiTema.sprite(LUA_TORTA).is_empty():
		_lua = AnimSprite.new()
		_lua.definir(LUA_TORTA)
		_lua.position = UiTema.pos(LUA_TORTA)
		_lua.z_index = -90
		t._mundo.add_child(_lua)
		_lua.parar(3)
	var seat: Dictionary = UiTema.sprite(F2 + "_bg").get("coelho_seat", {})
	if not UiTema.sprite("night_w1_rabbit").is_empty() and not seat.is_empty():
		var rp: Array = seat.get("rabbit_pos", [590, 336])
		_coelho = AnimSprite.new()
		_coelho.definir("night_w1_rabbit")
		_coelho.position = Vector2(float(rp[0]), float(rp[1]))
		_coelho.z_index = BANDEJA_Z
		_coelho.visible = false
		t._mundo.add_child(_coelho)
		_coelho.tocar(range(int(UiTema.sprite("night_w1_rabbit").get("frames", 1))), float(UiTema.sprite("night_w1_rabbit").get("fps", 2)), true)


## R5: se o jogador acaba a fase 1 antes do 1º ataque dele, o golpe final acerta fumaça: a cartola treme, ele some na queda e reaparece caído.
func _sumico_na_queda() -> void:
	var ko_t := -1.0
	for e in t.luta.events:
		if bool(e.get("ko", false)) and int(e.target) == 1:
			ko_t = float(e.t)
	if ko_t < 0.0:
		return
	if t._existe_anim(1, "vanish"):
		t._cue(maxf(ko_t - 0.4, 0.0), func() -> void:
			if str(t._l[1].estado) in ["ko", "preso"] or t._outro != 0:
				return
			var spr: AnimSprite = t._l[1].spr
			spr.definir(t._nome(1, "vanish"))
			spr.tocar(range(spr.hframes), float(UiTema.sprite(spr.nome_sprite).get("fps", 10.0)), false))
	t._cue(ko_t, func() -> void:
		if t._outro == 0:
			sinal("block")
			t._flash_tela(0.12))


# ---------------------------------------------------------------- fase 2: a carta e o JÁ VI!
## Os golpes do vulto (acerto, crítico ou esquiva dele): o 1º e 1 a cada `card_every` mostram a carta e JÁ VI!. O acerto que a leitura segurou
## (opp_block) mostra pelo caminho do sinal (`_acertou` -> `sinal("block")`). Só imagem: o resultado já está decidido.
func _agendar_ja_vi() -> void:
	var sg: Dictionary = t.luta.get("signal", {}) if t.luta.get("signal", {}) is Dictionary else {}
	var cada := maxi(int(sg.get("card_every", 3)), 1)
	var primeiro := bool(sg.get("first_hit_card", true))
	var n := 0
	for e in t.luta.events:
		if int(e.who) != 0:
			continue
		if ((n == 0 and primeiro) or (n > 0 and n % cada == 0)) and not bool(e.get("opp_block", false)):
			t._cue(float(e.t), func() -> void: carta_ja_vi())
		n += 1


## A carta com o golpe do vulto erguida sobre a cabeça dele + JÁ VI! (ESSA EU NÃO VI com plano B: a carta vem riscada).
func carta_ja_vi() -> void:
	if t._outro != 0 or t._pre != "" or str(t._l[1].estado) == "ko" or t._clock < _carta_ate:
		return
	_carta_ate = t._clock + 1.1
	var plano_b := bool(cfg.get("turn", {}).get("plan_b_card", false))
	var texto := UiTema.txt("world_ja_vi_plan_b", "ESSA EU NÃO VI") if plano_b else str(t._opp_pass.get("block_text", UiTema.txt("world_ja_vi", "JÁ VI!")))
	t._numero_aviso(texto.to_upper(), UiTema.WHITE)
	_carta_pop(str(t.luta.get("passive", "")), plano_b, t._ponto_cabeca(1) + Vector2(0, -68), 0.7, false)
	t.sfx.por_id("tap_glove", 0.5)


## Uma carta do coelho (32x44, a 2x, em pixel inteiro): `de_costas` = entra pelo verso e vira (escala x 1 -> 0 -> 1). Some sozinha depois de `dur` s.
func _carta_pop(tipo: String, riscado: bool, centro: Vector2, dur: float, de_costas: bool) -> Node2D:
	var raiz := Node2D.new()
	raiz.z_index = CARTA_Z
	raiz.position = Vector2(roundf(centro.x), roundf(centro.y))
	var nome := "world_card_" + tipo
	if tipo == "" or UiTema.sprite(nome).is_empty():
		nome = "world_card_back"
	var face := Sprite2D.new()
	face.centered = true
	face.texture = UiTema.textura("world_card_back" if de_costas else nome)
	raiz.add_child(face)
	var risco: Sprite2D = null
	if riscado and nome != "world_card_back" and not UiTema.sprite("world_card_riscado").is_empty():
		risco = Sprite2D.new()
		risco.centered = true
		risco.texture = UiTema.textura("world_card_riscado")
		risco.visible = not de_costas
		raiz.add_child(risco)
	raiz.scale = Vector2(0.05, CARTA_ESCALA)
	t._mundo.add_child(raiz)
	var tw := raiz.create_tween()
	if de_costas:
		tw.tween_property(raiz, "scale:x", CARTA_ESCALA, 0.12)
		tw.tween_interval(0.25)
		tw.tween_property(raiz, "scale:x", 0.05, 0.1)
		tw.tween_callback(func() -> void:
			face.texture = UiTema.textura(nome)
			if risco != null:
				risco.visible = true)
		tw.tween_property(raiz, "scale:x", CARTA_ESCALA, 0.1)
	else:
		tw.tween_property(raiz, "scale:x", CARTA_ESCALA, 0.1)
	tw.tween_interval(dur)
	tw.tween_property(raiz, "modulate:a", 0.0, 0.2)
	tw.tween_callback(raiz.queue_free)
	return raiz


# ---------------------------------------------------------------- o fim de cada fase
## A tela chama quando a luta (e a fala de depois) acabou. `true` = o chefe tomou a vez (virada, carta ou o fim dele) e chama `_finalizar` depois.
func fim_da_luta() -> bool:
	if _nf != null:
		return _nf.fim_da_luta()  # 10c1: a vela vira lençol (ou o navio reencalha)
	if not chefe or _fim_feito:
		return false
	_fim_feito = true
	var venceu := bool(t.luta.result.get("win", false))
	if fase == 1:
		if venceu and not t._dados_f2.is_empty():
			_virada_comeca()
		else:
			_final_comeca("nao_ainda")
	else:
		_final_comeca("vitoria" if venceu else "derrota")
	return true


## VIRADA (relógio parado): o Magno caído vira a folha do momento (o coelho agachado guarda ele na cartola), a lona sobe, a Lua Torta acende,
## o coelho vai para o lugar dele. 30% / 30% / 24% / 16% do `turn_s` (5,0 na 1ª vez, 2,0 depois).
func _virada_comeca() -> void:
	_modo = "virada"
	_etapa = 0
	t._pre = "mundo"
	t._pre_t = 0.0
	_q_dur = maxf(float(cfg.get("turn", {}).get("turn_s", 5.0)), 1.0)
	t._apagar_letreiros_do_fim()
	t._mostrar_pular(true)
	t.sfx.publico(-14.0)
	t._flash_tela(0.2)
	if _coelho != null:
		_coelho.visible = false
	t._estado(0, "idle")
	(t._l[1].spr as AnimSprite).visible = false  # o Magno caído passa a ser o primeiro quadro da folha do momento
	(t._l[1].sombra as Sprite2D).visible = false
	var s := UiTema.sprite("night_w3_transform")
	var mag := Vector2(-112, 0)
	if s.get("magno_at", []) is Array and (s.get("magno_at", []) as Array).size() >= 2:
		mag = Vector2(float(s.magno_at[0]), float(s.magno_at[1]))
	_t_pos = (t._l[1].base as Vector2) - mag
	_ov_t = AnimSprite.new()
	_ov_t.definir("night_w3_transform")
	_ov_t.position = _t_pos
	_ov_t.z_index = TelaLuta.Z_LUTADOR + 1
	t._mundo.add_child(_ov_t)
	_ov_t.parar(0)


func _passo_virada(tt: float) -> void:
	var T := _q_dur
	var t0 := T * 0.30
	var t1 := T * 0.60
	var t2 := T * 0.84
	if tt < t0:
		var q := mini(int(tt / (t0 / 6.0)), 5)
		_ov_t.parar(q)
		if q >= 3 and _etapa < 1:
			_etapa = 1
			t.sfx.por_id("whoosh", 0.7)  # o Magno entra na cartola
			t._tremer(1, 0.15)
	elif _etapa < 2:
		_etapa = 2
		_ov_t.parar(5)
		_lona_comeca()
	if _etapa >= 2 and tt < t1 and _lona != null:
		_lona.parar(1 + mini(int((tt - t0) / ((t1 - t0) / 6.0)), 5))
	if tt >= t1 and _etapa < 3:
		_etapa = 3
		if _lona != null:
			_lona.parar(6)
		_lua_comeca()
		var linhas := str(cfg.get("turn", {}).get("banner", "")).to_upper().split("\n")
		if linhas[0] != "":
			t._texto_banner(linhas[0], UiTema.Y2, 2)
			if linhas.size() > 1:
				t._texto_sub(linhas[1], UiTema.CREAM)
		t.sfx.por_id("chain_creak", 0.6)
	if _etapa >= 3 and tt < t2 and _lua != null:
		_lua.parar(mini(int((tt - t1) / ((t2 - t1) / 4.0)), 3))
	if tt >= t2 and _etapa < 4:
		_etapa = 4
		if _lua != null:
			_lua.parar(3)
		t._flash_tela(0.3)
		t._tremer(1, 0.15)
		t.sfx.por_id("lamp_hum", 0.7)
		t._publico_cheer(false)
	if _etapa >= 4 and _ov_t != null:  # o coelho pula para o lugar dele na fase 2
		var u := clampf((tt - t2) / maxf(T - t2, 0.1), 0.0, 1.0)
		var alvo := _base_f2()
		_ov_t.position = Vector2(roundf(lerpf(_t_pos.x, alvo.x, u)), roundf(lerpf(_t_pos.y, alvo.y, u) - sin(u * PI) * 12.0))
	if tt >= T:
		_virada_fim()


func _lona_comeca() -> void:
	if UiTema.sprite(LONA).is_empty():
		return
	t.hud_do_adversario_da_fase2()
	t._bg_spr.visible = false
	if _luzes_arena != null:
		_luzes_arena.visible = false
	_lona = AnimSprite.new()
	_lona.definir(LONA)
	_lona.position = UiTema.pos(LONA)
	_lona.z_index = -100
	t._mundo.add_child(_lona)
	_lona.parar(1)
	t.sfx.por_id("strap_rip", 0.8)
	t._tremer(1, 0.4)


func _lua_comeca() -> void:
	if UiTema.sprite(LUA_TORTA).is_empty():
		return
	_lua = AnimSprite.new()
	_lua.definir(LUA_TORTA)
	_lua.position = UiTema.pos(LUA_TORTA)
	_lua.z_index = -90
	t._mundo.add_child(_lua)
	_lua.parar(0)


func _virada_fim() -> void:
	_modo = ""
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	t._mostrar_pular(false)
	t._iniciar_fase2()


## CARTA (relógio parado, começo da fase 2): o Cornélio tira da cartola a carta com o golpe do vulto e mostra à plateia (`card_s` 1,2 / 0,6 s).
func entrada_da_fase2() -> void:
	_modo = "carta"
	_etapa = 0
	t._pre = "mundo"
	t._pre_t = 0.0
	var tn: Dictionary = cfg.get("turn", {})
	var card_s := maxf(float(tn.get("card_s", 1.2)), 0.4)
	_q_dur = card_s + 0.5
	t.sfx.publico(-16.0)
	var banner := str(cfg.get("phase2_banner", "")).to_upper().split("\n")
	if banner[0] != "":
		t._texto_banner(banner[0], UiTema.Y2, 2)
		if banner.size() > 1:
			t._texto_sub(banner[1], UiTema.CREAM)
	var spr: AnimSprite = t._l[1].spr
	if t._existe_anim(1, "card"):
		spr.definir(t._nome(1, "card"))
		spr.tocar(range(spr.hframes), float(spr.hframes) / card_s, false)
	t._mostrar_pular(true)


func _passo_carta(tt: float) -> void:
	var card_s := _q_dur - 0.5
	if _etapa == 0 and tt >= card_s * 0.4:
		_etapa = 1
		t._esconder_banner()
		t._banner_sub.visible = false
		var tn: Dictionary = cfg.get("turn", {})
		var plano_b := bool(tn.get("plan_b_card", false))
		_carta_no = _carta_pop(str(t.luta.get("passive", "")), plano_b, Vector2(320, 112), maxf(card_s * 0.6 - 0.1, 0.2), true)
		t._texto_sub(str((cfg.get("card_lines", {}) as Dictionary).get("enter_card", "")), UiTema.CREAM)
		if plano_b:
			t._numero_aviso(UiTema.txt("world_ja_vi_plan_b", "ESSA EU NÃO VI").to_upper(), UiTema.WHITE)
		t.sfx.por_id("tap_glove", 0.6)
	if tt >= _q_dur:
		_carta_fim()


func _carta_fim() -> void:
	_modo = ""
	if _carta_no != null and is_instance_valid(_carta_no):
		_carta_no.queue_free()
	_carta_no = null
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	t._mostrar_pular(false)
	t._guarda_fechada = t._guarda_do_adv()
	t._repouso(1)
	t._soltar_gesto()


## FIM (relógio parado): `nao_ainda` (o vulto caiu na fase 1: o coelho se levanta, mostra "ainda não." e senta), `vitoria` (a Lua Torta apaga, a
## lua de verdade volta ao céu, "bravo.") e `derrota` (a carta da derrota, e ele volta a sentar).
func _final_comeca(tipo: String) -> void:
	_modo = "final"
	_final_tipo = tipo
	_etapa = 0
	t._pre = "mundo"
	t._pre_t = 0.0
	t._apagar_letreiros_do_fim()
	t._mostrar_pular(true)
	match tipo:
		"nao_ainda":
			_q_dur = 3.4
			if _coelho != null:
				_coelho.visible = false
			var seat: Dictionary = UiTema.manifest().get("fight_layout", {}).get("arenas", {}).get(ARENA, {}).get("coelho_seat", {})
			var px := float(seat.get("chair_x0", 582)) - 6.0
			_ov_t = AnimSprite.new()
			_ov_t.definir("night_w3_entrance")
			_ov_t.position = Vector2(px, float(seat.get("floor_y", 336)))
			_ov_t.z_index = BANDEJA_Z
			t._mundo.add_child(_ov_t)
			_ov_t.tocar([0, 1], float(UiTema.sprite("night_w3_entrance").get("fps", 3.0)), true)
		"vitoria":
			_q_dur = 4.4
		_:
			_q_dur = 3.0


func _passo_final(tt: float) -> void:
	var linhas: Dictionary = cfg.get("card_lines", {}) if cfg.get("card_lines", {}) is Dictionary else {}
	match _final_tipo:
		"nao_ainda":
			if _etapa == 0 and tt >= 0.7:
				_etapa = 1
				_ov_t.definir("night_w3_card")
				_ov_t.tocar(range(_ov_t.hframes), float(_ov_t.hframes) / 1.1, false)
				t.sfx.por_id("tap_glove", 0.6)
			if _etapa == 1 and tt >= 1.3:
				_etapa = 2
				_carta_no = _carta_pop("", false, Vector2(320, 112), 1.3, false)
				t._texto_sub(str(linhas.get("phase1_loss", "")), UiTema.CREAM)
			if _etapa == 2 and tt >= 2.9:
				_etapa = 3  # ele senta de novo
				if _ov_t != null:
					_ov_t.visible = false
				if _coelho != null:
					_coelho.visible = true
				t._banner_sub.visible = false
				t._flash_tela(0.12)
		"vitoria":
			if tt < 1.0 and _lua != null:
				_lua.parar(3 - mini(int(tt / 0.25), 3))  # a Lua Torta apaga
			if _etapa == 0:
				_etapa = 1
				t.sfx.por_id("lamp_hum", 0.5)
			if _etapa == 1 and tt >= 1.0:
				_etapa = 2  # a lua de verdade sai da cartola e sobe
				if not UiTema.sprite("world_lua_real").is_empty():
					_lua_real = AnimSprite.new()
					_lua_real.definir("world_lua_real")
					_lua_real.z_index = 340
					_lua_real.position = (t._l[1].base as Vector2) + Vector2(0, -50)
					t._mundo.add_child(_lua_real)
					_lua_real.tocar([0, 1], 6.0, true)
				t.sfx.por_id("whoosh", 0.6)
			if _etapa == 2 and _lua_real != null and is_instance_valid(_lua_real):
				var sky: Array = UiTema.sprite(LUA_REAL).get("sky_pos", [70, 84])
				var a: Vector2 = (t._l[1].base as Vector2) + Vector2(0, -50)
				var b := Vector2(float(sky[0]), float(sky[1]))
				var u := clampf((tt - 1.0) / 1.0, 0.0, 1.0)
				_lua_real.position = Vector2(roundf(lerpf(a.x, b.x, u)), roundf(lerpf(a.y, b.y, u) - sin(u * PI) * 36.0))
			if _etapa == 2 and tt >= 2.0:
				_etapa = 3  # chegou: a lua de verdade no céu
				if _lua_real != null and is_instance_valid(_lua_real):
					_lua_real.visible = false
				if not UiTema.sprite(LUA_REAL).is_empty():
					_lua_ceu = AnimSprite.new()
					_lua_ceu.definir(LUA_REAL)
					_lua_ceu.position = UiTema.pos(LUA_REAL)
					_lua_ceu.z_index = -85
					t._mundo.add_child(_lua_ceu)
					_lua_ceu.parar(1)
				t._flash_tela(0.35)
				t.sfx.publico(-8.0)
				t._publico_cheer(false)
			if _etapa == 3 and tt >= 2.4:
				_etapa = 4
				_carta_no = _carta_pop("", false, Vector2(320, 112), 1.4, true)
				t._texto_sub(str(linhas.get("win", "")), UiTema.CREAM)
		_:
			if _etapa == 0 and tt >= 0.4:
				_etapa = 1
				_carta_no = _carta_pop("", false, Vector2(320, 112), 1.0, true)
				t._texto_sub(str(linhas.get("lose", "")), UiTema.CREAM)
			if _etapa == 1 and tt >= 2.2:
				_etapa = 2  # guarda a carta e volta a sentar
				t._banner_sub.visible = false
				t._flash_tela(0.12)
				(t._l[1].spr as AnimSprite).visible = false
				(t._l[1].sombra as Sprite2D).visible = false
				if _coelho != null:
					_coelho.visible = true
	if tt >= _q_dur:
		_final_fim()


func _final_fim() -> void:
	_modo = ""
	if _carta_no != null and is_instance_valid(_carta_no):
		_carta_no.queue_free()
	_carta_no = null
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	t._mostrar_pular(false)
	t._finalizar()
