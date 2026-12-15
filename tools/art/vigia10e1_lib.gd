extends RefCounted
## Fase 10e1 (Artista de Personagens): BIBLIOTECA da FOLHA do MESTRE IMPOSSÍVEL "O VIGIA E A SOMBRA" (opp_sec_mestre).
## Proposta A aprovada pelo dono (docs/arte/mockups/fase10e1_mestre_conceito.png e _amostra.png, gerados por
## make_conceito_fase10e1_mestre.gd + mestre10e1_lib.gd, que ficam como registro do aprovado).
## "Aprovado não mexe": silhueta, roupa, cores, proporção (111 px) e a sombra lilás são as da amostra. Aqui só entra o
## ACABAMENTO pedido pelo dono:
##   - olho e rosto legíveis em 1x (cavidade + branco + pupila, sombra da aba do quepe na testa, nariz, bigode em 2 tons);
##   - a frente da jaqueta deixa de parecer avental: borda clara contínua até a barra, carcela com botão abaixo do cinto,
##     bolso chapado com aba, cinto do próprio casaco (pano, não couro); aba de trás mais comprida e aberta, com fenda;
##   - dobras do pano (vincos do cinto ao joelho, dobra do cotovelo) e mãos (nós dos dedos, linha dos dedos, polegar);
##   - a poça da sombra mais grossa e cheia (lê na guarda).
## E o que a folha precisa: tronco girado (giro) para cair e deitar, cabeça girada de 90 em 90°, quepe solto (cai no K.O.),
## lanterna na mão (entrada), bota girada.
## A SOMBRA é uma camada própria (sombra()): a tela controla o tempo do eco (ver tools/art/fase10e1_mestre_sprites.json).
## Desenho virado para a DIREITA (a folha espelha: no jogo ele olha para a ESQUERDA). Só cores da paleta, sem modulate.

const W := 220
const H := 156
const GY := 146
const LV := Vector2(0.55, -0.83)

var L

func _init(l) -> void:
	L = l

const RAMP := {
	"skin": ["br0", "sk0", "sk1", "sk2"],
	"coat": ["br0", "br1", "br2", "br3"],
	"pants": ["ink", "d1", "d2", "g0"],
	"boot": ["ink", "d1", "d2", "g1"],
	"cap": ["ink", "b0", "b1", "b2"],
	"shirt": ["g0", "g1", "g2", "g3"],
	"wrap": ["g1", "g2", "g3", "cream"],
	"gi": ["g1", "g2", "g3", "cream", "white"],
	"belt": ["d1", "d2", "g0", "g1"],
	"white": ["g2", "g3", "cream", "white"],
	"gray": ["d1", "d2", "g0", "g1"],
	"leather": ["ink", "br0", "br1", "br2"],
	"brass": ["br1", "br2", "y0", "y1"],
	"steel": ["d1", "st0", "st1", "st2"],
	"belt_coat": ["ink", "br0", "br1", "br2"],
	"visor": ["ink", "ink", "d1", "d2"],
}
const BIAS := {"skin": 0.08, "coat": 0.04, "gi": 0.06, "white": 0.08}

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
var fx_top := {}
var por_cima := false
var rank := {}
var next_rank := 0

func reset() -> void:
	lab.resize(W * H); lab.fill(0)
	mat.resize(W * H); mat.fill("")
	fixc.resize(W * H); fixc.fill("")
	outc.resize(W * H); outc.fill("")
	fx_px = {}
	fx_top = {}
	por_cima = false
	rank = {}
	next_rank = 0

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func inb(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func put(x: int, y: int, id: int, m: String) -> void:
	if not inb(x, y) or y > GY:
		return
	if not rank.has(id):
		rank[id] = next_rank
		next_rank += 1
	var i := y * W + x
	lab[i] = id
	mat[i] = m
	fixc[i] = ""

func idat(x: int, y: int) -> int:
	return lab[y * W + x] if inb(x, y) else 0

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

# ================================================================================================ formas
func ell(id: int, c: Vector2, r: Vector2, rot: float, m: String) -> void:
	var ext := int(ceil(maxf(r.x, r.y))) + 1
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-deg_to_rad(rot))
			if (q.x / r.x) * (q.x / r.x) + (q.y / r.y) * (q.y / r.y) <= 1.0:
				put(x, y, id, m)

func cap(id: int, a: Vector2, b: Vector2, ra: float, rb: float, m: String) -> void:
	var x0 := int(minf(a.x - ra, b.x - rb)) - 1
	var x1 := int(maxf(a.x + ra, b.x + rb)) + 1
	var y0 := int(minf(a.y - ra, b.y - rb)) - 1
	var y1 := int(maxf(a.y + ra, b.y + rb)) + 1
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.001)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t := clampf((p - a).dot(d) / l2, 0.0, 1.0)
			if p.distance_to(a + d * t) <= lerpf(ra, rb, t):
				put(x, y, id, m)

func boxr(id: int, c: Vector2, dir: Vector2, hw: float, hh: float, rr: float, m: String) -> void:
	var u := dir.normalized()
	var v := u.orthogonal()
	var ext := int(ceil(maxf(hw, hh) * 1.5)) + 1
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var p := Vector2(x + 0.5, y + 0.5) - c
			var a := absf(p.dot(u)) - (hw - rr)
			var b := absf(p.dot(v)) - (hh - rr)
			var q := Vector2(maxf(a, 0.0), maxf(b, 0.0))
			if q.length() + minf(maxf(a, b), 0.0) <= rr:
				put(x, y, id, m)

func poly(id: int, pts: Array, m: String) -> void:
	var x0 := 9999.0
	var x1 := -9999.0
	var y0 := 9999.0
	var y1 := -9999.0
	for p: Vector2 in pts:
		x0 = minf(x0, p.x); x1 = maxf(x1, p.x); y0 = minf(y0, p.y); y1 = maxf(y1, p.y)
	var pk := PackedVector2Array(pts)
	for y in range(int(y0) - 1, int(y1) + 2):
		for x in range(int(x0) - 1, int(x1) + 2):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pk):
				put(x, y, id, m)

func ik(a: Vector2, t: Vector2, l1: float, l2: float, s: float) -> Array:
	var d := a.distance_to(t)
	var dv := (t - a).normalized()
	d = clampf(d, absf(l1 - l2) + 0.5, l1 + l2 - 0.05)
	var xx := (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	var hh := sqrt(maxf(l1 * l1 - xx * xx, 0.0))
	return [a + dv * xx + dv.orthogonal() * hh * s, a + dv * d]

## cabeça à mão: '#' = pele sombreada, '%' = material mb sombreado, outros = cor fixa
func head(id: int, rows: Array, tl: Vector2i, fix: Dictionary, mb := "skin") -> void:
	for r in rows.size():
		var s: String = rows[r]
		for ci in s.length():
			var ch := s[ci]
			if ch == ".":
				continue
			var x := tl.x + ci
			var y := tl.y + r
			if ch == "#":
				put(x, y, id, "skin")
			elif ch == "%":
				put(x, y, id, mb)
			else:
				put(x, y, id, "fix")
				if inb(x, y):
					fixc[y * W + x] = fix[ch]

# ================================================================================================ luz
func dist_field(mask: PackedByteArray) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(W * H)
	for i in W * H:
		d[i] = 0.0 if mask[i] == 0 else 999.0
	for y in H:
		for x in W:
			var i := y * W + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i - 1] + 1.0) if x > 0 else 1.0
			m = minf(m, d[i - W] + 1.0) if y > 0 else 1.0
			if x > 0 and y > 0:
				m = minf(m, d[i - W - 1] + 1.414)
			if x < W - 1 and y > 0:
				m = minf(m, d[i - W + 1] + 1.414)
			d[i] = m
	for y in range(H - 1, -1, -1):
		for x in range(W - 1, -1, -1):
			var i := y * W + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i + 1] + 1.0) if x < W - 1 else 1.0
			m = minf(m, d[i + W] + 1.0) if y < H - 1 else 1.0
			if x < W - 1 and y < H - 1:
				m = minf(m, d[i + W + 1] + 1.414)
			if x > 0 and y < H - 1:
				m = minf(m, d[i + W - 1] + 1.414)
			d[i] = m
	return d

func mask_id(id: int) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] == id else 0
	return m

func mask_all() -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] != 0 else 0
	return m

func dcl(d: PackedFloat32Array, xx: int, yy: int, rr: float) -> float:
	if xx < 0 or yy < 0 or xx >= W or yy >= H:
		return 0.0
	return minf(d[yy * W + xx], rr + 1.0)

func light_at(d: PackedFloat32Array, x: int, y: int, rr: float) -> Vector2:
	var a := dcl(d, x + 1, y + 1, rr)
	var b := dcl(d, x - 1, y - 1, rr)
	var c := dcl(d, x + 1, y - 1, rr)
	var e2 := dcl(d, x - 1, y + 1, rr)
	var g := Vector2(dcl(d, x + 1, y, rr) - dcl(d, x - 1, y, rr), dcl(d, x, y + 1, rr) - dcl(d, x, y - 1, rr))
	g += 0.5 * Vector2(a - b, a - b)
	g += 0.5 * Vector2(c - e2, -(c - e2))
	var lam := 0.0
	if g.length() > 0.01:
		lam = (-g.normalized()).dot(LV)
	var e := clampf(1.0 - (d[y * W + x] - 1.0) / rr, 0.0, 1.0)
	e = e * (0.4 + 0.6 * e)
	return Vector2(lam, e)

var cen_id := {}
func shade() -> void:
	cen_id = {}
	var dg := dist_field(mask_all())
	var dl := {}
	var cen := {}
	var ext := {}
	var acc := {}
	for y in H:
		for x in W:
			var id := lab[y * W + x]
			if id == 0:
				continue
			if not acc.has(id):
				acc[id] = [Vector2.ZERO, 0, 9999, -1, 9999, -1]
			var a: Array = acc[id]
			a[0] += Vector2(x, y); a[1] += 1
			a[2] = mini(a[2], x); a[3] = maxi(a[3], x); a[4] = mini(a[4], y); a[5] = maxi(a[5], y)
	for id in acc:
		var a: Array = acc[id]
		cen[id] = a[0] / float(a[1])
		cen_id[id] = cen[id]
		ext[id] = maxf(3.5, 0.5 * minf(float(a[3] - a[2]), float(a[5] - a[4])) + 1.0)
		dl[id] = dist_field(mask_id(id))
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix":
				continue
			var m := mat[i]
			var rr: float = clampf(ext[id], 3.0, 8.0)
			var ll := light_at(dl[id], x, y, rr)
			var lg := light_at(dg, x, y, 10.0)
			var v := 0.5 + 0.34 * ll.x * ll.y + 0.12 * lg.x * lg.y + float(BIAS.get(m, 0.0))
			v += 0.16 * clampf((Vector2(x, y) - cen[id]).dot(LV) / ext[id], -1.0, 1.0)
			v += (bayer(x, y) - 0.5) * 0.07
			var ramp: Array = RAMP[m]
			var n := ramp.size()
			outc[i] = ramp[clampi(int(v * float(n)), 0, n - 1)]

func ramp_step(c: String, n: int) -> String:
	for m in RAMP:
		var ramp: Array = RAMP[m]
		var k := ramp.find(c)
		if k >= 0:
			return ramp[clampi(k + n, 0, ramp.size() - 1)]
	return c

func contatos() -> void:
	var dk := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix":
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id:
					continue
				if rank[j] > rank[id]:
					dk[i] = 1
					if o.y < 0 and inb(x, y + 1) and lab[i + W] == id:
						dk[i + W] = 1
					break
	for i in dk:
		outc[i] = ramp_step(outc[i], -1)

# ================================================================================================ detalhes
func px(x: int, y: int, c: String, only := -1) -> void:
	if not inb(x, y):
		return
	var i := y * W + x
	if lab[i] == 0 or (only >= 0 and lab[i] != only):
		return
	outc[i] = c
	if mat[i] == "fix":
		fixc[i] = c

func pv(p: Vector2, c: String, only := -1) -> void:
	px(int(floor(p.x)), int(floor(p.y)), c, only)

func linha(a: Vector2, b: Vector2, c: String, only := -1) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		pv(a.lerp(b, float(k) / maxf(n, 1)), c, only)

func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y):
		if por_cima:
			fx_top[Vector2i(x, y)] = c
		else:
			fx_px[Vector2i(x, y)] = c

func traco_fx(a: Vector2, b: Vector2, c: String) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		var p := a.lerp(b, float(k) / maxf(n, 1))
		fxp(int(p.x), int(p.y), c)

## pesponto: pontinhos a 2 px da borda da peça
func pesponto(id: int, c: String, passo := 3) -> void:
	var d := dist_field(mask_id(id))
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == id and d[i] > 1.8 and d[i] < 2.8 and (x + y) % passo == 0:
				outc[i] = c


# ================================================================================================ cabeças à mão (acabamento)
## Perfil 3/4 para a DIREITA, 19 x 20. Acabamento pedido: olho legível em 1x (cavidade escura + branco + pupila), sombra
## da aba do quepe na testa, maçã do rosto clara, maçã funda, nariz de perfil saindo da cara, bigode em 2 tons, orelha.
## % quepe | B faixa do quepe | v aba | q distintivo | g/G cabelo | # pele | D sombra | K sombra funda | h luz | E orelha
## r sobrancelha | w branco do olho | e pupila | x olho fechado | n narina | l boca | t dente | m/M bigode
const HEAD_A := [
	".....%%%%%%%%......",
	"...%%%%%%%%%%%%....",
	"..%%%%%%%%%%%%%%...",
	"..%%%%%%%%%%qq%%...",
	"..%%%%%%%%%%qq%%%..",
	"..BBBBBBBBBBBBBBvvv",
	"..gGD#DDDDDDDDDvv..",
	"..gG##hhh##rrrr#...",
	"..gEE#hhh#Kwe###...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#Dlll#...",
	"....DD##DD####D....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
const HEAD_A_GOLPE := [
	".....%%%%%%%%......",
	"...%%%%%%%%%%%%....",
	"..%%%%%%%%%%%%%%...",
	"..%%%%%%%%%%qq%%...",
	"..%%%%%%%%%%qq%%%..",
	"..BBBBBBBBBBBBBBvvv",
	"..gGD#DDDDDDDDDvv..",
	"..gG##hhh#rrrrr#...",
	"..gEE#hhh#KKe###...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#Dtttl...",
	"....DD##DD####D....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
const HEAD_A_FECHA := [
	".....%%%%%%%%......",
	"...%%%%%%%%%%%%....",
	"..%%%%%%%%%%%%%%...",
	"..%%%%%%%%%%qq%%...",
	"..%%%%%%%%%%qq%%%..",
	"..BBBBBBBBBBBBBBvvv",
	"..gGD#DDDDDDDDDvv..",
	"..gG##hhh##rrrr#...",
	"..gEE#hhh#Dxxx##...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#D#ll#...",
	"....DD##DD####D....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
## tomou: o olho arregala, a boca abre, o quepe já saiu (cabelo branco rente)
const HEAD_A_TOMOU := [
	"...................",
	"....gGGGGGG........",
	"..ggGGGGGGGGG......",
	"..gGGGG#hhhGGg.....",
	"..gGGG##hhhhh#.....",
	"..gGG###hhhh###....",
	"..gGG###hhhh####...",
	"..gG##hhh#rrrr##...",
	"..gEE#hhh#Kwe###...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#DKKK#...",
	"....DD##DD#KKK#....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
## K.O.: sem quepe, olho fechado, boca mole
const HEAD_A_KO := [
	"...................",
	"....gGGGGGG........",
	"..ggGGGGGGGGG......",
	"..gGGGG#hhhGGg.....",
	"..gGGG##hhhhh#.....",
	"..gGG###hhhh###....",
	"..gGG###hhhh####...",
	"..gG##hhh##rrrr#...",
	"..gEE#hhh#Dxxx##...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#DKll#...",
	"....DD##DD####D....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
const FIX_A := {"B": "b0", "v": "ink", "q": "y0", "g": "g1", "G": "g3", "D": "sk0", "K": "br0", "h": "sk2", "E": "sk0",
	"e": "ink", "w": "white", "x": "br0", "r": "cream", "n": "br0", "l": "br0", "t": "cream", "m": "g3", "M": "g1"}
## dor (tomou, caído, clinch): quepe no lugar, olho apertado, boca aberta
const HEAD_A_DOR := [
	".....%%%%%%%%......",
	"...%%%%%%%%%%%%....",
	"..%%%%%%%%%%%%%%...",
	"..%%%%%%%%%%qq%%...",
	"..%%%%%%%%%%qq%%%..",
	"..BBBBBBBBBBBBBBvvv",
	"..gGD#DDDDDDDDDvv..",
	"..gG##hhh#rrrrr#...",
	"..gEE#hhh#KxxD##...",
	"..gEhE#hh##DD####..",
	"..gEE##h##DK#####n.",
	"...gE#hh#DK###nD...",
	"...g##h##D#MMmmM...",
	"...gD####DMmmmmmM..",
	"....D####D#DKKKl...",
	"....DD##DD#KKK#....",
	".....D########.....",
	".....DD#####D......",
	"......DDDD##.......",
	"........DDD........",
]
## DEITADO DE COSTAS, desenhada à mão (não é a cabeça girada): o rosto para cima, o alto da cabeça para a esquerda, a
## nuca apoiada na lona, o pescoço sai à direita. Nariz apontando para cima, bigode caído para os lados, olho fechado,
## boca entreaberta, orelha, cabelo branco rente esparramado. 20 x 14.
const HEAD_A_DEITADO := [
	"..........hD........",
	".........hh#D.......",
	"...rrrr.hh###M......",
	"..grrrr#hh###MmM....",
	".gGxxx#hh####mmmM...",
	".gG###hhh####DlmM...",
	"gGG###hh####D#DlD#..",
	"gGG##EE####DD####D..",
	"gGG#EhE#######D###D.",
	"gGG#EEE######DD#####",
	".gGG###DD####D######",
	".gGGG#DDDDDDDD######",
	"..ggGGgDDD..........",
	"....gggg............",
]
const CABECAS := {"guarda": HEAD_A, "golpe": HEAD_A_GOLPE, "fecha": HEAD_A_FECHA, "tomou": HEAD_A_TOMOU, "ko": HEAD_A_KO,
	"dor": HEAD_A_DOR, "deitado": HEAD_A_DEITADO}

## gira as linhas da cabeça de 90 em 90° no sentido anti-horário (q = 1: o alto da cabeça vai para a esquerda, o rosto
## para cima: deitado de costas)
func gira_rows(rows: Array, q: int) -> Array:
	var r := rows
	for _k in posmod(q, 4):
		var w := 0
		for s: String in r:
			w = maxi(w, s.length())
		var nr := []
		for c in range(w - 1, -1, -1):
			var line := ""
			for s: String in r:
				line += s[c] if c < s.length() else "."
			nr.append(line)
		r = nr
	return r

# ================================================================================================ partes
const P_PERNA_F := 1
const P_PE_F := 2
const P_BRACO_F := 3
const P_MAO_F := 4
const P_ABA_F := 5
const P_QUADRIL := 6
const P_PERNA_N := 7
const P_PE_N := 8
const P_TRONCO := 9
const P_SAIA := 10
const P_PEITO := 11
const P_GOLA := 12
const P_CINTO := 13
const P_LANTERNA := 14
const P_PESCOCO := 15
const P_CABECA := 16
const P_BRACO_N := 17
const P_ANTE_N := 18
const P_MAO_N := 19
const P_ANTE_F := 20
const P_QUEPE := 22

# ================================================================================================ montagem
## proporção FIXA (a da amostra aprovada)
const COXA0 := 25.0
const CANELA0 := 24.0
const BR0 := 19.0
const AB0 := 18.0
const R_PERNA := [7.0, 5.5, 4.5]
const R_BRACO := [4.6, 3.8, 3.0]

var giro := 0.0
func ro(v: Vector2) -> Vector2:
	return v.rotated(deg_to_rad(giro))
## mundo -> local do quadril (desfaz o giro)
func loc(p: Vector2, o: Vector2) -> Vector2:
	return (p - o).rotated(-deg_to_rad(giro))

var ult := {}
var head_rect := Rect2i()

## escala uma pose em volta do pivô do chão (a sombra é 1,12x)
func escala_pose(P0: Dictionary, s: float, piv: Vector2) -> Dictionary:
	var P := P0.duplicate(true)
	for k in P:
		var v = P[k]
		if v is Vector2:
			P[k] = piv + ((v as Vector2) - piv) * s
		elif v is Array and (v as Array).size() > 0 and (v as Array)[0] is Vector2:
			var a: Array = (v as Array).duplicate()
			a[0] = piv + ((a[0] as Vector2) - piv) * s
			if a.size() > 1 and a[1] is Vector2 and k == "pescoco":
				a[1] = piv + ((a[1] as Vector2) - piv) * s
			elif a.size() > 1 and a[1] is Vector2:
				a[1] = (a[1] as Vector2) * s
			P[k] = a
	if P.has("cab"):
		var cv := Vector2((P.cab as Vector2i).x, (P.cab as Vector2i).y)
		cv = piv + (cv - piv) * s
		P["cab"] = Vector2i(int(round(cv.x)), int(round(cv.y)))
	P["escala"] = s
	return P

func build(P: Dictionary, so_mascara := false) -> void:
	reset()
	var s: float = float(P.get("escala", 1.0))
	var sa: float = float(P.get("estica", 1.0))
	giro = float(P.get("giro", 0.0))
	var COXA := COXA0 * s
	var CANELA := CANELA0 * s
	var BR := BR0 * s
	var AB := AB0 * s
	var hip: Vector2 = P.hip
	# ---- perna de lá
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, float(P.get("kF", 1.0)))
	cap(P_PERNA_F, P.hipF, kF[0], R_PERNA[0] * s, R_PERNA[1] * s, "pants")
	cap(P_PERNA_F, kF[0], kF[1], R_PERNA[1] * s, R_PERNA[2] * s, "pants")
	pe(P_PE_F, kF[1], float(P.get("calcF", 0.0)), s, float(P.get("peF", 0.0)))
	# ---- braço de lá (atrás do corpo)
	var aF: Array = ik(P.shF, P.hF, BR, AB, float(P.sF))
	if P.get("far", "back") == "back":
		braco(P_BRACO_F, P_ANTE_F, P_MAO_F, P.shF, aF, P.get("maoF", "punho"), s, 0.92)
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, float(P.get("kN", 1.0)))
	# ---- aba de trás do casaco: meia-coxa, cai quase reta (no passo ela balança para trás com o joelho de lá).
	# Acabamento: um pouco mais comprida e aberta que a da frente (aparece atrás da perna), com a fenda das costas.
	var kfl: Vector2 = loc(kF[0], hip)
	var swb: float = clampf((kfl.x + 10.0 * s) * 0.35, -9.0 * s, 3.0 * s)
	poly(P_ABA_F, [hip + ro(V(-11, -8) * s), hip + ro(V(2, -8) * s), hip + ro(V(1, 20) * s), hip + ro(V(-14.0 * s + swb, 22.0 * s)),
		hip + ro(V(-13, 4) * s)], "coat")
	# ---- quadril e perna de cá
	ell(P_QUADRIL, hip + ro(V(0, 1) * s), V(10, 6.5) * s, giro, "pants")
	cap(P_PERNA_N, P.hipN, kN[0], R_PERNA[0] * s, R_PERNA[1] * s, "pants")
	cap(P_PERNA_N, kN[0], kN[1], R_PERNA[1] * s, R_PERNA[2] * s, "pants")
	pe(P_PE_N, kN[1], float(P.get("calcN", 0.0)), s, float(P.get("peN", 0.0)))
	# ---- tronco
	var peito: Array = P.peito
	var bar: Array = P.barriga
	ell(P_TRONCO, bar[0], bar[1], giro, "coat")
	ell(P_TRONCO, peito[0], peito[1], float(peito[2]) + giro, "coat")
	cap(P_TRONCO, P.shN + ro(V(1, 0) * s), P.shF + ro(V(-1, 0) * s), 4.5 * s, 4.0 * s, "coat")
	var pc: Vector2 = peito[0]
	var bv: Vector2 = bar[0]
	# ---- aba da frente: meia-coxa; a borda da frente acompanha o joelho de cá (abre no passo)
	var knl: Vector2 = loc(kN[0], hip)
	var swf: float = clampf((knl.x - 14.0 * s) * 0.4, -2.0 * s, 6.0 * s)
	ell(P_SAIA, hip + ro(V(0, -3) * s), V(11.5, 6.0) * s, giro, "coat")
	# acabamento: a frente é de CASACO (não avental): o canto da frente é arredondado (corte), a borda da frente cai um
	# pouco para trás e a barra sobe de leve para a frente
	poly(P_SAIA, [hip + ro(V(-4, -8) * s), hip + ro(V(12, -8) * s), hip + ro(V(13, 5) * s),
		hip + ro(V(13.0 * s + swf, 15.0 * s)), hip + ro(V(11.5 * s + swf, 18.0 * s)), hip + ro(V(8.5 * s + swf, 19.5 * s)),
		hip + ro(V(0.0 + swf * 0.5, 20.0 * s)), hip + ro(V(-3, 4) * s)], "coat")
	# abertura do casaco: a camisa por baixo (cunha da gola até o cinto)
	var plc := loc(pc, hip)
	var blc := loc(bv, hip)
	# acabamento: o casaco ABOTOADO até o meio do peito; a camisa só aparece no decote em V (antes ia até o cinto e o
	# marrom de baixo lia como avental)
	poly(P_PEITO, [hip + ro(plc + V(4, -11) * s), hip + ro(plc + V(11, -9) * s), hip + ro(plc + V(8, -2) * s),
		hip + ro(plc + V(6, 1) * s)], "shirt")
	# ---- cinto do próprio casaco (pano, não couro: não vira avental) e a lanterna
	cap(P_CINTO, hip + ro(V(-11, -7) * s), hip + ro(V(12, -8) * s), 1.8 * s, 1.8 * s, "belt_coat")
	var lmao: bool = P.get("lanterna_mao", false)
	if not lmao:
		var lt: Vector2 = hip + ro(V(11, -6) * s)
		cap(P_LANTERNA, lt, lt + ro(V(3, 7) * s), 2.0 * s, 2.0 * s, "steel")
		cap(P_LANTERNA, lt + ro(V(3, 7) * s), lt + ro(V(4.5, 10) * s), 3.0 * s, 3.4 * s, "steel")
	# ---- gola levantada (atrás da cabeça) e pescoço
	var pcz: Array = P.pescoco
	poly(P_GOLA, [pcz[0] + ro(V(-7, 3) * s), pcz[0] + ro(V(-6, -8) * s), pcz[0] + ro(V(-1, -6) * s), pcz[0] + ro(V(3, 2) * s)], "coat")
	cap(P_PESCOCO, pcz[0], pcz[1], 3.8 * s, 3.4 * s, "skin")
	poly(P_GOLA, [pcz[0] + ro(V(-1, 5) * s), pcz[0] + ro(V(2, -2) * s), pcz[0] + ro(V(6, 1) * s), hip + ro(plc + V(5, -8) * s)], "coat")
	# ---- cabeça (na sombra maior: a forma da cabeça ampliada)
	var hrows: Array = CABECAS[P.get("head", "guarda")]
	hrows = gira_rows(hrows, int(P.get("head_rot", 0)))
	head_rect = Rect2i(P.cab, Vector2i((hrows[0] as String).length(), hrows.size()))
	if s == 1.0:
		head(P_CABECA, hrows, P.cab, FIX_A, "cap")
	else:
		var p0 := Vector2((P.cab as Vector2i).x, (P.cab as Vector2i).y)
		for r in hrows.size():
			for ci in (hrows[r] as String).length():
				if (hrows[r] as String)[ci] == ".":
					continue
				var q := p0 + Vector2(ci, r) * s
				for yy in range(int(q.y), int(ceil(q.y + s))):
					for xx in range(int(q.x), int(ceil(q.x + s))):
						put(xx, yy, P_CABECA, "skin")
	# ---- quepe solto (caindo / no chão): [centro, ângulo]
	if P.has("quepe") and not so_mascara:
		var qq: Array = P.quepe
		quepe(qq[0], float(qq[1]))
	if P.get("far", "back") == "front":
		braco(P_BRACO_F, P_ANTE_F, P_MAO_F, P.shF, aF, P.get("maoF", "punho"), s, 0.92)
	# ---- braço de cá (o que dá o golpe); a sombra pode esticar
	var aN: Array = ik(P.shN, P.hN, BR * sa, AB * sa, float(P.sN))
	braco(P_BRACO_N, P_ANTE_N, P_MAO_N, P.shN, aN, P.get("maoN", "punho"), s, 1.0)
	if lmao:
		var d: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
		var lt2: Vector2 = (aN[1] as Vector2) + d * 2.0
		var ld: Vector2 = Vector2(P.get("lanterna_dir", V(1, 0.35))).normalized()
		cap(P_LANTERNA, lt2 - ld * 3.0, lt2 + ld * 5.0, 2.0, 2.0, "steel")
		cap(P_LANTERNA, lt2 + ld * 5.0, lt2 + ld * 8.0, 3.0, 3.4, "steel")
	ult = {"aN": aN, "aF": aF, "kN": kN, "kF": kF}
	if so_mascara:
		return
	shade()
	contatos()
	detalhes(P, aN, aF, kN, kF)

func quepe(c: Vector2, ang: float) -> void:
	var r := func(v: Vector2) -> Vector2: return c + v.rotated(deg_to_rad(ang))
	ell(P_QUEPE, c, V(7, 4.5), ang, "cap")
	poly(P_QUEPE, [r.call(V(-7, 1)), r.call(V(7, 1)), r.call(V(7, 3)), r.call(V(-7, 3))], "cap")
	poly(P_QUEPE, [r.call(V(5, 2)), r.call(V(11, 2)), r.call(V(10, 4)), r.call(V(5, 4))], "visor")

func braco(idb: int, ida: int, idm: int, sh: Vector2, a: Array, mao: String, s: float, kk: float) -> void:
	var el: Vector2 = a[0]
	var wr: Vector2 = a[1]
	cap(idb, sh, el, R_BRACO[0] * s * kk, R_BRACO[1] * s * kk, "coat")
	var mid: Vector2 = el.lerp(wr, 0.5)
	cap(ida, el, mid, R_BRACO[1] * s * kk, R_BRACO[1] * s * kk * 0.95, "coat")
	cap(ida, mid, wr, R_BRACO[2] * s * kk, R_BRACO[2] * s * kk * 0.9, "skin")
	var d: Vector2 = (wr - el).normalized()
	if mao == "faca":
		var up := d.rotated(-1.25)
		boxr(idm, wr + d * 1.5 * s + up * 3.0 * s, up, 4.2 * s, 2.0 * s, 1.2, "skin")
		cap(idm, wr, wr + d * 2.0 * s, 2.4 * s, 2.4 * s, "skin")
	elif mao == "solta":
		cap(idm, wr, wr + d * 5.0 * s, 2.6 * s, 2.0 * s, "skin")
	elif mao == "aba":
		# dois dedos na aba do quepe (cumprimento): mão de lado, dedos esticados para a frente
		cap(idm, wr, wr + d * 6.0 * s, 2.2 * s, 1.6 * s, "skin")
	else:
		boxr(idm, wr + d * 2.5 * s, d, 3.4 * s, 3.3 * s, 1.5, "skin")
	# faixa no punho (a mão é de gente; a faixa só envolve o pulso e a palma)
	cap(idm, wr - d * 1.6 * s, wr + d * 0.2 * s, R_BRACO[2] * s * kk + 0.3, R_BRACO[2] * s * kk + 0.3, "wrap")

## pé (botina): calc = calcanhar no ar; ang gira a bota em volta do tornozelo (−90 = bico para cima, deitado)
func pe(id: int, ank: Vector2, calc: float, s: float, ang := 0.0) -> void:
	var r := func(v: Vector2) -> Vector2: return ank + (v * s).rotated(deg_to_rad(ang))
	if calc > 0.5:
		var toe := ank + V(7, 5) * s
		cap(id, ank + V(-1, 0) * s, toe, 3.6 * s, 2.4 * s, "boot")
		cap(id, toe + V(-3, 0) * s, toe + V(2, 0) * s, 2.2 * s, 2.2 * s, "boot")
	else:
		cap(id, r.call(V(0, -1)), r.call(V(0, 2)), 3.8 * s, 3.8 * s, "boot")
		poly(id, [r.call(V(-4, 0)), r.call(V(4, -1)), r.call(V(10, 2)), r.call(V(11, 5.5)), r.call(V(-4, 5.5))], "boot")

func detalhes(P: Dictionary, aN: Array, aF: Array, kN: Array, kF: Array) -> void:
	var hip: Vector2 = P.hip
	var pc: Vector2 = (P.peito as Array)[0]
	var bv: Vector2 = (P.barriga as Array)[0]
	var plc := loc(pc, hip)
	var blc := loc(bv, hip)
	var H := func(v: Vector2) -> Vector2: return hip + ro(v)
	# solas no chão
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		var calc: float = float(P.get("calcF" if kk == kF else "calcN", 0.0))
		var ang: float = float(P.get("peF" if kk == kF else "peN", 0.0))
		if calc < 0.5 and ang == 0.0 and ank.y > GY - 12:
			for x in range(int(ank.x) - 4, int(ank.x) + 11):
				px(x, GY, "ink")
				px(x, GY - 1, "d1")
	# ---- casaco. Acabamento: a FRENTE vira casaco (borda clara contínua da gola até a barra, carcela com 4 botões que
	# continua abaixo do cinto, bolso chapado com aba), aba de trás com fenda, vincos de pano que seguem a perna
	# lapelas claras dos dois lados do V, carcela (linha escura) do V até o cinto, 3 botões de latão
	linha(H.call(plc + V(4, -10)), H.call(plc + V(6, 0)), "br3", P_TRONCO)
	linha(H.call(plc + V(11, -8)), H.call(plc + V(8, -1)), "br3", P_TRONCO)
	linha(H.call(plc + V(7, 1)), H.call(blc + V(6, 5)), "br1", P_TRONCO)
	linha(H.call(plc + V(8, 1)), H.call(blc + V(7, 5)), "br3", P_TRONCO)
	for t in [0.1, 0.55, 1.0]:
		var b: Vector2 = H.call((plc + V(6, 2)).lerp(blc + V(5, 3), t))
		pv(b, "y0", P_TRONCO); pv(b + ro(V(0, 1)), "br0", P_TRONCO)
	linha(H.call(plc + V(-9, -6)), H.call(blc + V(-8, 6)), "br1", P_TRONCO)
	var kn2: Vector2 = loc(kN[0], hip)
	var swd: float = clampf((kn2.x - 14.0) * 0.4, -2.0, 6.0)
	# borda da frente da aba: clara em cima, linha escura de dentro (o pano tem espessura)
	linha(H.call(V(12, 5)), H.call(V(12 + swd, 15)), "br3", P_SAIA)
	linha(H.call(V(12 + swd, 15)), H.call(V(9 + swd, 18)), "br3", P_SAIA)
	linha(H.call(V(11, 6)), H.call(V(11 + swd, 15)), "br1", P_SAIA)
	# a barra do lado de dentro (sombra da dobra do pano na barra)
	linha(H.call(V(1 + swd * 0.5, 18)), H.call(V(8 + swd, 18)), "br1", P_SAIA)
	# carcela e o 4º botão abaixo do cinto
	pv(H.call(V(10, 1)), "y0", P_SAIA); pv(H.call(V(10, 2)), "br1", P_SAIA)
	# bolso chapado com aba (o detalhe que diz "casaco")
	var bo := V(2, 4)
	for xx in range(0, 7):
		pv(H.call(bo + V(xx, 0)), "br3", P_SAIA)
		pv(H.call(bo + V(xx, 1)), "br1", P_SAIA)
		pv(H.call(bo + V(xx, 7)), "br1", P_SAIA)
	for yy in range(1, 8):
		pv(H.call(bo + V(0, yy)), "br1", P_SAIA)
		pv(H.call(bo + V(6, yy)), "br1", P_SAIA)
	pv(H.call(bo + V(3, 1)), "y0", P_SAIA)
	# vincos: do cinto para o joelho de cá (o pano puxa no passo) e um na aba de trás
	linha(H.call(V(-1, 2)), H.call(V(-1 + swd * 0.5, 17)), "br1", P_SAIA)
	linha(H.call(V(7, 12)), H.call(V(9 + swd * 0.7, 18)), "br1", P_SAIA)
	linha(H.call(V(-6, 3)), H.call(V(-7, 19)), "br1", P_ABA_F)
	linha(H.call(V(-5, 3)), H.call(V(-6, 12)), "br3", P_ABA_F)
	# barra pespontada
	pesponto(P_SAIA, "br3", 4)
	# manga: dobra do cotovelo (2 vincos curtos do lado de dentro) e punho da manga
	for a in [[aN, P_BRACO_N, P_ANTE_N], [aF, P_BRACO_F, P_ANTE_F]]:
		var aa: Array = a[0]
		var el: Vector2 = aa[0]
		var wr: Vector2 = aa[1]
		var du: Vector2 = (wr - el).normalized()
		var nn := du.orthogonal()
		var c: Vector2 = el.lerp(wr, 0.5)
		linha(c + nn * 4.0, c - nn * 4.0, "br1", a[2])
		pv(el + du * 2.0 + nn * 1.5, "br0", a[2]); pv(el + du * 3.0 + nn * 2.0, "br1", a[2])
		pv(el - du * 1.0 - nn * 1.0, "br1", a[1])
	# camisa: gola canoa
	linha(H.call(plc + V(5, -10)), H.call(plc + V(9, -9)), "g0", P_PEITO)
	# fivela do cinto de pano
	var fv: Vector2 = H.call(V(3, -8))
	pv(fv, "y1", P_CINTO); pv(fv + V(1, 0), "y0", P_CINTO); pv(fv + V(0, 1), "y0", P_CINTO); pv(fv + V(1, 1), "br1", P_CINTO)
	# lanterna: lente (acesa = branco/amarelo; apagada = vidro escuro)
	var acesa: bool = P.get("lanterna", false)
	var lmao: bool = P.get("lanterna_mao", false)
	var lc: Vector2
	var ld: Vector2
	if lmao:
		var d: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
		ld = Vector2(P.get("lanterna_dir", V(1, 0.35))).normalized()
		lc = (aN[1] as Vector2) + d * 2.0 + ld * 8.5
	else:
		var lt: Vector2 = H.call(V(11, -6))
		pv(lt + ro(V(-1, -2)), "br2", P_CINTO); pv(lt + ro(V(0, -2)), "br2", P_CINTO)
		ld = ro(V(0.45, 1)).normalized()
		lc = lt + ro(V(4.5, 12))
	for o in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		pv(lc - ld * 0.5 + ld.orthogonal() * o, "y2" if acesa else "st0", P_LANTERNA)
	for o in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		pv(lc - ld * 4.0 + ld.orthogonal() * o, "y0" if o < 0.5 else "br2", P_LANTERNA)
	if acesa:
		pv(lc - ld * 0.5, "white", P_LANTERNA)
		var lf := lc + ld * 1.5
		for a in [-1.2, -0.6, 0.0, 0.6, 1.2]:
			var dv := ld.rotated(a)
			traco_fx(lf + dv * 2.0, lf + dv * 4.0, "y2" if absf(a) < 0.7 else "y1")
		if lmao:
			# facho para a frente e para baixo, pontilhado, até o chão
			for t in range(6, 46):
				var cc := lf + ld * float(t)
				if cc.y > GY + 2:
					break
				var hw := 1.0 + float(t) * 0.22
				for o in range(int(-hw), int(hw) + 1):
					var p := cc + ld.orthogonal() * float(o)
					if bayer(int(p.x), int(p.y)) < 0.28 * (1.0 - absf(o) / (hw + 1.0)):
						fxp(int(p.x), int(p.y), "y1" if t < 20 else "y0")
		# poça de luz no chão à frente
		var pc0 := V(lf.x + (10.0 if not lmao else 28.0), GY + 1)
		for y in range(GY - 1, GY + 4):
			for x in range(int(pc0.x) - 16, int(pc0.x) + 17):
				var e := pow((x - pc0.x) / 16.0, 2.0) + pow((y - pc0.y) / 2.6, 2.0)
				if e <= 1.0 and bayer(x, y) < 0.55 - 0.35 * e:
					fxp(x, y, "y1" if e < 0.35 else "y0")
	# botinas: biqueira, cadarço
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		var ang: float = float(P.get("peF" if kk == kF else "peN", 0.0))
		var r := func(v: Vector2) -> Vector2: return ank + v.rotated(deg_to_rad(ang))
		pv(r.call(V(8, 3)), "g1"); pv(r.call(V(2, 0)), "g0"); pv(r.call(V(3, 1)), "g0")
	# calça: vinco
	for kk in [[kN, P_PERNA_N], [kF, P_PERNA_F]]:
		var kn: Array = kk[0]
		var dl: Vector2 = ((kn[1] as Vector2) - (kn[0] as Vector2)).normalized()
		linha((kn[0] as Vector2) + dl * 3.0 + dl.orthogonal() * -1.0, (kn[0] as Vector2).lerp(kn[1], 0.8), "ink", kk[1])
	# mãos: faixa com volta escura; punho fechado com nós dos dedos claros, linha dos dedos e o polegar
	for a in [[aN, P_MAO_N, P.get("maoN", "punho")], [aF, P_MAO_F, P.get("maoF", "punho")]]:
		var aa: Array = a[0]
		var wr: Vector2 = aa[1]
		var d: Vector2 = (wr - (aa[0] as Vector2)).normalized()
		var nn := d.orthogonal()
		linha(wr + nn * 3.0, wr - nn * 3.0, "g1", a[1])
		if a[2] == "punho":
			var f: Vector2 = wr + d * 2.5
			# nós: a face da frente do punho, do lado de cima, clara
			for o in [-1.5, 0.0, 1.5]:
				pv(f + d * 2.6 + nn * o, "sk2", a[1])
			# linha dos dedos dobrados
			linha(f + d * 1.0 + nn * 2.0, f + d * 1.0 - nn * 2.0, "sk0", a[1])
			# polegar por cima dos dedos, do lado de baixo
			pv(f - nn * 2.5 + d * 0.5, "sk2", a[1]); pv(f - nn * 2.5 - d * 0.5, "sk1", a[1])
		elif a[2] == "faca":
			var up := d.rotated(-1.25)
			for k in [1.0, 3.0, 5.0]:
				pv(wr + d * 1.5 + up * k + d * 0.0, "sk0", a[1])

## silhueta do corpo (sem efeitos): para a altura e o retrato
func silhueta() -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			if lab[y * W + x] != 0 and lab[y * W + x] != P_QUEPE:
				im.set_pixel(x, y, L.col("ink"))
	return im

func render() -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0:
				continue
			var c := fixc[i] if mat[i] == "fix" else outc[i]
			if c == "":
				c = "g1"
			im.set_pixel(x, y, L.col(c))
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if idat(x + o.x, y + o.y) != 0:
					im.set_pixel(x, y, L.col("ink"))
					break
	for k in fx_px:
		var p: Vector2i = k
		if im.get_pixel(p.x, p.y).a == 0.0:
			im.set_pixel(p.x, p.y, L.col(fx_px[k]))
	for k in fx_top:
		var p: Vector2i = k
		im.set_pixel(p.x, p.y, L.col(fx_top[k]))
	return im

# ================================================================================================ a sombra (camada própria)
## Igual à amostra aprovada (lilás: contorno p2, borda p1, miolo ink com 1 em 4 p0, vazado por Bayer perto do chão e
## deitada). Acabamento: a POÇA é mais grossa e mais cheia, e deitada a sombra perde menos miolo (lê na guarda).
const SOMBRA := {"cont": "p2", "borda": "p1", "m1": "ink", "m2": "p0", "cheio": 1.0}

func mascara(P: Dictionary) -> PackedByteArray:
	build(P, true)
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] != 0 else 0
	return m

## dx = deslocamento (negativo = atrás dele); k = quanto está em pé (0,16 deitada, 1 de pé); piv_x = x dos pés do mestre
func sombra(m: PackedByteArray, dx: float, k: float, piv_x: float, vazio := 0.0, poca := 1.0) -> Image:
	var est: Dictionary = SOMBRA
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var lean := (1.0 - k) * 0.75
	var q := PackedByteArray()
	q.resize(W * H)
	var qh := PackedFloat32Array()
	qh.resize(W * H)
	for y in range(0, GY + 1):
		for x in W:
			var h := float(GY - y) / k
			var sy := int(round(GY - h))
			var sx := int(round(x - dx + h * lean))
			if sy < 0 or sx < 0 or sx >= W:
				continue
			if m[sy * W + sx] == 1:
				q[y * W + x] = 1
				qh[y * W + x] = h
	var dq := dist_field(q)
	for y in range(0, GY + 1):
		for x in W:
			var i := y * W + x
			if q[i] == 0:
				continue
			var h := qh[i]
			var subida := clampf(h / 34.0, 0.0, 1.0)
			var cheio: float = float(est.cheio) * (0.3 + 0.7 * subida) * (0.62 + 0.38 * k) - vazio
			var d := dq[i]
			var c := ""
			if d <= 1.0:
				if subida > 0.25 or bayer(x, y) < 0.5 + subida:
					c = est.cont
				if vazio > 0.3 and bayer(x, y) > 1.0 - vazio:
					c = ""
			elif d <= 2.0 and h > 14:
				c = est.borda if (x + y) % 2 == 0 or subida > 0.6 else est.m2
			elif bayer(x, y) < cheio:
				c = est.m2 if (x % 2 == 0 and y % 2 == 0) else est.m1
			if c != "":
				im.set_pixel(x, y, L.col(c))
	# poça (acabamento: mais grossa, miolo cheio no meio e contorno lilás pontilhado na borda)
	if poca > 0.0:
		var x0 := minf(piv_x, piv_x + dx) - 12.0
		var x1 := maxf(piv_x, piv_x + dx) + 14.0
		var cx: float = (x0 + x1) * 0.5
		var rx: float = (x1 - x0) * 0.5
		for y in range(GY - 2, GY + 6):
			for x in range(int(x0) - 1, int(x1) + 2):
				var e := pow((float(x) - cx) / rx, 2.0) + pow((float(y) - (GY + 1.5)) / 3.8, 2.0)
				if e > 1.0 or im.get_pixel(x, y).a > 0.0:
					continue
				var c := ""
				if e > 0.72:
					if bayer(x, y) < 0.6 * poca:
						c = est.cont if e > 0.86 else est.borda
				elif bayer(x, y) < (0.92 - e * 0.4) * poca:
					c = est.m2 if (x % 2 == 0 and y % 2 == 0) else est.m1
				if c != "":
					im.set_pixel(x, y, L.col(c))
	return im

func eco_fx(im: Image, punho: Vector2, dirx := 1.0) -> void:
	for kk in 4:
		var y0 := int(punho.y) - 5 + kk * 3
		var x1 := punho.x - dirx * (8 + kk * 2)
		var x0 := x1 - dirx * (14 + (kk % 2) * 6)
		var n := int(absf(x1 - x0))
		for t in n:
			var x := int(x0 + dirx * t)
			if (t + kk) % 2 == 0 and inb(x, y0) and im.get_pixel(x, y0).a == 0.0:
				im.set_pixel(x, y0, L.col(SOMBRA.cont if t > n / 2 else SOMBRA.borda))
	for a in [-2.4, -1.6, -0.8, 0.0, 0.8, 1.6]:
		var dv := Vector2.from_angle(a) * dirx
		for t in range(6, 11):
			var p: Vector2 = punho + dv * t
			if inb(int(p.x), int(p.y)):
				im.set_pixel(int(p.x), int(p.y), L.col("white" if t < 8 else SOMBRA.cont))

# ================================================================================================ prancha
func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func scaled(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func compor(fundo: Image, frente: Image) -> Image:
	var c: Image = fundo.duplicate()
	c.blend_rect(frente, Rect2i(0, 0, W, H), Vector2i.ZERO)
	return c
