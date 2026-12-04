extends SceneTree
## Fase 8b3 (Artista de Personagens): ENTRADA e TRANSFORMAÇÃO dos dois lutadores do Ringue da Lua, em folha própria
## maior (128x136, pivô 64,130 = entre os pés, na sola; virados para a ESQUERDA como no jogo), e a prancha do elenco.
## Rodar depois do modo "ringue" do make_sprites_elenco.gd (o último quadro da transformação é o idle[0] da luta, colado
## no mesmo pivô: a troca para a folha de luta não pula). Rodar a partir de uma pasta com project.godot vazio:
##   godot --headless --path <tmp_proj> --script <repo>/tools/art/make_sprites_fase8b3.gd -- <out_ringue> <prancha.png>
## Lê <out_ringue>/opponents/... e <out_ringue>/fase8b3_lutadores.json; grava <out_ringue>/opponents/<id>/<id>_entrance.png,
## _transform.png e acrescenta as entradas no fase8b3_lutadores.json (quem registra no manifest é manifest_8b3_lutadores.py).
## Corpo, cabeças, capa e morcegos: ringue_lua_lib.gd (os mesmos da amostra aprovada). Padrão: skill padrao-personagem.
##   opp_ringue_lobo_entrance    2 q. loop 3 fps   Clóvis de crachá, parado, respira (enquanto o letreiro passa)
##   opp_ringue_lobo_transform   8 q. 6 fps        olha a lua -> dor (2, treme) -> a roupa rasga -> cresce e curva -> uiva
##                                                 (peak_frame 5 = uivo/fala) -> curva -> idle da luta
##   opp_ringue_vampiro_entrance 2 q. loop 6 fps   o morcego batendo asa no alto
##   opp_ringue_vampiro_transform 8 q. 8 fps       mergulha -> vira revoada (2) -> envolto na capa -> abre a capa
##                                                 (peak_frame 5 = fala) -> fecha na guarda -> idle da luta

const TW := 128
const TH := 136
const TPIV := Vector2(64, 130)   # no arquivo (virado para a esquerda)
var R := ""
var L
var P
var RL
var OUT := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func sheet(frames: Array) -> Image:
	var w: int = frames[0].get_width()
	var h: int = frames[0].get_height()
	var im: Image = L.blank(w * frames.size(), h)
	for i in frames.size():
		im.blend_rect(frames[i], Rect2i(0, 0, w, h), Vector2i(i * w, 0))
	return im

func frames_of(path: String, fw: int) -> Array:
	var im: Image = P.load_png(path)
	var out := []
	for i in im.get_width() / fw:
		out.append(im.get_region(Rect2i(i * fw, 0, fw, im.get_height())))
	return out

## idle[0] da luta (112x104, pivô 56,98, já virado) colado no quadro grande no mesmo pivô.
func fight_idle_big(oid: String) -> Image:
	var f: Image = frames_of(OUT + "opponents/%s/%s_idle.png" % [oid, oid], 112)[0]
	var im: Image = L.blank(TW, TH)
	im.blend_rect(f, Rect2i(0, 0, 112, 104), Vector2i(int(TPIV.x) - 56, int(TPIV.y) - 98))
	return im

func bbox(im: Image) -> Rect2i:
	var r := Rect2i()
	var first := true
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.5:
				if first:
					r = Rect2i(x, y, 1, 1)
					first = false
				else:
					r = r.expand(Vector2i(x + 1, y + 1)).expand(Vector2i(x, y))
	return r

# ------------------------------------------------------------------------------------------------ lobo
func wolf_pose(d: Dictionary) -> Dictionary:
	var p := {}
	for k in d:
		p[k] = d[k]
	return p

func lobo() -> Dictionary:
	P.skip_head = true
	var sz := Vector2i(TW, TH)
	var pv: Vector2 = RL.PIV
	var bc: Dictionary = RL.build_clovis()
	var HUM := {"hip": V(0, -41), "top": V(2, -69), "head": V(7, -78), "hrot": -8.0, "toef": V(10, -1), "toeb": V(-6, -1),
		"shoeb": "ball", "hf": V(-5, -40), "hb": V(9, -41), "gkf": "down", "gkb": "down", "pf": V(-0.2, 1.0), "pb": V(0.3, 1.0)}
	var hum := func(o: Dictionary, nm: String) -> Image:
		var p := wolf_pose(HUM)
		p.merge(o, true)
		return P.fight_frame(bc, RL.wolf_hooks(p, "humano", 0.0), nm, sz, pv)
	var e0: Image = hum.call({}, "L ent0")
	var e1: Image = hum.call({"top": V(2, -68), "head": V(7, -77), "hf": V(-5, -39), "hb": V(9, -40)}, "L ent1")
	# olha para a lua: a cabeça sobe, as mãos saem dos bolsos (o crachá balança)
	var olha: Image = hum.call({"top": V(1, -69), "head": V(5, -79), "hrot": -22.0, "hf": V(-3, -42), "hb": V(10, -43)}, "L olha")
	var b1: Dictionary = RL.build_wolf(0.15, false)
	b1.glove = "open"
	var T1 := {"hip": V(-2, -35), "top": V(9, -60), "head": V(17, -64), "hrot": 28.0, "toef": V(12, -1), "toeb": V(-9, -1),
		"shoeb": "ball", "hf": V(19, -62), "hb": V(11, -44), "gkf": "up", "gkb": "side", "pf": V(0.2, 1.0), "pb": V(0.0, 1.0)}
	var t1: Image = P.fight_frame(b1, RL.wolf_hooks(wolf_pose(T1), "t1", 0.15), "L t1", sz, pv)
	var T1b := wolf_pose(T1)   # treme: o tronco cai mais 1 px e vai para a frente, a cabeça afunda; os pés não saem
	T1b.merge({"hip": V(-2, -34), "top": V(10, -58), "head": V(18, -62), "hrot": 32.0, "hf": V(20, -60), "hb": V(12, -42)}, true)
	var b1b: Dictionary = RL.build_wolf(0.28, false)
	b1b.glove = "open"
	var t1b: Image = P.fight_frame(b1b, RL.wolf_hooks(T1b, "t1", 0.28), "L t1b", sz, pv)
	var b2: Dictionary = RL.build_wolf(0.45, false, true)
	var t2: Image = P.fight_frame(b2, RL.wolf_hooks({"hip": V(-2, -38), "top": V(5, -67), "head": V(14, -74), "hrot": -12.0,
		"toef": V(13, -1), "toeb": V(-10, -1), "shoeb": "ball", "hf": V(24, -50), "hb": V(-14, -52),
		"pf": V(0.0, 1.0), "pb": V(-0.5, 1.0), "ckf": "side", "ckb": "side:f"}, "t2", 0.45), "L t2", sz, pv)
	var b3: Dictionary = RL.build_wolf(0.75, true)
	b3.sleeve_t = 0.16
	var t3: Image = P.fight_frame(b3, RL.wolf_hooks({"hip": V(-3, -40), "top": V(10, -68), "head": V(24, -70),
		"toef": V(16, -1), "toeb": V(-11, -1), "hf": V(32, -52), "hb": V(-16, -58),
		"pf": V(0.0, 1.0), "pb": V(-0.4, -1.0), "ckf": "side", "ckb": "up:f"}, "t3", 0.75), "L t3", sz, pv)
	var bw: Dictionary = RL.build_wolf(1.0, true)
	var T4 := {"hip": V(-3, -45), "top": V(4, -81), "head": V(13, -91), "toef": V(15, -1), "toeb": V(-8, -1),
		"hf": V(18, -44), "hb": V(-8, -44), "pf": V(0.6, 0.3), "pb": V(-0.8, 0.3), "ckf": "down", "ckb": "down"}
	var t4: Image = P.fight_frame(bw, RL.wolf_hooks(wolf_pose(T4), "t4", 1.0), "L t4", sz, pv)
	# depois do uivo ele CURVA de volta (a guarda da amostra aprovada), meio caminho entre o uivo em pé e o idle da luta
	var t4b: Image = P.fight_frame(bw, RL.wolf_hooks({"hip": V(-5, -43), "top": V(12, -76), "head": V(29, -76),
		"toef": V(16, -1), "toeb": V(-12, -1), "hf": V(29, -38), "hb": V(21, -42),
		"pf": V(0.3, 1.0), "pb": V(0.2, 1.0), "ckf": "down", "ckb": "down"}, "guard", 1.0), "L curva", sz, pv)
	P.skip_head = false
	var fl := func(im: Image) -> Image:
		return RL.flipped(im)
	var tr := [fl.call(olha), fl.call(t1), fl.call(t1b), fl.call(t2), fl.call(t3), fl.call(t4), fl.call(t4b), fight_idle_big("opp_ringue_lobo")]
	return {"entrance": [fl.call(e0), fl.call(e1)], "transform": tr}

# ------------------------------------------------------------------------------------------------ vampiro
func bat_at(im: Image, up: bool, at: Vector2i) -> void:
	var b: Image = RL.bat_img(up)
	im.blend_rect(b, Rect2i(0, 0, b.get_width(), b.get_height()), at)

func vampiro() -> Dictionary:
	var v: Dictionary = RL.frames_vamp()
	var fl := func(im: Image) -> Image:
		return RL.flipped(im)
	# entrada: o morcego no alto, batendo asa (asa em cima / embaixo), 1 px de sobe-desce
	var e0: Image = L.blank(TW, TH)
	bat_at(e0, true, Vector2i(46, 30))
	var e1: Image = L.blank(TW, TH)
	bat_at(e1, false, Vector2i(46, 32))
	# mergulho, revoada (2 tempos), envolto, abre, guarda de capa, idle da luta
	var mer: Image = RL.card_bat("mergulho", v)
	var rev: Image = RL.card_bat("revoada", v)
	var rev2: Image = L.blank(TW, TH)   # a revoada assenta: o corpo aparece meio-a-meio e os morcegos sobem
	var t3: Image = v.t3
	for y in TH:
		for x in TW:
			var c := t3.get_pixel(x, y)
			if c.a > 0.5:
				if RL.bayer(x, y) < 0.5:
					rev2.set_pixel(x, y, c)
				else:
					var eye: bool = RL.cn(c) in ["r2", "r3"]
					rev2.set_pixel(x, y, L.col("r3" if eye else "d1"))
	RL.revoada(rev2, V(60, 50), 24, 22, 16, 41)
	RL.revoada(rev2, V(58, 28), 16, 10, 6, 42, true)
	var env: Image = RL.card_bat("envolto", v)
	var abre: Image = RL.card_bat("abre", v)
	var gua: Image = v.guard
	var tr := [fl.call(mer), fl.call(rev), fl.call(rev2), fl.call(env), fl.call(abre), fl.call(abre_sem(v)), fl.call(gua),
		fight_idle_big("opp_ringue_vampiro")]
	return {"entrance": [fl.call(e0), fl.call(e1)], "transform": tr, "v": v}

## a capa aberta sem os morcegos (os últimos foram embora): o segundo tempo do "abre", para a fala.
func abre_sem(v: Dictionary) -> Image:
	return (v.t4 as Image).duplicate()

# ------------------------------------------------------------------------------------------------ manifest
const INFO := {
	"opp_ringue_lobo": {
		"entrance": {"fps": 3.0, "loop": true, "peak": -1, "note": "Fase 8b3: ENTRADA do Clóvis Barreto (humano, síndico): parado de crachá no cordão azul, mãos para trás, respira (1 px). Toca em loop enquanto o letreiro de entrada passa; depois vem actions.transform."},
		"transform": {"fps": 6.0, "loop": false, "peak": 5, "note": "Fase 8b3: TRANSFORMAÇÃO do Clóvis em lobisomem (só visual, não mexe na luta): 0 olha para a lua; 1-2 a dor (dobra, treme, a pele escurece); 3 a roupa rasga (garras e focinho); 4 cresce e curva; 5 UIVA para a lua (peak_frame 5 = balão 'agora eu estou de folga.' e o som; segurar este quadro enquanto o balão estiver na tela); 6 curva de volta para a guarda; 7 = idle[0] da luta no mesmo pivô (troca para actions.idle sem pulo). Sem sangue: farrapos de pano, dentes e garras creme."}},
	"opp_ringue_vampiro": {
		"entrance": {"fps": 6.0, "loop": true, "peak": -1, "note": "Fase 8b3: ENTRADA do Lúcio Vespertino: o morcego (roxo-escuro, olho vermelho) batendo asa no alto do quadro. Loop enquanto o letreiro passa; depois vem actions.transform. Para cruzar a tela, mover o nó (a folha fica no lugar)."},
		"transform": {"fps": 8.0, "loop": false, "peak": 5, "note": "Fase 8b3: TRANSFORMAÇÃO do Lúcio (só visual): 0 o morcego mergulha no telhado; 1-2 vira revoada e o corpo aparece no meio dela; 3 envolto na capa; 4-5 ABRE a capa como asas (peak_frame 5 = balão 'a noite é longa, mas eu sou pior.'); 6 fecha na guarda; 7 = idle[0] da luta no mesmo pivô. Sem sangue: o vermelho é o forro, a camisa e o olho."}},
}

func entrada(oid: String, kind: String, n: int) -> Dictionary:
	var inf: Dictionary = INFO[oid][kind]
	var e := {"file": "res://assets/sprites/opponents/%s/%s_%s.png" % [oid, oid, kind], "frame_size": [TW, TH], "frames": n,
		"fps": inf.fps, "pivot": [int(TPIV.x), int(TPIV.y)], "loop": inf.loop, "facing": "esquerda", "action": kind,
		"note": str(inf.note) + " Quadro MAIOR que o da luta (128x136): alinhar pelo pivô (64,130) no mesmo ponto do chão do adversário (pos do by_data_id)."}
	if int(inf.peak) >= 0:
		e["peak_frame"] = inf.peak
	return e

# ------------------------------------------------------------------------------------------------ prancha
const BG := "b0"

func label(im: Image, s: String, x: int, y: int, k := 1, c = "g3") -> void:
	L.text(im, s, x, y, c, k, "ink")

func card(fr: Image, k: int) -> Image:
	var w := fr.get_width()
	var h := fr.get_height()
	var bg: Image = L.blank(w, h)
	bg.fill(L.col("b0"))
	var floor_y := 98 if h == 104 else 130
	L.R(bg, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	bg.blend_rect(fr, Rect2i(0, 0, w, h), Vector2i.ZERO)
	return P.scaled(bg, k)

func linha(pr: Image, frames: Array, x: int, y: int, k: int, gap := 3) -> int:
	var cx := x
	for f in frames:
		var c := card(f, k)
		pr.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(cx, y))
		cx += c.get_width() + gap
	return cx

func prancha(path: String, lob: Dictionary, vam: Dictionary) -> void:
	var W := 1880
	var pr: Image = L.blank(W, 3200)
	pr.fill(L.col("d1"))
	RL.titulo(pr, "8B3 - RINGUE DA LUA: O ELENCO COMPLETO (LOBISOMEM E VAMPIRO)", 14, 10, 2)
	label(pr, "GERADO POR CÓDIGO: make_sprites_elenco.gd (modo ringue) + poses_8b3.py + ringue_lua_lib.gd; entrada/transformação: make_sprites_fase8b3.gd. VIRADOS PARA A ESQUERDA COMO NO JOGO.", 14, 32)
	var y := 52
	for oid in ["opp_ringue_lobo", "opp_ringue_vampiro"]:
		var nome := "CLÓVIS BARRETO - O LOBO DO CONDOMÍNIO" if oid == "opp_ringue_lobo" else "LÚCIO VESPERTINO - O POETA DO SERENO"
		RL.titulo(pr, nome, 14, y, 2)
		y += 24
		# 1) luta: as ações principais (1o quadro de cada, ou o pico), 2x
		var acts := ["idle", "jab", "heavy", "block", "dodge", "hit", "hit_head", "tired", "ko", "victory"]
		acts.append("roar" if oid == "opp_ringue_lobo" else "declaim")
		var pick := {"jab": 2, "heavy": 2, "dodge": 1, "hit": 1, "hit_head": 2, "ko": 4, "roar": 3, "declaim": 3, "victory": 2}
		var frs := []
		var x := 14
		for a in acts:
			var fs := frames_of(OUT + "opponents/%s/%s_%s.png" % [oid, oid, a], 112)
			var i: int = min(int(pick.get(a, 0)), fs.size() - 1)
			frs.append(fs[i])
			label(pr, (a as String).to_upper(), x + 2, y)
			x += 72 * 2 + 3
		y += 10
		var cut := []
		for f in frs:   # corta 20 px das laterais para caber a linha
			cut.append((f as Image).get_region(Rect2i(20, 0, 72, 104)))
		linha(pr, cut, 14, y, 2)
		y += 104 * 2 + 10
		# 2) assinatura: todos os quadros 1x e o ciclo de guarda 3x
		var sig := "roar" if oid == "opp_ringue_lobo" else "declaim"
		label(pr, "ASSINATURA (%s), TODOS OS QUADROS EM 1X" % sig.to_upper(), 14, y)
		label(pr, "GUARDA (idle 0 E 2) EM 3X", 1180, y)
		y += 10
		linha(pr, frames_of(OUT + "opponents/%s/%s_%s.png" % [oid, oid, sig], 112), 14, y, 1, 1)
		var idle3 := frames_of(OUT + "opponents/%s/%s_idle.png" % [oid, oid], 112)
		linha(pr, [idle3[0], idle3[2]], 1180, y, 3, 3)
		label(pr, "QUEDA (fall) E K.O. DE JOELHOS (ko_knees), 1X", 14, y + 110)
		linha(pr, frames_of(OUT + "opponents/%s/%s_fall.png" % [oid, oid], 112), 14, y + 120, 1, 1)
		linha(pr, frames_of(OUT + "opponents/%s/%s_ko_knees.png" % [oid, oid], 112), 14, y + 120 + 106, 1, 1)
		y += 120 + 106 + 104 + 12
		# 3) entrada + transformação, 2x (quadro 128x136)
		var d: Dictionary = lob if oid == "opp_ringue_lobo" else vam
		label(pr, "ENTRADA (2 Q., LOOP) | TRANSFORMAÇÃO (8 Q.; O ÚLTIMO É O IDLE DA LUTA NO MESMO PIVÔ) - QUADRO 128X136 EM 1X", 14, y)
		y += 10
		var x2 := linha(pr, d.entrance, 14, y, 1, 2)
		linha(pr, d.transform, x2 + 12, y, 1, 2)
		y += TH + 8
		var tcut := []
		for f in d.transform:
			tcut.append((f as Image).get_region(Rect2i(8, 20, 112, 116)))
		label(pr, "TRANSFORMAÇÃO EM 2X", 14, y)
		y += 10
		var bgc := []
		for f in tcut:
			bgc.append(f)
		var cx := 14
		for f in bgc:
			var bgi: Image = L.blank(112, 116)
			bgi.fill(L.col("b0"))
			L.R(bgi, 0, 111, 112, 5, "d1")
			bgi.blend_rect(f, Rect2i(0, 0, 112, 116), Vector2i.ZERO)
			var c: Image = P.scaled(bgi, 2)
			pr.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(cx, y))
			cx += 224 + 6
		y += 232 + 14
	# 4) retratos: HUD/Dossiê e silhueta (antes de vencer), 4x, e o antes (provisório do Diretor de Arte)
	label(pr, "RETRATOS 32X32 EM 4X: ANTES (PROVISÓRIO) | RETRATO NOVO (RECORTE DO SPRITE) | SILHUETA ANTES DE VENCER (NOVA) | 1X", 14, y)
	y += 10
	var px := 14
	for oid in ["opp_ringue_lobo", "opp_ringue_vampiro"]:
		var ims := [R + "assets/sprites/opponents/portrait_%s.png" % oid, OUT + "opponents/portrait_%s.png" % oid,
			OUT + "opponents/portrait_%s_silhouette.png" % oid]
		for p in ims:
			var im: Image = P.load_png(p)
			var c: Image = P.scaled(im, 4)
			pr.blend_rect(c, Rect2i(0, 0, 128, 128), Vector2i(px, y))
			px += 134
		for p in ims.slice(1):
			var im: Image = P.load_png(p)
			pr.blend_rect(im, Rect2i(0, 0, 32, 32), Vector2i(px, y + 96))
			px += 36
		px += 30
	y += 140
	# 5) na arena (ringue da lua), 2x: o lutador do jogador contra cada um
	label(pr, "NA ARENA (2X): VULTO X LOBO (GUARDA) | VULTO X LÚCIO (GUARDA)", 14, y)
	y += 10
	var ax := 14
	for oid in ["opp_ringue_lobo", "opp_ringue_vampiro"]:
		var ar: Image = RL.ringue("")
		var vx := 104
		RL.sombra(ar, vx, 13)
		ar.blend_rect(RL.vulto_idle(), Rect2i(0, 0, 112, 104), Vector2i(vx - 56, RL.FLOOR - 98))
		var ox := 160
		RL.sombra(ar, ox, 16)
		var f: Image = frames_of(OUT + "opponents/%s/%s_idle.png" % [oid, oid], 112)[0]
		ar.blend_rect(f, Rect2i(0, 0, 112, 104), Vector2i(ox - 56, RL.FLOOR - 98))
		var c: Image = P.scaled(ar, 2)
		pr.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(ax, y))
		ax += c.get_width() + 12
	y += 360 + 10
	label(pr, "O QUE FICOU PARA UM PIXEL ARTIST HUMANO: PELO DO LOBO QUADRO A QUADRO, ROSTO DO LÚCIO EM 1X, A ROUPA RASGANDO E A REVOADA COM MAIS QUADROS.", 14, y)
	y += 14
	var fin: Image = pr.get_region(Rect2i(0, 0, W, y))
	fin.save_png(path)
	print("prancha: ", path, " ", fin.get_size())

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUT = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	R = OS.get_environment("FIGHTCLICKER_ROOT") if OS.get_environment("FIGHTCLICKER_ROOT") != "" else "E:/Fightclicker/"
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	RL = load(base + "/ringue_lua_lib.gd").new(L, P, R)
	RL.cfg(Vector2i(TW, TH), V(TW - 1 - TPIV.x, TPIV.y))   # desenha virado para a direita; o flip devolve o pivô (64,130)
	var lob := lobo()
	var vam := vampiro()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "fase8b3_lutadores.json"))
	for pair in [["opp_ringue_lobo", lob], ["opp_ringue_vampiro", vam]]:
		var oid: String = pair[0]
		var d: Dictionary = pair[1]
		for kind in ["entrance", "transform"]:
			var id := "%s_%s" % [oid, kind]
			sheet(d[kind]).save_png(OUT + "opponents/%s/%s.png" % [oid, id])
			meta.sprites[id] = entrada(oid, kind, (d[kind] as Array).size())
			meta.by_data_id[oid].actions[kind] = id
		# conferência de altura: o uivo/capa aberta x o idle da luta (a troca não pode "encolher" demais)
		var bi := bbox(d.transform[7])
		var bp := bbox(d.transform[5])
		print("%s: altura no pico %d px, idle da luta %d px; pés do idle em y %d (pivô 130)" % [oid, bp.size.y, bi.size.y, bi.end.y])
	var f := FileAccess.open(OUT + "fase8b3_lutadores.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, "\t"))
	f.close()
	if args.size() > 1:
		prancha(args[1], lob, vam)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	quit()
