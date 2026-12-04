extends SceneTree
## Fase 8b3 (Diretor de Arte): RINGUE DA LUA, a chave. PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b3.gd              (sprites + mockup)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b3.gd -- --no-assets  (só mockup)
## Depois: python tools/art/manifest_8b3.py (lê tools/art/fase8b3_sprites.json, que este script grava).
## Grava:
##   assets/sprites/ringue/arena_ringue_bg|crowd_back|crowd_front|ropes_side.png   (TELHADO DA CAIXA: telhado à noite, lua)
##   assets/sprites/ringue/ui_ringue_bracket.png + ui_ringue_slot_mystery|slot_won|slot_lock.png   (a CHAVE de 3 degraus)
##   assets/sprites/ui/icon_style_ringue_rasgado.png, icon_style_ringue_vinho.png   (estilos, com o carimbo do gato)
##   assets/sprites/opponents/portrait_opp_ringue_lobo(_silhouette).png, portrait_opp_ringue_vampiro(_silhouette).png
##     (fichas do Dossiê PROVISÓRIAS: o Artista de Personagens troca pelo recorte do sprite de luta; a silhueta guarda a pista)
##   docs/arte/mockups/fase8b3_ringue.png
## Contrato da arena = o das outras (manifest fight_layout): 640x360, y 0..45 ink liso (HUD), pés em y 318, pivôs 296/346,
## chão livre x 200..440, público da frente só nos cantos. MESMA geometria de ringue da regional/nacional (lona, postes,
## cordas), mas improvisado: lona azul de caminhão remendada, corda de varal com pregadores, postes de cano, estrado de palete.
## Textos pintados = constantes TXT_* [ROT] (docs/fases/fase8b3-textos.md): trocar e rodar de novo. Sem sangue.

const TXT_TOURNEY := "RINGUE DA LUA"          # [ROT] torneio (pichado na caixa e no topo da chave)
const TXT_ARENA := "TELHADO DA CAIXA"         # [ROT] arena_ringue_name (só no mockup; a arena não pinta o nome)
const TXT_TANK := "5000 L"                    # estêncil da caixa (número, não é texto do Roteirista)
const TXT_STEP := "DEGRAU %d"                 # [ROT] ringue_key_step curto (sem "º")
const TXT_MYSTERY := "???"                    # [ROT] campeão escondido
const TXT_WON := "VENCIDO"                    # [ROT] faixa do degrau vencido
const ID_LOBO := "opp_ringue_lobo"
const ID_VAMP := "opp_ringue_vampiro"

var ROOT := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var F := {}
var META := {}
var CHECKS := []

# ---------------------------------------------------------------- geometria do ringue (igual à regional/nacional)
const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const SKIRT_BOT := 357
const CROWD_Y := 180
const ROPES_Y := 196
const SPOT_C := Vector2(320, 300)
const MOON := Vector2(470, 116)
const MOON_R := 54.0
# chave (ui_ringue_bracket): vagas 36x36 (moldura), retrato 32x32 em +2,+2
const BR_SIZE := Vector2i(300, 160)
const BR_SLOTS := [Vector2i(22, 98), Vector2i(132, 62), Vector2i(242, 26)]

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	OUT = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	NO_ASSETS = OS.get_cmdline_user_args().has("--no-assets")
	L = load("res://tools/art/pixel_lib.gd").new()
	make_arena()
	make_bracket()
	make_styles()
	make_portraits()
	if not NO_ASSETS:
		var f := FileAccess.open(ROOT + "tools/art/fase8b3_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	mockup()
	for c in CHECKS:
		print(c)
	print("8b3: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; mockup em ", MOCK)
	quit()

# ================================================================== util
func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func save_sheet(id: String, rel: String, frames: Array, fps: float, pivot: Vector2i) -> void:
	F[id] = frames
	META[id] = {"rel": rel, "frame_size": [frames[0].get_width(), frames[0].get_height()], "frames": frames.size(),
		"fps": fps, "pivot": [pivot.x, pivot.y]}
	if NO_ASSETS:
		return
	var path := OUT + rel
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	strip(frames).save_png(path)

func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

func pmap(img: Image, x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[i]
			if ch != "." and leg.has(ch):
				L.P(img, x + i, y + j, leg[ch])

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func put(dst: Image, src: Image, pos: Vector2i, pivot: Vector2i) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), pos - pivot)

func put_k(dst: Image, src: Image, x: int, y: int, k: int) -> void:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	dst.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func kf(y: float) -> float:
	return (y - VPY) / (CANVAS_BOT - VPY)

func x_at(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * kf(y)

func cat_stamp(img: Image, x: int, y: int, c := "r2") -> void:
	## carimbo do gato 5x5 (orelhas baixas, sem ponta: o mesmo espírito do carimbo da Ronda)
	pmap(img, x, y, ["#...#", "##.##", "#####", "#.#.#", ".###."], {"#": c})

# ================================================================== ARENA: TELHADO DA CAIXA (Ringue da Lua)
var ARENA: Image
var RING_MASK: Image
var ROPES_FRONT: Image

func make_arena() -> void:
	var img: Image = L.blank(640, 360)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8303
	L.R(img, 0, 0, 640, 360, "ink")
	sky(img, rng)
	moon(img)
	city(img, rng)
	tank(img)
	stair_house(img)
	parapet_and_slab(img, rng)
	L.light(img, Rect2i(0, 236, 640, 124), SPOT_C, 330.0, 1.4, 2.0, -2, 1, 1.2)
	var ring := ring_layer()
	img.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	string_lights(img)
	ARENA = img
	RING_MASK = L.blank(640, 360)
	RING_MASK.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	check_contract(img)
	save_sheet("arena_ringue_bg", "ringue/arena_ringue_bg.png", [img], 0.0, Vector2i.ZERO)
	save_sheet("arena_ringue_crowd_back", "ringue/arena_ringue_crowd_back.png", crowd_back(), 4.0, Vector2i.ZERO)
	save_sheet("arena_ringue_crowd_front", "ringue/arena_ringue_crowd_front.png", crowd_front(), 4.0, Vector2i.ZERO)
	var ropes: Image = ROPES_FRONT.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	save_sheet("arena_ringue_ropes_side", "ringue/arena_ringue_ropes_side.png", [ropes], 0.0, Vector2i.ZERO)
	check_clear()

func check_contract(img: Image) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("arena_ringue: faixa do HUD (y 0..45) px fora do ink = %d" % bad)

func check_clear() -> void:
	var bad := 0
	for y in ROPES_FRONT.get_height():
		for x in range(200, 441):
			if ROPES_FRONT.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("arena_ringue_ropes_side: px dentro de x 200..440 = %d" % bad)
	var badf := 0
	for im in F["arena_ringue_crowd_front"]:
		for y in im.get_height():
			for x in range(138, 503):
				if im.get_pixel(x, y).a > 0.0:
					badf += 1
	CHECKS.append("arena_ringue_crowd_front: px dentro de x 138..502 = %d" % badf)

func sky(img: Image, rng: RandomNumberGenerator) -> void:
	## céu: ink no alto (emenda com o HUD), d1, b0 e b1 em dither perto do horizonte (luz da cidade); halo da lua
	for y in range(46, 240):
		for x in 640:
			var c := "ink"
			if y > 52 + 22 * bayer(x, y):
				c = "d1"
			if y > 120 + 40 * bayer(x, y):
				c = "b0"
			if y > 196 + 30 * bayer(x, y):
				c = "b1"
			var dm := (Vector2(x, y) - MOON).length()
			if dm > MOON_R and dm < MOON_R + 22.0 and (dm - MOON_R) / 22.0 < bayer(x, y) * 0.95:
				c = "b1" if c != "b1" else "b2"
			L.P(img, x, y, c)
	for i in 90:
		var sx := rng.randi_range(0, 639)
		var sy := rng.randi_range(50, 170)
		if (Vector2(sx, sy) - MOON).length() < MOON_R + 26.0:
			continue
		L.P(img, sx, sy, "cream" if i % 5 else "white")
		if i % 17 == 0:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				L.P(img, sx + d.x, sy + d.y, "g1")

func moon(img: Image) -> void:
	## lua cheia enorme, creme, mares em g3, borda iluminada em branco (cima/direita)
	for y in range(int(MOON.y - MOON_R) - 1, int(MOON.y + MOON_R) + 2):
		for x in range(int(MOON.x - MOON_R) - 1, int(MOON.x + MOON_R) + 2):
			var q := Vector2(x + 0.5, y + 0.5) - MOON
			if q.length() > MOON_R:
				continue
			var n := q / MOON_R
			var c := "cream"
			if n.dot(Vector2(0.6, -0.8)) > 0.7:
				c = "white"
			elif n.dot(Vector2(-0.6, 0.8)) > 0.72 and bayer(x, y) > 0.3:
				c = "g3"
			for m in [[Vector2(-16, -10), 13.0], [Vector2(12, 14), 16.0], [Vector2(-6, 26), 7.0], [Vector2(22, -18), 8.0],
					[Vector2(-30, 14), 6.0], [Vector2(4, -30), 5.0]]:
				var dm: float = (q - m[0]).length()
				if dm < m[1] and (dm < m[1] - 2.0 or bayer(x, y) > 0.5):
					c = "g3"
					if dm < m[1] * 0.4 and bayer(x, y) > 0.7:
						c = "g2"
			L.P(img, x, y, c)

func city(img: Image, rng: RandomNumberGenerator) -> void:
	## prédios ao longe (y ~150..240): longe = d2 (névoa), perto = d1 com quina pegando a lua; janelas acesas
	for pass_ in 2:
		var bx := -6
		rng.seed = 51 + pass_ * 7
		while bx < 640:
			var w := rng.randi_range(18, 40)
			var h := rng.randi_range(30, 74) if pass_ == 0 else rng.randi_range(14, 46)
			var top := 240 - h
			var cb := "d2" if pass_ == 0 else "d1"
			L.R(img, bx, top, w, 240 - top, cb)
			if pass_ == 1:
				L.R(img, bx + w - 1, top, 1, 240 - top, "b0")
			for wy in range(top + 4, 236, 6):
				for wx in range(bx + 3, bx + w - 3, 5):
					if rng.randf() < (0.12 if pass_ == 0 else 0.2):
						L.R(img, wx, wy, 2, 3, "y0" if rng.randf() < 0.7 else ("y1" if pass_ == 1 else "br2"))
			if rng.randf() < 0.3:
				L.R(img, bx + w / 2, top - 8, 1, 8, cb)
				L.R(img, bx + w / 2 - 3, top - 6, 7, 1, cb)        # antena de TV
			bx += w + rng.randi_range(0, 4)

func tank(img: Image) -> void:
	## caixa-d'água de concreto/fibra sobre torre de cano (esquerda), pichada com o nome do torneio
	var tx := 22
	var ty := 96
	var tw := 108
	var th := 74
	for k in [6, tw - 12]:
		L.R(img, tx + k, ty + th, 5, 240 - ty - th, "ink")
		L.R(img, tx + k + 1, ty + th, 3, 240 - ty - th, "st0")
		L.R(img, tx + k + 3, ty + th, 1, 240 - ty - th, "st1")
	L.line(img, tx + 10, ty + th + 4, tx + tw - 10, 236, "st0")
	L.line(img, tx + tw - 10, ty + th + 4, tx + 10, 236, "st0")
	L.R(img, tx + 4, ty + th + 22, tw - 8, 2, "st0")
	for y in range(ty, ty + th):
		for x in range(tx, tx + tw):
			var u := float(x - tx) / float(tw - 1)
			var c := "st1"
			if u > 0.74:
				c = "st2" if u < 0.92 else "st3"       # lado da lua
			elif u < 0.16:
				c = "st0"
			if (y - ty) % 12 == 0:
				c = {"st0": "d2", "st1": "st0", "st2": "st1", "st3": "st2"}[c]   # aros
			L.P(img, x, y, c)
	L.R(img, tx - 1, ty - 1, tw + 2, 1, "ink")
	L.R(img, tx - 3, ty - 6, tw + 6, 5, "ink"); L.R(img, tx - 2, ty - 5, tw + 4, 3, "st2"); L.R(img, tx - 2, ty - 5, tw + 4, 1, "st3")
	L.R(img, tx + 44, ty - 10, 18, 4, "ink"); L.R(img, tx + 45, ty - 9, 16, 2, "st1")
	L.R(img, tx - 1, ty, 1, th, "ink"); L.R(img, tx + tw, ty, 1, th, "ink")
	L.text(img, TXT_TANK, tx + 30, ty + 4, "st0")
	# pichação: nome do torneio em spray creme com sombra, e uma lua pichada
	L.text_center(img, TXT_TOURNEY, tx + tw / 2, ty + 30, "cream", 1, "d1")
	L.ring(img, tx + tw / 2 + 0.5, ty + 54.5, 8, 8, 1.2, "cream")
	L.ellipse(img, tx + tw / 2 + 3.5, ty + 52.5, 6, 6, "st1")
	# escada de marinheiro
	L.R(img, tx + tw - 4, ty - 4, 1, 240 - ty + 4, "g1")
	L.R(img, tx + tw + 1, ty - 4, 1, 240 - ty + 4, "g1")
	for ly in range(ty - 2, 240, 5):
		L.R(img, tx + tw - 4, ly, 6, 1, "g2")

func stair_house(img: Image) -> void:
	## casinha da escada (direita): porta entreaberta com luz amarela, lâmpada pelada, antena e um varal de verdade
	var x0 := 556
	var y0 := 156
	L.R(img, x0, y0, 90, 84, "ink"); L.R(img, x0 + 1, y0 + 1, 89, 83, "g0")
	L.R(img, x0 + 1, y0 + 1, 89, 3, "g1"); L.R(img, x0 - 2, y0 - 3, 94, 4, "ink"); L.R(img, x0 - 1, y0 - 2, 92, 2, "g2")
	for y in range(y0 + 8, 240, 7):
		L.R(img, x0 + 1, y, 89, 1, "d2")
	L.R(img, x0 + 18, y0 + 26, 26, 58, "ink")
	L.R(img, x0 + 19, y0 + 27, 24, 57, "br3")
	L.R(img, x0 + 19, y0 + 27, 24, 2, "y1")
	L.R(img, x0 + 30, y0 + 27, 13, 57, "br0")                # a folha da porta entreaberta
	L.R(img, x0 + 30, y0 + 27, 1, 57, "br1")
	L.R(img, x0 + 29, y0 + 16, 4, 5, "ink"); L.R(img, x0 + 30, y0 + 17, 2, 3, "y2")
	for d in [Vector2i(-2, 4), Vector2i(4, 4), Vector2i(-3, 1), Vector2i(5, 1)]:
		L.P(img, x0 + 30 + d.x, y0 + 17 + d.y, "y0")
	L.R(img, x0 + 60, y0 - 34, 1, 31, "st1")
	L.R(img, x0 + 52, y0 - 30, 17, 1, "st1"); L.R(img, x0 + 55, y0 - 24, 11, 1, "st1")

func parapet_and_slab(img: Image, rng: RandomNumberGenerator) -> void:
	## platibanda (y 236..250) e laje de concreto com emendas de piche e uma poça com a lua (fora do miolo)
	L.R(img, 0, 236, 640, 14, "g0")
	L.R(img, 0, 236, 640, 2, "g2"); L.R(img, 0, 238, 640, 1, "g1")
	for x in range(0, 640, 34):
		L.R(img, x, 239, 1, 11, "d2")
	L.R(img, 0, 250, 640, 1, "ink")
	for y in range(251, 360):
		for x in 640:
			var c := "d2" if bayer(x, y) < 0.55 else "g0"
			if posmod(x * 3 - (y - 251) * 5, 97) == 0 or (y - 251) % 23 == 0:
				c = "d1"                                    # emendas de piche
			L.P(img, x, y, c)
	for i in 160:
		L.P(img, rng.randi_range(0, 639), rng.randi_range(252, 359), "g1")
	# poças (cantos): reflexo da lua
	for p in [[Vector2(58, 300), 26.0], [Vector2(592, 286), 20.0]]:
		var c: Vector2 = p[0]
		var r: float = p[1]
		L.ellipse(img, c.x, c.y, r, r * 0.22, "b0")
		L.ellipse(img, c.x + r * 0.2, c.y, r * 0.35, r * 0.1, "b2")
		L.P(img, int(c.x + r * 0.2), int(c.y), "cream")

func string_lights(img: Image) -> void:
	## gambiarra de lâmpadas da caixa até a casinha, caindo em curva por cima do ringue (y 128..170, acima das cabeças)
	var a := Vector2(128, 132)
	var b := Vector2(560, 148)
	var prev := a
	var n := 60
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector2(0, 30.0 * sin(PI * t))
		L.line(img, int(prev.x), int(prev.y), int(p.x), int(p.y), "ink")
		prev = p
	for i in range(1, 12):
		var t := float(i) / 12.0
		var p := a.lerp(b, t) + Vector2(0, 30.0 * sin(PI * t))
		var x := int(p.x)
		var y := int(p.y)
		var on := i % 4 != 2                                  # uma queimada a cada 4
		L.R(img, x, y + 1, 1, 2, "ink")
		L.R(img, x - 1, y + 3, 3, 3, "ink")
		L.P(img, x, y + 4, "y2" if on else "g0")
		if on:
			for d in [Vector2i(-2, 4), Vector2i(2, 4), Vector2i(0, 7), Vector2i(-1, 6), Vector2i(1, 6)]:
				if bayer(x + d.x, y + d.y) > 0.3:
					L.P(img, x + d.x, y + d.y, "y0")

## Ringue improvisado (mesma geometria da regional): lona azul de caminhão remendada, estrado de palete, postes de cano,
## 3 cordas de varal com pregadores coloridos. Cantos: atrás fita (azul = você, vermelho = ele); frente, cobertor amarrado.
func ring_layer() -> Image:
	var img: Image = L.blank(640, 360)
	ROPES_FRONT = L.blank(640, 360)
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	# estrado de palete (no lugar da saia)
	L.R(img, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
	for y in range(CANVAS_BOT + 2, SKIRT_BOT):
		var k := (y - CANVAS_BOT - 2) % 5
		L.R(img, XL_B - 1, y, XR_B - XL_B + 3, 1, "br2" if k == 0 else ("br1" if k < 4 else "br0"))
	for x in range(XL_B + 20, XR_B, 54):
		L.R(img, x, CANVAS_BOT + 2, 6, SKIRT_BOT - CANVAS_BOT - 2, "br0")   # tacos do palete
		L.R(img, x, CANVAS_BOT + 2, 6, 1, "br1")
	# lona azul
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
		var xl := lerpf(xl_t, float(XL_B), t)
		var xr := lerpf(xr_t, float(XR_B), t)
		for x in range(int(round(xl)), int(round(xr)) + 1):
			var c := "b2" if bayer(x, y) < 0.8 else "b1"
			if posmod(x + y * 3, 41) == 0 or posmod(x - y * 2, 59) == 0:
				c = "b1"                                     # vincos
			L.P(img, x, y, c)
	L.R(img, XL_B, CANVAS_BOT, XR_B - XL_B + 1, 1, "b0")
	# remendos de fita silver tape e um retalho de lona laranja (fora do meio)
	for r in [Rect2i(182, 284, 18, 3), Rect2i(430, 318, 22, 3), Rect2i(250, 330, 3, 10), Rect2i(392, 270, 14, 2)]:
		L.R(img, r.position.x, r.position.y, r.size.x, r.size.y, "st2")
		L.R(img, r.position.x, r.position.y, r.size.x, 1, "st3")
	L.R(img, 146, 320, 26, 14, "br3"); L.R(img, 146, 320, 26, 1, "y0")
	for x in range(147, 172, 3):
		L.P(img, x, 333, "br1")
	# lua pintada à mão no meio da lona
	L.ring(img, 320.5, 300.5, 22, 7, 1.0, "white")
	L.ring(img, 326.5, 299.5, 18, 6, 1.0, "b2")
	L.light(img, Rect2i(0, CANVAS_TOP, 640, SKIRT_BOT - CANVAS_TOP + 1), SPOT_C, 250.0, 1.6, 1.6, -2, 1, 1.3)
	# postes de trás (cano) com fita azul / vermelha
	for p in [[Vector2i(int(round(xl_t)), CANVAS_TOP), "b"], [Vector2i(int(round(xr_t)), CANVAS_TOP), "r"]]:
		pipe_post(img, p[0], h_back, 3, p[1])
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var x0 := int(round(xl_t)) + 2
		var w := int(round(xr_t - xl_t)) - 3
		for x in range(x0, x0 + w):
			var sag := int(round(2.0 * sin(PI * float(x - x0) / w)))
			L.P(img, x, yb + sag, "cream")
			L.P(img, x, yb + sag + 1, "g2")
		for q in [0.13, 0.3, 0.47, 0.64, 0.81]:
			var qx := int(round(lerpf(xl_t, xr_t, q))) + i * 7
			var sag2 := int(round(2.0 * sin(PI * float(qx - x0) / w)))
			L.R(img, qx, yb + sag2 - 1, 1, 3, ["y0", "r2", "gr2", "b3"][(qx / 7) % 4])   # pregadores
	for side in [[XL_B, xl_t], [XR_B, xr_t]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for tgt in [img, ROPES_FRONT]:
			for i in 3:
				var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
				var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
				L.line(tgt, xf, yf, xb, yb, "cream")
				L.line(tgt, xf, yf + 1, xb, yb + 1, "g2")
				L.line(tgt, xf, yf + 2, xb, yb + 1, "ink")
			pipe_post(tgt, Vector2i(xf, CANVAS_BOT), POST_H, 5, "blanket")
	return img

func pipe_post(img: Image, base: Vector2i, h: int, w: int, pad: String) -> void:
	var x0 := base.x - w / 2
	L.R(img, x0 - 1, base.y - h - 2, w + 2, h + 3, "ink")
	L.R(img, x0, base.y - h - 1, w, h + 1, "st1")
	L.R(img, x0, base.y - h - 1, 1, h + 1, "st2")
	L.R(img, x0 + w - 1, base.y - h - 1, 1, h + 1, "st0")
	L.R(img, x0 - 1, base.y - h - 3, w + 2, 2, "st0")              # tampão do cano
	if pad == "blanket":
		# cobertor xadrez dobrado e amarrado com corda (frente)
		var top := base.y - h + 4
		var ph := int(h * 0.7)
		L.R(img, base.x - 5, top - 1, 11, ph + 2, "ink")
		for y in range(top, top + ph):
			for x in range(base.x - 4, base.x + 5):
				var chk := ((x - base.x + 8) / 3 + (y - top) / 4) % 2 == 0
				L.P(img, x, y, "r1" if chk else "r2")
				if (y - top) % 4 == 0 or (x - base.x + 8) % 3 == 0:
					L.P(img, x, y, "r0" if chk else "r1")
		L.R(img, base.x - 4, top, 1, ph, "r3")
		for k in [0.2, 0.5, 0.8]:
			L.R(img, base.x - 5, top + int(ph * k), 11, 1, "cream")
	else:
		var ramp := ["b0", "b1", "b2"] if pad == "b" else ["r0", "r1", "r2"]
		for k in 3:
			var yy := base.y - h + 3 + k * int(h * 0.3)
			L.R(img, x0 - 1, yy, w + 2, 4, "ink")
			L.R(img, x0, yy + 1, w, 2, ramp[1]); L.P(img, x0, yy + 1, ramp[2])
	L.R(img, x0 - 1, base.y - 1, w + 2, 2, "ink")

# ------------------------------------------------------------------ público: gente de capuz e sombras
func hooded(img: Image, x: int, feet: int, h: int, rim: String, arm: int, lamp := false) -> void:
	## figura de capuz, de frente para o ringue, sem rosto; borda direita pega a lua (rim). arm: 0 baixo, 1 erguido
	var top := feet - h
	var hr := maxi(4, h / 9)
	var cx := x
	var cy := top + hr
	L.ellipse(img, cx + 0.5, cy + 0.5, hr + 0.5, hr + 1.0, "ink")
	L.ellipse(img, cx + 0.5, cy + 1.5, hr - 1.5, hr - 1.5, "d1")       # boca do capuz (vazio, sem rosto)
	var sw := hr * 3 + 2
	L.ellipse(img, cx + 0.5, cy + hr + 3.5, sw / 2 + 0.5, 4, "ink")          # ombros caídos
	L.R(img, cx - sw / 2, cy + hr + 3, sw + 1, feet - cy - hr - 2, "ink")
	L.ellipse(img, cx + 0.5, cy + hr + 4.5, sw / 2 - 0.5, 3, "d1")
	L.R(img, cx - sw / 2 + 1, cy + hr + 4, sw - 1, feet - cy - hr - 4, "d1")
	L.R(img, cx - 1, cy + hr + 2, 3, 2, "ink")                                # vão do capuz sobre o peito
	L.R(img, cx + sw / 2, cy + hr, 1, (feet - cy - hr) / 2, rim)
	L.P(img, cx + hr, cy - hr + 2, rim); L.P(img, cx + hr + 1, cy, rim)
	if arm == 1:
		L.line(img, cx + sw / 2, cy + hr + 2, cx + sw / 2 + 4, cy - hr - 4, "ink")
		L.line(img, cx + sw / 2 + 1, cy + hr + 2, cx + sw / 2 + 5, cy - hr - 4, "d1")
		L.R(img, cx + sw / 2 + 3, cy - hr - 7, 3, 3, "ink")
	if lamp:
		L.P(img, cx - sw / 2 + 2, cy + hr + 6, "y2")
		L.P(img, cx - sw / 2 + 1, cy + hr + 6, "y0")

func crowd_back() -> Array:
	## em pé entre a platibanda e o ringue (pés y ~250..262). Camada em (0,180) 640x100, recortada onde o ringue fica na frente
	var frames := []
	for f in 2:
		var im: Image = L.blank(640, 100)
		var rng := RandomNumberGenerator.new()
		rng.seed = 333
		var x := 4
		while x < 640:
			var near := rng.randf() < 0.5
			var h := rng.randi_range(40, 50) if near else rng.randi_range(32, 40)
			var feet := (82 if near else 74) + rng.randi_range(0, 2)
			var arm := 1 if (f == 1 and rng.randf() < 0.45) else 0
			var bob := 1 if (f == 1 and arm == 0 and x % 3 == 0) else 0
			var lamp := rng.randf() < 0.12
			if x < 548:
				hooded(im, x, feet - bob, h, "b2" if near else "b1", arm, lamp)
			x += rng.randi_range(13, 22)
		for y in 100:
			for xx in 640:
				if RING_MASK.get_pixel(xx, y + CROWD_Y).a > 0.0:
					im.set_pixel(xx, y, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

func crowd_front() -> Array:
	## silhuetas grandes de capuz nos cantos (x < 138, x > 502), cortadas pela borda de baixo
	var frames := []
	for f in 2:
		var im: Image = L.blank(640, 48)
		var spots := [[14, 74], [56, 82], [104, 70], [528, 72], [576, 84], [622, 76]]
		for i in spots.size():
			var s: Array = spots[i]
			var bob := 1 if (f == 1 and i % 2 == 0) else 0
			hooded(im, s[0], 48 + 24 - bob, s[1], "b1", 1 if (f == 1 and i == 4) else 0)
		for y in 48:
			for x in range(138, 503):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

# ================================================================== a CHAVE de 3 degraus
func frame_slot(img: Image, p: Vector2i, gold: bool) -> void:
	L.R(img, p.x - 1, p.y - 1, 38, 38, "ink")
	L.R(img, p.x, p.y, 36, 36, "y0" if gold else "g2")
	L.R(img, p.x, p.y, 36, 1, "y1" if gold else "g3")
	L.R(img, p.x + 35, p.y, 1, 36, "br2" if gold else "g1")
	L.R(img, p.x + 1, p.y + 1, 34, 34, "ink")
	L.R(img, p.x + 2, p.y + 2, 32, 32, "d1")

func make_bracket() -> void:
	## moldura de papelão/compensado pregada com a chave riscada a giz: 3 vagas em escada (degrau 1 embaixo à esquerda,
	## degrau 3 no alto à direita, com moldura de ouro e o ???). Lua no canto. Os nomes ficam para a UI (texto), embaixo de cada vaga.
	var im: Image = L.blank(BR_SIZE.x, BR_SIZE.y)
	var w := BR_SIZE.x
	var h := BR_SIZE.y
	L.R(im, 0, 0, w, h, "ink")
	L.R(im, 1, 1, w - 2, h - 2, "d1")
	for y in range(2, h - 2):
		for x in range(2, w - 2):
			if bayer(x, y) > 0.9 and (x * 7 + y * 3) % 5 == 0:
				L.P(im, x, y, "d2")
	L.R(im, 1, 1, w - 2, 1, "d2")
	for c in [Vector2i(4, 4), Vector2i(w - 6, 4), Vector2i(4, h - 6), Vector2i(w - 6, h - 6)]:
		L.R(im, c.x, c.y, 2, 2, "g2")                       # pregos
	# lua no canto de cima à esquerda (o alto à direita é do degrau 3)
	L.ellipse(im, 26.5, 26.5, 14, 14, "cream")
	L.ellipse(im, 22.5, 23.5, 4, 4, "g3"); L.ellipse(im, 31.5, 31.5, 5, 4, "g3")
	L.ring(im, 26.5, 26.5, 17, 17, 1.0, "b0")
	# título: fita crepe com o nome do torneio
	var tw: int = L.text_w(TXT_TOURNEY, 1) + 12
	L.R(im, 52, 10, tw, 11, "cream"); L.R(im, 52, 20, tw, 1, "g3")
	L.text(im, TXT_TOURNEY, 58, 12, "ink")
	# linhas de giz da chave (degrau a degrau, subindo)
	for i in 2:
		var a: Vector2i = BR_SLOTS[i] + Vector2i(36, 18)
		var b: Vector2i = BR_SLOTS[i + 1] + Vector2i(0, 18)
		var mx := (a.x + b.x) / 2
		for seg in [[a, Vector2i(mx, a.y)], [Vector2i(mx, a.y), Vector2i(mx, b.y)], [Vector2i(mx, b.y), b]]:
			var p0: Vector2i = seg[0]
			var p1: Vector2i = seg[1]
			L.line(im, p0.x, p0.y, p1.x, p1.y, "g3")
		L.P(im, mx, b.y - 1, "g3")
	for i in 3:
		var p: Vector2i = BR_SLOTS[i]
		frame_slot(im, p, i == 2)
		var lab := TXT_STEP % (i + 1)
		var lw: int = L.text_w(lab, 1)
		L.text(im, lab, p.x + 18 - lw / 2, p.y - 10, "y1" if i == 2 else "g3")
		# plaquinha para o nome (a UI escreve por cima): 70x11, centrada embaixo da vaga
		L.R(im, p.x - 17, p.y + 39, 70, 11, "ink"); L.R(im, p.x - 16, p.y + 40, 68, 9, "d2")
	# estrelinha de giz no degrau 3
	for d in [Vector2i(0, -3), Vector2i(0, 3), Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, 0)]:
		L.P(im, BR_SLOTS[2].x + 44 + d.x, BR_SLOTS[2].y + 4 + d.y, "y1")
	save_sheet("ui_ringue_bracket", "ringue/ui_ringue_bracket.png", [im], 0.0, Vector2i.ZERO)
	# ??? do campeão: fundo noite com a lua vermelha escondida atrás e o ??? (32x32)
	var m: Image = L.blank(32, 32)
	L.R(m, 0, 0, 32, 32, "d1")
	for y in 32:
		for x in 32:
			if (Vector2(x, y) - Vector2(16, 13)).length() < 11 and bayer(x, y) < 0.5:
				L.P(m, x, y, "r0")
	L.ellipse(m, 16.5, 30, 12, 9, "ink")
	L.ellipse(m, 16.5, 15, 6, 7, "ink")
	L.text_center(m, TXT_MYSTERY, 16, 10, "y1", 1, "ink")
	save_sheet("ui_ringue_slot_mystery", "ringue/ui_ringue_slot_mystery.png", [m], 0.0, Vector2i.ZERO)
	# faixa VENCIDO por cima da vaga (36x36, transparente em cima)
	# 48x36: a fita passa 6 px para cada lado da moldura (desenhar em vaga - (6,0))
	var won: Image = L.blank(48, 36)
	var ww: int = L.text_w(TXT_WON, 1) + 6
	var wx := 24 - ww / 2
	L.R(won, wx, 25, ww, 10, "ink"); L.R(won, wx + 1, 26, ww - 2, 8, "r1"); L.R(won, wx + 1, 26, ww - 2, 1, "r2")
	L.text_center(won, TXT_WON, 24, 27, "cream", 1)
	cat_stamp(won, 35, 2, "r2")
	save_sheet("ui_ringue_slot_won", "ringue/ui_ringue_slot_won.png", [won], 0.0, Vector2i.ZERO)
	# vaga trancada (ainda não chegou nesse degrau): escurece em dither e um cadeado pequeno
	var lk: Image = L.blank(36, 36)
	for y in range(2, 34):
		for x in range(2, 34):
			if bayer(x, y) < 0.5:
				lk.set_pixel(x, y, L.C.ink)
	pmap(lk, 13, 11, ["..###..", ".#...#.", ".#...#.", "#######", "#yyyyy#", "#yy#yy#", "#yy#yy#", "#yyyyy#", "#######"],
		{"#": "ink", "y": "g2"})
	L.R(lk, 14, 12, 1, 2, "g2"); L.R(lk, 18, 12, 1, 2, "g2"); L.R(lk, 15, 11, 3, 1, "g2")
	save_sheet("ui_ringue_slot_lock", "ringue/ui_ringue_slot_lock.png", [lk], 0.0, Vector2i.ZERO)

# ================================================================== estilos (16x16, com o carimbo do gato)
func make_styles() -> void:
	# CALÇÃO RASGADO (Clóvis): calção cinza-escuro com 3 rasgos de garra mostrando o forro claro
	var a: Image = L.blank(16, 16)
	pmap(a, 1, 2, [
		".yyyyyyyyyy.",
		".mmmmmmmmmm.",
		".mMmmmmmmmL.",
		"mMMmmmmmmmLm",
		"mMMmmm.mmmLm",
		"mMMmm...mmLm",
		"mMMm.....mLm",
		"mMM.......Lm",
		"mmm.......mm",
	], {"y": "y0", "m": "st0", "M": "d2", "L": "st1"})
	for k in 3:
		for t in 5:
			L.P(a, 3 + k * 2 + t / 2, 5 + t, "g3")
		L.P(a, 3 + k * 2, 5, "white")
	L.R(a, 9, 10, 2, 1, "g1")
	a = ol(a)
	cat_stamp(a, 10, 10, "r2")
	save_sheet("icon_style_ringue_rasgado", "ui/icon_style_ringue_rasgado.png", [a], 0.0, Vector2i.ZERO)
	# FAIXA VINHO (Lúcio): faixa de cabeça vinho com nó e as 2 pontas caindo
	var b: Image = L.blank(16, 16)
	pmap(b, 1, 3, [
		"..wwwwwwwww...",
		".WWWWWWWWWWWw.",
		".dddddddddWWWk",
		"..........kkWk",
		"...........WWk",
		"..........kW.k",
		"..........W..W",
		".........kW..W",
		".........W....",
	], {"w": "p1", "W": "r1", "d": "r0", "k": "p0"})
	b = ol(b)
	cat_stamp(b, 1, 10, "y1")
	save_sheet("icon_style_ringue_vinho", "ui/icon_style_ringue_vinho.png", [b], 0.0, Vector2i.ZERO)

# ================================================================== fichas do Dossiê (retrato + silhueta, 32x32)
func bg32() -> Image:
	var im: Image = L.blank(32, 32)
	im.fill(L.col("d1"))
	for y in range(20, 32):
		for x in 32:
			if (x + y) % 2 == 0:
				L.P(im, x, y, "b0")
	return im

func lobo_layer() -> Image:
	## síndico lobisomem: cabeça de lobo cinza-pardo, orelhas em pé, focinho para a direita, olho amarelo;
	## camisa social clara com o crachá no cordão (a pista do "homem do crachá"). PROVISÓRIO até o Artista.
	var im: Image = L.blank(32, 32)
	L.ellipse(im, 15.5, 33, 13, 9, "cream")                    # camisa
	L.R(im, 15, 26, 1, 6, "g3")
	L.line(im, 11, 24, 15, 29, "b1"); L.line(im, 20, 24, 16, 29, "b1")   # cordão
	L.R(im, 13, 28, 6, 4, "white"); L.R(im, 14, 29, 4, 1, "b2")         # crachá
	L.ellipse(im, 15.5, 22, 7, 4, "br1")                       # pescoço peludo
	L.ellipse(im, 14.5, 14.5, 8, 8, "g1")                      # cabeça
	L.ellipse(im, 13.5, 16.5, 6, 6, "g0")
	L.R(im, 18, 15, 9, 5, "g1"); L.R(im, 18, 18, 8, 2, "g2"); L.R(im, 25, 14, 3, 2, "ink")   # focinho e nariz
	L.R(im, 19, 20, 6, 1, "d2")
	pmap(im, 7, 2, ["#....#..", "##...##.", "#M#..#M#", "#MM#.#MM#"], {"#": "g0", "M": "br2"})   # orelhas
	L.R(im, 18, 12, 3, 2, "y1"); L.P(im, 19, 12, "ink")      # olho
	L.R(im, 17, 11, 5, 1, "g0")
	for k in 4:
		L.P(im, 7 + k * 2, 21 - k % 2, "g2")                    # pelo do queixo
	return ol(im)

func vamp_layer() -> Image:
	## vampiro poeta, 50 e poucos: cabelo preto comprido com mecha caída, olheira e delineador, pele morena-pálida,
	## gola alta da capa com forro VINHO (a pista do "homem de capa"). PROVISÓRIO até o Artista.
	var im: Image = L.blank(32, 32)
	L.ellipse(im, 15.5, 34, 15, 10, "ink")                     # capa
	pmap(im, 3, 19, ["RR..........RR...", "RRR........RRRR..", "RRRR......RRRRR..", ".RRRR....RRRRR..."], {"R": "r0"})
	L.line(im, 4, 19, 8, 25, "p0"); L.line(im, 27, 19, 22, 25, "p0")
	L.R(im, 13, 21, 6, 5, "sk1")                               # pescoço
	L.ellipse(im, 15.5, 14.5, 6, 7.5, "sk1")                   # rosto
	L.ellipse(im, 13.5, 15.5, 4, 6, "sk0")
	L.R(im, 17, 13, 3, 1, "ink"); L.P(im, 19, 14, "ink")      # olho com delineador
	L.R(im, 17, 15, 3, 1, "p0")                                # olheira
	L.R(im, 16, 19, 3, 1, "sk0")                               # boca fechada
	L.line(im, 18, 11, 21, 11, "d2")                           # ruga da testa
	# cabelo preto comprido, mecha caída na testa
	L.ellipse(im, 14.5, 9.5, 8, 5, "ink")
	L.R(im, 7, 9, 4, 16, "ink"); L.R(im, 8, 10, 2, 14, "d1")
	pmap(im, 15, 9, ["#####.", ".####.", "..##..", "..#...", "..#..."], {"#": "ink"})
	L.P(im, 12, 6, "d2"); L.P(im, 14, 5, "d2")
	return ol(im)

func make_portraits() -> void:
	for spec in [[ID_LOBO, lobo_layer(), "lobo"], [ID_VAMP, vamp_layer(), "vamp"]]:
		var id: String = spec[0]
		var lay: Image = spec[1]
		var por := bg32()
		por.blend_rect(lay, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
		save_sheet("portrait_" + id, "opponents/portrait_%s.png" % id, [por], 0.0, Vector2i.ZERO)
		var sil := bg32()
		for y in 32:
			for x in 32:
				if lay.get_pixel(x, y).a > 0.0:
					sil.set_pixel(x, y, L.C.ink)
		if spec[2] == "lobo":
			L.R(sil, 13, 28, 6, 4, "white"); L.R(sil, 14, 29, 4, 1, "b2")   # só o crachá
			L.P(sil, 19, 12, "y1")                                         # e um brilho de olho
		else:
			pmap(sil, 3, 19, ["RR..........RR...", "RRR........RRRR..", "RRRR......RRRRR..", ".RRRR....RRRRR..."], {"R": "r0"})
			L.line(sil, 4, 19, 8, 25, "p0"); L.line(sil, 27, 19, 22, 25, "p0")   # só o forro da gola
		save_sheet("portrait_%s_silhouette" % id, "opponents/portrait_%s_silhouette.png" % id, [sil], 0.0, Vector2i.ZERO)

# ================================================================== mockup
const PIV := Vector2i(56, 98)

func scene_base(f: int) -> Image:
	var sc: Image = ARENA.duplicate()
	sc.blend_rect(F["arena_ringue_crowd_back"][f], Rect2i(0, 0, 640, 100), Vector2i(0, CROWD_Y))
	return sc

func scene_front(sc: Image, f: int) -> void:
	var r: Image = F["arena_ringue_ropes_side"][0]
	sc.blend_rect(r, Rect2i(Vector2i.ZERO, r.get_size()), Vector2i(0, ROPES_Y))
	sc.blend_rect(F["arena_ringue_crowd_front"][f], Rect2i(0, 0, 640, 48), Vector2i(0, 312))

func fighter(sc: Image, paths: Array, p: Vector2i, flip: bool) -> void:
	for path in paths:
		if not FileAccess.file_exists(ROOT + path):
			continue
		var fr := load_png(ROOT + path).get_region(Rect2i(0, 0, 112, 104))
		if flip:
			fr.flip_x()
		put(sc, fr, p, PIV)

func shadow_at(sc: Image, p: Vector2i) -> void:
	var sp := ROOT + "assets/sprites/fight/fight_shadow.png"
	if FileAccess.file_exists(sp):
		var s := load_png(sp)
		sc.blend_rect(s, Rect2i(0, 0, 48, 8), p - Vector2i(24, 4))

func hud(img: Image, opp: String) -> void:
	L.panel(img, 6, 6, 34, 34, "b0"); L.panel(img, 600, 6, 34, 34, "r0")
	L.text(img, "???", 46, 6, "cream", 1)
	L.text_right(img, opp, 594, 6, "cream", 1)
	L.bar(img, 46, 16, 236, 12, 0.7, "gr2")
	L.bar(img, 358, 16, 236, 12, 0.55, "r2")
	L.panel(img, 292, 4, 56, 32, "d1")
	L.text_center(img, "1", 320, 9, "g2", 1)
	L.text_center(img, "52", 320, 19, "y1", 2)
	img.blend_rect(F["portrait_" + ID_LOBO][0], Rect2i(0, 0, 32, 32), Vector2i(601, 7))

func mockup() -> void:
	var W := 8 + 2 * 648
	var H := 34 + 368 + 420
	var board: Image = L.blank(W, H)
	L.R(board, 0, 0, W, H, "d1")
	label(board, "FASE 8B3 - %s: %s (TELHADO, CAIXA DE ÁGUA, LUA ENORME, GENTE DE CAPUZ). PLACEHOLDER POR CÓDIGO" % [TXT_TOURNEY, TXT_ARENA], 8, 6, "y1")
	label(board, "LUTA (VULTO X DUBLÊ DO LOBO: O LOBISOMEM E O VAMPIRO SÃO DO ARTISTA DE PERSONAGENS)", 8, 20, "g3")
	label(board, "VAZIA (FUNDO + PÚBLICO VIBRANDO + CORDAS)", 656, 20, "g3")
	var vb := "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_"
	for panel in 2:
		var sc := scene_base(panel)
		if panel == 0:
			shadow_at(sc, Vector2i(296, 318)); shadow_at(sc, Vector2i(346, 318))
			fighter(sc, [vb + "body.png", vb + "head_short.png"], Vector2i(296, 318), false)
			fighter(sc, ["assets/sprites/opponents/opp_alley_apagao/opp_alley_apagao_idle.png"], Vector2i(346, 318), true)
		scene_front(sc, panel)
		if panel == 0:
			hud(sc, "O HOMEM DO CRACHÁ")
		board.blit_rect(sc, Rect2i(0, 0, 640, 360), Vector2i(8 + panel * 648, 34))
	# embaixo: a chave em 2x (degrau 1 vencido, 2 aberto, 3 trancado com ???), estados, estilos e fichas
	var y0 := 34 + 368
	label(board, "A CHAVE (2X): DEGRAU 1 VENCIDO, DEGRAU 2 ABERTO, DEGRAU 3 = ??? TRANCADO. NOMES NAS PLAQUINHAS = TEXTO DA UI", 8, y0, "y1")
	var br: Image = F["ui_ringue_bracket"][0].duplicate()
	var s0: Vector2i = BR_SLOTS[0] + Vector2i(2, 2)
	var s1: Vector2i = BR_SLOTS[1] + Vector2i(2, 2)
	var s2: Vector2i = BR_SLOTS[2] + Vector2i(2, 2)
	br.blend_rect(F["portrait_" + ID_LOBO][0], Rect2i(0, 0, 32, 32), s0)
	br.blend_rect(F["ui_ringue_slot_won"][0], Rect2i(0, 0, 48, 36), BR_SLOTS[0] - Vector2i(6, 0))
	br.blend_rect(F["portrait_%s_silhouette" % ID_VAMP][0], Rect2i(0, 0, 32, 32), s1)
	br.blend_rect(F["ui_ringue_slot_mystery"][0], Rect2i(0, 0, 32, 32), s2)
	br.blend_rect(F["ui_ringue_slot_lock"][0], Rect2i(0, 0, 36, 36), BR_SLOTS[2])
	for i in 3:
		var nm: String = ["CLÓVIS BARRETO", "O HOMEM DE CAPA", "???"][i]
		var p: Vector2i = BR_SLOTS[i]
		L.text_center(br, nm, p.x + 18, p.y + 41, "cream", 1)
	put_k(board, br, 8, y0 + 14, 2)
	var x := 624
	var yy := y0 + 14
	label(board, "PEÇAS (4X): ??? / VENCIDO / TRANCADO", x, yy, "cream")
	put_k(board, F["ui_ringue_slot_mystery"][0], x, yy + 12, 4)
	put_k(board, F["ui_ringue_slot_won"][0], x + 150, yy + 12, 4)
	put_k(board, F["ui_ringue_slot_lock"][0], x + 356, yy + 12, 4)
	yy += 166
	label(board, "DOSSIÊ (4X): LOBO / SILHUETA (PISTA: CRACHÁ) / VAMPIRO / SILHUETA (PISTA: FORRO VINHO)", x, yy, "cream")
	var k := 0
	for id in ["portrait_" + ID_LOBO, "portrait_%s_silhouette" % ID_LOBO, "portrait_" + ID_VAMP, "portrait_%s_silhouette" % ID_VAMP]:
		put_k(board, F[id][0], x + k * 136, yy + 12, 4)
		k += 1
	yy += 152
	label(board, "ESTILOS (4X E 1X): CALÇÃO RASGADO / FAIXA VINHO, COM O CARIMBO DO GATO", x, yy, "cream")
	put_k(board, F["icon_style_ringue_rasgado"][0], x, yy + 10, 4)
	put_k(board, F["icon_style_ringue_vinho"][0], x + 80, yy + 10, 4)
	board.blend_rect(F["icon_style_ringue_rasgado"][0], Rect2i(0, 0, 16, 16), Vector2i(x + 160, yy + 34))
	board.blend_rect(F["icon_style_ringue_vinho"][0], Rect2i(0, 0, 16, 16), Vector2i(x + 184, yy + 34))
	board.save_png(MOCK + "fase8b3_ringue.png")
