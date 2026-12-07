extends SceneTree
## Fase 9a2 (Diretor de Arte): região LINHAGEM da árvore + selo PLANO B. PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase9a2.gd
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase9a2.gd -- --no-assets   (só a prancha)
## Depois: python tools/art/manifest_9a2.py (lê tools/art/fase9a2_sprites.json, que este script grava).
## Grava:
##   assets/sprites/ui/skill_lineage_mentor|cross|school|roots.png         (nós 16x16, mesmo padrão dos skill_elt_* da 8b2)
##   assets/sprites/ui/icon_region_lineage(_9).png                          (região 16x16 e 9x9)
##   assets/sprites/ui/map/ui_map_region_label_lineage.png                  (plaquinha 9-slice 16x13, como a da ELITE)
##   assets/sprites/ui/map/map_tile_lineage_region.png                      (ladrilho 32x32: terra escura com raízes)
##   assets/sprites/ui/map/map_node_s|b_owned_root.png                      (anel "raiz" dos nós comprados: troca de cor do anel azul)
##   assets/sprites/ui/ui_seal_plan_b.png (9-slice 18x13) e ui_seal_plan_b_text.png (33x11, com PLANO B já escrito)
##   docs/arte/mockups/fase9a2_prancha.png
## Tema da região: a árvore da escola (raízes marrons, copa verde). O plano B usa o mesmo verde (selo verde = "a 2ª arte entrou").

var ROOT := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var MAN := {}
var F := {}
var META := {}

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	OUT = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	NO_ASSETS = OS.get_cmdline_user_args().has("--no-assets")
	L = load("res://tools/art/pixel_lib.gd").new()
	var f := FileAccess.open(ROOT + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	make_region()
	make_seal()
	if not NO_ASSETS:
		var fo := FileAccess.open(ROOT + "tools/art/fase9a2_sprites.json", FileAccess.WRITE)
		fo.store_string(JSON.stringify(META, "\t", true))
		fo.close()
	prancha()
	print("9a2: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; prancha em ", MOCK)
	quit()

# ================================================================== util (iguais aos da 8b2)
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

func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func frame_of(id: String, q := 0) -> Image:
	if F.has(id):
		return F[id][clampi(q, 0, F[id].size() - 1)]
	var e := spr(id)
	var img := load_png(ROOT + str(e.file).replace("res://", ""))
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var n := maxi(img.get_width() / fw, 1)
	return img.get_region(Rect2i(clampi(q, 0, n - 1) * fw, 0, fw, fh))

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func color_name(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func swap(src: Image, m: Dictionary) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var n := color_name(c)
			if m.has(n):
				var to: Color = L.col(m[n])
				to.a = c.a
				im.set_pixel(x, y, to)
	return im

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

## desenha a forma sem contorno numa camada 14x14 e carimba com contorno ink 1 px (fica 16x16)
func with_outline(layer: Image) -> Image:
	var im: Image = L.blank(16, 16)
	L.stamp(im, layer, 1, 1)
	return im

const MINI := {
	"P": ["##.", "#.#", "##.", "#..", "#.."], "L": ["#..", "#..", "#..", "#..", "###"],
	"A": [".#.", "#.#", "###", "#.#", "#.#"], "N": ["#.#", "###", "###", "#.#", "#.#"],
	"O": ["###", "#.#", "#.#", "#.#", "###"], "B": ["##.", "#.#", "##.", "#.#", "##."],
}

func mini_text(img: Image, s: String, x: int, y: int, c) -> void:
	for i in s.length():
		if not MINI.has(s[i]):
			continue
		var g: Array = MINI[s[i]]
		for r in 5:
			for k in 3:
				if g[r][k] == "#":
					L.P(img, x + i * 4 + k, y + r, c)

# ================================================================== árvore pequena (região e marco)
## copa redonda com sombra embaixo à direita e luz em cima à esquerda (sem contorno: o contorno vem do with_outline)
func crown(img: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	L.ellipse(img, cx, cy, rx, ry, "gr1")
	L.ellipse(img, cx - 0.6, cy - 0.6, rx - 0.8, ry - 0.8, "gr2")
	L.ellipse(img, cx - rx * 0.4, cy - ry * 0.45, maxf(rx * 0.35, 0.8), maxf(ry * 0.3, 0.6), "gr3")

# ================================================================== REGIÃO LINHAGEM
func make_region() -> void:
	# ícone 16: a árvore da escola que se divide em 2 galhos (as 2 artes), com as raízes à mostra
	save_sheet("icon_region_lineage", "ui/icon_region_lineage.png", [icon_region()], 0.0, Vector2i.ZERO)
	var i9: Image = L.blank(9, 9)
	var a9: Image = L.blank(7, 7)
	L.ellipse(a9, 3, 2, 3, 2.2, "gr1"); L.ellipse(a9, 2.6, 1.6, 2.2, 1.4, "gr2"); L.P(a9, 2, 1, "gr3")
	L.R(a9, 3, 4, 1, 2, "br2"); L.R(a9, 1, 6, 5, 1, "br1"); L.P(a9, 3, 6, "br2")
	L.stamp(i9, a9, 1, 1)
	save_sheet("icon_region_lineage_9", "ui/icon_region_lineage_9.png", [i9], 0.0, Vector2i.ZERO)
	# plaquinha 16x13 (9-slice 4,1,1,1): faixa de madeira com filete verde (mesma construção da ELITE)
	var lb: Image = L.blank(16, 13)
	L.R(lb, 0, 0, 16, 13, "ink"); L.R(lb, 1, 1, 14, 11, "d1"); L.R(lb, 1, 1, 14, 1, "d2")
	L.R(lb, 1, 1, 3, 11, "br2"); L.R(lb, 1, 1, 3, 1, "br3"); L.R(lb, 3, 1, 1, 11, "gr2")
	save_sheet("ui_map_region_label_lineage", "ui/map/ui_map_region_label_lineage.png", [lb], 0.0, Vector2i.ZERO)
	# ladrilho 32x32: terra escura com raízes finas e um pouco de musgo
	var t: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			var c := "br0"
			var v := sin(x * 0.45 + sin(y * 0.3) * 2.2) + sin(y * 0.2 + x * 0.05) * 0.4
			if absf(v) < 0.1:
				c = "br1"
			elif hsh(x, y, 91) < 0.05:
				c = "gr0"
			elif hsh(x, y, 17) < 0.03:
				c = "br1"
			if x % 16 == 15 or y % 16 == 15:
				c = "ink" if hsh(x, y, 5) < 0.5 else "br0"
			L.P(t, x, y, c)
	save_sheet("map_tile_lineage_region", "ui/map/map_tile_lineage_region.png", [t], 0.0, Vector2i.ZERO)
	# anel "raiz" dos nós comprados (troca de cor do anel azul, como o mármore da ELITE)
	var ring_swap := {"b0": "br0", "b1": "br1", "b2": "gr2", "b3": "gr3"}
	for k in ["s", "b"]:
		var e := spr("map_node_%s_owned_blue" % k)
		var src := load_png(ROOT + "assets/sprites/ui/map/map_node_%s_owned_blue.png" % k)
		var fw := int(e.frame_size[0]) if not e.is_empty() else src.get_width()
		var fh := int(e.frame_size[1]) if not e.is_empty() else src.get_height()
		var frames := []
		for i in maxi(src.get_width() / fw, 1):
			frames.append(swap(src.get_region(Rect2i(i * fw, 0, fw, fh)), ring_swap))
		var pv: Array = e.get("pivot", [0, 0])
		save_sheet("map_node_%s_owned_root" % k, "ui/map/map_node_%s_owned_root.png" % k, frames, float(e.get("fps", 0.0)), Vector2i(int(pv[0]), int(pv[1])))
	save_sheet("skill_lineage_mentor", "ui/skill_lineage_mentor.png", [icon_mentor()], 0.0, Vector2i.ZERO)
	save_sheet("skill_lineage_cross", "ui/skill_lineage_cross.png", [icon_cross()], 0.0, Vector2i.ZERO)
	save_sheet("skill_lineage_school", "ui/skill_lineage_school.png", [icon_school()], 0.0, Vector2i.ZERO)
	save_sheet("skill_lineage_roots", "ui/skill_lineage_roots.png", [icon_roots()], 0.0, Vector2i.ZERO)

## Região: tronco que abre em 2 galhos, cada um com a sua copa (as 2 artes da escola), raízes na terra
func icon_region() -> Image:
	var a: Image = L.blank(14, 14)
	L.R(a, 6, 7, 2, 5, "br2"); L.R(a, 7, 7, 1, 5, "br1")
	L.line(a, 6, 8, 3, 5, "br2"); L.line(a, 7, 8, 10, 5, "br1")
	crown(a, 3.5, 3.5, 3.2, 3.0)
	crown(a, 10.5, 3.5, 3.2, 3.0)
	L.R(a, 2, 12, 10, 1, "br1")
	L.P(a, 4, 13, "br1"); L.P(a, 5, 12, "br2"); L.P(a, 9, 13, "br1"); L.P(a, 8, 12, "br2"); L.P(a, 7, 13, "br2")
	return with_outline(a)

## Segunda arte: o pergaminho do mentor aberto, com o B do plano B e o cordão vermelho
func icon_mentor() -> Image:
	var a: Image = L.blank(14, 14)
	L.R(a, 2, 2, 10, 10, "cream"); L.R(a, 10, 2, 2, 10, "g3")
	L.R(a, 0, 0, 14, 2, "br2"); L.R(a, 0, 0, 14, 1, "br3")
	L.R(a, 0, 12, 14, 2, "br2"); L.R(a, 0, 13, 14, 1, "br1")
	L.R(a, 3, 4, 3, 1, "g2"); L.R(a, 3, 6, 2, 1, "g2"); L.R(a, 3, 8, 3, 1, "g2")
	mini_text(a, "B", 7, 4, "gr1")
	L.P(a, 7, 10, "gr2"); L.R(a, 7, 10, 4, 1, "gr2")
	L.R(a, 12, 12, 1, 2, "r2"); L.P(a, 13, 13, "r1")
	return with_outline(a)

## Cruzado: as 2 faixas de mão em X (as 2 artes), a de trás azul, a da frente vermelha, com o nó de ouro no meio
func icon_cross() -> Image:
	var a: Image = L.blank(14, 14)
	for d in [0, 1]:
		L.line(a, 12 - d, 0, 0, 12 - d, "b2")
		L.line(a, 13 - d, 1, 1, 13 - d, "b1")
	for d in [0, 1]:
		L.line(a, 0 + d, 0, 13, 13 - d, "r2")
		L.line(a, 0, 1 + d, 12 - d, 13, "r1")
	L.line(a, 1, 0, 13, 12, "r3")
	L.R(a, 6, 6, 2, 2, "y1"); L.P(a, 6, 6, "y2")
	return with_outline(a)

## Escola: a fachada da escola com o telhado vermelho, a porta e a bandeirinha verde (treino fora da garagem)
func icon_school() -> Image:
	var a: Image = L.blank(14, 14)
	for r in 5:
		L.R(a, 6 - r - 1, 2 + r, 2 * r + 4, 1, "r1")
		L.R(a, 6 - r - 1, 2 + r, r + 2, 1, "r2")
	L.R(a, 1, 7, 12, 7, "cream"); L.R(a, 10, 7, 3, 7, "g3")
	L.R(a, 1, 7, 12, 1, "br1")
	L.R(a, 5, 9, 4, 5, "br1"); L.R(a, 6, 9, 2, 5, "br2"); L.P(a, 7, 11, "y1")
	L.R(a, 2, 9, 2, 2, "b2"); L.R(a, 10, 9, 2, 2, "b1")
	L.R(a, 6, 0, 1, 3, "g1"); L.R(a, 7, 0, 3, 2, "gr2"); L.P(a, 7, 0, "gr3")
	return with_outline(a)

## Raízes (marco): árvore pequena em cima da terra, com as raízes grossas fundas embaixo
func icon_roots() -> Image:
	var a: Image = L.blank(14, 14)
	crown(a, 7, 2.6, 4.2, 2.6)
	L.R(a, 6, 5, 2, 3, "br2"); L.R(a, 7, 5, 1, 3, "br1")
	L.R(a, 0, 7, 14, 1, "br1")
	L.line(a, 6, 8, 2, 12, "br2"); L.line(a, 6, 9, 3, 12, "br2")
	L.line(a, 7, 8, 11, 12, "br2"); L.line(a, 7, 9, 10, 12, "br1")
	L.R(a, 6, 8, 2, 5, "br2"); L.R(a, 7, 8, 1, 5, "br1")
	L.P(a, 1, 13, "br2"); L.P(a, 12, 13, "br1"); L.P(a, 6, 13, "br3")
	L.P(a, 3, 9, "y0"); L.P(a, 10, 10, "y0")
	return with_outline(a)

# ================================================================== SELO PLANO B
func make_seal() -> void:
	# 9-slice 18x13 (6,3,6,3), mesma altura da fita de revanche: contorno ink, borda gr3, fundo gr1, cantos cortados
	var s: Image = L.blank(18, 13)
	seal_body(s, 18, 13)
	save_sheet("ui_seal_plan_b", "ui/ui_seal_plan_b.png", [s], 0.0, Vector2i.ZERO)
	# versão pronta com PLANO B em letra 3x5 (para quando a UI quiser o selo sem texto da fonte)
	var w := 7 * 4 - 1 + 6
	var t: Image = L.blank(w, 11)
	seal_body(t, w, 11)
	mini_text(t, "PLANO B", 3, 3, "white")
	save_sheet("ui_seal_plan_b_text", "ui/ui_seal_plan_b_text.png", [t], 0.0, Vector2i.ZERO)

func seal_body(im: Image, w: int, h: int) -> void:
	L.R(im, 1, 0, w - 2, h, "ink"); L.R(im, 0, 1, w, h - 2, "ink")
	L.R(im, 1, 1, w - 2, h - 2, "gr3")
	L.R(im, 2, 2, w - 4, h - 4, "gr1")
	L.P(im, 1, 1, "ink"); L.P(im, w - 2, 1, "ink"); L.P(im, 1, h - 2, "ink"); L.P(im, w - 2, h - 2, "ink")
	L.R(im, 2, h - 3, w - 4, 1, "gr0")

# ================================================================== PRANCHA
func node_on(ring_id: String, icon: Image) -> Image:
	var r := frame_of(ring_id)
	var im: Image = r.duplicate()
	var c := Vector2i(r.get_width() / 2, r.get_height() / 2)
	blend(im, icon, c.x - 8, c.y - 8)
	return im

func prancha() -> void:
	var W := 900
	var H := 560
	var board: Image = L.blank(W, H)
	L.R(board, 0, 0, W, H, "d1")
	label(board, "FASE 9A2 - REGIÃO LINHAGEM E SELO PLANO B (PLACEHOLDER GERADO POR CÓDIGO). 4X", 6, 6, "y1")
	var y := 24
	label(board, "LINHAGEM: REGIÃO 16 | REGIÃO 9 | MENTOR | CRUZADO | ESCOLA | RAÍZES (MARCO)", 6, y, "gr3")
	y += 14
	var x := 6
	for id in ["icon_region_lineage", "icon_region_lineage_9", "skill_lineage_mentor", "skill_lineage_cross", "skill_lineage_school", "skill_lineage_roots"]:
		var fr := frame_of(id)
		blend(board, scaled(fr, 4), x, y)
		x += fr.get_width() * 4 + 14
	y += 16 * 4 + 12
	label(board, "VIZINHOS PARA COMPARAR: REGIÃO ELITE | CATRACA | LAUDO | VESTIÁRIO | PICO | METRÔNOMO DO CENTRO | REGIÃO CENTRO", 6, y, "g3")
	y += 14
	x = 6
	for id in ["icon_region_elite", "skill_elt_catraca", "skill_elt_laudo", "skill_elt_vestiario", "skill_elt_pico", "skill_ctr_metro", "icon_region_center"]:
		if spr(id).is_empty():
			continue
		var fr := frame_of(id)
		blend(board, scaled(fr, 4), x, y)
		x += fr.get_width() * 4 + 14
	y += 16 * 4 + 12
	label(board, "NO MAPA (2X): LADRILHO, PLAQUINHA, NÓS COMPRADOS (ANEL RAIZ) AO LADO DOS DA ELITE (ANEL MÁRMORE)", 6, y, "g3")
	y += 14
	# pedaço do mapa: ladrilho da LINHAGEM à esquerda, mármore da ELITE à direita
	var mw := 192
	var mh := 112
	var mp: Image = L.blank(mw * 2 + 8, mh)
	var tl := frame_of("map_tile_lineage_region")
	var te := frame_of("map_tile_elite_region")
	for ty in range(0, mh, 32):
		for tx in range(0, mw, 32):
			blend(mp, tl, tx, ty)
			blend(mp, te, mw + 8 + tx, ty)
	var lin := [["map_node_s_owned_root", "skill_lineage_mentor", 20, 40], ["map_node_s_owned_root", "skill_lineage_school", 70, 12],
		["map_node_s_owned_root", "skill_lineage_cross", 70, 68], ["map_node_b_owned_root", "skill_lineage_roots", 124, 36]]
	var elt := [["map_node_s_owned_marble", "skill_elt_catraca", 20, 40], ["map_node_s_owned_marble", "skill_elt_laudo", 70, 12],
		["map_node_s_owned_marble", "skill_elt_vestiario", 70, 68], ["map_node_b_owned_marble", "skill_elt_pico", 124, 36]]
	for grp in [[lin, 0], [elt, mw + 8]]:
		for n in grp[0]:
			blend(mp, node_on(n[0], frame_of(n[1])), int(n[2]) + int(grp[1]), int(n[3]))
	# plaquinha 9-slice esticada para 60 px com o ícone 9
	for pl in [["ui_map_region_label_lineage", "icon_region_lineage_9", "LINHAGEM", 0], ["ui_map_region_label_elite", "icon_region_elite_9", "ELITE", mw + 8]]:
		var lab := nine(frame_of(pl[0]), 62, 13, 4, 1, 1, 1)
		blend(lab, frame_of(pl[1]), 5, 2)
		L.text(lab, pl[2], 17, 3, "cream")
		blend(mp, lab, int(pl[3]) + 4, 96)
	blend(board, scaled(mp, 2), 6, y)
	y += mh * 2 + 12
	label(board, "SELO PLANO B: 9-SLICE 18X13 ESTICADO (TEXTO DA UI) | PRONTO 33X11 | AO LADO DA FITA DE REVANCHE", 6, y, "g3")
	y += 14
	var sl := nine(frame_of("ui_seal_plan_b"), 56, 13, 6, 3, 6, 3)
	L.text(sl, "PLANO B", 6, 3, "white")
	blend(board, scaled(sl, 4), 6, y)
	blend(board, scaled(frame_of("ui_seal_plan_b_text"), 4), 6 + 56 * 4 + 14, y)
	if not spr("ui_seal_revenge").is_empty():
		var rv := nine(frame_of("ui_seal_revenge"), 56, 13, 6, 3, 6, 3)
		blend(board, scaled(rv, 4), 6 + 56 * 4 + 14 + 33 * 4 + 14, y)
	board.save_png(MOCK + "fase9a2_prancha.png")

## 9-slice simples (bordas fixas, miolo esticado por repetição do pixel do meio)
func nine(src: Image, w: int, h: int, l: int, t: int, r: int, b: int) -> Image:
	var sw := src.get_width()
	var sh := src.get_height()
	var out: Image = L.blank(w, h)
	for y in h:
		var sy := y if y < t else (sh - (h - y) if y >= h - b else t + (y - t) % maxi(sh - t - b, 1))
		for x in w:
			var sx := x if x < l else (sw - (w - x) if x >= w - r else l + (x - l) % maxi(sw - l - r, 1))
			out.set_pixel(x, y, src.get_pixel(sx, sy))
	return out
