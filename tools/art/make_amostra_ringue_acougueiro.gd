extends SceneTree
## 8b4 (Diretor de Arte): AMOSTRA DO AÇOUGUEIRO, candidato a campeão do Ringue da Lua no lugar de O Roçador (o dono
## achou o Roçador fraco e pediu um vilão de terror de verdade, ORIGINAL). Slasher de lenda urbana, calado e pesado.
## ROSTO ESCOLHIDO: touca de rede de frigorífico + viseira de plástico de câmara fria EMBAÇADA (atrás do embaçado só
## duas manchas escuras e um ponto de brilho no olho). Nada de máscara de hóquei, de pele ou de motosserra: não é
## nenhum personagem de filme.
## EXCEÇÃO DO DONO (só para este personagem): SANGUE NO VISUAL DELE (avental, mãos/antebraços, cutelo, galochas). A
## luta continua sem sangue saindo de golpe. Duas intensidades para o dono escolher: A = manchado (seco, escuro,
## sujo de trabalho) e B = cheio (vermelho vivo, respingos, escorridos, marca de mão no avental e na viseira).
## Para cada uma: guarda (rig de luta), entrada (anda devagar arrastando a corrente com o gancho, o cutelo pendurado
## na mão) e o MOMENTO no Ringue (só visual): a luz do telhado apaga, sobra uma lâmpada pendurada sobre ele, as
## correntes de câmara fria descem do céu e ele aparece mais perto do vulto; névoa fria no chão.
## Base: cópia de trechos de make_amostra_ringue_campeao.gd (primitivas, arena, cartões), que fica como está.
## Quadro 112x128 com pivô (56,122): a guarda cabe no contrato 112x104 (pivô 56,98).
## Desenhado virado para a DIREITA e espelhado como os adversários. Padrão: skill padrao-personagem. Paleta de 45.
##
## Rodar headless de uma pasta temporária com project.godot vazio e APPDATA temporário:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_amostra_ringue_acougueiro.gd -- <repo> <saida>
## <saida> = docs/arte/mockups/. Grava ringue_acougueiro_amostra.png e ringue_campeao_pecas/ringue_acougueiro_*.png.

const FW := 112
const FH := 128
const PIV := Vector2(56, 122)
const PIV_FLIPX := 55            # pivô x depois do espelho (111 - 56)

var L
var P
var R := ""
var NAME := {}                   # hex -> nome da paleta
var _hd := Vector2.ZERO          # centro da cabeça do último quadro
var _hf := Vector2.ZERO
var _drip := Vector2(-1, -1)     # canto de baixo do cutelo (gotas, só no B)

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

func _is_col(c: Color, names: Array) -> bool:
	for n in names:
		if c.is_equal_approx(L.col(n)):
			return true
	return false
# ================================================================================================ RINGUE: estado
var _lens := Vector2.ZERO
var _flag_top := Vector2.ZERO
var _bc := {}
const VFW2 := 112
const VPIV2 := Vector2i(56, 98)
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

# ================================================================================================ utilidades
func hsh(x: float, y: float, s := 0.0) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453, 1.0)

func cn(c: Color) -> String:
	return NAME.get(c.to_html(false), "")

func idat(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
		return -1
	return P.ids[y * P.cw + x]

## Troca cores de um id por um mapa {nome: nome}; cond(x, y) opcional.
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
	return Vector2(mn, mx)

func max_x_of(id: int) -> int:
	var m := -1
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] == id:
				m = maxi(m, x)
	return m

# ================================================================================================ sangue (só no visual)
## Mãos e antebraços sujos. A: seco e escuro do punho para baixo. B: vermelho vivo quase até o cotovelo.
const SKIN_IDX := {"sk0": 0, "sk1": 1, "sk2": 2, "br0": 0, "g0": 0, "g1": 1, "g2": 2, "d2": 0}
func bloody_arm(id_fore: int, id_hand: int, el: Vector2, h: Vector2, lvl: String, skin_names: Array) -> void:
	var d := h - el
	var dd := maxf(d.length_squared(), 1.0)
	for y in P.ch:
		for x in P.cw:
			var id: int = P.ids[y * P.cw + x]
			if id != id_fore and id != id_hand:
				continue
			var k := cn(P.img.get_pixel(x, y))
			if not (k in skin_names):
				continue
			var i: int = skin_names.find(k)
			var t := (Vector2(x + 0.5, y + 0.5) - el).dot(d) / dd
			var hv := hsh(x, y, 3.0)
			if id == id_hand:
				t = 1.0
			if lvl == "A":
				if t > 0.55 + 0.35 * hv and hsh(x, y, 9.0) > 0.18:
					P.put(x, y, ["r0", "r0", "br1"][mini(i, 2)] if hv > 0.3 else "br0", id)
			else:
				if t > 0.08 + 0.42 * hv:
					var c = ["r0", "r1", "r2"][mini(i, 2)]
					if i >= 1 and hsh(x, y, 5.0) < 0.12:
						c = "r3"
					P.put(x, y, c, id)

## Manchas num conjunto de pixels (ok(x,y) diz se o pixel aceita). st = [[centro, raio], ...]
func stains(st: Array, lvl: String, ok: Callable, seed_ := 1.0) -> void:
	var dirty := {}
	for y in P.ch:
		for x in P.cw:
			if not ok.call(x, y):
				continue
			var p := Vector2(x + 0.5, y + 0.5)
			var best := 99.0
			var bc := Vector2.ZERO
			var br := 1.0
			for s in st:
				var c: Vector2 = s[0]
				var r: float = s[1]
				var dv := (p - c).length() / r * (0.78 + 0.44 * hsh(x, y, seed_))
				if dv < best:
					best = dv
					bc = c
					br = r
			var col = null
			if lvl == "A":
				if best < 0.6:
					col = "r0" if hsh(x, y, seed_ + 2.0) > 0.25 else "br0"
				elif best < 1.0 and hsh(x, y, seed_ + 4.0) > 0.4:
					col = "br1"
			else:
				if best < 0.5:
					col = "r1"
				elif best < 0.8:
					col = "r1" if hsh(x, y, seed_ + 2.0) < 0.45 else "r2"
				elif best < 1.0 and hsh(x, y, seed_ + 4.0) > 0.35:
					col = "r2"
				if best < 0.8 and (p - (bc + V(0.35 * br, -0.35 * br))).length() < 0.9:
					col = "r3"
			if col != null:
				P.put(x, y, col, P.ids[y * P.cw + x])
	if lvl != "B":
		return
	# B: escorridos e respingos
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_ * 1000.0) + 7
	for s in st:
		var c: Vector2 = s[0]
		var r: float = s[1]
		for k in 3:
			var x := int(c.x + rng.randf_range(-0.6, 0.6) * r)
			var y0 := int(c.y + r * 0.6)
			var ln := int(r * rng.randf_range(0.8, 2.4))
			for j in ln:
				if ok.call(x, y0 + j):
					P.put(x, y0 + j, "r1" if j < ln - 1 else "r2", idat(x, y0 + j))
			if ok.call(x + 1, y0 + ln - 1):
				P.put(x + 1, y0 + ln - 1, "r1", idat(x + 1, y0 + ln - 1))
		for k in 9:
			var a := rng.randf() * TAU
			var dist := r * rng.randf_range(1.1, 2.7)
			var q := c + Vector2(cos(a), sin(a)) * dist
			if ok.call(int(q.x), int(q.y)):
				P.put(int(q.x), int(q.y), "r2" if k % 3 else "r1", idat(int(q.x), int(q.y)))

# ================================================================================================ O AÇOUGUEIRO
## Cabeça (perfil para a direita): TOUCA DE REDE de frigorífico, larga e frouxa (N/n/M, nós da rede em n), elástico (e),
## alça preta da viseira com fivela (h/B), nuca e orelha (S/s/E) e a VISEIRA DE CÂMARA FRIA embaçada na frente
## (K borda, F/f plástico fosco, w gota de condensação). Atrás do embaçado: só as manchas do olho e da boca (D) e um
## ponto de brilho no olho (o). 18x18, âncora (8,11).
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
## Sangue na cabeça: A = 2 pingos secos na viseira; B = mão arrastada na viseira (3 riscos) e respingos na touca.
const K_BLOOD_A := [[16, 13, "Q"], [12, 15, "Q"], [15, 9, "Q"]]
const K_BLOOD_B := [[16, 9, "R"], [15, 10, "R"], [16, 10, "r"], [14, 11, "R"], [15, 11, "R"], [13, 12, "R"], [14, 12, "r"],
	[12, 13, "R"], [16, 12, "R"], [15, 13, "R"], [16, 13, "r"], [14, 14, "R"], [15, 15, "R"], [16, 14, "R"],
	[10, 3, "R"], [13, 5, "R"], [14, 4, "r"], [6, 2, "R"], [16, 16, "Q"]]

func head_rows_blood(rows: Array, marks: Array) -> Array:
	var out: Array = rows.duplicate()
	for m in marks:
		var r: String = out[m[1]]
		if r[m[0]] != ".":
			out[m[1]] = r.substr(0, m[0]) + String(m[2]) + r.substr(m[0] + 1)
	return out

func build_k() -> Dictionary:
	var s := 1.2
	var o := {"lu": 12.5 * s, "lf": 13.0 * s, "lt": 17.0 * s, "ls": 16.0 * s,
		"skin": ["sk0", "sk1", "sk2"],
		"top": "tshirt", "sleeve_t": 0.78, "shirt": ["d2", "g0", "g1"], "trim": "d2",
		"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "pants_add": 1.4,
		"shoes": ["g2", "g3", "cream", "white", "d1"], "shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "plain", "glove_ramp": ["sk0", "sk1", "sk2"],
		"shoulder": 1.75, "hip_w": 1.4, "belly": 7.0, "arm_r": [5.2, 4.2, 4.4, 3.4], "leg_r": [6.4, 5.0, 4.6, 3.2]}
	return P.build(o)

## Galocha branca de borracha: o cano sobe pela canela (a calça fica por dentro), aro no topo, sangue em respingo.
func galocha(id_shin: int, id_shoe: int, frac: float, lvl: String) -> void:
	var y0 := 999
	var y1 := -1
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] == id_shin:
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
	if y1 < 0:
		return
	var yc := int(y1 - (y1 - y0) * frac)
	recolor(id_shin, {"ink": "g1", "d1": "g2", "d2": "g3", "g0": "cream"}, func(x: int, y: int): return y >= yc)
	recolor(id_shin, {"g3": "g2", "cream": "g3"}, func(x: int, y: int): return y == yc)
	for id in [id_shin, id_shoe]:
		for y in P.ch:
			for x in P.cw:
				if P.ids[y * P.cw + x] != id or (id == id_shin and y < yc):
					continue
				var k := cn(P.img.get_pixel(x, y))
				if not (k in ["g1", "g2", "g3", "cream", "white"]):
					continue
				var hv := hsh(x, y, 11.0)
				if lvl == "A" and hv < 0.07:
					P.put(x, y, "r0", id)
				elif lvl == "B" and hv < 0.14:
					P.put(x, y, "r1" if hv < 0.09 else "r2", id)

## Cutelo de açougue: cabo de madeira com rebites (s em [0, hl]), lâmina larga (s em [hl, hl+bl], w de -1.5 a bw)
## com o furo no canto de cima, fio claro. u = do cabo para a ponta; n = lado do fio. skip = id que o cabo não pinta
## (o punho fechado por cima). Devolve o canto de baixo do fio.
func cutelo(a: Vector2, u: Vector2, n: Vector2, id: int, lvl: String, skip := -1, hl := 7.0, bl := 16.0, bw := 9.0) -> Vector2:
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
					c = "st3"                           # rebites
			else:
				if w < -1.6 or w > bw:
					continue
				var sb := s - hl
				c = "st2"
				if w < -0.4:
					c = "st1"                            # lombo
				elif w > bw - 1.2:
					c = "white" if sb > 2.0 else "st3"   # fio
				elif w > bw - 2.6:
					c = "st3"                            # chanfro
				if sb < 1.0:
					c = "st1"
				if (Vector2(sb - (bl - 3.0), w - 1.6)).length() < 1.3:
					continue                             # furo
				if hsh(x, y, 21.0) < 0.06:
					c = "st1"                            # risco
				var hv := hsh(x, y, 13.0)
				if lvl == "A":
					if w > bw - 4.0 - 3.0 * hv and sb > 3.0 and hv < 0.55:
						c = "r0" if hv < 0.35 else "br1"
				else:
					var cover := 2.0 + 5.0 * hsh(float(int(sb)), 0.0, 4.0)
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

func k_hooks(p: Dictionary, lvl: String, mode: String) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = (ctx.top - hip).length()
		if mode == "guard":
			# cutelo enfiado no cordão do avental, atrás do quadril (a lâmina aparece atrás da coxa)
			var a: Vector2 = hip + dn * ln * 0.36 - fr * 8.5
			var u := (-dn * 0.9 - fr * 0.45)
			cutelo(a, u, Vector2(-u.y, u.x) * -1.0, 26, lvl, -1, 6.0, 14.0, 8.0)
		else:
			# arrasta a corrente com o gancho de carne pelo chão, atrás dele
			var hb: Vector2 = ctx.hb
			var end := O + V(-40, -3)
			corrente(hb + V(-1, 4), end, 5.0, 23)
			gancho(end + V(-1, 1), 23, true, false, "r1" if lvl == "B" else "")
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# avental no peito/barriga (lado da frente do tronco), com a borda de trás em sombra
		var ap := {"d2": "g3", "g0": "cream", "g1": "white", "d1": "g2", "ink": "g2"}
		over_id(P.TORSO, Rect2i(0, 0, FW, FH), func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var sv := q.dot(fr)
			var bb := -1.0 if t < 0.55 else lerpf(-1.0, 1.5, clampf((t - 0.55) / 0.3, 0.0, 1.0))
			if t > 0.86 or sv < bb:
				if absf(t - 0.27) < 0.035 and sv < bb:
					return "g3"                              # cordão na cintura
				return null
			if sv < bb + 1.0:
				return "g2"
			return ap.get(cn(P.img.get_pixel(x, y)), null))
		# laço do cordão nas costas, pontas caídas
		var ex := torso_ext(hip, dn, fr, ln, 0.27)
		var kn := hip + dn * ln * 0.27 + fr * (ex.x - 0.5)
		blob(31, kn, 1.8, 1.4, ["g2", "g3", "cream"])
		wire(31, kn, kn + V(-2, 6), 0.0, "g3")
		wire(31, kn, kn + V(-4, 5), 0.0, "g2")
		# trapézio enorme: a cabeça afunda entre os ombros
		blob(35, top - fr * 1.5 + dn * 0.5, 7.5, 4.2, ["d2", "g0", "g1"], ang)
		# alça do avental do peito até a nuca
		var b0 := hip + dn * ln * 0.86 + fr * 1.8
		wire(35, b0, top - fr * 3.5 + dn * 2.5, 0.0, "g3")
		var hd: Vector2 = ctx.hd
		var rows := head_rows_blood(HEAD_K, K_BLOOD_A if lvl == "A" else K_BLOOD_A + K_BLOOD_B)
		P.pmap(P.HEAD, rows, HEAD_K_LEG, hd, K_ANCHOR, 0.0)
		_hd = hd
		_lens = hd + V(5, 0)
	p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = (ctx.top - hip).length()
		var ex := torso_ext(hip, dn, fr, ln, 0.24)
		var A: Vector2 = hip + dn * ln * 0.24 + fr * (ex.y - 0.5)
		var B: Vector2 = hip + dn * ln * 0.24 + fr * -1.0
		var yb := hip.y + 25.0
		var kf := float(max_x_of(P.NEAR_THIGH)) + 1.5
		var bf := maxf(A.x + 1.0, kf)
		var poly := PackedVector2Array([A, B, V(B.x - 1.5, yb), V(bf, yb)])
		for y in range(int(minf(A.y, B.y)) - 1, int(yb) + 1):
			var xl := 999.0
			var xr := -999.0
			for x in range(0, FW):
				if Geometry2D.is_point_in_polygon(V(x + 0.5, y + 0.5), poly):
					xl = minf(xl, x)
					xr = maxf(xr, x)
			for x in range(int(xl), int(xr) + 1):
				if xr < xl:
					break
				var u := (x - xl) / maxf(1.0, xr - xl)
				var c = "cream"
				if u > 0.8:
					c = "white"
				elif u < 0.2:
					c = "g3"
				if posmod(x - int(A.x), 5) == 2 and y > A.y + 4 and u > 0.2 and u < 0.9:
					c = "g3"                                  # dobras
				if y >= int(yb) - 1:
					c = "g2" if y == int(yb) else "g3"        # barra
				P.put(x, y, c, 55)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		_hf = ctx.hf
		# mãos nuas: o punho da "luva" vira pele
		for gid in [P.NEAR_GLOVE, P.FAR_GLOVE]:
			recolor(gid, {"g3": "sk1", "g1": "sk0", "g2": "sk0", "g0": "sk0"})
		galocha(P.NEAR_SHIN, P.NEAR_SHOE, 0.72, lvl)
		galocha(P.FAR_SHIN, P.FAR_SHOE, 0.72, lvl)
		# avental: sujeira de trabalho + sangue
		var apron := func(x: int, y: int) -> bool:
			var id: int = idat(x, y)
			if id == 55:
				return true
			return id == P.TORSO and cn(P.img.get_pixel(x, y)) in ["g2", "g3", "cream", "white"]
		var Lc := func(a: float, b: float) -> Vector2: return hip + fr * a - dn * b
		var sa := [[Lc.call(7.0, -12.0), 4.0], [Lc.call(3.0, 5.0), 3.2], [Lc.call(9.0, 15.0), 2.6],
			[Lc.call(2.0, -21.0), 2.2], [Lc.call(11.0, 1.0), 2.0], [Lc.call(5.0, 21.0), 2.0]]
		stains(sa, "A", apron, 1.0)
		# mão limpa no avental: dois riscos escuros na lateral
		for y in P.ch:
			for x in P.cw:
				if apron.call(x, y):
					var q := Vector2(x + 0.5, y + 0.5) - hip
					var a := q.dot(fr)
					var b := -q.dot(dn)
					if b > 1.0 and b < 12.0 and (absf(a - 1.5) < 0.6 or absf(a - 3.5) < 0.6) and hsh(x, y, 7.0) > 0.3:
						P.put(x, y, "br1" if lvl == "A" else "r1", idat(x, y))
					elif lvl == "A" and b > 8.0 and hsh(x, y, 8.0) < 0.1:
						P.put(x, y, "g2", idat(x, y))
		if lvl == "B":
			var sb := [[Lc.call(6.0, -11.0), 6.0], [Lc.call(3.0, 6.0), 4.8], [Lc.call(9.0, 16.0), 3.6],
				[Lc.call(2.0, -22.0), 3.0], [Lc.call(12.0, 0.0), 3.6], [Lc.call(4.0, 22.0), 3.0], [Lc.call(11.0, -21.0), 2.6]]
			stains(sb, "B", apron, 2.0)
			# marca de mão espalmada no avental
			var pc: Vector2 = Lc.call(6.0, 10.0)
			for dd in [V(0, 0), V(1, 0), V(-1, 0), V(0, 1), V(1, 1), V(-1, 1), V(0, -1), V(-2, -3), V(-2, -4), V(-1, -3), V(-1, -4), V(-1, -5), V(0, -4), V(0, -5), V(1, -3), V(1, -4), V(2, -2), V(3, -1)]:
				var q: Vector2 = pc + dd
				if apron.call(int(q.x), int(q.y)):
					P.put(int(q.x), int(q.y), "r1", idat(int(q.x), int(q.y)))
		bloody_arm(P.NEAR_FORE, P.NEAR_GLOVE, ctx.elf, ctx.hf, lvl, ["sk0", "sk1", "sk2"])
		bloody_arm(P.FAR_FORE, P.FAR_GLOVE, ctx.elb, ctx.hb, lvl, ["br0", "sk0", "sk1"])
		if mode == "sig":
			# cutelo pendurado na mão da frente, fio para a frente, ponta perto do joelho
			var hf: Vector2 = ctx.hf
			var u := V(0.12, 1.0).normalized()
			_drip = cutelo(hf + V(-0.5, -5.0), u, V(u.y, -u.x), 75, lvl, P.NEAR_GLOVE, 9.0, 17.0, 10.0)
	return p

func frames_k(lvl: String) -> Dictionary:
	P.skip_head = true
	var b := build_k()
	var g := k_hooks({"hip": V(0, -41), "top": V(7, -71), "head": V(15, -79), "toef": V(20, -1), "toeb": V(-11, -1),
		"hf": V(29, -61), "hb": V(22, -66), "gkf": "up", "gkb": "up", "pf": V(0.4, 1.0), "pb": V(0.0, 1.0)}, lvl, "guard")
	var s := k_hooks({"hip": V(-1, -41), "top": V(5, -72), "head": V(13, -78), "toef": V(14, -1), "toeb": V(-12, -1), "shoeb": "ball",
		"hf": V(12, -44), "hb": V(-7, -46), "gkf": "down", "gkb": "down", "pf": V(1.0, 0.3), "pb": V(-0.6, 0.5)}, lvl, "sig")
	var out := {}
	out["guard"] = P.fight_frame(b, g, "K%s guard" % lvl, Vector2i(FW, FH), PIV)
	out["head"] = _hd
	_drip = Vector2(-1, -1)
	var im: Image = P.fight_frame(b, s, "K%s entrada" % lvl, Vector2i(FW, FH), PIV)
	if lvl == "B" and _drip.x >= 0:
		# gotas caindo da ponta do cutelo e o pingo no chão
		for k in [V(0, 2), V(0, 3), V(0, 7), V(-1, 12)]:
			fx(im, int(_drip.x + k.x), int(_drip.y + k.y), "r2" if k.y < 4 else "r1")
		for k in [V(-1, 0), V(0, 0), V(1, 0), V(2, 0)]:
			fx(im, int(_drip.x + k.x), int(PIV.y), "r1")
	out["sig"] = im
	P.skip_head = false
	return out

# ================================================================================================ O DA LAGOA
## Cabeça (perfil para a direita, levemente inclinada no rig): cabelo ralo e molhado grudado (H/h) com falhas de pele
## (S/s), orelha (E), alça de lona da máscara (T) e a MÁSCARA DE PROTEÇÃO DE ESMERIL branca e velha: casco de frente
## RETA e quadrada (W/w/m), queixeira saltada para a frente, VISOR DE FRESTA horizontal (V), uma fileira curta de
## furinhos só na boca (o) e a rachadura atravessando (k). Nada de máscara de goleiro (sem rosto moldado, sem furos
## espalhados, sem triângulos). 16x18, âncora (8,10).
const HEAD_L := [
	"....hHHhH.......",
	"..hHHHhHHHh.....",
	".HHhHHHHHHmmmm..",
	".HhHHsHHHmwWWWm.",
	"HHHHSsHHTmwWWWWm",
	"HhHSssTTTmwWkWWW",
	"HHSSsssETmVVVVVV",
	"hHSssEEETmVVVVVV",
	"HHSsssEsTmwWWkWW",
	".HSSsssTTmwWWWkW",
	".hSSsssTTmwWWWWk",
	"..SSsssTTmwWoWoW",
	"..SSSssTTmwwWWWW",
	"...SSssTTmwwWWWW",
	"...SSSsTmmwwwWWW",
	"....SSSsTmmwwwww",
	".....SSSTmmmmmm.",
	"......SSS.......",
]
const HEAD_L_LEG := {"H": "d1", "h": "d2", "S": "st0", "s": "st1", "E": "st2", "T": "br0", "W": "white", "w": "cream",
	"m": "g3", "k": "g1", "V": "ink", "o": "d2", "R": "r1", "r": "r2", "Q": "r0", "G": "gr1"}
const L_ANCHOR := Vector2i(8, 10)
const L_BLOOD_A := [[14, 3, "G"], [15, 14, "G"], [12, 15, "Q"], [13, 2, "Q"]]
const L_BLOOD_B := [[13, 4, "R"], [15, 5, "r"], [14, 9, "R"], [12, 10, "R"], [15, 11, "r"], [11, 13, "R"], [14, 13, "R"],
	[13, 14, "r"], [15, 6, "R"], [12, 4, "R"], [14, 15, "R"]]

func build_l() -> Dictionary:
	var s := 1.18
	var o := {"lu": 12.5 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["st0", "st1", "st2"],
		"top": "tshirt", "sleeve_long": true, "shirt": ["br0", "br1", "br2"], "trim": "br0",
		"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "pants_add": 1.0,
		"shoes": ["d1", "d2", "g0", "g1", "ink"], "shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "plain", "glove_ramp": ["st0", "st1", "st2"],
		"shoulder": 1.55, "hip_w": 1.2, "belly": 2.5, "arm_r": [4.6, 3.8, 4.0, 3.0], "leg_r": [5.6, 4.4, 4.0, 2.8]}
	return P.build(o)

func l_hooks(p: Dictionary, lvl: String, facao := false) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var ang := rad_to_deg(atan2(dn.x, -dn.y))
		# jaqueta de trabalho: zíper, bolso com aba, barra larga; lodo subindo da barra e alga presa
		over_id(P.TORSO, Rect2i(0, 0, FW, FH), func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var sv := q.dot(fr)
			var hv := hsh(x, y, 31.0)
			if t > 0.05 and t < 0.12:
				return "br0" if sv < 0.0 else "br1"            # barra da jaqueta
			if t > 0.12 and t < 0.95 and absf(sv - 4.6) < 0.55:
				return "br0"                                   # zíper
			if t > 0.35 and t < 0.48 and sv > -2.0 and sv < 3.0:
				return "br0" if t > 0.46 else null             # aba do bolso
			if t < 0.5 and t > 0.0 and (0.5 - t) * 1.6 > hv:
				return "gr0" if hv < 0.25 else ("gr1" if hv < 0.32 else null)   # lodo
			return null)
		# gola levantada e encharcada
		blob(35, top + dn * 1.0 + fr * 0.5, 6.0, 3.2, ["br0", "br1", "br2"], ang)
		var hd: Vector2 = ctx.hd
		var rows := head_rows_blood(HEAD_L, L_BLOOD_A if lvl == "A" else L_BLOOD_A + L_BLOOD_B)
		P.pmap(P.HEAD, rows, HEAD_L_LEG, hd, L_ANCHOR, ctx.hrot)
		_hd = hd
	if facao:
		p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
			facao_draw(O + V(18, -56), O + V(22, 0), 76)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_hf = ctx.hf
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		# punho da manga (o "punho" da luva vira manga)
		for gid in [P.NEAR_GLOVE, P.FAR_GLOVE]:
			recolor(gid, {"g3": "br1", "g1": "br0", "g2": "br0", "g0": "br0"})
		# alga e lodo também nas mangas e calça (dither de baixo para cima)
		for id in [P.NEAR_SHIN, P.FAR_SHIN]:
			recolor(id, {"d2": "gr0", "g0": "gr1"}, func(x: int, y: int): return hsh(x, y, 40.0) < 0.35)
		# sangue: respingos na jaqueta (A seco, B vivo), no facão e nas mãos
		var jac := func(x: int, y: int) -> bool:
			var id: int = idat(x, y)
			return (id == P.TORSO or id == P.NEAR_UP or id == P.NEAR_FORE) and cn(P.img.get_pixel(x, y)) in ["br0", "br1", "br2", "gr0", "gr1"]
		var Lc := func(a: float, b: float) -> Vector2: return hip + fr * a - dn * b
		if lvl == "A":
			stains([[Lc.call(6.0, -16.0), 2.6], [Lc.call(2.0, -24.0), 1.8], [Lc.call(8.0, -6.0), 1.6]], "A", jac, 5.0)
		else:
			stains([[Lc.call(6.0, -16.0), 3.6], [Lc.call(2.0, -24.0), 2.8], [Lc.call(8.0, -6.0), 2.6], [Lc.call(0.0, -10.0), 2.2]], "B", jac, 6.0)
		bloody_arm(P.NEAR_FORE, P.NEAR_GLOVE, ctx.elf, ctx.hf, lvl, ["st0", "st1", "st2"])
		if facao:
			for y in P.ch:
				for x in P.cw:
					if idat(x, y) != 76:
						continue
					var k := cn(P.img.get_pixel(x, y))
					if not (k in ["st1", "st2", "st3"]):
						continue
					var hv := hsh(x, y, 50.0)
					var lim := 0.25 if lvl == "A" else 0.5
					if y > 70 and hv < lim:
						P.put(x, y, ("r0" if hv < 0.15 else "br1") if lvl == "A" else ("r1" if hv < 0.35 else "r2"), 76)
	return p

func frames_l(lvl: String) -> Dictionary:
	P.skip_head = true
	var b := build_l()
	var g := l_hooks({"hip": V(0, -43), "top": V(5, -73), "head": V(12, -84), "hrot": 9.0, "toef": V(19, -1), "toeb": V(-8, -1),
		"hf": V(27, -63), "hb": V(20, -67), "pf": V(0.6, 1.0), "pb": V(0.0, 1.0)}, lvl)
	var s := l_hooks({"hip": V(-1, -44), "top": V(1, -74), "head": V(8, -85), "hrot": 12.0, "toef": V(12, -1), "toeb": V(-8, -1),
		"hf": V(18, -56), "hb": V(13, -50), "gkf": "down", "gkb": "side", "pf": V(1.0, 0.4), "pb": V(1.0, 0.6)}, lvl, true)
	var out := {}
	var im: Image = P.fight_frame(b, g, "L%s guard" % lvl, Vector2i(FW, FH), PIV)
	out["head"] = _hd
	pingos(im)
	out["guard"] = im
	var im2: Image = P.fight_frame(b, s, "L%s entrada" % lvl, Vector2i(FW, FH), PIV)
	pingos(im2)
	for k in [V(19, -1), V(20, -2), V(25, -1), V(26, -2), V(17, 0), V(27, 0)]:
		fx(im2, int(PIV.x + k.x), int(PIV.y + k.y), "br1")
	out["sig"] = im2
	P.skip_head = false
	return out

## Água pingando da jaqueta encharcada: gotas azuis abaixo da barra e das mãos.
func pingos(im: Image) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 9:
		var x := rng.randi_range(34, 84)
		var y := rng.randi_range(70, 118)
		if im.get_pixel(x, y).a > 0.5 or im.get_pixel(x, y - 2).a < 0.5:
			continue
		fx(im, x, y, "b2")
		fx(im, x, y + 1, "b3")

# ================================================================================================ momentos (só visual)
func escurecer(im: Image, lit: Callable) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var k: float = lit.call(x, y)
			if k >= 1.0:
				continue
			var n := -2
			if k > 0.0:
				n = 0 if bayer(x, y) < k else -1
			if n != 0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), n))

func champ_at(im: Image, fr: Image, ox: int) -> void:
	sombra(im, ox, 18)
	im.blend_rect(flipped(fr), Rect2i(0, 0, FW, FH), Vector2i(ox - PIV_FLIPX, FLOOR - int(PIV.y)))

func scr(ox: int, p: Vector2) -> Vector2:
	return V(ox - PIV_FLIPX + (FW - 1 - p.x), FLOOR - PIV.y + p.y)

## AÇOUGUEIRO: a luz do telhado apaga; sobra a lâmpada pendurada em cima dele; correntes de câmara fria descem do céu
## com os ganchos vazios balançando; ele aparece MAIS PERTO do vulto; névoa fria no chão e o bafo saindo da viseira.
func momento_k(fr: Dictionary) -> Image:
	var im := ringue("")
	var vx := 104
	var ox := 160
	overlay(im, func():
		for c in [[30, 70, 2], [72, 96, -2], [132, 84, 3], [262, 60, -1], [298, 104, 2]]:
			var x0: int = c[0]
			var y1: int = c[1]
			var sw: int = c[2]
			corrente(V(x0, -4), V(x0 + sw, y1), 0.0, 5, true)
			gancho(V(x0 + sw - 1, y1 + 2), 6, false, true))
	sombra(im, vx, 13)
	im.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(vx - VPIV2.x, FLOOR - VPIV2.y))
	champ_at(im, fr.guard, ox)
	var bulb := V(ox - 2, 52)
	escurecer(im, func(x: int, y: int) -> float:
		var d := V(x, y) - bulb
		var k := 0.0
		if d.length() < 9.0:
			k = 1.0
		if y > bulb.y:
			var hw := 3.0 + (y - bulb.y) * 0.42
			k = maxf(k, clampf((hw - absf(d.x)) / 6.0, 0.0, 1.0))
		return k)
	# fio e lâmpada
	for y in range(0, int(bulb.y) - 2):
		fx(im, int(bulb.x), y, "d2")
	for dd in [V(-1, -1), V(0, -1), V(1, -1)]:
		fx(im, int(bulb.x + dd.x), int(bulb.y + dd.y), "st1")
	for dd in [V(-1, 0), V(0, 0), V(1, 0), V(-1, 1), V(0, 1), V(1, 1), V(0, 2)]:
		fx(im, int(bulb.x + dd.x), int(bulb.y + dd.y), "y2" if dd.y < 2 else "y1")
	fx(im, int(bulb.x), int(bulb.y), "white")
	# névoa fria no chão
	for y in range(146, SH):
		for x in SW:
			var lit := absf(x - bulb.x) < 3.0 + (y - bulb.y) * 0.42
			var dens := 0.22 * (1.0 - absf(y - 163.0) / 18.0)
			if bayer(x + y / 3, y) < dens and hsh(x / 3, y / 2, 70.0) < 0.6:
				fx(im, x, y, "g3" if lit else "d2")
	# bafo saindo da viseira
	var h := scr(ox, fr.head) + V(-10, 1)
	for dd in [V(0, 0), V(-1, -1), V(-2, 0), V(-3, -1), V(-4, -2), V(-2, -2), V(-5, -1)]:
		if hsh(dd.x, dd.y, 1.0) < 0.8:
			fx(im, int(h.x + dd.x), int(h.y + dd.y), "g3" if dd.x > -3 else "g2")
	return im

## O DA LAGOA: a névoa da lagoa sobe pelo telhado, a lua fica vermelha; a placa torta do acampamento abandonado
## aparece encostada na mureta; o facão fica cravado no canto do ringue.
func momento_l(fr: Dictionary) -> Image:
	var im := ringue("")
	var moon := V(214, 44)
	for y in range(10, 80):
		for x in range(180, 250):
			if (V(x + 0.5, y + 0.5) - moon).length() > 31.0:
				continue
			var k := cn(im.get_pixel(x, y))
			var mp := {"cream": "r3", "white": "y2", "g3": "r2"}
			if mp.has(k):
				im.set_pixel(x, y, L.col(mp[k]))
	# halo vermelho
	for y in range(0, 100):
		for x in range(160, 270):
			var dm := (V(x, y) - moon).length()
			if dm > 30.5 and dm < 40.0 and (dm - 30.0) / 10.0 < bayer(x, y) * 0.8 and cn(im.get_pixel(x, y)) in ["b1", "b2", "b0", "d1"]:
				im.set_pixel(x, y, L.col("r0"))
	# placa do acampamento (madeira, torta, letras desbotadas), encostada na mureta à esquerda
	overlay(im, func():
		for px in [V(10, 124), V(66, 129)]:
			for y in range(int(px.y), 146):
				P.put(int(px.x), y, "br1", 3)
				P.put(int(px.x) + 1, y, "br0", 3)
		for y in range(108, 132):
			for x in range(2, 78):
				var yy := y - (x - 2) * 0.07
				if yy < 110 or yy > 126:
					continue
				var c = "br2" if int(yy) % 5 != 0 else "br1"
				if hsh(x, y, 90.0) < 0.08:
					c = "gr1"
				P.put(x, y, c, 4))
	L.text(im, "ACAMPAMENTO", 8, 113, "cream", 1, "br0")
	L.text(im, "LAGOA FUNDA", 10, 121, "g3", 1, "br0")
	overlay(im, func(): facao_draw(V(292, 118), V(296, 168), 60))
	var vx := 124
	var ox := 198
	sombra(im, vx, 13)
	im.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(vx - VPIV2.x, FLOOR - VPIV2.y))
	champ_at(im, fr.guard, ox)
	# névoa da lagoa subindo: densa no chão, rala no alto, passa NA FRENTE dos dois
	for y in range(90, SH):
		var dens := clampf((y - 90.0) / 80.0, 0.0, 1.0) * 0.42
		for x in SW:
			var wv := hsh(int((x + y * 0.6) / 9.0), int(y / 6.0), 77.0)
			if bayer(x, y) < dens * (0.5 + wv):
				fx(im, x, y, "g2" if y > 150 else ("g1" if bayer(x, y) < 0.5 else "b2"))
	return im

# ================================================================================================ prancha
const PERS := [
	{"id": "K", "nome": "O AÇOUGUEIRO", "sub": "(LENDA DA CÂMARA FRIA - ORIGINAL)", "ent": "ENTRADA: ARRASTA O GANCHO",
		"mom": "MOMENTO: A LUZ APAGA, AS CORRENTES DESCEM E ELE ESTÁ MAIS PERTO",
		"pitch": "NINGUÉM SABE DE QUE CÂMARA FRIA ELE SAIU: NÃO FALA, NÃO CORRE, E A LUZ SEMPRE PISCA ANTES DE ELE CHEGAR.",
		"linhas": ["GRANDALHÃO DE OMBROS ENORMES, CABEÇA AFUNDADA ENTRE OS OMBROS. ROSTO ESCOLHIDO: TOUCA DE REDE DE FRIGORÍFICO + VISEIRA",
			"DE PLÁSTICO DE CÂMARA FRIA EMBAÇADA (SÓ SE VÊ A MANCHA DO OLHO, UM PONTO DE BRILHO E A BOCA). AVENTAL BRANCO ATÉ ABAIXO DO",
			"JOELHO, GALOCHA BRANCA DE BORRACHA, CUTELO COM FURO NO CANTO (NA GUARDA FICA ENFIADO NO CORDÃO, ATRÁS; NA ENTRADA VEM",
			"PENDURADO NA MÃO) E A CORRENTE COM GANCHO DE CARNE ARRASTANDO NO CHÃO. LUTA DE MÃO LIMPA; O CUTELO É SÓ CENA."]},
	{"id": "L", "nome": "O DA LAGOA", "sub": "(HOMENAGEM AO SLASHER DE ACAMPAMENTO - SEM CÓPIA)", "ent": "ENTRADA: CRAVA O FACÃO",
		"mom": "MOMENTO: A NÉVOA DA LAGOA SOBE E A LUA FICA VERMELHA",
		"pitch": "VEIO DO ACAMPAMENTO DA LAGOA FUNDA: NUNCA CORRE, NUNCA FALA E SEMPRE LEVANTA DE NOVO.",
		"linhas": ["A REFERÊNCIA VEM PELO CONTEXTO (ACAMPAMENTO NA BEIRA DA LAGOA, GRANDALHÃO CALADO, CABEÇA INCLINADA, FACÃO VELHO), NÃO",
			"PELA MÁSCARA. MÁSCARA ESCOLHIDA: PROTEÇÃO INDUSTRIAL DE ESMERIL, BRANCA, VELHA E RACHADA - CASCO DE FRENTE RETA E QUADRADA,",
			"QUEIXEIRA SALTADA, VISOR DE FRESTA HORIZONTAL E UMA FILEIRA CURTA DE FURINHOS SÓ NA BOCA (NADA DE ROSTO MOLDADO DE GOLEIRO,",
			"FUROS ESPALHADOS OU TRIÂNGULOS). JAQUETA DE TRABALHO ENCHARCADA COM LODO, PINGANDO ÁGUA. O FACÃO SÓ CRAVA NO CHÃO."]},
]

func prancha(fr: Dictionary) -> Image:
	var W := 1400
	var im: Image = L.blank(W, 2600)
	im.fill(L.col("d1"))
	titulo(im, "8B4 - CAMPEÃO DO RINGUE DA LUA: DOIS VILÕES DE TERROR, CADA UM EM 2 NÍVEIS DE SANGUE", 16, 12, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_ringue_acougueiro.gd). RIG DOS ADVERSÁRIOS, PALETA DE 45, VIRADOS PARA A ESQUERDA COMO NO JOGO. PLACEHOLDER, NADA FOI PARA O JOGO.", 16, 44, "g2", 1)
	var y := 64
	titulo(im, "1. ESCALA EM 3X (GUARDA): VULTO | AÇOUGUEIRO A | AÇOUGUEIRO B | LAGOA A | LAGOA B", 16, y)
	y += 24
	var cut := 16
	var lw := (W - 32) / 3
	var lh := FH - cut
	var line := painel(lw, lh)
	L.R(line, 0, int(PIV.y) + 1 - cut, lw, lh, "d1")
	var gy := int(PIV.y) - cut
	var xs := [48, 138, 228, 318, 408]
	line.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(xs[0] - VPIV2.x, gy - VPIV2.y))
	var keys := ["KA", "KB", "LA", "LB"]
	for i in 4:
		var f := flipped(fr[keys[i]].guard)
		line.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(xs[i + 1] - PIV_FLIPX, gy - int(PIV.y)))
	var l3: Image = P.scaled(line, 3)
	im.blend_rect(l3, Rect2i(Vector2i.ZERO, l3.get_size()), Vector2i(16, y))
	var labs := ["VULTO", "AÇOUG. A", "AÇOUG. B", "LAGOA A", "LAGOA B"]
	for i in 5:
		L.text_center(im, labs[i], 16 + xs[i] * 3, y + l3.get_height() - 22, "white", 2, "ink")
	y += l3.get_height() + 20
	var n := 2
	for pd in PERS:
		var id: String = pd.id
		titulo(im, str(n) + ". " + String(pd.nome), 16, y, 3)
		L.text(im, pd.sub, 16 + L.text_w(str(n) + ". " + String(pd.nome), 3) + 12, y + 8, "g3", 2)
		y += 32
		var cards := [[id + "A", "guard", "A MANCHADO - GUARDA"], [id + "A", "sig", "A - " + String(pd.ent)],
			[id + "B", "guard", "B CHEIO - GUARDA"], [id + "B", "sig", "B - " + String(pd.ent)]]
		var ch := 0
		for i in 4:
			var cd: Array = cards[i]
			var c3 := cartao(fr[cd[0]][cd[1]], 3)
			var x0 := 16 + i * 344
			im.blend_rect(c3, Rect2i(Vector2i.ZERO, c3.get_size()), Vector2i(x0, y))
			var c1 := cartao(fr[cd[0]][cd[1]], 1)
			im.blend_rect(c1, Rect2i(Vector2i.ZERO, c1.get_size()), Vector2i(x0 + 336 - FW - 4, y + c3.get_height() - FH - 4))
			L.text(im, cd[2], x0 + 6, y + 6, "g3", 2, "ink")
			ch = c3.get_height()
		y += ch + 12
		titulo(im, String(pd.mom) + " (2X, A | B)", 16, y, 2, "y2")
		y += 22
		for i in 2:
			var sc: Image = fr[id + ("A" if i == 0 else "B")].mom
			var s2: Image = P.scaled(sc, 2)
			im.blend_rect(s2, Rect2i(Vector2i.ZERO, s2.get_size()), Vector2i(16 + i * 688, y))
			ch = s2.get_height()
		y += ch + 10
		L.text(im, String(pd.pitch), 16, y, "y1", 2, "ink")
		y += 24
		for ln in pd.linhas:
			L.text(im, ln, 16, y, "cream", 1, "ink")
			y += 12
		y += 18
		n += 1
	for ln in ["SANGUE SÓ NO VISUAL DESTES DOIS (EXCEÇÃO PEDIDA PELO DONO): A = SECO E ESCURO, SUJO DE TRABALHO; B = VERMELHO VIVO, RESPINGOS, ESCORRIDOS E MARCA DE MÃO.",
			"A LUTA CONTINUA SEM SANGUE SAINDO DE GOLPE. CUTELO E FACÃO SÃO SÓ CENA (NUNCA ENCOSTAM EM NINGUÉM). O MOMENTO É SÓ VISUAL E NÃO MEXE NA LUTA.",
			"NENHUM DOS DOIS COPIA PERSONAGEM DE FILME: SEM MÁSCARA DE GOLEIRO, SEM MÁSCARA DE PELE, SEM MOTOSSERRA, SEM NOME OU LUGAR DE FILME.",
			"PRECISA DE PIXEL ARTIST HUMANO NA VERSÃO FINAL: MÁSCARA/VISEIRA EM 1X, PANO MOLHADO, NÉVOA E CORRENTES ANIMADAS, ENTRADA QUADRO A QUADRO."]:
		L.text(im, ln, 16, y, "g3", 1, "ink")
		y += 12
	return im.get_region(Rect2i(0, 0, W, y + 12))

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir: String = args[1].replace("\\", "/").trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(out_dir + "ringue_campeao_pecas")
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	for k in L.PAL_HEX:
		NAME[String(L.PAL_HEX[k]).to_lower()] = k
	for pair in [[HEAD_K, 18, "HEAD_K"], [HEAD_L, 16, "HEAD_L"]]:
		for i in (pair[0] as Array).size():
			if (pair[0][i] as String).length() != pair[1]:
				print("AVISO %s linha %d tem %d colunas" % [pair[2], i, (pair[0][i] as String).length()])
	var fr := {}
	for lvl in ["A", "B"]:
		fr["K" + lvl] = frames_k(lvl)
		fr["K" + lvl]["mom"] = momento_k(fr["K" + lvl])
		fr["L" + lvl] = frames_l(lvl)
		fr["L" + lvl]["mom"] = momento_l(fr["L" + lvl])
	prancha(fr).save_png(out_dir + "ringue_terror_amostras.png")
	var nomes := {"K": "acougueiro", "L": "lagoa"}
	var niv := {"A": "a_manchado", "B": "b_cheio"}
	for id in nomes:
		for lvl in niv:
			var d: Dictionary = fr[id + lvl]
			var base: String = out_dir + "ringue_campeao_pecas/ringue_%s_%s_" % [nomes[id], niv[lvl]]
			flipped(d.guard).save_png(base + "guarda.png")
			flipped(d.sig).save_png(base + "entrada.png")
			(d.mom as Image).save_png(base + "momento.png")
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out_dir)
	quit()
