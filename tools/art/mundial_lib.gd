extends RefCounted
## Fase 9b (Artista de Personagens): BIBLIOTECA dos lutadores da LIGA MUNDIAL e do canto do campeão.
##   opp_mun_1     Cássio Trinco, "O Cadeado" (rápido, fecha o Boxe): chaveiro de rua, seco e alto, guarda fechada colada
##                 no rosto; cadeado de latão no peito pendurado numa corrente grossa, chave pequena de brinco, calção cinza
##                 aço com cós de latão e a fechadura estampada na coxa, molho de chaves no cós, bota de boxe alta preta com
##                 cadarço de latão, luvas cinza aço com a listra amarela.
##   opp_mun_2     Bartolomeu Eixo, "O Pião" (resistente, fecha o Jiu-jitsu): baixo e largo como um pião, base baixa;
##                 cabeça raspada com o TUFO em ponta no alto (a ponta do pião), barba preta cheia, orelha de couve-flor;
##                 quimono vermelho de trama grossa com a lapela clara, as FAIXAS DO PIÃO (amarela e verde) na barra das
##                 mangas e da calça, faixa preta com a ponteira vermelha, pés descalços, luva preta de fita.
##   opp_mun_3     Marisol Maré, "A Maré" (forte, fecha o Muay Thai): alta, ombro de remadora, perna comprida; TRANÇA longa
##                 que balança com a búzia na ponta, argola dourada; top azul-marinho, calção de muay thai azul-claro largo
##                 com a ONDA branca na barra e o cós dourado alto, braçadeiras (prajied) de corda de rede, tornozeleira,
##                 pés descalços, luvas azuis de couro.
##   opp_mun_champ Bento Arrimo, "O Poste do Cais" (campeão mundial): o visual v3 APROVADO pelo dono
##                 (make_amostra_fase9b_bento.gd), portado sem mudar o desenho: muro inclinado, pescoço de touro, antebraço
##                 de estivador, calção de saco de café, cinta de carga amarela, meião, botina de cais, fita de lona.
##                 Só os braços ficaram 1 px mais curtos (16,5 + 17) para o soco do rig esticar.
##   Seu Hermes    (o treinador do Bento, figurante de canto): o mesmo da amostra aprovada.
## Mesma interface do acougueiro_lib.gd (build_fight / prep / post / cn), usada por make_sprites_elenco.gd (modo
## "mundial": folhas de luta 112x104, pivô 56,98) e por make_sprites_fase9b.gd (entrada, joelho na corda, Seu Hermes,
## prancha). Padrão: skill padrao-personagem. Paleta de 45 (as cores-chave somem antes do fim do quadro).
##
## Como cada um é acabado (o mesmo processo da amostra do Bento, que o dono aprovou):
##  1. Esqueleto no rig comum (IK, comprimentos fixos, juntas fundidas, contorno só na silhueta). Cada pano sai do rig
##     numa COR-CHAVE e é repintado depois.
##  2. VOLUME por campo de distância até a borda do grupo de partes + luz única (de cima e da frente), rampa de 4-5 tons
##     com pontilhado ordenado só na passagem.
##  3. Anatomia, costuras, estampas e adereços por cima, em COORDENADAS DO CORPO (acompanham a pose, inclusive deitado).
##  4. Cabeças, mãos enfaixadas, botina, pés descalços, cadeado, banquinho e balde desenhados à mão como dados.
##
## Chaves de pose próprias (todas opcionais):
##   Bento: robe (bool, roupão), towel (bool, toalha no ombro), tf/tb/tsw (pontas e balanço da toalha), stool ("" |
##          "back" pendurado nas costas | "hand" na mão da frente | "floor" de pé no chão, sx = x do banquinho a partir
##          do pivô), wff/wfb (orientação forçada da mão enfaixada), robe_sheet ("" | "hand" | "floor": roupão tirado),
##          face (as do rig: normal/pain/tired/ko/joy)
##   Maré:  bsw = balanço da trança (px)

var FW := 112
var FH := 104
var PIV := Vector2(55, 98)
var L
var P
var R := ""
var NAME := {}
var cur := ""
var _knee_n := Vector2.ZERO
var _p := {}

const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)
const OPPS := ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]
## Escala do corpo (a mesma do opp_def do elenco): os comprimentos dos membros saem daqui.
const ESCALA := {"opp_mun_1": 1.08, "opp_mun_2": 1.04, "opp_mun_3": 1.12, "opp_mun_champ": 1.15}

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	if not L.C.has("k_lap"):
		L.add_ramp(["k_lap"], ["ff00aa"])   # chave da lapela do Pião (some antes do fim do quadro)
	for k in L.C:
		NAME[(L.C[k] as Color).to_html(false)] = k

func cfg(size: Vector2i, piv: Vector2) -> void:
	FW = size.x
	FH = size.y
	PIV = piv

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ utilidades (da amostra)
func cn(c: Color) -> String:
	return NAME.get(c.to_html(false), "")

func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

func idat(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
		return 0
	return P.ids[y * P.cw + x]

func cname(x: int, y: int) -> String:
	return cn(P.img.get_pixel(x, y))

## Coordenadas do tronco: t (0 quadril .. 1 pescoço) e s (para a frente).
func tcoord(x: int, y: int, ctx: Dictionary) -> Vector2:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var ln := (top - hip).length()
	var q := Vector2(x + 0.5, y + 0.5) - hip
	return Vector2(q.dot(ctx.dn) / ln, q.dot(ctx.fr))

## Coordenada ao longo de um osso a->b: (u 0..1 ao longo, s lateral com sinal pelo lado da luz).
func bone(x: int, y: int, a: Vector2, b: Vector2) -> Vector2:
	var d := b - a
	var ln := maxf(d.length(), 0.01)
	var dn := d / ln
	var n := Vector2(-dn.y, dn.x)
	if n.dot(LV) < 0.0:
		n = -n
	var q := Vector2(x + 0.5, y + 0.5) - (a + HALF)
	return Vector2(q.dot(dn) / ln, q.dot(n))

func shift(c: String, ramp: Array, n: int) -> String:
	var i := ramp.find(c)
	if i < 0:
		return c
	return ramp[clampi(i + n, 0, ramp.size() - 1)]

func dist_field(mask: PackedByteArray) -> PackedFloat32Array:
	var w: int = P.cw
	var h: int = P.ch
	var d := PackedFloat32Array()
	d.resize(w * h)
	for i in w * h:
		d[i] = 0.0 if mask[i] == 0 else 999.0
	for y in h:
		for x in w:
			var i := y * w + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i - 1] + 1.0) if x > 0 else 1.0
			m = minf(m, d[i - w] + 1.0) if y > 0 else 1.0
			if x > 0 and y > 0:
				m = minf(m, d[i - w - 1] + 1.414)
			if x < w - 1 and y > 0:
				m = minf(m, d[i - w + 1] + 1.414)
			d[i] = m
	for y in range(h - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var i := y * w + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i + 1] + 1.0) if x < w - 1 else 1.0
			m = minf(m, d[i + w] + 1.0) if y < h - 1 else 1.0
			if x < w - 1 and y < h - 1:
				m = minf(m, d[i + w + 1] + 1.414)
			if x > 0 and y < h - 1:
				m = minf(m, d[i + w - 1] + 1.414)
			d[i] = m
	return d

func mask_ids(idl: Array) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(P.cw * P.ch)
	for i in P.cw * P.ch:
		m[i] = 1 if P.ids[i] in idl else 0
	return m

## VOLUME (o mesmo da amostra aprovada): repinta os pixels de `ids_` cuja cor está em `src` com a rampa `tones`.
func volume(ids_: Array, src: Array, tones: Array, R_: float, bias := 0.0, k := 0.45, cond = null) -> void:
	var m := mask_ids(ids_)
	var d := dist_field(m)
	var w: int = P.cw
	var n := tones.size()
	for y in P.ch:
		for x in w:
			var i: int = y * w + x
			if m[i] == 0:
				continue
			var nm := cname(x, y)
			if not nm in src:
				continue
			if cond != null and not (cond as Callable).call(x, y):
				continue
			var dc := func(xx: int, yy: int) -> float:
				if xx < 0 or yy < 0 or xx >= w or yy >= P.ch:
					return 0.0
				return minf(d[yy * w + xx], R_ + 1.0)
			var g := Vector2(dc.call(x + 1, y) - dc.call(x - 1, y), dc.call(x, y + 1) - dc.call(x, y - 1))
			g += 0.5 * Vector2(dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1), dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1))
			g += 0.5 * Vector2(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1), -(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1)))
			var lam := 0.0
			if g.length() > 0.01:
				lam = (-g.normalized()).dot(LV)
			var e := clampf(1.0 - (d[i] - 1.0) / R_, 0.0, 1.0)
			e = e * (0.4 + 0.6 * e)
			var v := 0.53 + k * lam * e + bias + (bayer(x, y) - 0.5) * 0.07
			P.put(x, y, tones[clampi(int(v * n), 0, n - 1)], P.ids[i])

func paint(x: int, y: int, c: String, onl: Array) -> void:
	var id := idat(x, y)
	if id in onl:
		P.put(x, y, c, id)

func darken_at(x: int, y: int, ramp: Array, n: int, onl: Array) -> void:
	var id := idat(x, y)
	if not id in onl:
		return
	var nm := cname(x, y)
	if nm in ramp:
		P.put(x, y, shift(nm, ramp, -n), id)

func to_edge(x: int, y: int, id: int, dir: Vector2, maxd := 8) -> int:
	for k in range(1, maxd + 1):
		var q := Vector2(x + 0.5, y + 0.5) + dir * float(k)
		if idat(int(floor(q.x)), int(floor(q.y))) != id:
			return k
	return maxd + 1

func to_bg(x: int, y: int, dir: Vector2, maxd := 9) -> int:
	for k in range(1, maxd + 1):
		var q := Vector2(x + 0.5, y + 0.5) + dir * float(k)
		var id := idat(int(floor(q.x)), int(floor(q.y)))
		if id == 0 or id == 15:
			return k
	return maxd + 1

## Membros grossos: a junta do rig vira do tamanho do membro (sem sombra de contato no joelho/cotovelo).
func juntas_grossas(r := 7.0) -> void:
	for pr in [[P.NEAR_THIGH, P.NEAR_SHIN], [P.FAR_THIGH, P.FAR_SHIN], [P.NEAR_UP, P.NEAR_FORE], [P.FAR_UP, P.FAR_FORE]]:
		var acc := Vector2.ZERO
		var n := 0
		for y in P.ch:
			for x in P.cw:
				if P.ids[y * P.cw + x] != pr[0]:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if idat(x + d.x, y + d.y) == pr[1]:
						acc += Vector2(x, y)
						n += 1
						break
		if n > 0:
			P.joint(pr[0], pr[1], acc / float(n), r)

## Passa por todos os pixels de um id (fn(x, y) devolve a cor nova ou null).
func each(id_list: Array, fn: Callable) -> void:
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if id in id_list:
				var c = fn.call(x, y, id)
				if c != null:
					P.put(x, y, c, id)

## Faixa ao redor de um membro: pixels do id entre u0 e u1 do osso a->b viram cor(u, s).
func faixa(id: int, a: Vector2, b: Vector2, u0: float, u1: float, fn: Callable) -> void:
	for y in range(int(minf(a.y, b.y)) - 8, int(maxf(a.y, b.y)) + 9):
		for x in range(int(minf(a.x, b.x)) - 8, int(maxf(a.x, b.x)) + 9):
			if idat(x, y) != id:
				continue
			var bs := bone(x, y, a, b)
			if bs.x < u0 or bs.x > u1:
				continue
			var c = fn.call((bs.x - u0) / maxf(u1 - u0, 0.001), bs.y, x, y)
			if c != null:
				P.put(x, y, c, id)

## Barra de pano: quantos px descendo (na mesma coluna) até a primeira cor de `skin` do MESMO id; -1 se a coluna sai
## do id antes (borda da silhueta: assim a barra nunca escorre pela borda inclinada da perna).
func ate_pele(x: int, y: int, id: int, skin: Array, maxd := 8) -> int:
	for k in range(1, maxd + 1):
		if idat(x, y + k) != id:
			return -1
		if cname(x, y + k) in skin:
			return k
	return -1

## Pixel do id que tem o pé (id + 1) a até d px (tornozeleira, cano da bota).
func perto_do_pe(x: int, y: int, id: int, d: int) -> bool:
	for yy in range(y - d, y + d + 1):
		for xx in range(x - d, x + d + 1):
			if idat(xx, yy) == id + 1:
				return true
	return false

## Expressões a partir do mapa da cabeça: olho em `eye` (col, linha), boca em `mouth`. Pele de sombra = "S".
func faces_of(rows: Array, eye: Vector2i, mouth: Vector2i) -> Dictionary:
	var set_ := func(rr: Dictionary, c: int, r: int, ch: String) -> void:
		var row: String = rr.get(r, rows[r])
		if c < 0 or c >= row.length() or row[c] == ".":
			return
		rr[r] = row.substr(0, c) + ch + row.substr(c + 1)
	var pain := {}
	set_.call(pain, eye.x, eye.y, "x")
	set_.call(pain, eye.x - 1, eye.y - 1, "b")
	set_.call(pain, mouth.x, mouth.y, "x")
	set_.call(pain, mouth.x - 1, mouth.y, "x")
	set_.call(pain, mouth.x, mouth.y + 1, "x")
	var tired := {}
	set_.call(tired, eye.x, eye.y - 1, "S")
	set_.call(tired, mouth.x, mouth.y + 1, "x")
	var ko := {}
	set_.call(ko, eye.x, eye.y, "S")
	set_.call(ko, eye.x - 1, eye.y, "S")
	set_.call(ko, mouth.x, mouth.y + 1, "x")
	var joy := {}
	set_.call(joy, mouth.x + 1, mouth.y, "x")
	set_.call(joy, mouth.x - 1, mouth.y, "x")
	set_.call(joy, mouth.x, mouth.y + 1, "x")
	return {"normal": {}, "pain": pain, "tired": tired, "ko": ko, "joy": joy}

# ================================================================================================ cores-chave
## (as mesmas da amostra; nada do personagem usa essas cores no fim)
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_SOCK := ["f0", "f1", "f2"]
const K_TOP := ["p0", "p1", "p2"]
const K_BAND := "b3"

# ================================================================================================ BENTO (portado da amostra v3)
const SKIN := ["br0", "br1", "sk0", "sk1", "sk2"]
const SACO := ["g1", "g2", "g3", "cream", "white"]
const MEIAO := ["g1", "g2", "g3", "cream", "white"]
const FITA := ["g1", "g2", "g3", "cream"]
const ROUP := ["br0", "br1", "br2", "br3", "cream"]
const TOALHA := ["g2", "g3", "cream", "white"]
const H_SKIN := ["br0", "br1", "sk0", "sk1", "sk2"]
const CAMISA := ["g1", "g2", "g3", "cream", "white"]
const CALCA := ["d1", "br0", "br1", "br2", "br3"]

const BOTINA_FLAT := [
	"..DMwM......",
	".DMwMML.....",
	".DMMwMML....",
	"DMMMMwMML...",
	"DMMMMMMMMLL.",
	"DMMMMMMMMMwL",
	"DDDDDDDDDDDD",
	"cccccccccccc",
]
const BOTINA_BALL := [
	".DMw........",
	".DMMw.......",
	"..DMwML.....",
	"..DMMwMLL...",
	"...DMMMMMLL.",
	"....DMMMMMwL",
	".....DDDDDDD",
	"......cccccc",
]

func botina() -> Dictionary:
	return {"flat": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": 0.0},
		"ball": {"rows": BOTINA_BALL, "toe": Vector2i(11, 7), "ankle": Vector2i(2, 1), "ang": 0.0},
		"up": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": -90.0},
		"kneel": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": 180.0}}

const SAPATO := ["..DMM.....", ".DMMMLL...", "DMMMMMMMD.", "DMMMMMMMLD", "cccccccccc"]

## BENTO v3 de perfil (para a direita), 16x18, âncora (8,9) = olho. (Aprovado pelo dono em 2026-12-07.)
const HEAD_BENTO := [
	"......hhhh......",
	"....hhhWWhhh....",
	"..HhhhhhhhhWh...",
	".HHhhhhhshsssl..",
	".HHHhhssssDDll..",
	"HHHHhsssllllll..",
	"HHHHssssDDDDll..",
	"HHHSssbbbbkbbll.",
	"HHESsssSdddSll..",
	"HEcESsssSDesll..",
	"HEccEssssssnll..",
	".EcEEsssssslllL.",
	".HEESssssDsllll.",
	".HSSssssssDsSs..",
	".HSSsussssDxxs..",
	"..SSuusuusssuU..",
	"..SSSUuuuuuuuU..",
	"....SSSSSSSSS...",
]
const BENTO_LEG := {"H": "g1", "h": "g3", "W": "white", "S": "br1", "s": "sk0", "l": "sk1", "L": "sk2",
	"D": "br0", "E": "br1", "c": "sk0", "b": "g2", "k": "sk2", "e": "ink", "d": "br0", "n": "sk1",
	"u": "g2", "U": "g1", "x": "br0"}
const BENTO_ANCHOR := Vector2i(8, 9)

const HEAD_HERMES := [
	".....CCcccc......",
	"...CCcccckkkc....",
	"..CCcccYYckkkc...",
	"..CCccccYcccckc..",
	".hCCCCCCCCCCCCCCk",
	".hhsDsbbbbbbs....",
	".hEEsssDDDess....",
	".EcEEsDsssssll...",
	".EEcEssssssllLl..",
	".hEEEsDssssllllS.",
	"..hEssDssssSSs...",
	"..sssDsOoooo.....",
	"..SsssDOooooott..",
	"...SsssSxss......",
	"...SSssssS.......",
	".....SSSS........",
]
const HERMES_LEG := {"C": "b0", "c": "b1", "k": "b2", "Y": "y1", "h": "white", "S": "br1", "s": "sk1", "l": "sk2",
	"L": "y2", "D": "sk0", "E": "sk0", "e": "ink", "b": "white", "o": "white", "O": "g3", "x": "br0", "t": "br3"}
const HERMES_ANCHOR := Vector2i(8, 8)

const WRAP := {
	"up": {"rows": ["..MMMM..", ".MMMMMM.", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", ".MMMMMM.", "..MMMM.."], "anchor": Vector2i(4, 4)},
	"side": {"rows": ["..MMMMM.", ".MMMMMMM", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", ".MMMMMM."], "anchor": Vector2i(3, 3)},
	"down": {"rows": [".MMMMM.", "MMMMMMM", "MMMMMMM", "MMMMMMM", "MMMMMMM", ".MMMMM.", "..MMM.."], "anchor": Vector2i(3, 3)},
}

const BANCO_INV := [
	"DM............DM",
	"DML..........DML",
	".DM..........DM.",
	".DML........DML.",
	".DMLHHHHHHHHHDM.",
	".DMDMMMMMMMMMDM.",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"HHHHHHHHHHHHHHHH",
	"LLnLLPPPPPLLLnLm",
	"MMMMMPPHPPMMMMMm",
	"MMrMMPPPPPMMMMMm",
	"DDDDDDDDDDDDDDDD",
]
const BANCO := [
	"HHHHHHHHHHHHHHHH",
	"LLnLLPPPPPLLLnLm",
	"MMMMMPPHPPMMMMMm",
	"MMrMMPPPPPMMMMMm",
	"DDDDDDDDDDDDDDDD",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	".DMLHHHHHHHHHDM.",
	".DMDMMMMMMMMMDM.",
	".DML........DML.",
	".DM..........DM.",
	"DML..........DML",
	"DM............DM",
]
const BANCO_LEG := {"D": "br0", "M": "br1", "L": "br2", "H": "br3", "P": "y0", "n": "g3", "r": "d1", "m": "st2"}

const BALDE := [
	"rrrrrrrrrrrr",
	"SbbbBbbbbbbS",
	"Sssssssllwss",
	"SsasssslwlsS",
	"SaassssllwsS",
	".Sssssfslls.",
	".SSsssssslS.",
	".SSsfsssslS.",
	"..SSSSSSSS..",
]
const BALDE_LEG := {"S": "st0", "s": "st1", "l": "st2", "w": "st3", "b": "b1", "B": "b3", "r": "st2", "a": "d2", "f": "br1"}
const ESPONJA := [".yYYYy", "yYyYYY", "YYYYyY", "yYyYYy", ".yyyy."]
const ESPONJA_LEG := {"Y": "y1", "y": "y0"}

const TATTOO := [
	"...a...",
	"..aaa..",
	"...a...",
	"...a...",
	"a..a..a",
	"aa.a.aa",
	".aaaaa.",
	"fffffff",
]

const BENTO_SL := [[-0.2, -5.6, 4.4], [-0.1, -6.4, 5.4], [0.08, -6.4, 6.2], [0.3, -6.0, 6.8], [0.48, -6.6, 6.6],
	[0.66, -8.0, 7.2], [0.8, -8.8, 7.0], [0.92, -8.4, 5.8], [1.0, -6.8, 4.2], [1.06, -4.8, 3.0], [1.12, -2.6, 2.0]]

func build_bento(roupao: bool) -> Dictionary:
	var o := {"lu": 16.5, "lf": 17.0, "lt": 19.5, "ls": 18.5,
		"skin": ["br1", "sk0", "sk1"], "hair": ["g1", "g3"], "brow": "g2",
		"head_side": HEAD_BENTO, "head_anchor_side": BENTO_ANCHOR, "faces_side": faces_of(HEAD_BENTO, Vector2i(10, 9), Vector2i(11, 14)),
		"head_legend_extra": BENTO_LEG,
		"top": "none", "shirt": K_TOP,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.55,
		"shoes": ["br0", "br1", "br2", "g3", "ink"], "socks": "", "shoe_maps": botina(),
		"sock_on": true, "sock_ramp": K_SOCK,
		"glove": "none", "glove_ramp": ["g2", "g3", "cream"],
		"sl_side": BENTO_SL, "shoulder": 1.55, "hip_w": 1.2, "belly": 1.6,
		"arm_r": [5.4, 4.0, 5.2, 3.7], "leg_r": [6.2, 4.8, 4.4, 2.8]}
	if roupao:
		o["top"] = "tshirt"
		o["sleeve_t"] = 0.95
		o["sleeve_add"] = 1.6
		o["trim"] = "p0"
	return P.build(o)

func pescoco(ctx: Dictionary) -> void:
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var hd: Vector2 = ctx.hd
	var a := top - dn * 2.0 - fr * 1.0
	var b: Vector2 = hd + P.rotv(V(-3.0, 5.0), float(ctx.hrot))
	P.limb(P.TORSO, a, b, 5.2, 4.4, ["br1", "sk0", "sk1"])

func wrap_hand(id: int, el: Vector2, hand: Vector2, far: bool, force := "") -> void:
	var kf: Array = P.glove_kind(el, hand)
	var k: String = kf[0]
	var flip: bool = kf[1]
	if force != "":
		k = force
	var kk := "up" if k in ["up", "diag"] else ("down" if k == "down" else "side")
	var m: Dictionary = WRAP[kk]
	var d := (hand - el).normalized()
	P.pmap(id, m.rows, {"M": "g2"}, hand + d * 0.5, m.anchor, 0.0, flip)
	var fore: int = P.NEAR_FORE if not far else P.FAR_FORE
	var wr := hand - d * 3.0
	for y in range(int(wr.y) - 7, int(wr.y) + 8):
		for x in range(int(wr.x) - 7, int(wr.x) + 8):
			if idat(x, y) != fore:
				continue
			var q: Vector2 = Vector2(x + 0.5, y + 0.5) - (hand + HALF)
			if -q.dot(d) < 7.5:
				P.put(x, y, "g2", id)
	volume([id], ["g2"], FITA, 3.0, -0.12 if far else 0.0, 0.5)
	var c0 := hand + HALF
	for y in range(int(c0.y) - 12, int(c0.y) + 12):
		for x in range(int(c0.x) - 12, int(c0.x) + 12):
			if idat(x, y) != id:
				continue
			var q2 := Vector2(x + 0.5, y + 0.5) - c0
			var along := q2.dot(d)
			var side := q2.dot(Vector2(-d.y, d.x))
			if fposmod(along * 1.0 + side * 0.6, 3.0) < 0.8:
				darken_at(x, y, FITA, 1, [id])
			if hashf(x, y, 31) < 0.04:
				P.put(x, y, "br3" if not far else "br2", id)
			if along > 2.2 and absf(side) < 3.0 and int(side + 10.0) % 2 == 0:
				darken_at(x, y, FITA, 1, [id])
	P.joint(fore, id, wr, 5.0)

func tatuagem(ctx: Dictionary) -> void:
	var sf: Vector2 = ctx.sf
	var el: Vector2 = ctx.elf
	var c := sf.lerp(el, 0.5)
	for j in TATTOO.size():
		var r: String = TATTOO[j]
		for i in r.length():
			var ch := r[i]
			if ch == ".":
				continue
			var x := int(c.x) - 3 + i
			var y := int(c.y) - 4 + j
			if idat(x, y) != P.NEAR_UP:
				continue
			var nm := cname(x, y)
			if not nm in SKIN:
				continue
			var col := "b1" if nm in ["sk1", "sk2"] else ("b0" if nm in ["sk0"] else "d2")
			if ch == "f":
				col = "st1" if nm in ["sk1", "sk2"] else "st0"
				if (i + j) % 2 == 0:
					col = "b1" if nm in ["sk1", "sk2"] else "b0"
			if hashf(x, y, 5) < 0.08:
				continue
			P.put(x, y, col, P.NEAR_UP)

func antebraco(el: Vector2, hand: Vector2, id: int, far: bool, ramp: Array = SKIN, scar := true) -> void:
	var a := el
	var b := hand
	for y in range(int(minf(a.y, b.y)) - 7, int(maxf(a.y, b.y)) + 8):
		for x in range(int(minf(a.x, b.x)) - 7, int(maxf(a.x, b.x)) + 8):
			if idat(x, y) != id:
				continue
			var nm := cname(x, y)
			if not nm in ramp:
				continue
			var bs := bone(x, y, a, b)
			var u := bs.x
			var s := bs.y
			var vs := 1.2 + 0.9 * sin(u * 14.0)
			if u > 0.25 and u < 0.85 and absf(s - vs) < 0.5:
				P.put(x, y, shift(nm, ramp, -1), id)
			var vs2 := -1.0 + 0.7 * sin(u * 11.0 + 1.3)
			if not far and u > 0.4 and u < 0.8 and absf(s - vs2) < 0.45:
				P.put(x, y, shift(nm, ramp, -1), id)
			if scar and not far:
				var band := u * 9.0 + s * 0.45
				if band > 5.6 and band < 6.4:
					P.put(x, y, "sk2" if nm in ["sk1", "sk2", "sk0"] else "sk1", id)
				elif band >= 6.4 and band < 6.9:
					P.put(x, y, shift(nm, ramp, -1), id)
			if scar and s < -1.0 and hashf(x, y, 17) < 0.03:
				P.put(x, y, "g2", id)

func tronco_bento(ctx: Dictionary) -> void:
	var onl := [P.TORSO]
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var nm := cname(x, y)
			if not nm in SKIN:
				continue
			var ts := tcoord(x, y, ctx)
			var t := ts.x
			var ef := to_bg(x, y, ctx.fr, 8)
			var eb := to_bg(x, y, -(ctx.fr as Vector2), 9)
			if t > 0.58 and t < 0.66 and ef <= 6 and ef >= 1:
				var cur_ := 0.62 - (6.0 - ef) * 0.006
				if absf(t - cur_) < 0.022:
					P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
			if t > 0.42 and t < 0.58 and ef >= 6 and ef <= 8 and fposmod(t * 60.0, 4.0) < 1.0:
				P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
			if t > 0.3 and t < 0.48 and ef <= 2 and nm == "sk0":
				P.put(x, y, "sk1", P.TORSO)
			if absf(t - 0.33) < 0.014 and ef == 2:
				P.put(x, y, "br1", P.TORSO)
			if t > 0.62 and t < 0.9 and ef <= 3:
				var hh := hashf(x, y, 7)
				if hh < 0.2:
					P.put(x, y, "g3" if hh < 0.07 else "g2", P.TORSO)
			elif t > 0.32 and t < 0.56 and ef == 1 and hashf(x, y, 9) < 0.25:
				P.put(x, y, "g2", P.TORSO)
			if t > 0.7 and eb <= 6 and nm in ["sk1", "sk2"] and hashf(x, y, 11) < 0.05:
				P.put(x, y, "sk0", P.TORSO)
			if t > 0.45 and t < 0.86 and eb == 4:
				P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (((ctx.top as Vector2) + HALF) - hip).length()
	var c0 := hip + dn * ln * 0.78 - fr * 6.0
	for i in 8:
		var ang := -0.6 + float(i) * 0.22
		var p := c0 + (dn * cos(ang) + fr * sin(ang)) * 3.2
		paint(int(p.x), int(p.y), "sk2", onl)
		if i % 2 == 0:
			var p2 := c0 + (dn * cos(ang) + fr * sin(ang)) * 4.2
			paint(int(p2.x), int(p2.y), "br1", onl)

## Corrente com a plaqueta (Bento) ou com o CADEADO (Cássio): sai da nuca, desce pelo peito e pendura com o peso.
func corrente(ctx: Dictionary, cadeado := false) -> void:
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var a := top + dn * 0.5 + fr * 3.0
	var b := top - dn * (3.0 if not cadeado else 6.0) + fr * (10.0 if not cadeado else 6.5)
	var drop := b + V(0, 7 if not cadeado else 3)
	var pts := []
	for i in 9:
		pts.append(a.lerp(b, float(i) / 8.0) + V(0, sin(float(i) / 8.0 * PI) * 1.0))
	for i in 7:
		pts.append(b.lerp(drop, float(i + 1) / 7.0))
	var k := 0
	for p in pts:
		var x := int(round(p.x))
		var y := int(round(p.y))
		if idat(x, y) >= P.NEAR_UP and idat(x, y) < 80:
			k += 1
			continue
		if cadeado:
			P.put(x, y, "st3" if k % 2 == 0 else "st0", 79)
			if k % 2 == 0:
				var q: Vector2 = (p as Vector2) + fr * 1.0
				if not (idat(int(q.x), int(q.y)) >= P.NEAR_UP and idat(int(q.x), int(q.y)) < 80):
					P.put(int(q.x), int(q.y), "st1", 79)
		else:
			P.put(x, y, "st3" if k % 2 == 0 else "st1", 79)
		k += 1
	if cadeado:
		# o cadeado de latão (5x7): alça de aço, corpo de latão com luz em cima e a fechadura preta
		var m := [".sss.", "s...s", "s...s", "LLLLL", "LYYYM", "MYkYM", "MYkMD", "MMMMD", "DDDDD"]
		var lg := {"s": "st3", "L": "y2", "Y": "y1", "M": "y0", "D": "br2", "k": "ink"}
		var pl := drop + V(-2, -1)
		for yy in m.size():
			for xx in 5:
				var ch: String = m[yy][xx]
				if ch == ".":
					continue
				var px := int(pl.x) + xx
				var py := int(pl.y) + yy
				if idat(px, py) >= P.NEAR_UP and idat(px, py) < 80:
					continue
				P.put(px, py, lg[ch], 79)
		return
	var pl2 := drop + V(-1, 1)
	for yy in 4:
		for xx in 3:
			var c := "st2"
			if xx == 0:
				c = "st3"
			if yy == 3 or xx == 2:
				c = "st1"
			if xx == 1 and yy in [1, 2]:
				c = "st0"
			var px := int(pl2.x) + xx
			var py := int(pl2.y) + yy
			if idat(px, py) >= P.NEAR_UP and idat(px, py) < 80:
				continue
			P.put(px, py, c, 79)

func cinta(ctx: Dictionary) -> void:
	var catraca := Vector2(-999, -999)
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var t := tcoord(x, y, ctx).x
			if t < 0.18 or t > 0.31:
				continue
			var ef := to_edge(x, y, P.TORSO, ctx.fr, 8)
			var eb := to_edge(x, y, P.TORSO, -(ctx.fr as Vector2), 12)
			var c := "y1"
			var u := (t - 0.18) / 0.13
			if u < 0.16 or u > 0.84:
				c = "y0"
			elif u > 0.6 and ef > 1:
				c = "y2" if ef <= 4 else "y1"
			if eb <= 3:
				c = "y0" if c != "y0" else "br3"
			if fposmod(float(x) * 0.5 + float(y), 6.0) < 0.6 and u > 0.2 and u < 0.8:
				c = "y0"
			if ef <= 4 and u > 0.1 and u < 0.95:
				c = "st3" if ef <= 1 else ("st2" if u < 0.5 else "st1")
				if ef == 3:
					c = "st0"
				catraca = Vector2(x, y)
			P.put(x, y, c, P.TORSO)
	if catraca.x > -900:
		var down := -(ctx.dn as Vector2) * 0.85 + V(0, 1) * 0.15
		for i in range(1, 9):
			var p := catraca + down.normalized() * float(i) - (ctx.fr as Vector2) * (1.0 + float(i) * 0.25)
			for dx in [0, -1]:
				var x: int = int(p.x) + dx
				var y := int(p.y)
				if idat(x, y) in [0, P.NEAR_THIGH, P.TORSO, P.FAR_THIGH]:
					P.put(x, y, ("y1" if dx == 0 else "y0") if i < 8 else "y0", 56)

func calcao_bento(ctx: Dictionary) -> void:
	var ids_ := [P.TORSO, P.NEAR_THIGH, P.FAR_THIGH]
	volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, SACO, 5.0, -0.04, 0.5)
	volume([P.FAR_THIGH], K_SHORTS + ["ink"], SACO, 4.0, -0.2, 0.45, func(x: int, y: int) -> bool: return true)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in ids_:
				continue
			var nm := cname(x, y)
			if not nm in SACO:
				continue
			if id == P.TORSO and tcoord(x, y, ctx).x > 0.2:
				continue
			if (x + (y / 2) * 2) % 4 == 0 and y % 2 == 0:
				P.put(x, y, shift(nm, SACO, -1), id)
	var c := ((ctx.nh as Vector2) + HALF).lerp(_knee_n + HALF, 0.35) + (ctx.fr as Vector2) * 0.5
	var oval := ["..rrrr..", ".r....r.", "r..y...r", "r.yyy..r", "r..y.l.r", ".r....r.", "..rrrr.."]
	for j in oval.size():
		var r: String = oval[j]
		for i in r.length():
			var ch := r[i]
			if ch == ".":
				continue
			var x := int(c.x) - 4 + i
			var y := int(c.y) - 3 + j
			if idat(x, y) != P.NEAR_THIGH or not cname(x, y) in SACO:
				continue
			if hashf(x, y, 21) < 0.15:
				continue
			P.put(x, y, "r1" if ch == "r" else ("r1" if ch == "y" else "r0"), P.NEAR_THIGH)
	for i in 7:
		var x := int(c.x) - 3 + i
		var y := int(c.y) + 5
		if i != 3 and idat(x, y) == P.NEAR_THIGH and cname(x, y) in SACO:
			P.put(x, y, "d2", P.NEAR_THIGH)

func meiao() -> void:
	volume([P.NEAR_SHIN], K_SOCK, MEIAO, 3.0, 0.02, 0.5)
	volume([P.FAR_SHIN], K_SOCK, MEIAO, 3.0, -0.18, 0.45)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in [P.NEAR_SHIN, P.FAR_SHIN]:
				continue
			var nm := cname(x, y)
			if nm in ["g3", "cream"] and y % 2 == 0:
				P.put(x, y, shift(nm, MEIAO, -1), id)

func pele_bento(roupao: bool) -> void:
	volume([P.NEAR_UP, P.NEAR_FORE], SKIN, SKIN, 3.6, -0.06, 0.58)
	volume([P.FAR_UP, P.FAR_FORE], SKIN, SKIN, 3.6, -0.22, 0.5)
	volume([P.NEAR_THIGH, P.NEAR_SHIN], SKIN, SKIN, 3.6, -0.06, 0.55)
	volume([P.FAR_THIGH, P.FAR_SHIN], SKIN, SKIN, 3.6, -0.22, 0.5)
	if not roupao:
		volume([P.TORSO], SKIN, SKIN, 6.0, -0.05, 0.58)

## Toalha de rosto encardida no ombro da frente (ids 75-77, por cima de tudo).
func toalha(ctx: Dictionary, front_len := 10.0, back_len := 12.0, sw := 0.0) -> void:
	var sf: Vector2 = ctx.sf
	var fr: Vector2 = ctx.fr
	var dn: Vector2 = ctx.dn
	var a: Vector2 = sf + fr * 3.0 + dn * 2.5
	var b: Vector2 = sf - fr * 2.5 + dn * 3.2
	var down := ((-dn) * 0.45 + V(0, 1) * 0.55).normalized()
	var af: Vector2 = a + down * front_len + V(sw, 0)
	var bf: Vector2 = b + down * back_len + V(-1.0 + sw, 0)
	P.limb(75, b, bf, 2.0, 2.4, ["g2", "g3", "cream"])
	P.limb(76, a, b, 2.1, 2.1, ["g3", "cream", "white"])
	P.limb(77, a, af, 2.0, 2.4, ["g3", "cream", "white"])
	P.joint(75, 76, b, 3.5)
	P.joint(76, 77, a, 3.5)
	volume([75, 76, 77], ["g2", "g3", "cream", "white"], TOALHA, 2.4, 0.0, 0.55)
	for pr in [[a, af, 77], [b, bf, 75]]:
		var s: Vector2 = pr[0]
		var e: Vector2 = pr[1]
		var dd := (e - s).normalized()
		var ln := (e - s).length()
		for y in range(int(minf(s.y, e.y)) - 4, int(maxf(s.y, e.y)) + 5):
			for x in range(int(minf(s.x, e.x)) - 4, int(maxf(s.x, e.x)) + 5):
				if idat(x, y) != pr[2]:
					continue
				var q: Vector2 = Vector2(x + 0.5, y + 0.5) - (s + HALF)
				var along: float = q.dot(dd)
				if absf(along - (ln - 3.0)) < 0.6 or absf(along - (ln - 5.0)) < 0.5:
					P.put(x, y, "b1" if along > ln - 4.0 else "b0", pr[2])
				elif along > ln + 1.2 and (x + y) % 2 == 0:
					P.put(x, y, "g2", pr[2])
				elif hashf(x, y, 41) < 0.12:
					P.put(x, y, "g3", pr[2])

func roupao_saia(ctx: Dictionary, O: Vector2, hem_y: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var ln := (top - hip).length()
	var waist := hip + dn * ln * 0.26
	var y0 := int(waist.y) - 1
	var y1 := int(O.y + hem_y)
	var bx := 999
	var fx_ := -999
	for x in P.cw:
		if idat(x, y0) == P.TORSO:
			bx = mini(bx, x)
			fx_ = maxi(fx_, x)
	if bx == 999:
		return
	for y in range(y0, y1 + 1):
		var k := float(y - y0) / maxf(float(y1 - y0), 1.0)
		var xa := float(bx) - 0.5 - k * 5.0
		var xb := float(fx_) + 2.0 + k * 7.0
		var hem_wave := 0
		for x in range(int(floor(xa)), int(ceil(xb)) + 1):
			hem_wave = 1 if (x / 4) % 2 == 0 else 0
			if y > y1 - hem_wave:
				continue
			P.put(x, y, "p1", 55)
	volume([55], K_TOP, ROUP, 6.0, -0.04, 0.36)
	for y in range(y0 + 2, y1 + 1):
		var k := float(y - y0) / maxf(float(y1 - y0), 1.0)
		for f in [0.22, 0.48, 0.7]:
			var xa := float(bx) - 0.5 - k * 5.0
			var xb := float(fx_) + 2.0 + k * 7.0
			var xf := lerpf(xa, xb, f + (f - 0.5) * k * 0.3)
			var x := int(xf)
			if idat(x, y) == 55:
				var nm := cname(x, y)
				P.put(x, y, shift(nm, ROUP, -1), 55)
				if idat(x + 1, y) == 55 and k > 0.2:
					P.put(x + 1, y, shift(cname(x + 1, y), ROUP, 1), 55)
	for x in range(0, P.cw):
		for y in range(y1 - 2, y1 + 1):
			if idat(x, y) == 55 and idat(x, y + 1) != 55:
				P.put(x, y, "br1", 55)
	var taca := ["ttttt", "t...t", ".t.t.", "..t..", "..t..", ".ttt."]
	var cx := bx + 2
	var cy := y0 + 8
	for j in taca.size():
		for i in 5:
			if taca[j][i] == "t" and idat(cx + i, cy + j) == 55 and hashf(cx + i, cy + j, 51) > 0.12:
				P.put(cx + i, cy + j, "d1", 55)
	var kn := Vector2(float(fx_) - 1.0, float(y0) + 1.0)
	for d in [V(0, 0), V(1, 0), V(0, 1), V(1, 1)]:
		P.put(int(kn.x + d.x), int(kn.y + d.y), "br2" if d.y == 0 else "br1", 56)
	for i in range(2, 9):
		P.put(int(kn.x) + (1 if i % 3 != 0 else 0), int(kn.y) + i, "br2" if i % 2 == 0 else "br1", 56)
		P.put(int(kn.x) - 1, int(kn.y) + i + 1, "br1", 56)

func roupao_tronco(ctx: Dictionary) -> void:
	volume([P.TORSO, P.NEAR_UP, P.FAR_UP], K_TOP + ["ink"], ROUP, 5.0, -0.02, 0.42)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in [P.TORSO, P.NEAR_UP, P.FAR_UP]:
				continue
			var nm := cname(x, y)
			if not nm in ROUP:
				continue
			if id == P.TORSO:
				var ts := tcoord(x, y, ctx)
				if fposmod(ts.x * 34.0 + ts.y * 0.9, 11.0) < 0.8 and ts.x > 0.35 and ts.x < 0.85 and ts.y < -2.0:
					P.put(x, y, shift(nm, ROUP, -1), id)
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (((ctx.top as Vector2) + HALF) - hip).length()
	var base := hip + dn * ln * 0.5 - fr * 7.0
	var sym := [".s...s.", "sss.sss", ".s...s.", ".s...s.", ".s...s.", "sssssss"]
	for j in sym.size():
		for i in 7:
			if sym[j][i] != "s":
				continue
			var p := base + dn * float(5 - j) * 1.0 + fr * float(i - 3) * 0.8
			var x := int(floor(p.x))
			var y := int(floor(p.y))
			if idat(x, y) == P.TORSO and hashf(x, y, 61) > 0.1:
				P.put(x, y, "d1", P.TORSO)
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var ts := tcoord(x, y, ctx)
			if ts.x > 0.86 and ts.x < 1.0:
				var ef := to_edge(x, y, P.TORSO, fr, 5)
				if ef <= 3:
					P.put(x, y, "br3" if ef == 1 else "br2", P.TORSO)

## Roupão TIRADO (pano solto): "hand" = pendurado da mão de trás até o chão; "floor" = largado amontoado atrás dele.
func roupao_solto(ctx: Dictionary, O: Vector2, modo: String) -> void:
	var pts: Array = []
	if modo == "hand":
		var hb: Vector2 = ctx.hb
		pts = [hb + V(-3, -1), hb + V(4, 0), hb + V(6, 18), O + V(-6, -3), O + V(-26, -2), hb + V(-12, 14)]
	else:
		pts = [O + V(-40, -9), O + V(-27, -11), O + V(-16, -6), O + V(-13, -1), O + V(-44, -1)]
	var poly := PackedVector2Array(pts)
	var bb := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		bb = bb.expand(q)
	for y in range(int(bb.position.y) - 1, int(bb.end.y) + 2):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), poly) and idat(x, y) == 0:
				P.put(x, y, "p1", 14)
	volume([14], K_TOP, ROUP, 4.0, -0.08, 0.45)
	# dobras compridas e a barra
	for y in range(int(bb.position.y), int(bb.end.y) + 1):
		for x in range(int(bb.position.x), int(bb.end.x) + 1):
			if idat(x, y) != 14:
				continue
			var nm := cname(x, y)
			if fposmod(float(x) * (0.9 if modo == "hand" else 0.35) + float(y) * (0.25 if modo == "hand" else 1.0), 6.0) < 0.9:
				P.put(x, y, shift(nm, ROUP, -1), 14)
			if idat(x, y + 1) != 14:
				P.put(x, y, "br1", 14)
	# o estêncil (pedaço do FRÁGIL) aparecendo
	var c0: Vector2 = (pts[0] as Vector2).lerp(pts[2], 0.5)
	for i in 6:
		var x := int(c0.x) - 2 + i
		var y := int(c0.y) + 3 + (i % 2)
		if idat(x, y) == 14 and i != 3:
			P.put(x, y, "d1", 14)

## Banquinho: "back" (de cabeça para baixo pendurado pela perna, mão de trás por cima do ombro), "hand" (seguro pela
## travessa na mão da frente, de pé), "floor" (de pé no chão, em x = O.x + sx).
func banquinho(modo: String, ctx: Dictionary, O: Vector2, sx: float) -> void:
	if modo == "back":
		P.pmap(15, BANCO_INV, BANCO_LEG, ctx.hb, Vector2i(14, 2))
	elif modo == "hand":
		P.pmap(78, BANCO, BANCO_LEG, ctx.hf, Vector2i(8, 1))
	elif modo == "floor":
		P.pmap(78, BANCO, BANCO_LEG, O + V(sx, -1), Vector2i(8, 15))

func bento_hooks(p: Dictionary) -> Dictionary:
	var roup: bool = p.get("robe", false)
	var has_towel: bool = p.get("towel", false)
	var stool: String = str(p.get("stool", ""))
	var sheet: String = str(p.get("robe_sheet", ""))
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if stool == "back":
			banquinho("back", ctx, O, 0.0)
		pescoco(ctx)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_knee_n = P.ik(ctx.nh, O + (p.toef as Vector2) + V(-8, -6), 19.5, 18.5, p.get("kf", Vector2(1, 0)))
		pele_bento(roup)
		meiao()
		calcao_bento(ctx)
		cinta(ctx)
		if roup:
			roupao_tronco(ctx)
			roupao_saia(ctx, O, -18.0)
		else:
			tronco_bento(ctx)
			tatuagem(ctx)
		antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false)
		antebraco(ctx.elb, ctx.hb, P.FAR_FORE, true)
		wrap_hand(P.FAR_GLOVE_FRONT if p.get("far_glove_front", false) else P.FAR_GLOVE, ctx.elb, ctx.hb, true, str(p.get("wfb", "")))
		wrap_hand(P.NEAR_GLOVE, ctx.elf, ctx.hf, false, str(p.get("wff", "")))
		if not roup:
			corrente(ctx)
		juntas_grossas()
		if has_towel:
			toalha(ctx, float(p.get("tf", 10.0)), float(p.get("tb", 12.0)), float(p.get("tsw", 0.0)))
		if stool in ["hand", "floor"]:
			banquinho(stool, ctx, O, float(p.get("sx", 0.0)))
		if sheet != "":
			roupao_solto(ctx, O, sheet)
	return p

# ================================================================================================ HERMES
const K_SHIRT := ["gr0", "gr1", "gr2"]
const K_PANTS := ["f0", "f1", "f2"]

func build_hermes() -> Dictionary:
	var o := {"lu": 10.5, "lf": 10.5, "lt": 13.5, "ls": 13.0,
		"skin": ["br1", "sk0", "sk1"], "hair": ["white", "white"], "brow": "white",
		"head_side": HEAD_HERMES, "head_anchor_side": HERMES_ANCHOR, "faces_side": {}, "head_legend_extra": HERMES_LEG,
		"top": "tshirt", "sleeve_t": 0.55, "sleeve_add": 1.0, "shirt": K_SHIRT, "shirt_detail": "", "trim": "",
		"bottom": "pants", "shorts": K_PANTS, "band": "f0", "pants_add": 1.0, "pants_shin_t": 0.86,
		"shoes": ["d1", "d2", "g0", "g2", "ink"],
		"shoe_maps": {"flat": {"rows": SAPATO, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 0.0},
			"ball": {"rows": SAPATO, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 0.0}},
		"glove": "fist", "shoulder": 0.84, "hip_w": 0.95, "belly": 2.8,
		"arm_r": [2.5, 1.9, 2.1, 1.6], "leg_r": [3.5, 2.7, 2.5, 1.6]}
	return P.build(o)

## Toalha solta (atirada): mapa à mão, 3 voltas no ar (para a mão do Hermes e para o adereço que voa).
const TOALHA_VOA := [
	["..wwww....", ".wWWWWw...", "wWWbWWWw..", "wWWbWWWWw.", ".wWWWWWWw.", "..wwgWWw..", "....wgw..."],
	["....wwww..", "..wwWWWWw.", ".wWWWbWWw.", "wWWWWbWWw.", "wWWWWWWw..", ".wgWWw....", "..ww......"],
	["..........", ".wwwwwwww.", "wWWWbbWWWw", "wWWWWWWWWw", ".wwgWWWww.", "...wgww...", ".........."],
]
const TOALHA_LEG := {"w": "g3", "W": "cream", "b": "b1", "g": "g2"}

## Pose do Hermes: bucket ("hand" na mão da frente | "floor" no chão ao lado | ""), towel ("" | "hand" na mão de trás,
## pendurada | "up" erguida acima da cabeça | "fly0".."fly2" saindo da mão), sponge (bool, esponja na mão de trás).
func hermes_hooks(p: Dictionary) -> Dictionary:
	var bucket: String = str(p.get("bucket", "hand"))
	var towel: String = str(p.get("htowel", ""))
	var sponge: bool = p.get("sponge", true)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		volume([P.NEAR_UP, P.NEAR_FORE, 62], SKIN, H_SKIN, 2.6, 0.02, 0.5)
		volume([P.FAR_UP, P.FAR_FORE, 22, 45], SKIN, H_SKIN, 2.6, -0.15, 0.45)
		volume([P.TORSO, P.NEAR_UP], K_SHIRT, CAMISA, 4.0, 0.0, 0.5)
		volume([P.FAR_UP], K_SHIRT + ["ink"], CAMISA, 3.0, -0.18, 0.45)
		volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_PANTS, CALCA, 3.6, 0.0, 0.5)
		volume([P.FAR_THIGH, P.FAR_SHIN], K_PANTS + ["ink"], CALCA, 3.6, -0.18, 0.45)
		volume([P.NEAR_SHIN, P.FAR_SHIN], SKIN, H_SKIN, 2.0, -0.1, 0.4)
		for y in P.ch:
			for x in P.cw:
				var id := idat(x, y)
				var nm := cname(x, y)
				if id == P.TORSO and nm in CAMISA:
					var ts := tcoord(x, y, ctx)
					var ef := to_edge(x, y, P.TORSO, ctx.fr, 6)
					if ef == 2 and ts.x > 0.3 and ts.x < 0.9 and int(ts.x * 30.0) % 3 == 0:
						P.put(x, y, "g1", id)
					if ts.x > 0.62 and ts.x < 0.75 and ef >= 3 and ef <= 5:
						P.put(x, y, shift(nm, CAMISA, -1) if ts.x < 0.64 or ts.x > 0.73 else nm, id)
					if (x + y * 3) % 13 == 0:
						P.put(x, y, shift(nm, CAMISA, -1), id)
				elif id in [P.NEAR_SHIN, P.FAR_SHIN, P.NEAR_THIGH, P.FAR_THIGH] and nm in CALCA:
					if idat(x, y + 1) != id or idat(x, y + 2) != id:
						P.put(x, y, "br2" if id < 50 else "br3", id)
					elif x % 4 == 0 and y % 3 == 0 and hashf(x, y, 8) < 0.3:
						P.put(x, y, shift(nm, CALCA, -1), id)
		var hip: Vector2 = (ctx.hip as Vector2) + HALF
		var top: Vector2 = (ctx.top as Vector2) + HALF
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		for st in [[2.2, 1.0], [-3.2, 0.0]]:
			for i in range(0, 30):
				var t := 0.24 + float(i) / 29.0 * 0.74
				var p2: Vector2 = hip + dn * ln * t + fr * (float(st[0]) + (1.0 - t) * 0.8)
				for w in [0.0, 1.0]:
					var x := int(floor(p2.x + fr.x * w))
					var y := int(floor(p2.y + fr.y * w))
					if idat(x, y) == P.TORSO:
						P.put(x, y, ("r2" if w == 1.0 else "r1") if st[1] == 1.0 else "r0", P.TORSO)
			var pb: Vector2 = hip + dn * ln * 0.27 + fr * float(st[0])
			if idat(int(pb.x), int(pb.y)) == P.TORSO:
				P.put(int(pb.x), int(pb.y), "y1", P.TORSO)
		var a := top - fr * 1.0
		var b := top - dn * ln * 0.25 + fr * 4.0
		for i in 12:
			var q := a.lerp(b, float(i) / 11.0) + V(0, sin(float(i) / 11.0 * PI) * 0.8)
			var x := int(q.x)
			var y := int(q.y)
			if idat(x, y) < P.NEAR_UP:
				P.put(x, y, "g3" if i % 2 == 0 else "cream", 79)
		var wc := b + V(0, 2)
		var watch := [".kk.", "kwwk", "kwek", ".kk."]
		for j in 4:
			for i in 4:
				var ch: String = watch[j][i]
				if ch == ".":
					continue
				P.put(int(wc.x) - 1 + i, int(wc.y) + j, {"k": "st1", "w": "white", "e": "ink"}[ch], 79)
		P.put(int(wc.x) + 1, int(wc.y) - 1, "st2", 79)
		if bucket == "hand":
			var h: Vector2 = ctx.hf
			var top_l := h + V(-6, 7)
			var top_r := h + V(5, 7)
			P.pmap(57, BALDE, BALDE_LEG, h + V(0, 7), Vector2i(6, 0))
			for t in range(0, 13):
				var u := float(t) / 12.0
				var p3 := top_l.lerp(top_r, u) + V(0, -6.5 * sin(u * PI))
				P.put(int(round(p3.x)), int(round(p3.y)), "st2", 58)
			P.pmap(63, ["sll", "SsS"], {"S": "br1", "s": "sk0", "l": "sk1"}, h + V(0, -1), Vector2i(1, 0))
			P.put(int(h.x) + 3, int(h.y) + 18, "b2", 57)
		elif bucket == "floor":
			var fb := O + V(14, -9)
			P.pmap(8, BALDE, BALDE_LEG, fb, Vector2i(6, 0))
			for t in range(0, 13):
				var u := float(t) / 12.0
				var p4 := (fb + V(-6, 0)).lerp(fb + V(5, 0), u) + V(-3.0 * sin(u * PI), -3.0 * sin(u * PI))
				if idat(int(round(p4.x)), int(round(p4.y))) == 0:
					P.put(int(round(p4.x)), int(round(p4.y)), "st2", 8)
		if sponge:
			P.pmap(46, ESPONJA, ESPONJA_LEG, (ctx.hb as Vector2) + V(2, -4), Vector2i(3, 2))
		if towel == "hand":
			P.limb(76, (ctx.hb as Vector2) + V(0, 1), (ctx.hb as Vector2) + V(-1, 11), 1.8, 2.3, ["g3", "cream", "white"])
			volume([76], ["g3", "cream", "white"], TOALHA, 2.0, 0.0, 0.5)
		elif towel == "up":
			P.limb(76, (ctx.hb as Vector2) + V(0, -1), (ctx.hb as Vector2) + V(-8, 4), 2.0, 2.4, ["g3", "cream", "white"])
			volume([76], ["g3", "cream", "white"], TOALHA, 2.0, 0.0, 0.5)
		elif towel.begins_with("fly"):
			var k := int(towel.substr(3))
			var c: Vector2 = (ctx.hb as Vector2) + V(6 + k * 9, -6 - k * 3)
			P.pmap(77, TOALHA_VOA[k], TOALHA_LEG, c, Vector2i(5, 3))
	return p

# ================================================================================================ pés descalços
## Pé descalço de perfil (para a direita). D/M/L = pele sombra/base/luz, w = unha/luz, c = sola (sombra).
const PE_NU_FLAT := ["..DMM.....", "..DMMM....", ".DMMMMLL..", "DMMMMMMLLw", "cDDDDDDDDD"]
const PE_NU_BALL := [".DM.......", ".DMM......", "..DMML....", "...DMMMLLw", "....cDDDDD"]
func pe_nu() -> Dictionary:
	return {"flat": {"rows": PE_NU_FLAT, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 0.0},
		"ball": {"rows": PE_NU_BALL, "toe": Vector2i(9, 4), "ankle": Vector2i(1, 0), "ang": 0.0},
		"up": {"rows": PE_NU_FLAT, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": -90.0},
		"kneel": {"rows": PE_NU_FLAT, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 180.0}}

## Bota de boxe alta (Cássio): cano até o meio da canela (o resto do cano é o meião-chave repintado), cadarço de latão.
const BOTA_BOX_FLAT := ["..DMw.....", ".DMwM.....", ".DMMwL....", "DMMMMwLL..", "DMMMMMMMLL", "cccccccccc"]
const BOTA_BOX_BALL := [".DMw......", ".DMMw.....", "..DMwML...", "..DMMMwLL.", "...DMMMMML", "....cccccc"]
func bota_box() -> Dictionary:
	return {"flat": {"rows": BOTA_BOX_FLAT, "toe": Vector2i(9, 5), "ankle": Vector2i(3, 0), "ang": 0.0},
		"ball": {"rows": BOTA_BOX_BALL, "toe": Vector2i(9, 5), "ankle": Vector2i(2, 0), "ang": 0.0},
		"up": {"rows": BOTA_BOX_FLAT, "toe": Vector2i(9, 5), "ankle": Vector2i(3, 0), "ang": -90.0},
		"kneel": {"rows": BOTA_BOX_FLAT, "toe": Vector2i(9, 5), "ankle": Vector2i(3, 0), "ang": 180.0}}

# ================================================================================================ CADEADO (opp_mun_1)
## Cássio Trinco de perfil, 14x14, âncora (7,7) (a grade do HEAD_SIDE): cabelo preto rente com entradas, sobrancelha
## baixa e reta sobre o olho estreito, nariz fino comprido, BIGODE grosso reto (o), queixo fino; a CHAVE pequena de
## latão pendurada no lóbulo (k/K).
const HEAD_CADEADO := [
	".....HHHHH....",
	"...HHHhhhHH...",
	"..HHHhhhhHHs..",
	".HHHHHHhHHsl..",
	"HHHHHHHHssll..",
	"HHHHHHsbbbbl..",
	"HHHEEssssesl..",
	"HHHEsEsssssll.",
	".HHEEssssssll.",
	".HHkssssssslL.",
	"..HKSsssoooo..",
	"...SSsssssxs..",
	"....SSsssss...",
	".....SSSss....",
]
const CADEADO_LEG := {"k": "y1", "K": "y0", "o": "d1", "L": "sk2"}
const SKIN_CAD := ["br1", "sk0", "sk1", "sk2", "y2"]
const ACO := ["d2", "st0", "st1", "st2", "st3"]
const BOTA := ["ink", "d1", "d2", "g0", "g1"]

func build_cadeado() -> Dictionary:
	var s: float = ESCALA["opp_mun_1"]
	var o := {"lu": 12.0 * s * 1.05, "lf": 13.0 * s * 1.05, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_CADEADO, "head_anchor_side": Vector2i(7, 7), "faces_side": faces_of(HEAD_CADEADO, Vector2i(9, 6), Vector2i(10, 11)),
		"head_legend_extra": CADEADO_LEG,
		"top": "none", "shirt": K_TOP,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.5,
		"shoes": ["ink", "d1", "d2", "y1", "ink"], "socks": "", "shoe_maps": bota_box(),
		"sock_on": true, "sock_ramp": K_SOCK,
		"glove": "marca", "glove_ramp": ["st0", "st1", "st2"],
		"shoulder": 1.12, "hip_w": 0.88, "belly": -0.6,
		"arm_r": [3.1, 2.3, 2.6, 1.8], "leg_r": [4.0, 2.9, 2.7, 1.6]}
	return P.build(o)

func cadeado_hooks(p: Dictionary) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		pass
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# pele (seca, músculo marcado)
		volume([P.NEAR_UP, P.NEAR_FORE], SKIN_CAD, SKIN_CAD, 2.6, -0.04, 0.6)
		volume([P.FAR_UP, P.FAR_FORE], SKIN_CAD, SKIN_CAD, 2.6, -0.22, 0.5)
		volume([P.NEAR_THIGH, P.NEAR_SHIN], SKIN_CAD, SKIN_CAD, 3.0, -0.04, 0.55)
		volume([P.FAR_THIGH, P.FAR_SHIN], SKIN_CAD, SKIN_CAD, 3.0, -0.22, 0.5)
		volume([P.TORSO], SKIN_CAD, SKIN_CAD, 4.5, -0.04, 0.6)
		# tronco: peitoral, gomos do abdômen, serrátil, vinco das costas
		each([P.TORSO], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if not nm in SKIN_CAD:
				return null
			var t := tcoord(x, y, ctx).x
			var ef := to_bg(x, y, ctx.fr, 8)
			var eb := to_bg(x, y, -(ctx.fr as Vector2), 8)
			if t > 0.6 and t < 0.66 and ef >= 1 and ef <= 5:
				return shift(nm, SKIN_CAD, -1)
			if t > 0.3 and t < 0.58 and ef >= 1 and ef <= 3 and fposmod(t * 40.0, 3.4) < 0.7:
				return shift(nm, SKIN_CAD, -1)
			if t > 0.3 and t < 0.58 and ef == 3:
				return shift(nm, SKIN_CAD, -1)
			if t > 0.45 and t < 0.62 and ef >= 5 and ef <= 6 and fposmod(t * 50.0, 3.0) < 0.9:
				return shift(nm, SKIN_CAD, -1)
			if t > 0.5 and t < 0.85 and eb == 3:
				return shift(nm, SKIN_CAD, -1)
			return null)
		antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false, SKIN_CAD, false)
		# calção cinza-aço, cós de latão, faixa lateral amarela e a FECHADURA na coxa da frente
		each([P.TORSO], func(x: int, y: int, id: int):
			if cname(x, y) != K_BAND:
				return null
			var ef := to_edge(x, y, P.TORSO, ctx.fr, 6)
			return "y2" if ef <= 2 else ("y1" if (x + y) % 3 != 0 else "y0"))
		volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, ACO, 4.0, 0.0, 0.5)
		volume([P.FAR_THIGH], K_SHORTS + ["ink"], ACO, 3.5, -0.2, 0.45)
		var c := ((ctx.nh as Vector2) + HALF).lerp(P.ik(ctx.nh, O + (p.toef as Vector2) + V(-6, -5), float(b_cad.lt), float(b_cad.ls), p.get("kf", Vector2(1, 0))) + HALF, 0.45)
		var fech := [".kkk.", "kk.kk", "kk.kk", ".k.k.", ".k.k.", ".kkk."]
		for j in fech.size():
			for i in 5:
				var x := int(c.x) - 2 + i
				var y := int(c.y) - 3 + j
				if idat(x, y) == P.NEAR_THIGH and cname(x, y) in ACO:
					P.put(x, y, "d1" if fech[j][i] == "k" else "y1", P.NEAR_THIGH)
		# faixa de latão na barra do calção
		for id in [P.NEAR_THIGH, P.FAR_THIGH]:
			each([id], func(x: int, y: int, id2: int):
				var nm := cname(x, y)
				if nm in ACO and not cname(x, y + 2) in ACO and idat(x, y + 2) == id2:
					return "y0" if id2 == P.FAR_THIGH else "y1"
				return null)
		# cano da bota (meião-chave) em couro preto com cadarço de latão cruzado
		volume([P.NEAR_SHIN], K_SOCK, BOTA, 2.5, 0.0, 0.55)
		volume([P.FAR_SHIN], K_SOCK, BOTA, 2.5, -0.15, 0.5)
		each([P.NEAR_SHIN], func(x: int, y: int, id: int):
			if cname(x, y) in BOTA and to_edge(x, y, id, ctx.fr, 4) <= 2 and y % 2 == 0:
				return "y1"
			return null)
		# molho de chaves no cós (atrás do quadril)
		var hip: Vector2 = (ctx.hip as Vector2) + HALF
		var ln: float = ((ctx.top as Vector2) - (ctx.hip as Vector2)).length()
		var ring: Vector2 = hip + (ctx.dn as Vector2) * ln * 0.2 - (ctx.fr as Vector2) * 4.5
		for q in [V(0, 0), V(1, 0), V(-1, 1), V(2, 1), V(-1, 2), V(2, 2), V(0, 3), V(1, 3)]:
			if idat(int(ring.x + q.x), int(ring.y + q.y)) < P.NEAR_UP:
				P.put(int(ring.x + q.x), int(ring.y + q.y), "st3", 56)
		for kk in [[V(-1, 4), "y1"], [V(-1, 5), "y0"], [V(-2, 6), "y1"], [V(1, 4), "st3"], [V(1, 5), "st2"], [V(1, 6), "st3"], [V(2, 7), "st2"], [V(0, 5), "y1"], [V(0, 6), "y0"]]:
			var q2: Vector2 = ring + (kk[0] as Vector2)
			if idat(int(q2.x), int(q2.y)) < P.NEAR_UP:
				P.put(int(q2.x), int(q2.y), kk[1], 56)
		corrente(ctx, true)
		juntas_grossas(4.0)
	return p

var b_cad := {}

# ================================================================================================ PIÃO (opp_mun_2)
## Bartolomeu Eixo de perfil, 15x15, âncora (8,8): cabeça RASPADA (pele com sombra pontilhada de cabelo, g) com o TUFO
## em ponta no alto (T/t, a ponta do pião), sobrancelha grossa, nariz largo e baixo, orelha de couve-flor (E/c), barba
## preta cheia e curta (u/U) fechando no queixo.
const HEAD_PIAO := [
	"........Tt.....",
	".......TTt.....",
	"......SgTgS....",
	"....SSggggsll..",
	"..SSgggggsslll.",
	".SSggggsssslll.",
	"SSggsssbbbbll..",
	"SSgEEssssesll..",
	"SSEcEEsssssllL.",
	".SEccEssssslllL",
	".SSEEsssssslll.",
	"..SUuusssssxxs.",
	"..SUuuuuuuuuu..",
	"...UUuuuuuuuU..",
	".....UUUuuuU...",
]
const PIAO_LEG := {"T": "d1", "t": "d2", "g": "sk1", "u": "d2", "U": "d1", "E": "sk0", "c": "sk1", "L": "y2", "x": "d1"}
const SKIN_PIAO := ["sk0", "sk1", "sk2", "y2", "y2"]
const GI := ["r0", "r1", "r2", "r3"]
const LAPELA := ["g2", "g3", "cream", "white"]

func build_piao() -> Dictionary:
	var s: float = ESCALA["opp_mun_2"]
	var sl := [[-0.2, -6.4, 4.6], [-0.1, -7.2, 5.6], [0.08, -7.2, 6.0], [0.3, -6.4, 6.0], [0.55, -6.6, 6.6],
		[0.75, -7.2, 7.6], [0.9, -6.8, 6.6], [1.0, -5.4, 5.0], [1.07, -3.6, 2.8]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["sk1", "sk2", "y2"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_PIAO, "head_anchor_side": Vector2i(8, 8), "faces_side": faces_of(HEAD_PIAO, Vector2i(9, 7), Vector2i(11, 11)),
		"head_legend_extra": PIAO_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_t": 0.97, "sleeve_add": 1.3, "trim": "p0", "neck_v": 0.38,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 1.3, "pants_shin_t": 0.82,
		"shoes": ["sk0", "sk1", "sk2", "y2", "sk0"], "socks": "", "shoe_maps": pe_nu(),
		"glove": "couro", "glove_ramp": ["br0", "br1", "br2"],
		"sl_side": sl, "shoulder": 1.25, "hip_w": 1.35, "belly": 1.2,
		"arm_r": [3.8, 2.9, 3.2, 2.2], "leg_r": [5.4, 4.0, 3.8, 2.2]}
	return P.build(o)

func piao_hooks(p: Dictionary) -> Dictionary:
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# pele (antebraço, canela, pé, peito na abertura do quimono)
		volume([P.NEAR_UP, P.NEAR_FORE], SKIN_PIAO, SKIN_PIAO, 2.6, -0.04, 0.55)
		volume([P.FAR_UP, P.FAR_FORE], SKIN_PIAO, SKIN_PIAO, 2.6, -0.24, 0.5)
		volume([P.NEAR_SHIN, P.FAR_SHIN], SKIN_PIAO, SKIN_PIAO, 2.4, -0.12, 0.5)
		volume([P.TORSO], SKIN_PIAO, SKIN_PIAO, 3.0, -0.1, 0.5)
		# pelo no peito (aparece no V do quimono)
		each([P.TORSO], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if nm in SKIN_PIAO and hashf(x, y, 13) < 0.22:
				return "sk0"
			return null)
		# lapela grossa (pano claro) na borda do V do quimono: faixa de 2 px do pano junto da pele
		each([P.TORSO], func(x: int, y: int, id: int):
			if not cname(x, y) in K_TOP:
				return null
			var t := tcoord(x, y, ctx).x
			if t < 0.5:
				return null
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(0, 2), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(2, 1), Vector2i(1, 2)]:
				var nm2 := cname(x + d.x, y + d.y)
				if idat(x + d.x, y + d.y) == P.TORSO and nm2 in SKIN_PIAO:
					return "k_lap"
			return null)
		# quimono vermelho: volume e trama grossa (pontinhos), a lapela clara
		volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE], K_TOP, GI, 5.0, -0.02, 0.5)
		volume([P.FAR_UP, P.FAR_FORE], K_TOP + ["ink"], GI, 4.0, -0.24, 0.45)
		volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_SHORTS, GI, 4.5, -0.06, 0.5)
		volume([P.FAR_THIGH, P.FAR_SHIN], K_SHORTS + ["ink"], GI, 4.0, -0.26, 0.45)
		each([P.TORSO], func(x: int, y: int, id: int):
			if cname(x, y) != "k_lap":
				return null
			var ef := to_bg(x, y, ctx.fr, 6)
			return "white" if ef <= 2 else ("cream" if (x + y) % 3 != 0 else "g3"))
		each([P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.FAR_UP, P.FAR_FORE, P.NEAR_THIGH, P.NEAR_SHIN, P.FAR_THIGH, P.FAR_SHIN], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if nm in GI and (x * 2 + y * 3) % 5 == 0 and nm != "r0":
				return shift(nm, GI, -1)
			return null)
		# faixas do pião: amarela e verde na barra das mangas e da calça
		for arm in [[P.NEAR_FORE, ctx.elf, ctx.hf], [P.FAR_FORE, ctx.elb, ctx.hb]]:
			faixa(arm[0], arm[1], arm[2], 0.45, 0.85, func(u: float, s: float, x: int, y: int):
				if not cname(x, y) in GI:
					return null
				if u > 0.72 and u < 0.86:
					return "y1" if s > 0.0 else "y0"
				if u > 0.5 and u < 0.62:
					return "gr2" if s > 0.0 else "gr1"
				return null)
		for id in [P.NEAR_SHIN, P.FAR_SHIN]:
			each([id], func(x: int, y: int, id2: int):
				var nm := cname(x, y)
				if not nm in GI:
					return null
				var k := ate_pele(x, y, id2, SKIN_PIAO)
				if k == 1 or k == 2:
					return "y1" if id2 == P.NEAR_SHIN else "y0"
				if k == 4:
					return "gr2" if id2 == P.NEAR_SHIN else "gr1"
				return null)
		# faixa preta (cós) com a ponteira vermelha e o nó na frente, pontas caídas
		each([P.TORSO], func(x: int, y: int, id: int):
			if cname(x, y) != K_BAND:
				return null
			var eb := to_edge(x, y, P.TORSO, -(ctx.fr as Vector2), 8)
			if eb > 3 and eb < 7:
				return "r1"
			return "d2" if (x + y) % 4 == 0 else "d1")
		var hip: Vector2 = (ctx.hip as Vector2) + HALF
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = ((ctx.top as Vector2) - (ctx.hip as Vector2)).length()
		var knot := hip + dn * ln * 0.26 + fr * 6.0
		var down := -dn
		P.limb(57, knot, knot + down * 7.0 + fr * 1.8, 1.3, 1.2, ["d1", "d1", "d2"])
		P.limb(56, knot, knot + down * 5.5 + fr * 0.2, 1.3, 1.1, ["d1", "d1", "d2"])
		P.limb(57, knot + down * 5.0 + fr * 1.3, knot + down * 7.0 + fr * 1.8, 1.25, 1.2, ["r0", "r1", "r1"])
		P.limb(58, knot - dn * 0.2, knot + fr * 0.4, 1.7, 1.6, ["d1", "d2", "g0"])
		P.joint(56, 58, knot, 2.6)
		P.joint(57, 58, knot, 2.6)
		juntas_grossas(5.0)
	return p

# ================================================================================================ MARÉ (opp_mun_3)
## Marisol Maré de perfil, 14x15, âncora (7,7): cabelo preto puxado para trás com brilho azulado (W), a trança sai da
## nuca (desenhada à parte); sobrancelha fina arqueada, cílio (a), nariz reto, lábio cheio (q), queixo firme, argola
## dourada (k) no lóbulo.
const HEAD_MARE := [
	"....HHHHH.....",
	"..HHhhhhHHH...",
	".HHhWWhhhHHH..",
	"HHHHhhhhhHHs..",
	"HHHHHHHHHssl..",
	"HHHHHHssbbal..",
	"HHHHEssssesl..",
	"HHHEsEsssssl..",
	".HHEEssssssll.",
	".HHkssssssss..",
	"..HSkssssqqs..",
	"...SSssssqs...",
	"....SSsssss...",
	".....SSSss....",
]
const MARE_LEG := {"W": "b1", "a": "ink", "q": "r0", "k": "y1", "x": "r0"}
const SKIN_MARE := ["d1", "br0", "br1", "sk0", "br2"]
const TOP_M := ["b0", "b1", "b2", "b3"]
const SHORT_M := ["b1", "b2", "b3", "white"]

func build_mare() -> Dictionary:
	var s: float = ESCALA["opp_mun_3"]
	var sl := [[-0.2, -5.8, 4.2], [-0.1, -6.6, 5.0], [0.08, -6.2, 4.6], [0.3, -4.6, 3.6], [0.55, -5.0, 5.2],
		[0.72, -5.8, 6.6], [0.85, -6.0, 6.0], [1.0, -4.8, 4.4], [1.07, -3.2, 2.6]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 18.0 * s, "ls": 17.0 * s,
		"skin": ["br0", "br1", "sk0"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_MARE, "head_anchor_side": Vector2i(7, 7), "faces_side": faces_of(HEAD_MARE, Vector2i(9, 6), Vector2i(9, 10)),
		"head_legend_extra": MARE_LEG,
		"top": "tank", "shirt": K_TOP,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.52, "pants_add": 1.7,
		"shoes": ["br0", "br1", "sk0", "br2", "br0"], "socks": "", "shoe_maps": pe_nu(),
		"glove": "couro", "glove_ramp": ["b0", "b1", "b2"],
		"sl_side": sl, "shoulder": 1.12, "hip_w": 1.02, "belly": -0.3,
		"arm_r": [3.0, 2.2, 2.5, 1.7], "leg_r": [4.4, 3.2, 3.1, 1.7]}
	return P.build(o)

## Trança: sai da nuca e desce pelas costas (com o peso e o balanço bsw), gomos alternados, prendedor dourado e búzio.
func tranca(ctx: Dictionary, sw: float, id: int) -> void:
	var hd: Vector2 = ctx.hd
	var hrot: float = ctx.hrot
	var a: Vector2 = hd + P.rotv(V(-6, -1), hrot)
	var dirb: Vector2 = (-(ctx.fr as Vector2) * 0.55 + V(0, 1) * 0.8).normalized()
	var pts := []
	var p0 := a
	for i in 9:
		var k := float(i) / 8.0
		pts.append(p0 + dirb * (k * 18.0) + V(sw * k * k, 0))
	for i in pts.size():
		var q: Vector2 = pts[i]
		var r := 1.9 - float(i) * 0.08
		for yy in range(int(q.y) - 3, int(q.y) + 4):
			for xx in range(int(q.x) - 3, int(q.x) + 4):
				var d := Vector2(xx + 0.5, yy + 0.5) - q
				if d.length() > r:
					continue
				if idat(xx, yy) >= P.HEAD:
					continue
				var c := "d1"
				if (i % 2 == 0 and d.x - d.y > 0.2) or (i % 2 == 1 and d.x + d.y > 0.2):
					c = "d2"
				if d.dot(LV) > 0.9:
					c = "b1"
				P.put(xx, yy, c, id)
	var e: Vector2 = pts[pts.size() - 1]
	P.put(int(e.x), int(e.y) - 2, "y1", id)
	P.put(int(e.x) + 1, int(e.y) - 2, "y0", id)
	for q in [V(0, 1), V(1, 1), V(0, 2), V(1, 2), V(0, 3)]:
		P.put(int(e.x + q.x), int(e.y + q.y), "cream" if q.y < 3 else "g3", id)

func mare_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("bsw", 0.0))
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		pass
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		tranca(ctx, sw, 35)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# barriga de fora: o top (regata-chave) vira top curto
		each([P.TORSO], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if not nm in K_TOP:
				return null
			var t := tcoord(x, y, ctx).x
			if t < 0.55:
				var i := K_TOP.find(nm)
				return ["br0", "br1", "sk0"][i]
			return null)
		volume([P.NEAR_UP, P.NEAR_FORE], SKIN_MARE, SKIN_MARE, 2.6, -0.02, 0.6)
		volume([P.FAR_UP, P.FAR_FORE], SKIN_MARE, SKIN_MARE, 2.6, -0.22, 0.5)
		volume([P.NEAR_THIGH, P.NEAR_SHIN], SKIN_MARE, SKIN_MARE, 3.2, -0.02, 0.58)
		volume([P.FAR_THIGH, P.FAR_SHIN], SKIN_MARE, SKIN_MARE, 3.2, -0.22, 0.5)
		volume([P.TORSO], SKIN_MARE, SKIN_MARE, 4.0, -0.02, 0.58)
		# abdômen marcado e o vinco das costas
		each([P.TORSO], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if not nm in SKIN_MARE:
				return null
			var t := tcoord(x, y, ctx).x
			var ef := to_bg(x, y, ctx.fr, 8)
			if t > 0.3 and t < 0.55 and ef == 3 and int(t * 30.0) % 3 != 0:
				return shift(nm, SKIN_MARE, -1)
			if absf(t - 0.4) < 0.02 and ef <= 3 and ef >= 1:
				return shift(nm, SKIN_MARE, -1)
			return null)
		# top azul-marinho com a barra e as alças claras
		volume([P.TORSO], K_TOP, TOP_M, 4.0, -0.04, 0.5)
		each([P.TORSO], func(x: int, y: int, id: int):
			var nm := cname(x, y)
			if not nm in TOP_M:
				return null
			var t := tcoord(x, y, ctx).x
			if t < 0.6:
				return "cream"
			if not cname(x, y - 1) in TOP_M + K_TOP and idat(x, y - 1) == P.TORSO:
				return "b3"
			return null)
		# calção de muay thai: cós dourado alto, azul claro largo, a ONDA branca na barra e a palavra de estêncil no cós
		each([P.TORSO], func(x: int, y: int, id: int):
			if cname(x, y) != K_BAND:
				return null
			var ef := to_edge(x, y, P.TORSO, ctx.fr, 6)
			return "y2" if ef <= 2 else ("y1" if (x / 2 + y) % 4 != 0 else "y0"))
		each([P.TORSO], func(x: int, y: int, id: int):
			if not cname(x, y) in K_SHORTS:
				return null
			var t := tcoord(x, y, ctx).x
			if t > 0.15 and t < 0.24:
				return "y1" if t > 0.19 else "y0"
			return null)
		volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, SHORT_M, 4.5, -0.04, 0.5)
		volume([P.FAR_THIGH], K_SHORTS + ["ink"], SHORT_M, 4.0, -0.24, 0.45)
		for id in [P.NEAR_THIGH, P.FAR_THIGH]:
			var th_a: Vector2 = ctx.nh if id == P.NEAR_THIGH else ctx.fh
			each([id], func(x: int, y: int, id2: int):
				var nm := cname(x, y)
				if not nm in SHORT_M:
					return null
				var dist := ate_pele(x, y, id2, SKIN_MARE) - 1
				if dist < 0:
					return null
				var wave := 1.5 + 1.2 * sin(float(x) * 0.9)
				if float(dist) < wave:
					return "white" if id2 == P.NEAR_THIGH else "g3"
				if absf(float(dist) - wave - 1.5) < 0.5:
					return "b1"
				return null)
		# braçadeiras (prajied) de corda de rede no braço, com a ponta caída
		for arm in [[P.NEAR_UP, ctx.sf, ctx.elf], [P.FAR_UP, ctx.sb, ctx.elb]]:
			faixa(arm[0], arm[1], arm[2], 0.42, 0.6, func(u: float, s: float, x: int, y: int):
				if (x + y) % 3 == 0:
					return "r1" if arm[0] == P.NEAR_UP else "r0"
				return "cream" if arm[0] == P.NEAR_UP else "g3")
		# tornozeleira
		for leg in [[P.NEAR_SHIN, P.NEAR_THIGH], [P.FAR_SHIN, P.FAR_THIGH]]:
			each([leg[0]], func(x: int, y: int, id2: int):
				if perto_do_pe(x, y, id2, 3) and not cname(x, y) in ["ink"]:
					return ("cream" if (x + y) % 2 == 0 else "g3") if id2 == P.NEAR_SHIN else "g2"
				return null)
		antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false, SKIN_MARE, false)
		juntas_grossas(4.5)
	return p

# ================================================================================================ interface (elenco)
var _builds := {}
func build_fight(oid: String) -> Dictionary:
	if not _builds.has(oid):
		match oid:
			"opp_mun_1":
				_builds[oid] = build_cadeado()
				b_cad = _builds[oid]
			"opp_mun_2":
				_builds[oid] = build_piao()
			"opp_mun_3":
				_builds[oid] = build_mare()
			_:
				_builds[oid] = build_bento(false)
	return _builds[oid]

func prep(oid: String, p: Dictionary, _action: String, _i: int, fs: Vector2i, gpiv: Vector2) -> void:
	cfg(fs, gpiv)
	cur = oid
	_p = p
	match oid:
		"opp_mun_1":
			b_cad = build_fight(oid)
			cadeado_hooks(p)
		"opp_mun_2":
			piao_hooks(p)
		"opp_mun_3":
			mare_hooks(p)
		"opp_mun_champ":
			bento_hooks(p)

func post(_oid: String, im: Image) -> Image:
	return im
