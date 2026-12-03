extends SceneTree
## 8b4 (Diretor de Arte): AMOSTRA DOS 3 CANDIDATOS A CAMPEÃO DO RINGUE DA LUA, para o dono escolher (como a do Apagão).
##   CAPIVARÃO NACIONAL (v2 escolhida na Ronda 2a + braçadeira de capitão), REI CALOTA (v1 + manto de capa de banco de
##   bolinhas) e O ROÇADOR (novo: caseiro de terreno baldio, máscara de solda rachada, macacão de terra, facão de roçar
##   que só crava no chão; luta de mão limpa com luva de raspa).
## Para cada um: guarda (rig de luta), pose de entrada/assinatura e o "momento" (só visual, não mexe na luta) na arena
## noturna do Ringue (telhado, caixa-d'água, lua enorme, ringue de lona azul).
## Base: cópia de trechos de make_mockup_ronda2a_capivarao_v2.gd (primitivas, Rei Calota, Capivarão v2), que fica como está.
## Quadro 112x128 com pivô (56,122): a guarda cabe no contrato 112x104 (pivô 56,98); a ENTRADA usa 24 px a mais em cima.
## Desenhado virado para a DIREITA e espelhado como os adversários. Padrão: skill padrao-personagem. Paleta de 45.
##
## Rodar headless de uma pasta temporária com project.godot vazio e APPDATA temporário:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_amostra_ringue_campeao.gd -- <repo> <saida>
## Grava em <saida>: ringue_campeao_amostras.png (prancha) e pecas/*.png (sprites soltos 1x, virados como no jogo).
## Lê (sem gravar) o vulto: assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_body/head_short.png (quadro 0).

const FW := 112
const FH := 128
const PIV := Vector2(56, 122)
const PIV_FLIPX := 55            # pivô x depois do espelho (111 - 56)
const VFW := 96
const VPIV := Vector2i(50, 94)

var L
var P
var R := ""
var report: Array = []
var _hd := Vector2.ZERO          # centro da cabeça do último quadro (para FX)
var _hf := Vector2.ZERO
var _hb := Vector2.ZERO
var _elf := Vector2.ZERO
var _bat := Vector2.ZERO

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ calçados (dados)
const BOTA_FLAT := ["..DMw......", ".DMMw......", ".DMMw......", ".DMMwL.....", ".DMMMwL....", "DMMMMMMLL..", "DMMMMMMMMMD", "ccccccccccc"]
const BOTA_BALL := [".DMw.......", ".DMMw......", ".DMMwL.....", "..DMMwL....", "..DDMMMML..", "....DMMMMMD", ".....cccccc"]
## Pé de fantasia (C): pata redonda gigante, 3 garras de feltro creme na frente, sola escura.
const PATA_FLAT := ["...DMMM.......", "..DMMMMMLL....", ".DMMMMMMMMLL..", "DMMMMMMMMMMMLw", "DMMMMMMMMMMMMw", "DDMMMMMMMMMMMw", ".cccccccccccc."]
const PATA_BALL := ["..DMM.........", "..DMMMLL......", "..DMMMMMMLL...", "...DMMMMMMMLw.", "...DDMMMMMMMMw", "....DDMMMMMMMw", ".....cccccccc."]

func shoes_of(flat: Array, ball: Array, tf: Vector2i, af: Vector2i, tb: Vector2i, ab: Vector2i) -> Dictionary:
	return {"flat": {"rows": flat, "toe": tf, "ankle": af, "ang": 0.0},
		"ball": {"rows": ball, "toe": tb, "ankle": ab, "ang": 0.0},
		"up": {"rows": flat, "toe": tf, "ankle": af, "ang": -90.0}}

# ================================================================================================ cabeças (dados)
## A: capacete feito de calota virada (domo prateado com furos), coroa de porcas de latão soldadas, visor de fresta com
## olho de olho-de-gato vermelho (o "robô"), barba grisalha cheia embaixo. Perfil virado para a direita. Âncora (8,9).
## K/k/j/W = calota (st1/st2/st3/white), Y/y = latão (y0/y1), V = fresta (d1), R/r = refletor (r2/r3),
## G/g/w = barba (g1/g2/g3), S/s/l = pele.
const HEAD_A := [
	"....y.y.y.y......",
	"...YyYyYyYyY.....",
	"...KkkjjjjWWj....",
	"..KkkdkjjdjjWj...",
	"..KkkkkjjjjjjjW..",
	".KKkdkkkkjdjjjjj.",
	"KKKKKkkkkkkkkjjjj",
	".GKKKKKKKKKKKKKKK",
	".GGKVVVVVVVVRrVk.",
	".GGKkkkkkkkkkkkk.",
	"..GGgggggsssll...",
	"..GGggwwgggggsl..",
	"..GGgggggwwggg...",
	"...GGgggggggg....",
	"....GGggwggg.....",
	".....GGgggg......",
]
## B: capacete amarelo de obra com aba comprida e LANTERNA na frente (O/o), óculos de proteção no capacete (q),
## rosto chupado, nariz comprido, sorriso de dentes à mostra (T), bigodinho fino (o). Âncora (8,9).
const HEAD_B := [
	".....JjjjjjJ......",
	"...JjjjjjiiijJ....",
	"..JjjjjjjjiiijjG..",
	"..JjjjjjjjjjjjjGOO",
	".JJJJJJJJJJJJJJGoO",
	"JJJJJJJJJJJJJJJJJ.",
	"..HHHHsssbbbbs....",
	"..HHEQQQQQqqiQL...",
	"..HHEsEssssssll...",
	"..HHEEssssssssl...",
	"...HSsssssssssss..",
	"...HSssssssUUUs...",
	"....SsssssTTTTx...",
	"....SSsssssxxS....",
	".....SSsssss......",
	"......SSSSs.......",
]

func head_a_build() -> Dictionary:
	return {"head_side": HEAD_A, "head_anchor_side": Vector2i(8, 9), "faces_side": {},
		"head_legend_extra": {"K": "st1", "k": "st2", "j": "st3", "W": "white", "d": "d2", "Y": "y0", "y": "y1",
			"V": "d1", "R": "r2", "r": "r3", "G": "g1", "g": "g2", "w": "g3", "H": "d2"}}

func head_b_build() -> Dictionary:
	return {"head_side": HEAD_B, "head_anchor_side": Vector2i(8, 9), "faces_side": {},
		"head_legend_extra": {"J": "y0", "j": "y1", "i": "y2", "G": "g1", "O": "white", "o": "y2", "q": "d1", "Q": "g0",
			"T": "white", "U": "br0", "L": "sk1", "H": "br0"}}

## C: cabeça de capivara de espuma, gigante (25x19 contra 14x14 de uma cabeça normal). Olho de desenho arregalado (E/e),
## remendo costurado (X), orelha pequena com o forro (P), focinho chato com narina (N) e a BOCA de tela (N/n) onde aparece
## o olho de verdade de quem está preso lá dentro (W/e). Dentes da frente amarelos (Y). Âncora (12,10).
const HEAD_C := [
	"....kkk..................",
	"...kPPmk.................",
	"...kPmmk...kkkkkk........",
	"...kmmmmMMMMMMMMMMk......",
	"..kmmmmmmMMMMMMMMMMMk....",
	".kmmmmmmmmMMMMMMMMMMMMk..",
	".kmmmmmmmEEEEmMMMMMMMMMk.",
	"kmmmmmmmEEEEEEmmmMMMMMMMk",
	"kmmmXmmmEEEEeeEmmmmmmmmNk",
	"kmmXmXmmEEEEeeEmmmmmmmmMk",
	"kmmmXmmmmEEEEEmmmmmmmmmMk",
	"kkmmmmmmmmmmmmmmmmmmmmmmk",
	".kmmmmmmmmmmmmNNNNNNNNNmk",
	".kkmmmmmmmmmmNnNnNWeNnNnk",
	"..kkmmmmmmmmmNNnNnNNnNNYk",
	"...kkkmmmmmmmmNNNNNNNNYYk",
	".....kkkkmmmmmmmmmmmmmmk.",
	"........kkkkkkkkkkkkkkk..",
]
const HEAD_C_LEG := {"k": "br1", "m": "br2", "M": "br3", "P": "sk1", "E": "white", "e": "ink", "X": "cream",
	"N": "d1", "n": "g0", "W": "white", "Y": "y0"}

# ================================================================================================ peças (primitivas)
## Elipse sombreada (luz de cima/frente, igual ao rig). ramp = [sombra, base, luz, (brilho)]. ang em graus.
func blob(id: int, c: Vector2, rx: float, ry: float, ramp: Array, ang := 0.0) -> void:
	var m := int(ceil(maxf(rx, ry))) + 1
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			var u := q.x / rx
			var v := q.y / ry
			var r2 := u * u + v * v
			if r2 > 1.0:
				continue
			var nw: Vector2 = P.rotv(Vector2(u, v), ang)
			var lv := nw.dot(P.LD)
			var col = ramp[1]
			if lv > 0.3:
				col = ramp[2]
			elif lv < -0.3:
				col = ramp[0]
			if ramp.size() > 3 and lv > 0.62 and r2 > 0.3:
				col = ramp[3]
			P.put(x, y, col, id)

## Calota: aro claro/escuro, prato, 5 furos radiais, miolo de latão e um ponto de ferrugem. rx/ry = elipse (vista de
## lado fica estreita), ang = giro da elipse.
func hubcap(id: int, c: Vector2, rx: float, ry: float, ang := 0.0, spin := 0.0) -> void:
	var m := int(ceil(maxf(rx, ry))) + 1
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			var u := q.x / rx
			var v := q.y / ry
			var r2 := u * u + v * v
			if r2 > 1.0:
				continue
			var nw: Vector2 = P.rotv(Vector2(u, v), ang)
			var lv := nw.dot(P.LD)
			var col = "st2"
			if r2 > 0.62:                       # aro
				col = "st3" if lv > 0.0 else "st1"
				if lv > 0.65:
					col = "white"
			else:
				col = "st2" if lv > -0.25 else "st1"
				if lv > 0.45 and r2 > 0.25:
					col = "st3"
				var th := atan2(v, u) + deg_to_rad(spin)
				var k := fposmod(th * 5.0 / TAU, 1.0)
				if r2 > 0.14 and r2 < 0.44 and (k < 0.17):
					col = "d2"                  # furo
				if r2 <= 0.08:
					col = "y1" if lv > -0.1 else "y0"   # miolo de latão
			P.put(x, y, col, id)
	# ferrugem
	var rp: Vector2 = c + P.rotv(Vector2(-rx * 0.45, ry * 0.4), ang)
	P.put(int(rp.x), int(rp.y), "br2", id)
	P.put(int(rp.x) + 1, int(rp.y), "br1", id)

## Fio/cabo de 1 px em curva (bezier quadrática com barriga para baixo).
func wire(id: int, a: Vector2, b: Vector2, sag: float, col, col2 = null) -> void:
	var mid := (a + b) * 0.5 + Vector2(0, sag)
	var n := int((a - b).length() * 1.6) + 4
	var last := Vector2i(-999, -999)
	for i in range(n + 1):
		var t := float(i) / float(n)
		var p := a.lerp(mid, t).lerp(mid.lerp(b, t), t)
		var pi := Vector2i(int(floor(p.x)), int(floor(p.y)))
		if pi == last:
			continue
		last = pi
		P.put(pi.x, pi.y, col, id)
		if col2 != null:
			P.put(pi.x, pi.y + 1, col2, id)

## Retângulo girado (caixa) com 3 tons: sombra no lado de trás/baixo, luz em cima.
func box(id: int, c: Vector2, w: float, h: float, ang: float, ramp: Array) -> void:
	var m := int(ceil(maxf(w, h)))
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			if absf(q.x) > w * 0.5 or absf(q.y) > h * 0.5:
				continue
			var col = ramp[1]
			if q.y < -h * 0.5 + 1.5:
				col = ramp[2]
			elif q.x < -w * 0.5 + 1.6 or q.y > h * 0.5 - 1.2:
				col = ramp[0]
			P.put(x, y, col, id)

## Pinta só sobre os pixels de um id (roupa por cima do tronco): fn(x, y) -> cor ou null.
func over_id(id: int, rect: Rect2i, fn: Callable) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if x < 0 or y < 0 or x >= P.cw or y >= P.ch or P.ids[y * P.cw + x] != id:
				continue
			var c = fn.call(x, y)
			if c != null:
				P.put(x, y, c, id)

# ================================================================================================ FX (sem contorno)
func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

## Raio em zigue-zague de a até b: miolo branco, borda amarela, galhos curtos.
func bolt(img: Image, a: Vector2, b: Vector2, seed_: int, segs := 5, amp := 3.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var pts := [a]
	var d := b - a
	var n := Vector2(-d.y, d.x).normalized()
	for i in range(1, segs):
		pts.append(a + d * (float(i) / segs) + n * rng.randf_range(-amp, amp))
	pts.append(b)
	for i in range(pts.size() - 1):
		_seg(img, pts[i], pts[i + 1], "white", "y2")
		if i > 0 and rng.randf() < 0.5:
			var br: Vector2 = pts[i] + (d.normalized() * 3.0 + n * rng.randf_range(-4.0, 4.0))
			_seg(img, pts[i], br, "y2", null)

func _seg(img: Image, a: Vector2, b: Vector2, core, edge) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		if edge != null:
			fx(img, int(p.x), int(p.y) - 1, edge)
			fx(img, int(p.x), int(p.y) + 1, edge)
	for i in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		fx(img, int(p.x), int(p.y), core)

func spark(img: Image, c: Vector2, r: int, big := false) -> void:
	fx(img, int(c.x), int(c.y), "white")
	for k in range(1, r + 1):
		var cc = "y2" if k < r else "y1"
		fx(img, int(c.x) + k, int(c.y), cc)
		fx(img, int(c.x) - k, int(c.y), cc)
		fx(img, int(c.x), int(c.y) + k, cc)
		fx(img, int(c.x), int(c.y) - k, cc)
		if big and k < r:
			fx(img, int(c.x) + k, int(c.y) + k, "y1")
			fx(img, int(c.x) - k, int(c.y) - k, "y1")
			fx(img, int(c.x) + k, int(c.y) - k, "y1")
			fx(img, int(c.x) - k, int(c.y) + k, "y1")

## Estrela de impacto (receita do K.O.: branco no meio, amarelo, borda vermelha), com 8 pontas.
func impact(img: Image, c: Vector2, r: float) -> void:
	for y in range(int(c.y - r - 1), int(c.y + r + 2)):
		for x in range(int(c.x - r - 1), int(c.x + r + 2)):
			var d := Vector2(x + 0.5, y + 0.5) - c
			var a := atan2(d.y, d.x)
			var rr := r * (0.55 + 0.45 * pow(absf(cos(a * 4.0)), 3.0))
			var l := d.length()
			if l > rr:
				continue
			var cc = "white"
			if l > rr * 0.45:
				cc = "y2"
			if l > rr * 0.72:
				cc = "y1"
			if l > rr * 0.9:
				cc = "r2"
			fx(img, x, y, cc)

# ================================================================================================ A: REI CALOTA
func build_a() -> Dictionary:
	var s := 1.14
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "brow": "d1",
		"top": "tshirt", "sleeve_long": true, "shirt": ["d1", "d2", "g0"], "trim": "d1",
		"bottom": "pants", "shorts": ["br0", "br1", "br2"], "band": "br0", "pants_add": 1.2, "pants_shin_t": 0.8,
		"shoes": ["d1", "d2", "g0", "g1", "ink"], "shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "couro", "glove_ramp": ["br2", "br3", "y0"],
		"shoulder": 1.5, "hip_w": 1.3, "belly": 5.0, "arm_r": [4.4, 3.6, 3.8, 2.6], "leg_r": [5.6, 4.3, 3.9, 2.5]}
	o.merge(head_a_build(), true)
	return P.build(o)

## Ganchos da armadura. shield: "hand" (calota na mão da frente), "back" (atrás, armando), "" (arremessada)
func a_hooks(p: Dictionary, shield: String) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		# casco: calota nas costas (silhueta de tartaruga/robô)
		hubcap(29, hip + dn * ln * 0.68 - fr * 9.0, 3.2, 8.5, rad_to_deg(atan2(dn.x, -dn.y)))
		# ombreira de trás espiando
		hubcap(28, ctx.sb + Vector2(-1, -2), 4.5, 3.6)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# peitoral: a calota grande do peito, vista de lado (elipse estreita)
		hubcap(32, hip + dn * ln * 0.4 + fr * 7.5, 6.0, 8.6, ang, 8.0)
		# alças de câmara de pneu segurando o peitoral (por cima do ombro)
		wire(33, top + fr * 1.0 - dn * 1.5, hip + dn * ln * 0.78 + fr * 9.0, 0.0, "d2", "d1")
		# cinturão: câmara de pneu enrolada na cintura (borracha), com o bico da válvula
		var wc := hip + dn * ln * 0.2 + fr * 1.5
		blob(34, wc, 11.5, 3.4, ["d1", "d2", "g0", "g1"], ang)
		P.put(int(wc.x + fr.x * 10.0), int(wc.y - 3.0), "st3", 34)
		P.put(int(wc.x + fr.x * 10.0), int(wc.y - 4.0), "st2", 34)
		# antena de carro no capacete, com a ponta torta e a bolinha vermelha
		var hd: Vector2 = ctx.hd
		var a0 := hd + Vector2(-5, -8)
		var a1 := hd + Vector2(-9, -15)
		var a2 := hd + Vector2(-7, -18)
		wire(41, a0, a1, 0.0, "st2")
		wire(41, a1, a2, 0.0, "st2")
		P.put(int(a2.x), int(a2.y) - 1, "r2", 41)
		P.put(int(a2.x) + 1, int(a2.y) - 1, "r3", 41)
		P.put(int(a2.x), int(a2.y) - 2, "r3", 41)
		_hd = hd
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# ombreira da frente: calota sobre o ombro
		hubcap(63, ctx.sf + Vector2(0, -1.5), 5.6, 4.4, -8.0)
		var hf: Vector2 = ctx.hf
		_hf = hf
		_elf = ctx.elf
		if shield == "hand":
			hubcap(72, hf + Vector2(3.5, -0.5), 5.4, 11.0, 6.0)
		elif shield == "back":
			hubcap(72, hf + Vector2(-2, 0), 7.0, 8.0, -20.0, 20.0)
	return p


func bayer(x: int, y: int) -> float:
	return (float(BAY[y % 4][x % 4]) + 0.5) / 16.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
const SW := 320
const SH := 180
const FLOOR := 160

## Chuva: traços finos inclinados. front = menos e mais claros (passam na frente).
func chuva(im: Image, seed_: int, n: int, c) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var x := rng.randi_range(0, SW + 20)
		var y := rng.randi_range(0, FLOOR + 10)
		for k in 3:
			fx(im, x - k / 2, y + k, c)

## Sombra no chão (elipse em dither) sob o pivô.
func sombra(im: Image, cx: int, rx: int) -> void:
	for y in range(FLOOR - 2, FLOOR + 3):
		for x in range(cx - rx, cx + rx + 1):
			var e := Vector2((x - cx) / float(rx), (y - FLOOR) / 2.5).length()
			if e <= 1.0 and (x + y) % 2 == 0:
				im.set_pixel(x, y, L.col("ink"))

func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

# ================================================================================================ C v2: CAPIVARÃO (o escolhido)
## Cabeça de capivara de verdade em 1x: perfil de "tijolo" (topo reto e comprido, focinho rombudo e alto na frente),
## narinas na ponta de cima (N), orelhinha redonda no alto de trás (P = forro), olho PEQUENO e alto feito de botão
## costurado (d/D aro e miolo, X linha em cruz), remendo cinza com pontos (g/G), costura creme descendo pela bochecha (X),
## boca de tela embaixo do focinho (N/n) com o olho de verdade de quem está lá dentro (W/e) e os dentões amarelos (Y).
## 31x21 (a v1 tinha 25x18; uma cabeça normal tem 14x14). Âncora (14,11).
const HEAD_C2 := [
	"....kkk........................",
	"...kPPmk.......................",
	"...kPmmkkkkkkkkkkkkkkkk........",
	"...kmmmMMMMMMMgggggMMMMMMkk....",
	"..kmmmmmMMMMMMgGgGgMMMMMMMMkk..",
	".kmmmmmmmmMMMMgggggMMMMMMMMMMk.",
	".kmmmmdddmmmmmmmmmmmMMMMMMMNNMk",
	"kmmmmdDXDdmmmmmmmmmmmmmmmMMMMMk",
	"kmmmmdXDXdmmmmmmmmmmmmmmmmmmMMk",
	"kmmmmdDXDdmmmmmmmmmmmmmmmmmmmMk",
	"kmmmmmdddmmmmmmmmmmmmmmmmmmmmMk",
	"kmmXmmmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kmmmXmmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kmmmmXmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kkmmmmXmmmmmmmmmmmmmmmmmmmmmmkk",
	".kmmmmmXmmmmmmmmmmmmkNNNNNNNYYk",
	".kkmmmmmXmmmmmmmmmmkNnNWeNnNYk.",
	"..kkmmmmmmmmmmmmmmmkNNnNnNNNNk.",
	"...kkkmmmmmmmmmmmmmmkkkkkkkkk..",
	".....kkkkmmmmmmmmmmmk..........",
	"........kkkkkkkkkkkk...........",
]
const HEAD_C2_LEG := {"k": "br1", "m": "br2", "M": "br3", "P": "sk1", "d": "d2", "D": "d1", "X": "cream",
	"g": "g1", "G": "cream", "N": "d1", "n": "g0", "W": "white", "e": "ink", "Y": "y0"}
const C2_ANCHOR := Vector2i(14, 11)
var STUN_ROT := 90.0
var _peek := Vector2.ZERO

## Cabeça sem o olho de verdade na tela (atordoado: a cabeça girou e o olho foi parar na gola).
func head_c2_rows(empty_mouth: bool) -> Array:
	var rows: Array = HEAD_C2.duplicate()
	if empty_mouth:
		rows[16] = (rows[16] as String).replace("We", "Nn")
	return rows

func build_c2() -> Dictionary:
	var o := {"lu": 12.5, "lf": 12.5, "lt": 16.5, "ls": 15.0,
		"skin": ["br1", "br2", "br3"],
		"top": "tshirt", "sleeve_t": 0.45, "shirt": ["g3", "cream", "white"], "trim": "r1",
		"bottom": "shorts", "shorts": ["r0", "r1", "r2"], "band": "cream", "shorts_t": 0.52,
		"socks": "cream",
		"shoes": ["br0", "br1", "br2", "cream", "d1"], "shoe_maps": shoes_of(PATA_FLAT, PATA_BALL, Vector2i(13, 5), Vector2i(4, 0), Vector2i(13, 5), Vector2i(3, 0)),
		"glove": "tape", "glove_ramp": ["br1", "br2", "br3"],
		"shoulder": 1.2, "hip_w": 1.45, "belly": 8.5, "arm_r": [4.2, 3.6, 3.8, 2.8], "leg_r": [5.6, 4.6, 4.2, 3.0]}
	return P.build(o)

func _is_col(c: Color, names: Array) -> bool:
	for n in names:
		if c.is_equal_approx(L.col(n)):
			return true
	return false

## Costura da fantasia descendo pela coxa (só no pelo): linha de sombra + pontinhos creme a cada 3 linhas.
func leg_seam(id: int, k: float) -> void:
	var fur := ["br1", "br2", "br3"]
	for y in range(P.ch):
		var x0 := -1
		var x1 := -1
		for x in range(P.cw):
			if P.ids[y * P.cw + x] == id and _is_col(P.img.get_pixel(x, y), fur):
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 < 0 or x1 - x0 < 4:
			continue
		var sx := x0 + int(round((x1 - x0) * k))
		P.put(sx, y, "br1", id)
		if y % 3 == 0:
			P.put(sx + 1, y, "cream", id)

## Meião do Brejo: listras vermelhas no alto do meião creme.
func sock_stripes(id: int) -> void:
	var y0 := 999
	for y in range(P.ch):
		for x in range(P.cw):
			if P.ids[y * P.cw + x] == id and _is_col(P.img.get_pixel(x, y), ["cream", "g3"]):
				y0 = mini(y0, y)
	if y0 == 999:
		return
	for y in range(P.ch):
		var r := y - y0
		if not (r in [2, 3, 6]):
			continue
		for x in range(P.cw):
			if P.ids[y * P.cw + x] == id:
				var c: Color = P.img.get_pixel(x, y)
				if _is_col(c, ["cream"]):
					P.put(x, y, "r2" if r != 3 else "r1", id)
				elif _is_col(c, ["g3"]):
					P.put(x, y, "r1", id)

func c2_hooks(p: Dictionary, hrot := 0.0, stun := false) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# camisa do Brejo: aros vermelhos, mais escuros nas costas (sombra)
		over_id(30, Rect2i(0, 0, FW, FH), func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var sv := q.dot(fr)
			if t > 0.3 and t < 0.92 and fposmod(t * 100.0, 15.0) < 4.5:
				return "r1" if sv < -2.0 else "r2"
			return null)
		# escudinho do time no peito
		var cb := hip + dn * ln * 0.72 + fr * 4.0
		for d in [V(0, 0), V(1, 0), V(2, 0), V(0, 1), V(1, 1), V(2, 1), V(0, 2), V(1, 2), V(2, 2), V(1, 3)]:
			P.put(int(cb.x + d.x), int(cb.y + d.y), "gr1", 30)
		P.put(int(cb.x) + 1, int(cb.y) + 1, "y1", 30)
		# gola de pelúcia, larga e caída (o peso da cabeça amassa os ombros)
		blob(35, top + dn * 1.0 + fr * 0.5, 8.5, 3.8, ["br1", "br2", "br3"], ang)
		var hd: Vector2 = ctx.hd
		P.pmap(P.HEAD, head_c2_rows(stun), HEAD_C2_LEG, hd, C2_ANCHOR, hrot)
		# zíper aberto na nuca
		var z: Vector2 = hd + P.rotv(V(-13, 7), hrot)
		P.put(int(z.x), int(z.y), "st3", P.HEAD)
		P.put(int(z.x) + 1, int(z.y) + 1, "st2", P.HEAD)
		P.put(int(z.x) + 2, int(z.y) + 2, "st3", P.HEAD)
		if stun:
			# a cabeça girou: o olho de verdade aparece na fresta da gola
			_peek = top + fr * 4.5 + dn * 1.5
		_hd = hd
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_hf = ctx.hf
		leg_seam(P.NEAR_THIGH, 0.45)
		leg_seam(P.FAR_THIGH, 0.45)
		sock_stripes(P.NEAR_SHIN)
		sock_stripes(P.FAR_SHIN)
		if stun:
			var g := _peek
			for d in [V(-2, 0), V(-1, 0), V(0, 0), V(1, 0), V(2, 0), V(3, 0), V(-1, 1), V(0, 1), V(1, 1), V(2, 1), V(0, -1), V(1, -1)]:
				P.put(int(g.x + d.x), int(g.y + d.y), "d1", P.NEAR_GLOVE_TOP + 2)
			P.put(int(g.x), int(g.y), "white", P.NEAR_GLOVE_TOP + 2)
			P.put(int(g.x) + 1, int(g.y), "white", P.NEAR_GLOVE_TOP + 2)
			P.put(int(g.x) + 1, int(g.y) + 1, "ink", P.NEAR_GLOVE_TOP + 2)
	return p

## ombros caídos: os dois ombros 2-3 px abaixo do padrão do rig
func slump(p: Dictionary) -> Dictionary:
	var hip: Vector2 = p.hip
	var top: Vector2 = p.top
	var dn := (top - hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	p["sf"] = top + fr * 2.5 - dn * 5.5
	p["sb"] = top - fr * 2.0 - dn * 4.5
	return p

func poses_c2() -> Dictionary:
	var g := c2_hooks(slump({"hip": V(0, -34), "top": V(5, -55), "head": V(13, -66), "toef": V(15, -1), "toeb": V(-7, -1),
		"hf": V(20, -52), "hb": V(16, -55), "gkf": "up", "gkb": "up"}))
	var hi := c2_hooks(slump({"hip": V(4, -30), "top": V(19, -47), "head": V(32, -52), "toef": V(21, -1), "toeb": V(-7, -1),
		"shoeb": "ball", "tw": 1.0, "hf": V(7, -35), "hb": V(1, -38), "gkf": "down", "gkb": "down", "pf": V(-1, 0), "pb": V(-1, 0)}))
	var st := c2_hooks(slump({"hip": V(-1, -33), "top": V(-3, -54), "head": V(1, -67), "toef": V(11, -1), "toeb": V(-5, -1),
		"kf": V(-1, 0.2), "hf": V(9, -36), "hb": V(3, -37), "gkf": "down", "gkb": "down", "pf": V(0.3, 1), "pb": V(0.3, 1)}), STUN_ROT, true)
	return {"guard": g, "hit": hi, "stun": st}

## estrelinhas e o rastro tonto em volta da cabeça
func dizzy(im: Image, c: Vector2) -> void:
	for s in [V(-9, -2), V(0, -6), V(9, -1)]:
		var q: Vector2 = c + s
		fx(im, int(q.x), int(q.y), "white")
		for d in [V(1, 0), V(-1, 0), V(0, 1), V(0, -1)]:
			fx(im, int(q.x + d.x), int(q.y + d.y), "y1")
	for x in range(-11, 12):
		var yy := int(round(3.0 * sin(x * 0.5)))
		if (x + 20) % 3 != 0:
			fx(im, int(c.x) + x, int(c.y) + 2 + yy, "y0")

# ================================================================================================ RINGUE: estado
var _lens := Vector2.ZERO
var _flag_top := Vector2.ZERO
var _bc := {}
const VFW2 := 112
const VPIV2 := Vector2i(56, 98)

# ================================================================================================ REI CALOTA (nacional)
## Manto de capa de banco de bolinhas de madeira (a do táxi): pendurado nas costas, só nos pixels VAZIOS (nunca tapa
## braço nem perna, regra da capa do vulto). Bolinhas cream/br3 em grade 2x2, cordão br1, borda de trás na sombra.
func mantle(hip: Vector2, top: Vector2, dn: Vector2, fr: Vector2) -> void:
	var poly := PackedVector2Array([top - fr * 1.0 + dn * 1.0, top - fr * 10.0, hip - fr * 16.0 - dn * 13.0, hip - fr * 2.0 - dn * 11.0])
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != 0:
				continue
			var q := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(q, poly):
				continue
			var iu := posmod(x, 2)
			var iv := posmod(y, 2)
			var back := (q - top).dot(-fr)
			var c = "br1"
			if iu == 0 and iv == 0:
				var k := posmod(int(floor(x / 2.0)) + int(floor(y / 2.0)) * 2, 5)
				c = "br3" if k == 0 else "cream"
				if back > 9.0:
					c = "br2" if k == 0 else "g3"
			elif iu == 1 and iv == 1:
				c = "br0"
			P.put(x, y, c, 25)
	# franja de bolinhas soltas na barra
	var a := hip - fr * 16.0 - dn * 13.0
	var b := hip - fr * 2.0 - dn * 11.0
	for i in 6:
		var p := a.lerp(b, (i + 0.5) / 6.0) + Vector2(0, 2)
		if P.ids[int(p.y) * P.cw + int(p.x)] == 0:
			P.put(int(p.x), int(p.y), "cream", 25)

func a2_hooks(p: Dictionary, shield: String, crown := false) -> Dictionary:
	a_hooks(p, shield)
	var bt: Callable = p["before_torso"]
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		mantle(ctx.hip, ctx.top, ctx.dn, ctx.fr)
		bt.call(lib, O, ctx)
	if crown:
		var en: Callable = p["end"]
		p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
			en.call(lib, O, ctx)
			# a calota erguida acima da cabeça, deitada (coroação)
			var c: Vector2 = (ctx.hf + ctx.hb) * 0.5 + V(0, -11)
			hubcap(72, c, 9.5, 9.5, 0.0, 14.0)
			_hf = c
	return p

func frames_a2() -> Dictionary:
	var b := build_a()
	var g := a2_hooks({"hip": V(0, -42), "top": V(4, -69), "head": V(8, -80), "toef": V(19, -1), "toeb": V(-7, -1),
		"hf": V(26, -67), "hb": V(15, -70), "pb": V(-0.5, 1.0), "pf": V(1.0, 0.3)}, "hand")
	var s := a2_hooks({"hip": V(0, -43), "top": V(2, -70), "head": V(5, -81), "toef": V(20, -1), "toeb": V(-6, -1),
		"hf": V(12, -93), "hb": V(1, -93), "gkf": "up", "gkb": "up", "pf": V(1, 0.2), "pb": V(-1, 0.2)}, "", true)
	var out := {}
	out["guard"] = P.fight_frame(b, g, "A2 guard", Vector2i(FW, FH), PIV)
	var im: Image = P.fight_frame(b, s, "A2 entrada", Vector2i(FW, FH), PIV)
	# brilho da lua na borda da calota erguida
	spark(im, _hf + V(5, -7), 2)
	spark(im, _hf + V(-7, 4), 1)
	out["sig"] = im
	return out

# ================================================================================================ CAPIVARÃO (nacional)
## v2 escolhida + braçadeira amarela de capitão no braço da frente. Entrada: o BANDEIRAÇO (bandeira do Brejo F.C.
## num mastro de bambu, as duas patas no mastro, cabeça olhando para cima).
func c3_hooks(p: Dictionary, hrot := 0.0, flag := false) -> Dictionary:
	c2_hooks(p, hrot, false)
	var en: Callable = p["end"]
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		en.call(lib, O, ctx)
		# braçadeira de capitão: faixa de 3 px no meio do braço da frente (só no pano/pelo do braço)
		var sf: Vector2 = ctx.sf
		var el: Vector2 = ctx.elf
		var ax := (el - sf)
		var ln := ax.length()
		var dir := ax / ln
		over_id(P.NEAR_UP, Rect2i(0, 0, P.cw, P.ch), func(x: int, y: int):
			var t := (Vector2(x + 0.5, y + 0.5) - sf).dot(dir) / ln
			if t > 0.5 and t < 0.78:
				var side := (Vector2(x + 0.5, y + 0.5) - sf).dot(Vector2(-dir.y, dir.x))
				return "y2" if side < -1.2 else ("y1" if side < 1.0 else "y0")
			return null)
		if flag:
			var hf: Vector2 = ctx.hf
			var hb: Vector2 = ctx.hb
			var d := (hf - hb).normalized()
			var bot := hb - d * 10.0
			var tp := hf + d * 50.0
			_flag_top = tp
			# mastro de bambu (2 px), com nó a cada 9 px
			var n := int((tp - bot).length())
			for i in n + 1:
				var q := bot.lerp(tp, float(i) / n)
				var knot := i % 9 == 0
				P.put(int(q.x), int(q.y), "br1" if knot else "y0", 64)
				P.put(int(q.x) + 1, int(q.y), "br1" if knot else "br3", 64)
			# patas por cima do mastro (repinta as luvas: o mastro passa ATRÁS dos dedos)
			P.draw_glove(P.NEAR_GLOVE_TOP + 1, _bc, ctx.elf, hf, false, "side")
			# bandeira do Brejo: listras vermelhas e creme, escudinho verde, tremulando para trás
			var fw := 38
			var fh := 15
			for k in fw:
				var wave := 2.2 * sin(k * 0.33 + 0.6)
				var lit := cos(k * 0.33 + 0.6)
				for j in fh:
					var x := int(tp.x) - 1 - k
					var y := int(tp.y + wave + j + k * 0.12)
					var stripe := (j / 4) % 2 == 0
					var c = "r2" if stripe else "cream"
					if lit < -0.5:
						c = "r1" if stripe else "g3"
					elif lit > 0.7:
						c = "r3" if stripe else "white"
					var sc := Vector2(k - 12, j - 7)
					if sc.length() < 4.2:
						c = "gr1" if sc.length() > 1.5 else "y1"
					if k == fw - 1 or j == fh - 1:
						c = L.shade(L.col(c), -1)
					P.put(x, y, c, 66)
	return p

func frames_c3() -> Dictionary:
	P.skip_head = true
	var b := build_c2()
	_bc = b
	var g := c3_hooks(slump({"hip": V(0, -34), "top": V(5, -55), "head": V(13, -66), "toef": V(15, -1), "toeb": V(-7, -1),
		"hf": V(20, -52), "hb": V(16, -55), "gkf": "up", "gkb": "up"}))
	var s := c3_hooks(slump({"hip": V(-1, -34), "top": V(2, -56), "head": V(5, -68), "toef": V(17, -1), "toeb": V(-9, -1),
		"hf": V(22, -62), "hb": V(17, -48), "gkf": "side", "gkb": "side", "pf": V(0.2, 1.0), "pb": V(0.4, 1.0)}), -10.0, true)
	var out := {}
	out["guard"] = P.fight_frame(b, g, "C3 guard", Vector2i(FW, FH), PIV)
	out["sig"] = P.fight_frame(b, s, "C3 entrada", Vector2i(FW, FH), PIV)
	P.skip_head = false
	return out

# ================================================================================================ O ROÇADOR (novo)
## Máscara de solda (3/4, virada para a direita): placa da frente alta e lisa, cinza-chumbo gasta (j/k/K), queixo da placa saltado, arranhões (w), catraca de
## regulagem na têmpora (N/n), ferrugem (r) e o VISOR retangular na frente (V moldura, L vidro escuro) RACHADO (c)
## com uma luz fraca lá dentro (G/g). Sem rosto, sem boca. 16x17, âncora (8,9).
const HEAD_R := [
	"...KKkkkkkK.....",
	"..Kkjjjjjjjk....",
	".KkjjwjjjjjjK...",
	".kNjjjjjjjjjjK..",
	"KNnNjjjjjjjjjk..",
	"KkNjVVVVVVVVjk..",
	"KkkjVLLGcLLVjk..",
	"KkkjVLgcLLLVjk..",
	"KkkjVVcVVVVVjk..",
	"Kkkjjjjjjjjjjk..",
	"Kkkjjjjjjjjjjkk.",
	".Kkkjjjjjjjjjjk.",
	".Kkkkjjrjjjjjjk.",
	"..Kkkkjjjjjjjjkk",
	"..KkkkkjjjjjjjkK",
	"...KkkkkkkjjjkK.",
	"....KKkkkkkkkK..",
	"......KKKKKKK...",
]
const HEAD_R_LEG := {"j": "g1", "k": "g0", "K": "d2", "w": "g2", "N": "st1", "n": "st3", "r": "br1", "V": "ink", "L": "d1",
	"G": "gr3", "g": "gr2", "c": "g2"}
const R_ANCHOR := Vector2i(7, 9)

func build_r() -> Dictionary:
	var s := 1.16
	var o := {"lu": 12.5 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["g1", "g2", "g3"],
		"top": "tshirt", "sleeve_long": true, "shirt": ["gr0", "gr1", "gr2"], "trim": "gr0",
		"bottom": "pants", "shorts": ["gr0", "gr1", "gr2"], "band": "gr0", "pants_add": 1.0,
		"belt": ["br0", "br3", "cream", "br3"],
		"shoes": ["d1", "d2", "g0", "g1", "ink"], "shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "couro", "glove_ramp": ["g1", "g2", "g3"],
		"shoulder": 1.3, "hip_w": 1.05, "belly": 1.0, "arm_r": [3.9, 3.1, 3.3, 2.4], "leg_r": [4.9, 3.7, 3.5, 2.3]}
	return P.build(o)

## Barro do macacão: dither de br0/d2 que sobe do pé até ~40% da perna (joelho manchado), só no pano.
func mud(id: int, frac: float) -> void:
	var y0 := 999
	var y1 := -1
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] == id:
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
	if y1 < 0:
		return
	for y in range(y0, y1 + 1):
		var t := float(y - y0) / maxf(1.0, y1 - y0)
		var k := (t - (1.0 - frac)) / frac
		for x in P.cw:
			if P.ids[y * P.cw + x] != id:
				continue
			var c: Color = P.img.get_pixel(x, y)
			if not _is_col(c, ["d2", "gr0", "gr1", "gr2"]):
				continue
			if k > bayer(x, y):
				P.put(x, y, "br1" if _is_col(c, ["gr1", "gr2"]) else "br0", id)

func r_hooks(p: Dictionary, facao := false) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# macacão: zíper/abotoadura na frente, bolso no peito com remendo, alça
		over_id(30, Rect2i(0, 0, FW, FH), func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var sv := q.dot(fr)
			if t > 0.25 and t < 0.95 and absf(sv - 5.0) < 0.6:
				return "gr0"
			if t > 0.6 and t < 0.78 and sv > -1.0 and sv < 3.5:
				return "gr1" if t > 0.62 else "gr0"
			return null)
		var pk := hip + dn * ln * 0.7 + fr * 0.5
		P.put(int(pk.x), int(pk.y), "g2", 30)
		# gola alta do macacão (cobre o pescoço) e a máscara de solda
		blob(35, top + dn * 1.5 + fr * 0.5, 5.2, 3.0, ["gr0", "gr1", "gr2"], ang)
		var hd: Vector2 = ctx.hd
		var hr: float = ctx.hrot
		P.pmap(P.HEAD, HEAD_R, HEAD_R_LEG, hd, R_ANCHOR, hr)
		_lens = hd + P.rotv(V(0, -3), hr)
		_hd = hd
	if facao:
		p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
			facao_draw(O + V(17, -54), O + V(21, 0), 60)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_hf = ctx.hf
		mud(P.NEAR_SHIN, 0.6)
		mud(P.FAR_SHIN, 0.6)
		mud(P.NEAR_THIGH, 0.25)
		mud(P.FAR_THIGH, 0.25)
	return p

## Facão de roçar ENORME, de pé com a ponta cravada no chão (só cena: nada corta, sem sangue). Cabo de madeira com
## cordão enrolado e laço, lâmina larga e cega que alarga para a ponta, fio claro de um lado, ferrugem e um dente.
## a = topo do cabo, b = onde a lâmina entra no chão.
func facao_draw(a: Vector2, b: Vector2, id: int) -> void:
	var d := (b - a)
	var ln := d.length()
	var u := d / ln
	var n := Vector2(-u.y, u.x)        # para a direita (lado do fio quando a lâmina está de pé)
	var hl := 12.0                     # cabo
	for y in range(int(a.y) - 2, int(b.y) + 1):
		for x in range(int(minf(a.x, b.x)) - 8, int(maxf(a.x, b.x)) + 9):
			var q := Vector2(x + 0.5, y + 0.5) - a
			var s := q.dot(u)
			var w := q.dot(n)
			if s < 0.0 or s > ln:
				continue
			if s < hl:
				if absf(w) > 1.6:
					continue
				var c = "br2" if w < 0.0 else "br1"
				if int(s) % 3 == 1:
					c = "cream" if w < 0.0 else "g3"       # cordão enrolado
				if s < 1.5:
					c = "br0"
				P.put(x, y, c, id)
			elif s < hl + 1.5:
				if absf(w) > 3.0:
					continue
				P.put(x, y, "st0", id)                     # virola
			else:
				var t := (s - hl) / (ln - hl)
				var half := 2.0 + 2.4 * t
				var off := 0.8 * t                          # a lâmina barriga para o lado do fio
				var ww := w - off
				if ww < -2.2 or ww > half:
					continue
				var c = "st2"
				if ww < -1.0:
					c = "st1"                               # costas da lâmina
				elif ww > half - 1.2:
					c = "st3"                               # fio (cego)
				if t > 0.5 and t < 0.6 and ww > half - 1.2:
					c = "st1"                               # dente no fio
				if (t > 0.3 and t < 0.36 and ww > -0.5 and ww < 1.2) or (t > 0.74 and t < 0.8 and ww < 0.5):
					c = "br1"                               # ferrugem
				P.put(x, y, c, id)
	# laço do cordão saindo do pomo
	for k in [V(-1, -1), V(-2, -2), V(-3, -2), V(-4, -1), V(-4, 0), V(-3, 1)]:
		P.put(int(a.x + k.x), int(a.y + k.y), "cream", id)

func frames_r() -> Dictionary:
	P.skip_head = true
	var b := build_r()
	var g := r_hooks({"hip": V(0, -42), "top": V(4, -72), "head": V(10, -83), "toef": V(18, -1), "toeb": V(-9, -1),
		"hf": V(26, -62), "hb": V(19, -66), "pf": V(0.6, 1.0), "pb": V(0.0, 1.0)})
	var s := r_hooks({"hip": V(-1, -43), "top": V(0, -73), "head": V(6, -84), "toef": V(12, -1), "toeb": V(-9, -1),
		"hf": V(17, -55), "hb": V(15, -48), "gkf": "down", "gkb": "side", "pf": V(1.0, 0.4), "pb": V(1.0, 0.6)}, true)
	var out := {}
	var im: Image = P.fight_frame(b, g, "R guard", Vector2i(FW, FH), PIV)
	glow(im, _lens, false)
	out["guard"] = im
	out["guard_lens"] = _lens
	var im2: Image = P.fight_frame(b, s, "R entrada", Vector2i(FW, FH), PIV)
	glow(im2, _lens, true)
	# terra levantada onde o facão cravou
	for k in [V(18, -1), V(19, -2), V(24, -1), V(25, -2), V(16, 0), V(26, 0)]:
		fx(im2, int(PIV.x + k.x), int(PIV.y + k.y), "br1")
	fx(im2, int(PIV.x + 22), int(PIV.y - 3), "br2")
	out["sig"] = im2
	P.skip_head = false
	return out

## Luz fraca do visor: 1 px aceso + halo de 1 px em dither (forte = entrada / momento).
func glow(im: Image, c: Vector2, strong: bool) -> void:
	fx(im, int(c.x), int(c.y), "gr3")
	if strong:
		for d in [V(2, 0), V(3, -1), V(2, 1), V(4, 0)]:
			var q: Vector2 = c + d
			if im.get_pixel(int(q.x), int(q.y)).a < 0.5:
				fx(im, int(q.x), int(q.y), "gr2" if d.x < 3 else "gr1")

# ================================================================================================ arena: RINGUE DA LUA
## Telhado à noite (320x180, chão dos lutadores em y 160): céu, lua enorme, cidade, caixa-d'água, platibanda, ringue
## improvisado de lona azul com corda vermelha amarrada em postes de cano, público só nos cantos.
## kind: "" normal | "A" corte de lata | "C" bandeiraço | "R" mato alto
func ringue(kind: String) -> Image:
	var im: Image = L.blank(SW, SH)
	var moon := V(214, 44)
	var mr := 30.0
	# céu: d1 em cima, b0 no meio, b1 em dither perto do horizonte (luz da cidade)
	for y in range(0, 132):
		for x in SW:
			var c = "d1"
			if y > 30 + 20 * bayer(x, y):
				c = "b0"
			if y > 96 + 24 * bayer(x, y):
				c = "b1"
			var dm := (V(x, y) - moon).length()
			if dm < mr + 14.0 and dm > mr and (dm - mr) / 14.0 < bayer(x, y) * 0.9:
				c = "b1" if c != "b1" else "b2"   # halo da lua
			im.set_pixel(x, y, L.col(c))
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	for i in 46:
		var sx := rng.randi_range(0, SW - 1)
		var sy := rng.randi_range(0, 80)
		if (V(sx, sy) - moon).length() < mr + 16.0:
			continue
		fx(im, sx, sy, "cream" if i % 4 else "white")
	# lua enorme: creme, mares em g3, borda de cima/direita branca, borda de baixo/esquerda em g3
	for y in range(int(moon.y - mr) - 1, int(moon.y + mr) + 2):
		for x in range(int(moon.x - mr) - 1, int(moon.x + mr) + 2):
			var q := V(x + 0.5, y + 0.5) - moon
			var r := q.length() / mr
			if r > 1.0:
				continue
			var c = "cream"
			var nrm := q / mr
			if nrm.dot(V(0.6, -0.8)) > 0.62:
				c = "white"
			elif nrm.dot(V(-0.6, 0.8)) > 0.7 and bayer(x, y) > 0.3:
				c = "g3"
			for m in [[V(-9, -6), 7.0], [V(6, 8), 9.0], [V(-4, 14), 4.0], [V(12, -10), 4.5], [V(-16, 8), 3.0]]:
				var dm: float = (q - m[0]).length()
				if dm < m[1] and (dm < m[1] - 1.5 or bayer(x, y) > 0.5):
					c = "g3"
			im.set_pixel(x, y, L.col(c))
	# cidade ao fundo: prédios em d1/d2 com janelas acesas
	var bx := 0
	rng.seed = 41
	while bx < SW:
		var w := rng.randi_range(14, 30)
		var h := rng.randi_range(22, 58)
		var top := 132 - h
		var far := rng.randf() < 0.4
		var cb = "d2" if far else "d1"
		L.R(im, bx, top, w, 132 - top, cb)
		if not far:
			L.R(im, bx + w - 1, top, 1, 132 - top, "b0")        # quina pegando a lua (direita)
		for wy in range(top + 4, 128, 6):
			for wx in range(bx + 3, bx + w - 3, 5):
				if rng.randf() < 0.22:
					L.R(im, wx, wy, 2, 3, "y0" if rng.randf() < 0.7 else "y1")
		if rng.randf() < 0.35:
			L.R(im, bx + w / 2, top - 7, 1, 7, "d1")              # antena
		bx += w + rng.randi_range(0, 3)
	# caixa-d'água em pé (esquerda), sobre estrutura de cano
	var tx := 16
	for k in [0, 34]:
		L.R(im, tx + 4 + k, 84, 3, 48, "st0")
		L.R(im, tx + 6 + k, 84, 1, 48, "st1")
	L.line(im, tx + 6, 96, tx + 38, 120, "st0")
	L.line(im, tx + 38, 96, tx + 6, 120, "st0")
	for y in range(48, 88):
		for x in range(tx, tx + 46):
			var u := float(x - tx) / 45.0
			var c = "st1"
			if u > 0.72:
				c = "st2" if u < 0.9 else "st3"                  # lado da lua
			elif u < 0.18:
				c = "st0"
			if (y - 48) % 9 == 0:
				c = L.shade(L.col(c), -1)                         # aros
			im.set_pixel(x, y, c if c is Color else L.col(c))
	L.R(im, tx - 1, 44, 48, 4, "st0")
	L.R(im, tx + 1, 42, 44, 2, "st2")
	L.R(im, tx + 20, 39, 6, 3, "st1")
	for ly in range(50, 132, 4):
		L.R(im, tx + 40, ly, 4, 1, "g1")                          # escada
	L.R(im, tx + 40, 50, 1, 82, "g0")
	L.R(im, tx + 43, 50, 1, 82, "g0")
	L.text(im, "500L", tx + 12, 64, "st0")
	# bandeirão do Brejo atravessando o fundo (momento do Capivarão), atrás da platibanda
	if kind == "C":
		for x in range(60, 300):
			var wv := 4.0 * sin(x * 0.07)
			var lit := cos(x * 0.07)
			for j in 20:
				var y := int(104 + wv + j)
				var stripe := (j / 5) % 2 == 0
				var c = "r2" if stripe else "cream"
				if lit < -0.55:
					c = "r1" if stripe else "g3"
				elif lit > 0.75:
					c = "r3" if stripe else "white"
				var sc := V(x - 180, (j - 10) * 1.6)
				if sc.length() < 12.0:
					c = "gr1" if sc.length() > 5.0 else "y1"
				im.set_pixel(x, y, L.col(c))
	# platibanda (mureta do telhado)
	L.R(im, 0, 126, SW, 18, "g0")
	L.R(im, 0, 126, SW, 2, "g2")
	L.R(im, 0, 128, SW, 1, "g1")
	for x in range(0, SW, 2):
		if bayer(x, 133) > 0.6:
			im.set_pixel(x, 133 + (x / 2) % 3, L.col("d2"))
	# chão: laje de concreto (g0/d2) com emendas de piche; lona azul do ringue (trapézio)
	for y in range(144, SH):
		for x in SW:
			var c = "g0"
			if bayer(x, y) < 0.35:
				c = "d2"
			if (x + (y - 144) * 2) % 41 == 0:
				c = "d1"
			# lona
			var t := float(y - 144) / float(SH - 144)
			var xl := lerpf(54.0, -6.0, t)
			var xr := lerpf(266.0, 326.0, t)
			if x >= xl and x <= xr:
				c = "b1"
				var lv := 1.0 - absf(x - 172.0) / 130.0 - t * 0.3
				if lv > 0.62 + 0.3 * (bayer(x, y) - 0.5):
					c = "b2"
				if (x + y * 3) % 37 == 0 or (x - y * 2) % 53 == 0:
					c = "b0"                                       # vinco da lona
				if x - xl < 1.5 or xr - x < 1.5:
					c = "b0"
			im.set_pixel(x, y, L.col(c))
	L.R(im, 0, 144, SW, 1, "d1")
	# mato alto (momento do Roçador): capim nas emendas e na base da mureta
	if kind == "R":
		var g := RandomNumberGenerator.new()
		g.seed = 77
		for i in 320:
			var x := g.randi_range(0, SW - 1)
			var y := g.randi_range(144, SH - 1) if g.randf() < 0.7 else 144
			if x > 92 and x < 238 and y > 150:
				continue                                           # deixa o miolo do ringue livre
			var h0 := g.randi_range(5, 15)
			for bl in 3:
				var h := h0 - absi(bl - 1) * 3
				var lean := (bl - 1) * 0.35 + g.randf_range(-0.15, 0.15)
				for k in h:
					var c = "gr0" if k < h / 3 else ("gr1" if k < h - 2 else "gr2")
					fx(im, int(round(x + bl - 1 + lean * k)), y - k, c)
		# capim subindo pela mureta e pelo pé da caixa-d'água
		for x in range(0, SW, 3):
			if bayer(x, 1) > 0.45:
				var h := 4 + int(bayer(x, 3) * 12)
				for k in h:
					fx(im, x, 143 - k, "gr1" if k < h - 1 else "gr2")
	# postes do ringue (cano de ferro) e cordas vermelhas: fundo
	for px in [52, 268]:
		L.R(im, px - 1, 100, 4, 46, "st0")
		L.R(im, px, 100, 1, 46, "st2")
		L.R(im, px - 2, 99, 6, 2, "st1")
	for ry in [110, 118, 126]:
		L.R(im, 52, ry, 217, 1, "r1")
		for x in range(52, 269):
			if x % 7 == 0:
				im.set_pixel(x, ry, L.col("r2"))
	# cordas laterais (do poste de trás para o poste da frente, fora da tela)
	for k in 3:
		var ry: int = 110 + k * 8
		L.line(im, 52, ry, -6, ry + 54, "r1")
		L.line(im, 268, ry, 326, ry + 54, "r1")
	# público: silhuetas nos cantos, de costas para a lua (borda direita pega luz b2)
	var cr := RandomNumberGenerator.new()
	cr.seed = 5
	for side in [[2, 46], [278, 318]]:
		var x0: int = side[0]
		while x0 < side[1]:
			var hy := cr.randi_range(102, 116)
			L.ellipse(im, x0 + 5, hy, 4, 4, "d1")
			L.R(im, x0, hy + 4, 11, 60, "d1")
			L.R(im, x0 + 9, hy + 2, 1, 6, "b1")
			x0 += cr.randi_range(9, 13)
	return im

## sobrepõe com contorno (canvas do rig) e devolve
func overlay(im: Image, draw: Callable) -> void:
	P.canvas(SW, SH)
	draw.call()
	var o: Image = P.finish()
	im.blend_rect(o, Rect2i(0, 0, SW, SH), Vector2i.ZERO)

func vulto_idle() -> Image:
	var body: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_body.png")
	var head: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_head_short.png")
	var f := body.get_region(Rect2i(0, 0, VFW2, 104))
	f.blend_rect(head.get_region(Rect2i(0, 0, VFW2, 104)), Rect2i(0, 0, VFW2, 104), Vector2i.ZERO)
	return f

func cena(champ: Image, kind: String, lens = null) -> Image:
	var im := ringue(kind)
	var vx := 124
	var ox := 198
	sombra(im, vx, 13)
	sombra(im, ox, 16)
	if kind == "R":
		# o facão ficou cravado no canto do ringue
		overlay(im, func(): facao_draw(V(292, 118), V(296, 168), 60))
		for k in [V(292, 169), V(298, 169), V(294, 170)]:
			fx(im, int(k.x), int(k.y), "br1")
	if kind == "A":
		# corte de lata: calotas de pé em volta do ringue, duas ainda rolando
		overlay(im, func():
			for c in [V(22, 156), V(44, 170), V(66, 150), V(256, 150), V(280, 166), V(304, 154)]:
				hubcap(1, c, 3.0, 7.5, 0.0, 30.0)
			hubcap(2, V(96, 170), 3.2, 8.0, 14.0)
			hubcap(2, V(236, 171), 3.2, 8.0, -14.0))
		for s in [V(96, 172), V(236, 174)]:
			var dir := -1 if s.x < 160 else 1
			for k in 3:
				L.R(im, int(s.x) + dir * (6 + k * 4), int(s.y) - 3 + k * 3, 3, 1, "st2")
		for c in [V(22, 150), V(66, 144), V(256, 144), V(304, 148), V(280, 160), V(44, 164)]:
			fx(im, int(c.x) + 1, int(c.y) - 3, "white")
	im.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(vx - VPIV2.x, FLOOR - VPIV2.y))
	var fl := flipped(champ)
	im.blend_rect(fl, Rect2i(0, 0, FW, FH), Vector2i(ox - PIV_FLIPX, FLOOR - int(PIV.y)))
	if kind == "C":
		var cf := RandomNumberGenerator.new()
		cf.seed = 12
		var cols := ["r2", "cream", "y1", "gr2", "white", "r3"]
		for i in 230:
			var x := cf.randi_range(0, SW - 1)
			var y := cf.randi_range(0, 150)
			var c: String = cols[i % cols.size()]
			fx(im, x, y, c)
			if i % 3 == 0:
				fx(im, x + 1, y + (i % 2), c)
	if kind == "R" and lens != null:
		var lp: Vector2 = lens
		var q := V(ox - PIV_FLIPX + (FW - 1 - lp.x), FLOOR - PIV.y + lp.y)
		fx(im, int(q.x), int(q.y), "white")
		fx(im, int(q.x) - 1, int(q.y), "gr3")
		for d in [V(-3, 0), V(-4, -1), V(-3, 1), V(-5, 0), V(-2, -1)]:
			fx(im, int(q.x + d.x), int(q.y + d.y), "gr2" if d.x > -4 else "gr1")
	return im

# ================================================================================================ prancha
func painel(w: int, h: int) -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col("b0"))
	return im

## Quadro sobre fundo noturno liso, linha do chão; corta o topo vazio (cut) e amplia k vezes. Virado como no jogo.
func cartao(fr: Image, k: int, cut := 0) -> Image:
	var bg := painel(FW, FH - cut)
	L.R(bg, 0, int(PIV.y) + 1 - cut, FW, FH, "d1")
	var f := flipped(fr)
	bg.blend_rect(f, Rect2i(0, cut, FW, FH - cut), Vector2i(0, 0))
	return P.scaled(bg, k)

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")

const CAND := [
	{"id": "C", "nome": "CAPIVARÃO", "sub": "(O MASCOTE, AGORA NACIONAL)", "ent": "ENTRADA: BANDEIRAÇO", "mom": "MOMENTO: A TORCIDA DO BREJO SOBE NO TELHADO",
		"pitch": "O MASCOTE PRESO NA FANTASIA VIROU ÍDOLO: A TORCIDA DO BREJO SOBE NO TELHADO COM ELE.",
		"linhas": ["O CAPIVARÃO V2 QUE O SENHOR JÁ ESCOLHEU, ESCALADO: BRAÇADEIRA AMARELA DE CAPITÃO E A BANDEIRA DO",
			"BREJO F.C. NUM MASTRO DE BAMBU. ENTRA BALANÇANDO O BANDEIRÃO. NO MOMENTO, O BANDEIRÃO ATRAVESSA O FUNDO",
			"E CHOVE PAPEL PICADO POR 1 S. CORES QUENTES (MARROM, VERMELHO, CREME): O MAIS ALEGRE DOS TRÊS.",
			"JÁ TEM CABEÇA, CORPO E 3 POSES PRONTAS (RONDA 2A): É O MAIS BARATO DE FAZER A FOLHA COMPLETA."]},
	{"id": "A", "nome": "REI CALOTA", "sub": "(O REI DO FERRO-VELHO)", "ent": "ENTRADA: A COROAÇÃO", "mom": "MOMENTO: CORTE DE LATA",
		"pitch": "O REI DO FERRO-VELHO JURA QUE É ROBÔ: SE COROA COM UMA CALOTA E A CORTE DELE É DE LATA.",
		"linhas": ["CAPACETE DE CALOTA COM COROA DE PORCAS, PEITO E OMBROS DE CALOTA, CINTO DE CÂMARA DE PNEU. NOVO PARA",
			"O RINGUE: MANTO DE CAPA DE BANCO DE BOLINHAS (A DO TÁXI), SÓ NAS COSTAS. ENTRA ERGUENDO UMA CALOTA ACIMA",
			"DA CABEÇA. NO MOMENTO, CALOTAS ROLAM PELA LAJE E PARAM EM PÉ EM VOLTA DO RINGUE, BRILHANDO NA LUA.",
			"O MAIS ENGRAÇADO E O MAIS 'SUPERVILÃO DE GIBI'. PRATA E LATÃO: LÊ BEM NA LUA."]},
	{"id": "R", "nome": "O ROÇADOR", "sub": "(LENDA DO TERRENO BALDIO)", "ent": "ENTRADA: CRAVA O FACÃO", "mom": "MOMENTO: MATO ALTO",
		"pitch": "DUAS LENDAS NO MESMO TELHADO: NUNCA CORRE, NUNCA FALA, CRAVA O FACÃO E VEM DE MÃO LIMPA.",
		"linhas": ["CASEIRO CALADO DE TERRENO BALDIO: MÁSCARA DE SOLDA CINZA-CHUMBO COM O VISOR RACHADO E UMA LUZ FRACA",
			"LÁ DENTRO, MACACÃO VERDE DE SERVIÇO COM BARRO ATÉ O JOELHO, CORDA DE CINTO, LUVA DE RASPA E GALOCHA. ENTRA DEVAGAR",
			"E CRAVA O FACÃO DE ROÇAR NO CHÃO (SÓ CENA: CEGO, ENFERRUJADO, NUNCA ENCOSTA EM NINGUÉM). NO MOMENTO, O",
			"CAPIM BROTA DAS FRESTAS DA LAJE E A LUZ DA MÁSCARA ACENDE. O MAIS ALTO E O ÚNICO SEM ROSTO NENHUM."]},
]

func prancha(fr: Dictionary, lens_r: Vector2) -> Image:
	var colw := 690
	var W := 16 + colw * 3
	var im: Image = L.blank(W, 2200)
	im.fill(L.col("d1"))
	titulo(im, "8B4 - CAMPEÃO DO RINGUE DA LUA: AMOSTRA PARA O DONO ESCOLHER", 16, 12, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_ringue_campeao.gd). RIG DOS ADVERSÁRIOS, PALETA DE 45, VIRADOS PARA A ESQUERDA COMO NO JOGO. PLACEHOLDER: NÃO É A FOLHA FINAL. NADA FOI PARA O JOGO.", 16, 44, "g2", 1)
	var y := 64
	# 1. escala 3x
	titulo(im, "1. ESCALA EM 3X: VULTO | CAPIVARÃO | REI CALOTA | O ROÇADOR (GUARDA)", 16, y)
	y += 24
	var cut := 16
	var lw := (W - 32) / 3
	var lh := FH - cut
	var line := painel(lw, lh)
	L.R(line, 0, int(PIV.y) + 1 - cut, lw, lh, "d1")
	var gy := int(PIV.y) - cut
	var xs := [110, 270, 430, 590]
	line.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(xs[0] - VPIV2.x, gy - VPIV2.y))
	var ids := ["C", "A", "R"]
	for i in 3:
		var f := flipped(fr[ids[i]].guard)
		line.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(xs[i + 1] - PIV_FLIPX, gy - int(PIV.y)))
	var l3: Image = P.scaled(line, 3)
	im.blend_rect(l3, Rect2i(Vector2i.ZERO, l3.get_size()), Vector2i(16, y))
	var labs := ["VULTO (ESCALA)", "CAPIVARÃO", "REI CALOTA", "O ROÇADOR"]
	for i in 4:
		L.text_center(im, labs[i], 16 + xs[i] * 3, y + l3.get_height() - 22, "white", 2, "ink")
	y += l3.get_height() + 16
	# 2. arena 2x + 1x
	titulo(im, "2. A ARENA: RINGUE DA LUA (TELHADO, CAIXA-D'ÁGUA, LUA, LONA AZUL) - 2X E EM 1X (TAMANHO REAL)", 16, y)
	y += 24
	var ar := ringue("")
	var gx := [60, 130, 200, 268]
	sombra(ar, gx[0], 13)
	ar.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(gx[0] - VPIV2.x, FLOOR - VPIV2.y))
	for i in 3:
		sombra(ar, gx[i + 1], 15)
		var f := flipped(fr[ids[i]].guard)
		ar.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(gx[i + 1] - PIV_FLIPX, FLOOR - int(PIV.y)))
	var a2: Image = P.scaled(ar, 2)
	im.blend_rect(a2, Rect2i(Vector2i.ZERO, a2.get_size()), Vector2i(16, y))
	im.blend_rect(ar, Rect2i(Vector2i.ZERO, ar.get_size()), Vector2i(16 + 660, y))
	var vazia := ringue("")
	im.blend_rect(vazia, Rect2i(Vector2i.ZERO, vazia.get_size()), Vector2i(16 + 660 + 340, y))
	L.text(im, "1X COM OS TRÊS", 16 + 660, y + 186, "g3", 1)
	L.text(im, "1X VAZIA (O FUNDO DA AMOSTRA)", 16 + 1000, y + 186, "g3", 1)
	var ty := y + 210
	for ln in ["A ARENA É SÓ CENÁRIO DE AMOSTRA (320X180 AMPLIADO 2X, COMO O BECO DA RONDA 2A). A VERSÃO DO JOGO",
			"SEGUE O CONTRATO DAS ARENAS (640X360, FAIXA DE HUD LISA, PÉS EM Y 318) E SAI NA 8B3.",
			"LUZ: A LUA ESTÁ À DIREITA; OS PERSONAGENS SEGUEM A LUZ DO RIG (CIMA/ESQUERDA), COMO EM TODO O JOGO."]:
		L.text(im, ln, 16 + 660, ty, "cream", 1, "ink")
		ty += 12
	y += a2.get_height() + 20
	# 3. colunas
	titulo(im, "3. CADA CANDIDATO: GUARDA E ENTRADA EM 3X (E 1X), O MOMENTO NO RINGUE EM 2X", 16, y)
	y += 28
	var ymax := y
	for i in 3:
		var cd: Dictionary = CAND[i]
		var id: String = cd.id
		var x0 := 16 + i * colw
		var yy := y
		titulo(im, str(i + 1) + ". " + String(cd.nome), x0, yy, 3)
		L.text(im, cd.sub, x0 + L.text_w(str(i + 1) + ". " + String(cd.nome), 3) + 10, yy + 8, "g3", 2)
		yy += 30
		var g := cartao(fr[id].guard, 3)
		var s := cartao(fr[id].sig, 3)
		im.blend_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(x0, yy))
		im.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x0 + 340, yy))
		L.text(im, "GUARDA", x0 + 6, yy + 6, "g3", 2, "ink")
		L.text(im, String(cd.ent), x0 + 346, yy + 6, "g3", 2, "ink")
		# 1x no canto de baixo de cada cartão
		var g1 := cartao(fr[id].guard, 1)
		var s1 := cartao(fr[id].sig, 1)
		im.blend_rect(g1, Rect2i(Vector2i.ZERO, g1.get_size()), Vector2i(x0 + 336 - FW - 4, yy + g.get_height() - FH - 4))
		im.blend_rect(s1, Rect2i(Vector2i.ZERO, s1.get_size()), Vector2i(x0 + 340 + 336 - FW - 4, yy + s.get_height() - FH - 4))
		yy += g.get_height() + 12
		titulo(im, String(cd.mom), x0, yy, 2, "y2")
		yy += 22
		var sc := cena(fr[id].guard, id, lens_r if id == "R" else null)
		var sc2: Image = P.scaled(sc, 2)
		im.blend_rect(sc2, Rect2i(Vector2i.ZERO, sc2.get_size()), Vector2i(x0, yy))
		yy += sc2.get_height() + 10
		# pitch em 2 linhas grandes
		var words: PackedStringArray = String(cd.pitch).split(" ")
		var cur := ""
		for wd in words:
			var nx := (cur + " " + wd).strip_edges()
			if L.text_w(nx, 2) > colw - 30:
				L.text(im, cur, x0, yy, "y1", 2, "ink")
				yy += 20
				cur = wd
			else:
				cur = nx
		L.text(im, cur, x0, yy, "y1", 2, "ink")
		yy += 26
		for ln in cd.linhas:
			L.text(im, ln, x0, yy, "cream", 1, "ink")
			yy += 12
		ymax = maxi(ymax, yy)
	y = ymax + 16
	for ln in ["TODOS: SEM SANGUE, NADA QUE CORTA (O FACÃO SÓ FICA CRAVADO), NADA DE MORCEGO. O MOMENTO É SÓ VISUAL (COMO O APAGÃO) E NÃO MEXE NA LUTA.",
			"PRECISA DE PIXEL ARTIST HUMANO NA VERSÃO FINAL: ROSTO/MÁSCARA EM 1X, PANO (BANDEIRA, MANTO), CAPIM ANIMADO E A ENTRADA QUADRO A QUADRO."]:
		L.text(im, ln, 16, y, "g3", 1, "ink")
		y += 12
	return im.get_region(Rect2i(0, 0, W, y + 12))

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir: String = args[1].replace("\\", "/").trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(out_dir + "pecas")
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	for i in HEAD_R.size():
		if (HEAD_R[i] as String).length() != 16:
			print("AVISO HEAD_R linha %d tem %d colunas" % [i, (HEAD_R[i] as String).length()])
	var fr := {}
	fr["A"] = frames_a2()
	fr["C"] = frames_c3()
	var rr := frames_r()
	fr["R"] = rr
	prancha(fr, rr.guard_lens).save_png(out_dir + "ringue_campeao_amostras.png")
	var nomes := {"C": "capivarao", "A": "rei_calota", "R": "rocador"}
	for id in nomes:
		for k in ["guard", "sig"]:
			flipped(fr[id][k]).save_png(out_dir + "pecas/ringue_%s_%s.png" % [nomes[id], "guarda" if k == "guard" else "entrada"])
	ringue("").save_png(out_dir + "pecas/ringue_arena_noite.png")
	for k in ["A", "C", "R"]:
		ringue(k).save_png(out_dir + "pecas/ringue_arena_momento_%s.png" % nomes[k])
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out_dir)
	quit()
