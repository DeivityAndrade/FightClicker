class_name LutaMundo
extends RefCounted
## Fase 10a: o que só a luta da CHAVE MUNDIAL da noite tem na tela (tudo visual; os eventos e o resultado são os de sempre):
## - arena do terraço do shopping, com o COELHO sentado na cadeira do meio (Magno) e o neon que falha;
## - Magno Sumiço: a cartola treme (`night_w1_warn`) 1 s antes de cada SUMIU!, e o LENÇOL cobre o ringue por 1 s (a arena muda de lugar);
## - Seu Nonato: o idle vira `night_w2_glow` enquanto a guarda vale, depois `glow_off` e O BRILHO APAGOU; na entrada, o GINÁSIO DA RUA 9 acende
##   uma lâmpada por vez e as cadeiras vazias aplaudem (mais curto depois da 1ª vitória);
## - os sinais (SUMIU! / ATRAVESSOU / O BRILHO APAGOU) com o ícone da passiva.
## A tela (`TelaLuta`) chama os ganchos; aqui só se mexe em nós e em tempo, nunca em regra.

const ARENA := "arena_noite_mundial"
const GINASIO := "arena_ginasio_rua9"
const BANDEJA_Z := 45
const LUZES_N := 5
const BULBO_S := 0.15

var t  # a TelaLuta (sem tipo: os membros são dela)
var lutador := ""
var momento: Dictionary = {}
var _coelho: AnimSprite
var _neon: AnimSprite
var _neon_s := 3.0
var _camadas := ""  # prefixo das camadas da arena agora ("" = a do terraço)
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


func _init(tela) -> void:
	t = tela
	lutador = str(tela.luta.get("fighter", ""))
	momento = tela.luta.get("moment", {}) if tela.luta.get("moment", {}) is Dictionary else {}


static func e_da_chave(luta: Dictionary) -> bool:
	return str(luta.get("night", "")) == "world"


# ---------------------------------------------------------------- arena
## Depois que a tela montou as camadas da arena: o coelho (só no Magno) e o neon que falha.
func montar() -> void:
	var cfg: Dictionary = UiTema.manifest().get("fight_layout", {}).get("arenas", {}).get(ARENA, {})
	var seat: Dictionary = cfg.get("coelho_seat", {})
	if lutador == "night_w1" and not UiTema.sprite("night_w1_rabbit").is_empty() and not seat.is_empty():
		_coelho = AnimSprite.new()
		_coelho.definir("night_w1_rabbit")
		_coelho.position = Vector2(float(seat.get("chair_x0", 582)) + 8.0, float(seat.get("floor_y", 336)))  # pivô = o chão no meio da cadeira
		_coelho.z_index = BANDEJA_Z
		t._mundo.add_child(_coelho)
		var s := UiTema.sprite("night_w1_rabbit")
		_coelho.tocar(range(int(s.get("frames", 1))), float(s.get("fps", 2)), true)
	if not UiTema.sprite(ARENA + "_neon").is_empty():
		_neon = AnimSprite.new()
		_neon.definir(ARENA + "_neon")
		_neon.position = UiTema.pos(ARENA + "_neon")
		_neon.z_index = -99
		t._mundo.add_child(_neon)
		_neon.parar(0)
		_neon_s = 2.0 + float(t._rng.randi_range(0, 3))


## Todo quadro (vivo ou na entrada): o neon falha de vez em quando.
func passo_arena(delta: float) -> void:
	if _neon == null or not is_instance_valid(_neon) or _camadas != "":
		return
	_neon_s -= delta
	if _neon_s <= 0.0:
		_neon_s = 3.0 + float(t._rng.randi_range(0, 3))
		var s := UiTema.sprite(ARENA + "_neon")
		var seq: Array = (s.get("anim", {}) as Dictionary).get("falha", [0, 1, 0, 0, 1, 0])
		_neon.tocar(seq, 8.0, false, func() -> void: _neon.parar(0))


## Troca as 4 camadas da arena de uma vez (convenção `_dark_` das outras arenas: sem modulate). "" = o terraço.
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
	if _neon != null:
		_neon.visible = noite_arena


# ---------------------------------------------------------------- entrada
## O letreiro de entrada com a folha `entrance` no lugar dele. Nonato: o ginásio acende uma lâmpada por vez. `true` = a tela fica em "mundo".
func entrada(dados: Dictionary) -> bool:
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
	if lutador == "night_w1" and str(momento.get("when", "")) == "entrance" and not UiTema.sprite("fx_world_sheet").is_empty():
		# B3: o lençol é a entrada do Magno (relógio parado): depois do letreiro, 1 s (0,6 s se já foi vencido); o clique pula
		_sheet_dur = float(momento.get("sheet_s_short" if bool(t._bandido_conhecido()) else "sheet_s", 1.0))
		_sheet_ini = _dur
		_dur = _sheet_ini + _sheet_dur + 0.65
	t._mostrar_pular(true)
	return true


func passo(delta: float) -> void:
	t._pre_t += delta
	var tt: float = t._pre_t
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


## Acabou (ou o clique/ESC pulou): a arena volta para o terraço e ele entra em cena no idle (Nonato: já brilhando).
func terminar() -> void:
	if t._pre != "mundo":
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
	if lutador != "night_w1":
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
