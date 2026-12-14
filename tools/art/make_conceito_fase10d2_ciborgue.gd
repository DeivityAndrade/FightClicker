extends SceneTree
## Fase 10d2 (Artista de Personagens): CONCEITO do CIBORGUE (3 propostas) + AMOSTRA da recomendada (guarda, tique, golpe,
## braço emperrado) e o quadro no hangar. Só mockup: NÃO registra nada no manifest e NÃO gera a folha completa.
## Escopo: docs/fases/fase10d-escopo.md §3.4 (E1, E4, E5, critérios 8 e 17, risco "ciborgue genérico");
## vinheta: docs/cutscenes/cenas-curtas.md §3a e docs/cutscenes/ideia-do-dono.md.
##
## As 3 propostas (todas "feitas aqui", nenhuma de fora):
##  A. A PRENSA (usina siderúrgica): operário enorme que perdeu o braço na prensa; a oficina da usina montou um braço de
##     prensa hidráulica preso num arnês de couro, com um compressor nas costas. O cotovelo é um PISTÃO à mostra: é ele que
##     emperra. Tique: a válvula do ombro solta "tss" a cada golpe e a luz-piloto pisca no ritmo.
##  B. O PROTÓTIPO (laboratório da universidade): exoesqueleto de ensaio com placas claras, capacete de visor, etiqueta de
##     patrimônio e a extensão laranja ligada na tomada. Tique: o LED do peito pisca. (Corpo todo de máquina: o mais perto
##     de "robô genérico"; fica como contraste.)
##  C. O DESMANCHE (ferro-velho de carros): mecânico remendado com peças de carro: braço de macaco-sanfona, canela de mola
##     de suspensão, punho de calota, placa no peito. Tique: o pisca-alerta pisca. (Engraçado, mas a silhueta fica suja.)
##
## Como é feito (mesmo caminho do urso v2): corpo por massas (elipses, cápsulas) num mapa de partes, braços e pernas por IK
## de 2 ossos com comprimento FIXO, volume pela luz única (cima e frente) com campo de distância de cada parte e do corpo
## inteiro, rampas de material (pele, aço, cromo, couro, lona, borracha), contorno 1 px só na silhueta, sombra de contato
## entre partes, cabeças à mão como dados, detalhes (rebites, juntas de chapa, listras de perigo, pistão, mangueiras) por
## pose. Só cores da paleta do jogo (pixel_lib.gd), sem modulate.
##
## Quadro de trabalho 144x136, desenhado virado para a DIREITA e espelhado (no jogo ele olha para a ESQUERDA).
## Pivô depois de espelhar: (PIVO_X, 130) = entre os pés, na sola.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_conceito_fase10d2_ciborgue.gd -- <repo> [<saida>]
## Lê docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png (a arena aprovada, com o lutador) e
## assets/sprites/fight/fight_player_idle_disc.png (escala). Grava em <saida>/docs/arte/mockups/:
##   fase10d2_ciborgue_conceito.png (1x), fase10d2_ciborgue_conceito_x3.png,
##   fase10d2_ciborgue_amostra.png (1x), fase10d2_ciborgue_amostra_x3.png, fase10d2_ciborgue_hangar.png (640x360) e
##   fase10d2_ciborgue_hangar_x3.png (recorte do ringue em 3x).

const W := 144
const H := 136
const GY := 130
const LV := Vector2(0.55, -0.83)

# comprimentos FIXOS (iguais em todos os quadros)
const COXA := 23.0
const CANELA := 23.0
const BR_H := 19.0      # braço humano
const AB_H := 18.0      # antebraço humano
const BR_M := 22.0      # braço de metal
const AB_M := 22.0      # antebraço de metal (até o punho)

var L
var R := ""

const RAMP := {
	"skin": ["br0", "sk0", "sk1", "sk2"],
	"steel": ["ink", "d1", "st0", "st1", "st2", "st3"],
	"dsteel": ["ink", "d1", "d2", "st0", "st1", "st2"],
	"chrome": ["d1", "st0", "st2", "st3", "white"],
	"hazard": ["br1", "y0", "y1", "y2"],
	"rubber": ["ink", "d1", "d2", "g0"],
	"pants": ["ink", "d1", "b0", "b1"],
	"wrap": ["g1", "g2", "g3", "cream"],
	"leather": ["ink", "d1", "br0", "br1"],
	"glove": ["br1", "br2", "br3", "y0"],
	"boot": ["ink", "br0", "br1", "br2"],
	"copper": ["br0", "br1", "br2", "br3", "y0"],
	"plate": ["g0", "g1", "g2", "g3", "cream", "white"],
	"orange": ["r0", "r1", "r2", "r3"],
	"overall": ["ink", "gr0", "gr1", "gr2"],
	"cap": ["r0", "r1", "r2", "r3"],
	"visor": ["ink", "b0", "b1", "b2"],
	"apron": ["ink", "br0", "br1", "br2"],
}
const METAL := ["steel", "dsteel", "chrome", "plate"]
const BIAS := {"skin": 0.1, "pants": 0.05, "wrap": 0.1}

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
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

## caixa girada (punho de metal, placas): centro, meia-largura ao longo de dir, meia-altura, cantos arredondados rr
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

## IK de 2 ossos: devolve [junta, ponta]; s escolhe o lado da dobra (ortogonal de a->alvo).
func ik(a: Vector2, t: Vector2, l1: float, l2: float, s: float) -> Array:
	var d := a.distance_to(t)
	var dv := (t - a).normalized()
	d = clampf(d, absf(l1 - l2) + 0.5, l1 + l2 - 0.05)
	var xx := (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	var hh := sqrt(maxf(l1 * l1 - xx * xx, 0.0))
	return [a + dv * xx + dv.orthogonal() * hh * s, a + dv * d]

## cabeça à mão: '#' = pele sombreada, '%' = material base mb sombreado, outros = cor fixa pelo dicionário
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

func shade() -> void:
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
		ext[id] = maxf(4.0, 0.5 * minf(float(a[3] - a[2]), float(a[5] - a[4])) + 1.0)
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
			var d: float = (dl[id] as PackedFloat32Array)[i]
			var ramp: Array = RAMP[m]
			var n := ramp.size()
			if m in METAL:
				v = 0.5 + (v - 0.5) * 1.55
				# brilho de metal: faixa clara perto da borda acesa, reflexo baixo na borda do lado da sombra
				if ll.x > 0.55 and d >= 1.5 and d <= 3.2:
					v += 0.35
				if ll.x < -0.45 and d <= 1.6:
					v = maxf(v, 0.42)
			else:
				v += (bayer(x, y) - 0.5) * 0.07
			var k := clampi(int(v * float(n)), 0, n - 1)
			if m in ["steel", "dsteel"] and k >= n - 1 and not (ll.x > 0.55 and d <= 3.2):
				k = n - 2
			outc[i] = ramp[k]
			if m in ["steel", "chrome"] and ll.x > 0.8 and d >= 1.5 and d <= 2.6 and hashf(x, y, 5) < 0.3:
				outc[i] = "white"

func ramp_step(c: String, n: int) -> String:
	for m in RAMP:
		var ramp: Array = RAMP[m]
		var k := ramp.find(c)
		if k >= 0:
			return ramp[clampi(k + n, 0, ramp.size() - 1)]
	return c

## sombra de contato: a parte de trás escurece encostada na da frente (e um pixel a mais embaixo, a luz vem de cima)
func contatos(skip := []) -> void:
	var dk := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix" or id in skip:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id or j in skip:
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

## rebite: luz em cima, sombra embaixo
func rebite(p: Vector2, only := -1) -> void:
	pv(p, "st3", only)
	pv(p + V(0, 1), "d1", only)

## listras de perigo em todos os pixels da parte id dentro da faixa entre as retas (a->b) e larg
func listras(id: int, a: Vector2, b: Vector2, larg: float) -> void:
	var d := (b - a)
	var l := d.length()
	var u := d / l
	var nn := u.orthogonal()
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] != id:
				continue
			var p := Vector2(x + 0.5, y + 0.5) - a
			var t := p.dot(u)
			var s := p.dot(nn)
			if t < 0 or t > l or absf(s) > larg:
				continue
			var base := outc[i]
			var k := RAMP["steel"].find(base)
			if k < 0:
				k = RAMP["dsteel"].find(base)
			var lv := clampi(k - 1, 0, 3)
			if posmod(int(floor((x + y) / 3.0)), 2) == 0:
				outc[i] = RAMP["hazard"][lv]
			else:
				outc[i] = ["ink", "ink", "d1", "d2"][lv]

var fx_top := {}
var por_cima := false
func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y):
		if por_cima:
			fx_top[Vector2i(x, y)] = c
		else:
			fx_px[Vector2i(x, y)] = c

## nuvem de vapor (fora do corpo): bolinhas com luz em cima
func vapor(c: Vector2, r: float, seed: int) -> void:
	var bolas := [[V(0, 0), r], [V(r * 0.8, -r * 0.4), r * 0.7], [V(-r * 0.7, -r * 0.3), r * 0.65], [V(r * 0.2, -r * 0.9), r * 0.6]]
	for bb in bolas:
		var cc: Vector2 = c + (bb[0] as Vector2)
		var rr: float = bb[1]
		for y in range(int(cc.y - rr) - 1, int(cc.y + rr) + 2):
			for x in range(int(cc.x - rr) - 1, int(cc.x + rr) + 2):
				var p := Vector2(x + 0.5, y + 0.5) - cc
				if p.length() > rr:
					continue
				var top := (-p.normalized()).dot(V(0.3, -1).normalized()) if p.length() > 0.1 else 0.0
				var cor := "cream" if top < 0.1 else "white"
				if p.length() > rr - 1.2 and top < -0.3:
					cor = "g3"
				fxp(x, y, cor)

func faisca(c: Vector2, n: int, seed: int, rmax := 7.0) -> void:
	for k in n:
		var ang := TAU * hashf(k, 3, seed)
		var ln := 3.0 + (rmax - 3.0) * hashf(k, 7, seed)
		var dv := Vector2.from_angle(ang)
		for t in int(ln):
			var p := c + dv * (1.5 + t)
			fxp(int(p.x), int(p.y), "y2" if t < ln * 0.4 else ("y1" if t < ln * 0.75 else "y0"))
	fxp(int(c.x), int(c.y), "white")

func traco_fx(a: Vector2, b: Vector2, c: String) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		var p := a.lerp(b, float(k) / maxf(n, 1))
		fxp(int(p.x), int(p.y), c)

# ================================================================================================ cabeças à mão
## Perfil 3/4 para a DIREITA (o rosto à direita). A: 21 colunas x 20 linhas; o queixo nas linhas 15–16; pescoço sai embaixo.
## A (A PRENSA): careca com uma CHAPA de aço aparafusada no alto do crânio (% = aço sombreado, p = parafuso, S = costura),
## sobrancelha pesada, nariz quebrado, barba curta grisalha, orelha amassada. O rosto é de gente: é ele que reage ao braço.
## G alça | O aro | o aro claro | L lente | l reflexo | k lente escura | r sobrancelha | e olho | w branco do olho
## D sombra da pele | K sombra funda | h luz forte | n narina | m boca | b barba | B barba escura | c barba clara | S cicatriz
const HEAD_A := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...#############rrrr#",
	"...####DD######Dwe###",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bbmmm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
## olhando o braço, cara fechada (o braço emperrado)
const HEAD_A_OLHA := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...#############rrr#.",
	"...##############rr##",
	"...####DD######Dew###",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bbmwm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
## golpe: dente cerrado, olho no alvo
const HEAD_A_GOLPE := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...#############rrrr#",
	"...####DD######Drre##",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bmwwm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
const FIX_A := {"G": "d1", "O": "st1", "o": "st3", "L": "b1", "l": "b3", "k": "b0", "r": "d1", "e": "ink", "w": "cream",
	"D": "sk0", "K": "br0", "h": "sk2", "n": "br0", "m": "br0", "b": "d2", "B": "d1", "c": "g0", "S": "br0", "W": "white", "p": "st3"}

## B (O PROTÓTIPO): capacete de placas claras, visor escuro com a faixa de luz, grade de ventilação na boca
const HEAD_B := [
	"......%%%%%%.......",
	"....%%%%%%%%%%.....",
	"...%%%%%%%%%%%%....",
	"..%%%%%%%%%%%%%%...",
	"..%%%%%%%%%%%%%%%..",
	"..%%%%%%%%%%VVVVV..",
	"..%%%%%%%%%VVvvvVV.",
	"..%%%%%%%%%VVVVVVV.",
	"..%%%%%%%%%%VVVVV%.",
	"..%%%%%%%%%%%%%%%%.",
	"..%%%%NN%%%%%%%%%%.",
	"..%%%NnnN%%%%%%%%..",
	"..%%%%NN%%%%%%%%%..",
	"...%%%%%%%%%MMMM%..",
	"...%%%%%%%%%MdMd%..",
	"....%%%%%%%%MMMM...",
	".....%%%%%%%%%%....",
	"......%%%%%%%......",
]
const FIX_B := {"V": "b0", "v": "b3", "N": "st0", "n": "st2", "M": "d2", "d": "ink"}

## C (O DESMANCHE): boné de oficina virado para trás, bigode, olheira de óleo
const HEAD_C := [
	"...................",
	".....CCCCCC........",
	"...CCCCCCCCcc......",
	"..CCCCCCCCCCcc.....",
	"ZZCCCCCCCCCCCC#....",
	"ZZZCCCCCCCC#####...",
	"..##########hh###..",
	"..#############hh#.",
	"..#############rrr#",
	"..###DDD#####Drwe##",
	"..##D##D######D###.",
	"..##D#D#######D##n#",
	"..###DD########DD##",
	"..##########BBBBB#.",
	"...###########mmm#.",
	"...##############..",
	"....#############..",
	".....###########...",
	".......#######.....",
]
const FIX_C := {"C": "r1", "c": "r2", "Z": "r0", "h": "sk2", "r": "d1", "e": "ink", "w": "cream", "D": "sk0",
	"n": "br0", "m": "br0", "B": "d1"}

# ================================================================================================ ids das partes
const P_TANK := 1
const P_PERNA_F := 2
const P_BRACO_F := 3
const P_BOTA_F := 4
const P_QUADRIL := 5
const P_PERNA_N := 6
const P_BOTA_N := 7
const P_TRONCO := 8
const P_ARNES := 9
const P_PESCOCO := 10
const P_CABECA := 11
const P_LUVA_F := 12
const P_BRACO_N := 13
const P_COTOVELO := 14
const P_ANTEBRACO := 15
const P_PUNHO := 16
const P_OMBREIRA := 17
const P_PISTAO := 18
const P_MANGUEIRA := 19
const P_CINTO := 20
const P_EXTRA := 21
const P_EXTRA2 := 22
const P_CANO := 23
const P_AVENTAL := 24

# ================================================================================================ poses (desenho para a DIREITA)
## Base CANHOTA: o braço de metal é o da FRENTE e fica do lado de cá (N = near, de cá; F = far, de lá). Assim a prensa fica
## sempre à mostra na frente do corpo (não cruza o peito) e a mão de gente fica perto do queixo, atrás dela.
## Todas as poses usam os mesmos comprimentos. hip = centro do quadril; shN/shF ombros; hN/hF alvo das mãos;
## fN/fF tornozelos (calc = calcanhar no ar); peito = [centro, raio, giro]; cab = canto da cabeça; tk = alto do compressor.
func pose_guarda(tique := false) -> Dictionary:
	return {
		"nome": "GUARDA" if not tique else "TIQUE (TSS)",
		"hip": V(66, 82), "hipN": V(70, 83), "hipF": V(62, 82),
		"fN": V(88, 123), "fF": V(50, 123), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(69, 56), V(15, 12.5), -8.0], "barriga": [V(66, 70), V(12, 10)],
		"shN": V(72, 48), "shF": V(60, 46),
		"hN": V(101, 45), "hF": V(89, 50), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(69, 22), "head": "guarda", "pescoco": [V(73, 44), V(76, 39)],
		"tk": V(51, 44),
		"tique": tique, "jam": false, "golpe": false,
	}

func pose_golpe() -> Dictionary:
	# direto da prensa: o quadril gira, o pé de trás empurra (calcanhar no ar), o tronco vai para a frente
	return {
		"nome": "GOLPE (DIRETO DA PRENSA)",
		"hip": V(70, 84), "hipN": V(75, 85), "hipF": V(65, 84),
		"fN": V(93, 123), "fF": V(47, 119), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(75, 57), V(15, 12.5), -14.0], "barriga": [V(71, 71), V(12, 10)],
		"shN": V(79, 49), "shF": V(66, 46),
		"hN": V(126, 47), "hF": V(93, 59), "sN": -1.0, "sF": -1.0, "far": "mid",
		"cab": Vector2i(74, 24), "head": "golpe", "pescoco": [V(78, 45), V(81, 41)],
		"tk": V(56, 44),
		"tique": true, "jam": false, "golpe": true,
	}

func pose_emperrado() -> Dictionary:
	# o braço de metal trava no meio do caminho, em L (cotovelo na frente, punho para cima, duro); a mão de gente cruza o
	# peito e bate no cotovelo por baixo; a cabeça olha o braço; o peito fica aberto (a janela)
	return {
		"nome": "BRAÇO EMPERRADO (JANELA)",
		"hip": V(66, 82), "hipN": V(70, 83), "hipF": V(62, 82),
		"fN": V(87, 123), "fF": V(49, 123), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(68, 56), V(15, 12.5), -4.0], "barriga": [V(66, 70), V(12, 10)],
		"shN": V(71, 49), "shF": V(59, 47),
		"hN": V(96, 30), "elN": V(92, 57), "wrN": V(95, 35), "sN": 1.0,
		"hF": V(93, 65), "sF": -1.0, "far": "front",
		"cab": Vector2i(66, 25), "head": "olha", "pescoco": [V(70, 46), V(73, 41)],
		"tk": V(50, 45),
		"tique": false, "jam": true, "golpe": false,
	}

# ================================================================================================ montagem
## estilo: "A" prensa | "B" protótipo | "C" desmanche
func build(st: String, P: Dictionary) -> void:
	reset()
	var hip: Vector2 = P.hip
	var lamp := "gr3"
	if P.jam:
		lamp = "r3"
	# ---- costas: compressor (A), bateria (B), estepe de corrente (C)
	if st == "A":
		cap(P_TANK, P.tk, P.tk + V(2, 23), 5.5, 5.5, "dsteel")
		ell(P_TANK, P.tk + V(1, -6), V(2, 2.5), 0, "chrome")
	elif st == "B":
		boxr(P_TANK, P.tk + V(0, 12), V(0, 1), 11, 6, 2, "plate")
	# ---- perna de trás (a do lado de lá = a da frente no passo; F = far)
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, 1.0)
	var perna_mat := "pants" if st != "C" else "overall"
	if st == "B":
		perna_mat = "plate"
	cap(P_PERNA_F, P.hipF, kF[0], 8.5, 6.5, perna_mat)
	cap(P_PERNA_F, kF[0], kF[1], 6.5, 5.0, perna_mat)
	bota(P_BOTA_F, kF[1], P.calcF, st)
	# ---- braço da frente (humano no A e C; placa no B): atrás do tronco, salvo quando a pose pede na frente
	var aF: Array = ik(P.shF, P.hF, BR_H, AB_H, P.sF)
	if P.get("far", "back") == "back":
		braco_far(st, P, aF)
	# ---- quadril e perna de cá
	ell(P_QUADRIL, hip + V(0, 1), V(13, 7.5), 0, perna_mat)
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, 1.0)
	cap(P_PERNA_N, P.hipN, kN[0], 9.0, 7.0, perna_mat)
	if st == "C":
		# canela de mola de suspensão
		cap(P_CANO, kN[0], kN[1], 2.0, 2.0, "dsteel")
		cap(P_PERNA_N, kN[0] + (kN[1] - kN[0]) * 0.0, kN[0] + (kN[1] - kN[0]) * 0.22, 6.5, 6.0, perna_mat)
	else:
		cap(P_PERNA_N, kN[0], kN[1], 7.0, 5.5, perna_mat)
	bota(P_BOTA_N, kN[1], P.calcN, st)
	# ---- tronco
	var tmat := "skin" if st != "B" else "plate"
	var peito: Array = P.peito
	var bar: Array = P.barriga
	ell(P_TRONCO, bar[0], bar[1], 0, tmat)
	ell(P_TRONCO, peito[0], peito[1], peito[2], tmat)
	cap(P_TRONCO, P.shN + V(2, -1), P.shF + V(-2, -1), 5.5, 5.0, tmat)
	cap(P_TRONCO, P.shN + V(0, 2), bar[0] + V(-8, 4), 6.0, 6.0, tmat)
	if st == "C":
		# macacão de oficina: peito e alça
		poly(P_TRONCO, [(peito[0] as Vector2) + V(-9, 2), (peito[0] as Vector2) + V(8, 1), (bar[0] as Vector2) + V(11, 2),
			(bar[0] as Vector2) + V(12, 8), (bar[0] as Vector2) + V(-12, 8), (bar[0] as Vector2) + V(-13, 0)], "overall")
	# cinto
	cap(P_CINTO, hip + V(-13, -6), hip + V(12, -7), 2.2, 2.2, "leather" if st != "B" else "dsteel")
	# ---- avental de couro de fundição (A) e arnês do braço por cima
	if st == "A":
		var pcv: Vector2 = peito[0]
		var bv: Vector2 = bar[0]
		poly(P_AVENTAL, [pcv + V(-2, -9), pcv + V(12, -7), pcv + V(15, 4), bv + V(14, 6), hip + V(15, 11), hip + V(-2, 12),
			bv + V(-4, 2), pcv + V(-4, 2)], "apron")
		cap(P_AVENTAL, pcv + V(-1, -8), (P.pescoco as Array)[0] + V(-4, 0), 1.2, 1.2, "apron")
		cap(P_ARNES, P.shN + V(-3, 4), bv + V(-11, 3), 2.0, 2.0, "leather")
		cap(P_ARNES, P.shN + V(-4, 9), pcv + V(-14, 5), 1.6, 1.6, "leather")
	# ---- pescoço e cabeça
	var pc: Array = P.pescoco
	cap(P_PESCOCO, pc[0], pc[1], 5.5, 5.0, "skin" if st != "B" else "dsteel")
	var hrows: Array = HEAD_A
	var hfix: Dictionary = FIX_A
	if st == "A":
		hrows = {"guarda": HEAD_A, "olha": HEAD_A_OLHA, "golpe": HEAD_A_GOLPE}[P.head]
	elif st == "B":
		hrows = HEAD_B; hfix = FIX_B
	else:
		hrows = HEAD_C; hfix = FIX_C
	head(P_CABECA, hrows, P.cab, hfix, "steel" if st == "A" else "plate")
	if P.get("far", "back") in ["mid", "front"]:
		braco_far(st, P, aF)
	# ---- braço de cá: a peça de cada proposta (cotovelo e punho podem vir fixos da pose, com o mesmo comprimento)
	var aN: Array = ik(P.shN, P.hN, BR_M, AB_M, P.sN)
	if P.has("elN"):
		aN = [P.elN, P.wrN]
	var el: Vector2 = aN[0]
	var wr: Vector2 = aN[1]
	var du: Vector2 = (el - P.shN).normalized()
	var dfa: Vector2 = (wr - el).normalized()
	var fist: Vector2 = wr + dfa * 5.0
	if st == "A":
		cap(P_BRACO_N, P.shN, el, 6.5, 5.5, "dsteel")
		ell(P_COTOVELO, el, V(5.5, 5.5), 0, "steel")
		cap(P_ANTEBRACO, el + dfa * 2.0, wr, 6.0, 7.0, "steel")
		boxr(P_PUNHO, fist, dfa, 6.0, 7.5, 2.5, "steel")
		ell(P_OMBREIRA, P.shN + V(0, -2), V(10.5, 8.5), -12.0, "steel")
	elif st == "B":
		cap(P_BRACO_N, P.shN, el, 5.5, 4.5, "plate")
		ell(P_COTOVELO, el, V(4.5, 4.5), 0, "dsteel")
		cap(P_ANTEBRACO, el + dfa * 2.0, wr, 5.0, 5.5, "plate")
		boxr(P_PUNHO, fist, dfa, 5.0, 6.0, 2.5, "dsteel")
		ell(P_OMBREIRA, P.shN + V(0, -1), V(8.5, 7.5), -12.0, "plate")
	else:
		# braço de macaco-sanfona: losangos de barra
		ell(P_OMBREIRA, P.shN + V(0, -1), V(8.5, 7.0), -12.0, "chrome")
		var nn := du.orthogonal()
		for k in 3:
			var a0: Vector2 = P.shN.lerp(el, k / 3.0)
			var a1: Vector2 = P.shN.lerp(el, (k + 1) / 3.0)
			var mid := (a0 + a1) * 0.5
			cap(P_BRACO_N, a0, mid + nn * 5.0, 1.8, 1.8, "steel")
			cap(P_BRACO_N, mid + nn * 5.0, a1, 1.8, 1.8, "steel")
			cap(P_BRACO_N, a0, mid - nn * 5.0, 1.8, 1.8, "steel")
			cap(P_BRACO_N, mid - nn * 5.0, a1, 1.8, 1.8, "steel")
		cap(P_PISTAO, P.shN, el, 1.0, 1.0, "copper")
		ell(P_COTOVELO, el, V(3.5, 3.5), 0, "dsteel")
		cap(P_ANTEBRACO, el, wr, 4.5, 5.5, "skin")
		ell(P_PUNHO, fist, V(7.0, 7.0), 0, "chrome")
	# pistão do cotovelo (A): da traseira do braço até a parte de baixo do antebraço, por fora da dobra
	var nout: Vector2 = (el - (P.shN + wr) * 0.5).normalized()
	if nout.length() < 0.5:
		nout = du.orthogonal()
	if st == "A":
		var p1: Vector2 = P.shN.lerp(el, 0.3) + nout * 6.0
		var p2: Vector2 = el.lerp(wr, 0.55) + nout * 5.5
		var pm: Vector2 = p1.lerp(p2, 0.55 if not P.tique else 0.48)
		cap(P_PISTAO, p1, pm, 2.6, 2.6, "dsteel")
		cap(P_PISTAO, pm, p2, 1.3, 1.3, "chrome")
		ell(P_PISTAO, p2, V(2, 2), 0, "dsteel")
		ell(P_PISTAO, p1, V(2, 2), 0, "dsteel")
		# mangueira do compressor ao ombro
		var t0: Vector2 = P.tk + V(1, -4)
		var hp := [t0, t0.lerp(P.shN, 0.33) + V(0, -6), t0.lerp(P.shN, 0.66) + V(0, -7), P.shN + V(-2, -7)]
		for k in hp.size() - 1:
			cap(P_MANGUEIRA, hp[k], hp[k + 1], 1.6, 1.6, "rubber")
	elif st == "B":
		# extensão laranja: das costas até o chão, saindo do quadro
		var cp := [P.tk + V(-6, 16), P.tk + V(-12, 30), P.tk + V(-16, 52), V(20, GY - 1), V(0, GY - 1)]
		for k in cp.size() - 1:
			cap(P_MANGUEIRA, cp[k], cp[k + 1], 1.4, 1.4, "orange")
	else:
		# placa no peito, presa numa corda
		var pp: Vector2 = (peito[0] as Vector2) + V(2, 4)
		boxr(P_EXTRA, pp, V(1, -0.12), 7, 3.5, 1, "plate")
	if P.get("far", "back") == "front":
		luva_far(st, aF)
	if st == "A":
		# polegar do punho de prensa
		cap(P_PUNHO, fist - dfa * 3.0 - dfa.orthogonal() * 6.0, fist + dfa * 1.0 - dfa.orthogonal() * 7.0, 2.2, 2.0, "steel")
	shade()
	contatos()
	desgaste(7 if st == "A" else 9)
	detalhes(st, P, aN, aF, kN, kF, lamp, nout)

func braco_far(st: String, P: Dictionary, aF: Array) -> void:
	var braco_mat := "skin" if st != "B" else "plate"
	cap(P_BRACO_F, P.shF, aF[0], 5.5, 4.5, braco_mat)
	cap(P_BRACO_F, aF[0], aF[1], 4.5, 4.0, braco_mat)
	luva_far(st, aF)

func luva_far(st: String, aF: Array) -> void:
	var luva_mat := "glove" if st != "B" else "dsteel"
	var dF: Vector2 = (aF[1] - aF[0]).normalized()
	cap(P_LUVA_F, aF[1] - dF * 3.0, aF[1] - dF * 1.0, 4.2, 4.2, luva_mat)
	boxr(P_LUVA_F, aF[1] + dF * 2.0, dF, 4.8, 5.0, 2.5, luva_mat)

func bota(id: int, ank: Vector2, calc: float, st: String) -> void:
	var m := "boot" if st != "B" else "dsteel"
	if calc > 0.5:
		# calcanhar levantado: a ponta fica no chão
		var toe := ank + V(8, 6)
		cap(id, ank + V(-2, 0), toe, 4.5, 3.0, m)
		cap(id, toe + V(-4, 0), toe + V(2, 0), 2.6, 2.6, m)
	else:
		cap(id, ank + V(0, -1), ank + V(0, 3), 4.6, 4.6, m)
		poly(id, [ank + V(-5, 0), ank + V(5, 0), ank + V(11, 3), ank + V(12, 7), ank + V(-5, 7)], m)

func detalhes(st: String, P: Dictionary, aN: Array, aF: Array, kN: Array, kF: Array, lamp: String, nout: Vector2) -> void:
	var el: Vector2 = aN[0]
	var wr: Vector2 = aN[1]
	var dfa: Vector2 = (wr - el).normalized()
	var fist: Vector2 = wr + dfa * 5.0
	var sh: Vector2 = P.shN
	# solas: faixa escura de borracha no pé e biqueira de aço (A, C)
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		for x in range(int(ank.x) - 6, int(ank.x) + 14):
			for y in range(GY - 1, GY + 1):
				px(x, y, "ink" if st != "B" else "d1")
		if st != "B" and kk == kN:
			px(int(ank.x) + 10, GY - 4, "st2"); px(int(ank.x) + 11, GY - 3, "st1"); px(int(ank.x) + 9, GY - 4, "st1")
	if st == "A":
		# ombreira: borda com listras de perigo, rebites, luz-piloto, válvula
		listras(P_OMBREIRA, sh + V(-9, 4), sh + V(10, 1), 2.2)
		for p in [V(-6, -5), V(0, -7), V(6, -6)]:
			rebite(sh + p, P_OMBREIRA)
		var lp: Vector2 = sh + V(4, -2)
		pv(lp, lamp, P_OMBREIRA); pv(lp + V(1, 0), lamp, P_OMBREIRA)
		pv(lp + V(0, 1), "gr2" if not P.jam else "r2", P_OMBREIRA); pv(lp + V(1, 1), "gr1" if not P.jam else "r1", P_OMBREIRA)
		# antebraço: juntas de chapa e número de série
		var nfa := dfa.orthogonal()
		linha(el.lerp(wr, 0.45) + nfa * 6, el.lerp(wr, 0.45) - nfa * 6, "d1", P_ANTEBRACO)
		for t in [0.2, 0.7, 0.95]:
			rebite(el.lerp(wr, t) - nfa * 3.5, P_ANTEBRACO)
			rebite(el.lerp(wr, t) + nfa * 3.5, P_ANTEBRACO)
		# placa de patrimônio da usina no tanque: faixa amarela com o número pintado
		var tp: Vector2 = P.tk + V(-2, 9)
		for yy in 3:
			for xx in 5:
				pv(tp + V(xx, yy), "y0" if (xx + yy) % 4 != 0 or yy == 1 else "ink", P_TANK)
		pv(tp + V(1, 1), "ink", P_TANK); pv(tp + V(3, 1), "ink", P_TANK)
		# punho: dedos e nós
		for k in [-3, 0, 3]:
			linha(fist + nfa * float(k) + dfa * 1.0, fist + nfa * float(k) + dfa * 5.0, "d1", P_PUNHO)
		linha(fist - dfa * 2.0 + nfa * 6, fist - dfa * 2.0 - nfa * 6, "d2", P_PUNHO)
		# braço de cima: anéis
		var du: Vector2 = (el - sh).normalized()
		linha(sh.lerp(el, 0.62) + du.orthogonal() * 6, sh.lerp(el, 0.62) - du.orthogonal() * 6, "ink", P_BRACO_N)
		# tanque: cintas de cobre
		for t in [0.25, 0.75]:
			var c: Vector2 = (P.tk as Vector2).lerp(P.tk + V(2, 23), t)
			linha(c + V(-6, 0), c + V(6, 0), "br2", P_TANK)
			pv(c + V(-2, 0), "br3", P_TANK)
		# fivela do arnês
		var fv: Vector2 = sh + V(8, 13)
		for o in [V(0, 0), V(1, 0), V(0, 1), V(1, 1)]:
			pv(fv + o, "st3" if o.y == 0 else "st1")
		# cicatrizes de queimadura onde o arnês encosta e pele do ombro de metal
		for p in [V(6, 9), V(8, 11), V(10, 10), V(11, 13)]:
			pv(sh + p + V(2, -6), "sk0", P_TRONCO)
		# avental: dobras verticais, bainha, marcas de queimado e o cordão
		var pc: Vector2 = (P.peito as Array)[0]
		var hp0: Vector2 = P.hip
		linha(hp0 + V(-1, 10), hp0 + V(14, 9), "br0", P_AVENTAL)
		linha(hp0 + V(4, 1), hp0 + V(5, 9), "br0", P_AVENTAL)
		linha(hp0 + V(5, 1), hp0 + V(6, 8), "br2", P_AVENTAL)
		for p in [V(4, 2), V(6, 5), V(9, 1), V(3, 12), V(10, 16)]:
			pv(pc + p, "d1", P_AVENTAL)
		pv(pc + V(5, 3), "br0", P_AVENTAL)
		# costas: escápula e coluna (a pele que aparece atrás do avental)
		linha(pc + V(-12, -4), pc + V(-8, 6), "sk0", P_TRONCO)
		linha(pc + V(-6, -6), pc + V(-4, -2), "sk2", P_TRONCO)
		# bolso de lona na coxa
		pv(kN[0] + V(-4, -10), "b0", P_PERNA_N)
		linha(kN[0] + V(-6, -12), kN[0] + V(0, -13), "b0", P_PERNA_N)
		# remendo no joelho e dobras da lona (atrás do joelho, virilha)
		linha(kF[0] + V(-2, -1), kF[0] + V(3, -1), "d1", P_PERNA_F)
		for kk in [kF, kN]:
			var kn: Vector2 = kk[0]
			pv(kn + V(-4, 1), "ink"); pv(kn + V(-5, 2), "d1"); pv(kn + V(-3, 3), "d1")
			pv(kn + V(2, -5), "b1"); pv(kn + V(3, -6), "b1")
		linha(P.hip + V(-2, 4), P.hip + V(4, 8), "d1", P_QUADRIL)
		# faixas da mão de cá (fita)
		var dF2: Vector2 = (aF[1] - aF[0]).normalized()
		var hF2: Vector2 = aF[1] + dF2 * 2.0
		linha(hF2 - dF2 * 1.5 + dF2.orthogonal() * 4, hF2 - dF2 * 1.5 - dF2.orthogonal() * 4, "br1", P_LUVA_F)
	elif st == "B":
		for p in [V(-4, -4), V(4, -5)]:
			rebite(sh + p, P_OMBREIRA)
		var pc: Vector2 = (P.peito as Array)[0]
		# LED no peito e etiqueta de patrimônio
		pv(pc + V(4, -2), "b3", P_TRONCO); pv(pc + V(5, -2), "b3", P_TRONCO)
		for x in 6:
			pv(pc + V(-6 + x, 6), "white", P_TRONCO)
			pv(pc + V(-6 + x, 7), "ink" if x % 2 == 0 else "white", P_TRONCO)
		linha(pc + V(-10, 1), pc + V(10, -2), "g1", P_TRONCO)
		linha(pc + V(-6, 12), pc + V(8, 11), "g1", P_TRONCO)
	else:
		var pp: Vector2 = (P.peito as Array)[0] + V(2, 4)
		for x in range(-5, 6):
			pv(pp + V(x, -2), "b1", P_EXTRA)
		for x in [-4, -2, 0, 2, 4]:
			pv(pp + V(x, 0), "ink", P_EXTRA)
		# pisca-alerta no ombro
		pv(sh + V(3, -3), "y0", P_OMBREIRA); pv(sh + V(4, -3), "y1", P_OMBREIRA)
		# raios da calota
		for a in 5:
			pv(fist + Vector2.from_angle(a * TAU / 5.0) * 4.0, "st0", P_PUNHO)
		pv(fist, "ink", P_PUNHO)
		# mola da canela
		var a0: Vector2 = kN[0]
		var a1: Vector2 = kN[1]
		var dd := (a1 - a0)
		var nl := dd.normalized().orthogonal()
		for k in 7:
			var t0 := 0.25 + k * 0.1
			linha(a0 + dd * t0 + nl * 4.5, a0 + dd * (t0 + 0.05) - nl * 4.5, "st3")
			linha(a0 + dd * (t0 + 0.05) - nl * 4.5, a0 + dd * (t0 + 0.1) + nl * 4.5, "st1")
	# ---- efeitos
	if st == "A":
		if P.tique and not P.golpe:
			vapor(P.tk + V(0, -12), 3.4, 3)
			vapor(P.tk + V(-5, -17), 2.0, 8)
		if P.golpe:
			vapor(P.tk + V(-3, -12), 3.8, 4)
			vapor(P.tk + V(-11, -9), 2.6, 5)
			for k in 4:
				var y0 := int(fist.y) - 6 + k * 4
				traco_fx(V(fist.x - 26 - k * 3, y0), V(fist.x - 14 - k * 2, y0), "g3" if k % 2 == 0 else "cream")
		if P.jam:
			por_cima = true
			vapor(el + nout * 7.0 + V(2, 2), 4.2, 6)
			vapor(el + V(9, -3), 2.6, 7)
			faisca(el + nout * 3.0, 13, 11, 10.0)
			por_cima = false
			# batida da mão no cotovelo: tracinhos de impacto
			var hp: Vector2 = aF[1] + V(1, -6)
			for a in [-2.3, -1.6, -0.9]:
				var dv := Vector2.from_angle(a)
				traco_fx(hp + dv * 5.0, hp + dv * 8.0, "white")

## desgaste do metal: riscos claros curtos, ferrugem escorrendo nas bordas de baixo, mancha de graxa
func desgaste(seed: int) -> void:
	var muda := {}
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0 or not mat[i] in ["steel", "dsteel"]:
				continue
			var below := idat(x, y + 1)
			var c := outc[i]
			if below != lab[i] and hashf(x, y, seed) < 0.18 and c != "ink":
				muda[i] = "br0" if hashf(x, y, seed + 1) < 0.5 else "br1"
				if inb(x, y - 1) and lab[i - W] == lab[i] and hashf(x, y, seed + 2) < 0.4:
					muda[i - W] = "br1" if outc[i - W] != "ink" else "ink"
			elif hashf(x, y, seed + 3) < 0.03 and c in ["st0", "st1", "d2"]:
				var cl := ramp_step(c, 1)
				muda[i] = cl
				if inb(x + 1, y - 1) and lab[i - W + 1] == lab[i]:
					muda[i - W + 1] = ramp_step(outc[i - W + 1], 1)
	for i in muda:
		outc[i] = muda[i]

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
	# efeitos por cima do corpo (vapor e faísca do cotovelo emperrado), com contorno escuro onde encostam no corpo
	for k in fx_top:
		var p: Vector2i = k
		im.set_pixel(p.x, p.y, L.col(fx_top[k]))
	return im

func silhueta(im: Image) -> Image:
	var s := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				s.set_pixel(x, y, L.col("ink"))
	return s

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

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func cartao(fr: Image, r: Rect2i, k: int, fundo := "b0") -> Image:
	var card := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col(fundo))
	var gy := GY + 1 - r.position.y
	if gy < r.size.y:
		L.R(card, 0, gy, r.size.x, r.size.y - gy, "d1")
	blit_r(card, fr, r, 0, 0)
	return scaled(card, k)

func quebra(s: String, w: int) -> Array:
	var out := []
	var cur := ""
	for wd in s.split(" "):
		var t := wd if cur == "" else cur + " " + wd
		if L.text_w(t) > w and cur != "":
			out.append(cur)
			cur = wd
		else:
			cur = t
	if cur != "":
		out.append(cur)
	return out

func conferir_paleta(fr: Array, nomes: Array) -> void:
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	for k in fr.size():
		var im0: Image = fr[k]
		for y in im0.get_height():
			for x in im0.get_width():
				var c := im0.get_pixel(x, y)
				if c.a > 0.0 and not pal.has(c.to_html(false)):
					print("AVISO cor fora da paleta em ", nomes[k], " ", x, ",", y)
					return

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	L = load(R + "tools/art/pixel_lib.gd").new()
	var player := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var pb := bbox(player)
	var p_alt := 98 - pb.position.y + 1

	# ------------------------------------------------------------------------------------------- CONCEITO (3 propostas)
	var est := ["A", "B", "C"]
	var titulos := ["A. A PRENSA (USINA)", "B. O PROTÓTIPO (LABORATÓRIO)", "C. O DESMANCHE (FERRO-VELHO)"]
	var cf := []
	var cs := []
	var calt := []
	for k in 3:
		build(est[k], pose_guarda())
		cf.append(flipped(render()))
		cs.append(flipped(silhueta(null)))
		var bb := bbox(cs[k])
		calt.append(GY - bb.position.y + 1)
		print("%s: altura %d px, largura %d px" % [titulos[k], calt[k], bb.size.x])
	conferir_paleta(cf, titulos)
	var linhas := [
		"USINA: PERDEU O BRAÇO NA PRENSA; A OFICINA DA USINA FEZ UM BRAÇO DE PRENSA HIDRÁULICA PRESO NUM ARNÊS, COM COMPRESSOR NAS COSTAS E UMA CHAPA NO CRÂNIO. TIQUE: \"TSS\" DA VÁLVULA A CADA GOLPE E A LUZ-PILOTO. EMPERRA: O PISTÃO DO COTOVELO TRAVA (FAÍSCA, VAPOR, LUZ VERMELHA) E ELE BATE NO COTOVELO.",
		"LABORATÓRIO DA UNIVERSIDADE: EXOESQUELETO DE ENSAIO COM ETIQUETA DE PATRIMÔNIO, LIGADO NUMA EXTENSÃO LARANJA. TIQUE: O LED DO PEITO PISCA. EMPERRA: A JUNTA TRAVA. SEM ROSTO, NÃO REAGE AO PRÓPRIO BRAÇO: LÊ MENOS E VIRA \"ROBÔ GENÉRICO\".",
		"FERRO-VELHO: MECÂNICO REMENDADO COM PEÇAS DE CARRO (MACACO-SANFONA NO BRAÇO, MOLA NA CANELA, CALOTA NO PUNHO, PLACA NO PEITO). TIQUE: O PISCA-ALERTA DO OMBRO. ENGRAÇADO, MAS A SILHUETA FICA SUJA E PUXA PARA A COMÉDIA.",
	]
	var im := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	L.text(im, "10D2 - O CIBORGUE: 3 PROPOSTAS (GUARDA EM 2X, SILHUETA E 1X) - CONCEITO PARA O DONO", 6, 4, "y1", 1, "ink")
	var colw := 210
	for k in 3:
		var x0 := 4 + k * (colw + 2)
		L.R(im, x0, 14, colw, 342, "b0")
		txt(im, titulos[k], x0 + 4, 17, "y1")
		if k == 0:
			L.R(im, x0 + colw - L.text_w("RECOMENDADO") - 10, 15, L.text_w("RECOMENDADO") + 6, 10, "gr1")
			txt(im, "RECOMENDADO", x0 + colw - L.text_w("RECOMENDADO") - 7, 16, "white")
		var top := bbox(cs[k]).position.y
		var crop := Rect2i(31, top - 4, 68, GY + 4 - (top - 4))
		var c2 := cartao(cf[k], crop, 2)
		blit(im, c2, x0 + 2, 28)
		var sx := x0 + 2 + c2.get_width() + 2
		var sw := x0 + colw - 2 - sx
		var hh := c2.get_height() / 2 - 1
		# silhueta (tem que ler só pelo contorno)
		L.R(im, sx, 28, sw, hh, "cream")
		var sb := bbox(cs[k])
		var sc := Rect2i(31, sb.position.y, 68, sb.size.y)
		blit_r(im, cs[k], sc, sx + (sw - 68) / 2, 28 + hh - 2 - sb.size.y)
		# 1x
		var y1 := 28 + hh + 2
		L.R(im, sx, y1, sw, hh, "b0")
		L.R(im, sx, y1 + hh - 11, sw, 11, "d1")
		var cb: Rect2i = bbox(cf[k])
		var c1 := Rect2i(31, cb.position.y, 68, GY + 1 - cb.position.y)
		blit_r(im, cf[k], c1, sx + (sw - 68) / 2, y1 + hh - 11 - c1.size.y)
		var et := "1X: %d PX" % calt[k]
		txt(im, et, sx + sw / 2 - L.text_w(et) / 2, y1 + hh - 9, "g3")
		var ty := 28 + c2.get_height() + 5
		var j := 0
		for ln in quebra(linhas[k], colw - 8):
			txt(im, ln, x0 + 4, ty + j * 10, "cream")
			j += 1
	im.save_png(mock + "fase10d2_ciborgue_conceito.png")
	# 3x das três guardas
	var cards := []
	var tw := 0
	var th := 0
	for k in 3:
		var bb: Rect2i = bbox(cs[k]).grow(6)
		bb.size.y = GY + 4 - bb.position.y
		var c3 := cartao(cf[k], bb, 3)
		cards.append(c3)
		tw += c3.get_width() + 6
		th = maxi(th, c3.get_height())
	var f3 := Image.create_empty(tw + 6, th + 22, false, Image.FORMAT_RGBA8)
	f3.fill(L.col("d1"))
	var xx := 6
	for k in 3:
		var c3: Image = cards[k]
		blit(f3, c3, xx, 18 + th - c3.get_height())
		txt(f3, "3X " + titulos[k] + " (%d PX)" % calt[k], xx + 2, 5, "y1")
		xx += c3.get_width() + 6
	f3.save_png(mock + "fase10d2_ciborgue_conceito_x3.png")

	# ------------------------------------------------------------------------------------------- AMOSTRA (A)
	var poses := [pose_guarda(), pose_guarda(true), pose_golpe(), pose_emperrado()]
	var fr := []
	var nomes := []
	var alt := []
	var rs := []
	for P in poses:
		build("A", P)
		var f := flipped(render())
		fr.append(f)
		nomes.append(P.nome)
		var bb := bbox(flipped(silhueta(null)))
		alt.append(GY - bb.position.y + 1)
		var bf := bbox(f).merge(bb)
		rs.append(bf)
	conferir_paleta(fr, nomes)
	# pivô depois de espelhar e ponto do golpe
	var pivo_x := W - 1 - 69
	print("pivô (espelhado): ", pivo_x, ",", GY, "  punho do golpe (espelhado): ", W - 1 - 121, ",", 49)

	var hangar := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar.convert(Image.FORMAT_RGBA8)
	var cx := 360   # BEAR_X / FEET_Y do contrato das arenas (make_mockup_fase10d_arena.gd)
	var feet_y := 318
	blit(hangar, fr[0], cx - pivo_x, feet_y - GY)
	hangar.save_png(mock + "fase10d2_ciborgue_hangar.png")
	var hz := scaled(hangar.get_region(Rect2i(250, 196, 170, 130)), 3)
	hz.save_png(mock + "fase10d2_ciborgue_hangar_x3.png")
	var hangar_j := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar_j.convert(Image.FORMAT_RGBA8)
	blit(hangar_j, fr[3], cx - pivo_x, feet_y - GY)

	var am := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	am.fill(L.col("d1"))
	L.text(am, "10D2 - AMOSTRA: A PRENSA (GUARDA, TIQUE, GOLPE, BRAÇO EMPERRADO)", 6, 4, "y1", 1, "ink")
	var sub := "VIRADO PARA A ESQUERDA, COMO NO JOGO"
	txt(am, sub, 636 - L.text_w(sub), 4, "g2")
	var ax := 4
	var ay := 14
	var aw := 632
	var ah := 128
	var chao2 := ay + ah - 13
	L.R(am, ax, ay, aw, ah, "b0")
	L.R(am, ax, chao2 + 1, aw, ay + ah - chao2 - 1, "d1")
	txt(am, "1X - TAMANHO REAL", ax + 4, ay + 3, "y1")
	var larg := pb.size.x
	for k in 4:
		larg += (rs[k] as Rect2i).size.x
	var gap := (aw - 16 - larg) / 4
	xx = ax + 8
	blit_r(am, player, pb, xx, chao2 - (98 - pb.position.y))
	var pl := "LUTADOR %d PX" % p_alt
	txt(am, pl, maxi(ax + 3, xx + pb.size.x / 2 - L.text_w(pl) / 2), chao2 + 3, "g3")
	xx += pb.size.x + gap
	for k in 4:
		var r2: Rect2i = rs[k]
		blit_r(am, fr[k], r2, xx, chao2 - (GY - r2.position.y))
		var nm: String = ["GUARDA", "TIQUE", "GOLPE", "EMPERRADO"][k]
		var hs := " %d PX" % alt[k]
		var x0: int = xx + r2.size.x / 2 - (L.text_w(nm) + L.text_w(hs)) / 2
		txt(am, nm, x0, chao2 + 3, "y1")
		txt(am, hs, x0 + L.text_w(nm), chao2 + 3, "g3")
		xx += r2.size.x + gap
	# embaixo: no hangar em guarda e emperrado (1x), e 2x do emperrado
	var by := ay + ah + 3
	var bh := 360 - by - 4
	var hw := 150
	blit_r(am, hangar, Rect2i(cx - 112, feet_y + 8 - bh, hw, bh), ax, by)
	L.R(am, ax, by, L.text_w("HANGAR 1X: GUARDA") + 6, 11, "ink")
	txt(am, "HANGAR 1X: GUARDA", ax + 3, by + 2, "y1")
	blit_r(am, hangar_j, Rect2i(cx - 112, feet_y + 8 - bh, hw, bh), ax + hw + 4, by)
	L.R(am, ax + hw + 4, by, L.text_w("HANGAR 1X: EMPERRADO") + 6, 11, "ink")
	txt(am, "HANGAR 1X: EMPERRADO", ax + hw + 7, by + 2, "y1")
	var zx := ax + 2 * (hw + 4)
	var zr: Rect2i = (rs[3] as Rect2i)
	var zr2 := Rect2i(zr.position.x, zr.position.y, zr.size.x, mini(zr.size.y, bh / 2))
	var z2 := cartao(fr[3], zr2, 2)
	blit(am, z2, zx, by)
	L.R(am, zx, by, L.text_w("2X - EMPERRADO") + 6, 11, "ink")
	txt(am, "2X - EMPERRADO", zx + 3, by + 2, "y1")
	var notas := ["O SINAL DO EMPERRADO:", "O BRAÇO PARA NO MEIO, DURO, COM O PUNHO PARA CIMA.", "FAÍSCA E VAPOR NO COTOVELO.",
		"A LUZ DO OMBRO VAI DE VERDE A VERMELHA.", "A OUTRA MÃO BATE NO COTOVELO E A CABEÇA OLHA O BRAÇO.",
		"O PEITO FICA ABERTO: É A JANELA DE 1 S.", "O TIQUE: \"TSS\" DO COMPRESSOR A CADA GOLPE, NO RITMO."]
	var nx := zx + z2.get_width() + 6
	var nw := 636 - nx
	var jj := 0
	for j in notas.size():
		for ln in quebra(notas[j], nw):
			txt(am, ln, nx, by + 4 + jj * 10, "y1" if j == 0 else "cream")
			jj += 1
		jj += 0 if j == 0 else 0
	am.save_png(mock + "fase10d2_ciborgue_amostra.png")
	# 3x
	var tw3 := 0
	for k in 4:
		tw3 += (rs[k] as Rect2i).grow(6).size.x * 3 + 6
	var a3 := Image.create_empty(tw3 + 6, H * 3 + 20, false, Image.FORMAT_RGBA8)
	a3.fill(L.col("d1"))
	xx = 6
	for k in 4:
		var r3: Rect2i = (rs[k] as Rect2i).grow(6)
		r3.position.y = 0
		r3.size.y = H
		blit(a3, cartao(fr[k], r3, 3), xx, 14)
		txt(a3, "3X - %s (%d PX)" % [nomes[k], alt[k]], xx + 4, 4, "y1")
		xx += r3.size.x * 3 + 6
	a3.save_png(mock + "fase10d2_ciborgue_amostra_x3.png")
	if args.size() > 1:
		for k in 4:
			cartao(fr[k], Rect2i(28, 14, 76, 74), 6).save_png(out + "dbg_cima_%d.png" % k)
	print("ok ", mock)
	quit()
