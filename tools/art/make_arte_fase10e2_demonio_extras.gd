extends SceneTree
## Fase 10e2 (Artista de Personagens): o que faltava, além da folha aprovada, para a regra do DONO DO TORNEIO ler na hora
## (design fase10e2-design.md §12.3, §3.9, §3.10 e §6). A folha aprovada NÃO muda: aqui só entram peças novas.
##
## Grava (1x, só as 45 cores, sem alfa parcial, sem modulate):
##   assets/sprites/chave_mundial/secreto/fx_signal_holster.png  3 quadros 24x24: a mão aberta sobre o coldre + a espora (sinal da fase 1)
##   assets/sprites/chave_mundial/secreto/fx_signal_ember.png    3 quadros 24x24: a mão de brasa aberta (sinal da fase 2)
##   assets/sprites/chave_mundial/secreto/fx_signal_lantern.png  3 quadros 24x24: a lanterna do Vigia acesa (o mesmo sinal, regra R1)
##   assets/sprites/chave_mundial/hangar/arena_hangar_sunset.png  640x360 parada: o sol baixo da porta na lona + poeira parada
##   assets/sprites/chave_mundial/hangar/arena_hangar_ember.png   640x360 parada: a mesma luz em brasa (depois da troca)
##   assets/sprites/chave_mundial/secreto/secret_wanted_poster.png   o cartaz PROCURA-SE (janela para o retrato do discípulo em 2x)
##   assets/sprites/chave_mundial/secreto/secret_wanted_stamp.png    o carimbo RECOMPENSA: PAGA (2 quadros: moldura vazia / com o texto)
##   assets/sprites/chave_mundial/secreto/secret_ficha_verso.png     o verso da ficha de inscrição (papel virado, área da letra miúda)
##   assets/sprites/chave_mundial/trophy_dono.png / trophy_dono_rare.png   44x30, pivô (22,29): o relicário apagado / com a luz dourada
##   tools/art/fase10e2_dono_extras.json   registro (arquivo, quadro, pivô, âncoras, notas) para o UI/UX copiar no manifest
##   docs/arte/mockups/fase10e2_demonio_extras.png        prancha: sinais (1x e 4x), sinal por cima do pano, sombra x alma, troféus,
##                                                         cartaz, carimbo e verso
##   docs/arte/mockups/fase10e2_demonio_extras_arena.png  o hangar de sempre, com o pôr do sol e com a brasa
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10e2_demonio_extras.gd -- <repo> [<saida>]

const SEC := "assets/sprites/chave_mundial/secreto/"
const HG := "assets/sprites/chave_mundial/hangar/"
const CM := "assets/sprites/chave_mundial/"
const OPP := "assets/sprites/opponents/opp_sec_demonio/opp_sec_demonio_"
const GOLD := ["br1", "br2", "br3", "y0", "y1", "y2"]

var L
var R := ""
var S := ""
var reg := {}

# ================================================================================================ utilidades
func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func bayer(x: int, y: int) -> float:
	return (float(L.BAYER[y & 3][x & 3]) + 0.5) / 16.0

func P(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, L.col(c))

func vazio(im: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or im.get_pixel(x, y).a == 0.0

func cn(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func zoom(im: Image, k: int) -> Image:
	var s: Image = im.duplicate()
	s.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func contorno(im: Image, c := "ink") -> void:
	var marca := []
	for y in im.get_height():
		for x in im.get_width():
			if not vazio(im, x, y):
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not vazio(im, x + d.x, y + d.y):
					marca.append(Vector2i(x, y))
					break
	for p: Vector2i in marca:
		im.set_pixelv(p, L.col(c))

func dseg(p: Vector2, a: Vector2, b: Vector2) -> Array:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return [(p - a - ab * t).length(), t]

## cápsula com raio de ra a rb; c = Callable(x, y, s) -> cor, s = lado (-1 luz em cima/esquerda .. +1 sombra)
func cap(im: Image, a: Vector2, b: Vector2, ra: float, rb: float, cor: Callable) -> void:
	var x0 := int(floor(minf(a.x, b.x) - maxf(ra, rb) - 1))
	var x1 := int(ceil(maxf(a.x, b.x) + maxf(ra, rb) + 1))
	var y0 := int(floor(minf(a.y, b.y) - maxf(ra, rb) - 1))
	var y1 := int(ceil(maxf(a.y, b.y) + maxf(ra, rb) + 1))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := V(x + 0.5, y + 0.5)
			var dt := dseg(p, a, b)
			var r := lerpf(ra, rb, dt[1])
			if dt[0] <= r:
				var q := a.lerp(b, dt[1])
				var s := ((p - q) / maxf(r, 0.5)).dot(V(0.6, 0.8))
				P(im, x, y, cor.call(x, y, s))

func ell(im: Image, c: Vector2, r: Vector2, cor: Callable) -> void:
	for y in range(int(c.y - r.y - 1), int(c.y + r.y + 2)):
		for x in range(int(c.x - r.x - 1), int(c.x + r.x + 2)):
			var d := V((x + 0.5 - c.x) / r.x, (y + 0.5 - c.y) / r.y)
			if d.length() <= 1.0:
				P(im, x, y, cor.call(x, y, d.dot(V(0.6, 0.8))))

func rampa(nomes: Array) -> Callable:
	return func(_x: int, _y: int, s: float) -> String:
		return nomes[clampi(int((1.0 - (s + 1.0) * 0.5) * nomes.size()), 0, nomes.size() - 1)]

func anel(im: Image, c: Vector2, r: float, cor: String, passo: int, fase := 0) -> void:
	var n := int(TAU * r)
	for k in n:
		if (k + fase) % passo != 0:
			continue
		var p := c + Vector2.from_angle(TAU * float(k) / n) * r
		if vazio(im, int(p.x), int(p.y)):
			P(im, int(p.x), int(p.y), cor)

func faisca(im: Image, c: Vector2i, n: int, cor: String, miolo := "white") -> void:
	for k in range(1, n + 1):
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			P(im, c.x + d.x * k, c.y + d.y * k, cor)
	P(im, c.x, c.y, miolo)

func paleta_ok(im: Image, nome: String) -> int:
	var ruins := 0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.a < 1.0 or cn(c) == "":
				ruins += 1
	if ruins > 0:
		print("ERRO paleta/alfa em ", nome, ": ", ruins, " px")
	return ruins

func carrega(rel: String) -> Image:
	var im := Image.load_from_file(R + rel)
	im.convert(Image.FORMAT_RGBA8)
	return im

func quadro(rel: String, k: int, w: int, h: int) -> Image:
	return carrega(rel).get_region(Rect2i(k * w, 0, w, h))

func grava(im: Image, rel: String, e: Dictionary, chave: String) -> void:
	paleta_ok(im, rel)
	DirAccess.make_dir_recursive_absolute((S + rel).get_base_dir())
	im.save_png(S + rel)
	e["file"] = "res://" + rel
	reg[chave] = e
	print("gravado ", rel, " ", im.get_size())

# ================================================================================================ sinais por cima do pano
const FX := 24

## fase 1: a mão de cá aberta, dedos para baixo, pairando sobre a boca do coldre vazio; a espora tilinta embaixo
func fx_holster(k: int) -> Image:
	var im: Image = L.blank(FX, FX)
	var dy := -1 if k == 1 else 0
	# o coldre (couro), boca aberta em cima
	var col: Image = L.blank(FX, FX)
	for y in range(13, 22):
		var t := float(y - 13) / 8.0
		var xa := int(round(lerpf(9.0, 10.5, t)))
		var xb := int(round(lerpf(15.0, 14.0, t)))
		for x in range(xa, xb + 1):
			var c := "br1"
			if x == xa:
				c = "br2"
			elif x >= xb - 1:
				c = "br0"
			P(col, x, y, c)
	for x in range(10, 15):
		P(col, x, 13, "d2")      # a boca: escuro dentro
	P(col, 12, 16, "y0")         # o rebite de latão
	contorno(col)
	blit(im, col, 0, 0)
	# a mão: palma + 4 dedos abertos para baixo + polegar
	var mao: Image = L.blank(FX, FX)
	var pele := rampa(["sk2", "sk1", "sk1", "sk0"])
	ell(mao, V(12, 5.5 + dy), V(4.2, 2.6), pele)
	for f in [[9.4, 6.5, 8.0, 10.5], [11.2, 7.0, 10.6, 11.4], [13.0, 7.0, 13.2, 11.4], [14.6, 6.5, 15.6, 10.6]]:
		cap(mao, V(f[0], f[1] + dy), V(f[2], f[3] + dy), 0.95, 0.8, pele)
	cap(mao, V(15.8, 4.6 + dy), V(18.2, 7.4 + dy), 1.0, 0.8, pele)
	# punho da manga do sobretudo em cima
	cap(mao, V(11.5, 1.6 + dy), V(12.6, 2.6 + dy), 2.2, 2.4, rampa(["br3", "br2", "br1"]))
	contorno(mao)
	blit(im, mao, 0, 0)
	# a borda dourada-couro (o brilho): pinta o contorno de cá da mão com y1 nos quadros 1 e 2
	if k > 0:
		for y in FX:
			for x in FX:
				if cn(im.get_pixel(x, y)) == "ink" and y < 13 + dy and (x + y + k) % 2 == 0:
					P(im, x, y, "y1" if k == 1 else "y0")
	# o halo pontilhado que pulsa
	var rr: float = [8.5, 10.0, 11.2][k]
	anel(im, V(12, 10.5), rr, ["y0", "y1", "y0"][k], 2, k)
	# a espora tilintando (embaixo à esquerda): pisca maior no quadro 1
	faisca(im, Vector2i(4, 19), 2 if k == 1 else 1, "y1" if k == 1 else "st3", "white")
	return im

## fase 2: a mão de brasa aberta, palma para a frente, dedos para cima e abertos, crosta escura com rachaduras quentes
func fx_ember(k: int) -> Image:
	var im: Image = L.blank(FX, FX)
	var mao: Image = L.blank(FX, FX)
	var crosta := rampa(["r1", "r0", "d2", "d2"])
	ell(mao, V(12, 14), V(4.6, 4.0), crosta)
	for f in [[8.6, 12.0, 6.4, 5.4], [10.8, 11.0, 10.0, 3.6], [13.2, 11.0, 13.8, 3.6], [15.2, 12.0, 17.6, 5.6]]:
		cap(mao, V(f[0], f[1]), V(f[2], f[3]), 1.2, 0.85, crosta)
	cap(mao, V(8.4, 15.6), V(5.0, 13.4), 1.2, 0.9, crosta)
	cap(mao, V(12, 18.6), V(12, 21.5), 3.0, 3.2, rampa(["d2", "d2", "d1"]))      # o pulso
	# rachaduras de brasa (desenhadas à mão) e as pontas dos dedos quentes
	for p: Vector2i in [Vector2i(11, 13), Vector2i(12, 14), Vector2i(13, 14), Vector2i(12, 15), Vector2i(10, 16), Vector2i(14, 12),
			Vector2i(10, 9), Vector2i(14, 8), Vector2i(12, 19), Vector2i(11, 20)]:
		P(mao, p.x, p.y, "r2")
	for p: Vector2i in [Vector2i(12, 14), Vector2i(11, 13)]:
		P(mao, p.x, p.y, "y0" if k != 1 else "y2")
	for p: Vector2i in [Vector2i(6, 5), Vector2i(10, 3), Vector2i(14, 3), Vector2i(17, 5), Vector2i(5, 13)]:
		P(mao, p.x, p.y, "r3")
	contorno(mao)
	# o lado de baixo/trás pega o fio de brasa (como o recorte da folha)
	for y in FX:
		for x in FX:
			if cn(mao.get_pixel(x, y)) == "ink" and (vazio(mao, x - 1, y) or vazio(mao, x, y + 1)) and (x + y) % 2 == 0:
				P(mao, x, y, "r1")
	blit(im, mao, 0, 0)
	# o halo laranja pulsando
	var rr: float = [8.8, 10.2, 11.3][k]
	anel(im, V(12, 11.5), rr, ["r2", "r3", "r2"][k], 2, k)
	if k == 1:
		anel(im, V(12, 11.5), rr - 1.4, "r1", 3, 1)
	return im

## o Vigia: a lanterna do cinto acesa (lente para a frente), o facho curto e um pontinho lilás da sombra embaixo
func fx_lantern(k: int) -> Image:
	var im: Image = L.blank(FX, FX)
	var lt: Image = L.blank(FX, FX)
	cap(lt, V(13.5, 11.5), V(19.5, 14.5), 2.4, 2.4, rampa(["y1", "y0", "br2", "br1"]))       # corpo com o grip
	cap(lt, V(10.0, 10.0), V(13.0, 11.5), 4.2, 3.0, rampa(["y2", "y1", "y0", "br2"]))        # cabeça larga
	for t in [15.0, 16.6, 18.2]:
		P(lt, int(t), int(12.0 + (t - 13.5) * 0.5) + 2, "br1")
	contorno(lt)
	blit(im, lt, 0, 0)
	# a lente de frente, acesa
	ell(im, V(8.2, 9.4), V(1.6, 3.4), func(_x: int, _y: int, s: float) -> String: return "white" if s < 0.1 else "y2")
	# o facho curto saindo para a esquerda
	var lg: int = [3, 5, 4][k]
	for i in lg:
		for dy in [-1, 0, 1]:
			if (i + dy + k) % 2 == 0:
				P(im, 5 - i, 9 + dy * (1 + i / 2), "y2" if i < 2 else "y1")
	var rr: float = [8.5, 10.0, 11.0][k]
	anel(im, V(12, 11.5), rr, ["y0", "y1", "y0"][k], 2, k)
	# a sombra do Vigia (lilás) começando no chão: 3 pontos embaixo
	for i in 3 + k:
		P(im, 9 + i * 2, 22, "p1" if i % 2 == 0 else "p2")
	return im

func folha_fx(f: Callable) -> Image:
	var im: Image = L.blank(FX * 3, FX)
	for k in 3:
		blit(im, f.call(k), k * FX, 0)
	return im

# ================================================================================================ camadas da arena
func luz_porta(x: int, y: int) -> bool:
	return Vector2((x - 357.0) / 100.0, (y - 150.0) / 92.0).length() < 1.0 and y < 178

## trapézio de luz que sai da porta e deita na lona, abrindo para a frente; peso 0..1 (miolo = 1)
func facho(x: int, y: int) -> float:
	if y < 168 or y > 342:
		return 0.0
	var t := (float(y) - 168.0) / 174.0
	var cx := lerpf(356.0, 318.0, t)
	var hw := lerpf(40.0, 160.0, t)
	var u := absf(float(x) - cx) / hw
	if u > 1.0:
		return 0.0
	return clampf((1.0 - u) * 1.6, 0.0, 1.0) * lerpf(1.0, 0.55, t)

func camada_arena(brasa: bool) -> Image:
	var bg := carrega(HG + "arena_hangar_bg.png")
	var im: Image = L.blank(640, 360)
	var porta := {"white": "y2", "y2": "y1", "cream": "y1", "y1": "y0", "gr3": "gr2", "gr2": "gr1", "gr1": "gr0", "st3": "br3", "sk2": "y1"}
	var porta_b := {"white": "y0", "y2": "r3", "cream": "r3", "y1": "r2", "y0": "r2", "gr3": "r1", "gr2": "r1", "gr1": "r0", "st3": "r1", "sk2": "r3"}
	var chao := {"st2": "cream", "st3": "cream", "st1": "st3", "d2": "br1", "d1": "br0", "g0": "br1", "g1": "br2", "y2": "y2"}
	var chao_b := {"st2": "r3", "st3": "y0", "st1": "r3", "d2": "r1", "d1": "r0", "g0": "r1", "g1": "r1", "y2": "r3"}
	for y in 360:
		for x in 640:
			var c := cn(bg.get_pixel(x, y))
			if luz_porta(x, y):
				var m: Dictionary = porta_b if brasa else porta
				if m.has(c):
					P(im, x, y, m[c])
				continue
			var w := facho(x, y)
			if w <= 0.0:
				continue
			var mm: Dictionary = chao_b if brasa else chao
			if mm.has(c) and bayer(x, y) < w * (0.3 if not brasa else 0.16):
				P(im, x, y, mm[c])
	# poeira PARADA no chão, dentro do facho: grãos de 1 px e alguns tufos de 2
	var rng := RandomNumberGenerator.new()
	rng.seed = 1022
	for i in 70:
		var y := rng.randi_range(250, 338)
		var x := rng.randi_range(200, 540)
		if facho(x, y) < 0.25:
			continue
		var c2 := ("cream" if i % 3 else "y1") if not brasa else ("y0" if i % 3 else "r3")
		P(im, x, y, c2)
		if i % 5 == 0:
			P(im, x + 1, y, c2)
	return im

# ================================================================================================ papéis
func papel(im: Image, r: Rect2i, seed: int, cor_a := "cream", cor_b := "br3") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var bx := mini(x - r.position.x, r.end.x - 1 - x)
			var by := mini(y - r.position.y, r.end.y - 1 - y)
			var b := mini(bx, by)
			var c := cor_a
			if b < 3 and bayer(x, y) < 0.6 - b * 0.18:
				c = cor_b
			elif bayer(x * 3 + 1, y * 5 + 2) < 0.04:
				c = cor_b
			P(im, x, y, c)
	# bordas roídas (sem serrilha regular)
	for x in range(r.position.x, r.end.x):
		if rng.randf() < 0.18:
			im.set_pixel(x, r.end.y - 1, Color(0, 0, 0, 0))
		if rng.randf() < 0.08:
			im.set_pixel(x, r.position.y, Color(0, 0, 0, 0))

func cartaz() -> Image:
	var W := 112
	var H := 152
	var im: Image = L.blank(W, H)
	papel(im, Rect2i(1, 2, W - 2, H - 3), 51)
	# canto de baixo à direita rasgado e dobrado
	for k in 8:
		for j in 8 - k:
			im.set_pixel(W - 2 - j, H - 2 - k, Color(0, 0, 0, 0))
	for k in 7:
		P(im, W - 9 + k, H - 2 - k, "br2")
	contorno(im)
	# o prego com a ferrugem escorrendo
	faisca(im, Vector2i(W / 2, 4), 0, "st2", "st3")
	P(im, W / 2 - 1, 4, "st1")
	P(im, W / 2 + 1, 4, "st0")
	P(im, W / 2, 5, "st0")
	for k in 4:
		if k % 2 == 0:
			P(im, W / 2 + 1, 6 + k, "br1")
	# faixa do título (vazia: a tela escreve secret_dono_wanted_title): duas réguas de tinta
	for x in range(8, W - 8):
		P(im, x, 9, "br1")
		P(im, x, 28, "br1")
		if x % 2 == 0:
			P(im, x, 10, "br2")
			P(im, x, 27, "br2")
	# a janela do retrato: 68x68 para o retrato 32x32 do discípulo em 2x (área útil 64x64 em (24,34))
	var jx := 22
	var jy := 32
	for y in range(jy, jy + 68):
		for x in range(jx, jx + 68):
			var borda := x == jx or y == jy or x == jx + 67 or y == jy + 67
			var funda := x == jx + 1 or y == jy + 1
			P(im, x, y, "ink" if borda else ("br1" if funda else "br3"))
	# a área de dentro fica br3 (o retrato vem por cima); cantinhos de cola amarelada
	for c: Vector2i in [Vector2i(jx + 2, jy + 2), Vector2i(jx + 65, jy + 2), Vector2i(jx + 2, jy + 65), Vector2i(jx + 65, jy + 65)]:
		P(im, c.x, c.y, "y0")
	# linhas da recompensa escrita à mão (a tela escreve secret_dono_wanted_reward e o dia)
	for ly in [110, 122, 134]:
		for x in range(12, W - 14):
			if bayer(x, ly) < 0.5:
				P(im, x, ly, "br2")
	# o lacre da organização: cera escura com a silhueta do chapéu de aba larga
	var lc := V(W - 20.0, H - 20.0)
	ell(im, lc, V(7.5, 7.0), rampa(["r2", "r1", "r1", "r0"]))
	var chap := ["..###..", ".#####.", "#######"]
	for r in chap.size():
		for i in 7:
			if (chap[r] as String)[i] == "#":
				P(im, int(lc.x) - 3 + i, int(lc.y) - 2 + r, "r0")
	P(im, int(lc.x) - 3, int(lc.y) - 4, "r3")
	return im

func carimbo(com_texto: bool) -> Image:
	var txt := "RECOMPENSA: PAGA"
	var tw: int = L.text_w(txt)
	var W := tw + 14
	var H := 21
	var im: Image = L.blank(W, H)
	for y in H:
		for x in W:
			var fora := x == 0 or y == 0 or x == W - 1 or y == H - 1
			var dentro := x == 2 or y == 2 or x == W - 3 or y == H - 3
			if (fora or dentro) and bayer(x * 2 + 1, y + 3) > 0.12:
				P(im, x, y, "r2" if bayer(x, y) > 0.3 else "r1")
	if com_texto:
		var t: Image = L.blank(W, H)
		L.text(t, txt, 7, 7, "r2")
		for y in H:
			for x in W:
				if t.get_pixel(x, y).a > 0.0:
					P(im, x, y, "r2" if bayer(x, y + 1) > 0.2 else "r1")
	return im

func verso() -> Image:
	var W := 128
	var H := 88
	var im: Image = L.blank(W, H)
	papel(im, Rect2i(1, 1, W - 2, H - 2), 77, "cream", "br3")
	contorno(im)
	# o vinco da dobra no meio
	for y in range(2, H - 2):
		if y % 3 != 0:
			P(im, W / 2, y, "br3")
		P(im, W / 2 + 1, y, "white" if y % 4 == 1 else "cream")
	# a frente aparecendo pelo avesso: linhas e a assinatura espelhadas, bem claras
	for ly in [12, 20, 28]:
		for x in range(10, 56):
			if bayer(x, ly) < 0.35:
				P(im, W - 1 - x, ly, "br3")
	var ass := [Vector2(20, 38), Vector2(26, 34), Vector2(30, 40), Vector2(36, 33), Vector2(41, 39), Vector2(48, 35)]
	for i in ass.size() - 1:
		var a: Vector2 = ass[i]
		var b: Vector2 = ass[i + 1]
		for t in 8:
			var p := a.lerp(b, t / 8.0)
			P(im, W - 1 - int(p.x), int(p.y), "b2")
	# a área da LETRA MIÚDA (a tela escreve secret_ficha_verso por cima): caixa fina com cantinhos
	var bx := 8
	var by := 50
	for x in range(bx, W - bx):
		P(im, x, by, "br2")
		P(im, x, H - 8, "br2")
	for y in range(by, H - 7):
		P(im, bx, y, "br2")
		P(im, W - bx - 1, y, "br2")
	# risquinhos de letra miúda nas bordas da caixa (ilegíveis de propósito: o texto de verdade vem da tela)
	for ly in [by + 4, H - 12]:
		for x in range(bx + 4, W - bx - 4):
			if (x / 3) % 4 != 3 and bayer(x, ly) < 0.55:
				P(im, x, ly, "br3")
	# o mesmo lacre do cartaz, pequeno, no canto
	ell(im, V(W - 16.0, 14.0), V(4.6, 4.2), rampa(["r2", "r1", "r1", "r0"]))
	for i in 5:
		P(im, W - 18 + i, 15, "r0")
	P(im, W - 17, 14, "r0")
	P(im, W - 16, 13, "r0")
	P(im, W - 15, 14, "r0")
	return im

# ================================================================================================ troféus
## o relicário: um medalhão oval de tampa, deitado em diagonal sobre os pinos, com a corrente caindo pelo pedestal
func relicario(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	var c := V(21.0, 12.0)
	var ang := -0.35
	for y in 30:
		for x in 44:
			var p := (V(x + 0.5, y + 0.5) - c).rotated(-ang)
			var e := V(p.x / 9.0, p.y / 7.0).length()
			if e > 1.0:
				continue
			var s := (p / 7.0).dot(V(-0.55, -0.83))
			var v := 0.48 + 0.4 * s
			if e > 0.78:
				v -= 0.16     # o aro
			if e > 0.62 and e < 0.72:
				v += 0.18     # o friso brilhante
			v += (bayer(x, y) - 0.5) * 0.06
			P(im, x, y, GOLD[clampi(int(v * GOLD.size()), 0, GOLD.size() - 1)])
	# a janela (vidro) no meio da tampa
	for y in 30:
		for x in 44:
			var p2 := (V(x + 0.5, y + 0.5) - c).rotated(-ang)
			var e2 := V(p2.x / 4.2, p2.y / 3.2).length()
			if e2 <= 1.0:
				if rare:
					P(im, x, y, "white" if e2 < 0.45 else ("y2" if e2 < 0.8 else "y1"))
				else:
					P(im, x, y, "b0" if p2.y > -0.6 else "st0")
	if not rare:
		P(im, int(c.x) - 2, int(c.y) - 2, "st2")      # reflexo do vidro apagado
	# a dobradiça e a argola em cima (à esquerda)
	var arg := c + V(-9.5, -1.0).rotated(ang)
	ell(im, arg, V(1.6, 1.6), rampa(["y1", "y0", "br2"]))
	im.set_pixel(int(arg.x), int(arg.y), Color(0, 0, 0, 0))
	return im

func trofeu(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	var pino: Image = L.blank(44, 30)
	L.R(pino, 14, 17, 2, 6, "y0")
	L.R(pino, 14, 17, 1, 6, "y1")
	L.R(pino, 29, 13, 2, 10, "y0")
	L.R(pino, 29, 13, 1, 10, "y1")
	contorno(pino)
	blit(im, pino, 0, 0)
	var rl := relicario(rare)
	contorno(rl)
	blit(im, rl, 0, 0)
	# a corrente: da argola, desce pela frente do pedestal em elos alternados
	var pts := [V(11, 11), V(8, 14), V(6, 18), V(6, 22), V(8, 25)]
	var n := 0
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		for t in 4:
			var p := a.lerp(b, t / 4.0)
			P(im, int(p.x), int(p.y), "y1" if n % 2 == 0 else "br1")
			n += 1
	if rare:
		# a luz da alma: halo pontilhado, brilhinhos e um fio dourado curto saindo na HORIZONTAL
		for y in range(1, 23):
			for x in 44:
				var e := Vector2((x - 22.0) / 21.0, (y - 12.0) / 11.0).length()
				if e > 0.88 and e < 1.12 and vazio(im, x, y) and bayer(x, y) < 0.4:
					P(im, x, y, "y0")
		for x in range(32, 40):
			if vazio(im, x, 9 + int(sin(x * 0.8))):
				P(im, x, 9 + int(sin(x * 0.8)), "y2" if x < 36 else "y1")
		for q in [[22, 2], [40, 16], [4, 8]]:
			faisca(im, Vector2i(q[0], q[1]), 1, "y1")
	else:
		P(im, 18, 7, "white")
	return im

# ================================================================================================ pranchas
func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func cena_pano(base: Image, folha: String, q: int, pano_q: int, fx: Image, ancora: Array) -> Image:
	var cen: Image = base.duplicate()
	var fr := quadro(folha, q, 176, 152)
	blit(cen, fr, 360 - 96, 318 - 146)
	var pano := quadro(CM + "pano/sheet_cover_g.png", pano_q, 144, 144)
	blit(cen, pano, 360 - 72, 318 - 138)
	blit(cen, fx, 360 + int(ancora[0]) - FX / 2, 318 + int(ancora[1]) - FX / 2)
	return cen.get_region(Rect2i(250, 150, 200, 180))

func prancha(fxs: Array, tro: Array, cz: Image, st: Array, vs: Image, js: Dictionary) -> Image:
	var W := 900
	var im: Image = L.blank(W, 1060)
	im.fill(L.col("d1"))
	L.text(im, "FASE 10E2 - O DONO DO TORNEIO: O QUE FALTAVA PARA A REGRA LER (A FOLHA APROVADA NAO MUDOU)", 10, 6, "y1")
	# --- 1. sinais
	var y := 22
	txt(im, "1. SINAIS POR CIMA DO PANO (3 QUADROS, 24X24, PIVO NO MEIO = A ANCORA). 1X E 4X", 10, y, "y1")
	y += 12
	var nomes := ["FX_SIGNAL_HOLSTER (FASE 1: MAO NO COLDRE + ESPORA)", "FX_SIGNAL_EMBER (FASE 2: MAO EM BRASA ABERTA)", "FX_SIGNAL_LANTERN (O VIGIA)"]
	for i in 3:
		txt(im, nomes[i], 10 + i * 296, y, "cream")
		var f: Image = fxs[i]
		var cx := 10 + i * 296
		var fundo: Image = L.blank(f.get_width() * 4 + 8, FX * 4 + 8)
		fundo.fill(L.col("b0"))
		blit(fundo, zoom(f, 4), 4, 4)
		blit(im, fundo, cx, y + 12)
		var f1: Image = L.blank(f.get_width() + 4, FX + 4)
		f1.fill(L.col("b0"))
		blit(f1, f, 2, 2)
		blit(im, f1, cx, y + 12 + FX * 4 + 12)
	y += 12 + FX * 4 + 12 + 32
	# --- 2. por cima do pano, no hangar
	txt(im, "2. O PANO EM CIMA DELE: O SINAL POR CIMA, NA ANCORA HAND_FRONT (1X)", 10, y, "y1")
	txt(im, "3. SOMBRA X ALMA: NAO SE CONFUNDEM (1X)", 450, y, "y1")
	y += 12
	var base := carrega("docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	var spr: Dictionary = js.sprites
	var a1: Array = spr["opp_sec_demonio_cacador_heavy"].hands[3].hand_front
	var a2: Array = spr["opp_sec_demonio_soul_grab"].hands[3].hand_front
	var c1 := cena_pano(base, OPP + "cacador_heavy.png", 3, 1, (fxs[0] as Image).get_region(Rect2i(FX, 0, FX, FX)), a1)
	var c2 := cena_pano(base, OPP + "soul_grab.png", 3, 2, (fxs[1] as Image).get_region(Rect2i(FX, 0, FX, FX)), a2)
	blit(im, c1, 10, y)
	blit(im, c2, 220, y)
	txt(im, "FASE 1: COLDRE + ESPORA", 14, y + 182, "y1")
	txt(im, "FASE 2: MAO DE BRASA", 224, y + 182, "r3")
	# --- 3. sombra x alma
	var sx := 450
	var sm: Image = base.duplicate()
	var mestre := "assets/sprites/opponents/opp_sec_mestre/opp_sec_mestre_"
	blit(sm, quadro(mestre + "sombra_hold.png", 0, 220, 156), 360 - 100, 318 - 146)
	blit(sm, quadro(mestre + "heavy.png", 0, 220, 156), 360 - 100, 318 - 146)
	blit(im, sm.get_region(Rect2i(250, 150, 210, 180)), sx, y)
	txt(im, "SOMBRA: LILAS, FRIA, DO CHAO", sx + 4, y + 182, "p2")
	var al: Image = base.duplicate()
	blit(al, quadro(OPP + "soul_grab.png", 9, 176, 152), 360 - 96, 318 - 146)
	var sp: Array = spr["opp_sec_demonio_soul_grab"].soul_point
	var bx := 360 + int(sp[0]) + 4
	var by := 318 + int(sp[1])
	for x in range(293, bx):
		var t := float(x - 293) / maxf(bx - 293, 1)
		var yy := int(round(lerpf(265, by, t) + sin(t * TAU * 1.5)))
		P(al, x, yy, "y2")
		P(al, x, yy + 1, "y1")
	blit(im, al.get_region(Rect2i(230, 150, 220, 180)), sx + 214, y)
	txt(im, "ALMA: DOURADA, QUENTE, HORIZONTAL", sx + 218, y + 182, "y2")
	y += 200
	# --- 4. troféus
	txt(im, "4. TROFEUS (44X30, PIVO 22,29): O RELICARIO APAGADO E O RARO COM A LUZ DOURADA. 1X NO NICHO E 3X", 10, y, "y1")
	y += 12
	for i in 2:
		var ni: Image = L.blank(64, 38)
		ni.fill(L.col("br0"))
		L.R(ni, 1, 1, 62, 36, "d1")
		blit(ni, tro[i], 10, 7)
		blit(im, ni, 10 + i * 230, y)
		blit(im, zoom(tro[i], 3), 80 + i * 230, y)
	var sh: Image = L.blank(4 * 52 + 8, 40)
	sh.fill(L.col("br0"))
	L.R(sh, 1, 1, sh.get_width() - 2, 32, "d2")
	L.R(sh, 0, 33, sh.get_width(), 3, "br2")
	var ord := [carrega(CM + "trophy_cib.png"), carrega(CM + "trophy_mestre.png"), tro[0], tro[1]]
	for i in 4:
		blit(sh, ord[i], 6 + i * 52, 3)
	blit(im, sh, 470, y)
	txt(im, "PRATELEIRA 1X: PRENSA, VIGIA, DONO, DONO RARO", 470, y + 44, "cream")
	y += 30 * 3 + 16
	# --- 5. cartaz, carimbo, verso
	txt(im, "5. CARTAZ PROCURA-SE (112X152; JANELA 68X68 PARA O RETRATO 32X32 EM 2X), CARIMBO E VERSO DA FICHA. 1X E 2X", 10, y, "y1")
	y += 12
	var cz2: Image = cz.duplicate()
	var ret := carrega("assets/sprites/opponents/portrait_opp_sec_demonio.png")
	var rp: Image = L.blank(32, 32)
	for camada in ["body", "top_tee", "head_short", "front"]:
		var arq := "assets/sprites/disciple/portrait_player_disc_%s.png" % camada
		if FileAccess.file_exists(R + arq):
			var ci := carrega(arq)
			blit(rp, ci.get_region(Rect2i(0, 0, 32, 32)), 0, 0)
	blit(cz2, zoom(rp, 2), 24, 34)
	L.text(cz2, "PROCURA-SE", 56 - L.text_w("PROCURA-SE") / 2, 15, "br0")
	L.text(cz2, "VIVO. A ALMA SE", 12, 104, "b1")
	L.text(cz2, "ACERTA NO RINGUE.", 12, 116, "b1")
	var cz3: Image = cz2.duplicate()
	var stp: Image = st[1]
	blit(cz3, stp, 56 - stp.get_width() / 2, 60)
	blit(im, cz, 10, y)
	blit(im, zoom(cz2, 2), 130, y)
	blit(im, zoom(cz3, 2), 362, y)
	blit(im, st[0], 600, y)
	blit(im, st[1], 600, y + 26)
	blit(im, zoom(st[1], 2), 600, y + 52)
	blit(im, vs, 600, y + 104)
	var vs2: Image = vs.duplicate()
	L.text(vs2, "EM CASO DE DERROTA,", 12, 56, "br0")
	L.text(vs2, "A ALMA FICA COM A", 12, 64, "br0")
	L.text(vs2, "ORGANIZACAO.", 12, 72, "br0")
	blit(im, vs2, 740, y + 104)
	txt(im, "VAZIO / COM TEXTO DE TESTE", 600, y + 196, "g3")
	txt(im, "(OS TEXTOS SAO DA TELA)", 600, y + 206, "g3")
	y += 152 * 2 + 10
	return im.get_region(Rect2i(0, 0, W, y))

func prancha_arena(sun: Image, emb: Image) -> Image:
	var base := carrega("docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	var bg := carrega(HG + "arena_hangar_bg.png")
	var im: Image = L.blank(640, 360 * 2 + 24)
	im.fill(L.col("d1"))
	var k := 0
	for lay: Image in [sun, emb]:
		var c: Image = base.duplicate()
		# simula a ordem de camadas: a luz fica por cima do fundo e por baixo da plateia/lutadores
		for y in 360:
			for x in 640:
				if lay.get_pixel(x, y).a > 0.0 and c.get_pixel(x, y) == bg.get_pixel(x, y):
					c.set_pixel(x, y, lay.get_pixel(x, y))
		var fr := quadro(OPP + ("cacador_idle.png" if k == 0 else "idle.png"), 0, 176, 152)
		blit(c, fr, 360 - 96, 318 - 146)
		var pist := carrega(OPP + "pistola.png").get_region(Rect2i(14 * k, 0, 14, 9))
		blit(c, pist, 546, 311)
		blit(im, c, 0, 12 + k * 372)
		txt(im, "ARENA_HANGAR_SUNSET (FASE 1)" if k == 0 else "ARENA_HANGAR_EMBER (DEPOIS DA TROCA)", 4, 2 + k * 372, "y1")
		k += 1
	return im

# ================================================================================================
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	S = R
	if args.size() > 1:
		S = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	reg = {"_sobre": "Fase 10e2 (Artista de Personagens): peças NOVAS do dono do torneio pedidas no design §12.3 (a folha aprovada em fase10e2_dono_sprites.json não mudou; lá só entraram cacador_clinch_punch, clinch_punch, troca_cai_chao, o relicário e as âncoras relic_at). Gerado por tools/art/make_arte_fase10e2_demonio_extras.gd. NÃO registrado no manifest.", "sprites": {}}
	var sp: Dictionary = reg.sprites
	var fxs := [folha_fx(fx_holster), folha_fx(fx_ember), folha_fx(fx_lantern)]
	var nota_fx := " 3 quadros 24x24 em laço (0-1-2-1) a 8 fps enquanto o sinal está ativo e o pano está em cima; pivô (12,12) = o meio, posto na âncora do quadro (signal_over_sheet.anchor). Contorno ink e halo pontilhado: lê por cima do pano claro e do fundo escuro."
	grava(fxs[0], SEC + "fx_signal_holster.png", {"frame_size": [FX, FX], "frames": 3, "fps": 8, "pivot": [12, 12], "anim": {"pulsa": [0, 1, 2, 1]},
		"note": "10e2 §3.10: sinal da FASE 1 por cima do pano: a mão de cá aberta, dedos para baixo, pairando sobre a boca do coldre vazio; a espora tilinta embaixo à esquerda (maior no quadro 1, junto com o som dono_spur). Dourado e couro." + nota_fx}, "fx_signal_holster")
	grava(fxs[1], SEC + "fx_signal_ember.png", {"frame_size": [FX, FX], "frames": 3, "fps": 8, "pivot": [12, 12], "anim": {"pulsa": [0, 1, 2, 1]},
		"note": "10e2 §3.10: sinal da FASE 2 por cima do pano: a mão de brasa ABERTA, dedos para cima, crosta escura com rachaduras quentes; halo laranja (nada de dourado: o dourado é só a alma)." + nota_fx}, "fx_signal_ember")
	grava(fxs[2], SEC + "fx_signal_lantern.png", {"frame_size": [FX, FX], "frames": 3, "fps": 8, "pivot": [12, 12], "anim": {"pulsa": [0, 1, 2, 1]},
		"note": "10e2 §3.10 (regra geral R1): o sinal do VIGIA por cima do pano: a lanterna do cinto acesa, a lente de frente e o facho curto; 3-4 pontinhos lilás embaixo = a sombra começando no chão. Âncora 'lantern' do registro do mestre." + nota_fx}, "fx_signal_lantern")
	var sun := camada_arena(false)
	var emb := camada_arena(true)
	grava(sun, HG + "arena_hangar_sunset.png", {"frame_size": [640, 360], "frames": 1, "fps": 0, "pivot": [0, 0], "pos": [0, 0],
		"note": "10e2 §3.9: camada PARADA da final, só nesta luta: o sol baixo entrando pela porta do hangar (o céu da porta esquenta, as árvores ficam em contraluz), um facho de luz dourada pontilhada deitado na lona e poeira PARADA no chão. Desenhar logo acima do arena_hangar_bg e abaixo do crowd_back, na posição (0,0). Nada se move."}, "arena_hangar_sunset")
	grava(emb, HG + "arena_hangar_ember.png", {"frame_size": [640, 360], "frames": 1, "fps": 0, "pivot": [0, 0], "pos": [0, 0],
		"note": "10e2 §3.9: a MESMA camada em brasa: troca no lugar da sunset uma vez, na troca de fase (junto com a pistola derretendo, 0,5 s). Mesma posição e ordem. Parada."}, "arena_hangar_ember")
	var cz := cartaz()
	grava(cz, SEC + "secret_wanted_poster.png", {"frame_size": [cz.get_width(), cz.get_height()], "frames": 1, "fps": 0, "pivot": [56, 4],
		"portrait_rect": [24, 34, 64, 64], "title_rect": [8, 11, 96, 16], "reward_rect": [12, 102, 84, 38],
		"note": "10e2 §6: o cartaz PROCURA-SE pregado (pivô = o prego). A tela escreve: secret_dono_wanted_title na faixa do título (title_rect), secret_dono_wanted_reward e o dia nas linhas (reward_rect), e desenha o retrato do discípulo (32x32) em 2x em portrait_rect. O lacre de cera com o chapéu é a marca da organização. Fundo de papel envelhecido, sem texto embutido."}, "secret_wanted_poster")
	var st := [carimbo(false), carimbo(true)]
	var stw: int = (st[0] as Image).get_width()
	var sth: int = (st[0] as Image).get_height()
	var stf: Image = L.blank(stw * 2, sth)
	blit(stf, st[0], 0, 0)
	blit(stf, st[1], stw, 0)
	grava(stf, SEC + "secret_wanted_stamp.png", {"frame_size": [stw, sth], "frames": 2, "fps": 0, "pivot": [stw / 2, sth / 2],
		"note": "10e2 §6: o carimbo vermelho sobre o cartaz quando ele é vencido (título secreto). Quadro 1 = com o texto RECOMPENSA: PAGA (tinta falhada); quadro 0 = só a moldura dupla, para a tela escrever outro texto por dentro com a mesma cor (r2). Colar centralizado sobre a janela do retrato (o rosto continua aparecendo nas bordas)."}, "secret_wanted_stamp")
	var vs := verso()
	grava(vs, SEC + "secret_ficha_verso.png", {"frame_size": [vs.get_width(), vs.get_height()], "frames": 1, "fps": 0, "pivot": [64, 44],
		"fine_print_rect": [10, 52, 108, 26],
		"note": "10e2 §6: o VERSO da ficha de inscrição da 10d1: o papel virado, com a frente aparecendo pelo avesso (linhas e a assinatura do discípulo espelhadas, bem claras), o vinco da dobra e o lacre pequeno. A tela escreve secret_ficha_verso (a letra miúda da alma) dentro de fine_print_rect, em fonte pequena e cor escura (br0). Dossiê e vinheta (a juíza vira a ficha)."}, "secret_ficha_verso")
	var tro := [trofeu(false), trofeu(true)]
	grava(tro[0], CM + "trophy_dono.png", {"frame_size": [44, 30], "frames": 1, "fps": 0, "pivot": [22, 29],
		"note": "10e2: troféu do DONO DO TORNEIO (dono_relicario): o RELICÁRIO dourado APAGADO (vidro escuro), deitado sobre os pinos, a corrente caindo pela frente do pedestal. 44x30, pivô (22,29) como os outros."}, "trophy_dono")
	grava(tro[1], CM + "trophy_dono_rare.png", {"frame_size": [44, 30], "frames": 1, "fps": 0, "pivot": [22, 29],
		"note": "10e2: troféu raro (desafio NO SEGUNDO DA ALMA): o relicário com a LUZ DOURADA intacta dentro, halo pontilhado, brilhinhos e um fio dourado curto saindo na horizontal; plaquinha dourada."}, "trophy_dono_rare")
	DirAccess.make_dir_recursive_absolute(S + "tools/art/")
	var fj := FileAccess.open(S + "tools/art/fase10e2_dono_extras.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(reg, "\t", false))
	fj.close()
	var js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R + "tools/art/fase10e2_dono_sprites.json"))
	DirAccess.make_dir_recursive_absolute(S + "docs/arte/mockups/")
	var pr := prancha(fxs, tro, cz, st, vs, js)
	pr.save_png(S + "docs/arte/mockups/fase10e2_demonio_extras.png")
	var pa := prancha_arena(sun, emb)
	pa.save_png(S + "docs/arte/mockups/fase10e2_demonio_extras_arena.png")
	print("ok ", S)
	quit()
