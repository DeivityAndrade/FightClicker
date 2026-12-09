extends SceneTree
## Fase 9c1 (Diretor de Arte): peças do TEMPLO que ainda eram dublês. PLACEHOLDER gerado por código, 100% original.
## Mesmo tamanho, quadros e pivô das peças que substituem; material de templo (pedra, madeira da reforma, corda, pôr do sol).
##
## Rodar de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase9c1_pecas.gd -- <repo> [--no-assets]
## Grava:
##   assets/sprites/temple/<id>.png             (ícones, cartões, placa, quadro de avisos)
##   assets/sprites/menu/menu_parede_templo.png (fundo do menu principal depois do templo)
##   tools/art/fase9c1_pecas.json               registro (rel, frame_size, frames, fps, pivot, replaces, note[, anim, pos])
##   docs/arte/mockups/fase9c1_pecas.png        prancha (lado a lado com o que substituem, e na cena)

var R := ""
var L
var T
var MAN := {}
var META := {}
var F := {}
var NO_ASSETS := false
var _names := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	L = load(R + "tools/art/pixel_lib.gd").new()
	L.add_ramp(["p0", "ds0", "ds1", "ds2", "ds3", "y1", "y2"], ["", "6b3f78", "a8587e", "d86f6e", "f6a35e", "", ""])
	for k in L.C:
		var hx: String = (L.C[k] as Color).to_html(false)
		if not _names.has(hx) or k.length() < 3:
			_names[hx] = k
	var f := FileAccess.open(R + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	make_icons()
	make_move()
	make_badge()
	make_climbers_icon()
	make_notice_board()
	make_menu_bg()
	if not NO_ASSETS:
		var fo := FileAccess.open(R + "tools/art/fase9c1_pecas.json", FileAccess.WRITE)
		fo.store_string(JSON.stringify(META, "\t", true))
		fo.close()
	make_board()
	print("9c1 peças: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "")
	quit()

# ================================================================== util
func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func sheet_of(id: String) -> Array:
	var e := spr(id)
	var im := load_png(R + str(e.file).replace("res://", ""))
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var out := []
	for i in maxi(im.get_width() / fw, 1):
		out.append(im.get_region(Rect2i(i * fw, 0, fw, fh)))
	return out

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

func cname(c: Color) -> String:
	return _names.get(c.to_html(false), "")

func P(img: Image, x: int, y: int, c) -> void:
	L.P(img, x, y, c)

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func save(id: String, frames: Array, replaces: String, note: String, extra := {}) -> void:
	F[id] = frames
	var src := spr(replaces)
	var e := {"rel": "temple/" + id + ".png", "frame_size": [frames[0].get_width(), frames[0].get_height()],
		"frames": frames.size(), "fps": float(src.get("fps", 0.0)) if not src.is_empty() else 0.0,
		"pivot": src.get("pivot", [0, 0]) if not src.is_empty() else [0, 0], "replaces": replaces, "note": "Fase 9c1: " + note}
	for k in ["anim", "pos"]:
		if src.has(k):
			e[k] = src[k]
	e.merge(extra, true)
	META[id] = e
	if not NO_ASSETS:
		strip(frames).save_png(R + "assets/sprites/temple/" + id + ".png")

func swap(src: Image, m: Dictionary) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var n := cname(c)
			if m.has(n):
				im.set_pixel(x, y, L.col(m[n]))
	return im

# ================================================================== desenhos comuns
## portal do templo (2 pilares + viga) em miniatura; w = vão
func portal(img: Image, x: int, y: int, w: int, h: int, stone := "g2", wood := "br3") -> void:
	L.R(img, x, y, w, 2, wood)
	L.R(img, x, y + 1, w, 1, "br1")
	L.R(img, x + 1, y + 2, 2, h - 2, stone)
	L.R(img, x + w - 3, y + 2, 2, h - 2, stone)
	P(img, x + 2, y + 2, "g3")
	P(img, x + w - 2, y + 2, "g3")

func sunset_bg(img: Image, x0: int, y0: int, w: int, h: int, bright := false) -> void:
	var ramp := ["p0", "ds0", "ds1", "ds2", "ds3"] if not bright else ["ds0", "ds1", "ds2", "ds3", "y1"]
	for y in h:
		for x in w:
			var t := float(y) / float(h - 1) * (ramp.size() - 1)
			var i := int(t)
			if t - i > L.BAYER[y % 4][x % 4] / 16.0 + 0.03:
				i += 1
			P(img, x0 + x, y0 + y, ramp[clampi(i, 0, ramp.size() - 1)])

func mountain(img: Image, x0: int, yb: int, w: int, h: int, c0 := "g0", c1 := "g1") -> void:
	for x in w:
		var u := absf((x + 0.5) / w - 0.5) * 2.0
		var top := yb - int(round(h * (1.0 - u)))
		for y in range(top, yb):
			P(img, x0 + x, y, c1 if x < w / 2 else c0)

# ================================================================== ícone do local / região
func make_icons() -> void:
	# 16x16: a serra com o portal no topo e o sol se pondo
	var i16: Image = L.blank(16, 16)
	L.ellipse(i16, 11.5, 6.5, 2.2, 2.2, "y1")
	P(i16, 11, 6, "y2")
	mountain(i16, 0, 16, 16, 9, "g0", "g1")
	for x in range(5, 11):
		P(i16, x, 8 + absi(x - 8) / 2, "g2")
	portal(i16, 5, 4, 7, 5)
	L.R(i16, 0, 14, 16, 2, "ds2")
	P(i16, 3, 14, "ds3")
	P(i16, 12, 15, "ds3")
	var o16 = L.outlined(i16).get_region(Rect2i(1, 1, 16, 16))
	save("icon_region_temple", [o16], "icon_region_elite", "ícone 16x16 da região do TEMPLO (a serra com o portal no topo e o pôr do sol).")
	# 9x9: pico com o portal
	var i9: Image = L.blank(9, 9)
	mountain(i9, 0, 9, 9, 5, "g0", "g1")
	L.R(i9, 2, 2, 5, 1, "br3")
	P(i9, 2, 3, "g2")
	P(i9, 6, 3, "g2")
	P(i9, 2, 4, "g2")
	P(i9, 6, 4, "g2")
	P(i9, 7, 1, "y1")
	L.R(i9, 0, 8, 9, 1, "ds2")
	save("icon_location_temple", [i9], "icon_location_elite", "ícone 9x9 do local TEMPLO (pico com o portal; no lugar do icon_location_elite).")
	F["icon_region_temple_9"] = [i9]

# ================================================================== mudança: ícone, cartão
## a escadaria de pedra subindo até o portal
func stairs_icon(size: int, stone := "g1", top := "g3", wood := "br3") -> Image:
	var im: Image = L.blank(size, size)
	if size >= 16:
		for s in 5:
			var x := 1 + s * 2
			var y := 13 - s * 2
			L.R(im, x, y, 14 - x, 2, stone)
			L.R(im, x, y, 14 - x, 1, top)
		portal(im, 8, 1, 7, 5, "g2", wood)
		P(im, 2, 3, "y1")
	else:
		for s in 3:
			L.R(im, s * 2, 7 - s * 2, 9 - s * 2, 2, stone)
			L.R(im, s * 2, 7 - s * 2, 9 - s * 2, 1, top)
		L.R(im, 4, 0, 5, 1, wood)
		P(im, 4, 1, "g2")
		P(im, 8, 1, "g2")
	return im

func make_move() -> void:
	var i16 := stairs_icon(16)
	save("icon_move_temple", [L.outlined(i16).get_region(Rect2i(1, 1, 16, 16))], "icon_move_elite",
		"mudança para o templo 16x16 = a escadaria de pedra subindo até o portal (no lugar do crachá).")
	save("icon_move_temple_9", [stairs_icon(9)], "icon_move_elite_9", "escadaria 9x9 (bloco PRÓXIMA e dicas).")
	for v in [["ui_move_card_temple", "ui_move_card_elite", false, false], ["ui_move_card_temple_ready", "ui_move_card_elite_ready", true, false],
			["ui_move_card_temple_dim", "ui_move_card_elite_dim", false, true]]:
		var c: Image = L.blank(20, 20)
		L.R(c, 0, 0, 20, 20, "ink")
		if v[3]:
			L.R(c, 1, 1, 18, 18, "d1")
			L.R(c, 1, 1, 18, 1, "d2")
		else:
			sunset_bg(c, 1, 1, 18, 18, v[2])
			L.R(c, 1, 1, 18, 1, "ds1" if not v[2] else "ds3")
		var ic := stairs_icon(16, "g1" if not v[3] else "g0", "g3" if not v[3] else "g1", "br3" if not v[3] else "g1")
		blend(c, L.outlined(ic).get_region(Rect2i(1, 1, 16, 16)), 2, 2)
		save(v[0], [c], v[1], "cartão da mudança para o templo (20x20): escadaria e portal sobre o pôr do sol%s." %
			(" (dá para pagar: céu mais claro)" if v[2] else (" (sem dinheiro: cinza)" if v[3] else "")))

# ================================================================== crachá grande -> placa de madeira (80x56)
func make_badge() -> void:
	var b: Image = L.blank(80, 56)
	# corda de pendurar
	for i in 25:
		var t := i / 24.0
		var x := int(lerpf(22.0, 58.0, t))
		var y := int(9.0 - sin(t * PI) * 8.0)
		P(b, x, y, "cream" if i % 3 else "g3")
	P(b, 40, 0, "st2")
	# tábua: 3 pranchas da reforma
	L.R(b, 0, 9, 80, 47, "ink")
	for y in range(10, 55):
		for x in range(1, 79):
			var plank := (y - 10) / 15
			var c := "br2" if plank % 2 == 0 else "br3"
			if (y - 10) % 15 == 0 and y > 10:
				c = "br1"
			elif hsh(x / 3, y, 7 + plank) > 0.86:
				c = "br1" if c == "br2" else "br2"
			if y == 10:
				c = "y0"
			P(b, x, y, c)
	# pregos
	for p in [[3, 12], [76, 12], [3, 52], [76, 52], [3, 25], [76, 25], [3, 40], [76, 40]]:
		P(b, p[0], p[1], "st3")
		P(b, p[0], p[1] + 1, "st0")
	# portal pirografado à esquerda + letras queimadas
	for x in range(6, 22):
		var u := absf((x + 0.5 - 14.0) / 8.0)
		for y in range(int(30 + 12 * u), 34):
			P(b, x, y, "br0")
	L.R(b, 8, 16, 13, 2, "br0")
	L.R(b, 9, 18, 2, 14, "br0")
	L.R(b, 18, 18, 2, 14, "br0")
	L.R(b, 6, 36, 16, 1, "br0")
	L.R(b, 8, 39, 12, 1, "br0")
	L.R(b, 10, 42, 8, 1, "br0")
	L.text(b, "TEMPLO NA", 25, 15, "br0", 1)
	L.text(b, "MONTANHA", 25, 25, "br0", 1)
	# o R da escola queimado no canto e "900 DEGRAUS"
	var sym := load_png(R + "assets/sprites/ui/school_symbol_16.png")
	for y in 16:
		for x in 16:
			if sym.get_pixel(x, y).a > 0.0 and sym.get_pixel(x, y).v < 0.6:
				P(b, 59 + x, 36 + y, "br0")
	L.text(b, "900", 25, 38, "d1", 1)
	for x in range(25, 52):
		if x % 2 == 0:
			P(b, x, 47, "br1")
	save("ui_badge_temple_zoom", [b], "ui_badge_elite_zoom",
		"placa grande da chegada ao templo (80x56, mostrada em 2x): tábua da reforma pendurada por uma corda, o portal e TEMPLO NA MONTANHA pirografados, o R da escola queimado e 900 (os degraus).")

# ================================================================== retrato dos SUBIDORES (Dona Neusa)
func make_climbers_icon() -> void:
	var e := spr("climber_neusa")
	var path := R + "assets/sprites/characters/climber_neusa_idle.png"
	if not FileAccess.file_exists(path):
		print("AVISO: sem climber_neusa; icon_climbers não gerado")
		return
	var fr := load_png(path).get_region(Rect2i(0, 0, 48, 72))
	var u := fr.get_used_rect()
	var top := u.position.y
	var xs := 0
	var nx := 0
	for y in range(top, top + 12):
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.0:
				xs += x
				nx += 1
	var cx := int(round(float(xs) / maxf(nx, 1)))
	var im := fr.get_region(Rect2i(cx - 8, top - 1, 16, 16))
	save("icon_climbers", [im], "icon_students",
		"retrato 16x16 dos SUBIDORES (gente que sobe a serra) para o painel EQUIPE: a Dona Neusa, recorte do climber_neusa (como o icon_students).")

# ================================================================== quadro de avisos de madeira (peça nova, clicável)
## QUADRO DE AVISOS em pé no chão do terraço: 2 postes grossos, telhadinho de tábuas (pintura azul da escola descascando, musgo),
## moldura, painel de tábuas com papéis pregados (rasgados, um pendurado por 1 prego), lampião no beiral, capim no pé.
## Sprite 68x88 (o desenho tem 64x84 + contorno + 1 px livre para o contorno do hover). Pés em (34,82) do sprite.
const BOARD_W := 64
const BOARD_H := 84
const BOARD_PIVOT := Vector2i(34, 82)
const BOARD_FEET := Vector2i(38, 324)          # pés no chão do terraço (canto da frente à esquerda; sprite de x 2 a 69)
const BOARD_LAMP := Vector2i(59, 22)           # chama do lampião (coordenadas do desenho 64x84)

func board_base(lit: bool) -> Image:
	var w := BOARD_W
	var h := BOARD_H
	var im: Image = L.blank(w, h)
	# --- postes grossos (madeira velha), do beiral ao chão
	for px in [5, 53]:
		for y in range(12, 81):
			for x in range(px, px + 6):
				var fx = x - px
				var c := "br1"
				if fx == 0:
					c = "br0"
				elif fx >= 4:
					c = "br2"
				if hsh(x, y / 4, 80) > 0.86:
					c = "br0" if c != "br0" else "d1"
				P(im, x, y, c)
		# pé enterrado: terra e pedrinha
		L.R(im, px - 1, 79, 8, 2, "br0")
		P(im, px + 6, 79, "g1")
	# --- travessa de baixo (prateleirinha)
	L.R(im, 9, 63, 46, 3, "br2")
	L.R(im, 9, 63, 46, 1, "br3")
	L.R(im, 9, 66, 46, 1, "br0")
	# --- moldura e painel de tábuas
	L.R(im, 9, 17, 46, 46, "br2")
	L.R(im, 9, 17, 46, 1, "y0")
	L.R(im, 9, 17, 1, 46, "br3")
	for y in range(20, 60):
		for x in range(12, 52):
			var plank := (x - 12) / 8
			var c := "br1" if plank % 2 == 0 else "br2"
			if (x - 12) % 8 == 0:
				c = "br0"
			elif hsh(x, y / 3, 81 + plank) > 0.88:
				c = "br0" if c == "br1" else "br1"
			P(im, x, y, c)
	L.R(im, 11, 19, 42, 1, "br0")   # sombra da moldura em cima
	L.R(im, 11, 19, 1, 42, "br0")
	# pintura azul da escola na moldura, descascando
	for x in range(9, 55):
		for y in [17, 18, 60, 61, 62]:
			if hsh(x, y, 82) > 0.45:
				P(im, x, y, "b2" if y == 17 else "b1")
	for y in range(17, 63):
		for x in [9, 10, 53, 54]:
			if hsh(x, y, 83) > 0.5:
				P(im, x, y, "b1" if x < 20 else "b0")
	# --- papéis pregados (amarelados), uns rasgados
	var papers := [[14, 22, 11, 13, "cream", 0], [27, 21, 12, 10, "white", 1], [41, 23, 9, 12, "cream", 2],
		[14, 39, 10, 11, "white", 3], [26, 35, 13, 14, "cream", 4], [41, 40, 9, 9, "cream", 5]]
	for pp in papers:
		var x0: int = pp[0]
		var y0: int = pp[1]
		var pw: int = pp[2]
		var ph: int = pp[3]
		var kind: int = pp[5]
		for y in ph:
			for x in pw:
				var xx := x0 + x
				var yy := y0 + y
				# rasgado: borda de baixo serrilhada nos papéis 1 e 5
				if (kind == 1 or kind == 5) and y >= ph - 3 and hsh(x, kind, 84) * 3.0 < float(y - (ph - 3)):
					continue
				# papel 3 pendurado por 1 prego: torto (desloca 1 px por 4 linhas)
				if kind == 3:
					xx += y / 4
				var c: String = pp[4]
				if x == pw - 1 or y == ph - 1:
					c = "g3"
				P(im, xx, yy, c)
		# rabiscos e o que cada um tem
		match kind:
			0:
				L.R(im, x0 + 2, y0 + 2, pw - 4, 1, "r1")
				for ly in [y0 + 5, y0 + 7, y0 + 9]:
					L.R(im, x0 + 2, ly, pw - 4 - (ly % 3), 1, "g1")
			1:
				for ly in [y0 + 2, y0 + 4]:
					L.R(im, x0 + 2, ly, pw - 4, 1, "g1")
			2:
				# o R da escola em miniatura
				for p in [[3, 3], [3, 4], [3, 5], [3, 6], [3, 7], [4, 3], [5, 4], [4, 5], [5, 6], [5, 7]]:
					P(im, x0 + p[0], y0 + p[1], "b1")
				L.R(im, x0 + 2, y0 + 9, pw - 4, 1, "g1")
			3:
				for ly in [2, 4, 6]:
					L.R(im, x0 + 2 + ly / 4, y0 + ly, pw - 5, 1, "g1")
			4:
				# papel de tirinhas para arrancar (3 já foram)
				L.R(im, x0 + 2, y0 + 2, pw - 4, 1, "g1")
				L.R(im, x0 + 2, y0 + 4, pw - 6, 1, "g1")
				for k in 6:
					var tx := x0 + 1 + k * 2
					if k == 1 or k == 2 or k == 4:
						L.R(im, tx, y0 + 8, 1, 6, "br1")
					else:
						P(im, tx + 1, y0 + 9, "g2")
			5:
				L.R(im, x0 + 2, y0 + 2, pw - 4, 1, "g1")
		# prego(s)
		P(im, x0 + pw / 2, y0, "st3")
		if kind != 3:
			P(im, x0 + 1, y0 + 1, "st2")
	# restos de papel arrancado (só o pedaço preso no prego)
	for p in [[46, 50], [21, 54]]:
		P(im, p[0], p[1], "st3")
		L.R(im, p[0] - 1, p[1] + 1, 3, 2, "cream")
		P(im, p[0], p[1] + 3, "g3")
	# barbante cruzando de um prego a outro, com um papelzinho pendurado
	for i in 15:
		var x := 26 + i
		var y := 52 + int(sin(i / 14.0 * PI) * 3.0)
		P(im, x, y, "g3")
	L.R(im, 32, 55, 4, 5, "white")
	P(im, 33, 57, "g1")
	# --- telhadinho: tábuas inclinadas, beiral grosso, pintura descascando, musgo em cima
	for x in w:
		var top := 2 + int(absf(x - w / 2.0) / 9.0)   # cumeeira no meio, cai para os lados
		for y in range(top, 13):
			var c := "br1"
			if y == 12 or y == 11:
				c = "br0" if y == 12 else "br1"   # beiral grosso
			elif (x + 1) % 6 == 0:
				c = "br0"                          # juntas das tábuas
			else:
				# pintura azul descascando
				c = "b1" if hsh(x / 2, y / 2, 85) > 0.42 else ("br2" if hsh(x, y, 86) > 0.5 else "br1")
				if y == top:
					c = "b2" if c == "b1" else "br3"
			P(im, x, y, c)
		# musgo e capim no alto do telhado
		if hsh(x, 0, 87) > 0.45:
			P(im, x, top, "gr1" if hsh(x, 1, 87) > 0.4 else "gr2")
			if hsh(x, 2, 87) > 0.7:
				P(im, x, top - 1, "gr1")
		if hsh(x, 3, 87) > 0.8 and x % 6 != 5:
			P(im, x, top + 1, "gr0")
	# sombra do beiral no painel
	for x in range(9, 55):
		if x % 2 == 0:
			P(im, x, 17, "br1")
	# --- lampião pendurado na ponta direita do beiral
	P(im, BOARD_LAMP.x, 13, "d1")
	P(im, BOARD_LAMP.x, 14, "d1")
	L.R(im, BOARD_LAMP.x - 2, 15, 5, 1, "st0")
	L.R(im, BOARD_LAMP.x - 2, 16, 5, 6, "st0")
	L.R(im, BOARD_LAMP.x - 1, 17, 3, 4, "y1" if lit else "st2")
	if lit:
		P(im, BOARD_LAMP.x, 18, "y2")
		P(im, BOARD_LAMP.x, 19, "y2")
	else:
		P(im, BOARD_LAMP.x - 1, 17, "white")
	L.R(im, BOARD_LAMP.x - 2, 22, 5, 1, "br2")
	# --- capim no pé dos postes e entre eles
	for i in 40:
		var x := int(hsh(i, 1, 88) * w)
		var near := absf(x - 8) < 7 or absf(x - 56) < 7
		if not near and hsh(i, 2, 88) > 0.4:
			continue
		var hh := 2 + int(hsh(i, 3, 88) * 5)
		for k in hh:
			P(im, x, 81 - k, "gr1" if k < hh - 1 else "gr2")
		if hsh(i, 4, 88) > 0.85:
			P(im, x, 81 - hh, ["y1", "white", "r3"][i % 3])
	return im

## a mesma peça numa hora: troca de cor na paleta (como o terraço) e o lampião aceso quando a hora tem lampião
func board_for_hour(h: String) -> Array:
	T.set_hour(h)
	var HR: Dictionary = T.HR
	var lit: bool = HR.lamps
	var base := board_base(lit)
	var dark: int = HR.dark
	for y in base.get_height():
		for x in base.get_width():
			var c := base.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var ll := 0
			if lit:
				var d := Vector2(x - BOARD_LAMP.x, (y - 19) * 1.2).length()
				var v := clampf((30.0 - d) / 12.0, 0.0, 2.0) if dark > 0 else clampf((14.0 - d) / 14.0 * 1.4, 0.0, 1.0)
				var b := int(floor(v))
				ll = b + (1 if v - b > (L.BAYER[y % 4][x % 4] + 0.5) / 16.0 else 0)
			var lvl := dark - ll
			# o lampião e a chama nunca escurecem
			if Vector2i(x, y).distance_to(Vector2i(BOARD_LAMP.x, 19)) < 3.5:
				lvl = 0
			if lvl != 0:
				base.set_pixel(x, y, T.night(c, lvl))
	var outl = L.outlined(base)           # 66x86
	var normal: Image = L.blank(BOARD_W + 4, BOARD_H + 4)
	blend(normal, outl, 1, 1)
	var hover: Image = L.blank(BOARD_W + 4, BOARD_H + 4)
	blend(hover, L.outlined(outl, "y1"), 0, 0)
	return [normal, hover]

func make_notice_board() -> void:
	T = load(R + "tools/art/templo_lib.gd").new()
	T.setup(R)
	var spr_pivot := BOARD_PIVOT + Vector2i(2, 2)   # +1 do contorno, +1 da folga do hover
	var top_left := BOARD_FEET - spr_pivot
	for h in T.ORDER:
		var fr := board_for_hour(h)
		var id = "temple_notice_board_" + h
		F[id] = fr
		META[id] = {"rel": "temple/" + id + ".png", "frame_size": [fr[0].get_width(), fr[0].get_height()], "frames": 2, "fps": 0.0,
			"pivot": [spr_pivot.x, spr_pivot.y], "pos": [BOARD_FEET.x, BOARD_FEET.y], "top_left": [top_left.x, top_left.y],
			"sort_y": BOARD_FEET.y, "click_rect": [top_left.x + 2, top_left.y + 2, BOARD_W, BOARD_H],
			"anim": {"normal": [0], "hover": [1]}, "layer": "aparelho", "hour": h, "lamp_lit": T.HR.lamps,
			"replaces": "wall_mural (no templo não há mural; peça nova, clicável)",
			"note": "Fase 9c1: QUADRO DE AVISOS em pé (desenho 64x84 num sprite 68x88): 2 postes grossos, telhadinho de tábuas com a pintura azul da escola descascando e musgo, moldura, painel de tábuas com papéis pregados (rasgados, um torto num prego só, um de tirinhas, restos arrancados, barbante), lampião no beiral (aceso em dawn/sunset/night) e capim no pé. Hora %s. pos = pés (pivô) no canto da frente à esquerda; entra na ordem da gente por sort_y. Quadro 0 normal, 1 hover (contorno amarelo). Clique abre o pop-up." % h}
		if not NO_ASSETS:
			strip(fr).save_png(R + "assets/sprites/temple/" + id + ".png")
	if not NO_ASSETS and FileAccess.file_exists(R + "assets/sprites/temple/temple_notice_board.png"):
		DirAccess.remove_absolute(R + "assets/sprites/temple/temple_notice_board.png")   # versão pequena na ruína (descartada)


# ================================================================== fundo do menu principal no templo
func make_menu_bg() -> void:
	T = load(R + "tools/art/templo_lib.gd").new()
	T.setup(R)
	T.set_hour("sunset")
	T.build_layers()
	var sc: Image = T.compose(0, false, false)
	F["menu_parede_templo"] = [sc]
	META["menu_parede_templo"] = {"rel": "menu/menu_parede_templo.png", "frame_size": [640, 360], "frames": 1, "fps": 0.0, "pivot": [0, 0],
		"replaces": "menu_parede (assets/sprites/menu/menu_parede.png)",
		"note": "Fase 9c1: fundo do menu principal depois de chegar ao templo (640x360 em 0,0, mesmo lugar do menu_parede): a vista do templo no pôr do sol, a cena aprovada, sem gente. A faixa (y 26..114), o logo e os botões (x 244..396) continuam por cima. Os cartazes da parede (parede.json) não combinam com o céu aberto: com este fundo, não desenhar as camadas da parede."}
	if not NO_ASSETS:
		sc.save_png(R + "assets/sprites/menu/menu_parede_templo.png")

# ================================================================== prancha
func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func menu_img(id: String) -> Image:
	return load_png(R + "assets/sprites/menu/" + id + ".png")

func tile_x(dst: Image, src: Image, x0: int, y: int, w: int) -> void:
	var x := x0
	while x < w:
		blend(dst, src, x, y)
		x += src.get_width()

func make_board() -> void:
	var BW := 1312
	var b: Image = L.blank(BW, 2600)
	L.R(b, 0, 0, BW, 2600, "ink")
	L.text(b, "FASE 9C1 - PEÇAS DO TEMPLO (NO LUGAR DOS DUBLÊS)", 16, 10, "y1", 2, "d1")
	label(b, "À ESQUERDA DE CADA PAR: O QUE ERA. À DIREITA: A VERSÃO DO TEMPLO. AMPLIADO 4X (PLACA E QUADRO 3X).", 16, 32, "cream")
	var x := 16
	var y := 52
	var rowh := 0
	var order := ["icon_location_temple", "icon_region_temple", "icon_move_temple", "icon_move_temple_9", "ui_move_card_temple",
		"ui_move_card_temple_ready", "ui_move_card_temple_dim", "icon_climbers", "ui_badge_temple_zoom"]
	for id in order:
		if not META.has(id):
			continue
		var rep: String = META[id].replaces
		var fr: Array = F[id]
		var k := 3 if fr[0].get_width() > 30 else 4
		var nfr := mini(fr.size(), 2)
		var old: Image = sheet_of(rep)[0] if not spr(rep).is_empty() else null
		var cw: int = fr[0].get_width() * k
		var need: int = (cw + 6) * (nfr + (1 if old != null else 0)) + 12
		need = maxi(need, L.text_w(id) + 10)
		if x + need > BW - 10:
			x = 16
			y += rowh + 30
			rowh = 0
		var cx := x
		if old != null:
			L.R(b, cx - 1, y + 11, old.get_width() * k + 2, old.get_height() * k + 2, "d2")
			blend(b, scaled(old, k), cx, y + 12)
			cx += old.get_width() * k + 8
		for i in nfr:
			L.R(b, cx - 1, y + 11, cw + 2, fr[i].get_height() * k + 2, "g0")
			blend(b, scaled(fr[i], k), cx, y + 12)
			cx += cw + 6
		label(b, id, x, y, "y1")
		label(b, "<- " + rep, x, y + 14 + fr[0].get_height() * k + 2, "g3")
		rowh = maxi(rowh, fr[0].get_height() * k + 12)
		x += need + 14
	y += rowh + 40
	# 1) o quadro de avisos na cena: tarde e noite (com gente para escala), e o recorte 3x com o hover
	var tl: Array = META["temple_notice_board_afternoon"].top_left
	label(b, "QUADRO DE AVISOS EM PÉ NO CANTO DA FRENTE À ESQUERDA (PÉS EM %d,%d; SORT_Y %d). TARDE E NOITE." % [BOARD_FEET.x, BOARD_FEET.y, BOARD_FEET.y], 16, y, "y1")
	var hi := 0
	for h in ["afternoon", "night"]:
		T.set_hour(h)
		T.build_layers()
		var sc: Image = T.compose(0, true, false)
		var sc2: Image = sc.duplicate()
		blend(sc, F["temple_notice_board_" + h][0], int(tl[0]), int(tl[1]))
		blend(sc2, F["temple_notice_board_" + h][1], int(tl[0]), int(tl[1]))
		blend(b, sc, 16 + hi * 656, y + 14)
		var cr := Rect2i(0, 230, 110, 100)
		blend(b, scaled(sc.get_region(cr), 3), 16 + hi * 656, y + 14 + 366)
		blend(b, scaled(sc2.get_region(cr), 3), 16 + hi * 656 + 336, y + 14 + 366)
		hi += 1
	label(b, "RECORTES 3X: NORMAL E HOVER (QUADRO 1, CONTORNO AMARELO).", 16, y + 14 + 366 + 304, "g3")
	y += 14 + 366 + 320 + 10
	# as 6 horas lado a lado (2x)
	label(b, "AS 6 HORAS (temple_notice_board_<hora>), 2X; O LAMPIÃO ACENDE EM DAWN, SUNSET E NIGHT.", 16, y, "y1")
	var hx := 16
	for h in T.ORDER:
		blend(b, scaled(F["temple_notice_board_" + h][0], 2), hx, y + 14)
		label(b, h, hx, y + 14 + 180, "g3")
		hx += 150
	y += 14 + 180 + 24
	# 2) o menu principal com o fundo do templo
	var mn: Image = F["menu_parede_templo"][0].duplicate()
	var faixa := menu_img("menu_faixa_moldura")
	var listras := menu_img("menu_faixa_listras")
	tile_x(mn, listras.get_region(Rect2i(0, 0, listras.get_width(), mini(listras.get_height(), 76))), -16, 30, 640)
	tile_x(mn, faixa, 0, 26, 640)
	blend(mn, menu_img("menu_logo"), 148, 47)
	for i in 4:
		var by := 164 + i * 28
		L.R(mn, 244, by, 152, 22, "ink")
		L.R(mn, 245, by + 1, 150, 20, "r1" if i == 0 else "d1")
		L.text_center(mn, ["CONTINUAR", "NOVO JOGO", "OPÇÕES", "SAIR"][i], 320, by + 8, "white", 1)
	label(b, "MENU PRINCIPAL DEPOIS DO TEMPLO (1X E 2X): FUNDO NOVO, FAIXA, LOGO E BOTÕES COMO HOJE (BOTÕES APROXIMADOS).", 16, y, "y1")
	blend(b, mn, 16, y + 14)
	blend(b, scaled(mn.get_region(Rect2i(160, 120, 320, 240)), 2), 672, y + 14)
	y += 14 + 480 + 10
	b.get_region(Rect2i(0, 0, BW, y)).save_png(R + "docs/arte/mockups/fase9c1_pecas.png")
