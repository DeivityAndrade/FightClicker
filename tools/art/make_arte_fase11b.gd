extends SceneTree
## Fase 11b (Diretor de Arte): ARTE FINAL do fim (segue a amostra aprovada docs/arte/mockups/fase11b_amostra.png; aprovado não mexe).
## PLACEHOLDER gerado por código, 100% original. Paleta do jogo (45 cores + pérola pe0..pe3 do dojo); sem modulate, sem alfa parcial.
## Nada verde, nada de sombra preta, de brasa ou brilho dourado, de tiro/bala/sangue. A única luz quente é o amarelo da lâmpada.
##
## NÃO faz pose de personagem: o discípulo e o busto do John da foto são do Artista de Personagens e entram por código em tempo de
## jogo. Na prancha, a prévia da foto usa os bustos recortados da AMOSTRA aprovada (só para conferir o encaixe).
##
## Grava (um sprite por arquivo, tamanhos fixos):
##   assets/sprites/ending/   final_photo_bg, final_photo_frame, hand_pin_photo, paper_wipe_garage, paper_wipe_screen,
##                            credits_page_tile, credits_thread, credits_thread_span, credits_pin, credits_portrait_frame,
##                            credits_portrait_frame_old, credits_old_photo_pencil, credits_john_young_pencil,
##                            credits_lamp_light, credits_text_band
##   assets/sprites/menu/     menu_item_foto_final (cartão; a foto entra por código em (8,4))
##   assets/sprites/ui/mural/ ui_mural_seal_john, ui_mural_seal_john_text, ui_seal_john (9-slice)
##   docs/arte/mockups/fase11b_final.png (prancha)
##
## Rodar de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase11b.gd -- <repo>

var ROOT := "E:/Fightclicker/"
var L
var M: Dictionary
var PE := [Color.html("#c4cbcc"), Color.html("#dadfdc"), Color.html("#eaece6"), Color.html("#f9f8f1")]

# fonte do jogo (BMFont)
var G := {}
var cap_top := 0

const PH_W := 38
const PH_H := 26
const IN_W := 34
const IN_H := 22
const G_SPOT := Vector2i(263, 109)      # garage_final_photo_spot (262,108) + (1,1): canto da foto 38x26. Ajuste 11b: embaixo do SOCO, entre a corrente (x 258) e o recorte do gato (x 304)
const DOJO_SPOT := Vector2i(262, 102)   # dojo_final_photo_spot
const MENU_CARD := Vector2i(409, 122)   # menu_item_foto_final
const V7 := Rect2i(172, 48, 192, 136)   # região do 2x do V7/V8

# =========================================================================================== utilidades
func ld(rel: String) -> Image:
	var p := ROOT + rel.trim_prefix("res://")
	if not FileAccess.file_exists(p):
		push_error("falta " + p)
		return L.blank(4, 4)
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func fr(rel: String, w: int, h: int, i := 0) -> Image:
	return ld(rel).get_region(Rect2i(i * w, 0, w, h))

func bl(d: Image, s: Image, x: int, y: int) -> void:
	d.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

func up(src: Image, k: int) -> Image:
	var b: Image = src.duplicate()
	b.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func bay(x: int, y: int) -> float:
	return (float(L.BAYER[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

func pp(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

func hash1(x: int, y: int, s: int) -> float:
	var h := (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h % 10000) / 10000.0

func vnoise(x: float, y: float, cell: float, s: int) -> float:
	var gx := floori(x / cell)
	var gy := floori(y / cell)
	var fx := x / cell - gx
	var fy := y / cell - gy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := lerpf(hash1(gx, gy, s), hash1(gx + 1, gy, s), fx)
	var b := lerpf(hash1(gx, gy + 1, s), hash1(gx + 1, gy + 1, s), fx)
	return lerpf(a, b, fy)

func strip_frames(frames: Array) -> Image:
	var f0: Image = frames[0]
	var out: Image = L.blank(f0.get_width() * frames.size(), f0.get_height())
	for i in frames.size():
		out.blit_rect(frames[i], Rect2i(Vector2i.ZERO, f0.get_size()), Vector2i(i * f0.get_width(), 0))
	return out

func save(img: Image, rel: String) -> void:
	var p := ROOT + rel
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	img.save_png(p)
	print("  %s  %dx%d" % [rel, img.get_width(), img.get_height()])

# =========================================================================================== fonte do jogo (BMFont)
func load_font() -> void:
	var fimg := ld("assets/sprites/font/fightclicker_5x7.png")
	var f := FileAccess.open(ROOT + "assets/sprites/font/fightclicker_5x7.fnt", FileAccess.READ)
	while not f.eof_reached():
		var line := f.get_line()
		if not line.begins_with("char "):
			continue
		var kv := {}
		for part in line.split(" ", false):
			var e := part.split("=")
			if e.size() == 2:
				kv[e[0]] = int(e[1])
		var pl: Array = []
		var vw := 0
		for gy in kv.height:
			for gx in kv.width:
				if fimg.get_pixel(kv.x + gx, kv.y + gy).a > 0.5:
					pl.append(Vector2i(gx, gy))
					vw = maxi(vw, gx + 1)
		G[kv.id] = {"px": pl, "xo": kv.xoffset, "yo": kv.yoffset, "adv": kv.xadvance, "vw": vw}
	var hy0 := 99
	for p in G[72].px:
		hy0 = mini(hy0, p.y + G[72].yo)
	cap_top = hy0

func _g(code: int) -> Dictionary:
	return G.get(code, G[63])

func tw(s: String, sc := 1) -> int:
	var w := 0
	for i in s.length():
		var g := _g(s.unicode_at(i))
		w += (g.xo + g.vw) if i == s.length() - 1 else g.adv
	return w * sc

## Texto na fonte do jogo; y = topo da maiúscula.
func tx(img: Image, s: String, x: int, ycap: int, c, sc := 1) -> int:
	var pen := 0
	for i in s.length():
		var g := _g(s.unicode_at(i))
		for p in g.px:
			L.R(img, x + (pen + g.xo + p.x) * sc, ycap + (g.yo + p.y - cap_top) * sc, sc, sc, c)
		pen += g.adv
	return tw(s, sc)

func txc(img: Image, s: String, xc: int, ycap: int, c, sc := 1) -> void:
	tx(img, s, xc - tw(s, sc) / 2, ycap, c, sc)

# =========================================================================================== traço de lápis
## Cor -> grafite: luminância na rampa g0 g1 g2 g3 pe0 pe2 (papel), com Bayer. Transparente fica transparente.
func pencil(src: Image, keep_lamp := false) -> Image:
	var out: Image = src.duplicate()
	var ramp := [L.col("g0"), L.col("g1"), L.col("g2"), L.col("g3"), PE[0], PE[2]]
	var lamp := [L.col("y0").to_html(false), L.col("y1").to_html(false), L.col("y2").to_html(false)]
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			if keep_lamp and c.to_html(false) in lamp:
				continue
			var lum := 0.3 * c.r + 0.59 * c.g + 0.11 * c.b
			var t := clampf((lum - 0.06) / 0.86, 0.0, 0.999) * 6.0
			var i := int(t)
			if i < 5 and t - i > 0.5 + (bay(x, y) - 0.5) * 0.6:
				i += 1
			out.set_pixel(x, y, ramp[mini(i, 5)])
	return out

func pencil_stroke(img: Image, x0: int, y0: int, x1: int, y1: int, seed: int, gap := 0.06) -> void:
	var n := maxi(absi(x1 - x0), absi(y1 - y0))
	for i in n + 1:
		var t := float(i) / maxf(n, 1)
		var x := int(round(lerpf(x0, x1, t)))
		var y := int(round(lerpf(y0, y1, t)))
		var h := hash1(x, y, seed)
		if h < gap:
			continue
		pp(img, x, y, "g1" if h < 0.7 else "g2")

# =========================================================================================== 1) A FOTO NOVA: fundo e moldura
## Fundo 34x22 (o da amostra, igual): papel com a parede de madeira a lápis, a poça amarela e a lâmpada no alto.
func photo_bg() -> Image:
	var mi: Image = L.blank(IN_W, IN_H)
	for y in IN_H:
		for x in IN_W:
			var c: Color = PE[2]
			if x % 5 == 1 and hash1(x, y / 3, 7) < 0.75:
				c = PE[0]
			elif x % 5 == 3 and hash1(x, y / 2, 9) < 0.25:
				c = PE[1]
			mi.set_pixel(x, y, c)
	var lx := IN_W / 2
	for y in IN_H:
		for x in IN_W:
			var dd := Vector2((x - lx) / 1.25, (y - 2) / 1.0).length()
			var b := bay(x, y)
			if dd < 6.0 and b < 0.85:
				mi.set_pixel(x, y, L.col("y2"))
			elif dd < 11.0 and b < 0.55 - (dd - 6.0) * 0.08:
				mi.set_pixel(x, y, L.col("y2"))
			elif dd < 16.0 and b < 0.18:
				mi.set_pixel(x, y, L.col("y1"))
	pp(mi, lx, 0, "g1"); pp(mi, lx, 1, "g0"); pp(mi, lx - 1, 2, "y1"); pp(mi, lx, 2, "y2"); pp(mi, lx + 1, 2, "y1"); pp(mi, lx, 3, "y1")
	return mi

## Moldura 40x28 (já com o contorno ink de 1 px): madeira clara + passe-partout de papel, furo 34x22 em (3,3).
## Quadro 0 com o percevejo (parede); quadro 1 sem (créditos, menu).
func photo_frame(pin: bool) -> Image:
	var im: Image = L.blank(PH_W, PH_H)
	L.R(im, 0, 0, PH_W, PH_H, "br2")
	L.R(im, 0, 0, PH_W, 1, "br3")
	L.R(im, 0, 0, 1, PH_H, "br3")
	L.R(im, 0, PH_H - 1, PH_W, 1, "br1")
	L.R(im, PH_W - 1, 0, 1, PH_H, "br1")
	L.R(im, 1, 1, PH_W - 2, PH_H - 2, "cream")
	L.R(im, 2, 2, IN_W, IN_H, "ink")   # placeholder do furo (sai abaixo)
	var o: Image = L.outlined(im, "ink")
	for y in IN_H:
		for x in IN_W:
			o.set_pixel(x + 3, y + 3, Color(0, 0, 0, 0))
	if pin:
		var x := o.get_width() / 2
		pp(o, x - 1, 1, "r1"); pp(o, x, 1, "r2"); pp(o, x + 1, 1, "r1")
		pp(o, x - 1, 2, "r0"); pp(o, x, 2, "r1"); pp(o, x + 1, 2, "r0")
		pp(o, x, 0, "r3")
	return o

## Monta a foto (40x28): fundo em (3,3), bustos recortados no furo, moldura por cima. É a ordem que o jogo usa.
## Variante COMPACTA 36x26 (com contorno) para parede apertada (academia): madeira de 1 px, sem passe-partout,
## furo 32x22 em (2,2) = fundo e bustos recortados na coluna 1..32 (perde 1 px de cada lado). Q0 com percevejo, Q1 sem.
func photo_frame_compact(pin: bool) -> Image:
	var im: Image = L.blank(34, 24)
	L.R(im, 0, 0, 34, 24, "br2")
	L.R(im, 0, 0, 34, 1, "br3")
	L.R(im, 0, 0, 1, 24, "br3")
	L.R(im, 0, 23, 34, 1, "br1")
	L.R(im, 33, 0, 1, 24, "br1")
	var o: Image = L.outlined(im, "ink")
	for y in 22:
		for x in 32:
			o.set_pixel(x + 2, y + 2, Color(0, 0, 0, 0))
	if pin:
		var x := o.get_width() / 2
		pp(o, x - 1, 1, "r1"); pp(o, x, 1, "r2"); pp(o, x + 1, 1, "r1")
		pp(o, x - 1, 2, "r0"); pp(o, x, 2, "r1"); pp(o, x + 1, 2, "r0")
		pp(o, x, 0, "r3")
	return o

func compose_compact(bg: Image, busts: Image, frame: Image) -> Image:
	var o: Image = L.blank(36, 26)
	bl(o, bg.get_region(Rect2i(1, 0, 32, 22)), 2, 2)
	if busts != null:
		bl(o, busts.get_region(Rect2i(1, 0, 32, 22)), 2, 2)
	bl(o, frame, 0, 0)
	return o

func compose_photo(bg: Image, busts: Image, frame: Image) -> Image:
	var o: Image = L.blank(PH_W + 2, PH_H + 2)
	bl(o, bg, 3, 3)
	if busts != null:
		bl(o, busts.get_region(Rect2i(0, 0, IN_W, IN_H)), 3, 3)
	bl(o, frame, 0, 0)
	return o

## Bustos da AMOSTRA aprovada (prévia): miolo da foto da amostra menos o fundo.
func amostra_busts(px: int, py: int, bg: Image) -> Image:
	var am := ld("docs/arte/mockups/fase11b_amostra.png")
	var out: Image = L.blank(IN_W, IN_H)
	for y in IN_H:
		for x in IN_W:
			var c := am.get_pixel(px + 2 + x, py + 2 + y)
			if not c.is_equal_approx(bg.get_pixel(x, y)):
				out.set_pixel(x, y, c)
	return out

# =========================================================================================== 2) a mão do Osmar (hand_pin_photo)
## 3 quadros 32x86, pivô (12,80) = o percevejo da foto já presa (garage: spot + (20,0) = (282,108)).
## 0 DESCE: segura a borda de cima da foto, 10 px acima (a foto vai junto, em spot + (0,-10)).
## 1 PRENDE: o polegar aperta o percevejo (nail_knock). 2 SAI: polegar solto, a mão sobe 7 px; a foto fica.
const HAND_FW := 32
const HAND_FH := 86
const HAND_PIV := Vector2i(12, 80)
const HAND := [
	"..lllllll...",
	".lsssssssl..",
	"lsssssssssl.",
	"sssssssssssS",
	"ssssssssSsSS",
	"SsssssssSsSS",
	"SSssssssSsS.",
	".SSsssSSSS..",
	"..SsssS.....",
	"..Ssss......",
	"..SssS......",
	"...ssS......",
	"...lS.......",
]
## segura: polegar na frente da borda da foto, dedos atrás (só a ponta do polegar aparece mais curta)
const HAND_HOLD := [
	"..lllllll...",
	".lsssssssl..",
	"lsssssssssl.",
	"sssssssssssS",
	"ssssssssSsSS",
	"SsssssssSsSS",
	"SSssssssSsS.",
	".SSsssSSSS..",
	"..SsssS.....",
	"..SsssS.....",
	"...lsS......",
]
## solta: polegar recolhido, a mão aberta subindo
const HAND_OPEN := [
	"...llllll...",
	"..lssssssl..",
	".lsssssssSl.",
	"lssssssssSSS",
	"sssssssSsSSS",
	"SsssssSSsSS.",
	".SsssSSSSS..",
	"..SSsS......",
	"...lS.......",
]
func hand_frame(rows: Array, dy: int, dx := 0) -> Image:
	var lay: Image = L.blank(HAND_FW, HAND_FH)
	var sk := ["sk0", "sk1", "sk2"]
	var st := ["st1", "st2", "st3"]
	var o := Vector2(HAND_PIV.x - 3 + dx, HAND_PIV.y - 11 + dy)
	L.capsule(lay, o + Vector2(7, -14), o + Vector2(10, -50), 13.0, st)       # manga
	L.capsule(lay, o + Vector2(5, 2), o + Vector2(8, -16), 8.0, sk)          # antebraço
	for i in 13:                                                             # barra branca da manga
		var t := float(i) / 12.0
		var c := (o + Vector2(0, -11)).lerp(o + Vector2(13, -13), t)
		pp(lay, int(c.x), int(c.y), "white")
		pp(lay, int(c.x), int(c.y) - 1, "white")
	var leg := {"S": "sk0", "s": "sk1", "l": "sk2"}
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if leg.has(r[i]):
				pp(lay, int(o.x) + i, int(o.y) + j, leg[r[i]])
	var ol: Image = L.outlined(lay, "ink")
	return ol.get_region(Rect2i(1, 1, HAND_FW, HAND_FH))

# =========================================================================================== 3) paper_wipe
## Ordem do papel: borda primeiro (rasgada, ruído baixo) até o centro. t em [0, 1.03].
func wipe_t(x: int, y: int, w: int, h: int, seed: int) -> float:
	var e := float(mini(mini(x, w - 1 - x), mini(y, h - 1 - y)))
	var r := clampf(e / (minf(w, h) * 0.5), 0.0, 1.0)
	return r * 0.85 + vnoise(x, y, maxf(6.0, w / 24.0), seed) * 0.15 + hash1(x, y, seed + 1) * 0.03

func paper_px(x: int, y: int) -> Color:
	return PE[2] if hash1(x, y, 3) < 0.035 else PE[3]

## n quadros: papel (com o conteúdo a lápis 'content', se houver) onde t < limiar; borda rasgada pe0/g3 na frente que avança.
## hole = retângulo que fica sempre transparente (a foto nova continua colorida).
func wipe_frames(w: int, h: int, n: int, content: Image, hole: Rect2i, seed: int) -> Array:
	var tm := PackedFloat32Array()
	tm.resize(w * h)
	for y in h:
		for x in w:
			tm[y * w + x] = wipe_t(x, y, w, h, seed)
	var out := []
	for k in n:
		var th := float(k + 1) / n * 1.04
		var im: Image = L.blank(w, h)
		for y in h:
			for x in w:
				var t := tm[y * w + x]
				if t >= th or hole.has_point(Vector2i(x, y)):
					continue
				var c: Color
				if k < n - 1 and t > th - 0.022:
					c = L.col("g3") if hash1(x, y, seed + 5) < 0.35 else PE[0]
				elif content != null and content.get_pixel(x, y).a > 0.0:
					c = content.get_pixel(x, y)
				else:
					c = paper_px(x, y)
				im.set_pixel(x, y, c)
		out.append(im)
	return out

## Conteúdo do fim do V8 na região V7 (192x136, coords locais): papel, a foto da equipe e a foto antiga a lápis, a lâmpada a
## lápis com o bulbo aceso, o fio de lápis com barbantes até os percevejos e a poça amarela em volta da foto nova.
func v8_content() -> Image:
	var w := V7.size.x
	var h := V7.size.y
	var im: Image = L.blank(w, h)
	for y in h:
		for x in w:
			im.set_pixel(x, y, paper_px(x + V7.position.x, y + V7.position.y))
	# poça amarela em volta da foto nova (centro da foto: G_SPOT + (19,13))
	var pc := Vector2(G_SPOT.x + 19 - V7.position.x, G_SPOT.y + 13 - V7.position.y)
	for y in h:
		for x in w:
			var e := Vector2((x - pc.x) / 1.35, (y - pc.y) / 1.0).length()
			var b := bay(x, y)
			if e < 20.0 and b < 0.9:
				im.set_pixel(x, y, L.col("y2"))
			elif e < 30.0 and b < 0.9 - (e - 20.0) / 11.0:
				im.set_pixel(x, y, L.col("y2"))
			elif e < 36.0 and e > 18.0 and b < 0.08:
				im.set_pixel(x, y, L.col("y1"))
	# fio de lápis em y 3, com leve barriga, e os barbantes até os percevejos
	var fio_y := 3
	for x in w:
		var yy := fio_y + int(round(sin(float(x) / w * PI) * 2.0))
		if hash1(x, yy, 33) > 0.06:
			pp(im, x, yy, "g1" if hash1(x, 0, 34) < 0.7 else "g2")
		if hash1(x, yy, 35) < 0.12:
			pp(im, x, yy + 1, "g3")
	var pieces := [
		[fr("assets/sprites/garage/wall_photo_team.png", 26, 21), Vector2i(176, 54)],
		[fr("assets/sprites/garage/wall_photo_old.png", 18, 21), Vector2i(237, 67)],
	]
	var pins := [Vector2i(189, 54), Vector2i(246, 67), Vector2i(G_SPOT.x + 19, G_SPOT.y - 1)]
	for pin: Vector2i in pins:
		var lx := pin.x - V7.position.x
		var top := fio_y + int(round(sin(float(lx) / w * PI) * 2.0))
		pencil_stroke(im, lx, top + 1, lx, pin.y - V7.position.y - 1, 51 + lx, 0.1)
	for pc2 in pieces:
		var s: Image = pencil(pc2[0])
		bl(im, s, pc2[1].x - V7.position.x, pc2[1].y - V7.position.y)
	for pin: Vector2i in pins.slice(0, 2):
		pin_pencil(im, pin.x - V7.position.x, pin.y - V7.position.y + 1)
	# lâmpada a lápis, bulbo aceso (o amarelo é dela)
	var lamp := pencil(fr("assets/sprites/garage/lamp.png", 29, 48), true)
	bl(im, lamp, 286 - V7.position.x, 32 - V7.position.y)
	return im

# =========================================================================================== 4) créditos
const CR_FIO_Y := 118
const CR_X0 := 64
const CR_STEP := 76
const TILE_W := 190

func pin_pencil(img: Image, x: int, y: int) -> void:
	pp(img, x - 1, y, "g1"); pp(img, x, y, "g0"); pp(img, x + 1, y, "g1")
	pp(img, x, y - 1, "g2"); pp(img, x - 1, y + 1, "g2"); pp(img, x, y + 1, "g1"); pp(img, x + 1, y + 1, "g2")

## Página dos créditos, ladrilho de 190x360 (repete em x): papel, fibras, três traços de perspectiva e o horizonte azul do dojo.
func page_tile() -> Image:
	var im: Image = L.blank(TILE_W, 360)
	for y in 360:
		for x in TILE_W:
			im.set_pixel(x, y, PE[2] if hash1(x, y, 3) < 0.035 else PE[3])
	for n in 3:
		var x0 := 30 + n * 3
		var y0 := 250 + n * 9
		var x1 := 150 + n * 5
		var y1 := y0 - 2
		var m := maxi(absi(x1 - x0), absi(y1 - y0))
		for i in m + 1:
			var t := float(i) / m
			var x := int(round(lerpf(x0, x1, t)))
			var y := int(round(lerpf(y0, y1, t)))
			var hh := hash1(x, y, 60 + n)
			if hh < 0.35:
				continue
			im.set_pixel(x, y, PE[0] if hh < 0.85 else L.col("g3"))
	for x in TILE_W:
		if hash1(x, 1, 21) < 0.55:
			im.set_pixel(x, 262, L.col("b3") if hash1(x, 2, 22) < 0.5 else PE[0])
	return im

## Fio reto, ladrilho 64x3 (repete em x). Linha em y 0; y 1 = pontinhos g3.
func thread_tile() -> Image:
	var im: Image = L.blank(64, 3)
	for x in 64:
		if hash1(x, 0, 33) > 0.06:
			pp(im, x, 0, "g1" if hash1(x, 0, 34) < 0.7 else "g2")
		if hash1(x, 0, 35) < 0.12:
			pp(im, x, 1, "g3")
	return im

## Vão de fio com barriga entre dois percevejos a 76 px (o passo da amostra). As pontas em y 0.
func thread_span(n := CR_STEP) -> Image:
	var sag := minf(7.0, n / 14.0)
	var im: Image = L.blank(n, int(ceil(sag)) + 2)
	for i in n:
		var t := float(i) / n
		var y := int(round(sin(t * PI) * sag))
		if hash1(i, y, 33) > 0.06:
			pp(im, i, y, "g1" if hash1(i, 0, 34) < 0.7 else "g2")
		if hash1(i, y, 35) < 0.12:
			pp(im, i, y + 1, "g3")
	return im

## Cartão de papel do retrato (lápis): branco, borda g3 em cima/esquerda, g2 embaixo/direita. Retrato 2x em (3,3).
func portrait_card(w: int, h: int) -> Image:
	var c: Image = L.blank(w, h)
	L.R(c, 0, 0, w, h, "white")
	L.R(c, 0, 0, w, 1, "g3"); L.R(c, 0, h - 1, w, 1, "g2"); L.R(c, 0, 0, 1, h, "g3"); L.R(c, w - 1, 0, 1, h, "g2")
	return c

## Luz da lâmpada dos créditos (241x300, bulbo em x 120): fio, lâmpada da garagem, halo e a poça. Desenhar ATRÁS do fio e dos cartões.
func lamp_light() -> Image:
	var W := 241
	var cx := 120
	var im: Image = L.blank(W, 300)
	var bulb := Vector2(cx, 66)
	for y in 300:
		for x in W:
			var e := Vector2((x - cx) / 1.0, (y - 156) / 1.2).length()
			var b := bay(x, y)
			var c = null
			if e < 44.0:
				c = "y2" if b < 0.97 else null
			elif e < 76.0:
				c = "y2" if b < 0.97 - (e - 44.0) / 34.0 else null
			if c == null and e < 70.0 and e > 30.0 and b < 0.09:
				c = "y1"
			elif c == null and e >= 70.0 and e < 104.0 and b < 0.2 - (e - 70.0) / 200.0:
				c = "y1" if b < 0.06 else "y2"
			if c != null:
				im.set_pixel(x, y, L.col(c))
	for y in range(int(bulb.y) - 22, int(bulb.y) + 23):
		for x in range(int(bulb.x) - 22, int(bulb.x) + 23):
			var dd := Vector2(x, y).distance_to(bulb)
			if dd < 9.0 and bay(x, y) < 0.9:
				pp(im, x, y, "y2")
			elif dd < 15.0 and bay(x, y) < 0.35:
				pp(im, x, y, "y1")
	for y in range(0, int(bulb.y) - 40):
		pp(im, cx, y, "g1" if hash1(0, y, 41) < 0.8 else "g2")
	bl(im, fr("assets/sprites/garage/lamp.png", 29, 48), cx - 14, int(bulb.y) - 40)
	return im

## Faixa de texto 400x44 (3-slice: pontas de 24 px): dois traços de lápis que somem nas pontas; miolo transparente.
func text_band() -> Image:
	var w := 400
	var h := 44
	var im: Image = L.blank(w, h)
	for x in w:
		var edge := minf(float(x), float(w - 1 - x)) / 24.0
		var keep := clampf(edge, 0.0, 1.0)
		for yy in [0, h - 1]:
			var hh := hash1(x, yy, 71)
			if hh < keep * 0.92:
				pp(im, x, yy, PE[0] if hh < keep * 0.6 else L.col("g3"))
	return im

# =========================================================================================== 5) menu
## Cartão 56x54: contorno ink, papel branco, percevejo vermelho; a foto (40x28, quadro 1 da moldura) entra por código em (8,4);
## a tira escrita a lápis ATÉ ONDE / CHEGAMOS na fonte do jogo (grafite g0).
func menu_card() -> Image:
	var w := PH_W + 2 + 16
	var h := PH_H + 2 + 26
	var c: Image = L.blank(w, h)
	L.R(c, 0, 0, w, h, "ink")
	L.R(c, 1, 1, w - 2, h - 2, "white")
	for x in range(1, w - 1):
		pp(c, x, h - 2, "g3")
	L.R(c, 8, 4, PH_W + 2, PH_H + 2, "cream")   # lugar da foto (fica coberto por ela)
	txc(c, "ATÉ ONDE", w / 2 + 1, PH_H + 2 + 7, "g0")
	txc(c, "CHEGAMOS", w / 2 + 1, PH_H + 2 + 16, "g0")
	var x := w / 2
	pp(c, x - 1, 1, "r1"); pp(c, x, 1, "r2"); pp(c, x + 1, 1, "r1"); pp(c, x, 0, "r3"); pp(c, x, 2, "r0")
	return c

# =========================================================================================== 6) selo VENCEU O JOHN
const GLOVE := [
	"..rRRRr..",
	".rRRRRRr.",
	"rRRpPRRRr",
	"rRRPpRRRr",
	"rRRRRRRrr",
	".rRRRRrr.",
	"..ccccc..",
	"..ccccc..",
]
func glove_icon() -> Image:
	var leg := {"r": "r1", "R": "r2", "p": "br3", "P": "cream", "c": "cream"}
	var im: Image = L.blank(GLOVE[0].length(), GLOVE.size())
	for j in GLOVE.size():
		var r: String = GLOVE[j]
		for i in r.length():
			if leg.has(r[i]):
				pp(im, i, j, leg[r[i]])
	pp(im, 3, 1, "r3"); pp(im, 4, 1, "r3")
	return im

## 20x24, mesmo formato do ui_mural_seal (que fica embaixo à direita); este vai embaixo à ESQUERDA, em (-6,48) da moldura 62x66.
func seal_john() -> Image:
	var tag: Image = L.blank(18, 22)
	L.R(tag, 0, 0, 18, 22, "white")
	L.R(tag, 0, 21, 18, 1, "g3"); L.R(tag, 17, 0, 1, 22, "g3")
	# a lâmpada acesa em cima (o amarelo é dela) e a luva remendada embaixo
	pp(tag, 9, 3, "g1"); pp(tag, 8, 4, "y1"); pp(tag, 9, 4, "y2"); pp(tag, 10, 4, "y1"); pp(tag, 9, 5, "y1")
	for k in [[7, 6], [11, 6], [6, 7], [12, 7]]:
		pp(tag, k[0], k[1], "y1")
	var g: Image = L.outlined(glove_icon(), "ink")
	bl(tag, g, 4, 9)
	pencil_stroke(tag, 3, 19, 14, 19, 77, 0.2)
	var o: Image = L.outlined(tag, "ink")
	pp(o, 9, 0, "r3"); pp(o, 8, 1, "r1"); pp(o, 9, 1, "r2"); pp(o, 10, 1, "r1")
	return o

## Fita de papel 9-slice 18x13 (6/3/6/3) para a UI escrever VENCEU O JOHN (texto g0 1x, topo da maiúscula em y 3).
func seal_band(w := 18) -> Image:
	var im: Image = L.blank(w, 13)
	L.R(im, 0, 0, w, 13, "ink")
	L.R(im, 1, 1, w - 2, 11, "white")
	L.R(im, 1, 11, w - 2, 1, "g3")
	return im

func seal_john_text() -> Image:
	var s := "VENCEU O JOHN"
	var icon: Image = glove_icon()
	var w := 4 + icon.get_width() + 3 + tw(s) + 5
	var im := seal_band(w)
	bl(im, icon, 4, 2)
	tx(im, s, 4 + icon.get_width() + 3, 3, "g0")
	return im

# =========================================================================================== prévias (só prancha)
func garage_wall() -> Image:
	var g := ld("assets/sprites/garage/garage_bg.png")
	bl(g, fr("assets/sprites/garage/wall_photo_team.png", 26, 21), 176, 54)
	bl(g, fr("assets/sprites/garage/wall_clipping.png", 20, 24), 236, 40)
	bl(g, fr("assets/sprites/garage/wall_photo_old.png", 18, 21), 237, 67)
	bl(g, fr("assets/sprites/garage/wall_mural.png", 55, 23, 3), 176, 128)
	bl(g, fr("assets/sprites/garage/wall_clipping_black_cat.png", 23, 28), 304, 100)
	bl(g, fr("assets/sprites/garage/lamp.png", 29, 48), 300 - 14, 32)
	return g

func disc_map(look: Dictionary) -> Dictionary:
	var pal: Dictionary = M.by_data_id.disciple_palette
	var r := {}
	for campo in ["skin", "hair_color", "shorts_color", "top_color", "headband_color"]:
		_apply(r, pal.keys.get(campo, {}), pal.options.get(campo, []), str(look.get(campo, pal.default.get(campo, ""))))
	_apply(r, pal.keys.get("socks", {}), pal.options.get("socks", []), str(look.get("shorts_color", "")))
	var lugar := "chest" if str(look.get("top", "none")) != "none" else "leg"
	var src: Dictionary = pal.school_symbol_source[lugar]
	var sid := str(src.map.get(str(look.get(src.field, "")), "blue"))
	_apply(r, pal.keys.get("school_symbol", {}), pal.options.get("school_symbol", []), sid)
	return r

func _apply(r: Dictionary, ks: Dictionary, lista: Array, id: String) -> void:
	for o in lista:
		if str(o.get("id", "")) != id:
			continue
		var ramp: Dictionary = o.get("ramp", {})
		for slot in ramp:
			if ks.has(slot):
				r[str(ks[slot]).trim_prefix("#").to_lower()] = Color(str(ramp[slot]))

func recolor(img: Image, m: Dictionary) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var k := c.to_html(false).to_lower()
			if m.has(k):
				var n: Color = m[k]
				img.set_pixel(x, y, Color(n.r, n.g, n.b, 1.0))
	return img

func layered(sprite: String, look: Dictionary) -> Image:
	var cam: Dictionary = M.sprites[sprite].layers
	var m := disc_map(look)
	var base := recolor(ld(str(cam.body)), m)
	var top := str(look.get("top", "none"))
	if top != "none" and cam.top.has(top):
		bl(base, recolor(ld(str(cam.top[top])), m), 0, 0)
	if cam.has("school_symbol"):
		var lugar := "chest" if top != "none" else "leg"
		if cam.school_symbol.has(lugar):
			bl(base, recolor(ld(str(cam.school_symbol[lugar])), m), 0, 0)
	var out: Image = base.duplicate()
	var cut := str(look.get("hair_style", "short"))
	bl(out, recolor(ld(str(cam.head.get(cut, cam.head.values()[0]))), m), 0, 0)
	if str(look.get("headband", "none")) != "none":
		bl(out, recolor(ld(str(cam.band)), m), 0, 0)
	var mask := ld(str(cam.front_mask))
	if mask.get_size() == base.get_size():
		for y in base.get_height():
			for x in base.get_width():
				var q := mask.get_pixel(x, y)
				if q.a > 0.5 and q.r > 0.5 and base.get_pixel(x, y).a > 0.0:
					out.set_pixel(x, y, base.get_pixel(x, y))
	return out

const GENS := [
	{"name": "TOTA", "look": {"skin": "skin_2", "hair_color": "dark_brown", "hair_style": "short", "shorts_color": "blue", "top": "none", "headband": "none", "socks": "none"}},
	{"name": "MIRO", "look": {"skin": "skin_5", "hair_color": "black", "hair_style": "volume", "shorts_color": "black", "top": "tank", "top_color": "white", "headband": "band", "headband_color": "red", "socks": "on"}},
	{"name": "DUDA", "look": {"skin": "skin_1", "hair_color": "blond", "hair_style": "bun", "shorts_color": "purple", "top": "tee", "top_color": "gray", "headband": "none", "socks": "none"}},
	{"name": "JUCA", "look": {"skin": "skin_3", "hair_color": "copper", "hair_style": "buzz", "shorts_color": "white", "top": "none", "headband": "band", "headband_color": "blue", "socks": "on"}},
	{"name": "NINA", "look": {"skin": "skin_4", "hair_color": "black", "hair_style": "bun", "shorts_color": "yellow", "top": "tank", "top_color": "black", "headband": "none", "socks": "none"}},
]

## A tira do fio montada SÓ com as peças gravadas (como a UI vai montar). Devolve [imagem, x da foto nova].
func credits_strip(A: Dictionary, photo: Image) -> Array:
	var n := 2 + GENS.size()
	var phx := CR_X0 + CR_STEP * n + 70
	var W := phx + 420
	var im: Image = L.blank(W, 360)
	var tile: Image = A.page
	var x := 0
	while x < W:
		bl(im, tile, x, 0)
		x += TILE_W
	bl(im, A.light, phx - 120, 0)
	var pins := []
	for i in n:
		pins.append(CR_X0 + CR_STEP * i)
	pins.append(phx)
	var tt: Image = A.thread
	var px := -64
	while px < pins[0]:
		bl(im, tt, px, CR_FIO_Y)
		px += 64
	for i in pins.size() - 1:
		var a: int = pins[i]
		var b: int = pins[i + 1]
		if b - a == CR_STEP:
			bl(im, A.span, a, CR_FIO_Y)
		else:
			bl(im, thread_span(b - a), a, CR_FIO_Y)
	px = phx
	while px < W:
		bl(im, tt, px, CR_FIO_Y)
		px += 64
	var cards := []
	var old: Image = A.card_old.duplicate()
	bl(old, A.old_pencil, 3, 3)
	cards.append([old, "BEM ANTES"])
	var jy: Image = A.card.duplicate()
	bl(jy, A.john_pencil, 3, 3)
	cards.append([jy, "JOHN BULLET"])
	for g in GENS:
		var c: Image = A.card.duplicate()
		bl(c, pencil(up(layered("mural_portrait_disc", g.look), 2)), 3, 3)
		cards.append([c, str(g.name)])
	for i in cards.size():
		var c: Image = cards[i][0]
		var cx: int = pins[i]
		bl(im, c, cx - c.get_width() / 2, CR_FIO_Y + 3)
		txc(im, cards[i][1], cx, CR_FIO_Y + 3 + c.get_height() + 3, "g0")
		bl(im, A.pin, cx - 1, CR_FIO_Y + 2)
	var ph3 := up(photo, 3)
	bl(im, ph3, phx - ph3.get_width() / 2, CR_FIO_Y + 6)
	for d in [[-1, 0, "r1"], [0, 0, "r2"], [1, 0, "r1"], [-1, 1, "r0"], [0, 1, "r1"], [1, 1, "r0"], [0, -1, "r3"]]:
		pp(im, phx + d[0], CR_FIO_Y + 6 + d[1], d[2])
	return [im, phx]

func credits_frame(strip: Image, cam_x: int, band: Image, name: String, role: String) -> Image:
	var f: Image = strip.get_region(Rect2i(cam_x, 0, 640, 360))
	bl(f, band, 120, 290)
	if role == "":
		txc(f, name, 320, 305, "ink", 2)
	else:
		txc(f, name, 320, 298, "ink", 2)
		txc(f, role, 320, 318, "g1")
	return f

# =========================================================================================== 7) pontos nos outros locais
## Canto de cima à esquerda da MOLDURA 40x28 (final_photo_frame, com contorno). A foto 38x26 fica em +(1,1).
const FINAL_SPOTS := {
	"garage": Vector2i(262, 108),
	"gym": Vector2i(128, 152),      # variante compacta 36x26
	"center": Vector2i(177, 91),
	"elite": Vector2i(177, 91),
	"temple": Vector2i(455, 52),
	"dojo": Vector2i(261, 101),
}

func put_sprite(dst: Image, key: String, x: int, y: int, frame := 0) -> void:
	var s: Dictionary = M.sprites.get(key, {})
	if s.is_empty():
		push_error("sprite? " + key)
		return
	var fs: Array = s.frame_size
	bl(dst, fr(str(s.file), int(fs[0]), int(fs[1]), frame), x, y)

## Monta cada local com as peças de parede de perto da foto antiga, o Osmar no ponto e o saco de lado (pior caso), e a foto nova.
func location_checks(photo: Image, compact: Image) -> Array:
	var out := []
	var coach := "coach_idle_gym"
	# academia
	var g := ld("assets/sprites/gym/gym_bg.png")
	put_sprite(g, "wall_mural_gym", 176, 128, 3)
	put_sprite(g, "wall_photo_old_gym", 212, 158, 0)
	bl(g, compact, FINAL_SPOTS.gym.x, FINAL_SPOTS.gym.y)
	put_sprite(g, "bag_l0_side_gym", 258 - 20, 160)
	put_sprite(g, coach, 196 - 22, 236 - 67)
	out.append(["ACADEMIA: (128,152) COMPACTA 36X26 - MESMA ALTURA DA FOTO ANTIGA, DO OUTRO LADO DO PILAR", up(g.get_region(Rect2i(100, 70, 210, 130)), 3)])
	# centro e complexo (mesmos pontos de parede)
	for loc in ["center", "elite"]:
		var b := ld("assets/sprites/%s/%s_bg.png" % [loc, loc])
		put_sprite(b, "wall_poster_league_national_center", 84, 92)
		put_sprite(b, "wall_clipping_regional_framed", 128, 90)
		put_sprite(b, "wall_photo_old_center", 130, 128, 1)
		put_sprite(b, "wall_mural_center", 176, 128, 3)
		bl(b, photo, FINAL_SPOTS[loc].x, FINAL_SPOTS[loc].y)
		put_sprite(b, "bag_l0_side_" + loc, 258 - 20, 160)
		put_sprite(b, coach, 196 - 22, 236 - 67)
		var nm := "CENTRO" if loc == "center" else "COMPLEXO"
		out.append([nm + ": (177,91) - DEPOIS DO PILAR, EM CIMA DO MURAL", up(b.get_region(Rect2i(76, 60, 210, 130)), 3)])
	# templo (mockup aprovado da 9c1 + peças do pilar)
	var t := ld("docs/arte/mockups/fase9c1_templo_tarde.png")
	put_sprite(t, "wall_poster_league_national_center", 148, 44)
	put_sprite(t, "wall_photo_old_temple", 156, 108, 1)
	put_sprite(t, "wall_clipping_black_cat_center", 150, 134)
	# ajuste 11b: em (105,95) a foto ficava atrás do painel da esquerda (x < 128). Vai para o pilar da direita, acima do R
	# pintado (y 85) e do recorte (459,112) e do capuz (462,104), pior caso com os dois.
	put_sprite(t, "wall_clipping_regional_framed", 459, 112)
	put_sprite(t, "hood_on_nail_gym", 462, 104)
	bl(t, photo, FINAL_SPOTS.temple.x, FINAL_SPOTS.temple.y)
	out.append(["TEMPLO: (455,52) - PILAR DA DIREITA, ACIMA DO R (O PAINEL DA ESQUERDA COBRIA X<128)", up(t.get_region(Rect2i(370, 30, 210, 130)), 3)])
	return out

# =========================================================================================== prancha
func label(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func frame_box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func put(dst: Image, src: Image, x: int, y: int, bg = null) -> void:
	if bg != null:
		L.R(dst, x, y, src.get_width(), src.get_height(), bg)
		bl(dst, src, x, y)
	else:
		dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	frame_box(dst, x, y, src.get_width(), src.get_height())

func audit(img: Image, tag: String, allow: Dictionary) -> void:
	var bad := 0
	var green := 0
	var semi := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			if c.a < 1.0:
				semi += 1
			var k := c.to_html(false).to_lower()
			if not allow.has(k):
				bad += 1
			if c.g > c.r + 0.08 and c.g > c.b + 0.08:
				green += 1
	print("  audit %s: fora da paleta %d, verdes %d, alfa parcial %d" % [tag, bad, green, semi])

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ROOT = args[0].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	load_font()

	# ---------- peças
	var bg := photo_bg()
	var fr_pin := photo_frame(true)
	var fr_nopin := photo_frame(false)
	var hand := [hand_frame(HAND_HOLD, -10), hand_frame(HAND, 0), hand_frame(HAND_OPEN, -7, 1)]
	var content := v8_content()
	var hole := Rect2i(G_SPOT.x - 1 - V7.position.x, G_SPOT.y - 1 - V7.position.y, PH_W + 2, PH_H + 2)
	var wipe_g := wipe_frames(V7.size.x, V7.size.y, 8, content, hole, 90)
	var wipe_s := wipe_frames(640, 360, 8, null, Rect2i(), 91)
	var A := {
		"page": page_tile(), "thread": thread_tile(), "span": thread_span(), "pin": L.blank(3, 3),
		"card": portrait_card(62, 66), "card_old": portrait_card(42, 48),
		"old_pencil": pencil(up(fr("assets/sprites/garage/wall_photo_old.png", 18, 21), 2)),
		"john_pencil": pencil(up(ld("assets/sprites/characters/mural_portrait_john.png"), 2)),
		"light": lamp_light(), "band": text_band(),
	}
	pin_pencil(A.pin, 1, 1)
	var card := menu_card()
	var seal := seal_john()
	var seal_t := seal_john_text()
	var seal_b := seal_band()

	print("gravando:")
	var E := "assets/sprites/ending/"
	save(bg, E + "final_photo_bg.png")
	save(strip_frames([fr_pin, fr_nopin]), E + "final_photo_frame.png")
	save(strip_frames([photo_frame_compact(true), photo_frame_compact(false)]), E + "final_photo_frame_compact.png")
	save(strip_frames(hand), E + "hand_pin_photo.png")
	save(strip_frames(wipe_g), E + "paper_wipe_garage.png")
	save(strip_frames(wipe_s), E + "paper_wipe_screen.png")
	save(A.page, E + "credits_page_tile.png")
	save(A.thread, E + "credits_thread.png")
	save(A.span, E + "credits_thread_span.png")
	save(A.pin, E + "credits_pin.png")
	save(A.card, E + "credits_portrait_frame.png")
	save(A.card_old, E + "credits_portrait_frame_old.png")
	save(A.old_pencil, E + "credits_old_photo_pencil.png")
	save(A.john_pencil, E + "credits_john_young_pencil.png")
	save(A.light, E + "credits_lamp_light.png")
	save(A.band, E + "credits_text_band.png")
	save(card, "assets/sprites/menu/menu_item_foto_final.png")
	save(seal, "assets/sprites/ui/mural/ui_mural_seal_john.png")
	save(seal_t, "assets/sprites/ui/mural/ui_mural_seal_john_text.png")
	save(seal_b, "assets/sprites/ui/mural/ui_seal_john.png")

	# ---------- prévias (com os bustos da amostra aprovada)
	var bustA := amostra_busts(16, 178, bg)
	var bustB := amostra_busts(180, 178, bg)
	var phA := compose_photo(bg, bustA, fr_pin)
	var phB := compose_photo(bg, bustB, fr_pin)
	var phA_np := compose_photo(bg, bustA, fr_nopin)
	var phB_np := compose_photo(bg, bustB, fr_nopin)
	# conferência: a foto montada = a da amostra (miolo + moldura, sem o contorno)
	var am := ld("docs/arte/mockups/fase11b_amostra.png")
	var diff := 0
	for y in PH_H:
		for x in PH_W:
			if not am.get_pixel(16 + x, 178 + y).is_equal_approx(phA_np.get_pixel(x + 1, y + 1)):
				diff += 1
	print("  conferência com a amostra (foto A 38x26): %d pixels diferentes" % diff)

	# garagem V7: antes, mão (3 quadros), presa
	var gar := garage_wall()
	var gar_steps := []
	var pin_pt := Vector2i(G_SPOT.x + PH_W / 2, G_SPOT.y - 1)
	for k in 3:
		var g: Image = gar.duplicate()
		var py := -10 if k == 0 else 0
		bl(g, phA, G_SPOT.x - 1, G_SPOT.y - 1 + py)
		bl(g, hand[k], pin_pt.x - HAND_PIV.x, pin_pt.y - HAND_PIV.y)
		gar_steps.append(g.get_region(V7))
	var gar_done: Image = gar.duplicate()
	bl(gar_done, phB, G_SPOT.x - 1, G_SPOT.y - 1)
	var gv7: Image = gar_done.get_region(V7)
	var wipe_prev := []
	for k in [1, 3, 5, 7]:
		var g: Image = gv7.duplicate()
		bl(g, wipe_g[k], 0, 0)
		bl(g, phB, G_SPOT.x - 1 - V7.position.x, G_SPOT.y - 1 - V7.position.y)
		wipe_prev.append(g)

	# créditos
	var st: Array = credits_strip(A, phA_np)
	var strip: Image = st[0]
	var phx: int = st[1]
	var k4 := credits_frame(strip, phx - 470, A.band, "MATHEUS CARDOSO", "MOVIMENTAÇÕES DE PERSONAGEM E TESTES")
	var k7 := credits_frame(strip, phx - 320, A.band, "ATÉ ONDE CHEGAMOS", "")

	# menu e dojo
	var menu := ld("assets/sprites/menu/menu_parede_dojo.png")
	var cd: Image = card.duplicate()
	bl(cd, phB_np, 8, 4)
	bl(menu, cd, MENU_CARD.x, MENU_CARD.y)
	var room := ld("docs/arte/mockups/fase10f_dojo_final.png")
	bl(room, phB, DOJO_SPOT.x - 1, DOJO_SPOT.y - 1)

	# selo no retrato do mural
	var mural: Image = L.blank(62, 66)
	bl(mural, ld("assets/sprites/ui/mural/ui_mural_portrait_bg.png"), 3, 3)
	bl(mural, up(layered("mural_portrait_disc", GENS[1].look), 2), 3, 3)
	bl(mural, ld("assets/sprites/ui/mural/ui_mural_portrait_frame.png"), 0, 0)
	var mural_s: Image = L.blank(80, 80)
	L.R(mural_s, 0, 0, 80, 80, "d1")
	bl(mural_s, mural, 9, 2)
	bl(mural_s, ld("assets/sprites/ui/mural/ui_mural_seal.png"), 9 + 48, 2 + 48)
	bl(mural_s, seal, 9 - 6, 2 + 48)

	# ---------- auditoria
	var allow := {}
	for k in L.PAL_HEX:
		allow[str(L.PAL_HEX[k]).to_lower()] = true
	for c in PE:
		allow[(c as Color).to_html(false).to_lower()] = true
	var allow_disc := allow.duplicate()
	for campo in M.by_data_id.disciple_palette.options:
		for o in M.by_data_id.disciple_palette.options[campo]:
			for slot in o.get("ramp", {}):
				allow_disc[str(o.ramp[slot]).trim_prefix("#").to_lower()] = true
	for pair in [["final_photo_bg", bg], ["final_photo_frame", fr_pin], ["hand_pin_photo", strip_frames(hand)],
			["paper_wipe_garage", strip_frames(wipe_g)], ["paper_wipe_screen", wipe_s[3]], ["credits_page_tile", A.page],
			["credits_lamp_light", A.light], ["credits_text_band", A.band], ["credits_john_young_pencil", A.john_pencil],
			["credits_old_photo_pencil", A.old_pencil], ["menu_item_foto_final", card], ["ui_mural_seal_john", seal],
			["ui_mural_seal_john_text", seal_t]]:
		audit(pair[1], pair[0], allow)
	audit(k7, "previa K7", allow_disc)
	audit(gv7, "previa V7", allow_disc)

	# ---------- prancha
	var W := 1320
	var H := 3200
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11B - O FIM. ARTE FINAL (SEGUE A AMOSTRA APROVADA)", 16, 10, "white", 2, "ink")
	label(img, "PECAS EM ASSETS/SPRITES/ENDING, MENU E UI/MURAL. BUSTOS DA FOTO = OS DA AMOSTRA, SO PARA CONFERIR (OS FINAIS SAO DO ARTISTA DE PERSONAGENS E ENTRAM POR CODIGO).", 16, 32, "g3")

	var y := 52
	label(img, "1. FOTO NOVA: FUNDO 34X22 + MOLDURA 40X28 (Q0 COM PERCEVEJO, Q1 SEM). MONTAGEM: FUNDO EM (3,3), BUSTOS NO FURO, MOLDURA POR CIMA", 16, y, "y1")
	put(img, up(bg, 4), 16, y + 14)
	put(img, up(fr_pin, 4), 168, y + 14, "b1")
	put(img, up(fr_nopin, 4), 340, y + 14, "b1")
	put(img, up(phA, 4), 512, y + 14)
	put(img, up(phB, 4), 684, y + 14)
	put(img, phA, 856, y + 14)
	put(img, phB, 906, y + 14)
	put(img, up(phA_np, 2), 956, y + 14)
	put(img, up(compose_compact(bg, bustA, photo_frame_compact(true)), 3), 1060, y + 14)
	label(img, "COMPACTA 36X26 (ACADEMIA)", 1060, y + 96, "g3")
	label(img, "FUNDO", 16, y + 128, "g3")
	label(img, "MOLDURA Q0", 168, y + 128, "g3")
	label(img, "MOLDURA Q1", 340, y + 128, "g3")
	label(img, "MONTADA (LOOK A / LOOK B) 4X, 1X, 2X", 512, y + 128, "g3")

	y = 200
	label(img, "2. V7 (2X): A MAO DO OSMAR - Q0 DESCE COM A FOTO / Q1 PRENDE (NAIL_KNOCK) / Q2 SAI. GARAGE_FINAL_PHOTO_SPOT (262,108)", 16, y, "y1")
	for k in 3:
		put(img, up(gar_steps[k], 2), 16 + k * 396, y + 14)
	put(img, up(strip_frames(hand), 3), 16, y + 296, "g0")
	label(img, "HAND_PIN_PHOTO 3X (32X86, PIVO 12,80 = PERCEVEJO)", 16 + 300, y + 296, "g3")

	y = 770
	label(img, "3. V8 (2X): PAPER_WIPE_GARAGE - O PAPEL COME A COR PELAS BORDAS (QUADROS 1, 3, 5, 7 DE 8). FICAM AS FOTOS A LAPIS NO FIO; A NOVA NA LUZ", 16, y, "y1")
	for k in 4:
		put(img, up(wipe_prev[k], 1), 16 + k * 206, y + 14)
	put(img, up(wipe_prev[3], 2), 840, y + 14)
	label(img, "PAPER_WIPE_SCREEN (640X360, E1 AO CONTRARIO) 1/4:", 16, y + 160, "g3")
	for k in 4:
		var wb: Image = L.blank(640, 360)
		L.R(wb, 0, 0, 640, 360, "br2")
		bl(wb, wipe_s[k * 2 + 1], 0, 0)
		wb.resize(160, 90, Image.INTERPOLATE_NEAREST)
		put(img, wb, 16 + k * 170, y + 174)

	y = 1070
	label(img, "4. CREDITOS MONTADOS SO COM AS PECAS: PAGINA (LADRILHO 190), LUZ DA LAMPADA, FIO, PERCEVEJO, CARTOES, FAIXA DE TEXTO. K4 / K7", 16, y, "y1")
	put(img, k4, 16, y + 14)
	put(img, k7, 664, y + 14)
	var py2 := y + 388
	put(img, up(A.card, 2), 16, py2, "d1")
	put(img, up(A.card_old, 2), 150, py2, "d1")
	put(img, up(A.john_pencil, 2), 250, py2)
	put(img, up(A.old_pencil, 2), 370, py2)
	put(img, up(A.span, 3), 450, py2, "white")
	put(img, up(A.thread, 3), 450, py2 + 30, "white")
	put(img, up(A.pin, 6), 450, py2 + 46, "white")
	put(img, A.light, 700, py2)
	put(img, A.band, 900, py2, "white")
	label(img, "CARTAO 62X66 / ANTIGO 42X48 / JOHN JOVEM E FOTO ANTIGA A LAPIS / FIO (VAO 76, LADRILHO 64) / PERCEVEJO", 16, py2 + 140, "g3")
	label(img, "LUZ 241X300 / FAIXA 400X44", 700, py2 + 306, "g3")

	y = 1810
	label(img, "5. MENU: CARTAO EM (409,122), FOTO EM (+8,+4)   6. DOJO: FOTO EM (262,102)   7. SELO VENCEU O JOHN", 16, y, "y1")
	put(img, menu.get_region(Rect2i(300, 60, 300, 200)), 16, y + 14)
	put(img, up(menu.get_region(Rect2i(396, 114, 84, 72)), 3), 330, y + 14)
	put(img, up(card, 3), 600, y + 14, "b1")
	put(img, up(room.get_region(Rect2i(220, 80, 120, 80)), 3), 784, y + 14)
	put(img, up(mural_s, 3), 16, y + 260)
	put(img, up(seal, 4), 270, y + 260, "d1")
	put(img, up(seal_t, 3), 370, y + 260, "d1")
	put(img, up(seal_b, 4), 370, y + 310, "d1")
	label(img, "SELO 20X24 EM (-6,48) DO RETRATO (O DE HONRA FICA EM (48,48)); TIRA PRONTA; FITA 9-SLICE 18X13", 370, y + 380, "g3")

	y = 2340
	label(img, "8. A FOTO NOVA AO LADO DA FOTO ANTIGA EM CADA LOCAL (CANTO DA MOLDURA 40X28; 2X). PIOR CASO: OSMAR NO PONTO E SACO DE LADO", 16, y, "y1")
	var locs := location_checks(phB, compose_compact(bg, bustB, photo_frame_compact(true)))
	for i in locs.size():
		var cx := 16 + (i % 2) * 650
		var cy := y + 14 + (i / 2) * 412
		label(img, str(locs[i][0]), cx, cy, "g3")
		put(img, locs[i][1], cx, cy + 12)

	img.save_png(ROOT + "docs/arte/mockups/fase11b_final.png")
	print("ok: prancha gravada")
	quit()
