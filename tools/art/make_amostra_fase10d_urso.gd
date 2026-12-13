extends SceneTree
## 10d1 (Artista de Personagens): AMOSTRA do URSO, adversário do torneio secreto (docs/fases/fase10d-escopo.md §3.3, E3).
## Só amostra para o dono aprovar: NÃO registra nada no manifest e NÃO gera a folha completa.
##
## Como ele luta (E3) e como cada pose lê pela SILHUETA:
##   - 4 PATAS = guarda: massa HORIZONTAL e baixa, cabeça abaixo da corcunda, boca fechada.
##   - EM PÉ = aviso (~1 s antes da patada): massa VERTICAL, o dobro da altura, braços abertos no alto, garras abertas,
##     orelhas para trás e boca aberta. É a única pose alta: não dá para confundir com nada.
##   - PATADA = pesada: o corpo inteiro cai para a frente em diagonal, a pata da frente desce na altura da cabeça do
##     lutador, a perna de trás empurra, rastro do arco vindo do alto (de onde ele estava em pé).
##   - ARRANHÃO = rápido e leve: ele NÃO levanta. Continua baixo, apoiado em 3 patas, e a pata da frente varre baixo com as
##     garras abertas (3 riscos). Baixo = arranhão; alto = patada. A patada nunca vem de 4.
##
## Como é feito (mesmo processo de acabamento do Bento 9b e do Visitante 10c1, adaptado para quadrúpede):
##  1. Corpo inteiro por formas (elipses e cápsulas com raio que afina) num mapa de PARTES (tronco, 4 membros, cabeça);
##     membros com comprimento fixo por pose (ombro-cotovelo-pata).
##  2. VOLUME pela luz única (de cima e da frente): campo de distância do CORPO INTEIRO misturado com o de CADA membro
##     conforme desce o osso. Assim o ombro não ganha emenda e o antebraço continua redondo. Pontilhado só na passagem.
##  3. PELO: franja recortada só nas bordas que ficam "a favor do pelo" (barriga, traseiro, nuca, atrás das pernas),
##     tufos internos curtos (ponta clara + traço escuro) seguindo o sentido do pelo, pontas douradas no lombo
##     (urso-pardo "grisalho"). Pernas mais escuras que o corpo, focinho mais claro e grisalho.
##  4. Contorno 1 px só na silhueta; entre partes, sombra de contato (nunca risco preto).
##  5. CABEÇA desenhada à mão como dados (3 versões no mesmo encaixe): calma (guarda), rosnando (arranhão) e urrando
##     (em pé e patada: orelhas para trás, focinho franzido, dentes). Garras desenhadas por código (3 tons de chifre).
##  6. Roupa de lutador inscrito: calção azul com faixa branca e cós, fita de punho encardida nas patas da frente e
##     o BRINCO DE IDENTIFICAÇÃO amarelo na orelha (a "ficha" dele, lê de longe).
## Só cores da paleta do jogo (pixel_lib.gd), sem modulate.
##
## Quadro de trabalho 176x144, pivô (95,138) depois de espelhar = entre as patas de trás, na sola, virado para a ESQUERDA
## como no jogo (desenhado para a direita e espelhado).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10d_urso.gd -- <repo> [<saida>]
## Grava docs/arte/mockups/fase10d_urso_amostra.png (640x360) e fase10d_urso_amostra_x3.png (as 4 poses em 3x); com <saida>,
## grava lá e acrescenta zoom5_N.png de conferência.

const W := 176
const H := 144
const GY := 138
const LV := Vector2(0.55, -0.83)

var L
var R := ""

# ================================================================================================ rampas (escuro -> claro)
const FUR := ["br0", "br1", "br2", "br3"]
const LEG := ["d1", "br0", "br1", "br2"]
const MUZ := ["br1", "br2", "br3", "br3"]
const MUZ_BIAS := 0.12
const SHORTS := ["b0", "b1", "b2", "b3"]   # cetim: contraste maior que o pelo
const STRIPE := ["g2", "g3", "cream", "white"]
const BAND := ["g1", "g2", "g3", "cream"]
const TAPE := ["g1", "g2", "g3", "cream"]

# ids das partes
const FAR_HIND := 1
const FAR_FRONT := 2
const TORSO := 3
const NEAR_HIND := 4
const NEAR_FRONT := 5
const HEAD := 7
const CLAW := 8

# ================================================================================================ cabeças (à mão)
## Perfil para a DIREITA, 34 colunas. Âncora = canto de cima à esquerda. Nuca nas colunas 0–4 (some no pescoço).
## # pelo (volume pela luz) | u focinho (volume) | D sombra funda br0 | d mecha br1 | K sombra d1 | h luz br3 | U luz y0
## w brilho do olho
## i dentro da orelha | T/t brinco de identificação (y1/y0) | e olho | N/n/q nariz (ink/d2/g1 brilho)
## x boca/garganta | g gengiva | r língua | k dente | W presa
const HEAD_CALM := [
	"........D###",
	".......D#ii##...######",
	"......##iii#####hhhhhh##",
	".....###Ki##T#####hhhhhhh#",
	"....########Tt#############",
	"...#########t###############",
	"..###################DDDDdUUU",
	".#####################deewuuuUU",
	".######################dduuuuuqN",
	"#########################uuuuqNNN",
	"##############d#########uuuuuuNNNN",
	"#############d#d#######uuuuuuuNNnN",
	"######d#####d######D##uuuuuuuuuu#",
	"####d#########d###Dxxxxxxxxxxxxu",
	"#######d###d#######Duuuuuuuuu#",
	"#############d######duuuuuuD",
	"##########d####DDDDDDDDDD",
	"############d#dddddddd",
	"#########d###########",
	".##########d########",
	".##################",
	"....#..#..#..#..#",
	"...##..#...#...#",
	"",
]
## Urrando: orelhas deitadas para trás, sobrancelha baixa, focinho franzido, boca aberta com presas.
const HEAD_ROAR := [
	"",
	"..#######.......######",
	"..##iii#########hhhhhh##",
	"...Ki##T##########hhhhhhh#",
	"....###Tt##################",
	"...#########################",
	"..##################DDDDDDUDU",
	".#####################DeeDuDDUU",
	".######################dduDuuuqN",
	"#########################uuuuqNNN",
	"##############d#########uuuuuuNNNN",
	"#############d#d#######uuuuuuuNNnN",
	"######d#####d######DDuuuuuuuuuuu#",
	"####d#########d###DxxkgkgkgkgWWu",
	"#######d###d#######xxxxxxxxxxWx",
	"#############d#####xxxxrrrxxxx",
	"##########d####DDDDDxxrrrrrrxx",
	"############d#ddddddxrrrrrrrrW",
	"#########d###########xkgkgkgWx",
	".##########d####D#####uuuuuuuu",
	".###############Duuuuuuuuuuu",
	"....#..#..#..#..#Duuuuuuu",
	"...##..#...#...#...DDDDD",
	"",
]
const HEAD_FIX := {"D": "br0", "K": "d1", "d": "br1", "h": "br3", "U": "y0", "w": "g3", "i": "d2", "T": "y1", "t": "y0", "e": "ink", "N": "ink", "n": "d2",
	"q": "g1", "x": "ink", "g": "r1", "r": "r2", "k": "cream", "W": "white"}

func head_snarl() -> Array:
	# calma com as orelhas meio deitadas, a sobrancelha baixa e a presa de cima à mostra (arranhão)
	var rows: Array = HEAD_CALM.duplicate()
	rows[6] = "..##################DDDDDDdUUU"
	rows[7] = ".#####################DeeDuuuUU"
	rows[13] = "####d#########d###DxxxxxxxkWxxxu"
	rows[14] = "#######d###d#######DuuuuuuuWu#"
	return rows

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var uu := PackedFloat32Array()     # posição ao longo do membro (0 raiz .. 1 pata)
var wl := PackedFloat32Array()     # peso do volume LOCAL (0 = só o corpo inteiro)
var fixc := PackedStringArray()    # cor fixa (cabeça, garras)
var outc := PackedStringArray()    # cor final
var fx_px := {}                    # efeitos (sem contorno): Vector2i -> cor
var flows := {}                    # id -> sentido do pelo
var head_rect := Rect2i()          # onde a cabeça foi desenhada (desenho para a direita)
var dobras := []                   # vincos do calção: [p0, p1]
var bones := {}                    # id -> [a, b, c]

func reset() -> void:
	lab.resize(W * H); lab.fill(0)
	mat.resize(W * H); mat.fill("")
	uu.resize(W * H); uu.fill(0.0)
	wl.resize(W * H); wl.fill(0.0)
	fixc.resize(W * H); fixc.fill("")
	outc.resize(W * H); outc.fill("")
	fx_px = {}
	flows = {}
	bones = {}
	dobras = []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func inb(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func put(x: int, y: int, id: int, m: String, u: float, w: float) -> void:
	if not inb(x, y) or y > GY:   # nada passa da sola
		return
	var i := y * W + x
	lab[i] = id
	mat[i] = m
	uu[i] = u
	wl[i] = w
	fixc[i] = ""

func idat(x: int, y: int) -> int:
	return lab[y * W + x] if inb(x, y) else 0

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[y % 4][x % 4]) + 0.5) / 16.0

func smooth(a: float, b: float, t: float) -> float:
	var k := clampf((t - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

# ================================================================================================ formas
func ell(id: int, m: String, c: Vector2, r: Vector2, rot := 0.0, u := 0.0, w := 0.0) -> void:
	var ext := int(ceil(maxf(r.x, r.y))) + 1
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-deg_to_rad(rot))
			if (q.x / r.x) * (q.x / r.x) + (q.y / r.y) * (q.y / r.y) <= 1.0:
				put(x, y, id, m, u, w)

## Cápsula com raio que afina de ra a rb; u vai de u0 a u1 ao longo.
func cap(id: int, m: String, a: Vector2, b: Vector2, ra: float, rb: float, u0 := 0.0, u1 := 0.0) -> void:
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
			var rr := lerpf(ra, rb, t)
			if p.distance_to(a + d * t) <= rr:
				var u := lerpf(u0, u1, t)
				put(x, y, id, m, u, smooth(0.18, 0.55, u))

## Membro de 3 pontos (raiz, junta, ponta) + pata. Comprimentos fixos vêm das poses.
func limb(id: int, a: Vector2, b: Vector2, c: Vector2, ra: float, rb: float, rc: float, paw_c: Vector2, paw_r: Vector2, paw_rot := 0.0) -> void:
	cap(id, "limb", a, b, ra, rb, 0.0, 0.5)
	cap(id, "limb", b, c, rb * 0.98, rc, 0.5, 0.92)
	ell(id, "limb", paw_c, paw_r, paw_rot, 1.0, 1.0)
	bones[id] = [a, b, c]
	flows[id] = (c - a).normalized()

## Cabeça desenhada à mão: '#' e 'u' ganham volume; o resto é cor fixa.
func head(rows: Array, tl: Vector2i) -> void:
	for r in rows.size():
		var s: String = rows[r]
		for cidx in s.length():
			var ch := s[cidx]
			if ch == ".":
				continue
			var x := tl.x + cidx
			var y := tl.y + r
			var w := clampf((cidx - 2) / 5.0, 0.0, 1.0)
			if ch == "#":
				put(x, y, HEAD, "fur", 0.0, w)
			elif ch == "u":
				put(x, y, HEAD, "muz", 0.0, 1.0)
			else:
				put(x, y, HEAD, "fix", 0.0, 1.0)
				fixc[y * W + x] = HEAD_FIX[ch]
	flows[HEAD] = V(-0.35, 1.0).normalized()
	var mw := 0
	for r in rows:
		mw = maxi(mw, (r as String).length())
	head_rect = Rect2i(tl.x, tl.y, mw, rows.size())

## Calção: pixels do quadril (tronco e coxas) até o cós; perto do cós vira cós, ao longo da linha vira faixa.
func calcao(c: Vector2, up: Vector2, waist: float, rad: float, s0: Vector2, s1: Vector2) -> void:
	for y in H:
		for x in W:
			var i := y * W + x
			if not lab[i] in [TORSO, NEAR_HIND, FAR_HIND]:
				continue
			if lab[i] != TORSO and uu[i] > 0.42:
				continue
			var p := Vector2(x + 0.5, y + 0.5)
			var s := (p - c).dot(up)
			if s > waist or p.distance_to(c) > rad:
				continue
			var m := "shorts"
			if s > waist - 3.0:
				m = "band"
			else:
				var d := s1 - s0
				var t := clampf((p - s0).dot(d) / d.length_squared(), 0.0, 1.0)
				if p.distance_to(s0 + d * t) <= 1.3 and lab[i] != FAR_HIND:
					m = "stripe"
			mat[i] = m

## Franja de pelo: pontas para fora só nas bordas a favor do pelo.
func franja(ids: Array, seed: int, dens := 0.42) -> void:
	var add := []
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if not id in ids or not mat[i] in ["fur", "limb"]:
				continue
			var n := Vector2.ZERO
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if (dx != 0 or dy != 0) and idat(x + dx, y + dy) == 0:
						n += Vector2(dx, dy)
			if n.length() < 0.5:
				continue
			n = n.normalized()
			var f: Vector2 = flows.get(id, V(0, 1))
			if n.dot(f) < 0.25:
				continue
			if hashf(x, y, seed) > dens:
				continue
			var dvec := (n * 0.45 + f * 0.55).normalized()
			var ln := 1 + (1 if hashf(x, y, seed + 7) > 0.45 else 0)
			for k in range(1, ln + 1):
				var q := Vector2(x + 0.5, y + 0.5) + dvec * float(k)
				add.append([int(floor(q.x)), int(floor(q.y)), id, mat[i], uu[i], wl[i]])
	for a in add:
		if inb(a[0], a[1]) and a[1] < GY and lab[a[1] * W + a[0]] == 0:
			put(a[0], a[1], a[2], a[3], a[4], a[5])

# ================================================================================================ volume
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

func mask_of(ids: Array) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] in ids else 0
	return m

## Luz (lam) e peso de borda (e) num ponto do campo.
func light_at(d: PackedFloat32Array, x: int, y: int, rr: float) -> Vector2:
	var dc := func(xx: int, yy: int) -> float:
		if not inb(xx, yy):
			return 0.0
		return minf(d[yy * W + xx], rr + 1.0)
	var g := Vector2(dc.call(x + 1, y) - dc.call(x - 1, y), dc.call(x, y + 1) - dc.call(x, y - 1))
	g += 0.5 * Vector2(dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1), dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1))
	g += 0.5 * Vector2(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1), -(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1)))
	var lam := 0.0
	if g.length() > 0.01:
		lam = (-g.normalized()).dot(LV)
	var e := clampf(1.0 - (d[y * W + x] - 1.0) / rr, 0.0, 1.0)
	e = e * (0.4 + 0.6 * e)
	return Vector2(lam, e)

func ramp_of(i: int, x: int, y: int) -> Array:
	var m := mat[i]
	if m == "limb":
		# o membro nasce com a cor do corpo e escurece descendo (pernas de urso-pardo)
		var u := uu[i]
		if u < 0.36 or (u < 0.52 and bayer(x, y) > (u - 0.36) / 0.16):
			return FUR
		return LEG
	match m:
		"fur": return FUR
		"muz": return MUZ
		"shorts": return SHORTS
		"band": return BAND
		"stripe": return STRIPE
		"tape": return TAPE
	return FUR

func shade() -> void:
	var dg := dist_field(mask_of([TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	var dl := {}
	for id in [FAR_HIND, FAR_FRONT, NEAR_HIND, NEAR_FRONT, HEAD]:
		dl[id] = dist_field(mask_of([id]))
	# centro e tamanho de cada parte (luz grande: a parte de cima e da frente acende, a de baixo e de trás apaga)
	var cen := {}
	var ext := {}
	var acc := {}
	for y in H:
		for x in W:
			var id0 := lab[y * W + x]
			if id0 == 0:
				continue
			if not acc.has(id0):
				acc[id0] = [Vector2.ZERO, 0, 9999, -1, 9999, -1]
			var a: Array = acc[id0]
			a[0] += Vector2(x, y); a[1] += 1
			a[2] = mini(a[2], x); a[3] = maxi(a[3], x); a[4] = mini(a[4], y); a[5] = maxi(a[5], y)
	for id0 in acc:
		var a: Array = acc[id0]
		cen[id0] = a[0] / float(a[1])
		ext[id0] = maxf(6.0, 0.5 * maxf(float(a[3] - a[2]), float(a[5] - a[4])))
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix":
				continue
			var lg := light_at(dg, x, y, 15.0)
			var v := 0.0
			var bias := 0.0
			if id == FAR_HIND or id == FAR_FRONT:
				var ll := light_at(dl[id], x, y, 6.0)
				v = ll.x * ll.y
				bias = -0.34
			elif id == TORSO:
				v = lg.x * lg.y
			else:
				var ll2 := light_at(dl[id], x, y, 6.0 if id != HEAD else 9.0)
				v = lerpf(lg.x * lg.y, ll2.x * ll2.y, wl[i])
			v += 0.2 * clampf((Vector2(x, y) - cen[id]).dot(LV) / ext[id], -1.0, 1.0)
			if mat[i] in ["shorts", "band", "stripe"]:
				bias -= 0.1
				v *= 1.5
			var rp := ramp_of(i, x, y)
			var n := rp.size()
			if mat[i] == "muz":
				bias += MUZ_BIAS
			var val := 0.6 + 0.55 * v + bias + (bayer(x, y) - 0.5) * 0.05
			outc[i] = rp[clampi(int(val * n), 0, n - 1)]

func ramp_with(c: String) -> Array:
	for rp in [FUR, LEG, MUZ, SHORTS, STRIPE, BAND, TAPE]:
		if c in rp:
			return rp
	return []

func darken(i: int, n := 1) -> void:
	var c := outc[i]
	if c == "":
		return
	var rp := ramp_of(i, i % W, i / W)
	var k := rp.find(c)
	if k < 0:
		rp = ramp_with(c)
		k = rp.find(c)
	if k < 0:
		return
	outc[i] = rp[clampi(k - n, 0, rp.size() - 1)]

func lighten(i: int) -> void:
	var c := outc[i]
	var rp := ramp_of(i, i % W, i / W)
	var k := rp.find(c)
	if k < 0:
		return
	outc[i] = rp[clampi(k + 1, 0, rp.size() - 1)]

## Sombra de contato: o que está atrás escurece 1 tom encostado no que está na frente.
func contatos() -> void:
	var dk := []
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix":
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id or j == CLAW:
					continue
				var jj: int = (y + o.y) * W + (x + o.x)
				var behind := false
				if id in [FAR_HIND, FAR_FRONT] and not j in [FAR_HIND, FAR_FRONT]:
					behind = true
				elif id == TORSO and j in [NEAR_HIND, NEAR_FRONT] and uu[jj] > 0.3:
					behind = true
				elif id == TORSO and j == HEAD and o.y < 0:
					behind = true
				elif id == HEAD and j in [NEAR_FRONT] and uu[jj] > 0.2:
					behind = true
				if behind:
					dk.append(i)
					break
	# barra do calção: a barra escurece e o pelo logo abaixo pega a sombra
	for y in range(1, H - 1):
		for x in W:
			var i := y * W + x
			if mat[i] in ["shorts", "stripe"] and lab[i + W] != 0 and not mat[i + W] in ["shorts", "stripe", "band"] and mat[i + W] != "fix":
				dk.append(i)
				dk.append(i + W)
	for i in dk:
		darken(i)

## Tufos internos: ponta clara + traço escuro curto no sentido do pelo, só longe da borda.
func tufos(seed: int) -> void:
	var dbg := dist_field(mask_of([FAR_HIND, FAR_FRONT, TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	for gy in range(0, H, 4):
		for gx in range(0, W, 5):
			var x := gx + int(hashf(gx, gy, seed) * 4.0)
			var y := gy + int(hashf(gx, gy, seed + 3) * 3.0)
			if not inb(x, y):
				continue
			var i := y * W + x
			var id := lab[i]
			if id == 0 or not mat[i] in ["fur", "limb"] or dbg[i] < 2.5:
				continue
			if hashf(x, y, seed + 11) > 0.72:
				continue
			var f: Vector2 = flows.get(id, V(0, 1))
			var base := Vector2(x + 0.5, y + 0.5)
			var ln := 2 + (1 if hashf(x, y, seed + 5) > 0.5 else 0)
			for k in range(0, ln):
				var q := base + f * float(k)
				var qx := int(floor(q.x))
				var qy := int(floor(q.y))
				if inb(qx, qy) and lab[qy * W + qx] == id and mat[qy * W + qx] == mat[i]:
					darken(qy * W + qx)
			var tip := base - f
			var tx := int(floor(tip.x))
			var ty := int(floor(tip.y))
			if inb(tx, ty) and lab[ty * W + tx] == id and mat[ty * W + tx] == mat[i]:
				var c := outc[ty * W + tx]
				if c in ["br1", "br2"]:
					lighten(ty * W + tx)

## Pontas douradas no alto do lombo e da cabeça (urso-pardo grisalho).
func pontas_douradas(seed: int) -> void:
	for y in range(1, H):
		for x in W:
			var i := y * W + x
			if not lab[i] in [TORSO, HEAD, NEAR_FRONT, NEAR_HIND] or mat[i] in ["fix", "muz", "shorts", "band", "stripe", "tape"]:
				continue
			if outc[i] != "br3":
				continue
			var up_bg := idat(x, y - 1) == 0 or idat(x, y - 2) == 0
			if up_bg and hashf(x, y, seed) < 0.55:
				outc[i] = "y0"

## Fita de punho nas patas da frente.
func fita(id: int) -> void:
	for i in W * H:
		if lab[i] == id and mat[i] == "limb" and uu[i] >= 0.80 and uu[i] <= 0.91:
			mat[i] = "tape"

## Garras: n garras saindo da borda da pata no sentido dir, abertas em leque, curvando para baixo.
func garras(c: Vector2, rpaw: float, dir: Vector2, n: int, spread: float, ln: float, curl := 18.0) -> void:
	for k in n:
		var a := 0.0 if n == 1 else lerpf(-spread * 0.5, spread * 0.5, float(k) / float(n - 1))
		var d := dir.normalized().rotated(deg_to_rad(a))
		var p := c + d * (rpaw - 0.5)
		var steps := int(ceil(ln))
		for s in range(steps + 1):
			var t := float(s) / float(maxi(steps, 1))
			var dd := d.rotated(deg_to_rad(curl * t))
			var q := p + dd * float(s)
			var x := int(floor(q.x))
			var y := int(floor(q.y))
			if not inb(x, y):
				continue
			var col := "g2"
			if t > 0.3:
				col = "g3"
			if t > 0.6:
				col = "cream"
			if t > 0.85:
				col = "white"
			put(x, y, CLAW, "fix", 1.0, 1.0)
			fixc[y * W + x] = col

func garras_chao(front_x: float, n: int) -> void:
	for k in n:
		var x := int(front_x) - k * 3
		for p in [[x, GY - 1, "g2"], [x + 1, GY - 1, "g3"], [x + 1, GY, "g3"], [x + 2, GY, "cream"]]:
			if inb(p[0], p[1]) and lab[p[1] * W + p[0]] in [0, NEAR_FRONT, NEAR_HIND, FAR_FRONT, FAR_HIND]:
				var was: int = lab[p[1] * W + p[0]]
				if was == 0 or (p[0] >= int(front_x) - k * 3):
					put(p[0], p[1], CLAW, "fix", 1.0, 1.0)
					fixc[p[1] * W + p[0]] = p[2]

# ================================================================================================ efeitos (sem contorno)
func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y) and lab[y * W + x] == 0:
		fx_px[Vector2i(x, y)] = c

## Rastro do arco da patada: 3 linhas concêntricas que afinam.
func rastro(c: Vector2, r: float, a0: float, a1: float) -> void:
	var cols := ["white", "cream", "b3"]
	for k in 3:
		var rr := r + float(k) * 2.0
		var steps := int(absf(a1 - a0) * rr / 40.0)
		for s in steps:
			var t := float(s) / float(steps)
			var a := deg_to_rad(lerpf(a0, a1, t))
			var p := c + Vector2(cos(a), sin(a)) * rr
			# o arco nasce fino (1 linha) e engrossa até a pata (3 linhas)
			if t < 0.12 + 0.2 * float(k):
				continue
			fxp(int(floor(p.x)), int(floor(p.y)), cols[k])

## Riscos do arranhão: 3 traços paralelos.
func riscos(p0: Vector2, d: Vector2, n: int, ln: float) -> void:
	var dn := d.normalized()
	var nn := Vector2(-dn.y, dn.x)
	for k in n:
		var b := p0 + nn * float(k) * 4.0 + dn * float(k) * 1.0
		var steps := int(ln)
		for s in steps:
			var t := float(s) / float(steps)
			var q := b + dn * float(s)
			var c := "white" if (t > 0.25 and t < 0.75) else ("y2" if t <= 0.25 else "cream")
			fxp(int(floor(q.x)), int(floor(q.y)), c)
			if t > 0.2 and t < 0.6:
				fxp(int(floor(q.x + nn.x)), int(floor(q.y + nn.y)), "y1")

# ================================================================================================ poses (desenho para a DIREITA)
## Comprimentos fixos: pata de trás 22/14 (coxa/canela), pata da frente 21/13 (braço/antebraço).
func pose_quatro() -> void:
	reset()
	limb(FAR_HIND, V(57, 100), V(63, 120), V(61, 133), 12, 8, 6.5, V(64, 135.2), V(8.5, 3.0))
	limb(FAR_FRONT, V(85, 101), V(82, 120), V(83, 132), 11, 9, 8, V(87, 135.2), V(9, 3.2))
	ell(TORSO, "fur", V(45, 104), V(20, 16.5))
	ell(TORSO, "fur", V(68, 104), V(24, 16.5))
	ell(TORSO, "fur", V(93, 98), V(19, 21))
	cap(TORSO, "fur", V(100, 98), V(115, 104), 13, 11)
	flows[TORSO] = V(-0.6, 0.8).normalized()
	limb(NEAR_HIND, V(45, 100), V(52, 120), V(49, 133), 14, 9, 7.5, V(53, 135.2), V(10.5, 3.4))
	head(HEAD_CALM, Vector2i(106, 90))
	limb(NEAR_FRONT, V(98, 99), V(102, 119), V(104, 132), 13, 10, 9, V(109, 135.2), V(10, 3.5))
	calcao(V(46, 103), V(1, 0), 14.0, 18.0, V(49, 88), V(53, 116))
	dobras = [[V(57, 108), V(55, 116)], [V(40, 110), V(36, 116)], [V(31, 95), V(29, 101)]]
	fita(NEAR_FRONT)
	fita(FAR_FRONT)
	franja([TORSO, NEAR_HIND, FAR_HIND, NEAR_FRONT, FAR_FRONT, HEAD], 1)
	acabamento(1)
	garras_chao(119, 3)
	garras_chao(96, 2)
	garras_chao(63, 3)

func pose_em_pe() -> void:
	reset()
	limb(FAR_HIND, V(61, 98), V(59, 118), V(60, 133), 12, 8, 6.5, V(65, 135.2), V(9, 3.0))
	limb(FAR_FRONT, V(63, 50), V(49, 40), V(47, 27), 10, 8, 7, V(47, 23), V(6, 6.5), -10)
	ell(TORSO, "fur", V(66, 96), V(18, 16))
	ell(TORSO, "fur", V(71, 78), V(19.5, 19))
	ell(TORSO, "fur", V(72, 60), V(18, 16))
	ell(TORSO, "fur", V(70, 49), V(18, 11))
	cap(TORSO, "fur", V(71, 46), V(74, 36), 12.5, 11)
	flows[TORSO] = V(-0.15, 1.0).normalized()
	limb(NEAR_HIND, V(70, 98), V(76, 118), V(74, 133), 13, 9, 7.5, V(79, 135.2), V(10.5, 3.4))
	head(HEAD_ROAR, Vector2i(63, 19))
	limb(NEAR_FRONT, V(79, 52), V(99, 49), V(107, 32), 11, 9, 8, V(109, 28), V(6.5, 7), 25)
	calcao(V(66, 95), V(0.05, -1).normalized(), 8.0, 21.0, V(71, 89), V(75, 113))
	dobras = [[V(66, 104), V(70, 114)], [V(58, 92), V(55, 100)]]
	fita(NEAR_FRONT)
	fita(FAR_FRONT)
	franja([TORSO, NEAR_HIND, FAR_HIND, NEAR_FRONT, FAR_FRONT, HEAD], 2)
	acabamento(2)
	sombra_arco(V(74, 59), V(17, 13), 15.0, 110.0)
	sombra_arco(V(72, 79), V(19, 12), 20.0, 120.0)
	garras(V(109, 28), 6.5, V(0.7, -1), 4, 70, 4.0, 25)
	garras(V(47, 23), 6.0, V(0.2, -1), 4, 70, 4.0, 25)
	garras_chao(90, 3)
	garras_chao(74, 2)

func pose_patada() -> void:
	reset()
	limb(FAR_HIND, V(55, 98), V(45, 116), V(36, 131), 12, 8, 6.5, V(38, 134.8), V(9, 3.2), 8)
	limb(FAR_FRONT, V(83, 63), V(68, 56), V(57, 46), 10, 8, 7, V(54, 43), V(6, 6), -40)
	ell(TORSO, "fur", V(60, 95), V(18, 16), -30)
	ell(TORSO, "fur", V(72, 80), V(19.5, 18.5), -35)
	ell(TORSO, "fur", V(84, 67), V(18, 16), -35)
	ell(TORSO, "fur", V(90, 59), V(17, 12), -30)
	cap(TORSO, "fur", V(92, 57), V(101, 50), 12.5, 11)
	flows[TORSO] = V(-0.55, 0.85).normalized()
	limb(NEAR_HIND, V(65, 98), V(80, 113), V(82, 133), 13, 9, 7.5, V(87, 135.2), V(10.5, 3.4))
	head(HEAD_ROAR, Vector2i(92, 32))
	limb(NEAR_FRONT, V(95, 62), V(113, 68), V(128, 76), 11, 9, 8, V(132, 78), V(7.5, 6.5), 25)
	calcao(V(60, 94), V(0.55, -0.83).normalized(), 11.0, 21.0, V(64, 86), V(78, 108))
	dobras = [[V(66, 100), V(72, 110)], [V(50, 92), V(46, 98)]]
	fita(NEAR_FRONT)
	fita(FAR_FRONT)
	franja([TORSO, NEAR_HIND, FAR_HIND, NEAR_FRONT, FAR_FRONT, HEAD], 3)
	acabamento(3)
	garras(V(132, 78), 7.0, V(1, 0.5), 4, 60, 4.0, 25)
	garras(V(54, 43), 5.5, V(-0.8, -0.6), 3, 50, 3.0, -15)
	garras_chao(97, 3)
	rastro(V(95, 62), 44.0, -95.0, 12.0)

func pose_arranhao() -> void:
	reset()
	limb(FAR_HIND, V(57, 100), V(63, 120), V(61, 133), 12, 8, 6.5, V(64, 135.2), V(8.5, 3.0))
	limb(FAR_FRONT, V(86, 97), V(90, 117), V(92, 132), 11, 9, 8, V(96, 135.2), V(9, 3.2))
	ell(TORSO, "fur", V(45, 104), V(20, 16.5))
	ell(TORSO, "fur", V(68, 101), V(24, 16.5), -8)
	ell(TORSO, "fur", V(92, 92), V(19, 21))
	cap(TORSO, "fur", V(98, 91), V(108, 89), 13, 11)
	flows[TORSO] = V(-0.6, 0.8).normalized()
	limb(NEAR_HIND, V(45, 100), V(52, 120), V(49, 133), 14, 9, 7.5, V(53, 135.2), V(10.5, 3.4))
	head(head_snarl(), Vector2i(101, 75))
	limb(NEAR_FRONT, V(97, 100), V(118, 112), V(138, 106), 13, 10, 9, V(143, 104), V(6.5, 7.5), -25)
	calcao(V(46, 103), V(1, 0), 14.0, 18.0, V(49, 88), V(53, 116))
	dobras = [[V(57, 108), V(55, 116)], [V(40, 110), V(36, 116)], [V(31, 95), V(29, 101)]]
	fita(NEAR_FRONT)
	fita(FAR_FRONT)
	franja([TORSO, NEAR_HIND, FAR_HIND, NEAR_FRONT, FAR_FRONT, HEAD], 4)
	acabamento(4)
	garras(V(143, 104), 7.0, V(1, -0.35), 4, 75, 4.5, 25)
	garras_chao(105, 3)
	garras_chao(63, 3)
	riscos(V(155, 88), V(0.35, 1), 3, 18.0)

## Dobra de anatomia: escurece 1 tom do tronco ao longo de um arco de elipse (embaixo do peito, barriga).
func sombra_arco(c: Vector2, r: Vector2, a0: float, a1: float) -> void:
	var seen := {}
	var steps := int(absf(a1 - a0) * maxf(r.x, r.y) / 30.0)
	for s in steps + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(s) / float(steps)))
		var x := int(floor(c.x + cos(a) * r.x))
		var y := int(floor(c.y + sin(a) * r.y))
		var key := Vector2i(x, y)
		if seen.has(key) or not inb(x, y) or lab[y * W + x] != TORSO or not mat[y * W + x] in ["fur"]:
			continue
		seen[key] = true
		darken(y * W + x)

func acabamento(seed: int) -> void:
	shade()
	contatos()
	for d in dobras:
		var a: Vector2 = d[0]
		var b: Vector2 = d[1]
		var n := int(a.distance_to(b))
		for k in n + 1:
			var q := a.lerp(b, float(k) / float(maxi(n, 1)))
			var i := int(q.y) * W + int(q.x)
			if inb(int(q.x), int(q.y)) and mat[i] == "shorts":
				darken(i)
	tufos(seed * 13)
	pontas_douradas(seed * 7)

## Imagem final: corpo + contorno só na silhueta + efeitos. Desenho para a direita.
func render() -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0:
				continue
			var c := fixc[i] if mat[i] == "fix" else outc[i]
			if c == "":
				c = "br1"
			im.set_pixel(x, y, L.col(c))
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				continue
			var touch := false
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if idat(x + o.x, y + o.y) != 0:
					touch = true
			if touch:
				im.set_pixel(x, y, L.col("ink"))
	for k in fx_px:
		var p: Vector2i = k
		if im.get_pixel(p.x, p.y).a == 0.0:
			im.set_pixel(p.x, p.y, L.col(fx_px[k]))
	return im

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

## Só o corpo (sem efeitos) para medir.
func bbox_corpo() -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	# +1 de contorno em volta
	return Rect2i(x0 - 1, y0 - 1, x1 - x0 + 3, y1 - y0 + 3)

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func painel(im: Image, r: Rect2i, chao_y: int) -> void:
	L.R(im, r.position.x, r.position.y, r.size.x, r.size.y, "b0")
	L.R(im, r.position.x, chao_y + 1, r.size.x, r.end.y - chao_y - 1, "d1")
	for x in range(r.position.x, r.end.x):
		im.set_pixel(x, chao_y + 1, L.col("d2"))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	var conferir := false
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
		conferir = true
	L = load(R + "tools/art/pixel_lib.gd").new()
	var nomes := ["4 PATAS", "EM PÉ", "PATADA", "ARRANHÃO"]
	var fns := [pose_quatro, pose_em_pe, pose_patada, pose_arranhao]
	var fr := []        # virados para a esquerda (como no jogo)
	var caixas := []    # caixa do corpo (sem efeito), já espelhada
	var alturas := []
	var cabecas := []   # retângulo da cabeça (com contorno) no quadro espelhado
	for k in 4:
		(fns[k] as Callable).call()
		var bb := bbox_corpo()
		var img := flipped(render())
		fr.append(img)
		var bbf := Rect2i(W - bb.end.x, bb.position.y, bb.size.x, bb.size.y)
		caixas.append(bbf)
		var hrr := head_rect.grow(1)
		cabecas.append(Rect2i(W - hrr.end.x, hrr.position.y, hrr.size.x, hrr.size.y))
		alturas.append(GY - (bb.position.y + 1) + 1)
		print("%s: altura %d px (do chão ao topo), largura %d px, caixa x %d..%d y %d..%d" % [nomes[k], GY - (bb.position.y + 1) + 1, bb.size.x - 2, bbf.position.x + 1, bbf.end.x - 2, bbf.position.y + 1, bbf.end.y - 2])
	# conferência de paleta
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	for k in 4:
		var im0: Image = fr[k]
		for y in H:
			for x in W:
				var c := im0.get_pixel(x, y)
				if c.a > 0.0 and not pal.has(c.to_html(false)):
					print("AVISO cor fora da paleta em ", nomes[k], " ", x, ",", y)
	var player := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var pb := bbox(player)
	var p_alt := 98 - pb.position.y + 1

	# --------------------------------------------------------------------------------------- prancha 640x360
	var im := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	L.text(im, "10D - AMOSTRA DO URSO (PARA O DONO APROVAR)", 6, 4, "y1", 1, "ink")
	var sub := "VIRADO PARA A ESQUERDA, COMO NO JOGO"
	txt(im, sub, 636 - L.text_w(sub), 4, "g2")
	# A) escala do jogo, 1x: lutador + as 4 poses no mesmo chão
	var ax := 4
	var ay := 14
	var aw := 632
	var ah := 152
	var chao := ay + ah - 13
	painel(im, Rect2i(ax, ay, aw, ah), chao)
	txt(im, "1X - TAMANHO REAL", ax + 4, ay + 3, "y1")
	var larg := pb.size.x
	var rs := []
	for k in 4:
		var r2: Rect2i = bbox(fr[k]).merge(caixas[k])
		rs.append(r2)
		larg += r2.size.x
	var gap := (aw - 16 - larg) / 4
	var xx := ax + 8
	blit(im, player.get_region(pb), xx, chao - (98 - pb.position.y))
	var pl := "LUTADOR %d PX" % p_alt
	txt(im, pl, maxi(ax + 3, xx + pb.size.x / 2 - L.text_w(pl) / 2), chao + 3, "g3")
	xx += pb.size.x + gap
	for k in 4:
		var cb: Rect2i = caixas[k]
		var r2: Rect2i = rs[k]
		blit_r(im, fr[k], r2, xx, chao - (GY - r2.position.y))
		var cx := xx + (cb.position.x - r2.position.x) + cb.size.x / 2
		var nm: String = nomes[k]
		var hs := " %d PX" % alturas[k]
		var x0: int = cx - (L.text_w(nm) + L.text_w(hs)) / 2
		txt(im, nm, x0, chao + 3, "y1")
		txt(im, hs, x0 + L.text_w(nm), chao + 3, "g3")
		xx += r2.size.x + gap
	# B) 2x: as duas poses baixas (a guarda, a mais vista, e o arranhão) + cabeças em 3x
	var by := ay + ah + 3
	var bh := 360 - by - 4
	var bx := ax
	for k in [0, 3]:
		var r5: Rect2i = (rs[k] as Rect2i).grow_individual(2, 0, 2, 0)
		var cw := r5.size.x * 2 + 8
		var fl := by + bh - 10
		painel(im, Rect2i(bx, by, cw, bh), fl)
		blit(im, scaled(fr[k].get_region(r5), 2), bx + 4, fl - (GY - r5.position.y) * 2 - 1)
		txt(im, "2X - " + nomes[k], bx + 4, by + 3, "y1")
		bx += cw + 4
	# cabeças 2x (calma e urrando), recortadas do próprio quadro
	var hw := 636 - bx
	L.R(im, bx, by, hw, bh, "b0")
	txt(im, "2X - CABEÇA", bx + hw / 2 - L.text_w("2X - CABEÇA") / 2, by + 3, "y1")
	var hy := by + 16
	for k in [0, 1]:
		var hr: Rect2i = cabecas[k]
		var hz := scaled(fr[k].get_region(hr), 2)
		var hx := bx + (hw - hz.get_width()) / 2
		blit(im, hz, hx, hy)
		hy += hz.get_height() + 2
		var hl: String = ["GUARDA", "URRO"][k]
		txt(im, hl, bx + hw / 2 - L.text_w(hl) / 2, hy, "g3")
		hy += 16
	im.save_png(out + "docs/arte/mockups/fase10d_urso_amostra.png")
	print("prancha: ", out + "docs/arte/mockups/fase10d_urso_amostra.png", " lutador ", p_alt, " px")

	# --------------------------------------------------------------------------------------- folha 3x (as 4 poses)
	var tw := 0
	for k in 4:
		tw += (rs[k] as Rect2i).grow(6).size.x * 3 + 6
	var cf := Image.create_empty(tw + 6, H * 3 + 20, false, Image.FORMAT_RGBA8)
	cf.fill(L.col("d1"))
	var cx2 := 6
	for k in 4:
		var r3: Rect2i = (rs[k] as Rect2i).grow(6)
		r3.position.y = 0
		r3.size.y = H
		var card := Image.create_empty(r3.size.x, H, false, Image.FORMAT_RGBA8)
		card.fill(L.col("b0"))
		L.R(card, 0, GY + 1, r3.size.x, H - GY - 1, "d1")
		blit_r(card, fr[k], r3, 0, 0)
		blit(cf, scaled(card, 3), cx2, 14)
		txt(cf, "3X - %s (%d PX)" % [nomes[k], alturas[k]], cx2 + 4, 4, "y1")
		cx2 += r3.size.x * 3 + 6
	cf.save_png(out + "docs/arte/mockups/fase10d_urso_amostra_x3.png")

	# --------------------------------------------------------------------------------------- conferência (zoom 5x)
	if conferir:
		for k in 4:
			var r4: Rect2i = bbox(fr[k]).grow(2)
			var c4 := Image.create_empty(r4.size.x, r4.size.y, false, Image.FORMAT_RGBA8)
			c4.fill(L.col("b0"))
			blit_r(c4, fr[k], r4, 0, 0)
			scaled(c4, 5).save_png(out + "zoom5_%d.png" % k)
	quit()
