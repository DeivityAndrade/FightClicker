extends RefCounted
## Fase 10c1 (Artista de Personagens): BIBLIOTECA do VISITANTE (night_final), o chefe final da lenda do Gato Preto.
## Corpo PORTADO SEM MUDAR da amostra aprovada pelo dono (tools/art/make_amostra_fase10b.gd, seção B de
## docs/arte/mockups/fase10b_personagens.png: "gostei mt deme"): o rig comum (IK, comprimentos fixos, contorno só na
## silhueta), a roupa repintada por VOLUME com a luz única, a cabeça, o chapéu e os 3 dedos desenhados à mão como dados.
## O que esta lib ACRESCENTA para a folha final (o resto é a amostra):
##   - 4 CABEÇAS no mesmo encaixe (15x16, âncora 7,8, o pescoço não muda): "mask" (a máscara de sempre, o sorriso NUNCA muda:
##     é a piada), "slip" (a máscara escorregou para a nuca, a pele verde na frente; o da amostra), "torta" (ele pôs a máscara
##     de volta torta: o queixo verde aparece embaixo e o olho amarelo de verdade no buraco), "et" (sem máscara: o rosto
##     VERDE-LIMO com o olho redondo amarelo de pupila deitada; rosto "zonzo" para o K.O.).
##   - a ANTENA presa na CABEÇA (não no chapéu): quando o chapéu pula ou cai, ela fica; no rosto verde ela é dele.
##   - o CHAPÉU em 3 modos: "head" (com hat_off/hat_rot), "fly" (posição absoluta, pulando/caindo), "none".
##   - a BARRIGA EM ONDA (rings 1 = impacto, anéis grandes; 2 = volta, anéis menores) no ponto do soco.
##   - a MÁSCARA SOLTA na mão (mask_hand hf|hb + mask_rot) e a folha do objeto mascara_solta (girando + caída).
## Desenho virado para a DIREITA (a folha espelha). Quadro 128x136, pivô (63,130) = entre os pés, na sola (64 depois de
## espelhar). Poses no espaço do quadro (sem escala extra): as mesmas unidades do VIS_BASE da amostra.

const FW := 128
const FH := 136
const PIV := Vector2(63, 130)
const LV := Vector2(0.55, -0.83)

var L
var P
var M
var R := ""
var last := {}       # dados do último quadro (relativos ao pivô, desenho virado para a direita): hd, hrot, hat, belly
var _builds := {}

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	M = load(R + "tools/art/mundial_lib.gd").new(L, P, R)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func cn(c: Color) -> String:
	return M.cn(c)

const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_BAND := "b3"
const LATEX := ["br1", "sk0", "sk1", "sk2", "y2"]
const CAMISA := ["g2", "g3", "cream", "white", "white"]
const XADREZ := ["b0", "b1", "b1", "b2", "b2"]

# ================================================================================================ cabeças (à mão)
## A máscara de borracha (da amostra aprovada, sem mudar 1 pixel): perfil para a direita, âncora (7,8). Brilho de látex (y),
## sobrancelha pintada (b), OLHO VAZADO (O) com o brilho verde lá dentro (G), sorriso fixo (x), bigode de cabeça para baixo
## (m), costura (j), zíper na nuca (z/Z), cabelo pintado (H/h).
const HEAD_VIS := [
	"....HHHHHH.....",
	"..HHHhhhhhHH...",
	".HHHhhhhhhhhH..",
	"zHHHHHHHssslll.",
	"zSHHHssssyylll.",
	"zSssssbbbbblll.",
	"zSsssssOOsslll.",
	"ZSjsssOGOssllll",
	"zSjssssOsssslll",
	"zSjssssssssslllL",
	"zSjssssssssslll",
	".SjsssssxxxxxS.",
	".SSsssssssxsmm.",
	"..SssssssmmmmS.",
	"...SSsssssssS..",
	"....SSSSSSSS...",
]
## A máscara ESCORREGOU (da amostra): o rosto pintado foi para a nuca, a borda enrolada (R) e a PELE VERDE na frente (u/v/V)
## com o olho redondo amarelo (Y/e) e as pintas que brilham (g).
const HEAD_VIS_SLIP := [
	"..HHHHHH.......",
	"HHHhhhhhHH.....",
	"HHhhhhhhhHR....",
	"HHHHHHHHsRuuu..",
	"SHHHssyysRvvVV.",
	"SbbbbbsssRvgvVV",
	"OOsssssssRvYYvV",
	"GOssssssRvYeYvV",
	"OsssssssRvvYYvV",
	"ssssssssRvvvvvV",
	"sssssxxxRvgvvVV",
	"xxxxx.ssRvvvvV.",
	"sxsmm.ssRuvvvV.",
	"smmmmsssRuuvV..",
	".SSsssssRuuu...",
	"..SSSSSSSS.....",
]
## A máscara posta de volta TORTA (senta_mascara 1, e o arruma antes de assentar): puxada 2 px para cima e para trás, o
## QUEIXO VERDE sobra embaixo, a borda enrolada (R) aparece no pescoço e o olho AMARELO de verdade fica no buraco da máscara
## (o buraco não bate com o olho).
const HEAD_VIS_TORTA := [
	"...HHHHHH......",
	".HHHhhhhhHH....",
	"zHHhhhhhhhhH...",
	"zHHHHHHHsssll..",
	"zSHHsssyylll...",
	"zSsssbbbbbllll.",
	"ZSjssssOOslll..",
	"zSjsssOYeOslll.",
	"zSjsssOYYssslll",
	"zSjsssssssslll.",
	".SjssssxxxxxS..",
	".SSssssssxsmmR.",
	"..RRsssmmmmRRu.",
	"..uuRRRRRRRvvu.",
	"...uvvvvvvvvu..",
	"....uuuuuuuu...",
]
## SEM MÁSCARA: o rosto verde-limo de verdade (bicho de brejo, não cabeça cinza de olho preto). Crânio redondo comprido para
## trás, pintas que brilham (g), o OLHO REDONDO AMARELO de pupila deitada (Y/e), narina (n), boca fina de sapo (w).
const HEAD_ET := [
	".....uuuuu.....",
	"...uuvvvvvuu...",
	"..uvvvvvVVVvu..",
	".uvvgvvvvVVVvu.",
	".uvvvvvvvvVVVu.",
	"uvvvvvvvYYYvVvu",
	"uvvvvvvYYeeYvVu",
	"uvgvvvvYYYYYvvu",
	"uvvvvvvvYYYvvvu",
	"uvvvvgvvvvvvvnu",
	".uvvvvvvvvvvvvu",
	".uvvvvvvvvwwwwu",
	"..uvvvvvvvvvvu.",
	"...uvvvvvvvvu..",
	"....uuvvvvuu...",
	".....uuuuuu....",
]
## Rosto zonzo (K.O.): a pálpebra verde cai pela metade, a pupila vira um risco torto e a boca fica mole.
const FACE_ET_ZONZO := {5: "uvvvvvvvuuuvVvu", 6: "uvvvvvvuYeYYvVu", 7: "uvgvvvvYYYeYvvu", 8: "uvvvvvvvYYYvvvu",
	11: ".uvvvvvvvvwvwvu", 12: "..uvvvvvvvvwvu."}
const HEAD_LEG := {"H": "br0", "h": "br1", "S": "sk0", "s": "sk1", "l": "sk2", "L": "y2", "y": "y2", "b": "br0",
	"O": "ink", "G": "gr3", "x": "r0", "m": "br0", "j": "sk0", "z": "st2", "Z": "st3", "R": "br1",
	"u": "gr0", "v": "gr1", "V": "gr2", "g": "gr3", "Y": "y1", "e": "ink", "n": "gr0", "w": "d1"}
const HEADS := {"mask": HEAD_VIS, "slip": HEAD_VIS_SLIP, "torta": HEAD_VIS_TORTA, "et": HEAD_ET}

## Chapéu de feltro (da amostra), 17x7, âncora (8,6).
const HAT_V := [
	"....kkkkkkkk.....",
	"...kKkkkkKkkl....",
	"...kkkkkkkkkll...",
	"...ffffffffffl...",
	"..kkkkkkkkkkkll..",
	"KKKKKKKKKKKKKKKll",
	".KKKKKKKKKKKKKKK.",
]
const HAT_V_LEG := {"k": "br1", "K": "br0", "l": "br2", "f": "d1"}

## A MÁSCARA SOLTA (objeto e na mão): a cabeça de borracha VAZIA, de perfil para a direita, 15x15, âncora (7,7). O buraco do
## olho agora é fundo (sem o brilho verde), a boca da máscara aberta embaixo (i = o oco escuro de dentro, I = a borda
## enrolada), o zíper aberto na nuca. É a mesma pintura do HEAD_VIS (mesmo cabelo, sorriso e bigode): lê como "a cara dele".
const MASCARA := [
	"....HHHHHH.....",
	"..HHHhhhhhHH...",
	".HHHhhhhhhhhH..",
	"zHHHHHHHssslll.",
	"ziHHHssssyylll.",
	"zisssbbbbblll..",
	"ziSssssOOsslll.",
	"ZiSjssOiOsslll.",
	"ziSjsssOsssslll",
	".iSjsssssssslll",
	".iSjssssxxxxxS.",
	"..iSsssssssxsm.",
	"..IiSssssmmmmS.",
	"...IIiiiiiiII..",
	"....IIIIIIII...",
]
## A máscara CAÍDA no chão, de cara para cima, murcha (achatada): 17x7, âncora (8,6) = o meio da base.
const MASCARA_CHAO := [
	"......HHHHH......",
	"...HHHhhhhhHH....",
	".zHHHHsyyssslll..",
	"zSsssbbbOOsssxll.",
	"zSjsssssssxxxsmm.",
	".SSsssssssssmmmS.",
	"..IIIIIIIIIIIIII.",
]
const MASCARA_LEG := {"H": "br0", "h": "br1", "S": "sk0", "s": "sk1", "l": "sk2", "y": "y2", "b": "br0", "O": "ink",
	"x": "r0", "m": "br0", "j": "sk0", "z": "st2", "Z": "st3", "i": "d1", "I": "br1"}

# ================================================================================================ corpo (o da amostra)
func build_visitante(head: String) -> Dictionary:
	if _builds.has(head):
		return _builds[head]
	var s := 1.12
	var sl := [[-0.2, -4.6, 3.4], [-0.1, -5.0, 3.8], [0.08, -4.8, 3.8], [0.3, -4.0, 3.6], [0.55, -4.4, 4.2],
		[0.75, -5.0, 4.8], [0.9, -5.0, 4.6], [1.0, -4.0, 3.6], [1.07, -2.8, 2.2]]
	var faces := {"normal": {}}
	if head == "et":
		faces["zonzo"] = FACE_ET_ZONZO
	var o := {"lu": 13.5 * s, "lf": 14.5 * s, "lt": 19.0 * s, "ls": 18.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["br0", "br1"], "brow": "br0",
		"head_side": HEADS[head], "head_anchor_side": Vector2i(7, 8),
		"faces_side": faces, "head_legend_extra": HEAD_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_long": false, "sleeve_t": 0.55,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.5,
		"shoes": ["br0", "br1", "br2", "y2", "ink"], "socks": "d1",
		"glove": "plain", "glove_ramp": ["sk0", "sk1", "sk2"],
		"sl_side": sl, "shoulder": 0.92, "hip_w": 0.9, "belly": -0.4,
		"arm_r": [2.4, 1.9, 2.0, 1.6], "leg_r": [3.2, 2.4, 2.2, 1.5]}
	_builds[head] = P.build(o)
	return _builds[head]

## Antena: presa na CABEÇA (topo), haste fina torta e a bolinha que brilha. Debaixo do chapéu só a ponta aparece.
func antena(hd: Vector2, hr: float, id: int) -> void:
	var pts := [V(1, -8), V(2, -12), V(3, -15), V(4, -18), V(5, -20)]
	for i in pts.size() - 1:
		var a: Vector2 = hd + P.rotv(pts[i], hr)
		var e: Vector2 = hd + P.rotv(pts[i + 1], hr)
		for k in 5:
			var q := a.lerp(e, float(k) / 4.0)
			P.put(int(q.x), int(q.y), "st3" if i < 2 else "st2", id)
	var tip: Vector2 = hd + P.rotv(pts[pts.size() - 1], hr)
	for o in [[0, 0, "y2"], [1, 0, "gr3"], [0, -1, "gr3"], [1, -1, "gr2"], [-1, 0, "gr2"], [0, 1, "gr2"], [1, 1, "gr1"]]:
		P.put(int(tip.x) + int(o[0]), int(tip.y) + int(o[1]), o[2], id)

func visitante_hooks(p: Dictionary) -> Dictionary:
	var hat_mode := str(p.get("hat", "head"))
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	var hat_rot: float = p.get("hat_rot", 0.0)
	var head := str(p.get("head_mode", "mask"))
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hd: Vector2 = ctx.hd
		var hr0: float = float(ctx.hrot)
		last["hd"] = hd - O
		last["hrot"] = hr0
		antena(hd, hr0, 42)
		if hat_mode == "head":
			var hp: Vector2 = hd + P.rotv(V(0.0, -6.0), hr0) + hat_off
			P.pmap(41, HAT_V, HAT_V_LEG, hp, Vector2i(8, 6), hr0 + hat_rot)
			last["hat"] = hp - O
		elif hat_mode == "fly":
			var hp2: Vector2 = O + (p.get("hat_pos", Vector2.ZERO) as Vector2)
			P.pmap(41, HAT_V, HAT_V_LEG, hp2, Vector2i(8, 6), hat_rot)
			last["hat"] = hp2 - O
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		# látex: volume com brilho (a borracha brilha mais que pele)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.NEAR_THIGH, P.NEAR_SHIN], ["sk0", "sk1", "sk2"], LATEX, 3.0, 0.02, 0.7)
		M.volume([P.FAR_UP, P.FAR_FORE, P.FAR_THIGH, P.FAR_SHIN], ["sk0", "sk1", "sk2", "br0"], LATEX, 2.5, -0.2, 0.6)
		# camisa social branca, gravata vermelha comprida, botões
		M.volume([P.TORSO, P.NEAR_UP], K_TOP, CAMISA, 4.0, 0.0, 0.55)
		M.volume([P.FAR_UP], K_TOP + ["ink"], ["g1", "g2", "g3", "cream"], 3.0, -0.1, 0.5)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in CAMISA:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 9)
			if ef <= 2 and t > 0.28 and t < 1.0:
				if t > 0.93:
					return "r0"                                  # nó
				return "r2" if (ef == 1 and int(t * 30.0) % 4 != 0) else "r1"
			if ef == 3 and t > 0.3 and int(t * 40.0) % 6 == 0:
				return "g2"                                      # botões
			return null)
		# calção xadrez puxado alto + cinto com fivela grande
		M.volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, XADREZ, 3.5, 0.0, 0.5)
		M.volume([P.FAR_THIGH], K_SHORTS + ["ink"], ["ink", "b0", "b0", "b1"], 3.0, -0.1, 0.5)
		M.each([P.TORSO, P.NEAR_THIGH, P.FAR_THIGH], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in XADREZ + ["ink"] or nm == "ink" and id == P.TORSO:
				return null
			var far: bool = id == P.FAR_THIGH
			var bx: bool = posmod(x, 6) < 2
			var by: bool = posmod(y, 6) < 2
			if posmod(x, 6) == 4 and posmod(y, 6) == 4:
				return "b1" if far else "y0"
			if bx and by:
				return "b2" if far else "b3"
			if bx or by:
				return M.shift(nm, XADREZ, 1) if not far else "b1"
			return null)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			var ef: int = M.to_bg(x, y, fr, 9)
			if ef <= 3:
				return "y1" if ef == 2 else "y0"
			return "br1")
		# luvas de borracha da fantasia: cor do látex, brilho, e os TRÊS dedos (2 vincos na frente do punho)
		for pr in [[P.NEAR_GLOVE, ctx.elf, ctx.hf, false], [P.FAR_GLOVE, ctx.elb, ctx.hb, true], [P.FAR_GLOVE_FRONT, ctx.elb, ctx.hb, true]]:
			var gid: int = pr[0]
			M.each([gid], func(x: int, y: int, id: int):
				var nm: String = M.cname(x, y)
				var k := ["sk0", "g1", "sk1", "g3", "sk2", "white"].find(nm)
				if k < 0:
					return null
				return ["sk0", "sk0", "sk1", "sk0", "sk2", "sk2"][k] if pr[3] else ["sk0", "sk0", "sk1", "sk0", "sk2", "y2"][k])
			var el: Vector2 = pr[1]
			var hand: Vector2 = pr[2]
			var d := (hand - el).normalized()
			var n := Vector2(-d.y, d.x)
			var tip := -999.0
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) == gid:
						tip = maxf(tip, (Vector2(x + 0.5, y + 0.5) - hand).dot(d))
			if tip < -900.0:
				continue
			M.each([gid], func(x: int, y: int, id: int):
				var q := Vector2(x + 0.5, y + 0.5) - hand
				var prj := q.dot(d)
				var la := q.dot(n)
				if prj > tip - 4.5 and prj < tip - 0.2:
					for kk in [-1.3, 1.3]:
						if absf(la - kk) < 0.5:
							return "br1" if pr[3] else "sk0"
				return null)
		# pescoço comprido de borracha: as DOBRAS (anéis)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in LATEX:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			if t > 1.02 and posmod(y, 3) == 0:
				return M.shift(nm, LATEX, -1)
			return null)
		# brilho de látex: 1 px quase branco no alto do ombro e do joelho
		M.each([P.NEAR_UP, P.NEAR_SHIN, P.NEAR_FORE], func(x: int, y: int, id: int):
			if M.cname(x, y) == "sk2" and hashf(x, y, 11) < 0.22:
				return "y2"
			return null)
		# 10c1: a BARRIGA EM ONDA (o soco quica): anéis claros/escuros em volta do ponto do soco, só no tronco
		var rings := int(p.get("rings", 0))
		if rings > 0:
			barriga_onda(ctx, rings)
		# 10c1: a máscara solta na mão
		var mh := str(p.get("mask_hand", ""))
		if mh != "":
			var hpos: Vector2 = ctx.hf if mh == "hf" else ctx.hb
			var mo: Vector2 = p.get("mask_off", V(0, 6))
			mascara_em(hpos + mo, float(p.get("mask_rot", 0.0)), 43)
			last["mask"] = hpos + mo - O
		M.juntas_grossas(3.5)
		recorte()
	return p

## Anéis de onda na borracha da barriga, centrados na frente da barriga (onde o soco do vulto entra). k 1 = impacto (raio
## 13, o centro afunda), k 2 = a volta (raio 8, mais fraco).
func barriga_onda(ctx: Dictionary, k: int) -> void:
	var hip: Vector2 = ctx.hip
	var top: Vector2 = ctx.top
	var fr: Vector2 = ctx.fr
	var a: Vector2 = hip.lerp(top, 0.34)
	var ct := a
	for s in range(0, 20):
		var q: Vector2 = a + fr * float(s)
		if M.idat(int(q.x), int(q.y)) != P.TORSO:
			ct = a + fr * float(maxi(s - 1, 0))
			break
	var rmax := 13.0 if k == 1 else 8.0
	var lista := []
	for y in range(int(ct.y) - 16, int(ct.y) + 17):
		for x in range(int(ct.x) - 16, int(ct.x) + 3):
			if M.idat(x, y) != P.TORSO:
				continue
			var nm: String = M.cname(x, y)
			if nm == "ink" or nm == "":
				continue
			var d := Vector2(x + 0.5 - ct.x, (y + 0.5 - ct.y) * 1.15).length()
			if d > rmax:
				continue
			var c: Color = P.img.get_pixel(x, y)
			# camisa branca: o vinco da onda em cinza médio (o shade de 1-2 tons some no branco); resto: a rampa do material
			var pano: bool = nm in CAMISA or nm == "g1"
			var esc: Color = L.col("g1" if k == 1 else "g2") if pano else L.shade(c, -2 if k == 1 else -1)
			var ring := fmod(d + (0.0 if k == 1 else 1.5), 4.0)
			if k == 1 and d < 2.2:
				lista.append([x, y, L.col("g0") if pano else L.shade(c, -3)])
			elif ring < 1.0:
				lista.append([x, y, esc])
			elif ring < 2.0 and k == 1 and y < int(ct.y) + 2:
				lista.append([x, y, L.col("white")])
	for e in lista:
		P.put(e[0], e[1], e[2], P.TORSO)
	last["belly"] = ct - (PIV as Vector2)

## A máscara solta desenhada no quadro (na mão), centro c, girada.
func mascara_em(c: Vector2, rot: float, id: int) -> void:
	P.pmap(id, MASCARA, MASCARA_LEG, c, Vector2i(7, 7), rot)

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

## Luz de recorte: 1 px mais claro no escuro, na borda do lado da luz (o preto não some no fundo da noite).
func recorte(ids_skip := []) -> void:
	var lista := []
	var mapa := {"ink": "st0", "d1": "st1", "d2": "st1", "r0": "r1", "br0": "br1"}
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			if id == 0 or id in ids_skip:
				continue
			var nm: String = M.cname(x, y)
			if not mapa.has(nm):
				continue
			if M.idat(x + 1, y) == 0 or M.idat(x, y - 1) == 0 or M.idat(x + 1, y - 1) == 0:
				lista.append([x, y, id, mapa[nm]])
	for e in lista:
		P.put(e[0], e[1], e[3], e[2])

## Desenha um quadro (virado para a DIREITA, 128x136, pivô PIV). Depois: `last` tem hd, hrot, hat, belly, mask (rel. pivô).
func visitante(p: Dictionary, tag: String) -> Image:
	last = {}
	var head := str(p.get("head_mode", "mask"))
	var b := build_visitante(head)
	M.cfg(Vector2i(FW, FH), PIV)
	visitante_hooks(p)
	return P.fight_frame(b, p, tag, Vector2i(FW, FH), PIV)

## A folha do objeto MASCARA_SOLTA: quadro 20x20, desenhada virada para a direita (a folha espelha). 0-2 girando no ar (0,
## -90, -180 graus: giros de 90 são limpos, sem serrilha), 3 caída de cara para cima no chão.
func mascara_quadro(i: int) -> Image:
	P.canvas(20, 20)
	if i < 3:
		P.pmap(43, MASCARA, MASCARA_LEG, V(10, 10), Vector2i(7, 7), [0.0, -90.0, -180.0][i])
	else:
		P.pmap(43, MASCARA_CHAO, MASCARA_LEG, V(10, 16), Vector2i(8, 6), 0.0)
	return P.finish()
