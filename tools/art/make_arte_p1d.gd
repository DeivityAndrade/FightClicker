extends SceneTree
## Polimento 1, parte P1d (Diretor de Arte): ícones dos 12 nós novos (10 desenhos), da loja e da equipe, e o PARCEIRO DE
## SPARRING na sala (gerador gym_sparring, academia e centro). PLACEHOLDER gerado por código, tudo original.
##
## Rodar headless de uma pasta temporária com project.godot vazio (nunca o projeto: não importa nada), APPDATA temporário:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_arte_p1d.gd -- <repo>              (grava)
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_arte_p1d.gd -- <repo> --no-assets  (só prancha)
## Depois: python tools/art/manifest_p1d.py (lê tools/art/p1d_sprites.json, que este script grava).
## Grava:
##   assets/sprites/ui/skill_body_second_wind|career_agent|gar_mutirao|camp_bank|gym_sparring_crew|box_tempo|bjj_mount|
##     mt_spin|ctr_metro|black_cat_lantern.png                      (16x16, nós da árvore; ctr_metro serve aos 3 do Metrônomo)
##   assets/sprites/ui/icon_school_gear.png, icon_megaphone.png       (16x16, LOJA)
##   assets/sprites/ui/icon_gym_sparring.png, icon_crew_upgrade.png, icon_school_class.png   (16x16, EQUIPE)
##   assets/sprites/characters/sparring_1_idle.png, sparring_2_idle.png  (48x72, 4 quadros; mesmo rig/proporção da equipe)
##   docs/arte/mockups/p1d_icones.png (prancha de conferência: ícones 1x e 4x, os parceiros em 1x/3x e na sala)
## Personagens: skill padrao-personagem (personagem_lib.gd, vista 3/4 garage_frame, contorno só na silhueta, IK de 2 ossos
## com comprimento fixo, luz igual à dos alunos da 8a2).

const FW := 48
const FH := 72
const PIV := Vector2(22, 67)
const PARTNERS := ["sparring_1", "sparring_2"]
## Os dois treinam JUNTOS quando os dois estão na sala (1 e 10 unidades): o 1 de frente para a direita, o 2 de frente para a
## esquerda, 28 px adiante. Mesmo fps e mesmo início = os golpes casam (1 bloqueia o direto do 2; o 2 esquiva o jab do 1).
const FACING := {"sparring_1": "direita", "sparring_2": "esquerda"}
const FPS := 5.0
const PAIR_DX := 28
const PAIR_DY := 2
## Pontos na sala (pés = pivô). Conferidos pixel a pixel no fim (CHECKS) contra a academia e o centro cheios.
const POS := {"sparring_1": Vector2i(226, 254), "sparring_2": Vector2i(254, 256)}
const NOTE := {
	"sparring_1": "Parceiro de sparring (1ª pessoa, com 1): capacete e luvas vermelhas, camiseta de aço. 0 guarda, 1 bloqueia (cobre o rosto), 2 jab, 3 passo de volta.",
	"sparring_2": "Parceira de sparring (2ª pessoa, com 10): capacete e luvas azuis, regata ocre, rabo de cavalo. 0 guarda, 1 direto, 2 esquiva (pêndulo), 3 guarda. Treina com o 1 (mesmo fps: o direto dela cai no bloqueio dele, o jab dele passa na esquiva dela).",
}
const ALVO := Rect2i(273, 150, 98, 142)     # zona de clique do alvo (6d2)

var REPO := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var P
var F := {}      # id -> Array[Image]
var META := {}   # id -> {rel, frame_size, frames, fps, pivot}
var CHECKS := []
var report := []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================== util
func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func save_sheet(id: String, rel: String, frames: Array, fps: float, pivot: Vector2i) -> void:
	F[id] = frames
	META[id] = {"rel": rel, "frame_size": [frames[0].get_width(), frames[0].get_height()], "frames": frames.size(),
		"fps": fps, "pivot": [pivot.x, pivot.y]}
	if NO_ASSETS:
		return
	var path := OUT + rel
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	strip(frames).save_png(path)

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

## Contorno 1 px por fora da silhueta, sem crescer a imagem (desenhe com 1 px de margem).
func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

func pmap(img: Image, x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[i]
			if ch != "." and leg.has(ch):
				L.P(img, x + i, y + j, leg[ch])

func scaled(src: Image, k: int) -> Image:
	var r: Image = src.duplicate()
	r.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return r

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

## Algarismos 3x5 (para "x2", "5" nos ícones).
const DIG := {
	"2": ["###", "..#", "###", "#..", "###"],
	"5": ["###", "#..", "###", "..#", "###"],
	"x": ["...", "#.#", ".#.", "#.#", "..."],
	"+": ["...", ".#.", "###", ".#.", "..."],
}

## Texto pequeno com contorno ink em volta (fica legível sobre qualquer coisa do ícone).
func tag(img: Image, s: String, x: int, y: int, c: String) -> void:
	var w := s.length() * 4 - 1
	var t: Image = L.blank(w + 2, 7)
	for i in s.length():
		pmap(t, 1 + i * 4, 1, DIG[s[i]], {"#": c})
	var o := ol_keep(t)
	blend(img, o, x - 1, y - 1)

func ol_keep(src: Image) -> Image:
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < src.get_width() and q.y < src.get_height() and src.get_pixel(q.x, q.y).a > 0.0:
					out.set_pixel(x, y, L.col("ink"))
					break
	return out

# ================================================================== ÍCONES DOS NÓS (16x16)
## Segundo fôlego (FRENESI da Luva Dourada dura mais): a luva dourada de frente (a do evento) soprada por 3 rajadas de vento.
func skill_second_wind() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 2, [
		"..DMMMMD..",
		".MLLLLLLM.",
		"MLHHLLLLLM",
		"MLHLLLLLLMD",
		"MLLLLLLLLMD",
		"MDDDDDDDDMD",
		"MMLLLLLLMMD",
		".DMMMMMMDD.",
		".cwwwwwwwC.",
		".ccccccccC.",
		".CCCCCCCCC.",
	], {"D": "br2", "M": "y0", "L": "y1", "H": "y2", "w": "white", "c": "cream", "C": "g3"})
	var o := ol(im)
	# vento (sem contorno, como as ondas do Grito): 3 rajadas da direita curvando para cima
	for p in [[12, 3], [13, 3], [14, 3], [15, 2], [15, 1], [14, 1]]:
		L.P(o, p[0], p[1], "b3")
	for p in [[13, 6], [14, 6], [15, 6]]:
		L.P(o, p[0], p[1], "white")
	L.P(o, 12, 6, "b3")
	for p in [[12, 9], [13, 9], [14, 9], [15, 10], [15, 11], [14, 12]]:
		L.P(o, p[0], p[1], "b3")
	L.P(o, 12, 3, "white"); L.P(o, 12, 9, "white")
	return o

## Agente (o Patrocínio chega com 1 cinturão a menos): o envelope PROPOSTA (o do centro, creme com fecho dourado) e a
## caneta do contrato, já assinando.
func skill_agent() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 5, [
		"CCCCCCCCCCCC",
		"cGwwwwwwwwGc",
		"cwGwwwwwwGwc",
		"cwwGwwwwGwwc",
		"cwwwGyyGwwwc",
		"cwwwwyYwwwwc",
		"cwwwwwwwwwwc",
		"cccccccccccc",
	], {"C": "g3", "c": "cream", "w": "white", "G": "g3", "y": "y0", "Y": "y1"})
	var o := ol(im)
	# caneta na diagonal, por cima do envelope (contorno próprio)
	var pen: Image = L.blank(16, 16)
	for i in 7:
		L.P(pen, 14 - i, 1 + i, "b2")
		L.P(pen, 14 - i, 2 + i, "b1")
	L.P(pen, 14, 1, "g3"); L.P(pen, 13, 1, "g3")
	L.P(pen, 7, 8, "y1"); L.P(pen, 7, 9, "y0"); L.P(pen, 6, 9, "g2")
	var po := ol_keep(pen)
	blend(o, po, 0, 0)
	return o

## Mutirão (Vizinho e Tio rendem x2): o vizinho de boné virado e o tio de bigode, lado a lado, e o "x2" dourado.
func skill_mutirao() -> Image:
	var im: Image = L.blank(16, 16)
	# tio (atrás, à direita): cabelo grisalho, bigode, camisa social branca
	pmap(im, 7, 4, [
		".GGGG..",
		"GgggggG",
		"gsllllg",
		"Ssells.",
		"Ssssss.",
		".SooS..",
		"..SS...",
		"WWwwwWW",
		"WwwwwwW",
		"WwwwwwW",
		"WwwwwwW",
	], {"G": "g1", "g": "g3", "s": "sk1", "l": "sk2", "S": "sk0", "e": "ink", "o": "g2", "W": "g3", "w": "white"})
	# vizinho (na frente, à esquerda): boné vermelho virado, camiseta verde da equipe
	pmap(im, 1, 5, [
		"RrrrR..",
		"RrrrrrR",
		"Sslllr.",
		"Sselle.",
		"Ssssss.",
		".SssS..",
		"..SS...",
		"GgggggG",
		"Ggggggg",
		"GggggggG",
		"GggggggG",
	], {"R": "r1", "r": "r2", "s": "sk1", "l": "sk2", "S": "sk0", "e": "ink", "G": "gr1", "g": "gr2"})
	var o := ol(im)
	tag(o, "x2", 9, 0, "y1")
	return o

## Banco (começa a campanha com $800): cofrinho de porco com a moeda entrando.
func skill_bank() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 5, [
		"...MMMMMM.....",
		".MMLLHHLLMM.M.",
		"MLLLLLLLLLLMSS",
		"MLLeLLLLLLLLSs",
		"MLLLLLLLLLLLSS",
		"MMLLLLLLLLLMM.",
		".MMMMMMMMMMM..",
		"..DD.DD..DD...",
		"..DD.DD..DD...",
	], {"M": "r2", "L": "r3", "H": "sk2", "e": "ink", "S": "r2", "s": "r1", "D": "r1"})
	# orelha e fenda
	L.P(im, 4, 4, "r2"); L.P(im, 5, 4, "r2"); L.P(im, 4, 5, "r2")
	L.R(im, 6, 5, 4, 1, "r1")
	var o := ol(im)
	# moeda caindo na fenda (contorno próprio)
	var c: Image = L.blank(16, 16)
	pmap(c, 6, 0, [".yy.", "yYYy", "yYyy", ".yy."], {"y": "y0", "Y": "y1"})
	L.P(c, 7, 1, "y2")
	blend(o, ol_keep(c), 0, 0)
	return o

## Turma do sparring (5 Parceiros já estão na academia quando você chega): o capacete vermelho de sparring e o "5".
func skill_sparring_crew() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 2, 1, [
		"...MMMMMM...",
		".MMLLLLHHMM.",
		"MLLLLLLLHHLM",
		"MLLMMMMMMLLM",
		"MLMdddddddML",
		"MLMdsssssdML",
		"MLMdsesesdML",
		"MMMdsssssdMM",
		"DMMdssmssdMD",
		"DDMMdsssdMMD",
		".DDMMMMMMMD.",
		"..DD.KK.DD..",
		".....KK.....",
	], {"M": "r1", "L": "r2", "H": "r3", "D": "r0", "d": "d1", "s": "sk1", "e": "ink", "m": "sk0", "K": "d2"})
	var o := ol(im)
	tag(o, "5", 12, 9, "y1")
	return o

## Ritmo da pera (Boxe): a pera pendurada no estrado, balançando rápido (2 rastros de cada lado) e o tique do ritmo.
func skill_box_tempo() -> Image:
	var im: Image = L.blank(16, 16)
	L.R(im, 2, 1, 12, 2, "br1"); L.R(im, 2, 1, 12, 1, "br2")
	L.R(im, 7, 3, 2, 1, "g2")
	pmap(im, 5, 4, [
		".MMMM.",
		"MLLHLM",
		"MLLLLM",
		"MLLLLM",
		"DMLLMD",
		".DMMD.",
		"..DD..",
	], {"M": "br2", "L": "br3", "H": "y1", "D": "br1"})
	var o := ol(im)
	# rastros do balanço (sem contorno)
	for p in [[3, 6], [2, 7], [2, 8], [3, 9]]:
		L.P(o, p[0], p[1], "y1")
	for p in [[12, 6], [13, 7], [13, 8], [12, 9]]:
		L.P(o, p[0], p[1], "y1")
	for p in [[1, 8], [14, 8]]:
		L.P(o, p[0], p[1], "y0")
	return o

## Montada (Jiu-jitsu, pegada do boneco): o quimono branco de frente (golas cruzadas, faixa azul) e o punho fechado
## agarrando a gola do lado de perto: a pegada.
func skill_bjj_mount() -> Image:
	var im: Image = L.blank(16, 16)
	for y in range(2, 15):
		for x in range(1, 15):
			if y == 2 and (x < 3 or x > 12):
				continue
			var c := "white"
			if x >= 13:
				c = "g3"
			elif x <= 1:
				c = "cream"
			if y >= 12:
				c = "g3" if x >= 12 else "cream"
			L.P(im, x, y, c)
	# V das golas: peito à mostra no meio, gola (faixa creme de 2 px com borda) dos dois lados
	for y in range(2, 11):
		var hw := (10.0 - y) * 0.5
		for x in range(1, 15):
			var d := absf(x + 0.5 - 8.0)
			if d < hw - 0.5:
				L.P(im, x, y, "sk1" if d < hw - 1.5 else "sk0")
			elif d < hw + 1.6:
				L.P(im, x, y, "cream" if x < 8 else "g3")
	# faixa azul com o nó
	L.R(im, 1, 10, 14, 2, "b1"); L.R(im, 1, 10, 14, 1, "b2")
	L.R(im, 7, 10, 2, 3, "b1"); L.P(im, 7, 10, "b2")
	var o := ol(im)
	# punho fechado agarrando a gola da esquerda (contorno próprio)
	var f: Image = L.blank(16, 16)
	pmap(f, 2, 3, [".lll.", "sllll", "SsSsS", "SssSs", ".SSS."], {"s": "sk1", "l": "sk2", "S": "sk0"})
	blend(o, ol_keep(f), 0, 0)
	return o

## Chute rodado (Muay Thai x16): a canela de perfil esticada no alto, o pé apontando, e o rastro de uma volta inteira
## (arco laranja do Muay Thai) passando por baixo dela.
func skill_mt_spin() -> Image:
	var im: Image = L.blank(16, 16)
	# rastro da volta: arco grosso de 7 a 1 hora passando por baixo (laranja por fora, amarelo por dentro)
	for a in range(-20, 200, 3):
		var r := deg_to_rad(float(a))
		L.P(im, int(round(8.0 + cos(r) * 6.2)), int(round(8.5 + sin(r) * 5.2)), "br2")
		L.P(im, int(round(8.0 + cos(r) * 5.2)), int(round(8.5 + sin(r) * 4.3)), "y0")
	# ponta da seta na esquerda, subindo
	pmap(im, 0, 5, ["..A.", ".AAA", "AAAAA"], {"A": "br2"})
	var o := ol(im)
	# canela e pé (contorno próprio), na horizontal em cima do arco, com a faixa vermelha no tornozelo
	var s: Image = L.blank(16, 16)
	pmap(s, 1, 1, [
		"...........ll.",
		"...........sl.",
		"SSssssssllssl.",
		"SSsssssssRRsS.",
		".SSSSSSSSRRSS.",
	], {"s": "sk1", "l": "sk2", "S": "sk0", "R": "r2"})
	blend(o, ol_keep(s), 0, 0)
	return o

## Metrônomo 6-8 (centro): o metrônomo de aço do centro, pêndulo com rastro dos dois lados (mais rápido que o de casa).
func skill_ctr_metro() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 3, 2, [
		"....MM....",
		"...MLLM...",
		"...MLLM...",
		"..MLLLLM..",
		"..MLLLLM..",
		".MLLLLLLM.",
		".MLLLLLLM.",
		"MLLLLLLLLM",
		"MDDDDDDDDM",
		"DDDDDDDDDD",
		"KKKKKKKKKK",
	], {"M": "st1", "L": "st3", "D": "st2", "K": "st0"})
	# visor escuro do pêndulo
	L.R(im, 7, 5, 2, 6, "d1")
	var o := ol(im)
	# pêndulo (haste amarela, peso) e rastros cinza dos dois lados
	L.line(o, 8, 11, 8, 1, "y1")
	L.R(o, 7, 4, 3, 2, "y0"); L.P(o, 7, 4, "y2")
	L.line(o, 8, 11, 4, 2, "g2"); L.line(o, 8, 11, 12, 2, "g2")
	L.P(o, 4, 2, "g3"); L.P(o, 12, 2, "g3")
	return o

## Lanterna (cada noite da Ronda paga $2.000): o lampião aceso na mão do vigia, a moeda e o carimbo do gato.
func skill_lantern() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 3, [
		"..KKK..",
		".K...K.",
		".KKKKK.",
		"BbbbbbB",
		"FyYYYyF",
		"FYWWYyF",
		"FYWYYyF",
		"FyYYyyF",
		"FyyyyyF",
		"BbbbbbB",
		"BBBBBBB",
	], {"K": "g1", "B": "br0", "b": "br1", "F": "br1", "y": "y0", "Y": "y1", "W": "y2"})
	var o := ol(im)
	# brilho em volta (sem contorno)
	for p in [[0, 8], [0, 9], [10, 8], [10, 9], [4, 15]]:
		if o.get_pixel(p[0], p[1]).a == 0.0:
			L.P(o, p[0], p[1], "y0")
	# moeda embaixo à direita
	var c: Image = L.blank(16, 16)
	pmap(c, 10, 10, [".yy.", "yYYy", "yYyy", ".yy."], {"y": "y0", "Y": "y1"})
	L.P(c, 11, 11, "y2")
	blend(o, ol_keep(c), 0, 0)
	# carimbo do gato (o mesmo dos outros nós do Gato Preto), canto de cima à direita
	var bd := cat_badge()
	blend(o, bd, 16 - bd.get_width() + 1, -1)
	return o

## Carimbo do Gato Preto: cópia fiel do badge() de make_arte_ronda.gd (capuz com orelhas e a faixa vermelha).
func cat_badge() -> Image:
	var b: Image = L.blank(10, 8)
	pmap(b, 0, 0, [
		"..........",
		".h......h.",
		".hh....hh.",
		".hhhhhhhh.",
		".bbbbbbbbb",
		".hhhhhhhh.",
		"..hhhhhh..",
		".........."], {"h": "d1", "b": "r2"})
	L.P(b, 2, 3, "d2"); L.P(b, 3, 3, "d2")
	L.P(b, 1, 4, "r3"); L.P(b, 2, 4, "r3")
	return ol_keep(b)

# ================================================================== LOJA (16x16)
## Material da escolinha (+25 Legado no fim): caixa de papelão aberta com luvinhas azuis de criança e um cone.
func icon_school_gear() -> Image:
	var im: Image = L.blank(16, 16)
	# cone amarelo atrás, à direita
	pmap(im, 9, 1, ["..O..", "..O..", ".OoO.", ".WWW.", ".OoO.", "OOooO", "OOooO"], {"O": "y0", "o": "y1", "W": "white"})
	# luvinha azul saindo da caixa, à esquerda
	pmap(im, 2, 2, [".MMMM.", "MLLHLM", "MLLLLMM", "MLLLLMM", "DMMMMD.", ".wwww."], {"M": "b1", "L": "b2", "H": "b3", "D": "b0", "w": "white"})
	# caixa
	pmap(im, 1, 8, [
		"DMMMMMMMMMMMMD",
		"DLLLLLLTTLLLLD",
		"DMMMMMMTTMMMMD",
		"DMMMMMMMMMMMMD",
		"DMMMMMMMMMMMMD",
		"DMMMMMMMMMMMMD",
		"DDDDDDDDDDDDDD",
	], {"D": "br1", "M": "br2", "L": "br3", "T": "cream"})
	return ol(im)

## Megafone (Grito +0,5 s): megafone elétrico branco com a boca vermelha e o gatilho, 3 ondas (o Grito da equipe tem 2).
func icon_megaphone() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 3, [
		"..........RR",
		"........RRrR",
		"..WWWWWRrrrR",
		"GwwwwwwRrrrR",
		"GwwwwwwRrrrR",
		"GWWWWWWRrrrR",
		"..KK....RRrR",
		"..KK......RR",
		"..K.........",
	], {"W": "g3", "w": "white", "G": "g2", "R": "r1", "r": "r2", "K": "d2"})
	var o := ol(im)
	# boca escura por dentro
	L.R(o, 12, 5, 1, 4, "r0")
	# ondas (sem contorno)
	for p in [[14, 6], [14, 7], [14, 8]]:
		L.P(o, p[0], p[1], "y1")
	for p in [[15, 3], [15, 4], [15, 5], [15, 9], [15, 10], [15, 11]]:
		L.P(o, p[0], p[1], "y1")
	L.P(o, 14, 7, "y2")
	return o

# ================================================================== EQUIPE (16x16)
## Reforço (gerador x2): a camisa da equipe com o número 2 e a seta dourada de subida.
func icon_crew_upgrade() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 2, [
		"..MMM..MMM..",
		".MLLLLLLLLM.",
		"MLLLLLLLLLLM",
		"MLLLLLLLLLLM",
		"MMMLLLLLLMMM",
		"..MLLLLLLM..",
		"..MLLLLLLM..",
		"..MLLLLLLM..",
		"..MLLLLLLM..",
		"..MLLLLLLM..",
		"..DDDDDDDD..",
	], {"M": "gr1", "L": "gr2", "D": "gr0"})
	L.R(im, 5, 2, 4, 1, "gr0")   # gola
	pmap(im, 5, 5, ["###", "..#", "###", "#..", "###"], {"#": "white"})
	var o := ol(im)
	# seta dourada de subida, canto de cima à direita
	var a: Image = L.blank(16, 16)
	pmap(a, 11, 0, ["..Y..", ".YYY.", "YYYYY", ".yYy.", ".yYy."], {"Y": "y1", "y": "y0"})
	blend(o, ol_keep(a), 0, 0)
	return o

## Aula na escolinha (+15 Legado no fim): o quadro-negro no cavalete com a luva e a seta de giz.
func icon_school_class() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 1, [
		"FFFFFFFFFFFFFF",
		"FGGGGGGGGGGGGF",
		"FGgggggggggggF",
		"FGgggggggggggF",
		"FGgggggggggggF",
		"FGgggggggggggF",
		"FGgggggggggggF",
		"FGgggggggggggF",
		"FFFFFFFFFFFFFF",
		"..F........F..",
		"..F........F..",
		".FF........FF.",
	], {"F": "br1", "G": "gr0", "g": "gr0"})
	var o := ol(im)
	# giz: 2 linhas de "matéria" à esquerda e um bonequinho dando chute à direita
	L.R(o, 3, 4, 4, 1, "g3"); L.R(o, 3, 6, 3, 1, "g3"); L.R(o, 3, 8, 4, 1, "g2")
	for p in [[10, 3], [11, 3], [10, 4], [11, 4], [10, 5], [10, 6], [9, 5], [8, 6], [11, 5], [12, 4], [10, 7], [9, 8], [11, 7], [12, 7], [13, 6]]:
		L.P(o, p[0], p[1], "white")
	L.R(o, 11, 9, 2, 1, "white")   # o giz na calha
	return o

## Retrato 16x16 do gerador (painel EQUIPE), como o icon_students: recorte de cabeça e ombros do sparring_1 (quadro 0).
func icon_gym_sparring() -> Image:
	var fr: Image = F["sparring_1"][0]
	var u := fr.get_used_rect()
	var top := u.position.y
	var xs := 0
	var nx := 0
	for y in range(top, top + 12):
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.0:
				xs += x
				nx += 1
	var cx := int(round(float(xs) / maxf(nx, 1)))
	return fr.get_region(Rect2i(cx - 8, top - 1, 16, 16))

func make_icons() -> void:
	var D := "ui/"
	var list := [
		["skill_body_second_wind", skill_second_wind()], ["skill_career_agent", skill_agent()],
		["skill_gar_mutirao", skill_mutirao()], ["skill_camp_bank", skill_bank()],
		["skill_gym_sparring_crew", skill_sparring_crew()], ["skill_box_tempo", skill_box_tempo()],
		["skill_bjj_mount", skill_bjj_mount()], ["skill_mt_spin", skill_mt_spin()],
		["skill_ctr_metro", skill_ctr_metro()], ["skill_black_cat_lantern", skill_lantern()],
		["icon_school_gear", icon_school_gear()], ["icon_megaphone", icon_megaphone()],
		["icon_crew_upgrade", icon_crew_upgrade()], ["icon_school_class", icon_school_class()],
		["icon_gym_sparring", icon_gym_sparring()],
	]
	for e in list:
		save_sheet(e[0], D + e[0] + ".png", [e[1]], 0.0, Vector2i.ZERO)

# ================================================================== PARCEIROS DE SPARRING
## Cabeça 3/4 com CAPACETE de sparring aberto (mesmo rosto do HEAD_34 da lib nos mesmos pixels; 1 linha a mais em cima =
## o acolchoado do topo). G/g/k = capacete sombra/base/luz; T = jugular (tira do queixo). Acolchoado da testa cobre a
## testa até a sobrancelha; protetor de bochecha do lado de perto (orelha coberta) e borda fina do lado de longe.
const HG_34 := [
	"...GGGGGGG...",
	".GGggggkkkGG.",
	"GGgggggkkkkgG",
	"Gggggggggkkkg",
	"GggggggggggkG",
	"GgggGGGGGGGGG",
	"GgggsbbsslbbG",
	"GgggSessslesG",
	"GgggSsssslllG",
	".GggSsssssss.",
	".GGTssssssSs.",
	"..TsssmmmSs..",
	"...TTsssss...",
	".....TTTs....",
]
## O mesmo com rabo de cavalo saindo por baixo do capacete, atrás (1 coluna a mais à esquerda).
const HG_34_RABO := [
	"....GGGGGGG...",
	"..GGggggkkkGG.",
	".GGgggggkkkkgG",
	".Gggggggggkkkg",
	".GggggggggggkG",
	".GgggGGGGGGGGG",
	".GgggsbbsslbbG",
	"HGgggSessslesG",
	"hGgggSsssslllG",
	"hHGggSsssssss.",
	".HGGTssssssSs.",
	"...TsssmmmSs..",
	"....TTsssss...",
	"......TTTs....",
]

func build(sid: String) -> Dictionary:
	var o := {}
	var pad := Vector2i(0, 1)
	match sid:
		"sparring_1":   # homem, pele média; capacete e luvas vermelhas; camiseta de aço; calção preto de cós vermelho; tênis branco
			o = {"head_34": HG_34, "head_anchor_34": Vector2i(6, 7), "hair": ["r0", "r1"], "brow": "br0",
				"skin": ["sk0", "sk1", "sk2"], "head_legend_extra": {"G": "r0", "g": "r1", "k": "r2", "T": "d1"},
				"top": "tshirt", "sleeve_t": 0.42, "shirt": ["st0", "st1", "st2"], "shorts": ["ink", "d1", "d2"], "band": "r1",
				"shoes": ["g2", "g3", "white", "d2", "g1"], "glove": "marca", "glove_ramp": ["r0", "r1", "r2"],
				"shoulder": 1.04, "hip_w": 0.96, "g_arm_r": [2.5, 2.0, 2.2, 1.7], "g_leg_r": [3.4, 2.6, 2.4, 1.5]}
		"sparring_2":   # mulher, pele escura, rabo de cavalo; capacete e luvas azuis; regata ocre; calção cinza; tênis azul
			o = {"head_34": HG_34_RABO, "head_anchor_34": Vector2i(7, 7), "hair": ["ink", "d2"], "brow": "ink",
				"skin": ["br0", "sk0", "sk1"], "head_legend_extra": {"G": "b0", "g": "b1", "k": "b2", "T": "d1"},
				"top": "tank", "shirt": ["br3", "y0", "y1"], "shorts": ["d1", "d2", "g0"], "band": "y0",
				"shoes": ["b0", "b1", "b2", "white", "g1"], "glove": "marca", "glove_ramp": ["b0", "b1", "b2"],
				"shoulder": 0.92, "hip_w": 1.0, "g_arm_r": [2.2, 1.7, 1.9, 1.4], "g_leg_r": [3.4, 2.5, 2.3, 1.4]}
			pad = Vector2i(1, 1)
	o["tank_neck"] = 0.86
	var b: Dictionary = P.build(o)
	b["faces_34"] = P._cut_faces(P.HEAD_34, P.FACES_34, b.head_34, pad.x, pad.y)
	return b

func gpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -31), "top": V(1, -50), "head": V(1, -57), "sl": V(-7, -47), "sr": V(8, -47),
		"hl": V(-8, -50), "hr": V(10, -51), "toel": V(-1, 0), "toer": V(10, 0), "kl": V(1, 0), "kr": V(1, 0)}
	for k in o:
		p[k] = o[k]
	return p

func poses(sid: String) -> Array:
	match sid:
		"sparring_1":
			# 0 guarda alta (luvas na altura da bochecha, cotovelos fechados)
			# 1 BLOQUEIO: afunda 1 px e cobre o rosto com as duas luvas (recebe o direto dela)
			# 2 JAB: o quadril gira, o pé de trás sobe na ponta, a luva da frente estica (passa por cima da esquiva dela)
			# 3 volta com um passo curto para trás (pés mais abertos), guarda
			return [
				gpose({"hip": V(-1, -30.5), "top": V(0, -49.5), "head": V(0, -56.5), "sl": V(-8, -46.5), "sr": V(7, -46.5),
					"hl": V(-2, -45), "pl": V(-0.3, 1), "hr": V(8, -46), "pr": V(0.1, 1), "tw": -0.2}),
				gpose({"hip": V(-2, -29.5), "top": V(-1, -48.5), "head": V(-1, -55), "sl": V(-9, -45.5), "sr": V(6, -45.5),
					"hl": V(0, -49), "pl": V(-0.4, 1), "hr": V(7, -51), "pr": V(0.1, 1), "tw": -0.3, "face": "effort",
					"toel": V(-2, 0), "toer": V(9, 0)}),
				gpose({"hip": V(1, -30), "top": V(3, -49), "head": V(4, -55.5), "sl": V(-5, -47), "sr": V(10, -48), "face": "effort",
					"hl": V(0, -46), "pl": V(-0.3, 1), "hr": V(18, -50), "fs": 0.42, "pr": V(0.2, 1), "shoel": "34ball", "tw": 1.0,
					"gkr": "", "ik": "hr"}),
				gpose({"hip": V(-2, -30), "top": V(-1, -49), "head": V(-1, -56), "sl": V(-9, -46), "sr": V(6, -46),
					"hl": V(-3, -44), "pl": V(-0.3, 1), "hr": V(7, -45), "pr": V(0.1, 1), "tw": -0.3, "toel": V(-3, 0), "toer": V(9, 0)}),
			]
		"sparring_2":
			# 0 guarda (luvas no queixo), 1 DIRETO de trás girando o quadril (o pé de trás sobe na ponta),
			# 2 ESQUIVA em pêndulo (afunda e tira a cabeça da linha: o jab dele passa por cima), 3 volta à guarda
			return [
				gpose({"hip": V(0, -30.5), "top": V(1, -49.5), "head": V(1, -56.5), "sl": V(-7, -46.5), "sr": V(8, -46.5),
					"hl": V(-1, -45), "pl": V(-0.3, 1), "hr": V(9, -46), "pr": V(0.1, 1), "toel": V(-2, 0), "toer": V(10, 0)}),
				gpose({"hip": V(2, -30), "top": V(4, -49.5), "head": V(4, -56), "sl": V(1, -47), "sr": V(8, -48.5), "face": "effort", "tw": 1.6,
					"hl": V(17, -48), "pl": V(0, 1), "hr": V(9, -47), "pr": V(0.2, 1), "shoel": "34ball", "gkl": "", "ik": "hl",
					"toel": V(-2, 0), "toer": V(10, 0)}),
				gpose({"hip": V(-1, -28), "top": V(-3, -46), "head": V(-4, -52.5), "sl": V(-11, -43), "sr": V(4, -43.5),
					"hl": V(-4, -41), "pl": V(-0.3, 1), "hr": V(4, -43), "pr": V(0.2, 1), "tw": -0.8, "toel": V(-2, 0), "toer": V(10, 0)}),
				gpose({"hip": V(0, -30), "top": V(1, -49), "head": V(1, -56), "sl": V(-7, -46), "sr": V(8, -46),
					"hl": V(-2, -44), "pl": V(-0.3, 1), "hr": V(8, -45), "pr": V(0.1, 1), "toel": V(-2, 0), "toer": V(10, 0)}),
			]
	return []

## Luz da sala larga (a mesma dos alunos da 8a2): pernas 1 tom abaixo, emenda de 2 linhas em xadrez no fim do calção.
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

## Guarda com luva grande: a mão fica na altura do queixo, quase em cima do ombro, e o IK de 2 ossos jogaria o cotovelo
## para o lado (sem solução "para baixo"). Como nos alunos da 8a2, o cotovelo é dado: o ANTEBRAÇO tem sempre FORE px e
## aponta para um ponto 8 px abaixo do ombro (1,5 px para fora); o braço de cima varia (vem na direção da câmera,
## encurtado). Só o braço que soca (ik) usa o IK da lib (comprimentos fixos dela).
const FORE := 9.5
func elbows(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	for e in [["sl", "hl", "el", -1.0], ["sr", "hr", "er", 1.0]]:
		if q.has(e[2]) or str(q.get("ik", "")) == e[1]:
			continue
		var hand: Vector2 = q[e[1]]
		var alvo: Vector2 = (q[e[0]] as Vector2) + V(1.5 * e[3], 8.0)
		q[e[2]] = hand + (alvo - hand).normalized() * FORE
	q.erase("ik")
	return q

func gen(sid: String) -> Array:
	var b := build(sid)
	var left: bool = FACING[sid] == "esquerda"
	var out := []
	var ps := poses(sid)
	for i in ps.size():
		var p: Dictionary = elbows(ps[i])
		var im: Image = P.garage_frame(b, p, "%s[%d]" % [sid, i], Vector2i(FW, FH), PIV)
		luz(im, p)
		if left:
			im.flip_x()
		for y in FH:
			for x in FW:
				if im.get_pixel(x, y).a > 0.0 and (x == 0 or y == 0 or x == FW - 1 or y == FH - 1):
					report.append("AVISO %s[%d]: pixel na borda do quadro (%d,%d)" % [sid, i, x, y])
		out.append(im)
	return out

func pivot_of(sid: String) -> Vector2i:
	# folha virada para a esquerda: o quadro é espelhado inteiro, então o pivô vai para FW-1-22 = 25 (como o Tio e o Nelson)
	return Vector2i(FW - 1 - int(PIV.x), int(PIV.y)) if FACING[sid] == "esquerda" else Vector2i(PIV)

func make_partners() -> void:
	for sid in PARTNERS:
		save_sheet(sid, "characters/%s_idle.png" % sid, gen(sid), FPS, pivot_of(sid))

# ================================================================== CONFERÊNCIA NA SALA
## Sala cheia (mockups aprovados da 6d2/8a2) e o fundo vazio: o que mudou = ocupado (gente, aparelhos, caixa, HUD, painel).
const ROOMS := [
	["CENTRO CHEIO (BOXE)", "docs/arte/mockups/fase8a2_centro_cheia_boxe.png", "assets/sprites/center/center_bg.png"],
	["CENTRO CHEIO (JIU-JITSU + ENVELOPE)", "docs/arte/mockups/fase8a2_centro_cheia_jiujitsu_envelope.png", "assets/sprites/center/center_bg.png"],
	["ACADEMIA CHEIA (PAINEL FECHADO)", "docs/arte/mockups/fase6d2_layout_academia_fechado_cheia.png", "assets/sprites/gym/gym_bg.png"],
]

func occupied(full: Image, bg: Image) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(640 * 360)
	for y in 360:
		for x in 640:
			if not full.get_pixel(x, y).is_equal_approx(bg.get_pixel(x, y)):
				m[y * 640 + x] = 1
			elif ALVO.has_point(Vector2i(x, y)):
				m[y * 640 + x] = 1
	return m

## Pixels opacos de todos os quadros de uma folha, no ponto pos.
func union_px(sid: String, pos: Vector2i) -> Array:
	var pv: Vector2i = pivot_of(sid)
	var seen := {}
	for fr in F[sid]:
		for y in FH:
			for x in FW:
				if (fr as Image).get_pixel(x, y).a > 0.0:
					seen[Vector2i(pos.x - pv.x + x, pos.y - pv.y + y)] = true
	return seen.keys()

func overlap(m: PackedByteArray, pts: Array) -> int:
	var n := 0
	for q in pts:
		var v: Vector2i = q
		if v.x < 0 or v.y < 0 or v.x >= 640 or v.y >= 360 or m[v.y * 640 + v.x] == 1:
			n += 1
	return n

func compose(full: Image, q: int, n: int) -> Image:
	var im: Image = full.duplicate()
	var sh := load_png(REPO + "assets/sprites/garage/floor_shadow.png")
	for k in n:
		var sid: String = PARTNERS[k]
		var pos: Vector2i = POS[sid]
		blend(im, sh, pos.x - 16, pos.y - 5)
	for k in n:
		var sid: String = PARTNERS[k]
		var pos: Vector2i = POS[sid]
		var pv := pivot_of(sid)
		blend(im, F[sid][q], pos.x - pv.x, pos.y - pv.y)
	return im

func check_rooms() -> Array:
	var shots := []
	for r in ROOMS:
		var full := load_png(REPO + r[1])
		var bg := load_png(REPO + r[2])
		var m := occupied(full, bg)
		var tot := 0
		for sid in PARTNERS:
			var ov := overlap(m, union_px(sid, POS[sid]))
			tot += ov
			CHECKS.append("%s: %s em %s -> %d px sobre algo ocupado (todos os quadros)" % [r[0], sid, str(POS[sid]), ov])
		shots.append([r[0], full])
	# os dois juntos: as luvas podem se encostar (é o sparring), o corpo não
	var a := union_px("sparring_1", POS["sparring_1"])
	var b := union_px("sparring_2", POS["sparring_2"])
	var sb := {}
	for q in b:
		sb[q] = true
	var both := 0
	for q in a:
		if sb.has(q):
			both += 1
	CHECKS.append("parceiro 1 x parceiro 2 (união dos quadros): %d px em comum (as luvas se encontram no meio)" % both)
	return shots

## Procura pontos livres (para registrar alternativas no relatório).
func search_free() -> void:
	var ms := []
	for r in ROOMS:
		ms.append(occupied(load_png(REPO + r[1]), load_png(REPO + r[2])))
	var a0 := union_px("sparring_1", Vector2i(0, 0))
	var b0 := union_px("sparring_2", Vector2i(PAIR_DX, PAIR_DY))
	var found := []
	for y in range(236, 330, 2):
		for x in range(20, 600, 2):
			var ok := true
			for m in ms:
				for pts in [a0, b0]:
					for q in pts:
						var v: Vector2i = (q as Vector2i) + Vector2i(x, y)
						if v.x < 0 or v.y < 36 or v.x >= 640 or v.y >= 330 or m[v.y * 640 + v.x] == 1:
							ok = false
							break
					if not ok:
						break
				if not ok:
					break
			if ok:
				found.append(Vector2i(x, y))
	report.append("pontos livres para a DUPLA (parceiro 1 em x,y; parceira 2 em x+%d,y+%d): %s" % [PAIR_DX, PAIR_DY, str(found.slice(0, 40))])

# ================================================================== PRANCHA
func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func checker(dst: Image, x: int, y: int, w: int, h: int, cell: int) -> void:
	for yy in range(0, h, cell):
		for xx in range(0, w, cell):
			L.R(dst, x + xx, y + yy, mini(cell, w - xx), mini(cell, h - yy), "g1" if ((xx / cell + yy / cell) % 2 == 0) else "g0")

func prancha(shots: Array) -> void:
	var W := 1300
	var H := 2100
	var b: Image = L.blank(W, H)
	L.R(b, 0, 0, W, H, "d1")
	label(b, "P1D - ICONES NOVOS (16X16) EM 1X E 4X, PARCEIROS DE SPARRING (48X72, 4 QUADROS) E A SALA. PLACEHOLDER GERADO POR CODIGO.", 8, 6, "y1")
	var groups := [
		["NOS DA ARVORE", [["skill_body_second_wind", "SEGUNDO FOLEGO"], ["skill_career_agent", "AGENTE"], ["skill_gar_mutirao", "MUTIRAO"],
			["skill_camp_bank", "BANCO"], ["skill_gym_sparring_crew", "TURMA DO SPARRING"], ["skill_box_tempo", "RITMO DA PERA"],
			["skill_bjj_mount", "MONTADA"], ["skill_mt_spin", "CHUTE RODADO"], ["skill_ctr_metro", "METRONOMO 6-8"],
			["skill_black_cat_lantern", "LANTERNA"]]],
		["LOJA", [["icon_school_gear", "MATERIAL ESCOLINHA"], ["icon_megaphone", "MEGAFONE"]]],
		["EQUIPE", [["icon_gym_sparring", "PARCEIRO"], ["icon_crew_upgrade", "REFORCO"], ["icon_school_class", "AULA ESCOLINHA"]]],
	]
	var y := 22
	for g in groups:
		label(b, g[0], 8, y, "cream")
		y += 12
		var x := 8
		for it in g[1]:
			var im: Image = F[it[0]][0]
			L.R(b, x - 2, y - 2, 64 + 4, 64 + 4, "d2")
			blend(b, scaled(im, 4), x, y)
			# 1x em fundo escuro e claro
			L.R(b, x + 72, y, 20, 20, "d2"); blend(b, im, x + 74, y + 2)
			L.R(b, x + 72, y + 24, 20, 20, "g3"); blend(b, im, x + 74, y + 26)
			L.R(b, x + 72, y + 48, 20, 20, "b0"); blend(b, im, x + 74, y + 50)
			label(b, it[1], x, y + 70, "white")
			label(b, it[0], x, y + 80, "g2")
			x += 128
			if x > W - 128 and it != g[1][-1]:
				x = 8
				y += 100
		y += 100
	# ícones novos lado a lado com os vizinhos de hoje (1x, como no painel)
	label(b, "1X NO MEIO DOS ICONES DE HOJE (ARVORE / LOJA / EQUIPE)", 8, y, "cream")
	y += 12
	var row := ["skill_body_heavy_hands", "skill_body_second_wind", "skill_career_purse_2", "skill_career_agent", "skill_crew_regulars",
		"skill_gar_mutirao", "skill_prep_day", "skill_camp_bank", "skill_body_crew", "skill_gym_sparring_crew", "skill_style_boxing",
		"skill_box_tempo", "skill_firm_base", "skill_bjj_mount", "skill_shin_kick", "skill_mt_spin", "skill_home_metronome",
		"skill_ctr_metro", "skill_black_cat_watch", "skill_black_cat_lantern", "icon_crew_click", "icon_megaphone", "icon_glove_l4",
		"icon_school_gear", "icon_neighbor", "icon_uncle", "icon_students", "icon_gym_sparring", "icon_crew_upgrade", "icon_school_class"]
	var rx := 8
	L.R(b, 4, y - 2, row.size() * 20 + 6, 22, "d2")
	for n in row:
		var im: Image = F[n][0] if F.has(n) else load_png(REPO + "assets/sprites/ui/%s.png" % n)
		blend(b, im, rx, y + 1)
		rx += 20
	var big: Image = b.get_region(Rect2i(4, y - 2, row.size() * 20 + 6, 22))
	y += 26
	blend(b, scaled(big, 2), 4, y)
	y += 50
	# parceiros: quadros em 3x sobre xadrez
	label(b, "PARCEIROS 3X (QUADROS 0-3, FPS %d). EM CIMA: PARCEIRO 1 (COM 1). EMBAIXO: PARCEIRA 2 (COM 10). MESMA COLUNA = MESMO INSTANTE." % int(FPS), 8, y, "cream")
	y += 12
	var crop := Rect2i(4, 0, 40, 70)
	for k in 2:
		var sid: String = PARTNERS[k]
		var x := 8
		for q in 4:
			checker(b, x, y, crop.size.x * 3, crop.size.y * 3, 9)
			blend(b, scaled((F[sid][q] as Image).get_region(crop), 3), x, y)
			x += crop.size.x * 3 + 4
		# comparação: aluno e vizinho de hoje, mesma escala
		if k == 0:
			for e in ["student_1_idle", "neighbor_1_idle"]:
				var sh := load_png(REPO + "assets/sprites/characters/%s.png" % e)
				checker(b, x + 10, y, crop.size.x * 3, crop.size.y * 3, 9)
				blend(b, scaled(sh.get_region(Rect2i(0, 0, FW, FH)).get_region(crop), 3), x + 10, y)
				label(b, e.replace("_idle", "").to_upper(), x + 12, y + crop.size.y * 3 + 2, "white")
				x += crop.size.x * 3 + 14
		y += crop.size.y * 3 + 14
	# salas
	label(b, "NA SALA 1X (QUADRO 2: O JAB DELE PASSA NA ESQUIVA DELA) E 2X (QUADRO 1: ELA SOLTA O DIRETO, ELE BLOQUEIA)", 8, y, "cream")
	y += 12
	var sx := 8
	for s in shots.slice(0, 2):
		label(b, s[0], sx, y, "white")
		blit_cropped(b, compose(s[1], 2, 2), sx, y + 10)
		sx += 644
	y += 10 + 360 + 6
	label(b, shots[2][0], 8, y, "white")
	blit_cropped(b, compose(shots[2][1], 2, 2), 8, y + 10)
	var z := scaled(compose(shots[0][1], 1, 2).get_region(Rect2i(176, 170, 120, 100)), 3)
	label(b, "CENTRO 3X, QUADRO 1", 652, y, "white")
	blend(b, z, 652, y + 10)
	y += 10 + 360 + 6
	b.crop(W, mini(y, H))
	b.save_png(MOCK + "p1d_icones.png")

func blit_cropped(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(0, 0, 640, 360), Vector2i(x, y))

# ================================================================== main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	REPO = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = REPO + "assets/sprites/"
	MOCK = REPO + "docs/arte/mockups/"
	L = load(REPO + "tools/art/pixel_lib.gd").new()
	P = load(REPO + "tools/art/personagem_lib.gd").new(L)
	make_partners()
	make_icons()
	var shots := check_rooms()
	if args.has("--search"):
		search_free()
	prancha(shots)
	if not NO_ASSETS:
		var meta := {}
		for id in META:
			var e: Dictionary = META[id].duplicate()
			if id in PARTNERS:
				e["pos"] = [POS[id].x, POS[id].y]
				e["facing"] = FACING[id]
				e["loop"] = true
				e["note"] = NOTE[id]
			meta[id] = e
		var f := FileAccess.open(REPO + "tools/art/p1d_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(meta, "\t", true))
		f.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO") or (l as String).begins_with("sparring"):
			print(l)
	for l in report:
		print(l)
	for l in CHECKS:
		print(l)
	print("p1d: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; prancha em ", MOCK, "p1d_icones.png")
	quit()
