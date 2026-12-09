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
const BOARD_POS := Vector2i(2, 54)   # canto de cima à esquerda do sprite (42x32), na ruína, à esquerda do arco
func notice_board() -> Image:
	var w := 40
	var h := 30
	var im: Image = L.blank(w, h)
	# moldura de ripas da reforma (madeira nova) e fundo de tábuas mais escuras
	L.R(im, 0, 0, w, h, "br2")
	L.R(im, 0, 0, w, 1, "y0")
	L.R(im, 0, h - 1, w, 1, "br1")
	L.R(im, 0, 0, 1, h, "br3")
	for y in range(3, h - 3):
		for x in range(3, w - 3):
			var c := "br1" if ((y - 3) / 6) % 2 == 0 else "br0"
			if (y - 3) % 6 == 5:
				c = "d1"
			elif hsh(x / 3, y, 70) > 0.85:
				c = "br2" if c == "br1" else "br1"
			P(im, x, y, c)
	L.R(im, 2, 2, w - 4, 1, "br0")
	L.R(im, 2, 2, 1, h - 4, "br0")
	# papéis presos (uns tortos), cada um com a tachinha de uma cor
	var papers := [[5, 5, 10, 9, "cream", "r2"], [17, 4, 8, 11, "white", "b2"], [27, 6, 9, 8, "cream", "y1"],
		[6, 16, 12, 9, "white", "gr2"], [21, 17, 13, 8, "cream", "r2"]]
	for i in papers.size():
		var pp: Array = papers[i]
		L.R(im, pp[0], pp[1], pp[2], pp[3], pp[4])
		L.R(im, pp[0] + 1, pp[1] + pp[3], pp[2], 1, "d1")   # sombrinha
		# linhas de texto (rabisco) ou desenho
		match i:
			0:
				for ly in [pp[1] + 3, pp[1] + 5, pp[1] + 7]:
					L.R(im, pp[0] + 2, ly, pp[2] - 4 - (ly % 3), 1, "g1")
			1:
				# a escadaria rabiscada com 900
				for k in 3:
					L.R(im, pp[0] + 1 + k * 2, pp[1] + 8 - k * 2, 2, 1, "d2")
					L.R(im, pp[0] + 3 + k * 2, pp[1] + 6 - k * 2, 1, 2, "d2")
				P(im, pp[0] + 2, pp[1] + 3, "r1")
				P(im, pp[0] + 3, pp[1] + 3, "r1")
			2:
				L.R(im, pp[0] + 2, pp[1] + 3, pp[2] - 4, 1, "r1")
				L.R(im, pp[0] + 2, pp[1] + 5, pp[2] - 5, 1, "g1")
			3:
				# papel de tirinhas para arrancar (2 já foram)
				L.R(im, pp[0] + 2, pp[1] + 2, pp[2] - 4, 1, "g1")
				for k in 5:
					var tx: int = pp[0] + 1 + k * 2
					if k == 1 or k == 3:
						L.R(im, tx, pp[1] + 5, 1, 4, "br1")
					else:
						L.R(im, tx, pp[1] + 5, 1, 4, pp[4])
						P(im, tx, pp[1] + 6, "g1")
					P(im, tx + 1, pp[1] + 5, "g2")
			4:
				for ly in [pp[1] + 2, pp[1] + 4, pp[1] + 6]:
					L.R(im, pp[0] + 2, ly, pp[2] - 3 - (ly % 4), 1, "g1")
		P(im, pp[0] + pp[2] / 2, pp[1], pp[5])
		P(im, pp[0] + pp[2] / 2, pp[1] + 1, "ink")
	# canto dobrado no papel branco de cima
	P(im, 24, 4, "g3")
	P(im, 24, 5, "g3")
	P(im, 23, 4, "br1")
	# prego no meio de cima com o barbante de pendurar (vai até o prego da pedra, acima)
	P(im, w / 2, 0, "st3")
	P(im, w / 2, 1, "st0")
	return im

func make_notice_board() -> void:
	var base := notice_board()
	var W2 := base.get_width() + 2
	var H2 := base.get_height() + 2
	var normal: Image = L.blank(W2, H2)
	blend(normal, L.outlined(base), 0, 0)
	# destaque do hover: contorno de 1 px amarelo por fora do ink + a moldura clareia 1 degrau
	var hover: Image = L.blank(W2, H2)
	var lit := base.duplicate()
	for y in lit.get_height():
		for x in lit.get_width():
			var c = lit.get_pixel(x, y)
			if c.a > 0.0 and (x <= 2 or y <= 2 or x >= lit.get_width() - 3 or y >= lit.get_height() - 3):
				lit.set_pixel(x, y, L.shade(c, 1))
	blend(hover, L.outlined(lit, "y1"), 0, 0)
	F["temple_notice_board"] = [normal, hover]
	META["temple_notice_board"] = {"rel": "temple/temple_notice_board.png", "frame_size": [W2, H2], "frames": 2, "fps": 0.0,
		"pivot": [0, 0], "pos": [BOARD_POS.x, BOARD_POS.y], "click_rect": [BOARD_POS.x, BOARD_POS.y, W2, H2],
		"anim": {"normal": [0], "hover": [1]}, "layer": "wall", "z": -45, "replaces": "wall_mural (no templo não há mural)",
		"note": "Fase 9c1: QUADRO DE AVISOS de madeira da reforma (42x32): tábuas escuras numa moldura de ripas novas, 5 papéis presos com tachinhas coloridas (lista, a escadaria rabiscada com 900, papel de tirinhas com 2 arrancadas), prego e barbante. Pendurado na ruína, à esquerda do arco, acima dos recortes do beco (3,92). Quadro 0 = normal, 1 = hover (contorno amarelo e moldura 1 degrau mais clara). Clique abre o pop-up (UI/UX + Roteirista)."}
	if not NO_ASSETS:
		strip([normal, hover]).save_png(R + "assets/sprites/temple/temple_notice_board.png")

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
	var b: Image = L.blank(BW, 2200)
	L.R(b, 0, 0, BW, 2200, "ink")
	L.text(b, "FASE 9C1 - PEÇAS DO TEMPLO (NO LUGAR DOS DUBLÊS)", 16, 10, "y1", 2, "d1")
	label(b, "À ESQUERDA DE CADA PAR: O QUE ERA. À DIREITA: A VERSÃO DO TEMPLO. AMPLIADO 4X (PLACA E QUADRO 3X).", 16, 32, "cream")
	var x := 16
	var y := 52
	var rowh := 0
	var order := ["icon_location_temple", "icon_region_temple", "icon_move_temple", "icon_move_temple_9", "ui_move_card_temple",
		"ui_move_card_temple_ready", "ui_move_card_temple_dim", "icon_climbers", "ui_badge_temple_zoom", "temple_notice_board"]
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
	# 1) o quadro de avisos na cena (tarde), normal e com o mouse em cima
	T.set_hour("afternoon")
	T.build_layers()
	var sc: Image = T.compose(0, true, false)
	var sc2: Image = sc.duplicate()
	blend(sc, F["temple_notice_board"][0], BOARD_POS.x, BOARD_POS.y)
	blend(sc2, F["temple_notice_board"][1], BOARD_POS.x, BOARD_POS.y)
	label(b, "QUADRO DE AVISOS NA RUÍNA, À ESQUERDA DO ARCO (2,54; 42X32). ESQUERDA: NORMAL. DIREITA: HOVER (RECORTE 3X).", 16, y, "y1")
	blend(b, sc, 16, y + 14)
	var cr := Rect2i(0, 40, 90, 110)
	blend(b, scaled(sc.get_region(cr), 3), 672, y + 14)
	blend(b, scaled(sc2.get_region(cr), 3), 672 + 280, y + 14)
	y += 14 + 360 + 20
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
