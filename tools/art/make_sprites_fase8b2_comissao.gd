extends SceneTree
## Fase 8b2 (Artista de Personagens): a GENTE da Comissão técnica (gerador elite_staff do Complexo Pico Azul).
## O Diretor de Arte desenhou a "casa" (TV de replay, bancada, maleta, tripé) em make_arte_fase8b2.gd; aqui ficam as duas
## pessoas de uniforme da comissão, no MESMO rig, escala e acabamento dos figurantes e alunos (personagem_lib.gd,
## garage_frame 3/4, quadro de pessoa 48x72, pivô 22,67). Padrão: .claude/skills/padrao-personagem.
##   A = analista de desempenho: colete azul-marinho da comissão por cima da camisa branca de manga comprida, crachá
##       dourado no cordão, prancheta de aço e caneta. 0 anota, 1 anota (a caneta corre), 2 levanta os olhos para a TV,
##       3 aponta a caneta para a TV (o braço sobe com o comprimento de sempre, IK).
##   B = fisio/preparador: agasalho azul-marinho da comissão (zíper, emblema dourado), toalha no ombro, cronômetro.
##       Fica do lado direito, virado para a esquerda (para o lutador). 0 olha o cronômetro, 1 aperta (o cronômetro sobe
##       1 px, o ombro acompanha), 2 levanta o cronômetro e a cabeça (confere a TV), 3 baixa e passa o peso para trás.
## Saída: UMA camada só com as pessoas, no quadro do gerador (64x112, 4 quadros, pés na base y 111), que o
## make_arte_fase8b2.gd põe por cima da bancada (as pessoas ficam NA FRENTE da bancada, que está encostada na parede).
##
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_sprites_fase8b2_comissao.gd -- <repo> <saida>
## Grava <saida>/elite_staff_pessoas.png (camada), <saida>/pessoa_a.png, pessoa_b.png (folhas 48x72 para conferência) e
## <saida>/relatorio.txt. Copiar a camada para <repo>/tools/art/fonte_8b2/elite_staff_pessoas.png (pasta com .gdignore).

const FW := 48
const FH := 72
const PIV := Vector2(22, 67)
const GW := 64
const GH := 112
## Pés de cada pessoa no quadro do gerador (o pivô do gerador é 32,111). B é desenhado virado à direita e espelhado.
const POS_A := Vector2i(14, 110)   # o contorno da sola fica 1 linha abaixo do pivô: sola na linha 111
const POS_B := Vector2i(50, 110)

var L
var P
var report: Array = []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ cabeças 3/4 (dados desenhados à mão)
## Mesmo rosto do HEAD_34 da lib (olho, sobrancelha, boca nos mesmos pixels); só o cabelo muda.
## A: cabelo preso num coque baixo na nuca (2 colunas a mais atrás); T = elástico dourado.
const H34_COQUE_BAIXO := [
	".....HHHHHHH...",
	"...HHHhhhhhHHH.",
	"..HHHhhhhhhhHHH",
	"..HHHHHHHHHHHHs",
	".HHHHHsslllllll",
	"HhhTHHSsbbsslbbl",
	"HhhTHESsesssles.",
	".HHTHEsSssssslll.",
	"...HESssssssss.",
	"...HSsssssssSs.",
	"....SsssmmmSs..",
	".....SSsssss...",
	".......SSSs....",
]
## B: cabeça raspada (cabelo curtinho com a pele aparecendo), barba curta pela "stubble" da lib.
const H34_RASPADO_B := [
	".............",
	"...HHHHHHH...",
	".HHHhHHHhHHH.",
	"HHHHHHHHHHHls",
	"HHHSsslllllll",
	"HHSSsbbsslbbl",
	"HSESsesssles.",
	"HEsSssssslll.",
	".SESssssssss.",
	".SSsssssssSs.",
	"..SsssmmmSs..",
	"...SSsssss...",
	".....SSSs....",
]

func fix_rows(rows: Array) -> Array:
	# todas as linhas com a mesma largura (a pmap lê por coluna)
	var w := 0
	for r in rows:
		w = maxi(w, (r as String).length())
	var out := []
	for r in rows:
		out.append((r as String).rpad(w, "."))
	return out

func build_a(vest: bool) -> Dictionary:
	var rows := fix_rows(H34_COQUE_BAIXO)
	var o := {"head_34": rows, "head_anchor_34": Vector2i(8, 6), "hair": ["ink", "d2"], "brow": "ink",
		"skin": ["sk0", "sk1", "sk2"], "head_legend_extra": {"T": "r1"},
		"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1",
		"shoes": ["d1", "d2", "g0", "g2", "g3"], "glove": "fist", "shoulder": 0.9, "hip_w": 0.98,
		"g_arm_r": [2.2, 1.7, 1.9, 1.4], "g_leg_r": [3.3, 2.5, 2.3, 1.4]}
	if vest:
		o.merge({"top": "tank", "shirt": ["b0", "b1", "b2"], "tank_neck": 0.86}, true)
	else:
		o.merge({"top": "tshirt", "shirt": ["g3", "cream", "white"], "sleeve_long": true, "shirt_detail": "social"}, true)
	var b: Dictionary = P.build(o)
	b["faces_34"] = P._cut_faces(P.HEAD_34, P.FACES_34, rows, 2, 0)
	return b

func build_b() -> Dictionary:
	var o := {"head_34": H34_RASPADO_B, "hair": ["ink", "d2"], "brow": "ink", "skin": ["br0", "sk0", "sk1"], "stubble": "d1",
		"top": "tshirt", "shirt": ["b0", "b1", "b2"], "sleeve_long": true, "shirt_detail": "zip",
		"bottom": "pants", "shorts": ["ink", "b0", "b1"], "band": "b0",
		"shoes": ["g2", "g3", "white", "b2", "g1"], "glove": "fist", "shoulder": 1.0, "hip_w": 0.96, "belly": 1.0,
		"g_arm_r": [2.4, 1.9, 2.1, 1.6], "g_leg_r": [3.4, 2.6, 2.4, 1.5]}
	var b: Dictionary = P.build(o)
	b["faces_34"] = P._cut_faces(P.HEAD_34, P.FACES_34, H34_RASPADO_B, 0, 0)
	return b

# ================================================================ poses (relativas ao pivô, virado à direita)
func gpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -31), "top": V(1, -50), "head": V(1, -57), "sl": V(-7, -47), "sr": V(8, -47),
		"hl": V(-8, -50), "hr": V(10, -51), "el": V(-9, -40), "er": V(10, -40), "toel": V(-1, 0), "toer": V(10, 0)}
	for k in o:
		p[k] = o[k]
	return p

func sem(p: Dictionary, chaves: Array) -> Dictionary:
	for k in chaves:
		p.erase(k)
	return p

## A: a prancheta fica na mão de perto (hl, na frente da barriga, um pouco inclinada para ela); a caneta na mão de trás.
func poses_a() -> Array:
	var base := {"toel": V(-2, 0), "toer": V(9, 0), "kl": V(1, 0), "kr": V(1, 0), "gkl": "up", "gkr": "side"}
	var w0 := gpose({"hip": V(0, -31), "top": V(1.5, -49.5), "head": V(2, -56), "sl": V(-6.5, -46.5), "sr": V(8.5, -46.5),
		"hl": V(-1, -34), "el": V(-8.5, -38.5), "hr": V(5, -37), "er": V(11, -37.5)})
	var w1 := gpose({"hip": V(0, -31), "top": V(1.5, -49.5), "head": V(2, -56), "sl": V(-6.5, -46.5), "sr": V(8.5, -46.5),
		"hl": V(-1, -34), "el": V(-8.5, -38.5), "hr": V(6, -39), "er": V(11, -38)})
	var up := gpose({"hip": V(0, -31), "top": V(1, -50), "head": V(0.5, -57.5), "sl": V(-7, -47), "sr": V(8, -47),
		"hl": V(-1, -35), "el": V(-8.5, -39), "hr": V(8, -40), "er": V(11.5, -38.5)})
	var pt := sem(gpose({"hip": V(0.5, -31), "top": V(2, -50.5), "head": V(1.5, -57.5), "sl": V(-6.5, -47.5), "sr": V(8.5, -48),
		"hl": V(-1, -35), "el": V(-8.5, -39), "hr": V(18, -63), "pr": V(1, 0.3), "gkr": "diag"}), ["er"])
	var out := []
	for p in [w0, w1, up, pt]:
		var q: Dictionary = base.duplicate()
		q.merge(p, true)
		out.append(q)
	return out

## B: cronômetro na mão de trás (hr), que na folha espelhada fica do lado do lutador; a outra mão solta, aberta.
func poses_b() -> Array:
	var base := {"toel": V(-2, 0), "toer": V(10, 0), "kl": V(1, 0), "kr": V(1, 0), "gkl": "down", "stl": "open", "gkr": "up"}
	var b0 := gpose({"hip": V(0, -31), "top": V(1.5, -49.5), "head": V(2, -56), "sl": V(-7, -46.5), "sr": V(8.5, -46.5),
		"hl": V(-9, -31), "el": V(-9.5, -39), "hr": V(6, -41), "er": V(11, -38)})
	var b1 := gpose({"hip": V(0, -31), "top": V(1.5, -49.5), "head": V(2, -56), "sl": V(-7, -46.5), "sr": V(8.5, -47),
		"hl": V(-9, -31), "el": V(-9.5, -39), "hr": V(6, -42), "er": V(11, -38.5)})
	var b2 := gpose({"hip": V(0, -31), "top": V(1, -50.5), "head": V(1, -58), "sl": V(-7, -47.5), "sr": V(8, -47.5),
		"hl": V(-9, -31.5), "el": V(-9.5, -39.5), "hr": V(14, -46), "er": V(12, -39)})
	var b3 := gpose({"hip": V(-1, -30.5), "top": V(0.5, -49.5), "head": V(1, -56.5), "sl": V(-7.5, -46.5), "sr": V(7.5, -46.5),
		"hl": V(-10, -31), "el": V(-10, -39), "hr": V(5, -40), "er": V(10, -38), "toel": V(-3, 0)})
	var out := []
	for p in [b0, b1, b2, b3]:
		var q: Dictionary = base.duplicate()
		q.merge(p, true)
		out.append(q)
	return out

# ================================================================ adereços (ganchos da pose, na ordem certa de profundidade)
## Prancheta de aço (A): presa na mão de perto, por baixo dos dedos; papel branco com 3 linhas e os vistos azuis.
## Caneta (A): sai da mão de trás; no quadro 3 aponta para cima (a TV).
## Cordão do crachá (A): dourado em V do pescoço ao peito; crachá branco com a faixa azul.
func hooks_a(p: Dictionary, frame: int) -> void:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var top: Vector2 = ctx.top
		var tx := int(round(top.x))
		var ty := int(round(top.y))
		# cordão em V + crachá (fica por baixo da prancheta quando ela sobe)
		for k in 4:
			lib.put(tx - 2 + k / 2, ty + 1 + k, "y0", 31)
			lib.put(tx + 3 - k / 2, ty + 1 + k, "y0", 31)
		lib.put(tx, ty + 5, "y0", 31); lib.put(tx + 1, ty + 5, "y0", 31)
		for yy in 3:
			for xx in 3:
				lib.put(tx + xx, ty + 6 + yy, "white" if yy > 0 else "b2", 31)
		# prancheta (aço st2/st1, papel branco), canto de baixo à esquerda na mão
		var h: Vector2 = ctx.hl
		var bx := int(round(h.x)) - 1
		var by := int(round(h.y)) - 8
		for yy in 10:
			for xx in 8:
				var c = "st2"
				if xx >= 1 and xx <= 6 and yy >= 1 and yy <= 8:
					c = "white"
					if yy in [3, 5, 7] and xx >= 3 and xx <= 5:
						c = "g2"
					if yy in [3, 5, 7] and xx == 2:
						c = "b2"
				if xx == 7 or yy == 9:
					c = "st1"
				lib.put(bx + xx, by + yy, c, 35)
		lib.put(bx + 3, by - 1, "st3", 35)
		lib.put(bx + 4, by - 1, "st3", 35)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hr: Vector2 = ctx.hr
		var hx := int(round(hr.x))
		var hy := int(round(hr.y))
		if frame == 3:
			# caneta para cima, na direção da TV
			lib.put(hx + 1, hy - 3, "b1", 74)
			lib.put(hx + 2, hy - 4, "b1", 74)
			lib.put(hx + 2, hy - 5, "white", 74)
		else:
			# caneta descendo da mão até o papel (a ponta encosta na prancheta)
			lib.put(hx - 2, hy + 1, "b1", 74)
			lib.put(hx - 3, hy + 2, "b1", 74)
			lib.put(hx - 3, hy + 3, "ink", 74)

## Toalha branca no pescoço (B) e cronômetro na mão de trás (B), com o cordão dourado subindo para o pescoço.
func hooks_b(p: Dictionary, frame: int) -> void:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var top: Vector2 = ctx.top
		var tx := int(round(top.x))
		var ty := int(round(top.y))
		# emblema dourado do Pico (2 px) no peito, do lado de perto do zíper
		lib.put(tx - 3, ty + 4, "y1", 31)
		lib.put(tx - 2, ty + 4, "y0", 31)
	p["after_left"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# toalha branca no pescoço: dá a volta na nuca e cai pelo peito do lado de perto (a outra ponta fica atrás)
		var top: Vector2 = ctx.top
		var tx := int(round(top.x))
		var ty := int(round(top.y))
		var rows := ["Sls..sS", "Sls..sS", "Sls...S", "Sls....", "lls....", "Sls....", "Sls....", "lls....", "SSS...."]
		var leg := {"l": "white", "s": "cream", "S": "g3"}
		for j in rows.size():
			for i in (rows[j] as String).length():
				var ch: String = rows[j][i]
				if ch != ".":
					lib.put(tx - 4 + i, ty - 1 + j, leg[ch], 64)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hr: Vector2 = ctx.hr
		var top: Vector2 = ctx.top
		var cx := int(round(hr.x))
		var cy := int(round(hr.y)) - 3
		# cordão do cronômetro até o pescoço (só o trecho que sobra fora do corpo aparece por cima)
		var a := Vector2(cx, cy - 2)
		var bpt := Vector2(top.x + 2, top.y + 2)
		var n := int(maxf(absf(a.x - bpt.x), absf(a.y - bpt.y)))
		for k in range(1, n):
			var q := a.lerp(bpt, float(k) / float(n))
			if k % 2 == 0:
				lib.put(int(round(q.x)), int(round(q.y)), "y0", 33)
		# cronômetro (aço, mostrador claro, coroa dourada); no quadro 1 o polegar aperta a coroa
		var dial := [".kkk.", "kwwwk", "kwkwk", "kwwwk", ".kkk."]
		for j in 5:
			for i in 5:
				var ch: String = dial[j][i]
				if ch == ".":
					continue
				lib.put(cx - 2 + i, cy - 2 + j, "st1" if ch == "k" else "white", 75)
		lib.put(cx, cy - 1, "ink", 75)
		lib.put(cx, cy - 3, "y0", 75)
		lib.put(cx, cy - 4 + (1 if frame == 1 else 0), "y1", 75)
		if frame == 1:
			lib.put(cx + 1, cy - 4, "sk1", 76)

# ================================================================ desenho
func skin_set(b: Dictionary) -> Dictionary:
	var s := {}
	for c in (b.skin as Array) + (b.skin_far as Array):
		var col: Color = L.col(c)
		s[col.to_html(false)] = true
		s[L.shade(col, -1).to_html(false)] = true
	return s

## A com colete: desenha a pessoa duas vezes (camisa branca de manga comprida; regata azul-marinho) e junta: onde a
## regata pinta pano, vale o colete; onde ela mostra pele (braços, decote), vale a camisa. Mesma geometria nas duas.
func frame_a(p: Dictionary, i: int) -> Image:
	var shirt_b := build_a(false)
	var vest_b := build_a(true)
	var pa := p.duplicate()
	hooks_a(pa, i)
	var im1: Image = P.garage_frame(shirt_b, pa, "A[%d] camisa" % i, Vector2i(FW, FH), PIV)
	var pv := p.duplicate()
	hooks_a(pv, i)
	var im2: Image = P.garage_frame(vest_b, pv, "A[%d] colete" % i, Vector2i(FW, FH), PIV)
	var sk := skin_set(vest_b)
	var out: Image = im1.duplicate()
	var n := 0
	for y in FH:
		for x in FW:
			var c1 := im1.get_pixel(x, y)
			var c2 := im2.get_pixel(x, y)
			if c1 == c2 or c2.a == 0.0 or c1.a == 0.0:
				continue
			if sk.has(c2.to_html(false)):
				continue
			out.set_pixel(x, y, c2)
			n += 1
	report.append("A[%d]: colete %d px" % [i, n])
	return out

func frame_b(p: Dictionary, i: int) -> Image:
	var b := build_b()
	var q := p.duplicate()
	hooks_b(q, i)
	return P.garage_frame(b, q, "B[%d]" % i, Vector2i(FW, FH), PIV)

## Luz igual à dos alunos (8a2): pernas 1 tom abaixo, emenda de 2 linhas em xadrez no começo da calça.
func luz(im: Image, p: Dictionary) -> void:
	var y_perna := int(round(PIV.y + (p.hip as Vector2).y)) + 7
	for y in range(y_perna, FH):
		for x in FW:
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if y < y_perna + 2 and (x + y) % 2 == 0:
				continue
			im.set_pixel(x, y, L.shade(c, -1))

func paste_person(dst: Image, src: Image, feet: Vector2i, id: String, q: int) -> void:
	var o := feet - Vector2i(PIV)
	for y in FH:
		for x in FW:
			var c := src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var tx := o.x + x
			var ty := o.y + y
			if tx < 0 or ty < 0 or tx >= GW or ty >= GH:
				report.append("AVISO %s[%d]: pixel fora do quadro do gerador (%d,%d)" % [id, q, tx, ty])
				continue
			if tx == 0 or tx == GW - 1:
				report.append("AVISO %s[%d]: pixel na borda do quadro (%d,%d)" % [id, q, tx, ty])
			dst.set_pixel(tx, ty, c)

## Sombra de contato dos pés (o gerador não ganha floor_shadow da sala): elipse baixa, preta translúcida.
func feet_shadow(dst: Image, feet: Vector2i, w: int) -> void:
	for x in range(feet.x - w, feet.x + w + 1):
		for y in [GH - 2, GH - 1]:
			var d := absf(float(x - feet.x)) / float(w)
			if y == GH - 2 and d > 0.7:
				continue
			if x >= 0 and x < GW:
				dst.set_pixel(x, y, Color(L.col("ink"), 0.45 if d < 0.6 else 0.28))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var repo: String = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir: String = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(repo + "tools/art/pixel_lib.gd").new()
	P = load(repo + "tools/art/personagem_lib.gd").new(L)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var pa := poses_a()
	var pb := poses_b()
	var fa := []
	var fb := []
	var layers := []
	for q in 4:
		var a := frame_a(pa[q], q)
		luz(a, pa[q])
		var b := frame_b(pb[q], q)
		luz(b, pb[q])
		b.flip_x()
		fa.append(a)
		fb.append(b)
		var lay: Image = L.blank(GW, GH)
		feet_shadow(lay, POS_A + Vector2i(4, 1), 9)
		# B foi espelhado: o pivô fica em FW-1-22 no quadro dele
		var feet_b := POS_B
		feet_shadow(lay, feet_b + Vector2i(-4, 1), 9)
		paste_person(lay, a, POS_A, "A", q)
		var ob := feet_b - Vector2i(FW - 1 - int(PIV.x), int(PIV.y))
		for y in FH:
			for x in FW:
				var c := b.get_pixel(x, y)
				if c.a == 0.0:
					continue
				var tx := ob.x + x
				var ty := ob.y + y
				if tx < 0 or ty < 0 or tx >= GW or ty >= GH:
					report.append("AVISO B[%d]: pixel fora do quadro do gerador (%d,%d)" % [q, tx, ty])
					continue
				lay.set_pixel(tx, ty, c)
		layers.append(lay)
	P.strip(layers).save_png(out_dir + "elite_staff_pessoas.png")
	P.strip(fa).save_png(out_dir + "pessoa_a.png")
	P.strip(fb).save_png(out_dir + "pessoa_b.png")
	var rf := FileAccess.open(out_dir + "relatorio.txt", FileAccess.WRITE)
	for l in P.log_lines:
		rf.store_line(l)
	rf.store_line("---- conferência")
	for l in report:
		rf.store_line(l)
	rf.close()
	for l in P.log_lines + report:
		if (l as String).begins_with("AVISO"):
			print(l)
	print("ok 8b2 comissão: 2 pessoas, 4 quadros")
	quit()
