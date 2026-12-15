extends RefCounted
## Fase 10e1 (Artista de Personagens): BIBLIOTECA do MESTRE IMPOSSÍVEL "O MESTRE E A SOMBRA" (conceito e amostra).
## Mesmo caminho da PRENSA (tools/art/ciborgue10d2_lib.gd) e do urso v2: corpo por massas (elipses, cápsulas, polígonos)
## num mapa de partes, braços e pernas por IK de 2 ossos com comprimento FIXO por personagem, volume pela luz única
## (cima e frente) com campo de distância de cada parte e do corpo inteiro, rampas de material, contorno 1 px só na
## silhueta, sombra de contato entre partes, cabeças à mão como dados, detalhes por pose. Só cores da paleta (pixel_lib),
## sem modulate.
##
## A SOMBRA não é o mestre escurecido: é a MÁSCARA de uma pose do mestre (a mesma pose, ou a do golpe com o braço
## esticado), maior 1,12x, atrás dele, desenhada pixel a pixel com:
##   - contorno 1 px de cor própria (lilás na proposta A) sempre cheio no corpo e pontilhado perto do chão;
##   - miolo escuro em xadrez (ink/p0) com pixels VAZADOS por matriz de Bayer (transparência por pixel), mais vazado
##     perto do chão e enquanto ela ainda está deitada ("solta do chão");
##   - "levantar": a máscara de pé é projetada no chão (deitada para trás, comprida) e vai ficando em pé (k 0,12 -> 1).
## A sombra sai sempre dos pés do mestre (poça pontilhada ligando os dois): lê como "a sombra DELE".
##
## Quadro de trabalho W x H, desenhado virado para a DIREITA (o jogo espelha: no jogo ele olha para a ESQUERDA).

const W := 220
const H := 156
const GY := 146
const LV := Vector2(0.55, -0.83)

var L
var CS: Dictionary = {}     # figurino/proporção do personagem atual
var COXA := 25.0
var CANELA := 24.0
var BR := 19.0
var AB := 18.0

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

# ================================================================================================ cabeças à mão
## Perfil 3/4 para a DIREITA. Legenda comum: '#' pele | '%' material do chapéu/roupa | D sombra da pele | K sombra funda
## h luz forte | E orelha (sombra) | e olho | w branco do olho | r sobrancelha | n narina | l boca | m bigode/barba claro |
## M bigode/barba escuro | g cabelo | G cabelo claro | B faixa do quepe | v aba | q distintivo | o aro dos óculos | O lente
##
## A (O VIGIA): quepe de vigia azul desbotado com aba curta e distintivo de latão; rosto comprido e seco, maçã funda,
## sobrancelha branca curta e grossa, bigode grisalho aparado, cabelo branco raspado na nuca. 18 x 20.
const HEAD_A := [
	".....%%%%%%%%.....",
	"...%%%%%%%%%%%%...",
	"..%%%%%%%%%%%%%%..",
	"..%%%%%%%%%qq%%%..",
	"..%%%%%%%%%qq%%%%.",
	"..BBBBBBBBBBBBBBvvv",
	"..gG#####hhhh##vv.",
	"..gG####hhhhh###..",
	"..gEE###hhhhrrrr..",
	"..gEhE####hhDwe##.",
	"..gEE#####hDD###..",
	"...gE####hDD####n.",
	"...g####DK#D####..",
	"...gD##DK##DMmmmM.",
	"....D##D##DMmmmmM.",
	"....DD##D##Dllll..",
	".....D####D#D##...",
	".....DD########...",
	"......DDDD####....",
	"........DDDD......",
]
const HEAD_A_GOLPE := [
	".....%%%%%%%%.....",
	"...%%%%%%%%%%%%...",
	"..%%%%%%%%%%%%%%..",
	"..%%%%%%%%%qq%%%..",
	"..%%%%%%%%%qq%%%%.",
	"..BBBBBBBBBBBBBBvvv",
	"..gG#####hhhh##vv.",
	"..gG####hhhhrr##..",
	"..gEE###hhhhhrrrr.",
	"..gEhE####hhDDe##.",
	"..gEE#####hDD###..",
	"...gE####hDD####n.",
	"...g####DK#D####..",
	"...gD##DK##DMmmmM.",
	"....D##D##DMmmmmM.",
	"....DD##D##Dlwwl..",
	".....D####D#D##...",
	".....DD########...",
	"......DDDD####....",
	"........DDDD......",
]
## olhos fechados, respira (a janela: ele espera a sombra voltar)
const HEAD_A_FECHA := [
	".....%%%%%%%%.....",
	"...%%%%%%%%%%%%...",
	"..%%%%%%%%%%%%%%..",
	"..%%%%%%%%%qq%%%..",
	"..%%%%%%%%%qq%%%%.",
	"..BBBBBBBBBBBBBBvvv",
	"..gG#####hhhh##vv.",
	"..gG####hhhhh###..",
	"..gEE###hhhhrrrr..",
	"..gEhE####hhD#####",
	"..gEE#####hDDee#..",
	"...gE####hDD####n.",
	"...g####DK#D####..",
	"...gD##DK##DMmmmM.",
	"....D##D##DMmmmmM.",
	"....DD##D##D#ll#..",
	".....D####D#D##...",
	".....DD########...",
	"......DDDD####....",
	"........DDDD......",
]
const FIX_A := {"B": "b0", "v": "ink", "q": "y0", "g": "g1", "G": "g3", "D": "sk0", "K": "br0", "h": "sk2", "E": "sk0",
	"e": "ink", "w": "cream", "r": "cream", "n": "br0", "l": "br0", "m": "g3", "M": "g1"}

## B (O FAIXA DESBOTADA): careca larga, coroa de cabelo branco curto, barba branca curta e quadrada, testa marcada,
## orelha grande. 19 x 19.
const HEAD_B := [
	"......#hhhhh.......",
	"....##hhhhhhh##....",
	"...###hhhhhh####...",
	"..####hhhhh######..",
	"..#####hhh#DD#####.",
	"..GG########DD####.",
	"..GG#############..",
	"..GEE#######rrrrr#.",
	"..GEhE#####hDwe###.",
	"..GEE######DD####..",
	"..GGE#####hDD####n.",
	"...GG####DK######..",
	"...GmM##DK##DMmmm..",
	"...MmmmMMmmmMlllm..",
	"....MmmmmmmmmmmmM..",
	".....MmmmmmmmmmM...",
	"......MMmmmmmMM....",
	"........MMMMM......",
	"...................",
]
const FIX_B := {"G": "g3", "D": "sk0", "K": "br0", "h": "sk2", "E": "sk0", "e": "ink", "w": "cream", "r": "white",
	"n": "br0", "l": "br0", "m": "cream", "M": "g2"}

## C (O PEQUENO): cabelo grisalho penteado de lado, óculos redondos de aro escuro, bigodinho, cara redonda e séria. 15 x 16.
const HEAD_C := [
	"....gGGGGg.....",
	"..gGGGGGGGGg...",
	".gGGgGGGGGGGg..",
	".gggGG####GGg..",
	".gg#####hhhh#..",
	".gE####hhhhhh#.",
	".EhE#hhoooooo..",
	".EE###hoOOwe#o.",
	"..E###hooooo##.",
	"..D####DD####n.",
	"..DD####DMmmM..",
	"...D####D#ll#..",
	"...DD#######...",
	"....DDD####....",
	"......DDD......",
	"...............",
]
const FIX_C := {"g": "g1", "G": "g2", "D": "sk0", "K": "br0", "h": "sk2", "E": "sk0", "e": "ink", "w": "white", "o": "ink",
	"O": "b3", "n": "br0", "l": "br0", "m": "g2", "M": "g1"}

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
const P_FAIXA := 21

# ================================================================================================ figurinos
## A = O VIGIA (alto, seco), B = O FAIXA DESBOTADA (baixo, largo), C = O PEQUENO (baixinho; a sombra é que é grande)
func figurino(st: String) -> Dictionary:
	match st:
		"A":
			return {"st": "A", "coxa": 25.0, "canela": 24.0, "br": 19.0, "ab": 18.0, "top": "coat", "manga": "coat",
				"calca": "pants", "pe": "boot", "cabeca": HEAD_A, "fix": FIX_A, "mb": "cap", "coat": true,
				"r_perna": [7.0, 5.5, 4.5], "r_braco": [4.6, 3.8, 3.0], "lanterna": true}
		"B":
			return {"st": "B", "coxa": 21.0, "canela": 20.0, "br": 17.0, "ab": 16.0, "top": "gi", "manga": "gi",
				"calca": "gi", "pe": "bare", "cabeca": HEAD_B, "fix": FIX_B, "mb": "skin", "coat": false,
				"r_perna": [8.5, 7.0, 5.5], "r_braco": [6.0, 5.0, 4.0], "lanterna": false}
		_:
			return {"st": "C", "coxa": 17.0, "canela": 16.0, "br": 14.0, "ab": 13.0, "top": "white", "manga": "white",
				"calca": "gray", "pe": "shoe", "cabeca": HEAD_C, "fix": FIX_C, "mb": "skin", "coat": false,
				"r_perna": [5.5, 4.5, 3.5], "r_braco": [3.8, 3.2, 2.6], "lanterna": false}

# ================================================================================================ montagem
var ult := {}        # pontos do último quadro (mãos, punho, pés) para efeitos e para a sombra

## escala uma pose (e os ossos) em volta do pivô do chão; usada para a sombra maior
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

func build(st: String, P: Dictionary, so_mascara := false) -> void:
	reset()
	CS = figurino(st)
	var s: float = float(P.get("escala", 1.0))
	var sa: float = float(P.get("estica", 1.0))
	COXA = CS.coxa * s; CANELA = CS.canela * s
	BR = CS.br * s; AB = CS.ab * s
	var rp: Array = CS.r_perna
	var rb: Array = CS.r_braco
	var hip: Vector2 = P.hip
	# ---- perna de lá
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, 1.0)
	cap(P_PERNA_F, P.hipF, kF[0], rp[0] * s, rp[1] * s, CS.calca)
	cap(P_PERNA_F, kF[0], kF[1], rp[1] * s, rp[2] * s, CS.calca)
	pe(P_PE_F, kF[1], float(P.get("calcF", 0.0)), s)
	# ---- braço de lá
	var aF: Array = ik(P.shF, P.hF, BR, AB, float(P.sF))
	if P.get("far", "back") == "back":
		braco(P_BRACO_F, P_ANTE_F, P_MAO_F, P.shF, aF, P.get("maoF", "punho"), s, 0.92)
	# ---- casaco: aba de trás (atrás da perna de cá)
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, 1.0)
	if CS.coat:
		# aba de trás: casaco de meia-coxa, cai quase reto; no passo ela balança para trás com o joelho de lá
		var kfm: Vector2 = kF[0]
		var hy: float = hip.y + 19.0 * s
		var swb: float = clampf((kfm.x - hip.x + 10.0 * s) * 0.35, -8.0 * s, 3.0 * s)
		poly(P_ABA_F, [hip + V(-11, -8) * s, hip + V(2, -8) * s, V(hip.x + 1.0 * s, hy), V(hip.x - 13.0 * s + swb, hy + 1.0 * s),
			V(hip.x - 12.0 * s, hip.y + 4.0 * s)], "coat")
	# ---- quadril e perna de cá
	ell(P_QUADRIL, hip + V(0, 1) * s, V(10, 6.5) * s, 0, CS.calca)
	cap(P_PERNA_N, P.hipN, kN[0], rp[0] * s, rp[1] * s, CS.calca)
	cap(P_PERNA_N, kN[0], kN[1], rp[1] * s, rp[2] * s, CS.calca)
	pe(P_PE_N, kN[1], float(P.get("calcN", 0.0)), s)
	# ---- tronco
	var peito: Array = P.peito
	var bar: Array = P.barriga
	var top: String = CS.top
	ell(P_TRONCO, bar[0], bar[1], 0, top)
	ell(P_TRONCO, peito[0], peito[1], peito[2], top)
	cap(P_TRONCO, P.shN + V(1, 0) * s, P.shF + V(-1, 0) * s, 4.5 * s, 4.0 * s, top)
	var pc: Vector2 = peito[0]
	var bv: Vector2 = bar[0]
	if CS.coat:
		# saia do casaco por cima das coxas: a barra acompanha os joelhos
		# aba da frente: meia-coxa; a borda da frente acompanha o joelho de cá (abre no passo)
		var kn: Vector2 = kN[0]
		var hy2: float = hip.y + 19.0 * s
		var swf: float = clampf((kn.x - hip.x - 14.0 * s) * 0.4, -2.0 * s, 6.0 * s)
		ell(P_SAIA, hip + V(0, -3) * s, V(11.5, 6.0) * s, 0, "coat")
		poly(P_SAIA, [hip + V(-4, -8) * s, hip + V(12, -8) * s, V(hip.x + 13.0 * s, hip.y + 5.0 * s),
			V(hip.x + 14.0 * s + swf, hy2), V(hip.x + 0.0 * s + swf * 0.5, hy2 + 1.0 * s), V(hip.x - 3.0 * s, hip.y + 4.0 * s)], "coat")
		# abertura do casaco: a camisa por baixo (cunha da gola até o cinto)
		poly(P_PEITO, [pc + V(4, -11) * s, pc + V(11, -9) * s, pc + V(10, 4) * s, bv + V(8, 6) * s, bv + V(4, 6) * s,
			pc + V(4, 0) * s], "shirt")
	elif st == "B":
		# o gi trespassado: lapela em V até a faixa
		poly(P_PEITO, [pc + V(1, -11) * s, pc + V(11, -9) * s, pc + V(6, 2) * s], "skin")
	elif st == "C":
		pass
	# ---- cinto / faixa
	if st == "B":
		cap(P_FAIXA, hip + V(-12, -7) * s, hip + V(13, -8) * s, 2.6 * s, 2.6 * s, "belt")
	else:
		cap(P_CINTO, hip + V(-11, -7) * s, hip + V(12, -8) * s, 1.7 * s, 1.7 * s, "leather")
	if CS.lanterna:
		var lt: Vector2 = hip + V(11, -6) * s
		cap(P_LANTERNA, lt, lt + V(3, 7) * s, 2.0 * s, 2.0 * s, "steel")
		cap(P_LANTERNA, lt + V(3, 7) * s, lt + V(4.5, 10) * s, 3.0 * s, 3.4 * s, "brass")
	# ---- gola levantada (atrás da cabeça) e pescoço
	var pcz: Array = P.pescoco
	if CS.coat:
		poly(P_GOLA, [pcz[0] + V(-7, 3) * s, pcz[0] + V(-6, -8) * s, pcz[0] + V(-1, -6) * s, pcz[0] + V(3, 2) * s], "coat")
	cap(P_PESCOCO, pcz[0], pcz[1], 3.8 * s, 3.4 * s, "skin")
	if CS.coat:
		poly(P_GOLA, [pcz[0] + V(-1, 5) * s, pcz[0] + V(2, -2) * s, pcz[0] + V(6, 1) * s, pc + V(5, -8) * s], "coat")
	if st == "C":
		# colarinho branco
		cap(P_GOLA, pcz[0] + V(-3, 1) * s, pcz[0] + V(4, 2) * s, 2.0 * s, 2.0 * s, "white")
	# ---- cabeça (na sombra maior, a cabeça vira forma: escala por elipse)
	var hrows: Array = P.get("head_rows", CS.cabeca)
	if s == 1.0:
		head(P_CABECA, hrows, P.cab, CS.fix, CS.mb)
	else:
		var hw := float((hrows[0] as String).length())
		var hh := float(hrows.size())
		for r in hrows.size():
			for ci in (hrows[r] as String).length():
				if (hrows[r] as String)[ci] == ".":
					continue
				var p0 := Vector2((P.cab as Vector2i).x, (P.cab as Vector2i).y)
				var q := p0 + Vector2(ci, r) * s
				for yy in range(int(q.y), int(ceil(q.y + s))):
					for xx in range(int(q.x), int(ceil(q.x + s))):
						put(xx, yy, P_CABECA, "skin")
		var _u := hw + hh
	if P.get("far", "back") == "front":
		braco(P_BRACO_F, P_ANTE_F, P_MAO_F, P.shF, aF, P.get("maoF", "punho"), s, 0.92)
	# ---- braço de cá (o que dá o golpe); a sombra pode esticar
	var aN: Array = ik(P.shN, P.hN, BR * sa, AB * sa, float(P.sN))
	braco(P_BRACO_N, P_ANTE_N, P_MAO_N, P.shN, aN, P.get("maoN", "punho"), s, 1.0)
	ult = {"aN": aN, "aF": aF, "kN": kN, "kF": kF}
	if so_mascara:
		return
	shade()
	contatos()
	detalhes(st, P, aN, aF, kN, kF)

func braco(idb: int, ida: int, idm: int, sh: Vector2, a: Array, mao: String, s: float, kk: float) -> void:
	var rb: Array = CS.r_braco
	var el: Vector2 = a[0]
	var wr: Vector2 = a[1]
	var manga: String = CS.manga
	cap(idb, sh, el, rb[0] * s * kk, rb[1] * s * kk, manga)
	# manga até o meio do antebraço (vigia e gi); camisa arregaçada até o cotovelo (C)
	var corte := 0.5 if CS.st != "C" else 0.08
	var mid: Vector2 = el.lerp(wr, corte)
	cap(ida, el, mid, rb[1] * s * kk, rb[1] * s * kk * 0.95, manga)
	cap(ida, mid, wr, rb[2] * s * kk, rb[2] * s * kk * 0.9, "skin")
	var d: Vector2 = (wr - el).normalized()
	var mm := "skin"
	if mao == "faca":
		# mão aberta de faca: dedos juntos para cima, a palma de lado
		var up := d.rotated(-1.25)
		boxr(idm, wr + d * 1.5 * s + up * 3.0 * s, up, 4.2 * s, 2.0 * s, 1.2, mm)
		cap(idm, wr, wr + d * 2.0 * s, 2.4 * s, 2.4 * s, mm)
	elif mao == "solta":
		cap(idm, wr, wr + d * 5.0 * s, 2.6 * s, 2.0 * s, mm)
	else:
		boxr(idm, wr + d * 2.5 * s, d, 3.4 * s, 3.3 * s, 1.5, mm)
	if CS.st == "A":
		cap(idm, wr - d * 1.0 * s, wr + d * 1.2 * s, rb[2] * s * kk + 0.6, rb[2] * s * kk + 0.6, "wrap")

## pé: botina (A), descalço (B), sapato (C). calc = calcanhar no ar (o pé de trás empurra)
func pe(id: int, ank: Vector2, calc: float, s: float) -> void:
	var m := "boot"
	if CS.pe == "bare":
		m = "skin"
	elif CS.pe == "shoe":
		m = "pants"
	var k := s * (0.8 if CS.pe == "shoe" else 1.0)
	if calc > 0.5:
		var toe := ank + V(7, 5) * k
		cap(id, ank + V(-1, 0) * k, toe, 3.6 * k, 2.4 * k, m)
		cap(id, toe + V(-3, 0) * k, toe + V(2, 0) * k, 2.2 * k, 2.2 * k, m)
	else:
		cap(id, ank + V(0, -1) * k, ank + V(0, 2) * k, 3.8 * k, 3.8 * k, m)
		poly(id, [ank + V(-4, 0) * k, ank + V(4, -1) * k, ank + V(10, 2) * k, ank + V(11, 5.5) * k, ank + V(-4, 5.5) * k], m)

func detalhes(st: String, P: Dictionary, aN: Array, aF: Array, kN: Array, kF: Array) -> void:
	var hip: Vector2 = P.hip
	var pc: Vector2 = (P.peito as Array)[0]
	var bv: Vector2 = (P.barriga as Array)[0]
	# solas no chão
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		var calc: float = float(P.get("calcF" if kk == kF else "calcN", 0.0))
		if calc < 0.5 and ank.y > GY - 12:
			for x in range(int(ank.x) - 4, int(ank.x) + 11):
				px(x, GY, "ink")
				if CS.pe == "boot":
					px(x, GY - 1, "d1")
	if st == "A":
		# casaco: lapelas claras, botões de latão, bolso, costura das costas, barra pespontada
		linha(pc + V(4, -10), pc + V(4, 0), "br3", P_TRONCO)
		linha(pc + V(4, 0), bv + V(4, 5), "br1", P_TRONCO)
		for t in [0.0, 0.5, 1.0]:
			var b: Vector2 = (pc + V(3, -4)).lerp(bv + V(3, 3), t)
			pv(b, "y0", P_TRONCO); pv(b + V(0, 1), "br1", P_TRONCO)
		linha(pc + V(-9, -6), bv + V(-8, 6), "br1", P_TRONCO)
		pesponto(P_SAIA, "br3", 4)
		# dobras do pano (vincos) e borda da frente clara
		var hyd: float = hip.y + 18.0
		var kn2: Vector2 = kN[0]
		var swd: float = clampf((kn2.x - hip.x - 14.0) * 0.4, -2.0, 6.0)
		linha(hip + V(5, 2), V(hip.x + 6 + swd * 0.6, hyd), "br1", P_SAIA)
		linha(hip + V(-6, 3), V(hip.x - 7, hyd - 1), "br1", P_ABA_F)
		linha(V(hip.x + 12, hip.y + 5), V(hip.x + 13 + swd, hyd - 1), "br3", P_SAIA)
		# punhos da manga
		for a in [aN, aF]:
			var c: Vector2 = (a[0] as Vector2).lerp(a[1], 0.5)
			var nn: Vector2 = ((a[1] as Vector2) - (a[0] as Vector2)).normalized().orthogonal()
			linha(c + nn * 4.0, c - nn * 4.0, "br1", P_ANTE_N if a == aN else P_ANTE_F)
		# camisa: gola canoa
		linha(pc + V(5, -10), pc + V(9, -9), "g0", P_PEITO)
		# fivela do cinto
		var fv := hip + V(3, -8)
		pv(fv, "y1", P_CINTO); pv(fv + V(1, 0), "y0", P_CINTO); pv(fv + V(0, 1), "y0", P_CINTO); pv(fv + V(1, 1), "br1", P_CINTO)
		# lanterna: lente (acesa = branco e amarelo; apagada = vidro escuro)
		var lt: Vector2 = hip + V(11, -6)
		var acesa: bool = P.get("lanterna", false)
		# alça no cinto, lente na ponta (acesa = branco/amarelo; apagada = vidro escuro)
		pv(lt + V(-1, -2), "br2", P_CINTO); pv(lt + V(0, -2), "br2", P_CINTO)
		for o in [V(3, 12), V(4, 12), V(5, 12), V(6, 11), V(2, 11)]:
			pv(lt + o, "y2" if acesa else "st0", P_LANTERNA)
		if acesa:
			pv(lt + V(4, 11), "white", P_LANTERNA); pv(lt + V(5, 11), "y2", P_LANTERNA)
			# brilho em volta da lente e poça de luz no chão à frente (pontilhada, fina)
			var lc := lt + V(4.5, 13.5)
			for a in [-0.2, 0.5, 1.2, 1.9, 2.6]:
				var dv := Vector2.from_angle(a)
				traco_fx(lc + dv * 3.0, lc + dv * 5.0, "y2" if a > 0.3 and a < 2.0 else "y1")
			var pc0 := V(lc.x + 10, GY + 1)
			for y in range(GY - 1, GY + 4):
				for x in range(int(pc0.x) - 16, int(pc0.x) + 17):
					var e := pow((x - pc0.x) / 16.0, 2.0) + pow((y - pc0.y) / 2.6, 2.0)
					if e <= 1.0 and bayer(x, y) < 0.55 - 0.35 * e:
						fxp(x, y, "y1" if e < 0.35 else "y0")
		# botinas: biqueira e cadarço
		for kk in [kF, kN]:
			var ank: Vector2 = kk[1]
			pv(ank + V(8, 3), "g1"); pv(ank + V(2, 0), "g0"); pv(ank + V(3, 1), "g0")
		# calça: vinco
		for kk in [[P.hipN, kN, P_PERNA_N], [P.hipF, kF, P_PERNA_F]]:
			var kn: Array = kk[1]
			linha((kn[0] as Vector2) + V(1, 3), (kn[0] as Vector2).lerp(kn[1], 0.8) + V(1, 0), "ink", kk[2])
		# faixa das mãos: volta escura no meio da faixa, nós dos dedos
		for a in [[aN, P_MAO_N], [aF, P_MAO_F]]:
			var aa: Array = a[0]
			var d: Vector2 = ((aa[1] as Vector2) - (aa[0] as Vector2)).normalized()
			var nn := d.orthogonal()
			linha((aa[1] as Vector2) + nn * 3.0, (aa[1] as Vector2) - nn * 3.0, "g1", a[1])
	elif st == "B":
		# lapela do gi, faixa desbotada com fios brancos, no_ e pontas
		linha(pc + V(1, -11), pc + V(6, 2), "g1", P_TRONCO)
		linha(pc + V(2, -11), pc + V(7, 2), "white", P_TRONCO)
		for x in range(int(hip.x) - 12, int(hip.x) + 13):
			if hashf(x, 3, 9) < 0.35:
				px(x, int(hip.y) - 8, "g3", P_FAIXA)
		var no_ := hip + V(8, -8)
		cap(P_FAIXA, no_ + V(0, 1), no_ + V(-2, 10), 1.4, 1.2, "belt")
		cap(P_FAIXA, no_ + V(1, 1), no_ + V(4, 9), 1.4, 1.2, "belt")
		pv(no_, "g2", P_FAIXA)
		# remendos e costura do gi
		pesponto(P_PERNA_N, "g2", 5)
		for p in [V(-6, 2), V(-5, 3), V(-4, 2)]:
			pv(bv + p, "g1", P_TRONCO)
		# dedos dos pés
		for kk in [kF, kN]:
			var ank: Vector2 = kk[1]
			for xx in [7, 9]:
				pv(ank + V(xx, 4), "sk0")
	else:
		# camisa social: botões, bolso, manga arregaçada; cinto; sapato engraxado
		for t in [0.1, 0.45, 0.8]:
			pv((pc + V(5, -8)).lerp(bv + V(4, 4), t), "g2", P_TRONCO)
		linha(pc + V(-3, -4), pc + V(1, -4), "g3", P_TRONCO)
		for a in [[aN, P_ANTE_N], [aF, P_ANTE_F]]:
			var aa: Array = a[0]
			var c: Vector2 = (aa[0] as Vector2).lerp(aa[1], 0.1)
			var nn: Vector2 = ((aa[1] as Vector2) - (aa[0] as Vector2)).normalized().orthogonal()
			linha(c + nn * 3.0, c - nn * 3.0, "g2", a[1])
		for kk in [kF, kN]:
			var ank: Vector2 = kk[1]
			pv(ank + V(5, 1), "g1"); pv(ank + V(6, 1), "g2")
		var fv := hip + V(3, -8)
		pv(fv, "y0", P_CINTO)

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

# ================================================================================================ a sombra
## estilos de sombra por proposta: contorno, borda de dentro (lado da luz), miolo (xadrez), cinto (B: a faixa da sombra
## continua PRETA; é a piada)
const SOMBRA := {
	"A": {"cont": "p2", "borda": "p1", "m1": "ink", "m2": "p0", "cheio": 1.0},
	"B": {"cont": "g3", "borda": "g1", "m1": "ink", "m2": "d1", "cheio": 1.0},
	"C": {"cont": "b2", "borda": "b1", "m1": "ink", "m2": "b0", "cheio": 0.9},
}

## máscara da pose (1 = corpo), e máscara da faixa (B) para desenhar sólida
func mascara(st: String, P: Dictionary) -> Array:
	build(st, P, true)
	var m := PackedByteArray()
	m.resize(W * H)
	var f := PackedByteArray()
	f.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] != 0 else 0
		f[i] = 1 if lab[i] == P_FAIXA else 0
	return [m, f]

## desenha a sombra numa imagem W x H. dx = deslocamento (negativo = atrás dele); k = quanto está em pé (0,12 deitada no
## chão, 1 de pé); piv_x = x dos pés do mestre (a poça liga os dois); fio = vazado extra (0 = normal).
func sombra(st: String, mk: Array, dx: float, k: float, piv_x: float, vazio := 0.0) -> Image:
	var est: Dictionary = SOMBRA[st]
	var m: PackedByteArray = mk[0]
	var fx: PackedByteArray = mk[1]
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var lean := (1.0 - k) * 0.75
	# máscara projetada
	var q := PackedByteArray()
	q.resize(W * H)
	var qf := PackedByteArray()
	qf.resize(W * H)
	var qh := PackedFloat32Array()
	qh.resize(W * H)
	for y in range(0, GY + 1):
		for x in W:
			var h := float(GY - y) / k
			var sy := int(round(GY - h))
			var sx := int(round(x - dx + h * lean))
			if sy < 0 or sx < 0 or sx >= W:
				continue
			var j := sy * W + sx
			if m[j] == 1:
				q[y * W + x] = 1
				qf[y * W + x] = fx[j]
				qh[y * W + x] = h
	var dq := dist_field(q)
	for y in range(0, GY + 1):
		for x in W:
			var i := y * W + x
			if q[i] == 0:
				continue
			var h := qh[i]
			# quanto do miolo fica cheio: perto do chão e deitada, mais vazado
			var subida := clampf(h / 34.0, 0.0, 1.0)
			var cheio: float = float(est.cheio) * (0.3 + 0.7 * subida) * (0.45 + 0.55 * k) - vazio
			var d := dq[i]
			var c := ""
			if d <= 1.0:
				# contorno: cheio no corpo, pontilhado no pé (solta do chão)
				if subida > 0.25 or bayer(x, y) < 0.5 + subida:
					c = est.cont
				if vazio > 0.3 and bayer(x, y) > 1.0 - vazio:
					c = ""
			elif qf[i] == 1:
				c = "ink"
			elif d <= 2.0 and h > 14:
				c = est.borda if (x + y) % 2 == 0 or subida > 0.6 else est.m2
			elif bayer(x, y) < cheio:
				# xadrez ralo (1 em 4 é p0): escuro de longe, "tecido de sombra" de perto
				c = est.m2 if (x % 2 == 0 and y % 2 == 0) else est.m1
			if c != "":
				im.set_pixel(x, y, L.col(c))
	# poça: liga os pés do mestre aos pés da sombra (no chão, pontilhada)
	var x0 := int(minf(piv_x, piv_x + dx)) - 10
	var x1 := int(maxf(piv_x, piv_x + dx)) + 12
	for y in range(GY - 1, GY + 4):
		for x in range(x0, x1):
			var cx: float = (float(x0) + float(x1)) * 0.5
			var rx: float = (float(x1) - float(x0)) * 0.5
			var e := pow((float(x) - cx) / rx, 2.0) + pow((float(y) - (GY + 1.0)) / 2.6, 2.0)
			if e <= 1.0 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < 0.62 - e * 0.3:
				im.set_pixel(x, y, L.col(est.m2 if (x + y) % 3 == 0 else est.m1))
	return im

## o eco: rastro e estalo do golpe da sombra (na cor do contorno dela; nunca as cores do jogador)
func eco_fx(im: Image, st: String, punho: Vector2, dirx := 1.0) -> void:
	var est: Dictionary = SOMBRA[st]
	for kk in 4:
		var y0 := int(punho.y) - 5 + kk * 3
		var x1 := punho.x - dirx * (8 + kk * 2)
		var x0 := x1 - dirx * (14 + (kk % 2) * 6)
		var n := int(absf(x1 - x0))
		for t in n:
			var x := int(x0 + dirx * t)
			if (t + kk) % 2 == 0 and inb(x, y0) and im.get_pixel(x, y0).a == 0.0:
				im.set_pixel(x, y0, L.col(est.cont if t > n / 2 else est.borda))
	# estalo: 6 riscos curtos em volta do punho
	for a in [-2.4, -1.6, -0.8, 0.0, 0.8, 1.6]:
		var dv := Vector2.from_angle(a) * dirx
		for t in range(6, 11):
			var p: Vector2 = punho + dv * t
			if inb(int(p.x), int(p.y)):
				im.set_pixel(int(p.x), int(p.y), L.col("white" if t < 8 else est.cont))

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

## junta: sombra por baixo, mestre por cima
func compor(fundo: Image, frente: Image) -> Image:
	var c: Image = fundo.duplicate()
	c.blend_rect(frente, Rect2i(0, 0, W, H), Vector2i.ZERO)
	return c
