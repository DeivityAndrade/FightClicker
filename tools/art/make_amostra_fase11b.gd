extends SceneTree
## Fase 11b (Diretor de Arte): AMOSTRA da arte do fim, para o dono aprovar ANTES da arte final. PLACEHOLDER gerado por código,
## 100% original. Não grava nada em assets/: só a prancha docs/arte/mockups/fase11b_amostra.png.
## As poses do aperto de mão e do John na sala são PROVISÓRIAS (o Artista de Personagens faz as folhas de verdade).
## Aprovado não mexe: John v2 (cabeça, corpo, luva remendada = make_amostra_fase11_john_v2.gd), arena do dojo (peças gravadas
## em assets/sprites/dojo/arena/), dojo da 10f (mockup aprovado), menu (capturas do menu atual).
## Paleta do jogo (45 cores + pérola pe0..pe3 do dojo); sem modulate, sem alfa parcial. Nada verde, nada de sombra preta, de brasa
## ou brilho dourado, de tiro/bala/sangue. A única luz quente é o amarelo da lâmpada (y0/y1/y2), em pontilhado.
##
## Rodar de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase11b.gd -- <repo> [<captura_menu_2x.png>]
## A captura do menu (2x, 1280x720; ex.: user://ui_audit_saida/r4_menu_marco.png) só empresta a faixa, o logo e os botões.

var ROOT := "E:/Fightclicker/"
var MENU_CAP := ""
var L
var P
var M: Dictionary

const FW := 112
const FH := 104
const PIV := Vector2(56, 98)
const GW := 48
const GH := 72
const GPIV := Vector2(22, 67)
const PL := Vector2i(296, 318)
const OP := Vector2i(346, 318)

var PE := [Color.html("#c4cbcc"), Color.html("#dadfdc"), Color.html("#eaece6"), Color.html("#f9f8f1")]

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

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

# =========================================================================================== discípulo (look do save)
## Troca as cores-chave pelas do look (a mesma conta do ui/disc_visual.gd: manifest.by_data_id.disciple_palette).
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

## Folha em camadas do manifest (ex.: mural_portrait_disc) montada com o look (ordem e máscara da frente do DiscVisual).
func layered(sprite: String, look: Dictionary, sym := true) -> Image:
	var cam: Dictionary = M.sprites[sprite].layers
	var m := disc_map(look)
	var base := recolor(ld(str(cam.body)), m)
	var top := str(look.get("top", "none"))
	if top != "none" and cam.top.has(top):
		bl(base, recolor(ld(str(cam.top[top])), m), 0, 0)
	if sym and cam.has("school_symbol"):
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

## Personagem do discípulo para o personagem_lib, em cores-chave (depois recolor com o look).
const DISC_SMILE_SIDE := {11: "...SSsssssxs..", 12: "....SSssxxs..."}
const DISC_SMILE_34 := {10: "..Sssssmmxs..", 9: ".HSsssssssxs."}
func disc_build(look: Dictionary) -> Dictionary:
	var o: Dictionary = P.identidade("disc")
	var cut := str(look.get("hair_style", "short"))
	var co: Dictionary = P.cut_opts(cut)
	o.merge(co, true)
	var pad: Vector2i = co.head_pad
	o["faces_side"] = P._cut_faces(P.HEAD_SIDE, {"normal": {}, "smile": DISC_SMILE_SIDE, "joy": P.FACES_SIDE.joy}, co.head_side, pad.x, pad.y)
	o["faces_34"] = P._cut_faces(P.HEAD_34, {"normal": {}, "smile": DISC_SMILE_34, "joy": P.FACES_34.joy}, co.head_34, pad.x, pad.y)
	if str(look.get("headband", "none")) != "none":
		o["disc_band"] = true
	var top := str(look.get("top", "none"))
	o["top"] = {"none": "none", "tank": "tank", "tee": "tshirt"}.get(top, "none")
	if str(look.get("socks", "none")) != "none":
		o["sock_on"] = true
	o["school_symbol"] = "chest" if top != "none" else "leg"
	o["glove"] = str(look.get("_glove", "old"))
	o["glove_ramp"] = look.get("_glove_ramp", ["r0", "r1", "r2"])
	return P.build(o)

# =========================================================================================== John v2 (cópia da v2 aprovada)
const PATCH := {
	"up": [[5, 2, "t"], [6, 2, "T"], [5, 3, "t"], [6, 3, "T"], [7, 3, "t"]],
	"diag": [[6, 2, "t"], [7, 2, "T"], [6, 3, "t"], [7, 3, "T"], [8, 3, "t"]],
	"side": [[8, 3, "t"], [9, 3, "T"], [8, 4, "t"], [9, 4, "T"], [8, 5, "t"]],
	"diagdown": [[6, 4, "t"], [7, 4, "T"], [6, 5, "t"], [7, 5, "T"], [6, 6, "t"]],
	"down": [[5, 7, "t"], [6, 7, "T"], [5, 8, "t"], [6, 8, "T"], [7, 8, "t"]],
}
const V2_HEAD_SIDE := [
	"........hHH...",
	"....HHhHhHHH..",
	"..HHhGhhHhHH..",
	".HGhhGhhGhHHG.",
	".GGHGHHGGHHHHH",
	"GJGGHHHsSSSl..",
	"GGJGGHSbbbbl..",
	"GJGEEsSSsesl..",
	"GGJEsEsssSsl..",
	".GGEEsSssssll.",
	"GGGGsssSsssss.",
	"..GSZZsZSZZs..",
	"...SZZYZsmZs..",
	"....SZYZZZs...",
	".....SZZZs....",
]
const V2_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GGJGGHSsSbbl..", 7: "GJGEEsSbbxsl..", 12: "...SZZYZxWWx..", 13: "....SZYZZxx..."},
	"smile": {7: "GJGEEsSSsxsl..", 12: "...SZZYZsZxs..", 13: "....SZYZxxs..."},
	# provisório (Artista de Personagens): olhar para baixo, para a mão estendida (V2) e o aceno (V5)
	"look_down": {7: "GJGEEsSSsssl..", 8: "GGJEsEsssesl.."},
}
## 3/4 da sala (provisório até a folha john_old_room_*): a cabeça 3/4 do John com o grisalho e a barba da v2 (mesma legenda).
const V2_HEAD_34 := [
	"......hHH....",
	"..HHhHhHHHHH.",
	".HGhhGhHHhHHH",
	"GGHhhGhhGHHHH",
	"GJGGHHGHHHHHH",
	"GGJGsSllllSll",
	"GJGSsbbsslbbl",
	"GGESsesssles.",
	"GEsSSssssSll.",
	".GESssssssss.",
	".GSZsZsZsZSs.",
	"..SZZsmmmZs..",
	"...SZZYZZs...",
	".....SZZs....",
]
const V2_FACES_34 := {
	"normal": {},
	"smile": {11: "..SZZsmmmxs..", 10: ".GSZsZsZsZxs."},
}

func v2_build() -> Dictionary:
	var o: Dictionary = P.identidade("primeiro")
	o.merge({"glove": "old", "glove_ramp": ["r0", "r1", "r2"],
		"hair": ["g0", "g1"], "brow": "d1",
		"head_side": V2_HEAD_SIDE, "faces_side": V2_FACES_SIDE,
		"head_34": V2_HEAD_34, "faces_34": V2_FACES_34,
		"head_legend_extra": {"P": "white", "W": "white", "G": "g2", "J": "g3", "Z": "g1", "Y": "g2"},
		"shoulder": 1.10, "hip_w": 1.14, "belly": 1.6,
		"arm_r": [3.4, 2.5, 2.6, 1.8], "leg_r": [4.6, 3.3, 2.9, 1.7]}, true)
	var b: Dictionary = P.build(o)
	for k in P.GLOVES_MAPS:
		var rows: Array = P.glove_rows(k, "old")
		var nr := []
		for r in rows:
			nr.append((r as String).replace("t", "M").replace("T", "M"))
		for q in PATCH[k]:
			var s: String = nr[q[1]]
			if s[q[0]] in ["M", "L", "D"]:
				nr[q[1]] = s.substr(0, q[0]) + q[2] + s.substr(q[0] + 1)
		b._glove_cache["%s|old" % k] = nr
	return b

func aged(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	q["hip"] = q.hip + V(0, 1)
	q["top"] = q.top + V(0, 1)
	if q.has("head"):
		q["head"] = q.head + V(0, 1)
	for k in ["sf", "sb"]:
		if q.has(k):
			q[k] = q[k] + V(0, 1)
	q["toef"] = q.get("toef", V(15, -1)) + V(2, 0)
	q["toeb"] = q.get("toeb", V(-3, -1)) + V(-2, 0)
	return q

func fpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1)}
	for k in o:
		p[k] = o[k]
	return p

func gpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -31), "top": V(1, -50), "head": V(1, -57), "sl": V(-7, -47), "sr": V(8, -47),
		"hl": V(-8, -50), "hr": V(10, -51), "toel": V(-1, 0), "toer": V(10, 0), "kl": V(1, 0), "kr": V(1, 0)}
	for k in o:
		p[k] = o[k]
	return p

# =========================================================================================== poses PROVISÓRIAS da cena
## V3 (meio do levantar): o discípulo puxa com o peso para trás; o John, ainda dobrado, vem pela mão.
func disc_pull() -> Dictionary:
	return fpose({"hip": V(-3, -36), "top": V(-5, -59), "head": V(-2, -69), "toef": V(14, -1), "toeb": V(-9, -1),
		"hf": V(19, -46), "gkf": "side", "hb": V(-3, -41), "gkb": "down", "face": "normal"})
func john_rise() -> Dictionary:
	return {"hip": V(-4, -25), "top": V(5, -46), "head": V(10, -55), "toef": V(13, -1), "toeb": V(-9, -1),
		"hf": V(29, -45), "gkf": "side", "hb": V(8, -29), "gkb": "down", "face": "normal", "kf": V(1.0, -0.2)}
## V4/V5: de pé nas marcas, mãos dadas na altura do peito.
func disc_clasp(face := "normal") -> Dictionary:
	return fpose({"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "toef": V(13, -1), "toeb": V(-5, -1),
		"hf": V(22, -50), "gkf": "side", "hb": V(-1, -40), "gkb": "down", "face": face})
func john_clasp(face := "smile") -> Dictionary:
	return aged(fpose({"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "toef": V(13, -1), "toeb": V(-5, -1),
		"hf": V(26, -51), "gkf": "side", "hb": V(-1, -40), "gkb": "down", "face": face}))

func put_fighter(dst: Image, f0: Image, foot: Vector2i, flip: bool) -> void:
	var f: Image = L.flipped(f0) if flip else f0
	var px := (FW - 1 - int(PIV.x)) if flip else int(PIV.x)
	dst.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(foot.x - px, foot.y - int(PIV.y)))

func put_room(dst: Image, f0: Image, foot: Vector2i, flip: bool) -> void:
	var f: Image = L.flipped(f0) if flip else f0
	var px := (GW - 1 - int(GPIV.x)) if flip else int(GPIV.x)
	dst.blend_rect(f, Rect2i(0, 0, GW, GH), Vector2i(foot.x - px, foot.y - int(GPIV.y)))

func shade_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var d = pow((x - cx) / rx, 2.0) + pow((y - cy) / ry, 2.0)
			if d < 0.5 or (d < 1.0 and (d - 0.5) / 0.5 < bay(x, y)):
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					var c := img.get_pixel(x, y)
					img.set_pixel(x, y, L.shade(c, -1))

# =========================================================================================== a FOTO NOVA (final_photo)
const PH_W := 38
const PH_H := 26
## Foto 38x26 (1x, a da parede). Busto 3/4 dos dois (o discípulo com o look do save, à esquerda; o John v2 à direita,
## sorriso leve), mãos dadas no meio, embaixo da lâmpada. Fundo: papel com a parede de madeira a lápis e a poça amarela.
## Moldura: madeira clara (br2/br3) + passe-partout de papel. Montada por código (camadas do discípulo + John fixo).
func final_photo(look: Dictionary) -> Image:
	var db := disc_build(look)
	var jb := v2_build()
	var m := disc_map(look)
	var d: Image = recolor(P.garage_frame(db, gpose({"hip": V(0, -31), "top": V(1, -50), "head": V(2, -57), "face": "joy",
		"sl": V(-7, -47), "sr": V(8, -47), "hl": V(-8, -37), "gkl": "down", "hr": V(10, -46), "gkr": "side", "pr": V(0.2, 1)}), "foto disc"), m)
	var j: Image = P.garage_frame(jb, gpose({"hip": V(0, -30), "top": V(1, -49), "head": V(2, -56), "face": "smile",
		"sl": V(-8, -46), "sr": V(8, -46), "hl": V(-9, -36), "gkl": "down", "hr": V(10, -46), "gkr": "side", "pr": V(0.2, 1)}), "foto john")
	# miolo 34x22: fundo de papel + parede a lápis + poça da lâmpada
	var iw := PH_W - 4
	var ih := PH_H - 4
	var mi: Image = L.blank(iw, ih)
	for y in ih:
		for x in iw:
			var c: Color = PE[2]
			if x % 5 == 1 and hash1(x, y / 3, 7) < 0.75:
				c = PE[0]
			elif x % 5 == 3 and hash1(x, y / 2, 9) < 0.25:
				c = PE[1]
			mi.set_pixel(x, y, c)
	var lx := iw / 2
	for y in ih:
		for x in iw:
			var dd := Vector2((x - lx) / 1.25, (y - 2) / 1.0).length()
			var b := bay(x, y)
			if dd < 6.0 and b < 0.85:
				mi.set_pixel(x, y, L.col("y2"))
			elif dd < 11.0 and b < 0.55 - (dd - 6.0) * 0.08:
				mi.set_pixel(x, y, L.col("y2"))
			elif dd < 16.0 and b < 0.18:
				mi.set_pixel(x, y, L.col("y1"))
	# lâmpada no alto: fio, bocal e o bulbo aceso
	pp(mi, lx, 0, "g1"); pp(mi, lx, 1, "g0"); pp(mi, lx - 1, 2, "y1"); pp(mi, lx, 2, "y2"); pp(mi, lx + 1, 2, "y1"); pp(mi, lx, 3, "y1")
	# os dois: pivôs a 17 px, pés fora do quadro (busto)
	var stage: Image = L.blank(96, 72)
	put_room(stage, d, Vector2i(38, 67), false)
	put_room(stage, j, Vector2i(57, 67), true)
	var cx := 30
	var cy := 2
	bl(mi, stage.get_region(Rect2i(cx, cy, iw, ih)), 0, 0)
	# moldura: madeira clara com luz em cima, passe-partout de papel
	var im: Image = L.blank(PH_W, PH_H)
	L.R(im, 0, 0, PH_W, PH_H, "br2")
	L.R(im, 0, 0, PH_W, 1, "br3")
	L.R(im, 0, 0, 1, PH_H, "br3")
	L.R(im, 0, PH_H - 1, PH_W, 1, "br1")
	L.R(im, PH_W - 1, 0, 1, PH_H, "br1")
	L.R(im, 1, 1, PH_W - 2, PH_H - 2, "cream")
	bl(im, mi, 2, 2)
	return im

## A foto com o contorno ink de fora (como os quadros da parede) e o percevejo no alto.
func photo_on_wall(ph: Image, pin := true) -> Image:
	var o: Image = L.outlined(ph, "ink")
	if pin:
		var x := o.get_width() / 2
		pp(o, x - 1, 1, "r1"); pp(o, x, 1, "r2"); pp(o, x + 1, 1, "r1")
		pp(o, x - 1, 2, "r0"); pp(o, x, 2, "r1"); pp(o, x + 1, 2, "r0")
		pp(o, x, 0, "r3")
	return o

# =========================================================================================== traço de lápis
## Cor -> grafite: luminância na rampa g0 g1 g2 g3 pe0 pe2 (papel). Transparente fica transparente.
func pencil(src: Image) -> Image:
	var out: Image = src.duplicate()
	var ramp := [L.col("g0"), L.col("g1"), L.col("g2"), L.col("g3"), PE[0], PE[2]]
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var lum := 0.3 * c.r + 0.59 * c.g + 0.11 * c.b
			var t := clampf((lum - 0.06) / 0.86, 0.0, 0.999) * 6.0
			var i := int(t)
			if i < 5 and t - i > 0.5 + (bay(x, y) - 0.5) * 0.6:
				i += 1
			out.set_pixel(x, y, ramp[mini(i, 5)])
	return out

func pencil_line(img: Image, x0: int, y0: int, x1: int, y1: int, seed: int, c0 := "g2", c1 := "g3", gap := 0.08) -> void:
	var n := maxi(absi(x1 - x0), absi(y1 - y0))
	for i in n + 1:
		var t := float(i) / maxf(n, 1)
		var x := int(round(lerpf(x0, x1, t)))
		var y := int(round(lerpf(y0, y1, t)))
		var h := hash1(x, y, seed)
		if h < gap:
			continue
		pp(img, x, y, c0 if h < 0.7 else c1)

# =========================================================================================== palco: arena do dojo
func arena_base() -> Image:
	var bg := ld("assets/sprites/dojo/arena/arena_dojo_bg.png")
	bl(bg, ld("assets/sprites/dojo/arena/final_door_pencil.png").get_region(Rect2i(2 * 112, 0, 112, 150)), 370, 150)
	bl(bg, fr("assets/sprites/garage/lamp.png", 29, 48), 320 - 14, 62)
	bl(bg, ld("assets/sprites/dojo/arena/arena_dojo_sign.png"), 300, 244)
	return bg

## Janela de cena (128,52,384,272) com pilares e faixas ink (a do Reencontro).
func cut_window(img: Image) -> void:
	L.R(img, 0, 0, 640, 52, "ink")
	L.R(img, 0, 324, 640, 36, "ink")
	L.R(img, 0, 52, 128, 272, "ink")
	L.R(img, 512, 52, 128, 272, "ink")

func scene_v3(look: Dictionary, db: Dictionary, jb: Dictionary) -> Image:
	var im := arena_base()
	var m := disc_map(look)
	shade_ellipse(im, PL.x - 4, PL.y + 1, 16.0, 3.0)
	shade_ellipse(im, OP.x + 1, OP.y + 1, 20.0, 3.0)
	put_fighter(im, P.fight_frame(jb, aged(john_rise()), "V3 john"), OP, true)
	put_fighter(im, recolor(P.fight_frame(db, disc_pull(), "V3 disc"), m), PL, false)
	return im

func scene_v5(look: Dictionary, db: Dictionary, jb: Dictionary) -> Image:
	var im := arena_base()
	var m := disc_map(look)
	shade_ellipse(im, PL.x - 2, PL.y + 1, 16.0, 3.0)
	shade_ellipse(im, OP.x + 2, OP.y + 1, 18.0, 3.0)
	put_fighter(im, recolor(P.fight_frame(db, disc_clasp("normal"), "V5 disc"), m), PL, false)
	put_fighter(im, P.fight_frame(jb, john_clasp("smile"), "V5 john"), OP, true)
	return im

# =========================================================================================== garagem (V7)
const G_PHOTO := Vector2i(194, 76)   # proposta do garage_final_photo_spot (canto de cima à esquerda, foto 38x26)
func garage_wall(look: Dictionary, with_photo: bool) -> Image:
	var g := ld("assets/sprites/garage/garage_bg.png")
	bl(g, fr("assets/sprites/garage/wall_photo_team.png", 26, 21), 176, 54)
	bl(g, fr("assets/sprites/garage/wall_clipping.png", 20, 24), 236, 40)
	bl(g, fr("assets/sprites/garage/wall_photo_old.png", 18, 21), 237, 67)
	bl(g, fr("assets/sprites/garage/wall_mural.png", 55, 23, 3), 176, 128)
	bl(g, fr("assets/sprites/garage/wall_clipping_black_cat.png", 23, 28), 304, 100)
	bl(g, fr("assets/sprites/garage/lamp.png", 29, 48), 300 - 14, 32)
	if with_photo:
		bl(g, photo_on_wall(final_photo(look)), G_PHOTO.x - 1, G_PHOTO.y - 1)
	return g

## Mão e manga do Osmar (prop hand_pin_photo, quadro "prende"), em escala de adereço (a mão ~1/3 da foto): desce pela borda de
## cima, no vão entre a foto da equipe e o recorte, e o polegar aperta o percevejo (sem tapar os rostos da foto).
## Pele sk, manga da camiseta dele (st1..st3) com a barra branca.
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
func hand_pin(img: Image, pin: Vector2i) -> void:
	var lay: Image = L.blank(img.get_width(), img.get_height())
	var sk := ["sk0", "sk1", "sk2"]
	var st := ["st1", "st2", "st3"]
	var o := Vector2(pin.x - 3, pin.y - 11)
	L.capsule(lay, o + V(7, -14), o + V(10, -50), 13.0, st)                     # manga
	L.capsule(lay, o + V(5, 2), o + V(8, -16), 8.0, sk)                        # antebraço
	for i in 13:                                                               # barra branca da manga
		var t := float(i) / 12.0
		var c := (o + V(0, -11)).lerp(o + V(13, -13), t)
		pp(lay, int(c.x), int(c.y), "white")
		pp(lay, int(c.x), int(c.y) - 1, "white")
	var leg := {"S": "sk0", "s": "sk1", "l": "sk2"}
	for j in HAND.size():
		var r: String = HAND[j]
		for i in r.length():
			if leg.has(r[i]):
				pp(lay, int(o.x) + i, int(o.y) + j, leg[r[i]])
	var ol: Image = L.outlined(lay, "ink")
	bl(img, ol, -1, -1)

# =========================================================================================== créditos (fio de lápis)
const CR_FIO_Y := 118
const CR_X0 := 64
const CR_STEP := 76
const GENS := [
	{"name": "TOTA", "look": {"skin": "skin_2", "hair_color": "dark_brown", "hair_style": "short", "shorts_color": "blue", "top": "none", "headband": "none", "socks": "none"}},
	{"name": "MIRO", "look": {"skin": "skin_5", "hair_color": "black", "hair_style": "volume", "shorts_color": "black", "top": "tank", "top_color": "white", "headband": "band", "headband_color": "red", "socks": "on"}},
	{"name": "DUDA", "look": {"skin": "skin_1", "hair_color": "blond", "hair_style": "bun", "shorts_color": "purple", "top": "tee", "top_color": "gray", "headband": "none", "socks": "none"}},
	{"name": "JUCA", "look": {"skin": "skin_3", "hair_color": "copper", "hair_style": "buzz", "shorts_color": "white", "top": "none", "headband": "band", "headband_color": "blue", "socks": "on"}},
	{"name": "NINA", "look": {"skin": "skin_4", "hair_color": "black", "hair_style": "bun", "shorts_color": "yellow", "top": "tank", "top_color": "black", "headband": "none", "socks": "none"}},
]

func paper_page(w: int, h: int) -> Image:
	var im: Image = L.blank(w, h)
	im.fill(PE[3])
	# fibras do papel e linhas de perspectiva a lápis bem fracas (a família da borda do dojo)
	for y in h:
		for x in w:
			if hash1(x, y, 3) < 0.035:
				im.set_pixel(x, y, PE[2])
	for k in 7:
		var x0 := 30 + k * 190
		var n := 0
		while n < 3:
			pencil_line_pe(im, x0 + n * 3, 250 + n * 9, x0 + 120 + n * 5, 250 + n * 9 - 2, 60 + k * 7 + n)
			n += 1
	# horizonte azul do dojo (traço b3 pontilhado)
	for x in w:
		if hash1(x, 1, 21) < 0.55:
			im.set_pixel(x, 262, L.col("b3") if hash1(x, 2, 22) < 0.5 else PE[0])
	return im

func pencil_line_pe(img: Image, x0: int, y0: int, x1: int, y1: int, seed: int) -> void:
	var n := maxi(absi(x1 - x0), absi(y1 - y0))
	for i in n + 1:
		var t := float(i) / maxf(n, 1)
		var x := int(round(lerpf(x0, x1, t)))
		var y := int(round(lerpf(y0, y1, t)))
		var hh := hash1(x, y, seed)
		if hh < 0.35:
			continue
		if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
			img.set_pixel(x, y, PE[0] if hh < 0.85 else L.col("g3"))

## Cartão de papel com o retrato (2x) em lápis, percevejo de lápis e o nome embaixo.
func card(portrait2x: Image, name: String) -> Image:
	var w := portrait2x.get_width() + 6
	var h := portrait2x.get_height() + 6
	var c: Image = L.blank(w, h + 12)
	L.R(c, 0, 0, w, h, "white")
	L.R(c, 0, 0, w, 1, "g3"); L.R(c, 0, h - 1, w, 1, "g2"); L.R(c, 0, 0, 1, h, "g3"); L.R(c, w - 1, 0, 1, h, "g2")
	bl(c, portrait2x, 3, 3)
	L.text_center(c, name, w / 2, h + 3, "g0")
	return c

func pin_pencil(img: Image, x: int, y: int) -> void:
	pp(img, x - 1, y, "g1"); pp(img, x, y, "g0"); pp(img, x + 1, y, "g1")
	pp(img, x, y - 1, "g2"); pp(img, x - 1, y + 1, "g2"); pp(img, x, y + 1, "g1"); pp(img, x + 1, y + 1, "g2")

## A tira longa do fio (1x): foto antiga, John jovem, as gerações e, no fim, a foto nova sob a lâmpada.
## Devolve [imagem, x do centro da foto nova].
func credits_strip(look: Dictionary) -> Array:
	var W := CR_X0 + CR_STEP * (2 + GENS.size()) + 420
	var im := paper_page(W, 360)
	var xs := []
	var cards := []
	# 0: foto antiga (moldura de madeira do jogo, em lápis)
	var old := pencil(up(fr("assets/sprites/garage/wall_photo_old.png", 18, 21), 2))
	cards.append(card(old, "BEM ANTES"))
	# 1: John jovem (retrato do mural)
	var jy := pencil(up(ld("assets/sprites/characters/mural_portrait_john.png"), 2))
	cards.append(card(jy, "JOHN BULLET"))
	for g in GENS:
		var lk: Dictionary = g.look
		cards.append(card(pencil(up(layered("mural_portrait_disc", lk), 2)), str(g.name)))
	# a poça amarela fica atrás de tudo (antes do fio)
	var phx := CR_X0 + CR_STEP * cards.size() + 70
	var bulb := Vector2(phx, 66)
	for y in 360:
		for x in range(phx - 120, phx + 121):
			if x < 0 or x >= W:
				continue
			var e := Vector2((x - phx) / 1.0, (y - 156) / 1.2).length()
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
	# halo do bulbo
	for y in range(int(bulb.y) - 22, int(bulb.y) + 23):
		for x in range(int(bulb.x) - 22, int(bulb.x) + 23):
			var dd := Vector2(x, y).distance_to(bulb)
			if dd < 9.0 and bay(x, y) < 0.9:
				pp(im, x, y, "y2")
			elif dd < 15.0 and bay(x, y) < 0.35:
				pp(im, x, y, "y1")
	# fio de lápis: catenária curta entre os percevejos
	var pins := []
	for i in cards.size():
		pins.append(Vector2i(CR_X0 + CR_STEP * i, CR_FIO_Y))
	pins.append(Vector2i(phx, CR_FIO_Y))
	pins.append(Vector2i(W + 40, CR_FIO_Y))
	var prev := Vector2i(-40, CR_FIO_Y)
	for p2: Vector2i in pins:
		var n := p2.x - prev.x
		for i in n:
			var t := float(i) / n
			var x := prev.x + i
			var y := int(round(CR_FIO_Y + sin(t * PI) * minf(7.0, n / 14.0)))
			if hash1(x, y, 33) > 0.06:
				pp(im, x, y, "g1" if hash1(x, 0, 34) < 0.7 else "g2")
			if hash1(x, y, 35) < 0.12:
				pp(im, x, y + 1, "g3")
		prev = p2
	# cartões pendurados
	for i in cards.size():
		var c: Image = cards[i]
		var cx := CR_X0 + CR_STEP * i
		bl(im, c, cx - c.get_width() / 2, CR_FIO_Y + 3)
		pin_pencil(im, cx, CR_FIO_Y + 3)
		xs.append(cx)
	# a lâmpada da garagem pendurada sobre a foto nova (fio de lápis até o topo)
	var lamp := fr("assets/sprites/garage/lamp.png", 29, 48)
	for y in range(0, int(bulb.y) - 40):
		pp(im, phx, y, "g1" if hash1(0, y, 41) < 0.8 else "g2")
	bl(im, lamp, phx - 14, int(bulb.y) - 40)
	# a foto nova em 3x, colorida, na luz
	var ph3 := up(photo_on_wall(final_photo(look), false), 3)
	var px := phx - ph3.get_width() / 2
	bl(im, ph3, px, CR_FIO_Y + 6)
	var pin_x := phx
	for d in [[-1, 0, "r1"], [0, 0, "r2"], [1, 0, "r1"], [-1, 1, "r0"], [0, 1, "r1"], [1, 1, "r0"], [0, -1, "r3"]]:
		pp(im, pin_x + d[0], CR_FIO_Y + 6 + d[1], d[2])
	return [im, phx]

func credits_frame(strip: Image, cam_x: int, name: String, role: String, title := false) -> Image:
	var f: Image = strip.get_region(Rect2i(cam_x, 0, 640, 360))
	if title:
		L.text_center(f, name, 320, 300, "ink", 2)
	else:
		L.text_center(f, name, 320, 296, "ink", 2)
		L.text_center(f, role, 320, 316, "g1")
	return f

# =========================================================================================== dojo (sala) e menu
const SIGN_FEET := Vector2i(107, 248)
func john_room(jb: Dictionary) -> Image:
	# provisório de john_old_room_train/idle: guarda de frente para o poste da amarração (3/4, virado à direita)
	return P.garage_frame(jb, gpose({"hip": V(0, -30), "top": V(1, -49), "head": V(1, -56), "sl": V(-7, -46), "sr": V(8, -46),
		"hl": V(-1, -45), "pl": V(-0.3, 1), "hr": V(10, -47), "pr": V(0.1, 1), "toel": V(-3, 0), "toer": V(11, 0), "face": "normal"}), "john sala")

const ROOM_PHOTO := Vector2i(262, 102)
func dojo_room(look: Dictionary, jb: Dictionary) -> Image:
	var im := ld("docs/arte/mockups/fase10f_dojo_final.png")
	bl(im, photo_on_wall(final_photo(look)), ROOM_PHOTO.x - 1, ROOM_PHOTO.y - 1)
	shade_ellipse(im, SIGN_FEET.x + 3, SIGN_FEET.y, 9.0, 2.0)
	put_room(im, john_room(jb), SIGN_FEET, false)
	return im

const MENU_CARD := Vector2i(409, 122)
## Cartaz do menu (menu_item_foto_final): a foto num cartão de papel com a tira escrita a lápis ATÉ ONDE CHEGAMOS.
func menu_card(look: Dictionary) -> Image:
	var ph := photo_on_wall(final_photo(look), false)
	var w := ph.get_width() + 16
	var h := ph.get_height() + 26
	var c: Image = L.blank(w, h)
	L.R(c, 0, 0, w, h, "ink")
	L.R(c, 1, 1, w - 2, h - 2, "white")
	for x in range(1, w - 1):
		pp(c, x, h - 2, "g3")
	bl(c, ph, (w - ph.get_width()) / 2, 4)
	# tira de papel escrita a lápis (grafite), 2 linhas
	L.text_center(c, "ATÉ ONDE", w / 2, ph.get_height() + 7, "g0")
	L.text_center(c, "CHEGAMOS", w / 2, ph.get_height() + 16, "g0")
	# percevejo
	var x := w / 2
	pp(c, x - 1, 1, "r1"); pp(c, x, 1, "r2"); pp(c, x + 1, 1, "r1"); pp(c, x, 0, "r3"); pp(c, x, 2, "r0")
	return c

func menu_view(look: Dictionary, jb: Dictionary) -> Image:
	var im := ld("assets/sprites/menu/menu_parede_dojo.png")
	var cd := menu_card(look)
	bl(im, cd, MENU_CARD.x, MENU_CARD.y)
	shade_ellipse(im, SIGN_FEET.x + 3, SIGN_FEET.y - 1, 9.0, 2.0)
	var jr := john_room(jb)
	put_room(im, jr, SIGN_FEET + Vector2i(0, -1), false)
	# faixa, logo, subtítulo e botões emprestados da captura do menu atual (2x -> 1x)
	if MENU_CAP != "" and FileAccess.file_exists(MENU_CAP):
		var cap := Image.load_from_file(MENU_CAP)
		cap.convert(Image.FORMAT_RGBA8)
		cap.resize(640, 360, Image.INTERPOLATE_NEAREST)
		im.blit_rect(cap, Rect2i(0, 26, 640, 88), Vector2i(0, 26))
		im.blit_rect(cap, Rect2i(258, 102, 124, 16), Vector2i(258, 102))
		for i in 4:
			im.blit_rect(cap, Rect2i(243, 163 + 28 * i, 154, 25), Vector2i(243, 163 + 28 * i))
		# setas do foco (cream com contorno ink), como no menu
		for s in [[234, 1], [405, -1]]:
			for k in 4:
				for yy in range(-k, k + 1):
					pp(im, s[0] + k * s[1], 175 + yy, "cream")
	return im

# =========================================================================================== prancha
func label(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func frame_box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func put(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	frame_box(dst, x, y, src.get_width(), src.get_height())

## Conferência: cores fora da paleta (45 + pérola + as cores das opções do discípulo) e "verde".
func audit(img: Image, tag: String, allow: Dictionary) -> void:
	var bad := 0
	var green := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var k := c.to_html(false).to_lower()
			if not allow.has(k):
				bad += 1
			if c.g > c.r + 0.08 and c.g > c.b + 0.08:
				green += 1
	print("%s: fora da paleta %d, verdes %d" % [tag, bad, green])

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ROOT = args[0].trim_suffix("/") + "/"
	if args.size() > 1:
		MENU_CAP = args[1]
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	P.use_keys()
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))

	var lookA := {"skin": "skin_4", "hair_color": "black", "hair_style": "buzz", "shorts_color": "purple", "top": "tank",
		"top_color": "white", "headband": "band", "headband_color": "red", "socks": "on"}
	var lookB := {"skin": "skin_1", "hair_color": "copper", "hair_style": "bun", "shorts_color": "black", "top": "tee",
		"top_color": "yellow", "headband": "none", "headband_color": "red", "socks": "none", "_glove": "marca", "_glove_ramp": ["b0", "b1", "b2"]}
	var jb := v2_build()
	var dbA := disc_build(lookA)

	var phA := final_photo(lookA)
	var phB := final_photo(lookB)
	var v3 := scene_v3(lookA, dbA, jb)
	var v5 := scene_v5(lookA, dbA, jb)
	var gar_before := garage_wall(lookA, false)
	var gar_pin := garage_wall(lookA, true)
	hand_pin(gar_pin, Vector2i(G_PHOTO.x + PH_W / 2, G_PHOTO.y - 1))
	var gar_after := garage_wall(lookB, true)
	var st: Array = credits_strip(lookA)
	var strip: Image = st[0]
	var phx: int = st[1]
	var k4 := credits_frame(strip, phx - 470, "MATHEUS CARDOSO", "MOVIMENTOS DE PERSONAGEM E TESTES")
	var k7 := credits_frame(strip, phx - 320, "ATÉ ONDE CHEGAMOS", "", true)
	var menu := menu_view(lookB, jb)
	var room := dojo_room(lookB, jb)
	for l in P.log_lines:
		if "fora" in l or "AVISO" in l:
			print(l)

	var allow := {}
	for k in L.PAL_HEX:
		allow[str(L.PAL_HEX[k]).to_lower()] = true
	for c in PE:
		allow[(c as Color).to_html(false).to_lower()] = true
	for campo in M.by_data_id.disciple_palette.options:
		for o in M.by_data_id.disciple_palette.options[campo]:
			for slot in o.get("ramp", {}):
				allow[str(o.ramp[slot]).trim_prefix("#").to_lower()] = true
	for pair in [["foto A", phA], ["foto B", phB], ["V3", v3], ["V5", v5], ["garagem V7", gar_pin.get_region(Rect2i(172, 48, 192, 136))],
			["creditos K4", k4], ["creditos K7", k7], ["sala do dojo", room]]:
		audit(pair[1], pair[0], allow)
	var W := 1320
	var H := 2200
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11B - O FIM. AMOSTRA DE ARTE PARA APROVAR ANTES DA ARTE FINAL", 16, 10, "white", 2, "ink")
	label(img, "TRACO DE LAPIS + A LUZ AMARELA DA LAMPADA. POSES DO APERTO DE MAO E DO JOHN NA SALA SAO PROVISORIAS (O ARTISTA DE PERSONAGENS FAZ AS FOLHAS). NOMES DAS GERACOES SAO DE EXEMPLO.", 16, 32, "g3")

	# ---- 1) a foto nova
	var y := 52
	label(img, "1. A FOTO NOVA (MONTADA PELO LOOK DO SAVE). DOIS LOOKS: 1X / 4X", 16, y, "y1")
	put(img, up(phA, 4), 16, y + 14)
	put(img, phA, 16, y + 14 + 112)
	put(img, up(phB, 4), 180, y + 14)
	put(img, phB, 180, y + 14 + 112)
	label(img, "LOOK A", 60, y + 14 + 116, "g3")
	label(img, "LOOK B", 224, y + 14 + 116, "g3")
	label(img, "38X26 NA PAREDE. 2X NA CENA,", 16, y + 160, "g2")
	label(img, "3X NOS CREDITOS. MOLDURA DE", 16, y + 170, "g2")
	label(img, "MADEIRA CLARA, NUNCA DOURADA.", 16, y + 180, "g2")
	var gr := Rect2i(172, 48, 192, 136)
	label(img, "V7 2X: A MAO DO OSMAR PRENDE A FOTO AO LADO DA FOTO DA EQUIPE", 348, y)
	put(img, up(gar_pin.get_region(gr), 2), 348, y + 14)
	label(img, "1,4 S DEPOIS (LOOK B): O JOHN JOVEM E O VELHO NA MESMA PAREDE", 748, y)
	put(img, up(gar_after.get_region(gr), 2), 748, y + 14)

	# ---- 2) aperto de mão no dojo
	y = 360
	label(img, "2. O APERTO DE MAO NO DOJO (JANELA DA CENA, 1X). V3: ELE LEVANTA PUXADO / V5: MAOS DADAS SOB A LAMPADA", 16, y, "y1")
	var w3: Image = v3.duplicate()
	cut_window(w3)
	var w5: Image = v5.duplicate()
	cut_window(w5)
	put(img, w3, 16, y + 14)
	put(img, w5, 664, y + 14)
	label(img, "3X", 16, y + 386)
	var zr := Rect2i(250, 214, 150, 110)
	put(img, up(v3.get_region(zr), 3), 16, y + 398)
	put(img, up(v5.get_region(zr), 3), 664, y + 398)
	label(img, "POSES PROVISORIAS. LUVAS SE TOCAM (GLOVE_RUB), JOHN SORRI DE LEVE (R9).", 480, y + 386, "g2")

	# ---- 3) créditos
	y = 1110
	label(img, "3. CREDITOS: O FIO DE LAPIS COM AS GERACOES DO SAVE; A FOTO NOVA E A UNICA NA LUZ AMARELA. K4 / K7 (1X)", 16, y, "y1")
	put(img, k4, 16, y + 14)
	put(img, k7, 664, y + 14)

	# ---- 4) menu e 5) dojo
	y = 1500
	label(img, "4. MENU DO DOJO: CARTAZ COM A FOTO E A TIRA ATE ONDE CHEGAMOS + O JOHN NA ESTEIRINHA (1X)", 16, y, "y1")
	put(img, menu, 16, y + 14)
	label(img, "5. SALA DO DOJO: A FOTO PEQUENA NA PAREDE DE MADEIRA + O JOHN NA ESTEIRINHA (1X)", 664, y, "y1")
	put(img, room, 664, y + 14)
	label(img, "3X", 16, y + 386)
	put(img, up(menu.get_region(Rect2i(392, 116, 100, 96)), 3), 16, y + 398)
	put(img, up(menu.get_region(Rect2i(76, 168, 80, 96)), 3), 330, y + 398)
	put(img, up(room.get_region(Rect2i(236, 84, 100, 64)), 3), 664, y + 398)
	put(img, up(room.get_region(Rect2i(76, 168, 80, 96)), 3), 978, y + 398)

	img.save_png(ROOT + "docs/arte/mockups/fase11b_amostra.png")
	var tmp := ProjectSettings.globalize_path("res://")
	strip.save_png(tmp + "f11b_fio.png")
	print("ok: prancha gravada")
	quit()
