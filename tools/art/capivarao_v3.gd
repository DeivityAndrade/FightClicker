extends RefCounted
## Busto do Capivarão v3 (Artista de Personagens, fase 10a). Substitui o busto "bloco" da v1.
## Pintado por VOLUME: cada parte (cabeça de espuma, pescoço, camisa, braços, boné) é uma forma 3D simples
## (superelipse com altura) que recebe luz da frente-esquerda-de-cima e é quantizada na rampa da paleta de 45
## (sem alfa parcial). Por cima, os detalhes autorais em coordenadas da cabeça: olho de botão, costura, remendo,
## narinas, a fresta da boca (onde aparece o olho de verdade), suor, panfleto e copo.
## Contorno só na silhueta; entre partes, sombra de contato e a cor mais escura da própria rampa.
## Uso: var V = load(".../capivarao_v3.gd").new(L); V.frames() -> 5 Images 64x64; V.backdrop() -> 72x72.

var L
const W := 64
const H := 64
const LIGHT := Vector3(-0.55, -0.72, 0.62)

const RAMP := {
	"fur": ["br0", "br1", "br2", "br3", "y0"],
	"white": ["g2", "g3", "g3", "cream", "white"],
	"red": ["r0", "r0", "r1", "r2", "r3"],
	"cap": ["br1", "br2", "y0", "y1", "y2"],
	"capd": ["br0", "br1", "br2", "y0", "y1"],
	"grey": ["d2", "g0", "g1", "g2", "g3"],
	"ear": ["br0", "br0", "br1", "br1", "br2"],
	"paper": ["g2", "g3", "cream", "white", "white"],
	"cup": ["g1", "g2", "g3", "white", "white"],
	"pad": ["br0", "br0", "br1", "br1", "br2"],
}

# camadas do quadro
var rp := []    # nome da rampa ("" = vazio, "#" = cor fixa)
var lv := []    # nível 0..4 na rampa
var fx := []    # cor fixa
var ow := []    # dono (id da parte)
var nid := 0

func _init(lib) -> void:
	L = lib

# ------------------------------------------------------------------ util
func clear() -> void:
	rp = []
	lv = []
	fx = []
	ow = []
	rp.resize(W * H)
	lv.resize(W * H)
	fx.resize(W * H)
	ow.resize(W * H)
	for i in W * H:
		rp[i] = ""
		lv[i] = 0
		fx[i] = ""
		ow[i] = -1
	nid = 0

func bay(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0 - 0.5

## altura de uma superelipse (0 fora); d em [0,1] -> cúpula
func se(dx: float, dy: float, a: float, b: float, p: float, depth: float) -> float:
	var d := pow(pow(absf(dx / a), p) + pow(absf(dy / b), p), 1.0 / p)
	if d >= 1.0:
		return 0.0
	return depth * sqrt(1.0 - d * d)

func smax(a: float, b: float, k := 2.5) -> float:
	if a <= 0.0:
		return b
	if b <= 0.0:
		return a
	var h := clampf(0.5 + 0.5 * (a - b) / k, 0.0, 1.0)
	return lerpf(b, a, h) + k * h * (1.0 - h) * 0.5

func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> Array:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return [(p - (a + ab * t)).length(), t]

## IK de 2 ossos: cotovelo entre ombro s e mão h, ossos l1/l2, lado da dobra sg (+1/-1)
func ik(s: Vector2, h: Vector2, l1: float, l2: float, sg: float) -> Vector2:
	var d := clampf((h - s).length(), 0.5, l1 + l2 - 0.01)
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var hh := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var dir := (h - s).normalized()
	var m := s + dir * a
	return m + Vector2(-dir.y, dir.x) * hh * sg

## Pinta uma parte. fn(x+0.5, y+0.5) -> [altura, rampa, nível_extra, cor_fixa]
func part(fn: Callable, box: Rect2i, edge := true) -> void:
	var id := nid
	nid += 1
	var hs := {}
	for y in range(box.position.y - 1, box.end.y + 1):
		for x in range(box.position.x - 1, box.end.x + 1):
			var r: Array = fn.call(x + 0.5, y + 0.5)
			if r[0] > 0.0:
				hs[Vector2i(x, y)] = r
	# sombra de contato: o que já estava embaixo, logo abaixo/à direita da parte nova, escurece
	var dk := {}
	for k in hs:
		var q: Vector2i = k
		for d in [Vector2i(1, 1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, 2), Vector2i(1, 2)]:
			var t: Vector2i = q + d
			if hs.has(t) or t.x < 0 or t.y < 0 or t.x >= W or t.y >= H:
				continue
			var i := t.y * W + t.x
			if rp[i] != "" and rp[i] != "#" and not dk.has(t):
				dk[t] = true
				lv[i] = maxi(0, lv[i] - (1 if d.y == 2 else 2))
	for k in hs:
		var q: Vector2i = k
		if q.x < 0 or q.y < 0 or q.x >= W or q.y >= H:
			continue
		var r: Array = hs[q]
		var i := q.y * W + q.x
		if str(r[3]) != "":
			rp[i] = "#"
			fx[i] = r[3]
			ow[i] = id
			continue
		var hx0: float = (fn.call(q.x, q.y + 0.5) as Array)[0]
		var hx1: float = (fn.call(q.x + 1.0, q.y + 0.5) as Array)[0]
		var hy0: float = (fn.call(q.x + 0.5, q.y) as Array)[0]
		var hy1: float = (fn.call(q.x + 0.5, q.y + 1.0) as Array)[0]
		var n := Vector3(-(hx1 - hx0), -(hy1 - hy0), 1.0).normalized()
		var lam := n.dot(LIGHT.normalized())
		var v := clampf((lam + 0.15) / 1.1, 0.0, 1.0) * 4.0 + bay(q.x, q.y) * 0.2
		var lvl := clampi(int(round(v)) + int(r[2]), 0, 4)
		# borda da parte sobre outra parte: a cor mais escura da própria rampa (nada de contorno preto)
		if edge:
			for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var t: Vector2i = q + d
				if hs.has(t) or t.x < 0 or t.y < 0 or t.x >= W or t.y >= H:
					continue
				var j := t.y * W + t.x
				if rp[j] != "":
					lvl = mini(lvl, 0 if (d.y == 1 or d.x == 1) else 1)
		rp[i] = str(r[1])
		lv[i] = lvl
		ow[i] = id

func fixed(x: int, y: int, c: String) -> void:
	if x < 0 or y < 0 or x >= W or y >= H:
		return
	var i := y * W + x
	rp[i] = "#"
	fx[i] = c
	ow[i] = 999

func pmap(x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var s: String = rows[j]
		for i in s.length():
			if leg.has(s[i]):
				fixed(x + i, y + j, leg[s[i]])

func to_image() -> Image:
	# limpeza: pixel isolado (os 4 vizinhos da mesma rampa num outro nível) vira o nível dos vizinhos
	var lv2 := lv.duplicate()
	for y in range(1, H - 1):
		for x in range(1, W - 1):
			var i := y * W + x
			if rp[i] == "" or rp[i] == "#":
				continue
			var nb := [i - 1, i + 1, i - W, i + W]
			var same := true
			var l0: int = lv[nb[0]]
			for j in nb:
				if rp[j] != rp[i] or lv[j] != l0:
					same = false
			if same and l0 != lv[i]:
				lv2[i] = l0
	lv = lv2
	# luz de recorte: borda de cima/esquerda da silhueta clareia, borda de baixo/direita escurece
	var lv3 := lv.duplicate()
	for y in range(1, H - 1):
		for x in range(1, W - 1):
			var i := y * W + x
			if rp[i] == "" or rp[i] == "#":
				continue
			var up: bool = rp[i - W] == ""
			var lf: bool = rp[i - 1] == ""
			var dn: bool = rp[i + W] == ""
			var rt: bool = rp[i + 1] == ""
			if (up or lf) and lv[i] >= 2:
				lv3[i] = mini(4, lv[i] + 1)
			elif (dn or rt) and not (up or lf):
				lv3[i] = maxi(0, lv[i] - 1)
	lv = lv3
	var im: Image = L.blank(W, H)
	for y in H:
		for x in W:
			var i := y * W + x
			if rp[i] == "":
				continue
			var c: String = fx[i] if rp[i] == "#" else (RAMP[rp[i]] as Array)[lv[i]]
			L.P(im, x, y, c)
	# contorno só na silhueta
	var out: Image = im.duplicate()
	for y in H:
		for x in W:
			if im.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var t: Vector2i = Vector2i(x, y) + d
				if t.x >= 0 and t.y >= 0 and t.x < W and t.y < H and im.get_pixel(t.x, t.y).a > 0.0:
					L.P(out, x, y, "ink")
					break
	return out

# ------------------------------------------------------------------ cabeça de espuma (vista 3/4, olhando à esquerda)
## pose: c (centro), a (giro rad), eye ("none", "glint", "wide", "up", "closed"), gap (altura da fresta)
func head_local(u: float, v: float, pz: Dictionary) -> Array:
	var cran := se(u - 5.0, v + 1.5, 12.5, 10.5, 3.0, 10.0)
	var snout := se(u + 9.0, v - 0.5, 10.5, 9.0, 3.2, 9.0)
	var jowl := se(u + 1.0, v - 5.5, 10.0, 5.0, 2.6, 7.5)
	var h := smax(smax(cran, snout, 3.0), jowl, 3.0)
	if h > 0.0:
		h += se(u - 2.0, v + 5.2, 4.6, 4.0, 2.0, 1.6)        # o olho fica num calombo (capivara de olho alto)
		h += se(u + 9.5, v - 4.5, 6.0, 3.0, 2.0, 1.0)        # bochecha do focinho
		h += se(u + 11.0, v + 4.0, 7.0, 2.0, 2.0, 0.8)       # cana do nariz
	if h <= 0.0:
		return [0.0, "", 0, ""]
	var ex := 0
	var fixc := ""
	# fresta da boca: corte escuro na frente de baixo do focinho, cantos caídos (melancólico)
	var gap: float = pz.get("gap", 2.0)
	var mv := 5.6 + 0.045 * (u + 12.5) * (u + 12.5)
	if u > -18.6 and u < -6.5 and v > mv - gap and v <= mv:
		fixc = "d1" if v > mv - gap + 1.0 else "ink"
		var eye: String = pz.get("eye", "none")
		var eu := u + 13.5
		var ev := v - (mv - gap * 0.5)
		if eye == "glint" and absf(eu) < 0.6 and absf(ev) < 0.6:
			fixc = "g0"
		elif eye == "wide":
			if absf(eu) < 2.3 and absf(ev) < 1.6:
				fixc = "white"
				if absf(eu - 0.6) < 0.8 and absf(ev) < 1.1:
					fixc = "ink"
		elif eye == "up":
			if absf(eu) < 1.6 and absf(ev) < 0.9:
				fixc = "cream"
				if absf(eu + 0.6) < 0.6 and ev < 0.1:
					fixc = "ink"
		elif eye == "closed":
			if absf(eu) < 1.6 and absf(ev - 0.2) < 0.5:
				fixc = "g2"
	elif u > -18.0 and u < -7.0 and v > mv and v < mv + 1.0:
		ex = 1   # lábio de baixo pega luz
	elif u > -18.6 and u < -6.5 and v > mv - gap - 1.0 and v <= mv - gap:
		ex = -1  # sombra do lábio de cima
	# narinas na ponta de cima do focinho
	for nn in [Vector2(-18.0, -1.5), Vector2(-15.2, -3.6)]:
		var dn: Vector2 = Vector2(u, v) - nn
		if absf(dn.x + dn.y * 0.6) < 0.7 and absf(dn.y) < 1.0:
			fixc = "br0"
	# olho de botão (alto e para trás, como capivara)
	var be := Vector2(u - 2.0, v + 4.5)
	var bd := be.length()
	if bd < 2.9:
		fixc = "d2" if bd > 1.8 else "d1"
		if bd <= 1.8 and absi(int(round(be.x))) == absi(int(round(be.y))) and absf(be.x) > 0.4:
			fixc = "cream"
		if bd > 1.8 and be.x < -0.5 and be.y < -0.5:
			fixc = "g1"
	elif bd < 3.6 and be.y > 0.0:
		ex = -1  # o botão afunda a espuma
	# costura entre focinho e crânio, com pontos claros
	var su := -2.5 - 0.22 * v
	if v > -9.0 and v < 7.5 and absf(u - su) < 0.55 and bd > 3.6:
		ex = -1
		if posmod(int(round(v)), 3) == 0:
			fixc = "cream"
	# remendo cinza costurado atrás do olho
	if u > 9.0 and u < 14.5 and v > -3.5 and v < 1.5:
		var onb := u < 10.0 or u > 13.5 or v < -2.5 or v > 0.5
		if onb and posmod(int(round(u + v)), 2) == 0:
			fixc = "cream"
		else:
			return [h, "grey", 0 if onb else 1, ""]
	return [h, "fur", ex, fixc]

func rot(p: Vector2, c: Vector2, a: float) -> Vector2:
	return (p - c).rotated(-a)

func head_part(pz: Dictionary) -> void:
	var c: Vector2 = pz["c"]
	var a: float = pz.get("a", 0.0)
	# orelha de trás (atrás da cabeça)
	part(func(x: float, y: float) -> Array:
		var q := rot(Vector2(x, y), c, a) / float(pz.get("s", 1.0))
		var h := se(q.x - 13.0, q.y + 10.0 - pz.get("ear", 0.0), 3.0, 3.6, 2.0, 3.0)
		return [h, "ear", 0, ""], Rect2i(int(c.x) - 4, int(c.y) - 22, 32, 18))
	part(func(x: float, y: float) -> Array:
		var q := rot(Vector2(x, y), c, a) / float(pz.get("s", 1.0))
		var r := head_local(q.x, q.y, pz)
		r[0] = float(r[0]) * float(pz.get("s", 1.0))
		return r, Rect2i(int(c.x) - 28, int(c.y) - 20, 54, 38))
	# orelha da frente: redonda, com o miolo escuro
	part(func(x: float, y: float) -> Array:
		var q := rot(Vector2(x, y), c, a) / float(pz.get("s", 1.0))
		var e := Vector2(q.x - 6.5, q.y + 11.5 - pz.get("ear", 0.0))
		var h := se(e.x, e.y, 3.2, 3.5, 2.0, 4.0)
		var inner := se(e.x + 0.5, e.y + 0.3, 1.3, 1.8, 2.0, 1.0)
		if inner > 0.0:
			return [h, "ear", 0, ""]
		return [h, "fur", 0, ""], Rect2i(int(c.x) - 18, int(c.y) - 24, 36, 18))

## boné de entregador amarelo, empoleirado no alto da cabeça (aba para a frente)
func cap_part(pz: Dictionary, lift := 0.0, tilt := 0.0) -> void:
	var c: Vector2 = pz["c"]
	var a: float = pz.get("a", 0.0) + tilt
	var cc := c + (Vector2(4.0, -12.2) * float(pz.get("s", 1.0)) + Vector2(0.0, -lift)).rotated(pz.get("a", 0.0))
	# aba (embaixo, mais escura)
	part(func(x: float, y: float) -> Array:
		var q := rot(Vector2(x, y), cc, a)
		var h := se(q.x + 8.5, q.y - 0.9, 6.5, 1.6, 2.0, 1.5)
		if h > 0.0 and q.y < -0.3:
			return [h, "capd", 1, ""]
		return [h, "capd", 0, ""], Rect2i(int(cc.x) - 16, int(cc.y) - 8, 30, 14))
	part(func(x: float, y: float) -> Array:
		var q := rot(Vector2(x, y), cc, a)
		if q.y > 1.6:
			return [0.0, "", 0, ""]
		var h := se(q.x, q.y - 1.6, 7.2, 5.6, 2.2, 6.0)
		if h <= 0.0:
			return [0.0, "", 0, ""]
		if q.y > 0.6:
			return [h, "capd", 0, ""]  # faixa de baixo
		if q.x > -3.5 and q.x < -0.5 and q.y > -3.0 and q.y < -1.0:
			return [h, "cap", 0, "white"]  # etiqueta da entrega
		if absf(q.x - 0.4) < 0.6 and q.y < -3.4:
			return [h, "cap", 0, "br3"]  # gomo
		return [h, "cap", 0, ""], Rect2i(int(cc.x) - 10, int(cc.y) - 10, 22, 16))
	var top := cc + Vector2(0.4, -3.8).rotated(a)
	fixed(int(top.x), int(top.y), "y1")

# ------------------------------------------------------------------ corpo
func shirt_mat(x: float, y: float, cx: float, top: float, wet: Array, back: bool) -> Array:
	var u := (x - cx) / 24.0
	var s := y - top - 3.2 * (1.0 - u * u)
	var red := posmod(int(floor(s)), 5) >= 3
	var ramp := "red" if red else "white"
	var ex := 0
	for w in wet:
		var d := Vector2((x - w.x) / w.z, (y - w.y) / w.w).length()
		var wob := 0.25 * sin(x * 1.7 + y * 0.9)
		if d < 1.0 + wob:
			ex = mini(ex, -1)
	return [ramp, ex]

func torso_part(o: Vector2, back: bool) -> void:
	var cx := 34.0 + o.x
	var top := 33.0 + o.y
	var wet := [Vector4(cx - 2.0, top + 10.0, 4.5, 7.0), Vector4(cx - 14.0, top + 14.0, 3.5, 5.0),
		Vector4(cx + 14.0, top + 13.0, 3.5, 5.5)]
	if back:
		wet = [Vector4(cx, top + 9.0, 7.0, 5.0), Vector4(cx - 3.0, top + 17.0, 4.0, 6.0)]
	part(func(x: float, y: float) -> Array:
		var h := se(x - cx, y - (top + 26.0), 21.0, 26.0, 2.0, 13.0)
		var sh := smax(se(x - (cx - 14.5), y - (top + 10.0), 6.0, 5.5, 2.0, 7.0),
			se(x - (cx + 14.5), y - (top + 10.0), 6.0, 5.5, 2.0, 7.0), 2.0)
		h = smax(h, sh, 3.0)
		if h <= 0.0:
			return [0.0, "", 0, ""]
		# gola em V vermelha
		var gx := x - (cx - 2.0)
		var gy := y - top
		if gy < 7.0 - absf(gx) * 0.9 and gy > 4.5 - absf(gx) * 0.9 and absf(gx) < 8.0 and not back:
			return [h, "red", 1, ""]
		if back and gy < 3.5 and absf(gx) < 9.0 - gy:
			return [h, "red", 1, ""]
		var m := shirt_mat(x, y, cx, top, wet, back)
		var ex: int = m[1]
		# dobras: caimento do pano saindo da axila
		for sd in [-1.0, 1.0]:
			var fxp: float = cx + sd * (13.0 - (y - top - 12.0) * 0.35)
			if y > top + 12.0 and y < top + 24.0 and absf(x - fxp) < 0.6:
				ex -= 1
		# número 10 nas costas
		if back and y > top + 9.0 and y < top + 22.0 and x > cx - 7.0 and x < cx + 7.0:
			var nx := int(floor(x - (cx - 5.0)))
			var ny := int(floor(y - (top + 11.0)))
			if nx < 0 or ny < 0 or nx >= 9 or ny >= 10:
				return [h, "white", ex, ""]  # painel liso do número
			var dig := [".#..####.", "##..#..#.", ".#..#..#.", ".#..#..#.", ".#..#..#.", ".#..#..#.", ".#..#..#.", ".#..#..#.",
				".#..#..#.", "###.####."]
			if ny < dig.size() and nx < 9 and (dig[ny] as String)[nx] == "#":
				return [h, "red", ex + 1, ""]
			return [h, "white", ex, ""]
		return [h, m[0], ex, ""], Rect2i(int(cx) - 26, int(top) - 2, 54, 30))

func neck_part(o: Vector2, w := 7.0) -> void:
	var c := Vector2(32.0, 32.0) + o
	part(func(x: float, y: float) -> Array:
		return [se(x - c.x, y - c.y, w, 3.2, 2.0, 4.0), "fur", -1, ""], Rect2i(int(c.x) - 9, int(c.y) - 6, 20, 12))

func pocket(o: Vector2) -> void:
	## bolso no peito com o panfleto dobrado saindo (o bico de entregador)
	var x := 38 + int(o.x)
	var y := 47 + int(o.y)
	# panfleto amarelo dobrado saindo torto do bolso
	pmap(x, y - 5, [
		"...#.",
		"..#Y#",
		".#YYb#",
		"#YbYY#",
		"#yYYy#",
	], {"#": "br1", "Y": "y1", "y": "y0", "b": "br2"})
	# boca do bolso: costura escura por cima das listras
	for i in 7:
		fixed(x - 1 + i, y, "r0")

func arm_part(s: Vector2, hnd: Vector2, sg: float, paw := "rest", l1 := 12.5, l2 := 12.0, elbow = null) -> void:
	var e: Vector2 = ik(s, hnd, l1, l2, sg) if elbow == null else elbow
	if elbow != null:
		l1 = (e - s).length()
	part(func(x: float, y: float) -> Array:
		var p := Vector2(x, y)
		var d1: Array = seg_dist(p, s, e)
		var d2: Array = seg_dist(p, e, hnd)
		var sleeve_end := 0.62
		var rs := 4.2 + 1.0 * float(d1[1])   # a manga alarga para baixo (caimento)
		var hsl := 0.0
		if float(d1[1]) < sleeve_end:
			hsl = sqrt(maxf(rs * rs - float(d1[0]) * float(d1[0]), 0.0)) if float(d1[0]) < rs else 0.0
		var rf := 3.6
		var hf := 0.0
		var dmin := minf(float(d2[0]), float(d1[0]) if float(d1[1]) >= sleeve_end - 0.15 else 99.0)
		if dmin < rf:
			hf = sqrt(rf * rf - dmin * dmin)
		if hsl > 0.0 and hsl >= hf * 0.8:
			var along := float(d1[1]) * l1
			var red := posmod(int(floor(along + 0.5)), 5) >= 3
			var ex := 0
			if float(d1[1]) > sleeve_end - 0.1:
				ex = -2  # boca da manga
			return [hsl + 1.0, "red" if red else "white", ex, ""]
		if hf > 0.0:
			return [hf, "fur", 0, ""]
		return [0.0, "", 0, ""], Rect2i(int(minf(minf(s.x, e.x), hnd.x)) - 8, int(minf(minf(s.y, e.y), hnd.y)) - 8,
		int(absf(maxf(maxf(s.x, e.x), hnd.x) - minf(minf(s.x, e.x), hnd.x))) + 17,
		int(absf(maxf(maxf(s.y, e.y), hnd.y) - minf(minf(s.y, e.y), hnd.y))) + 17))
	paw_part(hnd, (hnd - e).normalized(), paw)

func paw_part(c: Vector2, dir: Vector2, kind: String) -> void:
	var r := 4.3 if kind != "open" else 4.8
	var cc := c + dir * 1.5
	part(func(x: float, y: float) -> Array:
		var p := Vector2(x, y) - cc
		var h := se(p.x, p.y, r, r * 0.92, 2.2, 4.5)
		if kind == "open":
			for k in [-0.9, 0.0, 0.9]:
				var tip := dir.rotated(k) * (r + 1.2)
				h = smax(h, se(p.x - tip.x, p.y - tip.y, 1.6, 1.6, 2.0, 2.0), 1.0)
		if h <= 0.0:
			return [0.0, "", 0, ""]
		# dedos: dois sulcos na ponta da pata
		var pr := p.dot(dir)
		var lat := p.dot(Vector2(-dir.y, dir.x))
		if pr > 0.8 and (absf(lat - 1.4) < 0.45 or absf(lat + 1.4) < 0.45):
			return [h, "fur", -2, ""]
		return [h, "fur", 0, ""], Rect2i(int(cc.x) - 8, int(cc.y) - 8, 17, 17))

func drop(x: int, y: int) -> void:
	pmap(x, y, [".W.", "WBb", "Bbb", ".b."], {"W": "white", "B": "b3", "b": "b2"})

# ------------------------------------------------------------------ quadros
func frames() -> Array:
	var out := []
	for k in 5:
		out.append(frame(k))
	return out

func frame(k: int) -> Image:
	clear()
	match k:
		0:  # NORMAL: ombro caído, cabeça baixa, patas juntas na frente da barriga (tímido, gentil)
			var o := Vector2(0, 1)
			var hz := {"c": Vector2(26.0, 24.0), "s": 1.12, "a": 0.08, "eye": "glint", "gap": 1.6}
			torso_part(o, false)
			pocket(o)
			neck_part(o)
			head_part(hz)
			cap_part(hz)
			arm_part(Vector2(51, 43) + o, Vector2(53, 65), -1.0)
			arm_part(Vector2(17, 43) + o, Vector2(14, 65), 1.0)
			drop(47, 16)
		1:  # SUSTO: pula, cabeça para trás, olho de verdade arregalado na fresta, patas abertas, boné voa
			var o := Vector2(0, -1)
			var hz := {"c": Vector2(27.0, 22.0), "s": 1.12, "a": -0.14, "eye": "wide", "gap": 3.6, "ear": 1.5}
			arm_part(Vector2(51, 43) + o, Vector2(58, 25), 1.0, "open")
			torso_part(o, false)
			pocket(o)
			neck_part(o, 6.0)
			head_part(hz)
			cap_part(hz, 4.0, -0.3)
			arm_part(Vector2(17, 43) + o, Vector2(6, 27), -1.0, "open")
			for q in [[24, 1], [28, 0], [32, 1]]:
				fixed(q[0], q[1], "white")
			drop(46, 6)
			drop(1, 12)
			drop(56, 4)
		2:  # BEBENDO: copo com canudo enfiado na fresta, as duas patas no copo, cabeça inclinada para o copo
			var o := Vector2(0, 1)
			var hz := {"c": Vector2(27.0, 24.0), "s": 1.12, "a": 0.14, "eye": "closed", "gap": 2.2}
			torso_part(o, false)
			pocket(o)
			neck_part(o)
			head_part(hz)
			cap_part(hz)
			arm_part(Vector2(51, 43) + o, Vector2(53, 65), -1.0)
			arm_part(Vector2(17, 43) + o, Vector2(13, 45), 1.0, "rest", 12.5, 12.0, Vector2(16, 57))
			cup(7, 33, hz)
			paw_part(Vector2(12, 43), Vector2(0.3, -1.0).normalized(), "rest")
			fixed(8, 36, "white")
			fixed(15, 35, "b3")
		3:  # PENSANDO: cabeça de lado, pata coçando o queixo, braço cruzado na barriga, olho olhando para cima
			var o := Vector2(0, 1)
			var hz := {"c": Vector2(27.0, 23.5), "s": 1.12, "a": -0.2, "eye": "up", "gap": 2.4, "ear": 0.5}
			torso_part(o, false)
			pocket(o)
			neck_part(o)
			arm_part(Vector2(51, 43) + o, Vector2(27, 56), 1.0, "rest", 13.0, 14.0)
			head_part(hz)
			cap_part(hz)
			arm_part(Vector2(17, 43) + o, Vector2(15, 31), 1.0)
			for bb in [[49, 11, 1.0], [53, 7, 1.6], [58, 3, 2.3]]:
				bubble(bb[0], bb[1], bb[2])
		4:  # DE COSTAS: cabeça redonda por trás, zíper emperrado na nuca (puxador torto preso num fiapo), ombros caídos
			var o := Vector2(0, 2)
			torso_part(o, true)
			neck_part(o, 8.0)
			back_head(Vector2(32.0, 23.5))
			arm_part(Vector2(49, 44) + o, Vector2(52, 66), -1.0)
			arm_part(Vector2(17, 44) + o, Vector2(14, 66), 1.0)
			drop(50, 12)
	return to_image()

func bubble(x: int, y: int, r: float) -> void:
	for yy in range(y - 3, y + 4):
		for xx in range(x - 3, x + 4):
			var d := Vector2(xx + 0.5 - x, yy + 0.5 - y).length()
			if d < r + 0.4:
				fixed(xx, yy, "white" if (xx - x) + (yy - y) < 0 else "cream")

func cup(x: int, y: int, hz: Dictionary) -> void:
	## copo de papel com listra vermelha e canudo listrado até a fresta da boca
	var mouth: Vector2 = hz["c"] + (Vector2(-12.0, 5.0) * float(hz.get("s", 1.0))).rotated(hz.get("a", 0.0))
	var top := Vector2(x + 3, y)
	var n := int(ceil((top - mouth).length()))
	for i in n + 1:
		var p := top.lerp(mouth, float(i) / float(n))
		fixed(int(p.x), int(p.y), "r2" if (i / 2) % 2 == 0 else "white")
		fixed(int(p.x) + 1, int(p.y), "ink")
	part(func(px: float, py: float) -> Array:
		var lx := px - x
		var ly := py - y
		if ly < 0.0 or ly > 9.0:
			return [0.0, "", 0, ""]
		var hw := 3.6 - ly * 0.12
		if absf(lx - 3.0) > hw:
			return [0.0, "", 0, ""]
		var h := 2.0 + sqrt(maxf(hw * hw - (lx - 3.0) * (lx - 3.0), 0.0))
		if ly < 1.0:
			return [h, "cup", 1, ""]
		if ly > 3.0 and ly < 5.0:
			return [h, "red", 0, ""]
		return [h, "cup", 0, ""], Rect2i(x - 2, y - 1, 12, 12))

func back_head(c: Vector2) -> void:
	## cabeça vista de trás: crânio largo e redondo, duas orelhas, boné virado, zíper emperrado na nuca
	for sx in [-1.0, 1.0]:
		part(func(x: float, y: float) -> Array:
			var e := Vector2(x - (c.x + sx * 10.0), y - (c.y - 11.0))
			var h := se(e.x, e.y, 3.4, 3.8, 2.0, 4.0)
			return [h, "fur", 0 if sx < 0 else -1, ""], Rect2i(int(c.x + sx * 10.0) - 5, int(c.y) - 17, 11, 11))
	part(func(x: float, y: float) -> Array:
		var dx := x - c.x
		var dy := y - c.y
		var h := smax(se(dx, dy + 0.5, 15.0, 12.0, 2.6, 11.0), se(dx, dy - 7.0, 11.0, 6.0, 2.2, 8.0), 3.0)
		if h <= 0.0:
			return [0.0, "", 0, ""]
		# zíper: dentes alternados no meio, da nuca para baixo
		if absf(dx) < 1.5 and dy > -4.0:
			var tooth := posmod(int(floor(dy)), 2) == 0
			if absf(dx) < 0.5:
				return [h, "fur", 0, "st1"]
			return [h, "fur", 0, "st3" if tooth == (dx < 0.0) else "st2"]
		if absf(dx) < 2.5 and dy > -4.0:
			return [h, "fur", -1, ""]
		# emenda de costura em volta da cabeça
		if absf(dy + 2.0 - dx * dx * 0.02) < 0.5 and absf(dx) > 3.0:
			return [h, "fur", -1, "cream" if posmod(int(round(dx)), 3) == 0 else ""]
		return [h, "fur", 0, ""], Rect2i(int(c.x) - 17, int(c.y) - 15, 36, 32))
	# puxador do zíper torto, preso num fiapo de pano da camisa
	pmap(int(c.x) - 1, int(c.y) - 6, [
		".##.",
		"#YY#",
		"#Yy#",
		".#y#",
		"..##",
	], {"#": "ink", "Y": "y1", "y": "y0"})
	pmap(int(c.x) + 2, int(c.y) - 4, ["rW", ".r"], {"r": "r2", "W": "white"})
	# boné virado para trás (a fivela aparece)
	var cc := c + Vector2(0.0, -13.0)
	part(func(x: float, y: float) -> Array:
		var dx := x - cc.x
		var dy := y - cc.y
		if dy > 1.8:
			return [0.0, "", 0, ""]
		var h := se(dx, dy - 1.8, 7.5, 5.8, 2.2, 6.0)
		if h <= 0.0:
			return [0.0, "", 0, ""]
		if dy > -0.4 and absf(dx) < 3.0:
			return [h, "capd", 0, "d1" if dy > 0.6 else ""]
		if dy > 0.8:
			return [h, "capd", 0, ""]
		return [h, "cap", 0, ""], Rect2i(int(cc.x) - 10, int(cc.y) - 9, 21, 13))
	fixed(int(cc.x), int(cc.y) + 1, "st3")
	fixed(int(cc.x), int(cc.y) - 4, "y1")

# ------------------------------------------------------------------ moldura (fundo do busto)
## 72x72. Placa de cortiça com topo em arco (nada de quadrado chapado), borda de madeira, cortiça mais escura que a
## espuma (a cabeça marrom destaca), halo de luz quente atrás da cabeça, flâmula do Brejo F.C. e tachinha.
## Embaixo, a régua de madeira onde o busto "apoia" (o corte do busto cai em y 68 da moldura).
func backdrop() -> Image:
	var fm: Image = L.blank(72, 72)
	var rad := 22.0
	for y in 72:
		for x in 72:
			var inside := true
			var edge := 0.0
			# topo arredondado
			if y < rad:
				for cx in [rad, 72.0 - rad]:
					if (x < rad and cx == rad) or (x >= 72 - rad and cx != rad):
						var d := Vector2(x + 0.5 - cx, y + 0.5 - rad).length()
						if d > rad:
							inside = false
						edge = d - rad
			if not inside:
				continue
			var bx := mini(mini(x, 71 - x), y)
			if y < rad and (x < rad or x >= 72 - rad):
				bx = int(floor(-edge))
			var c := "br2"
			if bx < 1:
				c = "ink"
			elif bx < 4:
				c = "br3" if (bx == 1 and (x + y) < 72) else ("br2" if bx < 3 else "br1")
				if bx == 3:
					c = "br0"
			else:
				# cortiça: miolo escuro com grão e halo quente atrás da cabeça
				var h := hsh(x, y, 31)
				var dl := Vector2((x - 34.0) / 30.0, (y - 26.0) / 24.0).length()
				var base := 1
				if dl < 0.55:
					base = 2
				elif dl < 0.85 and bay(x, y) + 0.5 < (0.85 - dl) * 3.3:
					base = 2
				var ramp := ["br0", "br1", "br2", "br3"]
				var i := base
				if h < 0.16:
					i = base - 1
				elif h > 0.9:
					i = base + 1
				c = ramp[clampi(i, 0, 3)]
				if bx == 4 or (y < rad + 3 and bx < 6 and edge > -5.5):
					c = "br0"  # sombra interna da borda
			L.P(fm, x, y, c)
	# régua de madeira embaixo (o busto apoia nela)
	L.R(fm, 0, 67, 72, 5, "ink")
	L.R(fm, 1, 68, 70, 1, "br3")
	L.R(fm, 1, 69, 70, 2, "br2")
	for x in range(3, 70, 9):
		L.P(fm, x, 70, "br1")
	return fm

func hsh(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0
