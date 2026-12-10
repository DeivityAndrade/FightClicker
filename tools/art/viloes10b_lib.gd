extends RefCounted
## Fase 10b (Artista de Personagens): BIBLIOTECA do chefe da chave mundial do Gato Preto, em 2 fases.
##   night_w3     CORNÉLIO "O Coelho da Lua Torta": o coelho cinza de orelha caída da 10a, de pé e maior que o Magno
##                (amostra aprovada pelo dono: tools/art/make_amostra_fase10b.gd -> docs/arte/mockups/fase10b_personagens.png).
##                Peito de barril, coxa de salto, pé comprido, luvas brancas de mágico, colete vermelho de picadeiro com botões
##                de latão, gravata-borboleta, capa de veludo vermelho com o forro amarelo-lua e a gola alta, cartola amassada
##                com a meia-lua de latão e a carta de copas presa na faixa. Pálpebra pesada de tédio. Não fala.
##                O que a amostra pedia e entrou aqui:
##                  - ORELHA CAÍDA de verdade: sai do mapa da cabeça e vira uma tira com espinha (comprimento fixo), volume de
##                    pelo (borda de trás escura, frente clara, fios de luz, a dobra da raiz com o rosa de dentro, as pontas
##                    de pelo no fim) que BALANÇA pelo movimento da cabeça (atraso + gravidade: no dano a ponta vai para a
##                    frente e volta; deitado, cai no chão). A orelha de trás aparece atrás da nuca.
##                  - CAPA SOLTA: a barra tem onda que anda a cada quadro e a capa vai atrás do corpo com atraso (o quadro
##                    anterior empurra a barra), abrindo no golpe; nunca passa do chão.
##                  - PERNAS DE COELHO: coxa mais grossa com o quarto traseiro (a "anca" de salto), canela mais curta, pé mais
##                    comprido com o tufo de pelo no calcanhar, e o rabinho de algodão sob a barra da capa.
##   night_w3_p1  MAGNO "COM TUDO" (fase 1): o Magno da 10a (viloes10a_lib.gd, mesmo corpo e mesmas poses) com a CASACA e a
##                CARTOLA DOURADAS: a rampa do preto vira a rampa do ouro POR MATERIAL (só o que era casaca/cartola, pelo
##                id da peça e pela cor-chave antes de pintar), com o brilho de recorte em amarelo-claro e LANTEJOULAS que
##                piscam diferente a cada quadro. Forro roxo, estrelas, peitilho, luvas e calça continuam os da 10a.
## Mesma interface do viloes10a_lib.gd (build_fight / prep / post / cn), usada por make_sprites_elenco.gd (modo "viloes10b")
## e por make_sprites_fase10b.gd (folhas grandes, prancha).
##
## Chaves de pose próprias do Cornélio (todas opcionais):
##   cape_sw, cape_open (px a mais de balanço/abertura da capa; somam ao atraso automático), cape_ph (fase da onda da barra),
##   ear_sw (graus a mais na orelha), hat ("head" | "hand" deitada na mão com a boca para a frente | "chest" na mão de trás,
##   copa para baixo, no peito | "up" erguida na mão da frente | "none"), hat_off, hat_rot, card ("" | "band" | "pull" saindo
##   da cartola | "show" erguida de frente | "flick" de lado, rápida), clap (1 = estalo do aplauso entre as luvas)

var L
var P
var M
var VA
var R := ""

const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)

var cur := ""
var _p := {}
var _i := 0
var _gpiv := Vector2(63, 130)
var _action := ""
var _lag := {}          # estado do atraso (capa e orelha) dentro da mesma folha
var last_card := Rect2()   # retângulo da face da carta no último quadro (espaço do desenho, virado para a DIREITA)
var last_boca := Vector2.ZERO
var dx_log := {}        # "ação:quadro" -> deslocamento x (desenho virado para a direita) dos quadros deitados

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	M = load(R + "tools/art/mundial_lib.gd").new(L, P, R)
	VA = load(R + "tools/art/viloes10a_lib.gd").new(L, P, R)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func cn(c: Color) -> String:
	return M.cn(c)

func v2(a) -> Vector2:
	if a is Vector2:
		return a
	if a is Array and (a as Array).size() == 2:
		return Vector2(float(a[0]), float(a[1]))
	return Vector2.ZERO

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

# ================================================================================================ cores-chave e rampas
const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_BAND := "b3"
const PELO := ["d2", "g0", "g1", "g2", "g3"]
const PELO_ESC := ["d1", "d2", "g0", "g1", "g2"]
const COLETE := ["r0", "r1", "r1", "r2", "r3"]
const PRETO := ["ink", "d1", "d2", "g0"]

# ================================================================================================ CORNÉLIO: cabeça (à mão)
## A cabeça da amostra (20x20 + a orelha, âncora (11,9)). A orelha da frente (E/F/f/G/i, colunas 2..11) SAI do mapa na
## hora de montar (sk_rows): no lugar dela entra o crânio de pelo, e a orelha é desenhada à parte (orelha()).
const HEAD_CORN := [
	".......SSSSSSS........",
	".....SSSssslllll......",
	"....ssEfffffiillll....",
	"...SsEfffffiissssll...",
	"..SsEfFFFffESsssssll..",
	"..SsEFFFffESssssssll..",
	"..SEFFFffESsssllsssll.",
	"..SEFFFffESssskkkksll.",
	"..SEGFFffESsssseeWsll.",
	"..SEGFFffESssssSSSslll",
	"..SEGFFffESsssssssslln",
	"..SEGFFffESsssssscccnn",
	"...EGFFfFESssssscdcckc",
	"...EGFFfFESssssccdckc.",
	"...EGFFfFESsccccckww..",
	"...EGFFfFESscccccccc..",
	"...EGFFfFEScccccccc...",
	"...EGFFFFESccccSS.....",
	"..EGFFFFFESSSSS.......",
	"..EGFFFFFE............",
	"..EGFFFFFE............",
	"..EGFFFFFE............",
	"...EFFFFE.............",
	"....EEEE..............",
]
const CORN_LEG := {"S": "g1", "s": "g2", "l": "g3", "L": "cream", "E": "g0", "F": "g1", "f": "g2", "G": "d2", "i": "sk1",
	"k": "d2", "K": "d2", "e": "ink", "c": "cream", "w": "white", "n": "sk1", "W": "white", "d": "g1",
	"b": "d2", "m": "g1", "x": "ink", "o": "g2"}
const ORELHA_CH := "EFfGi"

## O crânio sem a orelha: onde era orelha vira pelo (sombra na nuca, luz no alto), o que ficava abaixo da cabeça some.
func sk_rows() -> Array:
	var out := []
	for j in HEAD_CORN.size():
		var r: String = HEAD_CORN[j]
		var s := ""
		var first := -1
		for i in r.length():
			if r[i] != ".":
				first = i
				break
		for i in r.length():
			var ch := r[i]
			if ORELHA_CH.contains(ch) and i <= 11:
				if j >= 18:
					s += "."
				elif i == first:
					s += "S"
				elif j <= 3:
					s += "l" if i > 6 else "s"
				elif j >= 15 or i <= 3:
					s += "S"
				else:
					s += "s"
			else:
				s += ch
		out.append(s)
	return out

## Cartola do Cornélio (a da amostra), 18x14, âncora (9,13).
const HAT_C := [
	"....dddddddddd....",
	"....Kkkkkkkklll...",
	"....KkkkkkkLkll...",
	"....KkkkkkkLkll...",
	".....KkkkkkkLll...",
	"...WWKkkkkkkLll...",
	"...WRWkkkkkkkll...",
	"...WWWkkkkkkkll...",
	"...WWPpppppppPP...",
	"....PpppyyppPPP...",
	"....KkkkkkkkkkLl..",
	"..KKKkkkkkkkkkkLl.",
	"KKKKkkkkkkkkkkkLLl",
	".KKKKKKKKKKKKKKKK.",
]
const HAT_C_LEG := {"d": "g0", "K": "ink", "k": "d1", "L": "d2", "l": "g0", "P": "r0", "p": "r1", "y": "y1",
	"W": "white", "R": "r2"}
## A mesma cartola sem a carta na faixa (quando ele já tirou a carta).
func hat_sem_carta() -> Array:
	var o := []
	for r in HAT_C:
		o.append((r as String).replace("W", ".").replace("R", "."))
	return o

## Pé de coelho, mais comprido que o da amostra, com o TUFO de pelo no calcanhar (as 2 primeiras linhas) e os 2 dedos.
const PE_COE_FLAT := [
	"DM...............",
	"DMM..............",
	"DDMM.............",
	".DMML............",
	".DMMLLL..........",
	"..DMMLLLLLL......",
	"..DMMMMLLLLLLww..",
	"...DMMMMMMMLLLwww",
	"....ccccccccccccc",
]
const PE_COE_BALL := [
	"DM.............",
	"DMM............",
	"DDMM...........",
	".DMML..........",
	"..DMMLL........",
	"..DMMMLLL......",
	"...DMMMMLLLLw..",
	"....DMMMMMLLLww",
	".....cccccccccc",
]
func pe_coelho() -> Dictionary:
	return {"flat": {"rows": PE_COE_FLAT, "toe": Vector2i(16, 7), "ankle": Vector2i(1, 0), "ang": 0.0},
		"ball": {"rows": PE_COE_BALL, "toe": Vector2i(14, 7), "ankle": Vector2i(1, 0), "ang": 0.0},
		"up": {"rows": PE_COE_FLAT, "toe": Vector2i(16, 7), "ankle": Vector2i(1, 0), "ang": -90.0},
		"kneel": {"rows": PE_COE_FLAT, "toe": Vector2i(16, 7), "ankle": Vector2i(1, 0), "ang": 180.0}}

# ================================================================================================ interface (elenco)
var _builds := {}
func build_fight(oid: String) -> Dictionary:
	if oid == "night_w3_p1":
		return VA.build_fight("night_w1")
	if not _builds.has(oid):
		_builds[oid] = build_cornelio()
	return _builds[oid]

func prep(oid: String, p: Dictionary, action: String, i: int, fs: Vector2i, gpiv: Vector2) -> void:
	cur = oid
	_p = p
	_i = i
	_gpiv = gpiv
	_action = action
	if oid == "night_w3_p1":
		VA.prep("night_w1", p, action, i, fs, gpiv)
		dourar(p, i)
		return
	M.cfg(fs, gpiv)
	M.cur = oid
	# o Cornélio é grande (escala 1,3): deitado ele passaria da borda do quadro. Quanto mais deitado o tronco, mais o
	# corpo inteiro escorrega para o lado dos pés (de leve, sem salto entre os quadros). O deslocamento fica anotado
	# (dx_log) para o registro corrigir as mãos do mesmo quadro.
	var t0: Vector2 = v2(p.get("top", V(3, -78)))
	var h0: Vector2 = v2(p.get("hip", V(0, -46)))
	var dnn := (t0 - h0).normalized()
	var dx := 0.0
	if absf(dnn.y) < 0.8:
		var hd0: Vector2 = v2(p.get("head", t0))
		var esq := minf(hd0.x - 21.0, minf(t0.x, h0.x) - 15.0)
		var dir := -1e9
		for k in ["toef", "toeb"]:
			if p.has(k):
				dir = maxf(dir, v2(p[k]).x + 17.0)
		dir = maxf(dir, h0.x + 12.0)
		if esq < -61.0:
			dx = minf(-61.0 - esq, 61.0 - dir)
		elif dir > 61.0:
			dx = maxf(61.0 - dir, -61.0 - esq)
		dx = roundf(dx)
	if dx != 0.0:
		for k in ["hip", "top", "head", "sf", "sb", "toef", "toeb", "hf", "hb", "ef", "eb"]:
			if p.has(k) and (p[k] is Vector2 or p[k] is Array):
				p[k] = v2(p[k]) + V(dx, 0)
	dx_log[action + ":" + str(i)] = dx
	if i == 0 or str(_lag.get("action", "")) != action:
		_lag = {"action": action, "top": v2(p.get("top", V(3, -78))), "head": v2(p.get("head", V(9, -91))), "cape": 0.0, "ear": 0.0}
	var top: Vector2 = v2(p.get("top", V(3, -78)))
	var head: Vector2 = v2(p.get("head", V(9, -91)))
	var dtop: float = top.x - (_lag.top as Vector2).x
	var dhead: Vector2 = head - (_lag.head as Vector2)
	# capa: o corpo vai para a frente, a barra fica para trás (e volta devagar)
	var cs: float = float(_lag.cape) * 0.55 + dtop * 1.1
	# orelha: a cabeça vai para trás, a ponta vai para a frente (graus; + = ponta para a frente)
	var es: float = float(_lag.ear) * 0.5 - dhead.x * 4.5 + dhead.y * 1.2
	_lag["top"] = top
	_lag["head"] = head
	_lag["cape"] = cs
	_lag["ear"] = es
	if action == "idle":
		es += [0.0, 2.0, -1.0, 1.0][i % 4]
	p["_cape_lag"] = clampf(cs, -4.0, 9.0)
	p["_ear_lag"] = clampf(es, -28.0, 34.0)
	cornelio_hooks(p)

## Depois do quadro desenhado (ainda virado para a DIREITA).
func post(oid: String, im: Image) -> Image:
	if oid == "night_w3_p1":
		return VA.post("night_w1", im)
	return im

# ================================================================================================ MAGNO DOURADO
## Ouro por material: casaca (as peças com a cor-chave da camisa antes de pintar), caudas (id 25) e cartola (41/63).
## Mapa do preto do Magno para o ouro (sombra funda -> brilho), com o recorte claro virando o brilho do ouro.
const OURO := {"ink": "br1", "d1": "br2", "d2": "br3", "g0": "y0", "g1": "y1", "g2": "y1", "st0": "y1", "st1": "y2"}
const OURO_CHAPEU := {"ink": "br1", "d1": "br3", "d2": "y0", "g0": "y1", "st0": "y1", "st1": "y2"}
func dourar(p: Dictionary, i: int) -> void:
	var orig: Callable = p["end"]
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var casaca := {}
		for y in P.ch:
			for x in P.cw:
				var id: int = M.idat(x, y)
				if id in [P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.FAR_UP, P.FAR_FORE] and M.cname(x, y) in K_TOP:
					casaca[y * P.cw + x] = true
		orig.call(lib, O, ctx)
		var muda := []
		for y in P.ch:
			for x in P.cw:
				var k: int = y * P.cw + x
				var id: int = P.ids[k]
				var nm: String = M.cname(x, y)
				var to := ""
				if casaca.has(k) or id == 25:
					to = OURO.get(nm, "")
				elif id == 41 or id == 63:
					to = OURO_CHAPEU.get(nm, "")
				if to == "":
					continue
				# lantejoulas: no ouro médio/claro, pontos que acendem diferente a cada quadro
				var h := hashf(x, y, 31 + i * 7)
				if (to == "y0" or to == "br3") and h < 0.07:
					to = "y1" if to == "br3" else "y2"
				muda.append([x, y, to, id])
		for e in muda:
			P.put(e[0], e[1], e[2], e[3])
		# o brilho da lantejoula maior: uma cruzinha clara em 1 ou 2 pontos do peito (muda de lugar a cada quadro)
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var fr: Vector2 = ctx.fr
		var spots := [hip.lerp(top, 0.62) + fr * 1.5, hip.lerp(top, 0.4) - fr * 1.0, hip.lerp(top, 0.78) - fr * 2.0]
		var sp: Vector2 = spots[i % 3]
		var cx := int(sp.x)
		var cy := int(sp.y)
		if M.idat(cx, cy) == P.TORSO and M.cname(cx, cy) in ["y0", "y1", "br3"]:
			for o in [[0, 0, "white"], [1, 0, "y2"], [-1, 0, "y2"], [0, 1, "y2"], [0, -1, "y2"]]:
				if M.idat(cx + o[0], cy + o[1]) == P.TORSO:
					P.put(cx + o[0], cy + o[1], o[2], P.TORSO)

# ================================================================================================ CORNÉLIO
func build_cornelio() -> Dictionary:
	var s := 1.3
	var sl := [[-0.2, -6.0, 4.6], [-0.1, -6.8, 5.8], [0.08, -6.8, 7.0], [0.3, -6.0, 8.0], [0.55, -6.0, 8.2],
		[0.75, -6.8, 7.8], [0.9, -7.0, 6.8], [1.0, -5.6, 4.8], [1.07, -3.6, 3.0]]
	var o := {"lu": 11.5 * s, "lf": 12.0 * s, "lt": 17.5 * s, "ls": 16.0 * s,
		"skin": ["g1", "g2", "g3"], "hair": ["g1", "g2"], "brow": "d2",
		"head_side": sk_rows(), "head_anchor_side": Vector2i(11, 9),
		"faces_side": M.faces_of(sk_rows(), Vector2i(15, 8), Vector2i(19, 13)), "head_legend_extra": CORN_LEG,
		"top": "tank", "shirt": K_TOP,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 0.3,
		"shoes": ["g0", "g1", "g2", "g3", "d2"], "socks": "", "shoe_maps": pe_coelho(),
		"glove": "plain", "glove_ramp": ["g2", "g3", "white"],
		"sl_side": sl, "shoulder": 1.2, "hip_w": 1.05, "belly": 0.6,
		"arm_r": [3.8, 3.0, 3.0, 2.3], "leg_r": [7.2, 4.6, 3.4, 2.2]}
	return P.build(o)

## Polígono preenchido só no vazio (fica ATRÁS de tudo o que já foi desenhado); nunca passa do chão (floor_y).
func poly_atras(poly: PackedVector2Array, id: int, fn: Callable, atras := true) -> void:
	var bb := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bb = bb.expand(q)
	var chao := int(_gpiv.y)
	for y in range(int(bb.position.y) - 1, mini(int(bb.end.y) + 2, chao + 1)):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			var pt := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, poly):
				continue
			if atras and M.idat(x, y) != 0 and M.idat(x, y) != id:
				continue
			var c = fn.call(pt, x, y)
			if c != null:
				P.put(x, y, c, id)

## Capa de veludo: presa na gola alta atrás do pescoço, cai pelas costas até a canela e abre para trás.
## sw = balanço (atraso + pose), aberta = abertura extra, ph = fase da onda que anda na barra (capa solta).
func capa(ctx: Dictionary, sw: float, aberta: float, ph: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var down := -dn
	var ln := (top - hip).length()
	# deitado: a capa não fica em pé no ar, ela cai para o chão (a "frente" vira para baixo)
	var lying := absf(dn.y) < 0.5
	if lying:
		ln *= 0.72   # deitado: a capa amontoa embaixo do corpo (não escorre até a borda do quadro)
	var A := top + fr * -1.0 + down * 0.5
	var pts := PackedVector2Array()
	pts.append(A + fr * 2.0)
	pts.append(A + fr * -6.0 + down * 2.0)
	pts.append(A + fr * (-10.0 - sw * 0.3) + down * (ln * 0.7))
	pts.append(A + fr * (-15.0 - sw - aberta) + down * (ln * 1.5))
	# a barra: de trás (ponta) para a frente, com a onda andando (ph)
	var p_back := A + fr * (-18.0 - sw * 1.4 - aberta) + down * (ln * 2.15)
	var p_front := A + fr * (-2.0 - sw * 0.3) + down * (ln * 2.2)
	var nb := 7
	for k in nb + 1:
		var t := float(k) / float(nb)
		var q := p_back.lerp(p_front, t)
		var amp := 1.6 * (1.0 - t * 0.6)
		q += down * (sin(t * 7.5 + ph * 1.9) * amp + (1.5 if t > 0.45 and t < 0.6 else 0.0))
		pts.append(q)
	pts.append(A + fr * 1.0 + down * (ln * 1.2))
	var lin := []
	for k in range(3, pts.size() - 1):
		lin.append(pts[k])
	poly_atras(pts, 18, func(pt: Vector2, x: int, y: int):
		var q := pt - A
		var uu := q.dot(down) / (ln * 2.2)
		var ss := q.dot(fr)
		var db := 99.0
		for k in range(lin.size() - 1):
			db = minf(db, (pt - Geometry2D.get_closest_point_to_segment(pt, lin[k], lin[k + 1])).length())
		if db < 1.3 and uu > 0.45:
			return "y1" if db < 0.7 else "y0"
		# dobras do veludo: seguem o balanço (as dobras abrem em leque para a barra)
		var fold := sin(ss * 0.9 + uu * 2.0 + sw * 0.25 * uu + ph * 0.6 * uu)
		var c := "r1"
		if fold > 0.6 and uu > 0.15:
			c = "r2" if hashf(x, y, 5) < 0.35 else "r1"
		elif fold < -0.55:
			c = "r0"
		if ss > -3.0:
			c = "r0"
		if lying and y >= int(_gpiv.y) - 1:
			c = "r0"
		return c)

func gola(ctx: Dictionary) -> void:
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var b0 := top + fr * -2.0 + dn * 1.0
	var poly := PackedVector2Array([b0 + fr * 3.0, b0 + fr * -6.0, b0 + fr * -9.0 + dn * 9.0, b0 + fr * -5.0 + dn * 12.0,
		b0 + fr * -1.5 + dn * 7.0])
	poly_atras(poly, 17, func(pt: Vector2, x: int, y: int):
		var q := pt - b0
		var ss := q.dot(fr)
		var uu := q.dot(dn)
		if ss < -6.5 + uu * -0.2:
			return "y1"
		if ss > -2.5:
			return "y0"
		return "r1" if uu > 5.0 else "r0")

## ORELHA CAÍDA: tira com espinha de comprimento fixo, presa no alto da cabeça. ang = direção do topo (graus, 0 = para
## baixo na cabeça em pé), sw = curva que o balanço dá na ponta (graus). Volume de pelo próprio (a luz vem da frente/cima).
func orelha(hd: Vector2, hrot: float, sw: float, far: bool, id: int) -> void:
	var raiz: Vector2 = hd + P.rotv(V(-4.0 if not far else -6.0, -6.0), hrot)
	# direção na cabeça (um pouco para trás) misturada com a gravidade: deitado, a orelha cai no chão
	var dh: Vector2 = P.rotv(V(-0.18, 1.0).normalized(), hrot)
	var dirv := dh.lerp(V(0, 1), 0.55).normalized()
	var comp := 21.0 if not far else 16.0
	if absf(P.rotv(V(0, 1), hrot).y) < 0.5:
		comp *= 0.7   # deitado: a orelha cai e dobra no chão
		if far:
			return
	var n := 36
	var pts := []
	var q := raiz
	for k in n + 1:
		var u := float(k) / float(n)
		pts.append(q)
		var a := deg_to_rad(sw * pow(u, 1.5) * 1.4)
		q += dirv.rotated(-a) * (comp / float(n))
	var chao := int(_gpiv.y)
	var bb := Rect2(raiz, Vector2.ZERO)
	for e in pts:
		bb = bb.expand(e)
	bb = bb.grow(7)
	var tons: Array = PELO if not far else PELO_ESC
	var frente: Vector2 = P.rotv(V(1, 0), hrot)
	for y in range(int(bb.position.y), mini(int(bb.end.y), chao + 1)):
		for x in range(int(bb.position.x), int(bb.end.x)):
			var pt := Vector2(x + 0.5, y + 0.5)
			var best := 1e9
			var bk := 0
			for k in pts.size():
				var dd: float = (pt - (pts[k] as Vector2)).length_squared()
				if dd < best:
					best = dd
					bk = k
			var u := float(bk) / float(n)
			var p0: Vector2 = pts[maxi(bk - 1, 0)]
			var p1: Vector2 = pts[mini(bk + 1, n)]
			var tg := (p1 - p0).normalized()
			var nr := Vector2(-tg.y, tg.x)           # normal: + = para a frente da cabeça (o lado da luz)
			if nr.dot(frente) < 0.0:
				nr = -nr
			var off := pt - (pts[bk] as Vector2)
			var v := off.dot(nr)
			var along := off.dot(tg)
			# largura: estreita na raiz (presa no alto da cabeça), cheia no meio, a ponta arredondada com as pontas de pelo
			var w := lerpf(2.4, 4.3, smoothstep(0.0, 0.5, u)) if u < 0.5 else lerpf(4.3, 3.7, (u - 0.5) * 2.0)
			if far:
				w *= 0.8
			if bk == n and along > 0.0:
				var tuf := 1.3 * maxf(0.0, cos(v * 2.3))
				if along > w * 0.55 + tuf:
					continue
			if bk == 0 and along < -1.0:
				continue
			if absf(v) > w:
				continue
			if far and M.idat(x, y) != 0:
				continue
			# faixas de luz onduladas ao longo da orelha (o pelo em mechas, não borracha lisa)
			var vv := v / w + 0.13 * sin(u * 31.0 + v * 0.7) * smoothstep(0.12, 0.3, u)
			var c: String = tons[2]
			if vv < -0.72:
				c = tons[0]
			elif vv < -0.22:
				c = tons[1]
			elif vv < 0.32:
				c = tons[2]
			elif vv < 0.8:
				c = tons[3]
			else:
				c = tons[2]
			# a mecha de luz mais clara (só na orelha da frente, no meio do comprimento, com falhas)
			if not far and vv > 0.42 and vv < 0.62 and u > 0.22 and u < 0.78 and hashf(int(u * 9.0), 0, 7) > 0.35:
				c = "cream"
			# ponta: o pelo junta e escurece um tom
			if u > 0.9 and c != tons[0]:
				c = tons[maxi(PELO.find(c) if not far else PELO_ESC.find(c), 1) - 1] if vv < 0.3 else c
			# a dobra da raiz: o alto pega luz, embaixo a sombra, e 1-2 px do rosa de dentro
			if u < 0.12 and not far:
				c = "g3" if vv > -0.25 else "g1"
				if vv > 0.2 and vv < 0.55 and u > 0.05:
					c = "sk1"
			P.put(x, y, c, id)
	if far:
		return
	# sombra de contato: o pelo da cabeça logo na frente da orelha escurece 1 tom
	var lista := []
	for y in range(int(bb.position.y), int(bb.end.y)):
		for x in range(int(bb.position.x), int(bb.end.x)):
			if M.idat(x, y) != P.HEAD:
				continue
			if M.idat(x - 1, y) == id or M.idat(x - 1, y + 1) == id:
				var nm: String = M.cname(x, y)
				if nm in ["g2", "g3"]:
					lista.append([x, y, "g1"])
				elif nm == "cream":
					lista.append([x, y, "g3"])
	for e in lista:
		P.put(e[0], e[1], e[2], P.HEAD)

func chapeu(at: Vector2, rot: float, id := 41, carta := true) -> void:
	P.pmap(id, HAT_C if carta else hat_sem_carta(), HAT_C_LEG, at, Vector2i(9, 13), rot)

## A cartola deitada na mão (boca para a frente) e a boca escura com o forro roxo e a borda acesa.
func cartola_na_mao(hf: Vector2, brilho := 1.0) -> Vector2:
	var hm := hf + V(9, -1)
	P.pmap(63, hat_sem_carta(), HAT_C_LEG, hm, Vector2i(9, 13), -90.0)
	for y in range(int(hm.y) - 10, int(hm.y) + 11):
		for x in range(int(hm.x) - 2, int(hm.x) + 6):
			var e := Vector2((x + 0.5 - (hm.x + 1.5)) / 3.0, (y + 0.5 - hm.y) / 8.4).length()
			if e > 1.0:
				continue
			var c := "ink"
			if e > 0.8:
				if brilho > 0.5:
					c = "y2" if y < int(hm.y) - 2 else ("y1" if y < int(hm.y) + 3 else "y0")
				else:
					c = "d2" if y < int(hm.y) else "d1"
			elif e > 0.55:
				c = "p1" if y < int(hm.y) else "p0"
			elif e < 0.3:
				c = "p0" if brilho > 0.5 else "ink"
			P.put(x, y, c, 64)
	return V(hm.x + 1.5, hm.y)

## Carta de baralho. modo "show" = de frente, grande (12x16, a face lisa 8x11 para a tela pôr o desenho do golpe);
## "pull" = saindo da cartola (só a metade de cima); "flick" = de lado, estreita (o giro rápido do JÁ VI).
func carta(c: Vector2, modo: String) -> void:
	var w := 12
	var h := 16
	if modo == "flick":
		w = 5
	var x0 := int(round(c.x)) - w / 2
	var y0 := int(round(c.y)) - h / 2
	var ylim := y0 + h
	if modo == "pull":
		ylim = y0 + h / 2 + 1
	for y in range(y0, ylim):
		for x in range(x0, x0 + w):
			var bx := x == x0 or x == x0 + w - 1
			var by := y == y0 or y == y0 + h - 1
			var col := "white"
			if bx or by:
				col = "g2" if (x == x0 + w - 1 or y == y0 + h - 1) else "g3"
				if (bx and by):
					continue
			elif modo == "flick":
				col = "white" if x < x0 + 2 else "cream"
			elif x == x0 + 1 or y == y0 + 1 or x == x0 + w - 2 or y == y0 + h - 2:
				col = "cream"
			P.put(x, y, col, 66)
	if modo == "show":
		# os cantos de copas (o naipe da carta da faixa) e a face lisa no meio (o desenho do golpe entra por cima)
		for o in [[2, 2, "r2"], [3, 2, "r2"], [2, 3, "r1"], [w - 3, h - 3, "r2"], [w - 4, h - 3, "r2"], [w - 3, h - 4, "r1"]]:
			P.put(x0 + o[0], y0 + o[1], o[2], 66)
		last_card = Rect2(x0 + 2, y0 + 3, 8, 10)
	elif modo == "flick":
		P.put(x0 + 1, y0 + 2, "r2", 66)
		last_card = Rect2(x0, y0, w, h)
	else:
		last_card = Rect2(x0, y0, w, h)

func cornelio_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("cape_sw", 0.0)) + float(p.get("_cape_lag", 0.0))
	var ab := float(p.get("cape_open", 0.0)) + maxf(float(p.get("_cape_lag", 0.0)), 0.0) * 0.8   # no golpe a capa abre
	var ph := float(p.get("cape_ph", float(_i)))
	var esw := float(p.get("ear_sw", 0.0)) + float(p.get("_ear_lag", 0.0))
	var hat: String = str(p.get("hat", "head"))
	var hat_off: Vector2 = v2(p.get("hat_off", Vector2.ZERO))
	var hat_rot := float(p.get("hat_rot", 0.0))
	var card: String = str(p.get("card", ""))
	var clap := float(p.get("clap", 0.0))
	var brilho := float(p.get("hat_glow", 1.0))
	last_card = Rect2()
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		capa(ctx, sw, ab, ph)
		gola(ctx)
		orelha(ctx.hd, float(ctx.hrot), esw * 0.7, true, 26)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hd: Vector2 = ctx.hd
		orelha(hd, float(ctx.hrot), esw, false, 42)
		if hat == "head":
			var dn0: Vector2 = ctx.dn
			if absf(dn0.y) < 0.45:
				# deitado: a cartola cai da cabeça e para EM PÉ em cima do peito (o mesmo truque do Magno, até no chão)
				var fr0: Vector2 = ctx.fr
				var hip0: Vector2 = ctx.hip
				var top0: Vector2 = ctx.top
				chapeu(hip0.lerp(top0, 0.6) + fr0 * 8.5 + hat_off, hat_rot, 41, true)
			else:
				chapeu(hd + P.rotv(V(0.0, -6.0), ctx.hrot) + hat_off, float(ctx.hrot) - 7.0 + hat_rot, 41, card == "" or card == "band")
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		var dn: Vector2 = ctx.dn
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		# a anca de coelho: o alto da coxa da frente engrossa para trás (o quarto traseiro de salto)
		var nh: Vector2 = ctx.nh
		var knee := Vector2.ZERO
		var nk := 0
		for y in P.ch:
			for x in P.cw:
				if P.ids[y * P.cw + x] == P.NEAR_THIGH and M.idat(x, y + 1) == P.NEAR_SHIN:
					knee += Vector2(x, y)
					nk += 1
		if nk > 0:
			knee /= float(nk)
			var th := (knee - nh)
			if th.length() > 4.0:
				var thn := th.normalized()
				var back := Vector2(-thn.y, thn.x)
				if back.dot(fr) > 0.0:
					back = -back
				var c0 := nh + th * 0.32 + back * 2.6
				for y in range(int(c0.y) - 9, int(c0.y) + 10):
					for x in range(int(c0.x) - 9, int(c0.x) + 10):
						var qq := Vector2(x + 0.5, y + 0.5) - c0
						var e := Vector2(qq.dot(thn) / 8.2, qq.dot(back) / 5.4).length()
						if e > 1.0:
							continue
						var idq: int = M.idat(x, y)
						if idq in [0, 18, 17, P.FAR_THIGH, P.FAR_SHIN, P.FAR_SHOE, 26, P.FAR_UP, P.FAR_FORE]:
							P.put(x, y, "g1", P.NEAR_THIGH)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.NEAR_THIGH, P.NEAR_SHIN, P.NEAR_SHOE], ["g0", "g1", "g2", "g3", "d2"] + K_SHORTS + K_TOP + [K_BAND], PELO, 4.5, 0.02, 0.55)
		M.volume([P.FAR_UP, P.FAR_FORE, P.FAR_THIGH, P.FAR_SHIN, P.FAR_SHOE], ["g0", "g1", "g2", "g3", "d2"] + K_SHORTS + K_TOP + [K_BAND], PELO_ESC, 3.5, -0.05, 0.5)
		for sid in [P.NEAR_SHOE, P.FAR_SHOE]:
			M.each([sid], func(x: int, y: int, id: int):
				if M.idat(x, y + 1) == 0 and M.idat(x, y - 1) == sid:
					return "d2" if sid == P.NEAR_SHOE else "d1"
				return null)
		# colete vermelho (do peito à cintura, aberto na frente mostrando o peito claro) + gravata-borboleta preta
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 10)
			if t > 1.0:
				return null
			if t > 0.9 and ef <= 4:
				return "ink" if (ef <= 2) else "d1"
			if t > 0.22 and t < 0.95 and ef <= 3:
				var e2 := Vector2(float(ef) / 3.0, (t - 0.55) / 0.4).length()
				return "white" if e2 < 0.6 else "cream"
			if t > 0.12 and t < 0.92:
				var nm: String = M.cname(x, y)
				var k := PELO.find(nm)
				var c: String = COLETE[clampi(k, 0, 4)]
				if ef == 4 and int(t * 40.0) % 5 == 0:
					return "y1"
				if ef == 4:
					return "r0"
				if t < 0.16:
					return "r0"
				return c
			return null)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 10)
			if t <= 0.12 and ef <= 4:
				return "cream" if ef > 1 else "g3"
			return null)
		M.juntas_grossas(4.5)
		# rabinho de algodão: atrás do quadril, por cima da capa (só no vazio ou na capa)
		var cauda := hip - fr * 8.5 - dn * 1.5
		for y in range(int(cauda.y) - 4, int(cauda.y) + 5):
			for x in range(int(cauda.x) - 4, int(cauda.x) + 5):
				var qq := Vector2(x + 0.5, y + 0.5) - cauda
				var rr := 3.3 + 0.6 * sin(atan2(qq.y, qq.x) * 5.0)
				if qq.length() > rr:
					continue
				var idq: int = M.idat(x, y)
				if not idq in [0, 18]:
					continue
				var lit := qq.normalized().dot(LV) * minf(qq.length() / 2.0, 1.0)
				var c := "white" if lit > 0.35 else ("cream" if lit > -0.3 else "g3")
				P.put(x, y, c, 19)
		# a meia-lua de latão no broche da gola
		var br := top + fr * -2.5 + dn * -0.5
		for o in [[0, 0, "y1"], [0, 1, "y1"], [1, 2, "y0"], [-1, -1, "y2"], [1, -1, "y1"]]:
			var bx := int(br.x) + int(o[0])
			var by := int(br.y) + int(o[1])
			if M.idat(bx, by) in [17, 18, P.TORSO]:
				P.put(bx, by, o[2], 17)
		var hf: Vector2 = ctx.hf
		var hb: Vector2 = ctx.hb
		if hat == "hand":
			last_boca = cartola_na_mao(hf, brilho)
		elif hat == "up":
			chapeu(hf + V(1, -4) + hat_off, -6.0 + hat_rot, 63, card == "")
		elif hat == "chest":
			# a cartola de boca para cima na luva de trás, encostada no peito (a mão da frente entra nela)
			chapeu(hb + V(0, 6) + hat_off, 180.0 + hat_rot, 63, false)
		if card == "pull":
			carta(hf + V(1, -9), "pull")
		elif card == "show":
			carta(hf + V(1, -13), "show")
		elif card == "flick":
			carta(hb + V(1, -10), "flick")
		elif card == "flick_f":
			carta(hf + V(2, -11), "flick")
		elif card == "show_b":
			carta(hb + V(0, -13), "show")
		if clap > 0.5:
			# o estalo do aplauso: três risquinhos claros saindo das luvas
			var c0 := hf.lerp(hb, 0.5) + V(2, -7)
			for tk in [[V(0, 0), V(0, -3)], [V(-4, 1), V(-6, -1)], [V(4, 1), V(6, -1)]]:
				var a: Vector2 = c0 + (tk[0] as Vector2)
				var e: Vector2 = c0 + (tk[1] as Vector2)
				for k in 4:
					var qd := a.lerp(e, float(k) / 3.0)
					if M.idat(int(qd.x), int(qd.y)) == 0:
						P.put(int(qd.x), int(qd.y), "y2" if k == 0 else "white", 67)
		recorte([18, 17])
	return p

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
