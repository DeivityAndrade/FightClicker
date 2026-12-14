extends SceneTree
## 10d1 (Artista de Personagens): AMOSTRA v2 do URSO (docs/fases/fase10d-escopo.md §3.3, E3). Só amostra: NÃO registra nada no
## manifest e NÃO gera a folha completa.
## Pedido do dono sobre a v1 (tools/art/make_amostra_fase10d_urso.gd): "deixe o urso muito melhor" e "quero mais realismo".
##  - URSO-PARDO DE VERDADE: corcunda dos ombros (o ponto mais alto de 4 patas), cabeça larga de testa alta e focinho comprido
##    e claro, orelhas pequenas e redondas, patas largas com garras longas e claras, pernas mais escuras, pelo denso.
##  - SEM ROUPA: só o brinco amarelo de identificação na orelha (a "ficha" de inscrito) e uma fita velha e esfiapada no
##    punho da pata da frente.
##  - SEM CARA DE DESENHO: olho pequeno e escuro, sem expressão humana. A ameaça vem da boca, dos dentes e das orelhas
##    deitadas para trás.
##  - POSES DE URSO: em pé ele se ergue como um urso (corpo inclinado para a frente, patas da frente meio abertas, caídas,
##    garras para baixo), não como um lutador. Alto = patada; baixo = arranhão.
##
## Como é feito (salto em relação à v1):
##  1. Corpo por massas (elipses e cápsulas) num mapa de partes, cada massa com o SENTIDO DO PELO dela (dado da pose).
##  2. Volume pela luz única (de cima e da frente): corpo inteiro + cada membro + direção da massa + faixa de luz forte no
##     alto do lombo; manchas grandes de variação do marrom (o pelo não é de uma cor só); pernas escurecem descendo o osso
##     num degradê pontilhado (sem emenda no ombro).
##  3. PELO EM MECHAS: escamas de mechas pontudas no sentido do pelo (ponta clara em cima, vão escuro embaixo), que crescem
##     no lombo e diminuem na perna; e MECHAS DESENHADAS À MÃO por pose (dados): a crista da corcunda, a juba da nuca, a
##     borda da escápula, o cotovelo, a dobra da coxa, a franja da barriga.
##  4. Franja de pontas na silhueta, a favor do pelo, com as pontas mais claras no lombo (pardo "grisalho").
##  5. Cabeça desenhada à mão como dados, 3 versões no mesmo encaixe (guarda, rosnado, urro). Garras longas em 4 tons de
##     chifre. Contorno 1 px só na silhueta; entre partes, sombra de contato.
## Só cores da paleta do jogo (pixel_lib.gd), sem modulate.
##
## Quadro de trabalho 176x144 (igual à v1), pivô (95,138) depois de espelhar = entre as patas de trás, na sola, virado para
## a ESQUERDA como no jogo (desenhado para a direita e espelhado).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10d_urso_v2.gd -- <repo> [<saida>]
## Lê docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png (gerado por make_mockup_fase10d_arena.gd -- <repo> B sem_urso)
## e fase10d_urso_amostra_x3.png (a v1). Grava fase10d_urso_amostra_v2.png (640x360), fase10d_urso_amostra_v2_x3.png,
## fase10d_urso_v1_v2.png (lado a lado) e fase10d_urso_v2_hangar.png (quadro inteiro no hangar).

const W := 176
const H := 144
const GY := 138
const LV := Vector2(0.55, -0.83)

var L
var R := ""

## Rampa única do pelo (escuro -> claro). O sombreado usa 1..5; o 0 (d1) só nas sombras de contato e no fundo da perna.
const FUR := ["d1", "br0", "br1", "br2", "br3", "y0"]
const TAPE := ["g0", "g1", "g2", "g3"]

const FAR_HIND := 1
const FAR_FRONT := 2
const TORSO := 3
const NEAR_HIND := 4
const NEAR_FRONT := 5
const HEAD := 7
const CLAW := 8

# ================================================================================================ cabeças (à mão)
## Perfil para a DIREITA, 36 colunas, âncora no canto de cima à esquerda; nuca nas colunas 0–5 (some no pescoço).
## # pelo (volume) | u focinho claro (volume) | h luz br3 | H ponta clara y0 | d mecha br1 | D sombra br0 | K sombra d1
## i dentro da orelha | T/t brinco de identificação | e olho (ink) | v reflexo do olho (d2) | N/n nariz | q/Q brilho do nariz
## x boca/garganta | g gengiva | G céu da boca | r/R língua | k dente | W presa
const HEAD_GUARDA := [
	".........hhhh",
	"........#hiih#",
	"........#iKi##...hhHhhHhH",
	".......##DD##T####hhhHhhhH#",
	"......#######Tt#####hhhhhhh#",
	".....########################",
	"....#################hhhhhh###",
	"...####################DDD##uuu",
	"..#####################heeuhhhhh#",
	".#############h########hDhuuuuuuhh",
	"##############h##########uuuuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#D#uuuuuuuuuuuNNN",
	"########D###h###d##Dxxxxxxxxxxxxxu",
	"#####h######h###D###Duuuuuuuuuu#",
	"#####h#####d##########uuuuuuu#",
	"####d######D###DDDDDDDDDDD#",
	"####D####h######h########",
	"#########h#####d#######",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
	"....#..#..#.D#..#",
]
const HEAD_URRO := [
	"",
	"",
	"......#hh........hhHhhHhH",
	"...##iiK##########hhhHhhhH#",
	"......##T###########hhhhhhh#",
	".....###Tt###################",
	"....#################hhhhhh###",
	"...####################DDDD#uuu",
	"..#####################heeuhDhhh#",
	".#############h########hhhuuuDuuhh",
	"##############h##########uuDuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#DuuuuuuuuuuuuNNN",
	"############h#######xgkgkgkgkggWW",
	"############h######xxxxxxxxxxxgW",
	"######h####d#######xxxxxxxxxxxxW",
	"######h############xxxGGGGGGGGW",
	"#####d##D###h###d##xxrrRRRrrrxW",
	"#####h######h###D###rrrrrrrrrxu",
	"#####h#####d#######xkgkgkgkgkuu",
	"####d######D####h##uuuuuuuuuuu",
	"####D####h######h###uuuuuuuu",
	"#########h#####DDDDDDDDDD",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
]
const HEAD_ROSNA := [
	"",
	"",
	"......#hh........hhhhhhhh",
	"...##iiK##D#######hhhHhhhH#",
	"......##T###########hhhhhhh#",
	".....###Tt###################",
	"....#################hhhhhh###",
	"...####################DDDD#uuu",
	"..#####################heeuhhhhh#",
	".#############h########hDhuuDuuuhh",
	"##############h##########uuuuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#D#uuuuuugkgWuNNN",
	"########D###h###d##DxxxxxxxxxxWxxu",
	"#####h######h###D###DuuuuuuuuuW#",
	"#####h#####d##########uuuuuuu#",
	"####d######D###DDDDDDDDDDD#",
	"####D####h######h########",
	"#########h#####d#######",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
	"....#..#..#.D#..#",
]
const HEAD_FIX := {"h": "br3", "H": "y0", "d": "br1", "D": "br0", "K": "d1", "i": "d2", "T": "y1", "t": "y0",
	"e": "ink", "v": "d2", "N": "ink", "n": "d1", "q": "g0", "Q": "g2", "x": "ink", "g": "r1", "G": "r0",
	"r": "r2", "R": "r3", "k": "cream", "W": "white"}

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var uu := PackedFloat32Array()     # posição ao longo do membro (0 raiz .. 1 pata)
var wl := PackedFloat32Array()     # peso do volume LOCAL
var fl := PackedVector2Array()     # sentido do pelo por pixel
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
var head_rect := Rect2i()

func reset() -> void:
	lab.resize(W * H); lab.fill(0)
	mat.resize(W * H); mat.fill("")
	uu.resize(W * H); uu.fill(0.0)
	wl.resize(W * H); wl.fill(0.0)
	fl.resize(W * H); fl.fill(Vector2(0, 1))
	fixc.resize(W * H); fixc.fill("")
	outc.resize(W * H); outc.fill("")
	fx_px = {}

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func inb(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func put(x: int, y: int, id: int, m: String, u: float, w: float, f := Vector2(0, 1)) -> void:
	if not inb(x, y) or y > GY:
		return
	var i := y * W + x
	lab[i] = id
	mat[i] = m
	uu[i] = u
	wl[i] = w
	fl[i] = f
	fixc[i] = ""

func idat(x: int, y: int) -> int:
	return lab[y * W + x] if inb(x, y) else 0

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

func smooth(a: float, b: float, t: float) -> float:
	var k := clampf((t - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

## ruído suave (manchas grandes do pelo)
func vnoise(x: float, y: float, s: int) -> float:
	var ix := int(floor(x))
	var iy := int(floor(y))
	var fx := x - ix
	var fy := y - iy
	var a := hashf(ix, iy, s)
	var b := hashf(ix + 1, iy, s)
	var c := hashf(ix, iy + 1, s)
	var d := hashf(ix + 1, iy + 1, s)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uy := fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uy)

# ================================================================================================ formas
func ell(id: int, c: Vector2, r: Vector2, rot := 0.0, f := Vector2(0, 1), u := 0.0, w := 0.0, m := "fur") -> void:
	var ext := int(ceil(maxf(r.x, r.y))) + 1
	var fn := f.normalized()
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-deg_to_rad(rot))
			if (q.x / r.x) * (q.x / r.x) + (q.y / r.y) * (q.y / r.y) <= 1.0:
				put(x, y, id, m, u, w, fn)

func cap(id: int, a: Vector2, b: Vector2, ra: float, rb: float, u0 := 0.0, u1 := 0.0, f = null, m := "fur") -> void:
	var x0 := int(minf(a.x - ra, b.x - rb)) - 1
	var x1 := int(maxf(a.x + ra, b.x + rb)) + 1
	var y0 := int(minf(a.y - ra, b.y - rb)) - 1
	var y1 := int(maxf(a.y + ra, b.y + rb)) + 1
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.001)
	var fn: Vector2 = d.normalized() if f == null else (f as Vector2).normalized()
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t := clampf((p - a).dot(d) / l2, 0.0, 1.0)
			if p.distance_to(a + d * t) <= lerpf(ra, rb, t):
				var u := lerpf(u0, u1, t)
				put(x, y, id, m, u, smooth(0.15, 0.5, u), fn)

## Membro: raiz, junta, ponta + pata. O pelo do membro corre da raiz para a pata.
func limb(id: int, a: Vector2, b: Vector2, c: Vector2, ra: float, rb: float, rc: float, paw_c: Vector2, paw_r: Vector2, paw_rot := 0.0) -> void:
	cap(id, a, b, ra, rb, 0.0, 0.5, (b - a).normalized() * 0.6 + V(0, 0.4))
	cap(id, b, c, rb * 0.98, rc, 0.5, 0.9, (c - b).normalized() * 0.6 + V(0, 0.4))
	ell(id, paw_c, paw_r, paw_rot, (paw_c - c).normalized() + V(0, 0.5), 1.0, 1.0)

func head(rows: Array, tl: Vector2i) -> void:
	var mw := 0
	for r in rows.size():
		var s: String = rows[r]
		mw = maxi(mw, s.length())
		for cidx in s.length():
			var ch := s[cidx]
			if ch == ".":
				continue
			var x := tl.x + cidx
			var y := tl.y + r
			var w := clampf((cidx - 3) / 6.0, 0.0, 1.0)
			var f := V(-0.45, 1.0).normalized() if r > 9 else V(-1.0, 0.25).normalized()
			if ch == "#":
				put(x, y, HEAD, "fur", 0.0, w, f)
			elif ch == "u":
				put(x, y, HEAD, "muz", 0.0, 1.0, V(1, 0.3).normalized())
			else:
				put(x, y, HEAD, "fix", 0.0, 1.0, f)
				fixc[y * W + x] = HEAD_FIX[ch]
	head_rect = Rect2i(tl.x, tl.y, mw, rows.size())

## Franja: pontas de pelo para fora nas bordas a favor do pelo; tufos de 2–3 px, agrupados.
func franja(seed: int, dens := 0.5) -> void:
	var add := []
	var used := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or id == CLAW or not mat[i] in ["fur"]:
				continue
			var n := Vector2.ZERO
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if (dx != 0 or dy != 0) and idat(x + dx, y + dy) == 0:
						n += Vector2(dx, dy)
			if n.length() < 0.5:
				continue
			n = n.normalized()
			var f := fl[i]
			if n.dot(f) < 0.15:
				continue
			if hashf(x, y, seed) > dens:
				continue
			var key := Vector2i(x / 3, y / 3)
			if used.has(key):
				continue
			used[key] = true
			var dvec := (n * 0.35 + f * 0.65).normalized()
			var ln := 2 + (1 if hashf(x, y, seed + 7) > 0.5 else 0)
			for k in range(1, ln + 1):
				var q := Vector2(x + 0.5, y + 0.5) + dvec * float(k)
				add.append([int(floor(q.x)), int(floor(q.y)), id, mat[i], uu[i], wl[i], f])
				if k == 1:
					# tufo com base de 2 px
					var q2 := q + Vector2(-dvec.y, dvec.x) * (1.0 if hashf(x, y, seed + 3) > 0.5 else -1.0)
					add.append([int(floor(q2.x)), int(floor(q2.y)), id, mat[i], uu[i], wl[i], f])
	for a in add:
		if inb(a[0], a[1]) and a[1] < GY and lab[a[1] * W + a[0]] == 0:
			put(a[0], a[1], a[2], a[3], a[4], a[5], a[6])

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

var val := PackedFloat32Array()    # valor de luz por pixel (0..1), guardado para as mechas

func tone_of(v: float) -> int:
	if v < 0.2:
		return 1
	if v < 0.42:
		return 2
	if v < 0.65:
		return 3
	if v < 0.93:
		return 4
	return 5

func shade(seed: int) -> void:
	val.resize(W * H)
	val.fill(0.0)
	var body := [TORSO, NEAR_HIND, NEAR_FRONT, HEAD]
	var dg := dist_field(mask_of(body))
	var dall := dist_field(mask_of([FAR_HIND, FAR_FRONT, TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	var dl := {}
	for id in [FAR_HIND, FAR_FRONT, NEAR_HIND, NEAR_FRONT, HEAD]:
		dl[id] = dist_field(mask_of([id]))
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
			if id == 0 or id == CLAW or mat[i] == "fix":
				continue
			var lg := light_at(dg, x, y, 16.0)
			var v := 0.0
			var bias := 0.0
			if id == FAR_HIND or id == FAR_FRONT:
				var ll := light_at(dl[id], x, y, 6.0)
				v = ll.x * ll.y
				bias = -0.2
			elif id == TORSO:
				v = lg.x * lg.y
			else:
				var ll2 := light_at(dl[id], x, y, 6.0 if id != HEAD else 9.0)
				v = lerpf(lg.x * lg.y, ll2.x * ll2.y, wl[i])
			v *= 0.5
			v += 0.24 * clampf((Vector2(x, y) - cen[id]).dot(LV) / ext[id], -1.0, 1.0)
			# luz forte no alto do lombo: perto da borda de cima da silhueta
			if id in [TORSO, HEAD, NEAR_FRONT, NEAR_HIND] and uu[i] < 0.4:
				var up := 0
				for k in range(1, 6):
					if idat(x, y - k) == 0:
						up = k
						break
				if up > 0:
					v += 0.2 * float(6 - up) / 5.0
			# perna escurece descendo o osso
			if mat[i] == "fur" and id in [NEAR_FRONT, NEAR_HIND, FAR_FRONT, FAR_HIND]:
				v -= 0.26 * smooth(0.3, 0.85, uu[i])
			# barriga e parte de baixo: mais escura (oclusão)
			v -= 0.1 * clampf(1.0 - dall[i] / 4.0, 0.0, 1.0) * clampf(-(LV.dot(Vector2(0, 1))), 0.0, 1.0) * 0.0
			# manchas grandes de variação do marrom
			v += 0.12 * (vnoise(x / 9.0, y / 7.0, seed) - 0.5)
			if mat[i] == "muz":
				bias += 0.32
			var vv := 0.4 + v + bias + (bayer(x, y) - 0.5) * 0.06
			val[i] = vv
			if mat[i] == "tape":
				outc[i] = TAPE[clampi(int(vv * 4.0), 0, 3)]
			else:
				outc[i] = FUR[tone_of(vv)]

func darken(i: int, n := 1) -> void:
	var c := outc[i]
	var k := FUR.find(c)
	if k >= 0:
		outc[i] = FUR[clampi(k - n, 0, FUR.size() - 1)]
		return
	k = TAPE.find(c)
	if k >= 0:
		outc[i] = TAPE[clampi(k - n, 0, TAPE.size() - 1)]

func lighten(i: int, n := 1, cap_idx := 4) -> void:
	var k := FUR.find(outc[i])
	if k >= 0:
		outc[i] = FUR[clampi(k + n, 0, maxi(cap_idx, k))]

func ok_fur(i: int) -> bool:
	return lab[i] != 0 and lab[i] != CLAW and mat[i] in ["fur", "muz"]

## Sombra de contato: o que está atrás escurece encostado no que está na frente.
func contatos() -> void:
	var dk := []
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or id == CLAW or mat[i] == "fix":
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id or j == CLAW:
					continue
				var jj: int = (y + o.y) * W + (x + o.x)
				var behind := false
				if id in [FAR_HIND, FAR_FRONT] and not j in [FAR_HIND, FAR_FRONT]:
					behind = true
				elif id == TORSO and j in [NEAR_HIND, NEAR_FRONT] and uu[jj] > 0.28:
					behind = true
				elif id == TORSO and j == HEAD and o.y < 0:
					behind = true
				elif id == HEAD and j == NEAR_FRONT and uu[jj] > 0.2:
					behind = true
				if behind:
					dk.append(i)
					break
	for i in dk:
		darken(i)

## MECHAS em escama: vão escuro em V entre as pontas e luz no alto de cada mecha, no sentido do pelo de cada pixel.
func mechas(seed: int) -> void:
	var dbg := dist_field(mask_of([FAR_HIND, FAR_FRONT, TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	var dk := []
	var lt := []
	for y in H:
		for x in W:
			var i := y * W + x
			if not ok_fur(i) or mat[i] == "muz" or dbg[i] < 1.5:
				continue
			var f := fl[i]
			var n := Vector2(-f.y, f.x)
			var big := lab[i] in [TORSO, HEAD]
			var LEN := 6.0 if big else 4.0
			var WID := 4.0 if big else 3.0
			var p := Vector2(x + 0.5, y + 0.5)
			var a := p.dot(f) + 1.3 * (vnoise(x / 6.0, y / 6.0, seed + 1) - 0.5) * LEN
			var row := floorf(a / LEN)
			var off := (WID * 0.5) if int(row) % 2 != 0 else 0.0
			var b := p.dot(n) + off
			var col := floorf(b / WID)
			var ca := a - row * LEN
			var cb := b - col * WID
			var t := absf(cb - WID * 0.5) / (WID * 0.5)   # 0 no meio da mecha, 1 na borda
			var cell := hashf(int(row), int(col), seed)
			if cell < 0.18:
				continue
			var v := val[i]
			if ca > LEN - 0.6 - t * (LEN * 0.55) and v > 0.18:
				dk.append(i)
			elif ca < 1.6 and t < 0.6 and v > 0.3 and cell > 0.45:
				lt.append(i)
	for i in dk:
		darken(i)
	for i in lt:
		lighten(i, 1, 5 if val[i] > 0.85 else 4)

## Mechas desenhadas à mão (dados da pose): cada traço é [tipo, pontos]. "crista" = luz forte com sombra embaixo;
## "dobra" = vinco escuro com luz em cima; "mecha" = mecha clara fina; "sombra" = só escurece.
func tracos(lista: Array) -> void:
	for t in lista:
		var tipo: String = t[0]
		var pts: Array = t[1]
		for s in range(pts.size() - 1):
			var a: Vector2 = pts[s]
			var b: Vector2 = pts[s + 1]
			var n := int(ceil(a.distance_to(b)))
			for k in n + 1:
				var q := a.lerp(b, float(k) / float(maxi(n, 1)))
				var x := int(floor(q.x))
				var y := int(floor(q.y))
				if not inb(x, y):
					continue
				var i := y * W + x
				if not ok_fur(i):
					continue
				match tipo:
					"crista":
						lighten(i, 1, 5)
						if inb(x, y + 1) and ok_fur(i + W):
							darken(i + W)
					"dobra":
						darken(i, 1)
						if inb(x, y - 1) and ok_fur(i - W):
							lighten(i - W, 1, 4)
					"mecha":
						lighten(i, 1, 4)
					"sombra":
						darken(i, 1)

## Pontas claras no alto do lombo (pardo grisalho): a franja e a borda de cima pegam a cor mais clara.
func pontas(seed: int) -> void:
	for y in range(1, H):
		for x in W:
			var i := y * W + x
			if not ok_fur(i) or lab[i] in [FAR_HIND, FAR_FRONT]:
				continue
			if idat(x, y - 1) != 0:
				continue
			if val[i] > 0.62 and hashf(x, y, seed) < 0.6:
				outc[i] = "y0" if val[i] > 0.78 else "br3"

## Fita velha no punho (só a pata da frente de perto), com a ponta esfiapada pendurada.
func fita(id: int, u0: float, u1: float, ponta: Vector2) -> void:
	for i in W * H:
		if lab[i] == id and mat[i] == "fur" and uu[i] >= u0 and uu[i] <= u1:
			mat[i] = "tape"
	for k in 4:
		var x := int(ponta.x) + (1 if k == 3 else 0)
		var y := int(ponta.y) + k
		if inb(x, y) and lab[y * W + x] == 0:
			put(x, y, id, "fix", 1.0, 1.0)
			fixc[y * W + x] = ["g2", "g2", "g1", "g3"][k]

## Garras longas e claras: n garras saindo da pata no sentido dir, em leque, curvando (curl graus até a ponta).
func garras(c: Vector2, rpaw: float, dir: Vector2, n: int, spread: float, ln: float, curl := 30.0) -> void:
	for k in n:
		var a := 0.0 if n == 1 else lerpf(-spread * 0.5, spread * 0.5, float(k) / float(n - 1))
		var d := dir.normalized().rotated(deg_to_rad(a))
		var p := c + d * (rpaw - 1.0)
		var steps := int(ceil(ln))
		for s in range(steps + 1):
			var t := float(s) / float(maxi(steps, 1))
			var dd := d.rotated(deg_to_rad(curl * t))
			var q := p + dd * float(s)
			var x := int(floor(q.x))
			var y := int(floor(q.y))
			if not inb(x, y) or y > GY:
				continue
			var col := "g1"
			if t > 0.2:
				col = "g3"
			if t > 0.5:
				col = "cream"
			if t > 0.8:
				col = "white"
			put(x, y, CLAW, "fix", 1.0, 1.0)
			fixc[y * W + x] = col

## Garras no chão: saem da frente da pata e encostam no chão.
func garras_chao(front_x: float, n: int, ln := 4) -> void:
	for k in n:
		var x0 := int(front_x) - k * 2
		var y0 := GY - 2 + (k % 2)
		for s in ln:
			var x := x0 + s
			var y := mini(y0 + (1 if s >= ln - 2 else 0), GY)
			var col: String = ["g1", "g3", "cream", "white", "white"][mini(s, 4)]
			if inb(x, y) and (lab[y * W + x] == 0 or s <= 1):
				put(x, y, CLAW, "fix", 1.0, 1.0)
				fixc[y * W + x] = col

# ================================================================================================ efeitos (sem contorno)
func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y) and lab[y * W + x] == 0:
		fx_px[Vector2i(x, y)] = c

## Rastro grosso da patada: faixa que engrossa até a pata (miolo branco, borda creme e azul), mais 3 linhas de velocidade.
func rastro(c: Vector2, r: float, a0: float, a1: float, larg := 6.0) -> void:
	var steps := int(absf(a1 - a0) * (r + larg) / 30.0)
	for s in steps + 1:
		var t := float(s) / float(steps)
		var a := deg_to_rad(lerpf(a0, a1, t))
		var w := larg * smooth(0.0, 0.85, t)
		var dir := Vector2(cos(a), sin(a))
		var k := 0.0
		while k <= w:
			var rr := r + k
			var p := c + dir * rr
			var rel := k / maxf(w, 0.01)
			var col := "white"
			if rel > 0.45:
				col = "cream"
			if rel > 0.8:
				col = "b3"
			if t < 0.35 and col == "white":
				col = "cream"
			fxp(int(floor(p.x)), int(floor(p.y)), col)
			k += 0.5
	# linhas de velocidade por fora do arco
	for j in 3:
		var aj := deg_to_rad(lerpf(a0, a1, 0.35 + 0.2 * float(j)))
		var dj := Vector2(cos(aj), sin(aj))
		var tg := Vector2(dj.y, -dj.x)
		var base := c + dj * (r + larg + 3.0)
		for s in range(0, 7 - j * 2):
			fxp(int(floor(base.x + tg.x * s)), int(floor(base.y + tg.y * s)), "b3")

## Rastros das garras do arranhão: arcos finos paralelos que terminam nas pontas das garras.
func rastro_garras(c: Vector2, r: float, a0: float, a1: float, n: int) -> void:
	for j in n:
		var rr := r + float(j) * 3.0
		var steps := int(absf(a1 - a0) * rr / 25.0)
		for s in steps + 1:
			var t := float(s) / float(steps)
			if t < 0.15 * float(j % 2):
				continue
			var a := deg_to_rad(lerpf(a0, a1, t))
			var p := c + Vector2(cos(a), sin(a)) * rr
			var col := "white" if t > 0.6 else ("y2" if t > 0.3 else "cream")
			fxp(int(floor(p.x)), int(floor(p.y)), col)

func velocidade(pts: Array) -> void:
	for pt in pts:
		var p: Vector2 = pt[0]
		var ln: int = pt[1]
		for s in ln:
			fxp(int(p.x) - s, int(p.y), "b2" if s > ln / 2 else "b3")

func poeira(c: Vector2, n: int, seed: int) -> void:
	for k in n:
		var o := Vector2(hashf(k, seed, 1) * 2.0 - 1.0, -hashf(k, seed, 2)) * Vector2(9, 5)
		var r := 1.0 + hashf(k, seed, 3) * 1.6
		for y in range(int(c.y + o.y - r) - 1, int(c.y + o.y + r) + 2):
			for x in range(int(c.x + o.x - r) - 1, int(c.x + o.x + r) + 2):
				var d := Vector2(x + 0.5, y + 0.5).distance_to(c + o)
				if d <= r and y <= GY:
					fxp(x, y, "g3" if d < r * 0.5 else "g2")

# ================================================================================================ poses (desenho para a DIREITA)
## Comprimentos fixos: pata de trás coxa 22 / canela 15; pata da frente braço 20 / antebraço 14.
func pose_quatro() -> Array:
	reset()
	limb(FAR_HIND, V(57, 100), V(64, 119), V(62, 132), 12, 8.5, 7, V(66, 135.4), V(9, 3.0))
	limb(FAR_FRONT, V(84, 104), V(82, 121), V(83, 132), 11.5, 9.5, 8.5, V(88, 135.3), V(9.5, 3.3))
	ell(TORSO, V(42, 104), V(19, 16.5), 0, V(-0.55, 0.85))            # garupa (mais baixa que a corcunda)
	ell(TORSO, V(66, 101), V(25, 17), -4, V(-0.85, 0.5))             # meio
	ell(TORSO, V(97, 103), V(16, 17), 0, V(-0.4, 0.9))               # peito e ombro
	ell(TORSO, V(86, 92), V(19, 19), -8, V(-0.9, 0.45))              # CORCUNDA
	cap(TORSO, V(100, 99), V(114, 107), 13.5, 11, 0, 0, V(-0.7, 0.75))  # pescoço baixo
	ell(TORSO, V(24, 97), V(2.5, 2.2), 0, V(-0.6, 0.8))              # rabo curto
	limb(NEAR_HIND, V(44, 100), V(52, 119), V(49, 132), 15, 9.5, 8, V(54, 135.3), V(11, 3.5))
	head(HEAD_GUARDA, Vector2i(110, 94))
	limb(NEAR_FRONT, V(99, 101), V(103, 120), V(104, 132), 13.5, 10.5, 9.5, V(110, 135.2), V(11, 3.6))
	fita(NEAR_FRONT, 0.78, 0.86, V(97, 125))
	franja(1)
	acabamento(1, [
		["crista", [V(70, 84), V(78, 77), V(86, 74), V(94, 75), V(102, 80)]],
		["dobra", [V(96, 86), V(92, 96), V(93, 108)]],                  # borda da escápula
		["dobra", [V(52, 88), V(46, 96), V(44, 108)]],                  # coxa contra a barriga
		["mecha", [V(80, 82), V(74, 88)]], ["mecha", [V(88, 80), V(82, 87)]], ["mecha", [V(62, 86), V(56, 92)]],
		["mecha", [V(40, 90), V(34, 96)]], ["mecha", [V(103, 92), V(99, 100)]],
		["sombra", [V(60, 116), V(70, 118), V(80, 117)]],               # barriga sobre as pernas
		["dobra", [V(102, 116), V(100, 122)]],                          # cotovelo
	])
	garras_chao(118, 3, 5)
	garras_chao(95, 2, 4)
	garras_chao(63, 3, 3)
	garras_chao(73, 2, 3)
	return []

func pose_em_pe() -> Array:
	reset()
	# pernas de trás: coxa grossa, joelho para a frente, canela, pé largo plantígrado
	limb(FAR_HIND, V(58, 100), V(70, 115), V(66, 131), 13, 8.5, 7, V(70, 135.3), V(11, 3.2))
	limb(FAR_FRONT, V(74, 58), V(86, 70), V(98, 69), 11, 9, 8, V(103, 72), V(6.5, 5.5), 30)
	ell(TORSO, V(63, 96), V(17, 17), 0, V(-0.3, 1))                  # quadril
	ell(TORSO, V(69, 80), V(19, 19), -15, V(-0.3, 1))                # barriga
	ell(TORSO, V(77, 63), V(19.5, 17), -20, V(-0.5, 0.9))            # peito largo
	ell(TORSO, V(71, 51), V(17, 12), -25, V(-0.8, 0.6))              # CORCUNDA nas costas
	cap(TORSO, V(80, 50), V(89, 40), 13.5, 11.5, 0, 0, V(-0.6, 0.8))
	ell(NEAR_HIND, V(70, 104), V(12.5, 16), -18, V(-0.2, 1), 0.2, 0.3)   # coxa grande
	limb(NEAR_HIND, V(68, 100), V(80, 115), V(77, 131), 12, 9, 7.5, V(82, 135.3), V(12, 3.4))
	head(HEAD_URRO, Vector2i(83, 19))
	limb(NEAR_FRONT, V(86, 56), V(100, 66), V(113, 64), 12, 9.5, 8.5, V(118, 67), V(7, 6), 35)
	fita(NEAR_FRONT, 0.76, 0.85, V(110, 70))
	franja(2)
	acabamento(2, [
		["crista", [V(58, 54), V(62, 46), V(68, 42), V(76, 41)]],      # corcunda pega a luz
		["mecha", [V(66, 48), V(62, 54)]], ["mecha", [V(72, 46), V(68, 52)]],
		["dobra", [V(83, 70), V(88, 76), V(90, 84)]],                    # peito sobre a barriga
		["dobra", [V(56, 86), V(56, 96)]],
		["dobra", [V(70, 92), V(76, 98), V(80, 104)]],                   # coxa
		["mecha", [V(86, 60), V(84, 66)]], ["mecha", [V(80, 64), V(78, 70)]], ["mecha", [V(74, 70), V(72, 76)]],
		["mecha", [V(80, 82), V(78, 88)]], ["mecha", [V(72, 86), V(70, 92)]],
		["sombra", [V(84, 92), V(80, 98)]],
		["dobra", [V(98, 62), V(100, 68)]],                              # cotovelo
	])
	garras(V(118, 67), 6.0, V(0.45, 1), 4, 60, 6.0, 35)
	garras(V(103, 72), 5.5, V(0.45, 1), 3, 50, 5.0, 35)
	garras_chao(92, 3, 5)
	garras_chao(79, 2, 3)
	return []

func pose_patada() -> Array:
	reset()
	limb(FAR_HIND, V(52, 100), V(42, 116), V(33, 130), 12.5, 8.5, 7, V(35, 134.5), V(10, 3.2), 12)
	limb(FAR_FRONT, V(88, 74), V(95, 91), V(101, 104), 11, 9, 8, V(104, 108), V(6.5, 5.5), 40)
	ell(TORSO, V(57, 96), V(17, 16.5), -35, V(-0.8, 0.6))
	ell(TORSO, V(71, 85), V(20, 17.5), -35, V(-0.85, 0.5))
	ell(TORSO, V(87, 73), V(19, 16.5), -35, V(-0.8, 0.6))
	ell(TORSO, V(80, 62), V(16, 12), -38, V(-0.95, 0.3))             # corcunda
	cap(TORSO, V(92, 64), V(103, 54), 13, 11, 0, 0, V(-0.9, 0.45))
	limb(NEAR_HIND, V(62, 100), V(78, 113), V(80, 131), 14, 9, 7.5, V(85, 135.3), V(12, 3.4))
	head(HEAD_URRO, Vector2i(97, 37))
	limb(NEAR_FRONT, V(94, 70), V(114, 73), V(128, 82), 12, 9.5, 8.5, V(133, 86), V(8, 7), 40)
	fita(NEAR_FRONT, 0.76, 0.85, V(121, 89))
	franja(3, 0.6)
	acabamento(3, [
		["crista", [V(62, 76), V(70, 66), V(78, 58), V(86, 54), V(94, 54)]],
		["mecha", [V(70, 70), V(64, 76)]], ["mecha", [V(78, 63), V(72, 70)]], ["mecha", [V(58, 84), V(52, 90)]],
		["dobra", [V(92, 78), V(98, 86)]],
		["dobra", [V(64, 96), V(72, 104), V(76, 110)]],
		["dobra", [V(112, 60), V(114, 66)]],
	])
	garras(V(133, 86), 7.0, V(0.8, 0.7), 4, 70, 6.0, 30)
	garras(V(104, 108), 5.5, V(0.5, 1), 3, 50, 4.5, 30)
	garras_chao(96, 3, 5)
	rastro(V(94, 70), 40.0, -95.0, 30.0)
	poeira(V(34, 136), 6, 3)
	return []

func pose_arranhao() -> Array:
	reset()
	limb(FAR_HIND, V(57, 101), V(64, 120), V(62, 132), 12, 8.5, 7, V(66, 135.4), V(9, 3.0))
	limb(FAR_FRONT, V(88, 104), V(93, 121), V(95, 132), 11.5, 9.5, 8.5, V(100, 135.3), V(9.5, 3.3))
	ell(TORSO, V(42, 105), V(19, 16), 0, V(-0.55, 0.85))
	ell(TORSO, V(67, 101), V(26, 16), -7, V(-0.95, 0.3))
	ell(TORSO, V(98, 100), V(16, 16), -5, V(-0.6, 0.8))
	ell(TORSO, V(88, 91), V(19, 18), -14, V(-0.95, 0.3))             # corcunda esticada para a frente
	cap(TORSO, V(100, 94), V(114, 88), 13, 11, 0, 0, V(-0.9, 0.4))
	ell(TORSO, V(24, 98), V(2.5, 2.2), 0, V(-0.6, 0.8))
	limb(NEAR_HIND, V(44, 101), V(53, 119), V(48, 132), 15, 9.5, 8, V(53, 135.3), V(11, 3.5))
	head(HEAD_ROSNA, Vector2i(109, 72))
	limb(NEAR_FRONT, V(100, 104), V(121, 114), V(139, 110), 13, 10, 9, V(144, 107), V(7, 7.5), -30)
	fita(NEAR_FRONT, 0.76, 0.85, V(131, 117))
	franja(4, 0.6)
	acabamento(4, [
		["crista", [V(66, 86), V(76, 78), V(86, 73), V(96, 75)]],
		["mecha", [V(78, 80), V(70, 84)]], ["mecha", [V(60, 88), V(52, 92)]], ["mecha", [V(90, 78), V(82, 82)]],
		["dobra", [V(98, 86), V(96, 96)]],
		["dobra", [V(52, 89), V(46, 97), V(44, 108)]],
		["sombra", [V(60, 115), V(72, 117), V(84, 116)]],
		["dobra", [V(119, 106), V(121, 112)]],
	])
	garras(V(144, 107), 7.0, V(1, -0.45), 4, 80, 6.0, 30)
	garras_chao(106, 3, 5)
	garras_chao(63, 3, 3)
	rastro_garras(V(128, 110), 20.0, 50.0, -18.0, 4)
	velocidade([[V(20, 92), 10], [V(16, 104), 8], [V(22, 116), 9], [V(40, 82), 6]])
	poeira(V(54, 137), 5, 9)
	return []

func acabamento(seed: int, lista: Array) -> void:
	shade(seed)
	contatos()
	mechas(seed * 13)
	tracos(lista)
	pontas(seed * 7)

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
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if idat(x + o.x, y + o.y) != 0:
					im.set_pixel(x, y, L.col("ink"))
					break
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

func bbox_corpo() -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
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

## recorte 2x de um pedaço do quadro (retângulo no desenho para a DIREITA) dentro de um cartão
func zoom2(im: Image, fr: Image, rd: Rect2i, x: int, y: int, nome: String) -> int:
	var rf := Rect2i(W - rd.end.x, rd.position.y, rd.size.x, rd.size.y)
	var card := Image.create_empty(rd.size.x, rd.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col("b0"))
	if rd.end.y > GY:
		L.R(card, 0, GY + 1 - rd.position.y, rd.size.x, rd.end.y - GY - 1, "d1")
	blit_r(card, fr, rf, 0, 0)
	var z := scaled(card, 2)
	blit(im, z, x, y)
	L.R(im, x, y, L.text_w(nome) + 6, 11, "ink")
	txt(im, nome, x + 3, y + 2, "y1")
	return z.get_width()

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	var conferir := false
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
		conferir = true
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	L = load(R + "tools/art/pixel_lib.gd").new()
	var nomes := ["4 PATAS", "EM PÉ", "PATADA", "ARRANHÃO"]
	var fns := [pose_quatro, pose_em_pe, pose_patada, pose_arranhao]
	var fr := []
	var caixas := []
	var alturas := []
	var cabecas := []
	for k in 4:
		(fns[k] as Callable).call()
		var bb := bbox_corpo()
		fr.append(flipped(render()))
		caixas.append(Rect2i(W - bb.end.x, bb.position.y, bb.size.x, bb.size.y))
		alturas.append(GY - (bb.position.y + 1) + 1)
		var hr := head_rect.grow(1)
		cabecas.append(Rect2i(W - hr.end.x, hr.position.y, hr.size.x, hr.size.y))
		print("%s: altura %d px, largura %d px" % [nomes[k], alturas[k], bb.size.x - 2])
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
	var rs := []
	for k in 4:
		rs.append(bbox(fr[k]).merge(caixas[k]))

	# --------------------------------------------------------------------------------------- quadro no hangar
	var hangar := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar.convert(Image.FORMAT_RGBA8)
	var bear_x := 360   # BEAR_X / FEET_Y do contrato das arenas (make_mockup_fase10d_arena.gd)
	var feet_y := 318
	blit(hangar, fr[1], bear_x - 95, feet_y - GY)
	hangar.save_png(mock + "fase10d_urso_v2_hangar.png")

	# --------------------------------------------------------------------------------------- prancha 640x360
	var im := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	L.text(im, "10D - URSO V2 (MAIS REALISMO, SEM ROUPA) - AMOSTRA PARA O DONO", 6, 4, "y1", 1, "ink")
	var sub := "VIRADO PARA A ESQUERDA, COMO NO JOGO"
	txt(im, sub, 636 - L.text_w(sub), 4, "g2")
	var ax := 4
	var ay := 14
	var aw := 632
	var ah := 146
	var chao := ay + ah - 13
	painel(im, Rect2i(ax, ay, aw, ah), chao)
	txt(im, "1X - TAMANHO REAL", ax + 4, ay + 3, "y1")
	var larg := pb.size.x
	for k in 4:
		larg += (rs[k] as Rect2i).size.x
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
	# embaixo: o quadro no hangar (1x) + 2x das partes principais
	var by := ay + ah + 3
	var bh := 360 - by - 4
	var hw := 214
	var hcx := clampi(bear_x - hw / 2 - 30, 0, 640 - hw)
	var hcy := clampi(feet_y + 8 - bh, 0, 360 - bh)
	blit_r(im, hangar, Rect2i(hcx, hcy, hw, bh), ax, by)
	L.R(im, ax, by, L.text_w("1X - NO HANGAR (ARENA B)") + 6, 11, "ink")
	txt(im, "1X - NO HANGAR (ARENA B)", ax + 3, by + 2, "y1")
	var zx := ax + hw + 4
	# 2x: cabeça e garras de pé (o aviso), a cabeça da guarda, a pata da patada e a do arranhão
	var w1 := zoom2(im, fr[1], Rect2i(76, 12, 70, bh / 2), zx, by, "2X - EM PÉ")
	var zx2 := zx + w1 + 4
	var hz := (bh - 4) / 2
	var w2 := zoom2(im, fr[0], Rect2i(104, 92, 52, hz / 2), zx2, by, "2X - GUARDA")
	zoom2(im, fr[3], Rect2i(106, 68, 52, hz / 2), zx2, by + hz + 4, "2X - ARRANHÃO")
	var zx3 := zx2 + w2 + 4
	var w3 := (636 - zx3) / 2
	zoom2(im, fr[2], Rect2i(176 - w3, 26, w3, bh / 2), zx3, by, "2X - PATADA")
	im.save_png(mock + "fase10d_urso_amostra_v2.png")

	# --------------------------------------------------------------------------------------- folha 3x
	var cf := folha3(fr, rs, nomes, alturas, "V2")
	cf.save_png(mock + "fase10d_urso_amostra_v2_x3.png")
	# --------------------------------------------------------------------------------------- v1 x v2
	var v1 := Image.load_from_file(R + "docs/arte/mockups/fase10d_urso_amostra_x3.png")
	v1.convert(Image.FORMAT_RGBA8)
	var lw := maxi(v1.get_width(), cf.get_width())
	var cmp := Image.create_empty(lw + 8, v1.get_height() + cf.get_height() + 40, false, Image.FORMAT_RGBA8)
	cmp.fill(L.col("d1"))
	L.text(cmp, "V1 (ANTES: CALÇÃO, POSE DE LUTADOR, PELO POR REGRA)", 6, 4, "g3", 2, "ink")
	blit(cmp, v1, 4, 22)
	L.text(cmp, "V2 (URSO-PARDO REAL: CORCUNDA, FOCINHO LONGO, GARRAS, SEM ROUPA, BRINCO E FITA)", 6, v1.get_height() + 24, "y1", 2, "ink")
	blit(cmp, cf, 4, v1.get_height() + 40)
	cmp.save_png(mock + "fase10d_urso_v1_v2.png")
	print("ok ", mock)
	if conferir:
		for k in 4:
			var r4: Rect2i = bbox(fr[k]).grow(2)
			var c4 := Image.create_empty(r4.size.x, r4.size.y, false, Image.FORMAT_RGBA8)
			c4.fill(L.col("b0"))
			blit_r(c4, fr[k], r4, 0, 0)
			scaled(c4, 5).save_png(out + "v2zoom5_%d.png" % k)
			var c5 := Image.create_empty((cabecas[k] as Rect2i).size.x, (cabecas[k] as Rect2i).size.y, false, Image.FORMAT_RGBA8)
			c5.fill(L.col("b0"))
			blit_r(c5, fr[k], cabecas[k], 0, 0)
			scaled(c5, 8).save_png(out + "v2cabeca8_%d.png" % k)
	quit()

func folha3(fr: Array, rs: Array, nomes: Array, alturas: Array, tag: String) -> Image:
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
		txt(cf, "3X %s - %s (%d PX)" % [tag, nomes[k], alturas[k]], cx2 + 4, 4, "y1")
		cx2 += r3.size.x * 3 + 6
	return cf
