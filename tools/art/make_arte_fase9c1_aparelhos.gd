extends SceneTree
## Fase 9c1 (Diretor de Arte): os 6 APARELHOS _temple (Templo na montanha). PLACEHOLDER gerado por código, 100% original.
## Mesma regra do complexo (8b2): mesma forma, quadros, pivô, fps e encaixes da fonte (a versão _gym quando existe, senão a da
## garagem), mas aqui cada cor da fonte vira um MATERIAL do templo (pedra, madeira da reforma, madeira velha, corda, lona, couro,
## palha, ferro velho, bronze) com textura própria, e cada aparelho ganha detalhes desenhados por cima (amarrações, mão-francesa,
## toco do tronco, remendo, sininho). Nomes (design §4.1): saco de lona curtida, escadaria, corda de sino, pera de couro na pedra,
## boneco de corda trançada, tronco enrolado.
##
## Rodar de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase9c1_aparelhos.gd -- <repo> [--no-assets]
## Grava:
##   assets/sprites/equipment/<aparelho>_l0|l1_<quadro>_temple.png
##   tools/art/fase9c1_aparelhos.json     registro para o manifest (passo separado; formato igual ao fase8b2_sprites.json)
##   docs/arte/mockups/fase9c1_aparelhos.png  prancha (folhas 2x, comparação com o complexo, aparelhos no templo)

const APP_SHEETS := {
	"bag": ["idle", "hit", "side"],
	"rope": ["idle", "swing", "swing_back"],
	"treadmill": ["idle", "run", "side"],
	"speed_bag": ["idle", "hit", "wall", "wall_swing"],
	"grappling_dummy": ["idle", "hit", "rest"],
	"kick_bag": ["idle", "hit", "rest"],
}
const NAMES := {
	"bag": "SACO DE LONA CURTIDA (bag_temple)", "treadmill": "ESCADARIA (treadmill_temple)", "rope": "CORDA DE SINO (rope_temple)",
	"speed_bag": "PERA DE COURO NA PEDRA (tech_boxing_temple)", "grappling_dummy": "BONECO DE CORDA TRANÇADA (tech_bjj_temple)",
	"kick_bag": "TRONCO ENROLADO (tech_mt_temple)",
}

# rampas de material (escuro -> claro), todas da paleta do jogo
const MATS := {
	"lona": ["g1", "g2", "g3", "cream"],
	"couro": ["br0", "br1", "br2", "br3"],
	"couro_escuro": ["d1", "br0", "br1", "br2"],
	"madeira": ["br1", "br2", "br3", "y0"],
	"madeira_velha": ["d1", "br0", "br1", "br2"],
	"corda": ["g2", "g3", "cream", "white"],
	"corda_tinta": ["r0", "r1", "r2", "r3"],
	"pedra": ["d2", "g0", "g1", "g2"],
	"ferro": ["d1", "st0", "st1", "st2"],
	"bronze": ["br1", "br2", "y0", "y1"],
	"palha": ["br2", "br3", "y0", "y1"],
	"azul": ["b0", "b1", "b2", "b3"],
	"sisal": ["br1", "br2", "br3", "y0"],
}

## cor da fonte -> [material, tom 0..3]. Cores fora da tabela ficam como estão (ink sempre fica).
const MAP := {
	# l0: saco de lona crua com cintas de corda; l1: couro curtido escuro com cintas de corda e medalhão de bronze
	"bag_l0": {"d1": ["lona", 0], "br0": ["lona", 0], "br1": ["lona", 1], "br2": ["lona", 2], "br3": ["lona", 3],
		"g3": ["corda", 1], "cream": ["corda", 2], "g0": ["ferro", 1], "st2": ["ferro", 2], "st3": ["ferro", 3]},
	"bag_l1": {"d1": ["couro", 0], "d2": ["couro", 1], "g0": ["couro", 2], "g2": ["couro", 3], "r1": ["corda", 1], "r2": ["corda", 2],
		"r3": ["corda", 3], "cream": ["corda", 3], "y1": ["bronze", 3], "st2": ["ferro", 2], "st3": ["ferro", 3]},
	# corda natural com cabo de madeira velha (l0); corda tingida vermelha e crua, cabo de madeira nova e sininho (l1)
	"rope_l0": {"r1": ["corda", 1], "r2": ["corda", 2], "d1": ["madeira_velha", 1], "d2": ["madeira_velha", 2], "st2": ["bronze", 3]},
	"rope_l1": {"st1": ["corda_tinta", 2], "st3": ["corda_tinta", 3], "br1": ["madeira", 1], "br3": ["madeira", 3], "st2": ["bronze", 3]},
	# escadaria: estrutura de madeira da reforma, esteira de ripas (degraus) de madeira velha, pés de pedra, corrimão de corda
	"treadmill": {"g0": ["pedra", 1], "g1": ["madeira", 0], "g2": ["madeira", 1], "g3": ["madeira", 2], "white": ["madeira", 3],
		"cream": ["madeira", 3], "st0": ["madeira_velha", 0], "st1": ["madeira_velha", 1], "st2": ["madeira_velha", 2],
		"st3": ["madeira_velha", 3], "d1": ["pedra", 0], "d2": ["pedra", 1], "gr0": ["corda", 0], "gr1": ["corda", 1],
		"gr2": ["corda", 2], "gr3": ["corda", 3], "r0": ["bronze", 1], "r1": ["bronze", 2], "r2": ["bronze", 3]},
	# pera: laje de pedra em cima, poste de madeira velha amarrado, pera de couro (l0) / couro escuro com bronze (l1)
	"speed_bag_l0": {"br1": ["pedra", 1], "br2": ["pedra", 2], "br3": ["pedra", 3], "st0": ["madeira_velha", 0],
		"st1": ["madeira_velha", 1], "st2": ["madeira_velha", 2], "st3": ["madeira_velha", 3], "r0": ["couro", 0], "r1": ["couro", 1],
		"r2": ["couro", 2], "r3": ["couro", 3], "y0": ["bronze", 2], "g3": ["corda", 2]},
	"speed_bag_l1": {"br0": ["pedra", 0], "br1": ["pedra", 1], "br2": ["pedra", 2], "br3": ["pedra", 3], "st0": ["madeira_velha", 0],
		"st1": ["madeira_velha", 1], "st2": ["madeira_velha", 2], "st3": ["madeira_velha", 3], "d1": ["couro_escuro", 0],
		"r1": ["couro_escuro", 1], "r2": ["couro_escuro", 2], "r3": ["couro_escuro", 3], "g0": ["ferro", 2], "y0": ["bronze", 2],
		"y1": ["bronze", 3]},
	# pera de parede: tábua de madeira da reforma saindo do pilar (com mão-francesa desenhada por cima)
	"speed_bag_wall_l0": {"br1": ["madeira", 0], "br2": ["madeira", 1], "br3": ["madeira", 2], "r0": ["couro", 0], "r1": ["couro", 1],
		"r2": ["couro", 2], "r3": ["couro", 3], "g3": ["corda", 2], "st0": ["ferro", 1], "st3": ["ferro", 3]},
	"speed_bag_wall_l1": {"br0": ["madeira", 0], "br1": ["madeira", 1], "br2": ["madeira", 2], "r1": ["couro_escuro", 1],
		"r2": ["couro_escuro", 2], "r3": ["couro_escuro", 3], "y0": ["bronze", 2], "y1": ["bronze", 3], "st0": ["ferro", 1], "st3": ["ferro", 3]},
	# boneco: corpo de corda trançada (l0 crua; l1 crua com tranças vermelhas), sentado numa esteira de palha
	"grappling_dummy_l0": {"g1": ["corda", 0], "g2": ["corda", 1], "g3": ["corda", 2], "cream": ["corda", 3], "b0": ["palha", 0],
		"b1": ["palha", 1], "b2": ["palha", 2], "st2": ["ferro", 2], "st3": ["ferro", 3], "st1": ["ferro", 1]},
	"grappling_dummy_l1": {"d1": ["sisal", 0], "b0": ["sisal", 0], "b1": ["sisal", 1], "b2": ["sisal", 2], "b3": ["sisal", 2],
		"white": ["sisal", 3], "cream": ["sisal", 3]},
	# tronco: enrolado em lona crua com cintas de corda (l0); tronco de casca escura com uma tira de lona em espiral, cintas de corda
	# e argola de bronze (l1)
	"kick_bag_l0": {"br0": ["lona", 0], "br1": ["lona", 0], "br2": ["lona", 1], "br3": ["lona", 2], "y1": ["lona", 3], "y0": ["corda", 1],
		"g2": ["corda", 1], "g3": ["corda", 2], "cream": ["corda", 3], "st0": ["ferro", 0], "st1": ["ferro", 1], "st2": ["ferro", 2],
		"st3": ["ferro", 3]},
	"kick_bag_l1": {"d1": ["madeira_velha", 0], "d2": ["madeira_velha", 1], "g0": ["madeira_velha", 2], "g2": ["madeira_velha", 3],
		"g1": ["madeira_velha", 2], "br1": ["corda", 0], "br2": ["corda", 1], "br3": ["corda", 2], "y0": ["bronze", 2],
		"st1": ["ferro", 1], "st2": ["ferro", 2], "st3": ["ferro", 3]},
}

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
	for k in L.PAL_HEX:
		if not _names.has(L.PAL_HEX[k]) or k.length() < 3:
			_names[L.PAL_HEX[k]] = k
	var f := FileAccess.open(R + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	make_apparatus()
	if not NO_ASSETS:
		var fo := FileAccess.open(R + "tools/art/fase9c1_aparelhos.json", FileAccess.WRITE)
		fo.store_string(JSON.stringify(META, "\t", true))
		fo.close()
	make_board()
	print("9c1 aparelhos: ", META.size(), " folhas", " (não gravadas)" if NO_ASSETS else "")
	quit()

# ================================================================== util
func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func res_abs(r: String) -> String:
	return R + r.replace("res://", "")

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

func cname(c: Color) -> String:
	return _names.get(c.to_html(false), "")

func P(img: Image, x: int, y: int, c) -> void:
	L.P(img, x, y, c)

func body(img: Image, x: int, y: int) -> bool:
	## pixel opaco e que não é contorno
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return false
	var c := img.get_pixel(x, y)
	return c.a > 0.0 and cname(c) != "ink"

func paint(img: Image, x: int, y: int, c) -> void:
	## pinta só por cima do corpo do aparelho (nunca muda a silhueta)
	if body(img, x, y):
		P(img, x, y, c)

func mat_col(m: String, tone: int) -> String:
	var r: Array = MATS[m]
	return r[clampi(tone, 0, r.size() - 1)]

func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

# ================================================================== repintura por material
func texture_tone(m: String, tone: int, x: int, y: int) -> String:
	match m:
		"lona":
			# trama: pintinhas um tom abaixo em xadrez solto
			if tone >= 1 and (x + y) % 2 == 0 and hsh(x / 2, y / 2, 11) > 0.72:
				tone -= 1
		"corda", "sisal":
			# torção: diagonal escura a cada 3 pixels
			if posmod(x + y, 3) == 0:
				tone -= 1
		"corda_tinta":
			# corda vermelha e crua torcidas juntas
			if posmod(x + y, 4) >= 2:
				return mat_col("corda", tone - (1 if posmod(x + y, 4) == 3 else 0))
			if posmod(x + y, 4) == 1:
				tone -= 1
		"madeira", "madeira_velha":
			if hsh(x, y / 3, 12) > 0.86:
				tone -= 1
		"pedra":
			var h := hsh(x, y, 13)
			if h > 0.9:
				tone -= 1
			elif h < 0.06:
				tone += 1
		"palha":
			# trança de esteira
			if ((x / 2) + (y / 2)) % 2 == 0:
				tone -= 1 if y % 2 == 0 else 0
			else:
				tone -= 1 if x % 2 == 0 else 0
		"couro", "couro_escuro":
			if hsh(x, y, 14) > 0.96:
				tone += 1
	return mat_col(m, tone)

func repaint(src: Image, m: Dictionary) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var n := cname(c)
			if not m.has(n):
				continue
			var spec: Array = m[n]
			var to: Color = L.col(texture_tone(spec[0], int(spec[1]), x, y))
			to.a = c.a
			im.set_pixel(x, y, to)
	return im

## linhas do corpo (primeira e última linha com corpo) para pôr cintas
func body_rows(img: Image) -> Vector2i:
	var y0 := -1
	var y1 := -1
	for y in img.get_height():
		for x in img.get_width():
			if body(img, x, y):
				if y0 < 0:
					y0 = y
				y1 = y
				break
	return Vector2i(y0, y1)

func rope_band(img: Image, y: int, h := 3) -> void:
	for x in img.get_width():
		for k in h:
			if body(img, x, y + k):
				var c := "cream" if posmod(x + k, 3) != 0 else "g3"
				if k == h - 1 and posmod(x, 2) == 0:
					c = "g2"
				P(img, x, y + k, c)

# ================================================================== detalhes por aparelho
func detail(base: String, lv: int, q: String, fr: int, img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	match base:
		"bag":
			var rows := body_rows(img)
			var top := rows.x + 12
			if lv == 0:
				# 2 cintas de corda e um remendo de couro costurado
				rope_band(img, top + 8)
				rope_band(img, rows.y - 14)
				for yy in range(top + 24, top + 31):
					for xx in range(9, 16):
						var c := "br2" if (xx + yy) % 5 else "br1"
						if xx == 9 or xx == 15 or yy == top + 24 or yy == top + 30:
							c = "br0" if (xx + yy) % 2 == 0 else "cream"
						paint(img, xx, yy, c)
			else:
				# 3 voltas de corda (como o saco da amostra) e costura no meio
				for yy in [top + 4, top + 22, top + 40]:
					if yy < rows.y - 3:
						rope_band(img, yy)
				for yy in range(rows.x + 6, rows.y - 2):
					if yy % 3 != 0:
						paint(img, w / 2 - 1, yy, "br0")
		"kick_bag":
			if q != "rest":
				var rows := body_rows(img)
				# toco do tronco aparecendo embaixo da lona: anéis de madeira
				var yb := rows.y
				for yy in range(yb - 4, yb + 1):
					for xx in w:
						if body(img, xx, yy):
							var dx := absf(xx - w / 2.0)
							var ring := int(dx) % 3 == 0
							P(img, xx, yy, "br3" if ring else "br1")
				for xx in w:
					if body(img, xx, yb - 5):
						P(img, xx, yb - 5, "br0")
				if lv == 0:
					rope_band(img, rows.x + 22)
					rope_band(img, rows.x + 46)
				else:
					spiral(img, false)
			else:
				if lv == 1:
					spiral(img, true)
				# deitado: a ponta do tronco aparece à direita
				var xr := -1
				for xx in range(w - 1, -1, -1):
					for yy in h:
						if body(img, xx, yy):
							xr = xx
							break
					if xr >= 0:
						break
				for xx in range(xr - 4, xr + 1):
					for yy in h:
						if body(img, xx, yy):
							P(img, xx, yy, "br3" if int(absf(yy - h / 2.0)) % 3 == 0 else "br1")
		"speed_bag":
			if q == "wall" or q == "wall_swing":
				# mão-francesa de madeira do pilar (direita) até embaixo da tábua
				for i in 14:
					var xx := w - 2 - i / 2
					var yy := 8 + i
					if img.get_pixel(xx, yy).a == 0.0:
						P(img, xx, yy, "br2")
						P(img, xx + 1, yy, "ink")
						P(img, xx - 1, yy, "br1")
				# amarração de corda na tábua
				for yy in range(0, 6):
					if body(img, 6, yy):
						P(img, 6, yy, "cream" if yy % 2 else "g3")
						P(img, 7, yy, "g3" if yy % 2 else "cream")
			else:
				# amarração de corda no poste (meio) e calço de pedra no pé
				for yy in [h - 40, h - 39, h - 38, h - 26, h - 25]:
					for xx in w:
						if body(img, xx, yy) and absf(xx - w / 2.0) < 4.0:
							P(img, xx, yy, "cream" if (xx + yy) % 3 else "g3")
		"grappling_dummy":
			# faixa vermelha trançada na cintura (l1) e nó de corda na cabeça
			var rows := body_rows(img)
			if lv == 1:
				# tranças: fios crus cruzando o sisal; base vira esteira de palha
				for yy in range(rows.x, rows.y + 1):
					for xx in w:
						if not body(img, xx, yy):
							continue
						if yy >= h - (6 if q != "rest" else 5):
							var c := cname(img.get_pixel(xx, yy))
							var tone := ["br1", "br2", "br3", "y0"].find(c)
							if tone >= 0:
								P(img, xx, yy, texture_tone("palha", tone, xx, yy))
						elif posmod(xx - yy, 6) == 0 and hsh(xx, yy, 15) > 0.25:
							P(img, xx, yy, "cream")
		"rope":
			# sininho de bronze no cabo (só no gancho, l1)
			if q == "idle" and lv == 1:
				for p in [[3, 32, "y1"], [4, 32, "y0"], [3, 33, "y0"], [4, 33, "br2"], [13, 32, "y1"], [14, 32, "y0"], [13, 33, "y0"], [14, 33, "br2"]]:
					if p[1] < h:
						P(img, p[0], p[1], p[2])
		"treadmill":
			# o painel vira uma lousinha com riscos de giz contando os degraus (de 5 em 5)
			var box := Rect2i(-1, -1, 0, 0)
			for yy in mini(h, 14):
				for xx in mini(w, 24):
					if body(img, xx, yy):
						box = box.merge(Rect2i(xx, yy, 1, 1)) if box.position.x >= 0 else Rect2i(xx, yy, 1, 1)
			if box.position.x >= 0:
				for yy in range(box.position.y + 1, box.end.y - 1):
					for xx in range(box.position.x + 1, box.end.x - 1):
						if body(img, xx, yy):
							var k := xx - box.position.x - 2
							var tally := k >= 0 and yy > box.position.y + 1 and yy < box.end.y - 2 and posmod(k, 2) == 0 and k < 10
							var slash := posmod(k, 10) >= 0 and k < 10 and (yy - box.position.y - 2) == (k / 2) % 3 and k % 10 > 7
							P(img, xx, yy, "cream" if tally or slash else "d1")

## tira de lona enrolada em espiral por cima da casca (tronco l1)
func spiral(img: Image, lying: bool) -> void:
	var ramp := ["d1", "br0", "br1", "br2"]
	for y in img.get_height():
		for x in img.get_width():
			if not body(img, x, y):
				continue
			var c := cname(img.get_pixel(x, y))
			var tone := ramp.find(c)
			if tone < 0:
				continue
			var a := (x - y * 0.6) if lying else (y - x * 0.6)
			var ph := posmod(int(floor(a)), 13)
			if ph < 4:
				P(img, x, y, texture_tone("lona", tone, x, y))
			elif ph == 4:
				P(img, x, y, "g0")
			elif hsh(x / 2, y, 16) > 0.8:
				P(img, x, y, "d1")   # fissuras da casca

func make_apparatus() -> void:
	for base in APP_SHEETS:
		for lv in [0, 1]:
			for q in APP_SHEETS[base]:
				var plain := "%s_l%d_%s" % [base, lv, q]
				var src_id := plain + "_gym" if not spr(plain + "_gym").is_empty() else plain
				if spr(src_id).is_empty():
					continue
				var e := spr(src_id)
				var sheet := load_png(res_abs(str(e.file)))
				var fw := int(e.frame_size[0])
				var fh := int(e.frame_size[1])
				var mkey := "%s_l%d" % [base, lv]
				if base == "treadmill":
					mkey = "treadmill"
				if base == "speed_bag" and q.begins_with("wall"):
					mkey = "speed_bag_wall_l%d" % lv
				var frames := []
				for i in maxi(sheet.get_width() / fw, 1):
					var fr := repaint(sheet.get_region(Rect2i(i * fw, 0, fw, fh)), MAP[mkey])
					detail(base, lv, q, i, fr)
					frames.append(fr)
				var cid := plain + "_temple"
				var pv: Array = e.get("pivot", [0, 0])
				F[cid] = frames
				META[cid] = {"rel": "equipment/" + cid + ".png", "frame_size": [fw, fh], "frames": frames.size(),
					"fps": float(e.get("fps", 0.0)), "pivot": [int(pv[0]), int(pv[1])], "from": src_id}
				if e.has("anim"):
					META[cid]["anim"] = e.anim
				if not NO_ASSETS:
					strip(frames).save_png(R + "assets/sprites/equipment/" + cid + ".png")

# ================================================================== prancha
func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func frame_src(id: String, q: int) -> Image:
	var e := spr(id)
	var sheet := load_png(res_abs(str(e.file)))
	var fw := int(e.frame_size[0])
	var n := maxi(sheet.get_width() / fw, 1)
	return sheet.get_region(Rect2i(posmod(q, n) * fw, 0, fw, int(e.frame_size[1])))

func make_board() -> void:
	var BW := 1312
	var BH := 3000
	var b: Image = L.blank(BW, BH)
	L.R(b, 0, 0, BW, BH, "ink")
	L.text(b, "FASE 9C1 - OS 6 APARELHOS DO TEMPLO (_TEMPLE)", 16, 10, "y1", 2, "d1")
	label(b, "MESMA FORMA, QUADROS, PIVÔ E ENCAIXE DO COMPLEXO; MATERIAL DO TEMPLO: PEDRA, MADEIRA DA REFORMA, CORDA, LONA, COURO E PALHA.", 16, 32, "cream")
	var y := 52
	for base in APP_SHEETS:
		label(b, NAMES[base], 16, y, "y1")
		y += 14
		var rowh := 0
		var x := 16
		for lv in [0, 1]:
			for q in APP_SHEETS[base]:
				var cid := "%s_l%d_%s_temple" % [base, lv, q]
				if not F.has(cid):
					continue
				var fr: Array = F[cid]
				var k := mini(fr.size(), 4 if fr[0].get_width() < 60 else 2)
				var sw: int = fr[0].get_width() * 2
				var need := k * (sw + 2) + 10
				if x + need > BW - 10:
					x = 16
					y += rowh + 16
					rowh = 0
				L.R(b, x - 2, y + 10, need - 6, fr[0].get_height() * 2 + 4, "d1")
				for i in k:
					blend(b, scaled(fr[i], 2), x + i * (sw + 2), y + 12)
				label(b, "L%d %s" % [lv, q.to_upper()], x, y, "g3")
				x += need + 6
				rowh = maxi(rowh, fr[0].get_height() * 2 + 18)
		y += rowh + 14
	# comparação: complexo x templo (quadro 0 de cada idle/l1, 3x)
	label(b, "COMPLEXO (ACIMA) X TEMPLO (ABAIXO), NÍVEL 1, 3X", 16, y, "y1")
	y += 14
	var x2 := 16
	var maxh := 0
	for id in ["bag_l1_idle", "treadmill_l1_side", "rope_l1_idle", "speed_bag_l1_idle", "grappling_dummy_l1_idle", "kick_bag_l1_idle"]:
		var el := frame_src(id + "_elite", 0)
		var te: Image = F[id + "_temple"][0]
		var k := 3 if el.get_width() < 50 else 2
		blend(b, scaled(el, k), x2, y)
		blend(b, scaled(te, k), x2, y + el.get_height() * k + 6)
		maxh = maxi(maxh, el.get_height() * k * 2 + 6)
		x2 += el.get_width() * k + 14
	y += maxh + 16
	# no templo: pôr do sol, foco no saco, com os aparelhos nos pontos do complexo
	T = load(R + "tools/art/templo_lib.gd").new()
	T.setup(R)
	for hi in 2:
		var h: String = ["sunset", "morning"][hi]
		T.set_hour(h)
		T.build_layers()
		var sc: Image = T.compose(0, false, false)
		# corrente/corda do saco: corda de sisal da viga até o topo do saco
		for yy in range(34, 184):
			T.P(sc, 335, yy, "cream" if yy % 3 else "br3")
			T.P(sc, 336, yy, "br3" if yy % 3 else "cream")
			T.P(sc, 334, yy, "ink")
			T.P(sc, 337, yy, "ink")
		var items := [
			["rope_l1_idle_temple", Vector2i(176, 112), 0, 112],
			["speed_bag_l1_wall_temple", Vector2i(436, 46), 0, 46],
			["treadmill_l1_side_temple", Vector2i(466, 324), 0, 324],
			["bag_l1_idle_temple", Vector2i(336, 183), 0, 253],
			[("grappling_dummy_l1_rest_temple" if hi == 0 else "kick_bag_l1_rest_temple"), Vector2i(192, 318), 0, 318],
		]
		items.sort_custom(func(a, c): return a[3] < c[3])
		for it in items:
			var fr: Image = F[it[0]][it[2]]
			var pv: Array = META[it[0]].pivot
			blend(sc, fr, it[1].x - int(pv[0]), it[1].y - int(pv[1]))
		# lutador no saco
		var fl: Image = T.layered("fighter_idle_disc_layered", 0, T.CUR_LOOK)
		blend(sc, T.frame_of("floor_shadow"), 303 - 16, 272 - 5)
		blend(sc, fl, 303 - 22, 272 - 67)
		blend(b, sc, 16 + hi * 656, y + 14)
		label(b, ("PÔR DO SOL, ARTE JJ (BONECO DESCANSANDO)" if hi == 0 else "MANHÃ, ARTE MT (TRONCO DESCANSANDO)"), 16 + hi * 656, y, "y1")
	y += 14 + 360 + 6
	label(b, "PONTOS IGUAIS AOS DO COMPLEXO, MENOS A CORDA: NO TEMPLO NÃO HÁ PAREDE EM 296,166; SUGESTÃO: PREGO NO PILAR ESQUERDO EM 176,112.", 16, y, "cream")
	label(b, "A PERA DE PAREDE (436,46) FICA NUMA TÁBUA COM MÃO-FRANCESA SAINDO DO PILAR DIREITO. OS APARELHOS NÃO MUDAM COM A HORA (COMO A GENTE).", 16, y + 12, "cream")
	b = b.get_region(Rect2i(0, 0, BW, mini(BH, y + 34)))
	b.save_png(R + "docs/arte/mockups/fase9c1_aparelhos.png")
