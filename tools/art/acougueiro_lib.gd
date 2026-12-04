extends RefCounted
## Fase 8b4 (Artista de Personagens): BIBLIOTECA do campeão do Ringue da Lua, DERMEVAL NOGUEIRA "O AÇOUGUEIRO"
## (opp_ringue_campeao), versão B escolhida pelo dono na amostra docs/arte/mockups/ringue_terror_amostras.png
## (gerador make_amostra_ringue_acougueiro.gd, que fica como está). Touca de rede de frigorífico, viseira de câmara fria
## embaçada (rosto nunca à mostra), avental branco até abaixo do joelho, galocha branca, cutelo no cordão do avental,
## corrente com gancho de carne (só na entrada). 100% original: nada de máscara de hóquei, de pele ou motosserra.
## EXCEÇÃO DO DONO (só ele, só no visual): sangue vermelho vivo no avental, nas mãos/antebraços, no cutelo, na viseira e
## nas galochas. Nenhum golpe faz sangue sair: tudo aqui é pintura fixa do personagem.
## Corpo = rig comum (personagem_lib.gd). Mesma interface do ringue_lua_lib.gd (build_fight / prep / post / cn), usada
## por make_sprites_elenco.gd (modo "campeao": folhas de luta no contrato 112x104) e por make_sprites_fase8b4.gd
## (entrada e "momento" 128x136, prancha). Padrão: skill padrao-personagem. Paleta de 45.
## Ruído de sujeira/sangue: sempre em COORDENADAS DO CORPO (não da tela), para a mancha andar junto e não "ferver".
##
## Chaves de pose próprias (além das do rig):
##   cut   "cord" (padrão: cutelo enfiado no cordão, atrás do quadril) | "back" (na mão de trás) | "front" (na mão da
##         frente) | "none";  cang = ângulo do cutelo em graus (0 = lâmina para cima, 180 = para baixo)
##   chain "drag" = corrente da mão de trás até o chão, gancho deitado atrás dele
##   bafo  n = nuvem de respiração fria saindo da viseira (n = tamanho, 0 = nada)

var FW := 112
var FH := 104
var PIV := Vector2(55, 98)

var L
var P
var R := ""
var NAME := {}
var _hd := Vector2.ZERO
var _hrot := 0.0
var _bafo := 0
var _drip := Vector2(-1, -1)

const LVL := "B"

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	for k in L.PAL_HEX:
		NAME[String(L.PAL_HEX[k]).to_lower()] = k

func cfg(size: Vector2i, piv: Vector2) -> void:
	FW = size.x
	FH = size.y
	PIV = piv

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ utilidades
func hsh(x: float, y: float, s := 0.0) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453, 1.0)

func cn(c: Color) -> String:
	return NAME.get(c.to_html(false), "")

func idat(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
		return -1
	return P.ids[y * P.cw + x]

func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (BAY[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func blob(id: int, c: Vector2, rx: float, ry: float, ramp: Array, ang := 0.0) -> void:
	var m := int(ceil(maxf(rx, ry))) + 1
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			var u := q.x / rx
			var v := q.y / ry
			if u * u + v * v > 1.0:
				continue
			var nw: Vector2 = P.rotv(Vector2(u, v), ang)
			var lv := nw.dot(P.LD)
			var col = ramp[1]
			if lv > 0.3:
				col = ramp[2]
			elif lv < -0.3:
				col = ramp[0]
			P.put(x, y, col, id)

func wire(id: int, a: Vector2, b: Vector2, sag: float, col) -> void:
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

func over_id(id: int, fn: Callable) -> void:
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != id:
				continue
			var c = fn.call(x, y)
			if c != null:
				P.put(x, y, c, id)

func recolor(id: int, mp: Dictionary, cond = null) -> void:
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != id:
				continue
			var k := cn(P.img.get_pixel(x, y))
			if not mp.has(k):
				continue
			if cond != null and not (cond as Callable).call(x, y):
				continue
			P.put(x, y, mp[k], id)

## Extensão do tronco (costas, frente) na altura t, medida em fr a partir do quadril.
func torso_ext(hip: Vector2, dn: Vector2, fr: Vector2, ln: float, t0: float) -> Vector2:
	var mn := 99.0
	var mx := -99.0
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != P.TORSO:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hip
			if absf(q.dot(dn) / ln - t0) > 0.04:
				continue
			mn = minf(mn, q.dot(fr))
			mx = maxf(mx, q.dot(fr))
	if mn > mx:
		return Vector2(-6, 6)
	return Vector2(mn, mx)

# ================================================================================================ cabeça
## Perfil para a direita: TOUCA DE REDE de frigorífico, larga e frouxa (N/n/M, nós da rede em n), elástico (e), alça
## preta da viseira com fivela (h/B), nuca e orelha (S/s/E) e a VISEIRA DE CÂMARA FRIA embaçada (K borda, F/f plástico
## fosco, w gota de condensação). Atrás do embaçado: só as manchas do olho e da boca (D) e o ponto de brilho (o).
## Mesmo desenho da amostra aprovada. 18x18, âncora (8,11).
const HEAD_K := [
	".....MMNNNNNM.....",
	"...MMNNnNNNnNNM...",
	"..MNNnNNNNnNNNNM..",
	".MNNNNNnNNNNNnNNM.",
	".MNnNNNNNnNNNNNNNM",
	"MNNNNnNNNNNNnNNNNM",
	"MNNNNNNNNnNNNNNNNM",
	"MeeeeeeeeeeeeeeeeK",
	"MhBhhhhhhhhhhhhhhK",
	".SSsSEEKFFFFFFFwFK",
	".SSssEEKFfffDDffFK",
	".SSssESKFfffDoffFK",
	".SSSssSKFfffffffFK",
	"..SSssSKFffffffFFK",
	"..SSSsSKFfffDDDffK",
	"...SSSSKFfffffFFK.",
	"....SSSKFFFFFFFK..",
	".....SSSKKKKKKK...",
]
const HEAD_K_LEG := {"N": "g3", "n": "g2", "M": "g1", "e": "cream", "h": "d1", "B": "st2", "S": "sk0", "s": "sk1",
	"E": "sk2", "K": "d2", "F": "st3", "f": "st2", "D": "d1", "o": "white", "w": "white", "R": "r1", "r": "r2", "Q": "r0"}
const K_ANCHOR := Vector2i(8, 11)
## Sangue na cabeça (B): pingos secos + mão arrastada na viseira (3 riscos) e respingos na touca.
const K_BLOOD := [[16, 13, "Q"], [12, 15, "Q"], [15, 9, "Q"],
	[16, 9, "R"], [15, 10, "R"], [16, 10, "r"], [14, 11, "R"], [15, 11, "R"], [13, 12, "R"], [14, 12, "r"],
	[12, 13, "R"], [16, 12, "R"], [15, 13, "R"], [16, 13, "r"], [14, 14, "R"], [15, 15, "R"], [16, 14, "R"],
	[10, 3, "R"], [13, 5, "R"], [14, 4, "r"], [6, 2, "R"], [16, 16, "Q"]]

func _mark(rows: Array, x: int, y: int, ch: String) -> void:
	var r: String = rows[y]
	if r[x] != ".":
		rows[y] = r.substr(0, x) + ch + r.substr(x + 1)

## Expressões (só o que aparece atrás do embaçado): normal = olho com brilho; dor = olho apertado (sem brilho);
## K.O. = olho fechado (risco) e boca caída; cansado = boca aberta (mancha maior).
func head_rows(face: String) -> Array:
	var rows: Array = HEAD_K.duplicate()
	if face in ["pain", "ko"]:
		_mark(rows, 12, 10, "f")
		_mark(rows, 13, 10, "f")
		_mark(rows, 13, 11, "D")
		_mark(rows, 14, 11, "D")
	if face == "ko":
		_mark(rows, 12, 11, "f")
		_mark(rows, 12, 14, "f")
		_mark(rows, 13, 15, "D")
	if face in ["tired", "roar"]:
		_mark(rows, 12, 13, "D")
		_mark(rows, 13, 13, "D")
	for m in K_BLOOD:
		if face in ["pain", "ko"] and m[1] in [10, 11] and m[0] in [12, 13, 14]:
			continue
		_mark(rows, m[0], m[1], m[2])
	return rows

# ================================================================================================ corpo
const BOTA_FLAT := ["..DMw......", ".DMMw......", ".DMMw......", ".DMMwL.....", ".DMMMwL....", "DMMMMMMLL..", "DMMMMMMMMMD", "ccccccccccc"]
const BOTA_BALL := [".DMw.......", ".DMMw......", ".DMMwL.....", "..DMMwL....", "..DDMMMML..", "....DMMMMMD", ".....cccccc"]
const ESCALA := 1.2

func shoes_of(flat: Array, ball: Array, tf: Vector2i, af: Vector2i, tb: Vector2i, ab: Vector2i) -> Dictionary:
	return {"flat": {"rows": flat, "toe": tf, "ankle": af, "ang": 0.0},
		"ball": {"rows": ball, "toe": tb, "ankle": ab, "ang": 0.0},
		"up": {"rows": flat, "toe": tf, "ankle": af, "ang": -90.0}}

## Grandalhão de ombros enormes, barriga, braço grosso; mãos nuas grandes (o "plain" do rig em pele: lê o soco).
## Pernas no comprimento do rig x escala (as poses do jogador x 1,2 alcançam o chão com o joelho dobrado).
func build_k() -> Dictionary:
	var s := ESCALA
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["sk0", "sk1", "sk2"],
		"top": "tshirt", "sleeve_t": 0.78, "shirt": ["d2", "g0", "g1"], "trim": "d2",
		"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "pants_add": 1.4,
		"shoes": ["g2", "g3", "cream", "white", "d1"], "shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "plain", "glove_ramp": ["sk0", "sk1", "sk2"],
		"shoulder": 1.75, "hip_w": 1.4, "belly": 7.0, "arm_r": [5.2, 4.2, 4.4, 3.4], "leg_r": [6.4, 5.0, 4.6, 3.2]}
	return P.build(o)

# ================================================================================================ sangue (só visual)
## Mãos e antebraços: vermelho vivo quase até o cotovelo; alguns nós dos dedos ainda em pele (lê mão, não luva).
func bloody_arm(id_fore: int, id_hand: int, el: Vector2, h: Vector2, skin_names: Array) -> void:
	var d := h - el
	var dd := maxf(d.length_squared(), 1.0)
	var nrm := Vector2(-d.y, d.x).normalized()
	for y in P.ch:
		for x in P.cw:
			var id: int = P.ids[y * P.cw + x]
			if id != id_fore and id != id_hand:
				continue
			var k := cn(P.img.get_pixel(x, y))
			if not (k in skin_names):
				continue
			var i: int = skin_names.find(k)
			var q := Vector2(x + 0.5, y + 0.5) - el
			var t := q.dot(d) / dd
			var lw := roundf(q.dot(nrm))
			var lt := roundf(t * 12.0)
			var hv := hsh(lt, lw, 3.0)
			if id == id_hand:
				var qh := Vector2(x + 0.5, y + 0.5) - h
				if i >= 1 and hsh(roundf(qh.dot(d.normalized())), roundf(qh.dot(nrm)), 6.0) < 0.22:
					continue            # nó do dedo limpo
				t = 1.0
			if t > 0.1 + 0.4 * hv:
				var c = ["r0", "r1", "r2"][mini(i, 2)]
				if i >= 1 and hsh(lt, lw, 5.0) < 0.12:
					c = "r3"
				P.put(x, y, c, id)

## Manchas num conjunto de pixels. st = [[a, b, raio]] em coordenadas do corpo (a = para a frente, b = para cima a
## partir do quadril). ok(x, y) diz se o pixel aceita. Mancha seca escura por baixo + vermelho vivo, escorridos.
func stains(hip: Vector2, dn: Vector2, fr: Vector2, st: Array, ok: Callable, seed_: float) -> void:
	for y in P.ch:
		for x in P.cw:
			if not ok.call(x, y):
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var a := q.dot(fr)
			var b := -q.dot(dn)
			var la := roundf(a)
			var lb := roundf(b)
			var best := 99.0
			var ba := 0.0
			var bb := 0.0
			var br := 1.0
			for s in st:
				var dv := Vector2(a - float(s[0]), b - float(s[1])).length() / float(s[2]) * (0.78 + 0.44 * hsh(la, lb, seed_))
				if dv < best:
					best = dv
					ba = s[0]
					bb = s[1]
					br = s[2]
			var col = null
			if best < 0.5:
				col = "r1"
			elif best < 0.8:
				col = "r1" if hsh(la, lb, seed_ + 2.0) < 0.45 else "r2"
			elif best < 1.0 and hsh(la, lb, seed_ + 4.0) > 0.35:
				col = "r2"
			elif best < 1.25 and hsh(la, lb, seed_ + 6.0) > 0.7:
				col = "r0"
			if best < 0.8 and Vector2(a - (ba + 0.35 * br), b - (bb + 0.35 * br)).length() < 0.9:
				col = "r3"
			if col != null:
				P.put(x, y, col, P.ids[y * P.cw + x])
	# escorridos: descem do pé de cada mancha pelo corpo (no sentido do quadril, coordenadas do corpo)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_ * 1000.0) + 7
	for s in st:
		for k in 2:
			var a0: float = float(s[0]) + rng.randf_range(-0.6, 0.6) * float(s[2])
			var b0: float = float(s[1]) - float(s[2]) * 0.6
			var ln := int(float(s[2]) * rng.randf_range(0.8, 2.2))
			for j in ln + 1:
				var p := hip + fr * a0 - dn * (b0 - j)
				var xi := int(floor(p.x))
				var yi := int(floor(p.y))
				if ok.call(xi, yi):
					P.put(xi, yi, "r1" if j < ln else "r2", idat(xi, yi))

# ================================================================================================ galocha
## Galocha branca de borracha: o cano sobe pela canela até frac do comprimento (a calça fica por dentro), aro no topo,
## respingos. Medida ao longo da canela (do tornozelo ao joelho), vale em pé ou deitado.
func galocha(id_shin: int, id_shoe: int, frac: float) -> void:
	var sc := Vector2.ZERO
	var ns := 0
	var pts := []
	for y in P.ch:
		for x in P.cw:
			var id: int = P.ids[y * P.cw + x]
			if id == id_shoe:
				sc += Vector2(x, y)
				ns += 1
			elif id == id_shin:
				pts.append(Vector2(x, y))
	if ns == 0 or pts.is_empty():
		return
	sc /= ns
	var knee: Vector2 = pts[0]
	for q in pts:
		if (q - sc).length() > (knee - sc).length():
			knee = q
	var ax := knee - sc
	var lnk := maxf(ax.length(), 1.0)
	var u := ax / lnk
	var lim := lnk * frac
	recolor(id_shin, {"ink": "g1", "d1": "g2", "d2": "g3", "g0": "cream"}, func(x: int, y: int): return (Vector2(x, y) - sc).dot(u) < lim)
	recolor(id_shin, {"g3": "g2", "cream": "g3"}, func(x: int, y: int): return absf((Vector2(x, y) - sc).dot(u) - lim) < 0.7)
	for id in [id_shin, id_shoe]:
		for y in P.ch:
			for x in P.cw:
				if P.ids[y * P.cw + x] != id:
					continue
				var lq := Vector2(x, y) - sc
				var ls := lq.dot(u)
				if id == id_shin and ls >= lim:
					continue
				var k := cn(P.img.get_pixel(x, y))
				if not (k in ["g1", "g2", "g3", "cream", "white"]):
					continue
				var hv := hsh(roundf(ls), roundf(lq.dot(Vector2(-u.y, u.x))), 11.0 + id)
				if hv < 0.14:
					P.put(x, y, "r1" if hv < 0.09 else "r2", id)

# ================================================================================================ cutelo, corrente, gancho
## Cutelo de açougue: cabo de madeira com rebites (s em [0, hl]), lâmina larga (s em [hl, hl+bl], w de -1.5 a bw) com
## o furo no canto, fio claro e sangue cobrindo o fio. u = do cabo para a ponta; n = lado do fio. skip = id que o cabo
## não pinta (o punho fechado por cima). Devolve o canto de baixo do fio.
func cutelo(a: Vector2, u: Vector2, n: Vector2, id: int, skip := -1, hl := 7.0, bl := 16.0, bw := 9.0) -> Vector2:
	u = u.normalized()
	n = n.normalized()
	var ln := hl + bl
	var ext := int(ln + bw) + 3
	for y in range(int(a.y) - ext, int(a.y) + ext):
		for x in range(int(a.x) - ext, int(a.x) + ext):
			var q := Vector2(x + 0.5, y + 0.5) - a
			var s := q.dot(u)
			var w := q.dot(n)
			if s < 0.0 or s > ln:
				continue
			var c = null
			if s < hl:
				if absf(w) > 1.6:
					continue
				if idat(x, y) == skip:
					continue
				c = "br2" if w > 0.0 else "br1"
				if s < 1.2:
					c = "br0"
				if absf(s - 2.5) < 0.6 or absf(s - 5.0) < 0.6:
					c = "st3"
			else:
				if w < -1.6 or w > bw:
					continue
				var sb := s - hl
				c = "st2"
				if w < -0.4:
					c = "st1"
				elif w > bw - 1.2:
					c = "white" if sb > 2.0 else "st3"
				elif w > bw - 2.6:
					c = "st3"
				if sb < 1.0:
					c = "st1"
				if (Vector2(sb - (bl - 3.0), w - 1.6)).length() < 1.3:
					continue                             # furo
				var ls := roundf(sb)
				var lw := roundf(w)
				if hsh(ls, lw, 21.0) < 0.06:
					c = "st1"
				var hv := hsh(ls, lw, 13.0)
				var cover := 0.5 + 3.0 * hsh(ls, 0.0, 4.0)   # sangue no fio e um pouco acima: o aço continua lendo
				if w > bw - 3.0 - cover:
					c = "r1" if hv < 0.6 else "r2"
					if w > bw - 1.2 and hv < 0.5:
						c = "r3"
			P.put(x, y, c, id)
	return a + u * ln + n * (bw - 0.5)

## Corrente de 1 elo por 2 px de a até b (barriga para baixo), elos alternando de frente (2x2) e de lado (1 px).
func corrente(a: Vector2, b: Vector2, sag: float, id: int, dark := false) -> void:
	var mid := (a + b) * 0.5 + Vector2(0, sag)
	var n := int((a - b).length() / 2.0) + 1
	var c1 = "st0" if dark else "st1"
	var c2 = "st1" if dark else "st3"
	for i in range(n + 1):
		var t := float(i) / n
		var p := a.lerp(mid, t).lerp(mid.lerp(b, t), t)
		if i % 2 == 0:
			P.put(int(p.x), int(p.y), c1, id)
			P.put(int(p.x) + 1, int(p.y), c1, id)
			P.put(int(p.x), int(p.y) + 1, c1, id)
			P.put(int(p.x) + 1, int(p.y) + 1, c1, id)
			P.put(int(p.x), int(p.y), c2, id)
		else:
			P.put(int(p.x), int(p.y), c1, id)

## Gancho de carne em S (p = olho de cima). deitado = no chão, aberto para trás.
const GANCHO := [".ww.", "w..w", "w..s", ".ss.", "..s.", "..s.", "..s.", "s.s.", "s.s.", ".s..", ]
const GANCHO_DEITADO := ["..........ww", "..sss....w.w", ".s...ssss.ww", "s...........", "s...s.......", ".sss........"]
func gancho(p: Vector2, id: int, deitado := false, dark := false, sangue := "") -> void:
	var lg := {"s": "st1" if dark else "st2", "w": "st2" if dark else "st3"}
	if deitado:
		P.pmap(id, GANCHO_DEITADO, lg, p, Vector2i(11, 1))
	else:
		P.pmap(id, GANCHO, lg, p, Vector2i(1, 0))
	if sangue != "":
		var tip := p + (V(-11, 4) if deitado else V(0, 8))
		P.put(int(tip.x), int(tip.y), sangue, id)

func _udir(ang: float) -> Vector2:
	var r := deg_to_rad(ang)
	return Vector2(sin(r), -cos(r))

# ================================================================================================ ganchos do rig
func hooks(p: Dictionary) -> Dictionary:
	var cut: String = str(p.get("cut", "cord"))
	var chain: String = str(p.get("chain", ""))
	_bafo = int(p.get("bafo", 0))
	if str(p.get("face", "")) == "tired" and _bafo == 0:
		_bafo = 2
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = (ctx.top - hip).length()
		if cut == "cord":
			# cutelo enfiado no cordão do avental, atrás do quadril (a lâmina aparece atrás da coxa)
			var a: Vector2 = hip + dn * ln * 0.36 - fr * 8.5
			var u := (-dn * 0.9 - fr * 0.45)
			cutelo(a, u, Vector2(-u.y, u.x) * -1.0, 26, -1, 6.0, 14.0, 8.0)
		elif cut == "back":
			var hb: Vector2 = ctx.hb
			var u2 := _udir(float(p.get("cang", 0.0)))
			var n2 := Vector2(-u2.y, u2.x) if u2.y < 0.0 else Vector2(u2.y, -u2.x)   # o fio sempre para a frente
			_drip = cutelo(hb - u2 * 4.0, u2, n2, 26, P.FAR_GLOVE, 8.0, 15.0, 9.0)
		if chain == "drag":
			var hb2: Vector2 = ctx.hb
			var end := O + V(-40, -3)
			corrente(hb2 + V(-1, 4), end, 5.0, 23)
			gancho(end + V(-1, 1), 23, true, false, "r1")
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# avental no peito/barriga (lado da frente do tronco), borda de trás em sombra, cordão na cintura
		var ap := {"d2": "g3", "g0": "cream", "g1": "white", "d1": "g2", "ink": "g2"}
		over_id(P.TORSO, func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var sv := q.dot(fr)
			var bb := -1.0 if t < 0.55 else lerpf(-1.0, 1.5, clampf((t - 0.55) / 0.3, 0.0, 1.0))
			if t > 0.86 or sv < bb:
				if absf(t - 0.27) < 0.035 and sv < bb:
					return "g3"
				return null
			if sv < bb + 1.0:
				return "g2"
			return ap.get(cn(P.img.get_pixel(x, y)), null))
		# laço do cordão nas costas, pontas caídas
		var ex := torso_ext(hip, dn, fr, ln, 0.27)
		var kn := hip + dn * ln * 0.27 + fr * (ex.x - 0.5)
		blob(31, kn, 1.8, 1.4, ["g2", "g3", "cream"])
		wire(31, kn, kn - dn * 6.0 - fr * 2.0, 0.0, "g3")
		wire(31, kn, kn - dn * 5.0 - fr * 4.0, 0.0, "g2")
		# trapézio enorme: a cabeça afunda entre os ombros
		blob(35, top - fr * 1.5 + dn * 0.5, 7.5, 4.2, ["d2", "g0", "g1"], ang)
		# alça do avental do peito até a nuca
		var b0 := hip + dn * ln * 0.86 + fr * 1.8
		wire(35, b0, top - fr * 3.5 + dn * 2.5, 0.0, "g3")
		var hd: Vector2 = ctx.hd
		P.pmap(P.HEAD, head_rows(str(p.get("face", "normal"))), HEAD_K_LEG, hd, K_ANCHOR, float(ctx.hrot))
		_hd = hd
		_hrot = float(ctx.hrot)
	p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		saia(ctx)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		# mãos nuas: o punho da "luva" vira pele
		for gid in [P.NEAR_GLOVE, P.FAR_GLOVE, P.FAR_GLOVE_FRONT]:
			recolor(gid, {"g3": "sk1", "g1": "sk0", "g2": "sk0", "g0": "sk0"})
		galocha(P.NEAR_SHIN, P.NEAR_SHOE, 0.72)
		galocha(P.FAR_SHIN, P.FAR_SHOE, 0.72)
		var apron := func(x: int, y: int) -> bool:
			var id: int = idat(x, y)
			if id == 55:
				return true
			return id == P.TORSO and cn(P.img.get_pixel(x, y)) in ["g2", "g3", "cream", "white"]
		# sangue no avental (B): manchas grandes, mão arrastada na lateral, marca de mão espalmada
		var sb := [[6.0, -11.0, 6.0], [3.0, 6.0, 4.8], [9.0, 16.0, 3.6], [2.0, -22.0, 3.0], [12.0, 0.0, 3.6],
			[4.0, 22.0, 3.0], [11.0, -21.0, 2.6]]
		stains(hip, dn, fr, sb, apron, 2.0)
		for y in P.ch:
			for x in P.cw:
				if apron.call(x, y):
					var q := Vector2(x + 0.5, y + 0.5) - hip
					var a := q.dot(fr)
					var b := -q.dot(dn)
					if b > 1.0 and b < 12.0 and (absf(a - 1.5) < 0.6 or absf(a - 3.5) < 0.6) and hsh(roundf(a), roundf(b), 7.0) > 0.3:
						P.put(x, y, "r1", idat(x, y))
		var pc: Vector2 = hip + fr * 6.0 - dn * 10.0
		for dd in [V(0, 0), V(1, 0), V(-1, 0), V(0, 1), V(1, 1), V(-1, 1), V(0, -1), V(-2, -3), V(-2, -4), V(-1, -3), V(-1, -4), V(-1, -5), V(0, -4), V(0, -5), V(1, -3), V(1, -4), V(2, -2), V(3, -1)]:
			var q2: Vector2 = pc + fr * dd.x - dn * (-dd.y)
			if apron.call(int(q2.x), int(q2.y)):
				P.put(int(q2.x), int(q2.y), "r1", idat(int(q2.x), int(q2.y)))
		bloody_arm(P.NEAR_FORE, P.NEAR_GLOVE, ctx.elf, ctx.hf, ["sk0", "sk1", "sk2"])
		bloody_arm(P.FAR_FORE, P.FAR_GLOVE, ctx.elb, ctx.hb, ["br0", "sk0", "sk1"])
		bloody_arm(P.FAR_FORE, P.FAR_GLOVE_FRONT, ctx.elb, ctx.hb, ["br0", "sk0", "sk1"])
		if cut == "front":
			# cutelo pendurado na mão da frente, fio para a frente
			var hf: Vector2 = ctx.hf
			var u := _udir(float(p.get("cang", 173.0)))
			_drip = cutelo(hf - u * 5.0, u, Vector2(u.y, -u.x), 75, P.NEAR_GLOVE, 9.0, 17.0, 10.0)
	return p

## Saia do avental (cobre a coxa da frente até abaixo do joelho), no referencial do corpo: em pé ela cai, deitado ela
## acompanha o corpo. A borda da frente abre até cobrir a coxa da frente (como a amostra aprovada).
func saia(ctx: Dictionary) -> void:
	var hip: Vector2 = ctx.hip
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln: float = (ctx.top - hip).length()
	var ex := torso_ext(hip, dn, fr, ln, 0.24)
	var W0: Vector2 = hip + dn * ln * 0.24
	var SL := 25.0 * ESCALA / 1.2 + ln * 0.24
	var thf := ex.y + 0.5
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != P.NEAR_THIGH:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - W0
			var d := -q.dot(dn)
			if d >= 0.0 and d <= SL:
				thf = maxf(thf, q.dot(fr) + 1.5)
	var f0 := ex.y - 0.5
	var b0 := -1.0
	var m := int(SL + 30)
	for y in range(int(W0.y) - m, int(W0.y) + m):
		for x in range(int(W0.x) - m, int(W0.x) + m):
			if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - W0
			var d := -q.dot(dn)
			var s := q.dot(fr)
			if d < 0.0 or d > SL:
				continue
			var k := d / SL
			var sf := lerpf(f0, thf, k)
			var sbk := b0 - 1.5 * k
			if s < sbk or s > sf:
				continue
			var u := (s - sbk) / maxf(1.0, sf - sbk)
			var c = "cream"
			if u > 0.8:
				c = "white"
			elif u < 0.2:
				c = "g3"
			if posmod(int(floor(s - b0)), 5) == 2 and d > 4.0 and u > 0.2 and u < 0.9:
				c = "g3"
			if d >= SL - 1.5:
				c = "g2" if d >= SL - 0.5 else "g3"
			P.put(x, y, c, 55)

# ================================================================================================ interface (elenco)
func build_fight(_oid: String) -> Dictionary:
	return build_k()

func prep(_oid: String, p: Dictionary, _action: String, _i: int, fs: Vector2i, gpiv: Vector2) -> void:
	cfg(fs, gpiv)
	P.skip_head = true
	_drip = Vector2(-1, -1)
	hooks(p)

## Depois do quadro (antes do espelho): o bafo frio saindo da viseira (sem contorno) e as gotas do cutelo na mão.
func post(_oid: String, im: Image) -> Image:
	P.skip_head = false
	if _bafo > 0:
		bafo(im, _hd, _hrot, _bafo)
	if _drip.x >= 0:
		for k in [V(0, 2), V(0, 3), V(0, 7)]:
			fx(im, int(_drip.x + k.x), int(_drip.y + k.y), "r2" if k.y < 4 else "r1")
	return im

## Nuvem de respiração fria (câmara fria): 2-3 tufos claros na frente da viseira, subindo.
func bafo(im: Image, hd: Vector2, hrot: float, n: int) -> void:
	var o: Vector2 = hd + P.rotv(V(11, 3), hrot)
	var pts := [[0, 0, "g3"], [1, 0, "g3"], [1, -1, "cream"], [2, -1, "g3"], [3, -2, "g2"], [2, -2, "g3"], [4, -2, "g2"],
		[3, -3, "g2"], [5, -3, "g2"], [5, -4, "g1"], [6, -4, "g1"]]
	var lim := 7 if n <= 1 else (9 if n == 2 else 11)
	for i in mini(lim, pts.size()):
		var q: Array = pts[i]
		var x := int(o.x) + int(q[0])
		var y := int(o.y) + int(q[1])
		if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height() and im.get_pixel(x, y).a < 0.5:
			im.set_pixel(x, y, L.col(q[2]))
