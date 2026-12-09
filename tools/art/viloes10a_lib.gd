extends RefCounted
## Fase 10a (Artista de Personagens): BIBLIOTECA dos dois vilões da CHAVE MUNDIAL do Gato Preto, portada SEM MUDAR O
## DESENHO da amostra aprovada pelo dono (tools/art/make_amostra_fase10a.gd -> docs/arte/mockups/fase10a_amostra.png):
##   night_w1  MAGNO SUMIÇO "O Mágico da Ponte": mágico de cassino, magro e alto (o mais comprido do elenco), na ponta dos
##             pés; cartola com a faixa roxa e a estrela, casaca preta de cauda com o forro roxo de estrelas bordadas,
##             peitilho branco, gravata-borboleta e faixa de cintura roxas, calça de smoking com a listra de cetim, sapato
##             de verniz, luvas brancas com os três anéis de ouro, bigodinho de lápis, têmpora grisalha. E o COELHO (cinza,
##             orelhas caídas, braços cruzados, tédio), sentado na cadeira da beira do ringue: sprite separado.
##   night_w2  SEU NONATO "O Campeão de 1961": fantasma de um velho forte e magro, ombro largo, queixo quadrado, cabelo ralo
##             penteado, bigode fino branco; pele fria (aço-azul), contorno translúcido em 2 azuis e o halo frio; calção de
##             cetim azul-marinho comprido com a listra, faixa de campeão vermelha desbotada e rasgada, luva de couro de tira
##             (cadarço amarrado no punho), bota alta com a meia branca dobrada. Sem relógio (pedido do dono).
## Mesma interface do mundial_lib.gd / acougueiro_lib.gd (build_fight / prep / post / cn), usada por make_sprites_elenco.gd
## (modo "viloes10a": folhas de luta 112x104, pivô 56,98) e por make_sprites_fase10a.gd (entrada, momento, coelho, prancha).
## Os acabamentos (volume, recortes, campo de distância) são os do mundial_lib.gd (instanciado aqui como M).
##
## Chaves de pose próprias (todas opcionais; números e pares interpolam entre os quadros-chave do poses_10a.py):
##   Magno:  tail_sw (balanço da cauda da casaca, px), hat ("head" | "lift" na mão erguida | "hand" de boca para cima com o
##           lençol | "none"), hat_off (deslocamento da cartola, px), hat_rot (graus a mais na cartola), sheet_k (0..1, o
##           tamanho do lençol), ticks (1 = risquinhos amarelos do AVISO; tick_ph alterna o desenho), vis (1 inteiro .. 0
##           sumiu: dissolve pontilhado, a cartola fica), smoke (0..1, a nuvem do sumiço), spark (1 = estrelinhas de vitória)
##   Nonato: glow (0 sólido .. 1 brilhante: meio transparente, 1 tom acima, halo maior), ph (fase do brilho no loop),
##           wave (px: o soco ATRAVESSA, as linhas do corpo ondulam), wave_y (altura da onda a partir do pivô, px),
##           sparks (1 = faíscas frias caindo quando o brilho apaga)

var L
var P
var M
var R := ""

const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)
const OPPS := ["night_w1", "night_w2"]
const ESCALA := {"night_w1": 1.14, "night_w2": 1.1}

var cur := ""
var _p := {}
var _i := 0
var _gpiv := Vector2(55, 98)
var _action := ""

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	M = load(R + "tools/art/mundial_lib.gd").new(L, P, R)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func cn(c: Color) -> String:
	return M.cn(c)

# ================================================================================================ cores-chave e rampas
const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_SOCK := ["f0", "f1", "f2"]
const K_BAND := "b3"

const PRETO := ["ink", "d1", "d2", "g0"]
const SKIN_MAG := ["br1", "sk0", "sk1", "sk2", "y2"]
const SKIN_NON := ["b0", "b1", "st1", "st2", "st3"]
const CETIM := ["b0", "b0", "b1", "b1", "b2"]
const BOTA := ["ink", "d1", "d2", "g0", "g1"]
const PELO := ["d2", "g0", "g1", "g2", "g3"]

# ================================================================================================ cabeças (à mão, da amostra)
const HEAD_MAGNO := [
	"....HHHHHH.....",
	"..HHHhhhhhHH...",
	".HHHhhWWhhhhH..",
	"HHHHHHhhhhhHHl.",
	"HHHHHHHHHHssll.",
	"HHHHHHHsssssll.",
	"HHHgHsssSbbbbl.",
	"HHgEEsssSsbel..",
	".HgEcEssssssl..",
	".HHEcEsssssslL.",
	"..HEEsssssssll.",
	"..HSssssSoooo..",
	"...SsssssssxS..",
	"...SSsssssssS..",
	"....SSsssssS...",
	".....SSSSSS....",
]
const MAGNO_LEG := {"H": "d1", "h": "d2", "W": "st1", "g": "g2", "S": "sk0", "s": "sk1", "l": "sk2", "L": "y2",
	"E": "sk0", "c": "sk1", "b": "d1", "e": "ink", "o": "d1", "x": "br1"}

const HAT := [
	"..dddddddddd...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..PpppppppPP...",
	"..PpppppypPP...",
	"..KkkkkkkkLl...",
	"KKKkkkkkkkkkLLl",
	".KKKKKKKKKKKKK.",
]
const HAT_LEG := {"d": "g0", "K": "ink", "k": "d1", "L": "d2", "l": "g0", "P": "p0", "p": "p1", "y": "y1"}

const HEAD_NONATO := [
	".....hhhhh......",
	"...hhHhHhhhh....",
	"..hHhHshHhsh....",
	".hHhHssssssssl..",
	".HhHsssssssssl..",
	"HHhssssssDsssl..",
	"HhsssssDDDDsll..",
	"HHSsssssbbbbll..",
	"HEESssssSDesl...",
	"EcEESsssssssll..",
	"EccESsssssssllL.",
	".EEESssssssSl...",
	".HSSsssssoooos..",
	".SSsssssssxxs...",
	"..SSssssssssS...",
	"..SSSsssssssS...",
	"....SSSSSSSS....",
]
const NONATO_LEG := {"H": "st1", "h": "white", "S": "b1", "s": "st2", "l": "st3", "L": "white", "D": "st1",
	"E": "st1", "c": "st2", "b": "white", "e": "b0", "o": "white", "x": "b0"}

# ================================================================================================ utilidades
func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

func fx(img: Image, x: int, y: int, c, a := 1.0) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var col: Color = L.col(c)
	if a >= 0.999:
		img.set_pixel(x, y, col)
	else:
		var b := img.get_pixel(x, y)
		if b.a == 0.0:
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
		else:
			img.set_pixel(x, y, Color(lerpf(b.r, col.r, a), lerpf(b.g, col.g, a), lerpf(b.b, col.b, a), maxf(b.a, a)))

func v2(a) -> Vector2:
	if a is Vector2:
		return a
	if a is Array and (a as Array).size() == 2:
		return Vector2(float(a[0]), float(a[1]))
	return Vector2.ZERO

func listra(id: int, src: Array, c_luz: String, c_somb: String) -> void:
	for y in P.ch:
		var x0 := -1
		var x1 := -1
		for x in P.cw:
			if M.idat(x, y) == id and M.cname(x, y) in src:
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 < 0 or x1 - x0 < 3:
			continue
		var xc := (x0 + x1) / 2
		P.put(xc, y, c_luz, id)
		if x1 - x0 >= 6:
			P.put(xc - 1, y, c_somb, id)

# ================================================================================================ interface (elenco)
var _builds := {}
func build_fight(oid: String) -> Dictionary:
	if not _builds.has(oid):
		_builds[oid] = build_magno() if oid == "night_w1" else build_nonato()
	return _builds[oid]

func prep(oid: String, p: Dictionary, action: String, i: int, fs: Vector2i, gpiv: Vector2) -> void:
	M.cfg(fs, gpiv)
	M.cur = oid
	cur = oid
	_p = p
	_i = i
	_gpiv = gpiv
	_action = action
	if oid == "night_w1":
		magno_hooks(p)
	else:
		nonato_hooks(p)

## Depois do quadro desenhado (ainda virado para a DIREITA, antes do espelho do elenco).
func post(oid: String, im: Image) -> Image:
	if oid == "night_w1":
		return magno_post(im)
	var o: Image = im.duplicate()
	o.flip_x()
	o = fantasma(o, float(_p.get("glow", 0.0)), int(round(float(_p.get("ph", 0.0)))))
	if float(_p.get("wave", 0.0)) > 0.05:
		o = atravessa(o, float(_p.wave), float(_p.get("wave_y", -50.0)))
	if float(_p.get("sparks", 0.0)) > 0.05:
		faiscas(o, float(_p.sparks))
	o.flip_x()
	return o

# ================================================================================================ MAGNO SUMIÇO
func build_magno() -> Dictionary:
	var s := 1.14
	var sl := [[-0.2, -5.0, 3.6], [-0.1, -5.6, 4.2], [0.08, -5.4, 4.2], [0.3, -4.4, 3.8], [0.55, -5.0, 5.0],
		[0.75, -5.8, 6.0], [0.9, -5.6, 5.4], [1.0, -4.4, 4.0], [1.07, -3.0, 2.4]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 18.5 * s, "ls": 17.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_MAGNO, "head_anchor_side": Vector2i(7, 7),
		"faces_side": M.faces_of(HEAD_MAGNO, Vector2i(11, 7), Vector2i(11, 12)), "head_legend_extra": MAGNO_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_long": true, "sleeve_add": 0.9, "sleeve_add_fore": 0.6,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 0.5,
		"shoes": ["ink", "d1", "g0", "white", "d2"], "socks": "",
		"glove": "plain", "glove_ramp": ["g2", "g3", "white"],
		"sl_side": sl, "shoulder": 1.04, "hip_w": 0.86, "belly": -0.8,
		"arm_r": [2.8, 2.1, 2.3, 1.7], "leg_r": [3.6, 2.6, 2.5, 1.5]}
	return P.build(o)

func caudas(ctx: Dictionary, sw: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (top - hip).length()
	var W := hip + dn * ln * 0.30
	var down := -dn
	var pA := W + fr * -6.2
	var pE := W + down * 8.0 + fr * (-9.4 - sw * 0.4)
	var pT := W + down * 24.0 + fr * (-11.5 - sw)
	var poly := PackedVector2Array([pA, W + fr * 0.2, W + down * 16.0 + fr * (-3.6 - sw * 0.5),
		W + down * 12.5 + fr * (-7.0 - sw * 0.7), pT, pE])
	var bb := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bb = bb.expand(q)
	for y in range(int(bb.position.y) - 1, int(bb.end.y) + 2):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			var pt := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, poly):
				continue
			if M.idat(x, y) in [P.FAR_GLOVE, P.FAR_GLOVE_FRONT, P.FAR_FORE]:
				continue
			var q := pt - W
			var uu := q.dot(down)
			var ss := q.dot(fr)
			var k := clampf(uu / 24.0, 0.0, 1.0)
			var db := minf((pt - Geometry2D.get_closest_point_to_segment(pt, pA, pE)).length(),
				(pt - Geometry2D.get_closest_point_to_segment(pt, pE, pT)).length())
			var c := "d2" if (ss > -5.5 + k * -2.0 or hashf(x, y, 8) < 0.1) else "d1"
			if db < 1.2:
				c = "p0"
			elif db < 2.3:
				c = "p1"
				if int(uu) % 5 == 2:
					c = "y1"
				elif int(uu) % 5 == 3 and hashf(x, y, 3) < 0.5:
					c = "p2"
			elif ss > -1.2 and uu < 8.0:
				c = "g0"
			elif absf(ss - lerpf(-3.0, -7.5, k)) < 0.5 and uu > 5.0:
				c = "ink"
			P.put(x, y, c, 25)

func chapeu(at: Vector2, rot: float, id := 41) -> void:
	P.pmap(id, HAT, HAT_LEG, at, Vector2i(7, 10), rot)

func magno_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("tail_sw", 0.0))
	var hat: String = str(p.get("hat", "head"))
	var hat_off: Vector2 = v2(p.get("hat_off", Vector2.ZERO))
	var hat_rot := float(p.get("hat_rot", 0.0))
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		caudas(ctx, sw)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if hat == "head":
			var dn0: Vector2 = ctx.dn
			var fr0: Vector2 = ctx.fr
			if absf(dn0.y) < 0.45 and fr0.y < -0.6:
				# deitado de costas: a cartola cai da cabeça e para EM PÉ em cima do peito (truque até no chão);
				# assim ela também não passa da borda do quadro
				var hip0: Vector2 = ctx.hip
				var top0: Vector2 = ctx.top
				chapeu(hip0.lerp(top0, 0.62) + fr0 * 5.5 + hat_off, hat_rot)
			else:
				var hd: Vector2 = ctx.hd
				chapeu(hd + P.rotv(V(0.0, -4.0), ctx.hrot) + hat_off, float(ctx.hrot) + hat_rot)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in SKIN_MAG:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			if t < 1.04:
				var ef: int = M.to_bg(x, y, fr, 8)
				return "white" if ef <= 3 else "g3"
			return null)
		M.volume([P.TORSO], SKIN_MAG, SKIN_MAG, 2.0, 0.0, 0.5)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE], K_TOP, PRETO, 4.0, 0.06, 0.55)
		M.volume([P.FAR_UP, P.FAR_FORE], K_TOP + ["ink"], PRETO, 3.0, -0.26, 0.45)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in PRETO:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 9)
			if t > 0.92 and ef <= 4:
				return "p2" if (ef <= 2 and t < 0.97) else "p1"
			if t > 0.44 and ef <= 2:
				if ef == 1 and (absf(t - 0.58) < 0.025 or absf(t - 0.72) < 0.025):
					return "g2"
				return "white" if ef == 1 else "cream"
			var lw := 1.0 + (t - 0.44) * 5.0
			if t > 0.46 and ef >= 3 and float(ef) < 3.0 + lw:
				return "g0" if float(ef) < 3.0 + lw * 0.5 else "d2"
			if t > 0.29 and t < 0.44 and ef == 2 and absf(t - 0.37) < 0.03:
				return "g1"
			return null)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			return "p1" if y % 2 == 0 else "p0")
		M.volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_SHORTS, PRETO, 3.5, -0.14, 0.5)
		M.volume([P.FAR_THIGH, P.FAR_SHIN], K_SHORTS + ["ink"], PRETO, 3.0, -0.34, 0.45)
		listra(P.NEAR_THIGH, PRETO, "g0", "d2")
		listra(P.NEAR_SHIN, PRETO, "g0", "d2")
		listra(P.FAR_THIGH, PRETO, "d2", "d1")
		listra(P.FAR_SHIN, PRETO, "d2", "d1")
		for pr in [[P.NEAR_FORE, P.NEAR_GLOVE, "white"], [P.FAR_FORE, P.FAR_GLOVE, "g3"], [P.FAR_FORE, P.FAR_GLOVE_FRONT, "g3"]]:
			var marca := []
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) != pr[0]:
						continue
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
						if M.idat(x + d.x, y + d.y) == pr[1]:
							marca.append(Vector2i(x, y))
							break
			for q in marca:
				P.put(q.x, q.y, pr[2], pr[0])
		aneis(ctx.elf, ctx.hf)
		M.juntas_grossas(4.0)
		var hf: Vector2 = ctx.hf
		if hat == "hand":
			chapeu(hf + V(0, -14), 180.0 + hat_rot, 63)
			var k := float(p.get("sheet_k", 1.0))
			if k > 0.04:
				lencol(hf + V(0, -15), k, float(p.get("sheet_vy", 1.0)))
		elif hat == "lift":
			# a cartola erguida pela aba, copa para cima, por cima da luva da frente
			chapeu(hf + V(0, -3) + hat_off, -8.0 + hat_rot, 63)
		recorte()
	return p

func recorte() -> void:
	var lista := []
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			if id == 0 or id == 80 or id == 81:
				continue
			var nm: String = M.cname(x, y)
			if not nm in ["ink", "d1", "d2"]:
				continue
			if M.idat(x + 1, y) == 0 or M.idat(x, y - 1) == 0 or M.idat(x + 1, y - 1) == 0:
				lista.append([x, y, id, {"ink": "st0", "d1": "st1", "d2": "st1"}[nm]])
	for e in lista:
		P.put(e[0], e[1], e[3], e[2])

func aneis(el: Vector2, hand: Vector2) -> void:
	var d := (hand - el).normalized()
	var n := Vector2(-d.y, d.x)
	var tip := -999.0
	for y in P.ch:
		for x in P.cw:
			if M.idat(x, y) == P.NEAR_GLOVE:
				tip = maxf(tip, (Vector2(x + 0.5, y + 0.5) - hand).dot(d))
	for y in P.ch:
		for x in P.cw:
			if M.idat(x, y) != P.NEAR_GLOVE:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hand
			var pr := q.dot(d)
			var la := q.dot(n)
			if pr > tip - 3.6 and pr < tip - 2.2:
				for kk in [-2.0, 0.0, 2.0]:
					if absf(la - kk) < 0.5:
						P.put(x, y, "y1" if la > -1.0 else "y0", P.NEAR_GLOVE)

## Lençol saindo da cartola (o da amostra; k < 1 = ainda saindo: a fita é mais curta E mais estreita).
func lencol(base: Vector2, k: float, vy := 1.0) -> void:
	var pts := []
	var n := 40
	var a := base
	var c1 := base + V(4, -30 * vy) * k
	var c2 := base + V(46, -38 * vy) * k
	var b := base + V(62, 2) * k
	var wk := lerpf(0.35, 1.0, clampf(k, 0.0, 1.0))
	for i in n + 1:
		var t := float(i) / float(n)
		var u := 1.0 - t
		pts.append(a * u * u * u + c1 * 3.0 * u * u * t + c2 * 3.0 * u * t * t + b * t * t * t)
	for i in n:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var t := float(i) / float(n)
		var w := (3.0 + 15.0 * pow(t, 0.7)) * wk
		var d := (p1 - p0).normalized()
		if (p1 - p0).length() < 0.01:
			continue
		var nn := Vector2(-d.y, d.x)
		for y in range(int(minf(p0.y, p1.y) - w - 2), int(maxf(p0.y, p1.y) + w + 3)):
			for x in range(int(minf(p0.x, p1.x) - w - 2), int(maxf(p0.x, p1.x) + w + 3)):
				var q := Vector2(x + 0.5, y + 0.5) - p0
				var along := q.dot(d)
				if along < -0.6 or along > (p1 - p0).length() + 0.6:
					continue
				var s := q.dot(nn)
				var wl := w + (sin(t * 26.0 + float(x) * 0.15) * 2.0 * t * wk if s > 0.0 else sin(t * 17.0 + 1.0) * 1.2 * t * wk)
				if absf(s) > wl:
					continue
				var u2 := s / maxf(wl, 0.5)
				var fold := sin(u2 * 3.2 + t * 9.0)
				var c := "cream"
				if u2 < -0.55:
					c = "white"
				elif fold > 0.55:
					c = "white"
				elif fold < -0.6:
					c = "g3"
				if u2 > 0.82:
					c = "g2"
				if fold < -0.92 and t > 0.25:
					c = "g2"
				if s > wl - 1.0 and t > 0.15:
					c = "g2"
				if M.idat(x, y) in [P.NEAR_GLOVE, 63]:
					continue
				P.put(x, y, c, 80)
	for st in [[0.34, -0.2], [0.52, 0.35], [0.66, -0.4], [0.8, 0.2], [0.93, -0.3], [0.9, 0.55]]:
		var tt: float = st[0]
		var j := int(tt * n)
		var q0: Vector2 = pts[j]
		var q1: Vector2 = pts[mini(j + 1, n)]
		if (q1 - q0).length() < 0.01:
			continue
		var dd := (q1 - q0).normalized()
		var nn2 := Vector2(-dd.y, dd.x)
		var w2 := (3.0 + 15.0 * pow(tt, 0.7)) * wk
		var c0: Vector2 = q0 + nn2 * w2 * float(st[1])
		for o in [[0, 0, "p1"], [1, 0, "p2"], [-1, 0, "p1"], [0, 1, "p1"], [0, -1, "p2"]]:
			var xx := int(c0.x) + int(o[0])
			var yy := int(c0.y) + int(o[1])
			if M.idat(xx, yy) == 80:
				P.put(xx, yy, o[2], 80)
	for q in [V(-5, -3), V(6, -6), V(-2, -11), V(8, 1)]:
		var c2p: Vector2 = base + (q as Vector2)
		if M.idat(int(c2p.x), int(c2p.y)) == 0:
			P.put(int(c2p.x), int(c2p.y), "y2", 81)

## Depois do quadro do Magno (virado para a direita): os risquinhos do AVISO, o sumiço pontilhado, a fumaça, as estrelinhas.
func magno_post(im: Image) -> Image:
	var o: Image = im.duplicate()
	var w := o.get_width()
	var h := o.get_height()
	var head: Vector2 = _gpiv + v2(_p.get("head", V(5, -72)))
	var hip: Vector2 = _gpiv + v2(_p.get("hip", V(0, -42)))
	var top: Vector2 = _gpiv + v2(_p.get("top", V(2, -70)))
	var vis := float(_p.get("vis", 1.0))
	if vis < 0.999:
		for y in h:
			for x in w:
				if o.get_pixel(x, y).a == 0.0:
					continue
				var id: int = P.ids[y * P.cw + x] if (x < P.cw and y < P.ch) else 0
				if id == 41:
					continue                                  # a cartola fica no ar
				# some de baixo para cima (a fumaça sobe dos pés), com pontilhado ordenado
				var yy := clampf(float(_gpiv.y - y) / 90.0, 0.0, 1.0)
				var thr := vis * 1.25 - (1.0 - yy) * 0.25
				if M.bayer(x, y) >= thr:
					o.set_pixel(x, y, Color(0, 0, 0, 0))
	var sm := float(_p.get("smoke", 0.0))
	if sm > 0.03:
		var cen := hip.lerp(top, 0.35)
		var puffs := [[V(-9, 30), 5.0], [V(2, 33), 6.0], [V(11, 31), 5.0], [V(-6, 14), 7.0], [V(7, 10), 7.5],
			[V(-3, -4), 8.0], [V(6, -14), 6.5], [V(-8, -16), 5.5], [V(0, -28), 6.0], [V(14, 20), 4.0], [V(-14, 4), 4.5]]
		var k := 0
		for pf in puffs:
			k += 1
			var r: float = float(pf[1]) * 1.25 * clampf(sm * 1.15 - float(k) * 0.02, 0.0, 1.1)
			if r < 1.2:
				continue
			var c: Vector2 = cen + (pf[0] as Vector2) * lerpf(0.55, 1.0, sm)
			for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
				for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
					var dd := Vector2(x + 0.5, y + 0.5) - c
					if dd.length() > r:
						continue
					var id2: int = P.ids[y * P.cw + x] if (x >= 0 and y >= 0 and x < P.cw and y < P.ch) else 0
					if id2 == 41 and o.get_pixel(x, y).a > 0.0:
						continue
					var lit := dd.normalized().dot(V(-LV.x, LV.y)) * (dd.length() / r)
					var cc := "white" if lit > 0.45 else ("g3" if lit > -0.3 else "g2")
					if dd.length() > r - 1.0 and lit < 0.0:
						cc = "g1"
					var a := 0.92 if sm > 0.5 else 0.8
					fx(o, x, y, cc, a)
		# estrelinhas roxas e douradas saindo da fumaça (é truque, não é susto)
		for q in [V(-16, -22), V(17, -8), V(-13, 22), V(19, 26), V(3, -38)]:
			if sm < 0.45:
				break
			var sp: Vector2 = cen + (q as Vector2) * sm
			for e in [[0, 0, "y2"], [1, 0, "y1"], [-1, 0, "y1"], [0, 1, "y1"], [0, -1, "y1"]]:
				fx(o, int(sp.x) + int(e[0]), int(sp.y) + int(e[1]), e[2])
	if float(_p.get("ticks", 0.0)) > 0.5:
		var hat_off: Vector2 = v2(_p.get("hat_off", Vector2.ZERO))
		var c := head + hat_off + V(1, -10)
		var alt := int(round(float(_p.get("tick_ph", 0.0)))) % 2 == 1
		var ticks := [[V(-9, -3), V(-11, -3)], [V(-9, 1), V(-12, 1)], [V(9, -5), V(11, -5)], [V(9, -1), V(12, -1)], [V(-1, -12), V(-1, -14)], [V(3, -12), V(3, -14)]]
		if alt:
			ticks = [[V(-9, -5), V(-12, -6)], [V(-9, 0), V(-11, 1)], [V(9, -3), V(12, -4)], [V(9, 1), V(11, 2)], [V(-3, -12), V(-4, -14)], [V(5, -12), V(6, -14)]]
		for tk in ticks:
			var a: Vector2 = c + (tk[0] as Vector2)
			var e: Vector2 = c + (tk[1] as Vector2)
			var nst := int(maxf(absf(e.x - a.x), absf(e.y - a.y)))
			for i in nst + 1:
				var q := a.lerp(e, float(i) / maxf(nst, 1))
				fx(o, int(q.x), int(q.y), "y2" if i == 0 else "y1")
	if float(_p.get("spark", 0.0)) > 0.5:
		var hf: Vector2 = _gpiv + v2(_p.get("hf", V(16, -90)))
		var ph := int(round(float(_p.get("tick_ph", 0.0))))
		var lst := [V(-9, -18), V(8, -22), V(12, -9)] if ph % 2 == 0 else [V(-11, -10), V(4, -26), V(13, -15)]
		for q in lst:
			var sp: Vector2 = hf + (q as Vector2)
			for e in [[0, 0, "white"], [1, 0, "y1"], [-1, 0, "y1"], [0, 1, "y1"], [0, -1, "y1"], [2, 0, "y0"], [-2, 0, "y0"]]:
				if o.get_pixel(int(sp.x) + int(e[0]), int(sp.y) + int(e[1])).a == 0.0:
					fx(o, int(sp.x) + int(e[0]), int(sp.y) + int(e[1]), e[2])
	return o

# ================================================================================================ O COELHO (sprite separado)
## O da amostra (28x37, de frente, braços cruzados, tédio). piscar: 0 = pálpebra pela metade (o de sempre), 1 = fechado;
## orelha: 0 = caída, 1 = a ponta da orelha da direita (do jogador) dá um tique para fora.
func coelho(piscar := 0, orelha := 0) -> Image:
	P.canvas(28, 37)
	var put_ell := func(id: int, cx: float, cy: float, rx: float, ry: float, c: String) -> void:
		for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
			for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
				var dx := (x + 0.5 - cx) / rx
				var dy := (y + 0.5 - cy) / ry
				if dx * dx + dy * dy <= 1.0:
					P.put(x, y, c, id)
	var put_cap := func(id: int, a: Vector2, b: Vector2, ra: float, rb: float, c: String) -> void:
		var d := b - a
		var ln := d.length()
		for y in range(int(minf(a.y, b.y) - 4), int(maxf(a.y, b.y) + 5)):
			for x in range(int(minf(a.x, b.x) - 4), int(maxf(a.x, b.x) + 5)):
				var q := Vector2(x + 0.5, y + 0.5) - a
				var t := clampf(q.dot(d) / (ln * ln), 0.0, 1.0)
				if (q - d * t).length() <= lerpf(ra, rb, t):
					P.put(x, y, c, id)
	var cx := 14.0
	put_ell.call(5, cx, 24.6, 7.8, 8.1, "g2")
	put_ell.call(5, cx, 18.0, 6.0, 2.6, "g2")
	put_ell.call(6, cx - 6, 30.0, 4.6, 3.9, "g2")
	put_ell.call(6, cx + 6, 30.0, 4.6, 3.9, "g2")
	put_ell.call(7, cx - 6, 34.2, 3.4, 1.8, "g2")
	put_ell.call(7, cx + 6, 34.2, 3.4, 1.8, "g2")
	put_ell.call(10, cx, 10.8, 5.8, 5.1, "g2")
	put_ell.call(10, cx, 13.2, 5.5, 3.3, "g2")
	put_ell.call(10, cx, 6.2, 2.4, 1.3, "g2")
	for sd in [-1.0, 1.0]:
		var id := 11 if sd < 0.0 else 12
		var tq := 1.0 if (orelha == 1 and sd > 0.0) else 0.0
		put_cap.call(id, V(cx + sd * 2.4, 6.0), V(cx + sd * 5.4, 5.2), 1.5, 1.8, "g2")
		put_cap.call(id, V(cx + sd * 5.4, 5.2), V(cx + sd * 7.3, 8.6), 1.8, 2.0, "g2")
		put_cap.call(id, V(cx + sd * 7.3, 8.6), V(cx + sd * (7.7 + tq * 0.6), 15.6 - tq * 0.6), 2.0, 2.2, "g2")
		put_cap.call(id, V(cx + sd * (7.7 + tq * 0.6), 15.6 - tq * 0.6), V(cx + sd * (7.2 + tq * 2.0), 19.8 - tq * 1.6), 2.2, 1.5, "g2")
	put_cap.call(14, V(cx + 6.6, 19.2), V(cx - 4.8, 22.8), 2.0, 1.8, "g2")
	put_ell.call(14, cx - 5.4, 22.8, 1.9, 1.7, "g2")
	put_cap.call(15, V(cx - 6.6, 19.8), V(cx + 5.4, 21.9), 2.2, 1.9, "g2")
	put_ell.call(15, cx + 6.0, 21.9, 1.9, 1.6, "g2")
	M.volume([5], ["g2"], PELO, 4.0, 0.0, 0.5)
	M.volume([6, 7], ["g2"], PELO, 2.6, -0.04, 0.55)
	M.volume([10], ["g2"], PELO, 3.2, 0.06, 0.5)
	M.volume([11, 12], ["g2"], PELO, 1.8, -0.14, 0.6)
	M.volume([14, 15], ["g2"], PELO, 1.8, 0.0, 0.6)
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			var dx: float = x + 0.5 - cx
			if id == 5:
				var e := Vector2(dx / 4.8, (y + 0.5 - 27.6) / 5.4).length()
				if e < 1.0:
					P.put(x, y, "white" if e < 0.55 else "cream", 5)
			if id == 10:
				var e2 := Vector2(dx / 3.6, (y + 0.5 - 14.0) / 2.3).length()
				if e2 < 1.0:
					P.put(x, y, "white" if e2 < 0.6 else "cream", 10)
			if id in [11, 12]:
				var sd := -1.0 if id == 11 else 1.0
				if y >= 8 and y <= 17 and absf(x + 0.5 - (cx + sd * 6.3)) < 0.6 and M.cname(x, y) in PELO:
					P.put(x, y, "g3", id)
			if id == 7 and y >= 34:
				P.put(x, y, "g3", 7)
	var rosto := {}
	for e in [[10, 11], [16, 17]]:
		if piscar == 1:
			rosto[Vector2i(e[0], 9)] = "g1"
			rosto[Vector2i(e[1], 9)] = "g1"
			rosto[Vector2i(e[0], 10)] = "d2"
			rosto[Vector2i(e[1], 10)] = "d2"
		else:
			rosto[Vector2i(e[0], 9)] = "d2"
			rosto[Vector2i(e[1], 9)] = "d2"
			rosto[Vector2i(e[0], 10)] = "ink"
			rosto[Vector2i(e[1], 10)] = "ink"
	for q in [[13, 12, "sk1"], [14, 12, "sk1"], [12, 14, "g0"], [15, 14, "g0"], [13, 14, "white"], [14, 14, "white"]]:
		rosto[Vector2i(q[0], q[1])] = q[2]
	for q in rosto:
		P.put(q.x, q.y, rosto[q], 10)
	var img: Image = P.finish()
	for wk in [[V(9, 13), V(7, 12)], [V(18, 13), V(20, 12)]]:
		var a: Vector2 = wk[0]
		var e: Vector2 = wk[1]
		for i in 3:
			var q := a.lerp(e, float(i) / 2.0)
			fx(img, int(round(q.x)), int(round(q.y)), "white" if i < 2 else "g3")
	var o: Image = img.duplicate()
	o.flip_x()
	return o

## Cadeira dobrável de beira de ringue (a da amostra), com a sombra no chão. x0 = canto esquerdo, fl = chão.
func cadeira_ringue(im: Image, x0: int, fl: int) -> void:
	for y in range(fl - 1, fl + 2):
		for x in range(x0 - 3, x0 + 19):
			var e := Vector2((x - x0 - 7.5) / 11.0, (y - fl) / 1.8).length()
			if e <= 1.0 and x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
				var c := im.get_pixel(x, y)
				var sh: Color = L.col("ink")
				im.set_pixel(x, y, Color(sh.r, sh.g, sh.b, maxf(c.a, 0.45)) if c.a == 0.0 else L.shade(c, -2))
	for yy in range(fl - 10, fl + 1):
		fx(im, x0 + 2, yy, "st0")
		fx(im, x0 + 13, yy, "st0")
	L.R(im, x0, fl - 27, 16, 12, "ink")
	L.R(im, x0 + 1, fl - 26, 14, 10, "r0")
	L.R(im, x0 + 1, fl - 26, 14, 1, "r1")
	L.R(im, x0 + 2, fl - 24, 12, 1, "r1")
	for yy in range(fl - 16, fl - 10):
		fx(im, x0 + 1, yy, "st1")
		fx(im, x0 + 14, yy, "st0")
	L.R(im, x0 - 1, fl - 12, 18, 4, "ink")
	L.R(im, x0, fl - 11, 16, 1, "st3")
	L.R(im, x0, fl - 10, 16, 1, "st2")
	for yy in range(fl - 8, fl + 1):
		fx(im, x0, yy, "ink")
		fx(im, x0 + 1, yy, "st2")
		fx(im, x0 + 14, yy, "st1")
		fx(im, x0 + 15, yy, "ink")
	L.R(im, x0 + 1, fl - 3, 14, 1, "st0")

## O coelho sentado na cadeira (a montagem da amostra). Devolve o quadro inteiro (cadeira + coelho + sombra).
func coelho_na_cadeira(w: int, h: int, x0: int, fl: int, coe: Image) -> Image:
	var im: Image = L.blank(w, h)
	cadeira_ringue(im, x0, fl)
	var rx := x0 + 8 - coe.get_width() / 2
	var ry := fl - 11 - 34
	for x in range(x0, x0 + 16):
		im.set_pixel(x, fl - 11, L.shade(im.get_pixel(x, fl - 11), -1))
		im.set_pixel(x, fl - 10, L.shade(im.get_pixel(x, fl - 10), -1))
	im.blend_rect(coe, Rect2i(Vector2i.ZERO, coe.get_size()), Vector2i(rx, ry))
	return im

# ================================================================================================ SEU NONATO
func build_nonato() -> Dictionary:
	var s := 1.1
	var sl := [[-0.2, -5.4, 3.8], [-0.1, -6.0, 4.4], [0.08, -5.6, 4.4], [0.3, -4.4, 3.8], [0.55, -5.2, 5.4],
		[0.75, -6.8, 6.8], [0.9, -6.8, 6.0], [1.0, -5.0, 4.4], [1.07, -3.4, 2.6]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["b1", "st2", "st3"], "hair": ["st1", "white"], "brow": "white",
		"head_side": HEAD_NONATO, "head_anchor_side": Vector2i(8, 8),
		"faces_side": M.faces_of(HEAD_NONATO, Vector2i(10, 8), Vector2i(10, 13)), "head_legend_extra": NONATO_LEG,
		"top": "none", "shirt": K_TOP,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.64, "pants_add": 1.2,
		"shoes": ["ink", "d1", "d2", "cream", "ink"], "socks": "", "shoe_maps": M.bota_box(),
		"sock_on": true, "sock_ramp": K_SOCK,
		"glove": "couro", "glove_ramp": ["br0", "br1", "br2"],
		"sl_side": sl, "shoulder": 1.18, "hip_w": 0.9, "belly": 0.1,
		"arm_r": [3.2, 2.3, 2.6, 1.8], "leg_r": [4.0, 2.8, 2.7, 1.6]}
	return P.build(o)

func nonato_hooks(p: Dictionary) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = ((ctx.top as Vector2) - hip).length()
		var knot := hip + dn * ln * 0.27 - fr * 5.0
		var down := -dn
		P.limb(26, knot, knot + down * 11.0 - fr * 2.6, 1.7, 1.3, ["r0", "r1", "r1"])
		P.limb(27, knot + fr * 0.6, knot + down * 8.0 - fr * 0.6, 1.6, 1.1, ["r0", "r1", "r2"])
		P.joint(26, 27, knot, 3.0)
		for q in [knot + down * 11.5 - fr * 2.6, knot + down * 8.5 - fr * 0.4]:
			P.put(int(q.x), int(q.y) + 1, "cream", 28)
			P.put(int(q.x) - 1, int(q.y) + 2, "g3", 28)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		var src := ["b0", "b1", "st1", "st2", "st3", "white"]
		M.volume([P.NEAR_UP, P.NEAR_FORE], src, SKIN_NON, 2.6, 0.0, 0.6)
		M.volume([P.FAR_UP, P.FAR_FORE], src, SKIN_NON, 2.6, -0.24, 0.5)
		M.volume([P.NEAR_THIGH, P.NEAR_SHIN], src, SKIN_NON, 3.0, 0.0, 0.55)
		M.volume([P.FAR_THIGH, P.FAR_SHIN], src, SKIN_NON, 3.0, -0.24, 0.5)
		M.volume([P.TORSO], src, SKIN_NON, 4.5, 0.0, 0.6)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in SKIN_NON:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 8)
			var eb: int = M.to_bg(x, y, -fr, 8)
			if t > 0.92 and t < 0.97 and ef >= 1 and ef <= 5:
				return M.shift(nm, SKIN_NON, 1)
			if t > 0.56 and t < 0.62 and ef >= 1 and ef <= 5:
				return M.shift(nm, SKIN_NON, -1)
			if t > 0.34 and t < 0.54 and ef >= 2 and ef <= 5 and fposmod(t * 42.0, 3.2) < 0.7:
				return M.shift(nm, SKIN_NON, -1)
			if t > 0.62 and t < 0.86 and ef >= 1 and ef <= 4 and hashf(x, y, 21) < 0.16:
				return "white"
			if t > 0.5 and t < 0.85 and eb == 3:
				return M.shift(nm, SKIN_NON, -1)
			return null)
		M.antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false, SKIN_NON, false)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			return "white" if (x + y) % 3 != 0 else "g3")
		M.volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, CETIM, 4.0, -0.08, 0.7)
		M.volume([P.FAR_THIGH], K_SHORTS + ["ink"], CETIM, 3.5, -0.3, 0.5)
		listra(P.NEAR_THIGH, CETIM, "white", "g3")
		listra(P.FAR_THIGH, CETIM, "g3", "g2")
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			if t < 0.19 or t > 0.37:
				return null
			var ef: int = M.to_bg(x, y, fr, 9)
			var eb: int = M.to_bg(x, y, -fr, 9)
			if t < 0.215 or t > 0.345:
				return "y0" if ef > 2 else "y1"
			if ef >= 2 and ef <= 4 and t > 0.24 and t < 0.32:
				return "y1" if ef == 3 else "y0"
			if eb >= 4 and eb <= 5 and t > 0.25 and t < 0.31:
				return "r0"
			if ef <= 1:
				return "r2"
			if eb <= 2:
				return "r0"
			return "r1" if (x * 2 + y) % 7 != 0 else "r0")
		M.volume([P.NEAR_SHIN], K_SOCK, BOTA, 2.5, 0.0, 0.55)
		M.volume([P.FAR_SHIN], K_SOCK, BOTA, 2.5, -0.15, 0.5)
		for id in [P.NEAR_SHIN, P.FAR_SHIN]:
			var dobra := []
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) != id or not M.cname(x, y) in BOTA:
						continue
					if not M.cname(x, y - 2) in BOTA or M.idat(x, y - 2) != id:
						dobra.append(Vector2i(x, y))
			for q in dobra:
				P.put(q.x, q.y, (("white" if (q.x + q.y) % 3 != 0 else "g3") if id == P.NEAR_SHIN else "g2"), id)
		var hf: Vector2 = ctx.hf
		var elf: Vector2 = ctx.elf
		var d := (hf - elf).normalized()
		var cuff := hf - d * 4.2
		for q in [V(0, 0), V(1, 0), V(0, 1), V(1, 2), V(1, 3)]:
			P.put(int(cuff.x + q.x), int(cuff.y + q.y), "cream" if q.y < 2 else "g3", 63)
		M.juntas_grossas(4.0)
	return p

## Fantasma (o da amostra, com o brilho em degraus): contorno translúcido em 2 azuis (o lado da luz mais claro) e o halo
## frio. g = 0 sólido .. 1 brilhante (1 tom acima, meio transparente, os pés somem um pouco, halo maior). ph = fase do
## pontilhado do halo (o brilho "respira" no loop). A imagem entra JÁ virada para a esquerda (luz de cima/esquerda).
func fantasma(src: Image, g: float, ph := 0) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var im: Image = src.duplicate()
	var ink: Color = L.col("ink")
	var gl := clampf(g, 0.0, 1.0)
	var solid := func(x: int, y: int) -> bool:
		return x >= 0 and y >= 0 and x < w and y < h and src.get_pixel(x, y).a > 0.0
	var bot := 0
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				bot = maxi(bot, y)
	for y in h:
		for x in w:
			var c := src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var borda := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not solid.call(x + d.x, y + d.y):
					borda = true
			if borda and c == ink:
				var lit: bool = not solid.call(x - 1, y) or not solid.call(x, y - 1)
				im.set_pixel(x, y, L.col("b2" if lit else "b1"))
			elif gl >= 0.5:
				im.set_pixel(x, y, L.shade(c, 1))
			if gl > 0.01:
				var p2 := im.get_pixel(x, y)
				var fade := 0.72 - 0.25 * clampf(float(y - (bot - 21)) / 22.0, 0.0, 1.0)
				im.set_pixel(x, y, Color(p2.r, p2.g, p2.b, lerpf(1.0, fade, gl)))
	var r0 := [0.42, 0.2, 0.08, 0.0]
	var r1 := [0.62, 0.36, 0.18, 0.08]
	var rings := []
	for k in 4:
		rings.append(lerpf(r0[k], r1[k], gl))
	var dist := PackedInt32Array()
	dist.resize(w * h)
	dist.fill(99)
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				dist[y * w + x] = 0
	for k in rings.size():
		for y in h:
			for x in w:
				if dist[y * w + x] != 99:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var qx: int = x + d.x
					var qy: int = y + d.y
					if qx >= 0 and qy >= 0 and qx < w and qy < h and dist[qy * w + qx] == k:
						dist[y * w + x] = k + 1
						break
	for y in h:
		for x in w:
			var dd: int = dist[y * w + x]
			if dd >= 1 and dd <= rings.size():
				var a: float = rings[dd - 1]
				if a < 0.02:
					continue
				if M.bayer(x + ph, y + ph * 2) > 0.85 and dd > 1:
					a *= 0.5
				var cc: Color = L.col("b3" if dd == 1 else "b2")
				im.set_pixel(x, y, Color(cc.r, cc.g, cc.b, a))
	return im

## O soco ATRAVESSA: as linhas do corpo em volta da altura do contato ondulam (deslocam 1 a `amp` px, ida e volta) e um
## anel frio passa pelo peito. Imagem já virada para a esquerda.
func atravessa(src: Image, amp: float, wy: float) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var o: Image = L.blank(w, h)
	var cy := float(_gpiv.y) + wy
	for y in h:
		var dy := float(y) - cy
		var fall := exp(-dy * dy / 90.0)
		var sh := int(round(amp * fall * sin(float(y) * 0.9 + amp)))
		for x in w:
			var sx := x - sh
			if sx < 0 or sx >= w:
				continue
			var c := src.get_pixel(sx, y)
			if c.a > 0.0:
				o.set_pixel(x, y, c)
	# anel do soco passando (elipse vertical, b3/white, aberto atrás)
	var bb := Rect2i(w, h, 0, 0)
	var x0 := w
	var x1 := 0
	for x in w:
		if o.get_pixel(x, int(cy)).a > 0.5:
			x0 = mini(x0, x)
			x1 = maxi(x1, x)
	if x1 > x0:
		var cx := float(x0 + x1) * 0.5
		var rx := 2.0 + amp * 0.7
		var ry := 4.0 + amp * 1.6
		for k in 40:
			var a := TAU * float(k) / 40.0
			var px := int(round(cx + cos(a) * rx))
			var py := int(round(cy + sin(a) * ry))
			if px < 0 or py < 0 or px >= w or py >= h:
				continue
			var c2 := "white" if sin(a) < -0.3 else "b3"
			var cc: Color = L.col(c2)
			o.set_pixel(px, py, Color(cc.r, cc.g, cc.b, 0.85))
	return o

## Faíscas frias caindo (o brilho apagando). Imagem já virada para a esquerda.
func faiscas(o: Image, k: float) -> void:
	var w := o.get_width()
	var h := o.get_height()
	var n := 0
	for y in range(0, h, 3):
		for x in range(0, w, 3):
			if o.get_pixel(x, y).a > 0.5 and hashf(x, y, 77 + _i) < 0.09 * k:
				n += 1
				var sx := x + int(hashf(x, y, 5) * 6.0) - 3
				var sy := y + 2 + int(hashf(x, y, 9) * 6.0)
				if sx >= 0 and sy >= 0 and sx < w and sy + 1 < h and o.get_pixel(sx, sy).a == 0.0:
					var c: Color = L.col("white")
					o.set_pixel(sx, sy, c)
					var c2: Color = L.col("b3")
					o.set_pixel(sx, sy + 1, Color(c2.r, c2.g, c2.b, 0.6))
