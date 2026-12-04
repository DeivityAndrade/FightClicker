extends SceneTree
## Fase 8b3 (Diretor de Arte): camada de rua da LENDA NÍVEL 6 (D6). PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b3_rua.gd              (sprite + prancha)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b3_rua.gd -- --no-assets  (só prancha)
## Depois: python tools/art/manifest_8b3_rua.py (registra a camada; idempotente).
## Por que uma chave nova: o `whole_street` já é a camada do nível 5 desde a Ronda 2a (direcao-visual §36.4). O nível 6 ganha
## a camada `moon_vigil` POR CIMA das do 5 (cumulativa): a rua toda sabe do RINGUE DA LUA e faz vigília.
##   - estêncil da lua vermelha + RINGUE / DA LUA na porta de enrolar 07 (embaixo da marquise, fora do caminho do vulto)
##   - 2 lambe-lambes da lua vermelha no muro do terreno (canto esquerdo, embaixo da capa)
##   - velas em lata na base das fachadas (vigília), fora das poças dos ladrões
##   - 3 vizinhos de capuz na laje do sobrado olhando para a lua (borda pegando a lua, um com lanterna)
## Lê assets/sprites/minigame/ronda_bg.png e as 4 camadas (não as refaz). Grava:
##   assets/sprites/minigame/ronda_layer_moon_vigil.png (640x360 em 0,0)
##   docs/arte/mockups/fase8b3_whole_street.png (nível 5 x nível 6 em 1x + recortes em 3x)

const TXT_DOOR := ["RINGUE", "DA LUA"]   # [ROT] nome do torneio (o mesmo da caixa d'água da arena)
const BAND := "r2"
const BAND_HI := "r3"

# contrato da rua (igual ao make_arte_ronda.gd / manifest minigame_layout.ronda)
const HUD_H := 36
const WALK_Y := 196
const THIEF_Y := 314
const CURB_Y := 330
const MOON := Vector2i(552, 70)
const MOON_R := 24
const ROOF_POSE := Vector2i(552, 114)
const OCC := {"tire": [26, 146, 192, 166], "bike": [256, 346, 392, 366], "gate": [494, 546, 592, 566]}

var ROOT := ""
var NO_ASSETS := false
var L
var CHECKS := []

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://").replace("\\", "/")
	for a in OS.get_cmdline_user_args():
		if a == "--no-assets":
			NO_ASSETS = true
	if not ROOT.ends_with("/"):
		ROOT += "/"
	L = load(ROOT + "tools/art/pixel_lib.gd").new()
	var bg := load_png("assets/sprites/minigame/ronda_bg.png")
	var lv5: Image = bg.duplicate()
	for k in ["graffiti", "banner", "kid_ears", "whole_street"]:
		blend(lv5, load_png("assets/sprites/minigame/ronda_layer_%s.png" % k))
	var lay := layer_moon_vigil()
	check(lay)
	var lv6: Image = lv5.duplicate()
	blend(lv6, lay)
	if not NO_ASSETS:
		lay.save_png(ROOT + "assets/sprites/minigame/ronda_layer_moon_vigil.png")
	mockup(lv5, lv6)
	for c in CHECKS:
		print(c)
	print("8b3 rua: ok")
	quit()

func load_png(rel: String) -> Image:
	var im := Image.load_from_file(ROOT + rel)
	im.convert(Image.FORMAT_RGBA8)
	return im

func blend(dst: Image, src: Image, at := Vector2i.ZERO) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), at)

func ol_keep(src: Image) -> Image:
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < src.get_width() and p.y < src.get_height() and src.get_pixel(p.x, p.y).a > 0.0:
					out.set_pixel(x, y, L.col("ink"))
					break
	return out

# ================================================================== a camada
func layer_moon_vigil() -> Image:
	var im: Image = L.blank(640, 360)
	door_stencil(im, 266, 232)
	for p in [Vector2i(8, 208), Vector2i(26, 212)]:
		poster(im, p.x, p.y)
	for x in [40, 118, 250, 338, 462, 534]:
		candle(im, x, 266)
	var w: Image = L.blank(640, 360)
	watcher(w, 396, 94, false)
	watcher(w, 418, 94, true)
	watcher(w, 444, 94, false)
	blend(im, ol_keep(w))
	return im

## Lua vermelha a estêncil com o vulto de capuz na frente (a mesma leitura da pose do telhado) + RINGUE / DA LUA em creme,
## escorridos. Na porta de enrolar 07, embaixo da marquise.
func door_stencil(im: Image, x: int, y: int) -> void:
	var cx := x + 9
	var cy := y + 10
	moon_emblem(im, cx, cy, 9.5)
	for i in 5:   # spray falhado na borda
		L.P(im, cx + int(round(cos(0.4 + i * 1.3) * 10)), cy + int(round(sin(0.4 + i * 1.3) * 10)), "r1")
	for d in [[cx - 6, 3], [cx + 5, 4]]:   # escorridos
		L.R(im, d[0], cy + 8, 1, d[1], "r1")
	var tx := x + 23
	L.text(im, TXT_DOOR[0], tx, y + 3, "cream")
	L.text(im, TXT_DOOR[1], tx + 3, y + 12, "cream")
	L.R(im, tx + 4, y + 10, 1, 2, "g3")
	L.R(im, tx + 20, y + 19, 1, 3, "g3")

## Disco vermelho com a silhueta de capuz (orelhas largas, ombros) recortada no disco. r = raio.
func moon_emblem(im: Image, cx: int, cy: int, r: float) -> void:
	var hr := r * 0.36
	var hy := cy + r * 0.12
	for yy in range(int(cy - r) - 1, int(cy + r) + 2):
		for xx in range(int(cx - r) - 1, int(cx + r) + 2):
			var dx := float(xx - cx)
			var dy := float(yy - cy)
			if dx * dx + dy * dy > r * r:
				continue
			var c := "r1" if (dx + 1.5) * (dx + 1.5) + (dy + 1.5) * (dy + 1.5) > (r - 1.6) * (r - 1.6) else BAND
			if (dx + 2) * (dx + 2) + (dy + 2) * (dy + 2) < (r * 0.45) * (r * 0.45):
				c = BAND_HI
			var hx := dx
			var hyy := float(yy) - hy
			var head := hx * hx + hyy * hyy <= hr * hr
			var ear := hyy < -hr * 0.4 and hyy > -hr * 1.75 and absf(hx) <= hr + 0.5 and absf(hx) >= hr * 0.2 				and (absf(hx) - hr * 0.2) >= (-hyy - hr * 0.4) * 0.5
			var body := float(yy) >= hy + hr * 0.7 and absf(hx) <= hr * 1.1 + (float(yy) - hy - hr * 0.7) * 1.1
			if head or ear or body:
				c = "ink"
			L.P(im, xx, yy, c)

## Lambe-lambe 14x18: papel creme, o emblema da lua, 2 risquinhos (o "texto" miúdo), canto descolado.
func poster(im: Image, x: int, y: int) -> void:
	L.R(im, x, y, 14, 18, "cream")
	L.R(im, x, y, 14, 1, "white")
	L.R(im, x, y + 17, 14, 1, "g3")
	moon_emblem(im, x + 7, y + 7, 5.0)
	L.R(im, x + 2, y + 14, 10, 1, "ink")
	L.R(im, x + 4, y + 16, 6, 1, "g2")
	L.P(im, x + 13, y + 17, "g2"); L.P(im, x + 12, y + 17, "g3"); L.P(im, x + 13, y + 16, "g3")

## Vela em lata (vigília): lata 4x5 de aço, vela creme, chama y2/y1, halo y0 em xadrez (raio 3).
func candle(im: Image, x: int, base: int) -> void:
	for yy in range(base - 12, base + 2):
		for xx in range(x - 4, x + 5):
			var d := Vector2(xx - x, (yy - (base - 7)) * 0.8).length()
			if d > 2.5 and d < 4.6 and (xx + yy) % 2 == 0:
				L.P(im, xx, yy, "y0")
	L.R(im, x - 2, base - 4, 5, 5, "st2")
	L.R(im, x - 2, base - 4, 1, 5, "st3")
	L.R(im, x + 2, base - 4, 1, 5, "st0")
	L.R(im, x - 2, base - 4, 5, 1, "st1")
	L.R(im, x - 1, base - 6, 2, 2, "cream")
	L.P(im, x, base - 8, "y1")
	L.P(im, x, base - 7, "y2")
	L.P(im, x - 1, base - 7, "y1")

## Vizinho de capuz na laje (do peito para cima, por trás da platibanda): capuz de orelhas largas, sem rosto (abertura
## escura com a faixa vermelha do vulto), borda direita pegando a lua (b2). Um segura a lanterna. 13x15, pés = base.
const WATCHER := [
	"..#.......#..",
	"..##.....##..",
	"..###...###..",
	"..#########..",
	".###########.",
	".##rrrrrrr##.",
	".##kkkkkkk##.",
	"..##kkkkk##..",
	"...#######...",
	"....#####....",
	".###########.",
	"#############",
	"#############",
	"#############",
	"#############",
]
func watcher(im: Image, x: int, feet_y: int, lantern: bool) -> void:
	var h := WATCHER.size()
	for r in h:
		var row: String = WATCHER[r]
		var last := row.rfind("#")
		for c in row.length():
			var ch := row[c]
			if ch == ".":
				continue
			var col := "d1"
			if ch == "r":
				col = BAND
			elif ch == "k":
				col = "ink"
			elif c == last and r != 9:
				col = "b2"
			L.P(im, x - 6 + c, feet_y - h + r, col)
	if lantern:
		L.R(im, x + 7, feet_y - 4, 2, 3, "g1")
		L.P(im, x + 8, feet_y - 5, "y2")
		L.P(im, x + 8, feet_y - 6, "y1")
		L.P(im, x + 9, feet_y - 7, "y0")

# ================================================================== conferência do contrato
func check(lay: Image) -> void:
	var zones := {
		"HUD y<36": Rect2i(0, 0, 640, HUD_H),
		"asfalto y>=336": Rect2i(0, 336, 640, 24),
		"pose do telhado": Rect2i(ROOF_POSE.x - 20, ROOF_POSE.y - 60, 40, 62),
	}
	for k in OCC:
		var o: Array = OCC[k]
		zones["vulto " + k] = Rect2i(o[0] - 12, WALK_Y - 52, o[1] - o[0] + 24, 54)
		zones["ladrão " + k] = Rect2i(o[2] - 22, THIEF_Y - 46, 44, 50)
		zones["queda " + k] = Rect2i(o[3] - 14, THIEF_Y - 46, 28, 50)
	var moon := 0
	for y in 360:
		for x in 640:
			if lay.get_pixel(x, y).a > 0.0 and Vector2(x - MOON.x, y - MOON.y).length() <= MOON_R + 4:
				moon += 1
	CHECKS.append("lua: %d px (meta 0)" % moon)
	for k in zones:
		var r: Rect2i = zones[k]
		var n := 0
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if x >= 0 and y >= 0 and x < 640 and y < 360 and lay.get_pixel(x, y).a > 0.0:
					n += 1
		CHECKS.append("%s: %d px (meta 0)" % [k, n])

# ================================================================== prancha
func mockup(lv5: Image, lv6: Image) -> void:
	var W := 1300
	var crops := [Rect2i(256, 200, 110, 74), Rect2i(370, 66, 100, 40), Rect2i(0, 200, 140, 76)]
	var H := 34 + 360 + 20 + 74 * 3 + 20
	var m: Image = L.blank(W, H)
	m.fill(L.col("d1"))
	L.text(m, "FASE 8B3 - RUA DA RONDA NA LENDA NÍVEL 6: CAMADA MOON_VIGIL (POR CIMA DAS DO NÍVEL 5)", 8, 6, "y1", 1, "ink")
	L.text(m, "NÍVEL 5 (COMO ESTAVA)", 8, 22, "cream", 1, "ink")
	L.text(m, "NÍVEL 6: LUA VERMELHA NA PORTA 07, LAMBE-LAMBES, VELAS, VIZINHOS DE CAPUZ NA LAJE", 656, 22, "cream", 1, "ink")
	blend(m, lv5, Vector2i(8, 32))
	blend(m, lv6, Vector2i(652, 32))
	var y0 := 32 + 360 + 10
	L.text(m, "RECORTES DO NÍVEL 6 EM 3X:", 8, y0, "cream", 1, "ink")
	var x := 8
	for r in crops:
		var c: Image = lv6.get_region(r)
		c.resize(r.size.x * 3, r.size.y * 3, Image.INTERPOLATE_NEAREST)
		if x + c.get_width() > W:
			break
		blend(m, c, Vector2i(x, y0 + 12))
		x += c.get_width() + 10
	DirAccess.make_dir_recursive_absolute(ROOT + "docs/arte/mockups")
	m.save_png(ROOT + "docs/arte/mockups/fase8b3_whole_street.png")
