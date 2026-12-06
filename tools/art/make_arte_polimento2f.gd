extends SceneTree
## Polimento 2f (Diretor de Arte, skill padrao-personagem): PEGADA (Jiu-jitsu). PLACEHOLDER gerado por código.
## Rodar headless de uma pasta com project.godot vazio e APPDATA temporário (nunca no projeto):
##   python tools/art/poses_p2f.py
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_polimento2f.gd -- <tmp>/out [--rapido]
##   python tools/art/manifest_p2f.py <tmp>/out      (registra tudo no manifest)
## --rapido: só a luva velha sem camadas + prévia dos pares em <out>/previa_pares.png (para ajustar poses).
## ESCALA x2 (D3 do dono): tudo nativo e a tela desenha x2 (nearest): fundo 320x180 -> 640x360.
## Um parceiro, um fundo e um figurino em todo local (D6).
##
## PARES (lutador + parceiro no MESMO quadro e no MESMO pivô, como o P1a com o boneco):
##   assets/sprites/fight/fight_player_pegada_<acao>[_glove_lN]_disc.png   lutador (5 luvas), 176x100, pivô (88,94)
##   assets/sprites/disciple/fight_player_pegada_<acao>..._disc_*.png      lutador em camadas (paleta do discípulo)
##   assets/sprites/minigame/spar_partner_jj_pegada_<acao>.png             o parceiro do Choque do JJ, mesmo quadro
## Desenhar o parceiro e, POR CIMA, o lutador, mesmo quadro: onde o parceiro passa na frente do lutador, a folha do
## lutador tem um buraco (com o contorno do lutador em volta). Assim a luva e a paleta nunca multiplicam o parceiro.
## Também: pegada_bg (320x180), pegada_osmar_* (de joelhos, juiz), pegada_bar_* (corda, nó, manga), icon_pegada_16,
## docs/arte/mockups/polimento2f_prancha.png e polimento2f_cena.png; <out>/p2f_sprites.json e p2f_layout.json.

var ROOT := ""
var ASSETS := ""
var MOCK := ""
var L
var P
var D: Dictionary
var OUT := ""
var RAPIDO := false
var report: Array = []
var entradas := {}

const K := 2
const FW := 176
const FH := 100
const PIV := Vector2(88, 94)                   # pivô do par (chão, meio da dupla) na folha
const PIVL := Vector2(87, 94)                  # pivô do parceiro antes de espelhar (87 -> 88)
const OW := 112
const OH := 104
const OPIV := Vector2(56, 98)                  # Osmar (não espelha: olha para a direita, para a dupla)
const BW := 320
const BH := 180
const PAIR := Vector2i(124, 148)               # pivô do par no fundo nativo (tela 248,296)
const OSM := Vector2i(36, 142)                 # pés (joelho) do Osmar no fundo nativo (tela 72,284)
const WALL_Y := 92                             # rodapé (parede acima, tatame abaixo)
const STRIP_X := 236                           # faixa lisa da barra: x >= 236 nativo (472 na tela)
const LUZ := Vector2(122, 0)
const GLOVES := {
	"": {"style": "old", "ramp": ["r0", "r1", "r2"]},
	"_glove_l1": {"style": "lona", "ramp": ["br3", "cream", "white"]},
	"_glove_l2": {"style": "couro", "ramp": ["r0", "br1", "br2"]},
	"_glove_l3": {"style": "marca", "ramp": ["d1", "d2", "g0"]},
	"_glove_l4": {"style": "campeao", "ramp": ["b1", "b2", "b3"]},
}
## grupos de peças do parceiro (ids do personagem_lib) que podem passar NA FRENTE do lutador
const GRUPOS := {"leg_near": [50, 51, 52], "leg_far": [10, 11, 12], "arm_near": [60, 61, 62, 70, 71, 75],
	"arm_far": [20, 21, 22, 45], "torso": [30], "head": [40]}
const ESTAGIOS := ["M", "T", "L", "F"]          # depois de: lado de trás / tronco / perna da frente / tudo

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUT = args[0].trim_suffix("/") + "/"
	RAPIDO = args.has("--rapido")
	var base: String = get_script().resource_path.get_base_dir()
	ROOT = base.get_base_dir().get_base_dir() + "/"
	ASSETS = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(OUT)
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	D = JSON.parse_string(FileAccess.get_file_as_string(base + "/golpes_p2f.json"))
	var pb := parceiro_build()
	var bg := pegada_bg()
	# ---- parceiro + máscaras (o que dele passa na frente do lutador, por estágio)
	var parc := {}
	var masks := {}
	for nm in D.pares:
		var g: Dictionary = D.pares[nm]
		var fr := []
		var mk := []
		for i in (g.frames as Array).size():
			var q: Dictionary = g.frames[i]
			var r := parceiro_frame(pb, q.p, "spar_partner_jj_pegada_%s[%d]" % [nm, i], q.get("front", {}))
			fr.append(r[0])
			mk.append(r[1])
		parc[nm] = fr
		masks[nm] = mk
	# ---- lutador (luva velha, cores fixas): sempre
	var lut := {}
	var luvas: Array = [""] if RAPIDO else GLOVES.keys()
	for gs in luvas:
		var b := fighter_build(P, gs)
		for nm in D.pares:
			var fr := []
			var g: Dictionary = D.pares[nm]
			for i in (g.frames as Array).size():
				fr.append(lutador_frame(P, b, g.frames[i].f, masks[nm][i], "fight_player_pegada_%s%s[%d]" % [nm, gs, i]))
			lut[nm + gs] = fr
	if RAPIDO:
		previa(bg, parc, lut)
		for l in P.log_lines:
			if (l as String).begins_with("AVISO"):
				print(l)
		for l in report:
			print(l)
		quit()
		return
	DirAccess.make_dir_recursive_absolute(ASSETS + "minigame")
	bg.save_png(ASSETS + "minigame/pegada_bg.png")
	reg("pegada_bg", "minigame/pegada_bg.png", BW, BH, 1, 0.0, [0, 0], {"layer": "fundo", "z": -100, "scale": K, "note":
		"Polimento 2f: cenário da PEGADA, PINTADO em 320x180 NATIVO e desenhado x2 (nearest) = 640x360. O tatame da academia "
		+ "depois da aula: placas de EVA azuis e verdes com emenda, parede de reboco com barrado verde, uma faixa de quimono "
		+ "largada no gancho, garrafa d'água, uma lâmpada. Parede LISA atrás das cabeças (minigame_layout.pegada.text_wall) "
		+ "para o PREPARAR e a frase; faixa LISA à direita (x >= 236 nativo = 472 na tela) para a barra vertical. Sombras da "
		+ "dupla e do Osmar já pintadas. O mesmo em todos os locais (D6)."})
	for nm in parc:
		var id := "spar_partner_jj_pegada_%s" % nm
		confere(id, parc[nm])
		P.strip(parc[nm]).save_png(ASSETS + "minigame/%s.png" % id)
		var g: Dictionary = D.pares[nm]
		var ex := extra_par(nm, g)
		ex["who"] = "parceiro"
		ex["facing"] = "esquerda"
		ex["note"] = "Polimento 2f, Pegada: " + str(g.parceiro) + " Desenhar x2 com o pivô em minigame_layout.pegada.pair_feet, "\
			+ "ANTES do lutador (fight_player_pegada_%s, mesmo quadro)." % nm
		reg(id, "minigame/%s.png" % id, FW, FH, (g.frames as Array).size(), float(g.fps), [int(PIV.x), int(PIV.y)], ex)
	# ---- lutador: folhas planas (5 luvas)
	for gs in GLOVES:
		for nm in D.pares:
			var id := "fight_player_pegada_%s%s_disc" % [nm, gs]
			confere(id, lut[nm + gs])
			P.strip(lut[nm + gs]).save_png(ASSETS + "fight/%s.png" % id)
			var g: Dictionary = D.pares[nm]
			var ex := extra_par(nm, g)
			ex["who"] = "discipulo"
			ex["facing"] = "direita"
			ex["action"] = "pegada_" + nm
			ex["note"] = "Polimento 2f, Pegada: " + str(g.lutador) + " Desenhar x2 com o pivô em minigame_layout.pegada.pair_feet, "\
				+ "POR CIMA de spar_partner_jj_pegada_%s (mesmo quadro): onde o parceiro passa na frente, esta folha tem um buraco." % nm
			reg(id, "fight/%s.png" % id, FW, FH, (g.frames as Array).size(), float(g.fps), [int(PIV.x), int(PIV.y)], ex)
	# ---- lutador em camadas (cores-chave do discípulo): outra instância da lib
	var L2 = load(base + "/pixel_lib.gd").new()
	var KL = load(base + "/personagem_lib.gd").new(L2)
	KL.use_keys()
	KL.capture = true
	var meta := {}
	var store := {}
	DirAccess.make_dir_recursive_absolute(ASSETS + "disciple")
	for gs in GLOVES:
		var b := fighter_build(KL, gs)
		for nm in D.pares:
			var g: Dictionary = D.pares[nm]
			for i in (g.frames as Array).size():
				lutador_frame(KL, b, g.frames[i].f, masks[nm][i], "pegada_%s%s[%d]" % [nm, gs, i])
			meta["fight_player_pegada_%s%s" % [nm, gs]] = KL.save_layer_sheet(KL.capture_take(), ASSETS + "disciple/",
				"fight_player_pegada_" + nm, gs, store, report)
	meta["_variants_stats"] = KL.variants_stats
	var fm := FileAccess.open(OUT + "p2f_camadas.json", FileAccess.WRITE)
	fm.store_string(JSON.stringify(meta, "\t"))
	fm.close()
	# ---- Osmar de joelhos
	var osm := gera_osmar()
	# ---- barra, ícone
	var barra := gera_barra()
	var icon := icon_pegada()
	icon.save_png(ASSETS + "ui/icon_pegada_16.png")
	reg("icon_pegada_16", "ui/icon_pegada_16.png", 16, 16, 1, 0.0, [0, 0], {"note":
		"Polimento 2f: PEGADA (mão fechada segurando a ponta de uma faixa de quimono branca): balão do convite (à esquerda do "
		+ "IR), tela de prêmio, título. Mesmo molde do icon_aparador_16 / icon_medida_16."})
	prancha(bg, parc, lut, osm, barra, icon)
	var f := FileAccess.open(OUT + "p2f_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entradas, "\t"))
	f.close()
	var f2 := FileAccess.open(OUT + "p2f_layout.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(layout(), "\t"))
	f2.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("stats camadas: ", KL.variants_stats)
	print("p2f: %d entradas" % entradas.size())
	quit()

func reg(id: String, rel: String, fw: int, fh: int, frames: int, fps: float, piv: Array, extra := {}) -> void:
	var e := {"file": "res://assets/sprites/" + rel, "frame_size": [fw, fh], "frames": frames, "fps": fps, "pivot": piv}
	e.merge(extra, true)
	entradas[id] = e

func extra_par(nm: String, g: Dictionary) -> Dictionary:
	var e := {"loop": bool(g.get("loop", false)), "scale": K, "pair": nm}
	for k in ["contact_frames", "contact_point", "hold_last", "loop_count", "frames_note", "timing"]:
		if g.has(k):
			e[k] = g[k]
	return e

# ------------------------------------------------------------------ utilidades
func scaled(img: Image, k: int) -> Image:
	var o: Image = img.duplicate()
	o.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return o

func confere(id: String, frames: Array) -> void:
	for i in frames.size():
		var im: Image = frames[i]
		for y in im.get_height():
			for x in [0, im.get_width() - 1]:
				if im.get_pixel(x, y).a > 0.0:
					report.append("AVISO %s[%d]: pixel na borda (x %d)" % [id, i, x])
					return
		for x in im.get_width():
			if im.get_pixel(x, 0).a > 0.0:
				report.append("AVISO %s[%d]: pixel na borda de cima" % [id, i])
				return

func pose(q: Dictionary) -> Dictionary:
	var p := {}
	for k in q:
		if (k as String).begins_with("_") or k in ["dx", "hands", "fingers", "prop"]:
			continue
		var v: Variant = q[k]
		p[k] = Vector2(float(v[0]), float(v[1])) if (v is Array and (v as Array).size() == 2) else v
	return p

# ================================================================== CORPOS
func fighter_build(lib, gs: String) -> Dictionary:
	var g: Dictionary = GLOVES[gs]
	var o: Dictionary = lib.identidade("disc")
	o.merge({"glove": g.style, "glove_ramp": g.ramp}, true)
	return lib.build(o)

## O parceiro do Choque do JJ (make_sprites_fase7a2.gd, parceiro_build("jj")): quimono azul, faixa branca, barba por
## fazer, descalço. Cópia (aquele script não roda como biblioteca) + pé descalço ajoelhado/deitado e rostos novos.
const HEAD_JJ := [
	"....HhHhHH....",
	"..HhHhhHhHHH..",
	".HHhhhhhhhHHH.",
	".HHHHHHHHHHHs.",
	"HHHHHHHsssll..",
	"HHHHHHssbbbl..",
	"HHHEEssssesl..",
	"HHHEsEsssssl..",
	".HHEEssssssll.",
	".HHHsssssssss.",
	"..HuSsssssss..",
	"...uuSsssmSu..",
	"....uuussuu...",
	".....uuuuu....",
]
## rostos novos do parceiro (só da Pegada), escritos direto no mapa dele
const PARC_FACES := {
	# rindo (raspou / tempo): olho fechado em risco, boca aberta
	"laugh": {5: "HHHHHHsbbbll..", 6: "HHHEEsssxxsl..", 10: "..HuSssssxxs..", 11: "...uuSssxxxu..", 12: "....uuusxuu..."},
	"laugh2": {5: "HHHHHHsbbbll..", 6: "HHHEEsssxxsl..", 10: "..HuSsssssxs..", 11: "...uuSsssxxu..", 12: "....uuussuu..."},
	# sorriso de canto (por cima, depois de raspar)
	"smirk": {5: "HHHHHHssbbbl..", 11: "...uuSssxxSu..", 12: "....uuussuu..."},
	# aperto (na chave): olho espremido, dente
	"strain": {5: "HHHHHHsbbssl..", 6: "HHHEEssxxssl..", 11: "...uuSssxxxu.."},
}

func transfer_faces(base: Array, faces: Dictionary, custom: Array) -> Dictionary:
	var out := {}
	var face_chars := ["s", "S", "l", "e", "b", "m", "x", "E", "u", "o"]
	for f in faces:
		var ov: Dictionary = faces[f]
		var nd := {}
		for k in ov:
			var pr: String = base[int(k)]
			var fr: String = ov[k]
			var cr: String = custom[int(k)]
			var nr := ""
			for i in cr.length():
				var c := cr[i]
				if i < pr.length() and i < fr.length() and pr[i] != fr[i] and c in face_chars:
					c = fr[i]
				nr += c
			nd[int(k)] = nr
		out[f] = nd
	return out

func parceiro_build() -> Dictionary:
	var pe := {"flat": {"rows": ["..DMM......", "..DMMM.....", ".DMMMMLL...", "DMMMMMMMMLw", ".DDD..DDDDD"], "toe": Vector2i(10, 4), "ankle": Vector2i(3, 0), "ang": 0.0},
		"ball": {"rows": [".DM........", ".DMM.......", "..DMMM.....", "...DMMMLL..", "....DDMMMLw", "......DDDDD"], "toe": Vector2i(10, 5), "ankle": Vector2i(2, 0), "ang": 0.0}}
	pe["kneel"] = {"rows": pe.flat.rows, "toe": Vector2i(10, 4), "ankle": Vector2i(3, 0), "ang": 180.0}
	pe["up"] = {"rows": pe.flat.rows, "toe": Vector2i(10, 4), "ankle": Vector2i(3, 0), "ang": -90.0}
	var o := {"lu": 12.6, "lf": 13.6, "lt": 18.3, "ls": 17.3, "shoulder": 1.0, "hip_w": 0.92,
		"arm_r": [2.8, 2.0, 2.2, 1.6], "leg_r": [3.9, 2.8, 2.5, 1.5],
		"hair": ["d1", "d2"], "brow": "ink", "skin": ["br1", "br2", "br3"],
		"head_side": HEAD_JJ, "stubble": "br0",
		"top": "tshirt", "shirt": ["b0", "b1", "b2"], "sleeve_long": true, "shirt_detail": "gi", "neck_v": 0.2,
		"sleeve_add": 1.2, "sleeve_add_fore": 0.9,
		"bottom": "pants", "shorts": ["b0", "b1", "b2"], "band": "white", "pants_add": 1.2, "pants_shin_t": 0.84,
		"belt": ["g3", "white", "white", "g3"],
		"shoes": ["br1", "br2", "br3", "br3", "br1"], "shoe_maps": pe, "glove": "fist"}
	var fc := transfer_faces(P.HEAD_SIDE, P.FACES_SIDE, HEAD_JJ)
	for k in PARC_FACES:
		fc[k] = PARC_FACES[k]
	o["faces_side"] = fc
	return P.build(o)

## Parceiro: pose LOCAL (virado à direita; o poses_p2f.py já espelhou) -> quadro espelhado + máscaras por estágio
## (pixels dele que passam na frente do lutador, já no espaço do quadro, com o contorno dele).
func parceiro_frame(b: Dictionary, q: Dictionary, tag: String, front: Dictionary) -> Array:
	var im: Image = P.fight_frame(b, pose(q), tag, Vector2i(FW, FH), PIVL)
	var idv: PackedInt32Array = P.ids.duplicate()
	im.flip_x()
	var mk := {}
	for st in ESTAGIOS:
		var sel := {}
		for gname in front:
			if front[gname] == st:
				for idn in GRUPOS[gname]:
					sel[idn] = true
		if sel.is_empty():
			continue
		var m := PackedByteArray()
		m.resize(FW * FH)
		m.fill(0)
		for y in FH:
			for x in FW:
				if sel.has(idv[y * FW + x]):
					m[y * FW + (FW - 1 - x)] = 1
		# o contorno do parceiro em volta dessas peças também é dele
		var m2 := m.duplicate()
		for y in FH:
			for x in FW:
				if m[y * FW + x] == 1:
					continue
				var lx := FW - 1 - x
				if idv[y * FW + lx] != 0 or im.get_pixel(x, y).a == 0.0:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var qx: int = x + d.x
					var qy: int = y + d.y
					if qx >= 0 and qy >= 0 and qx < FW and qy < FH and m[qy * FW + qx] == 1:
						m2[y * FW + x] = 1
						break
		mk[st] = m2
	return [im, mk]

func _apaga(lib, m: PackedByteArray) -> void:
	var ids2: PackedInt32Array = lib.ids
	var vazio := Color(0, 0, 0, 0)
	for i in m.size():
		if m[i] == 1 and ids2[i] != 0:
			ids2[i] = 0
			lib.img.set_pixel(i % FW, i / FW, vazio)
	lib.ids = ids2

func lutador_frame(lib, b: Dictionary, q: Dictionary, mk: Dictionary, tag: String) -> Image:
	var p := pose(q)
	var gancho := {"M": "before_torso", "T": "after_torso", "L": "after_near_leg", "F": "end"}
	for st in mk:
		var m: PackedByteArray = mk[st]
		p[gancho[st]] = func(l2, _O, _ctx) -> void: _apaga(l2, m)
	return lib.fight_frame(b, p, tag, Vector2i(FW, FH), PIV + V(float(q.get("dx", 0.0)), 0.0))

# ================================================================== OSMAR de joelhos (juiz), olhando para a direita
const OSMAR_HEAD_SIDE := [
	"....SSSSSS....",
	"..SSssllssSS..",
	".SSssllllsssS.",
	".SSsssslssssS.",
	"HHSsssssssll..",
	"HhHSssssbbbl..",
	"HhHEEssssesl..",
	"HHHEsEsssssl..",
	".HHEEssssssll.",
	".HHSsssssssss.",
	"..HSssssssss..",
	"...SSssssmSs..",
	"....SSsssss...",
	".....SSSss....",
]
const OSMAR_FACES := {
	"normal": {},
	"focus": {5: "HhHSssssbbbs..", 6: "HhHEEsssbesl.."},
	"shout": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSsssxxxs..", 12: "....SSssxxx..."},
	"shout2": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSssssxxs..", 12: "....SSsssxx..."},
}

func osmar_build() -> Dictionary:
	return P.build({"head_side": OSMAR_HEAD_SIDE, "faces_side": OSMAR_FACES, "head_anchor_side": Vector2i(7, 7),
		"hair": ["g2", "g3"], "brow": "white", "mustache": "white", "skin": ["sk0", "sk1", "sk2"],
		"top": "tshirt", "shirt": ["st1", "st2", "st3"], "sleeve_t": 0.5, "trim": "white",
		"bottom": "pants", "shorts": ["g0", "g1", "g2"], "band": "d1", "belt": ["d1", "d2", "d2", "g3"],
		"shoes": ["br0", "br0", "br1", "br2", "ink"], "glove": "fist",
		"belly": 3.5, "shoulder": 0.96, "hip_w": 1.05, "head_legend_extra": {"o": "white"}})

## mão espalmada no tatame (vista de lado): palma 5x2 com o polegar
func mao_no_chao(lib, h: Vector2) -> void:
	var x := int(round(h.x))
	var y := int(round(h.y))
	for xx in range(-2, 3):
		lib.put(x + xx, y, "sk1" if xx < 2 else "sk2", 77)
		lib.put(x + xx, y + 1, "sk0", 77)
	lib.put(x - 2, y - 1, "sk1", 77)
	lib.put(x - 1, y - 1, "sk1", 77)

func gera_osmar() -> Dictionary:
	var b := osmar_build()
	var out := {}
	for id in D.osmar:
		var g: Dictionary = D.osmar[id]
		var frames := []
		for i in (g.frames as Array).size():
			var q: Dictionary = g.frames[i]
			var p := pose(q)
			var keep: String = b.glove
			if q.get("hands", "") in ["open", "fist"]:
				b.glove = q.hands          # mão aberta no joelho (idle) / punho no ar (isso)
			elif q.get("hands", "") == "floor":
				b.glove = "none"
				p["end"] = func(lib, _O: Vector2, ctx: Dictionary) -> void: mao_no_chao(lib, ctx.hf)
			frames.append(P.fight_frame(b, p, "%s[%d]" % [id, i], Vector2i(OW, OH), OPIV))
			b.glove = keep
		confere(id, frames)
		P.strip(frames).save_png(ASSETS + "minigame/%s.png" % id)
		out[id] = frames
		var h: Array = g.frames[0].head
		reg(id, "minigame/%s.png" % id, OW, OH, frames.size(), float(g.fps), [int(OPIV.x), int(OPIV.y)], {"loop": bool(g.get("loop", false)),
			"facing": "direita", "who": "osmar", "scale": K, "head_anchor": [float(h[0]), float(h[1]) - 10.0],
			"note": "Polimento 2f, Pegada: " + str(g._ideia) + " Desenhar x2 com o pivô em minigame_layout.pegada.osmar_feet, antes da dupla."})
	return out

# ================================================================== CENÁRIO: o tatame depois da aula, 320x180
func nivel(x: int, y: int) -> int:
	# parede: cone largo da lâmpada; tatame: elipse achatada (perspectiva) em volta da dupla
	var d := 0.0
	if y < WALL_Y:
		var nx := (x + 0.5 - LUZ.x) / 150.0
		var ny := (y + 0.5 - 40.0) / 120.0
		d = sqrt(nx * nx + ny * ny)
	else:
		var nx := (x + 0.5 - (LUZ.x + 8.0)) / 150.0
		var ny := (y + 0.5 - 146.0) / 52.0
		d = sqrt(nx * nx + ny * ny)
	if d < 0.62:
		return 2
	if d < 1.5:
		return 1
	return 0

func pinta(c: Image, x: int, y: int, rampa: Array) -> void:
	if x >= 0 and y >= 0 and x < BW and y < BH:
		c.set_pixel(x, y, L.col(rampa[nivel(x, y) if x < STRIP_X else 0]))

func pegada_bg() -> Image:
	var c: Image = L.blank(BW, BH)
	# --- parede de reboco (lisa no meio) com barrado verde e rodapé
	for y in range(0, WALL_Y):
		for x in BW:
			var r := ["d1", "d2", "g0"]
			if y >= 66:
				r = ["gr0", "gr0", "gr1"]
			if y == 66:
				r = ["gr0", "gr1", "gr2"]
			if y == 67:
				r = ["ink", "d1", "gr0"]
			if y >= WALL_Y - 3:
				r = ["ink", "d1", "d2"]
			if y == WALL_Y - 3:
				r = ["d1", "d2", "g0"]
			pinta(c, x, y, r)
	# manchas do reboco só nas bordas (longe da parede do texto e da faixa da barra)
	for m in [[6, 10, 14, 4, -1], [30, 50, 9, 3, -1], [200, 14, 10, 3, -1]]:
		for y in range(m[1], m[1] + m[3]):
			for x in range(m[0], m[0] + m[2]):
				if (x == m[0] or x == m[0] + m[2] - 1) and (y == m[1] or y == m[1] + m[3] - 1):
					continue
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), m[4]))
	# --- o tatame: placas de EVA azul/verde em leve perspectiva (fileiras ficam mais altas para a frente)
	var linhas := [WALL_Y, 100, 110, 123, 140, 160, 180]
	for li in linhas.size() - 1:
		var y0: int = linhas[li]
		var y1: int = linhas[li + 1]
		for y in range(y0, y1):
			for x in BW:
				# emendas verticais convergindo para o meio de cima (perspectiva leve)
				var u := (float(x) - 122.0) / (1.0 + float(y - WALL_Y) * 0.010)
				var col_i := int(floor((u + 1056.0) / 48.0))
				var azul := (col_i + li) % 2 == 0
				var r: Array = ["b0", "b1", "b2"] if azul else ["d2", "gr0", "gr1"]
				if x >= STRIP_X:
					r = ["b0", "b0", "b0"]
				pinta(c, x, y, r)
				# emenda (risco escuro) entre placas; nada de emenda na faixa da barra
				var u2 := (float(x + 1) - 122.0) / (1.0 + float(y - WALL_Y) * 0.010)
				if x < STRIP_X - 1 and int(floor((u2 + 1056.0) / 48.0)) != col_i:
					c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))
			if y == y0 and li > 0:
				for x in STRIP_X:
					c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))
		# encaixe "quebra-cabeça" da placa: dentinhos na emenda horizontal
		if li > 0 and y0 + 1 < BH:
			for x in range(10, STRIP_X - 3, 24):
				for k in 3:
					c.set_pixel(x + k, y0 + 1, L.shade(c.get_pixel(x + k, y0 + 1), -1))
	# --- adereços: faixa de quimono no gancho (esquerda), garrafa d'água no rodapé, interruptor
	faixa_gancho(c, 20, 24)
	garrafa(c, 214, WALL_Y - 7)
	for y in range(40, 46):
		for x in range(196, 200):
			c.set_pixel(x, y, L.col("g2" if x < 199 else "g1"))
	c.set_pixel(197, 42, L.col("d2"))
	# --- sombras (chapadas, um tom abaixo): a dupla deitada e o Osmar
	sombra(c, PAIR.x + 18, PAIR.y, 48.0, 3.2)
	sombra(c, OSM.x + 2, OSM.y, 15.0, 2.4)
	# --- a lâmpada
	lampada(c)
	return c

func sombra(c: Image, cx: int, cy: int, rx: float, ry: float) -> void:
	for y in range(cy - 4, cy + 4):
		for x in range(int(cx - rx - 1), int(cx + rx + 2)):
			var nx := (x + 0.5 - cx) / rx
			var ny := (y + 0.5 - (cy - 0.5)) / ry
			if nx * nx + ny * ny <= 1.0 and x >= 0 and x < STRIP_X and y < BH:
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))

func faixa_gancho(c: Image, x0: int, y0: int) -> void:
	# gancho de metal e uma faixa branca de quimono pendurada em laço: duas pontas caindo, uma mais comprida
	var rows := [
		"..s....",
		".sKs...",
		"..W....",
		".WWc...",
		"WWcWc..",
		"WcWWc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"gg.Wc..",
		"Wc.Wc..",
		"Wc.Wc..",
		"Wc.gg..",
		"Wc.....",
		"Wc.....",
		"Wc.....",
	]
	var lg := {"W": "white", "c": "cream", "g": "g3", "s": "st2", "K": "st3"}
	var im: Image = L.blank(9, 21)
	for j in rows.size():
		for i in 7:
			var ch: String = rows[j][i]
			if ch != ".":
				im.set_pixel(1 + i, 1 + j, L.col(lg[ch]))
	L.blit(c, L.outlined(im, "ink"), x0 - 2, y0 - 2)

func garrafa(c: Image, x0: int, y0: int) -> void:
	# garrafa d'água de plástico azul encostada no rodapé (sobre o tatame), tampa branca
	var rows := [".ww.", ".ww.", "bBBb", "bBlb", "bBlb", "bBBb", "bBBb", "bBBb"]
	var lg := {"w": "white", "b": "b1", "B": "b2", "l": "b3"}
	var im: Image = L.blank(6, 10)
	for j in rows.size():
		for i in 4:
			var ch: String = rows[j][i]
			if ch != ".":
				im.set_pixel(1 + i, 1 + j, L.col(lg[ch]))
	L.blit(c, L.outlined(im, "ink"), x0 - 1, y0 - 1)

func lampada(c: Image) -> void:
	var x := int(LUZ.x)
	for y in range(0, 6):
		c.set_pixel(x, y, L.col("ink"))
	for y in range(6, 10):
		var w := (y - 6) + 2
		for k in range(-w, w + 1):
			var cor := "gr0" if k < w - 1 else "gr1"
			if y == 9:
				cor = "y1" if absi(k) < w - 1 else "gr1"
			if k == -w or k == w:
				cor = "ink"
			c.set_pixel(x + k, y, L.col(cor))
	for k in range(-1, 2):
		c.set_pixel(x + k, 10, L.col("y2"))
	c.set_pixel(x, 11, L.col("white"))
	for p in [Vector2i(-4, 12), Vector2i(4, 12), Vector2i(-6, 11), Vector2i(6, 11), Vector2i(0, 13)]:
		c.set_pixel(x + p.x, p.y, L.col("y1"))

# ================================================================== BARRA (corda vertical, nó, manga) e ÍCONE
## pegada_bar_track 12x120: uma faixa PRETA de quimono pendurada (costura em zigue-zague, ponta vermelha embaixo).
## pegada_bar_band 16x40 (2 quadros: solta / ENCAIXOU com a borda clara): o seu NÓ branco (faixa amarrada em volta da corda);
##   esticar só as linhas do meio (9-slice, margem 7 em cima e embaixo) até band_h x altura da barra.
## pegada_bar_sleeve 14x12 (2 quadros: normal / brilho): a MANGA do quimono azul dele (punho com a barra listrada).
func gera_barra() -> Dictionary:
	var track: Image = L.blank(12, 120)
	for y in 120:
		for x in range(2, 10):
			var cor := "d2" if x < 4 else ("d1" if x < 8 else "ink")
			if x == 4 or x == 5:
				cor = "g0" if (y % 4 < 2) else "d2"
			if y >= 100 and y < 110:
				cor = "r1" if x < 7 else "r0"
				if x < 4:
					cor = "r2"
			track.set_pixel(x, y, L.col(cor))
		# costuras (zigue-zague claro de 1 px, ritmo de 4)
		var sx := 6 + (1 if (y / 2) % 2 == 0 else 0)
		if y < 100 or y >= 110:
			track.set_pixel(sx, y, L.col("g0"))
		track.set_pixel(1, y, L.col("ink"))
		track.set_pixel(10, y, L.col("ink"))
	for x in range(1, 11):
		track.set_pixel(x, 0, L.col("ink"))
		track.set_pixel(x, 119, L.col("ink"))
	track.save_png(ASSETS + "minigame/pegada_bar_track.png")
	reg("pegada_bar_track", "minigame/pegada_bar_track.png", 12, 120, 1, 0.0, [0, 0], {"scale": K, "note":
		"Polimento 2f: a BARRA da Pegada = uma faixa preta de quimono pendurada na vertical (costura clara em zigue-zague, ponta "
		+ "vermelha perto do pé). Desenhar x2 = 24x240 (minigame_layout.pegada.bar). 0 = pé, 1 = topo da parte útil (y 2..117 nativos)."})
	var band := []
	# B1 do QA (o nó antigo, no meio de um "cartão" branco, lia como CAVEIRA): agora não há cartão. A peça é a própria
	# faixa com contorno na silhueta: o NÓ, mais largo que tudo, no 9-slice de CIMA (linhas 0-6, nunca estica), com uma prega
	# cruzada em diagonal (tons claros, assimétrica: nenhum buraco escuro); embaixo dele, a VOLTA enrolada na corda (x 1-6) e
	# as DUAS PONTAS caindo (x 10-11 e 13-14), com a corda preta aparecendo nos vãos. O MEIO (7-32, o que estica) só tem
	# listras VERTICAIS (a costura da faixa): esticar só alonga a volta e as pontas. Embaixo (33-39): a volta termina e as
	# pontas acabam em alturas diferentes, desfiadas.
	var no := [
		".KKKKKKKKKKKKKK.",   # 0
		"KWWWWWWWWWWWWWcK",   # 1  o nó: volta da frente, luz em cima
		"KWWWWccWWWWWWccK",   # 2  a prega cruzada desce da esquerda para a direita
		"KcWWWWWccWWWWcgK",   # 3
		"KgcWWWWWWccWWcgK",   # 4
		".KgcWWWWWWWccgK.",   # 5  o nó afina embaixo
		"KggggggK.KWcKWgK",   # 6  sombra do nó na volta; as pontas saem dele
	]
	var meio := "KWWcWWcK.KWcKWgK"   # 7..32: volta (2 costuras) | vão (corda) | ponta A | ponta B
	var pe := [
		"KWWcWWcK.KWcKWgK",   # 33
		"KWWcWWcK.KWcKWgK",   # 34
		"KccccccK.KWcKWgK",   # 35 dobra de baixo da volta
		".KKKKKK..KWcKWgK",   # 36 a volta acaba
		".........KWcKWKK",   # 37 a ponta B acaba (franja)
		".........KWcK.K.",   # 38
		"..........KK....",   # 39 franja da ponta A
	]
	var lg_no := {"W": "white", "c": "cream", "g": "g3", "K": "ink"}
	for fi in 2:
		var im: Image = L.blank(16, 40)
		for y in 40:
			var row: String = meio
			if y <= 6:
				row = no[y]
			elif y >= 33:
				row = pe[y - 33]
			for i in 16:
				var ch := row[i]
				if ch != ".":
					im.set_pixel(i, y, L.col(lg_no[ch]))
		if fi == 1:   # ENCAIXOU: o contorno de FORA acende (amarelo claro); os de dentro (entre volta e pontas) continuam escuros
			var acesa: Image = im.duplicate()
			for y in 40:
				for x in 16:
					if im.get_pixel(x, y) != L.col("ink"):
						continue
					var fora := false
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var qx: int = x + d.x
						var qy: int = y + d.y
						if qx < 0 or qy < 0 or qx >= 16 or qy >= 40 or im.get_pixel(qx, qy).a == 0.0:
							fora = true
					if fora:
						acesa.set_pixel(x, y, L.col("y1"))
			# e a luz de dentro do nó sobe um tom (brilho de "firme")
			for x in range(1, 15):
				if acesa.get_pixel(x, 1) == L.col("white"):
					acesa.set_pixel(x, 1, L.col("y2"))
			im = acesa
		band.append(im)
	P.strip(band).save_png(ASSETS + "minigame/pegada_bar_band.png")
	no_antes_depois(no_caveira(), band)
	reg("pegada_bar_band", "minigame/pegada_bar_band.png", 16, 40, 2, 0.0, [8, 20], {"scale": K, "nine_slice": [0, 7, 0, 7],
		"note": "Polimento 2f: a SUA FAIXA na barra = uma faixa BRANCA enrolada na corda, o NÓ (volta cruzada) em cima e as duas "
		+ "pontas caindo do lado direito (costura vertical; desfiadas embaixo). O nó fica no 9-slice de cima: esticar só alonga as pontas. "
		+ "Quadro 0 = solta; 1 = ENCAIXOU (firme há grip_s: borda clara). Desenhar x2 (32 px de largura) centrada na barra; "
		+ "altura = band_h x altura útil da barra: esticar só as linhas do meio (9-slice, 7 px nativos em cima e embaixo ficam). "
		+ "Branca porque o jogo ainda não tem graduação; se um dia tiver, trocar white/cream pela cor da faixa."})
	var manga := []
	for fi in 2:
		var im: Image = L.blank(14, 12)
		var rows := [
			"..KKKKKKK.....",
			".KbbbbbbbKK...",
			"KbBBBBBBBbbK..",
			"KbBBBlBBBBbbK.",
			"KbBBBBBBBBBbWK",
			"KbBBBBBlBBBbWK",
			"KbBBBBBBBBBbWK",
			"KbbBBBBBBBbbWK",
			".KbbbbbbbbbbWK",
			"..KKKKKKKKbWK.",
			"..........KK..",
			"..............",
		]
		var lg := {"K": "ink", "b": "b1", "B": "b2", "l": "b3", "W": "white"}
		if fi == 1:
			lg = {"K": "ink", "b": "b2", "B": "b3", "l": "white", "W": "y2"}
		for j in rows.size():
			for i in 14:
				var ch: String = rows[j][i]
				if ch != ".":
					im.set_pixel(i, j, L.col(lg[ch]))
		manga.append(im)
	P.strip(manga).save_png(ASSETS + "minigame/pegada_bar_sleeve.png")
	reg("pegada_bar_sleeve", "minigame/pegada_bar_sleeve.png", 14, 12, 2, 0.0, [7, 5], {"scale": K, "note":
		"Polimento 2f: o ENCAIXE na barra = a MANGA do quimono azul do parceiro (punho branco à direita, tecido com textura de "
		+ "trama). Quadro 0 = normal; 1 = brilho (dentro da sua faixa e encaixado). Pivô (7,5) = o ponto do encaixe; desenhar x2 "
		+ "sobre a corda. Azul + trama (manga) x branco + nó (sua faixa): cor e textura diferentes (daltonismo)."})
	return {"track": track, "band": band, "sleeve": manga}

## O nó ANTIGO (o do B1, que parecia caveira), refeito só para a imagem de antes/depois. Não vai para o jogo.
func no_caveira() -> Image:
	var out: Image = L.blank(32, 40)
	for fi in 2:
		var im: Image = L.blank(16, 40)
		for y in range(1, 39):
			for x in range(1, 15):
				var cor := "cream" if x < 11 else "g3"
				if x < 3:
					cor = "white"
				if y % 6 == 3 and x > 2 and x < 13:
					cor = "g3"
				im.set_pixel(x, y, L.col(cor))
		var no := ["cccccccccccccc", "...KKKKKKKK...", "..KwwwwwwwwK..", ".KwwwcwwwwwwK.", ".KwwwwcwwwwwK.", ".KwwwwwcwwwwK.",
			".KwwwwwwcwwwK.", ".KgwwwwwwcwgK.", "..KggwwwwggK..", "...KKwKKwKK...", "....KwKKwK....", "...KwwKKwwK...",
			"...KwK..KwK...", "....K....K....", "cccccccccccccc"]
		for j in no.size():
			for i in 14:
				var ch: String = no[j][i]
				if ch != ".":
					im.set_pixel(1 + i, 13 + j, L.col({"K": "ink", "w": "white", "c": "g3", "g": "g3"}[ch]))
		var borda := "ink" if fi == 0 else "y1"
		for y in 40:
			im.set_pixel(0, y, L.col(borda))
			im.set_pixel(15, y, L.col(borda))
		for x in 16:
			im.set_pixel(x, 0, L.col(borda))
			im.set_pixel(x, 39, L.col(borda))
		if fi == 1:
			for y in range(1, 39):
				im.set_pixel(1, y, L.col("y2"))
				im.set_pixel(14, y, L.col("y2"))
			for x in range(1, 15):
				im.set_pixel(x, 1, L.col("y2"))
				im.set_pixel(x, 38, L.col("y2"))
		L.blit(out, im, fi * 16, 0)
	return out

## 9-slice vertical do nó (margens 7 em cima e embaixo), altura nativa h
func estica_no(b: Image, h: int) -> Image:
	var col: Image = L.blank(16, h)
	L.blit(col, b.get_region(Rect2i(0, 0, 16, 7)), 0, 0)
	var mm: Image = b.get_region(Rect2i(0, 7, 16, 26))
	mm.resize(16, h - 14, Image.INTERPOLATE_NEAREST)
	L.blit(col, mm, 0, 7)
	L.blit(col, b.get_region(Rect2i(0, 33, 16, 7)), 0, h - 7)
	return col

## B1 do QA: antes/depois do nó, x4, sobre um pedaço da corda: quadros 0 e 1 em 40 px e esticados em band_h do nível 0
## (0,310) e do nível 5 (0,300) da barra de 232 px úteis na tela (= 36 e 35 px nativos).
func no_antes_depois(antes: Image, band: Array) -> void:
	var track: Image = Image.load_from_file(ASSETS + "minigame/pegada_bar_track.png")
	track.convert(Image.FORMAT_RGBA8)
	var k := 4
	var alturas := [40, int(round(0.31 * 232.0 / K)), int(round(0.30 * 232.0 / K))]
	var rot := ["40 PX", "NIVEL 0 (0,310)", "NIVEL 5 (0,300)"]
	var W := 2 * (3 * 2 * (20 * k) + 40)
	var H := 30 + 48 * k + 40
	var out: Image = L.blank(W, H)
	out.fill(L.col("d1"))
	L.text(out, "POLIMENTO 2F - NO DA FAIXA (PEGADA_BAR_BAND): ANTES (B1: PARECIA CAVEIRA) X DEPOIS. QUADRO 0 E 1 (ENCAIXOU), X4", 6, 4, "white", 1)
	var x := 8
	for lado in 2:
		L.text(out, "ANTES" if lado == 0 else "DEPOIS", x, 16, "y1" if lado == 1 else "r3", 1)
		for a in 3:
			for fi in 2:
				var src: Image = antes.get_region(Rect2i(fi * 16, 0, 16, 40)) if lado == 0 else band[fi]
				var no_img := estica_no(src, alturas[a])
				var cel: Image = L.blank(20, 48)
				L.blit(cel, track.get_region(Rect2i(0, 30, 12, 48)), 4, 0)
				L.blit(cel, no_img, 2, (48 - alturas[a]) / 2)
				L.blit(out, scaled(cel, k), x, 30)
				x += 20 * k + 4
			L.text(out, rot[a], x - 2 * (20 * k + 4), 30 + 48 * k + 4, "g3", 1)
		x += 32
	out.save_png(MOCK + "polimento2f_no_antes_depois.png")

func icon_pegada() -> Image:
	## punho fechado (pele) segurando a ponta de uma faixa branca que cai para baixo, no molde do icon_aparador_16
	var img: Image = L.blank(16, 16)
	var rows := [
		"..WWW.....",
		"..WWc.....",
		".sssss....",
		"slllsss...",
		"sllslls...",
		"SssSsss...",
		"SSsSsSs...",
		".SSSSS....",
		"..WWc.....",
		"..WWc.....",
		"..WWc.....",
		"...WWc....",
		"...WWc....",
	]
	var lg := {"W": "white", "c": "cream", "s": "sk1", "l": "sk2", "S": "sk0"}
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] != ".":
				L.P(img, 4 + i, 1 + j, lg[r[i]])
	var o: Image = L.outlined(img.get_region(Rect2i(0, 0, 16, 16)), "ink").get_region(Rect2i(1, 1, 16, 16))
	# traços de "puxão" (amarelo) à direita do punho
	for p in [Vector2i(11, 4), Vector2i(12, 4), Vector2i(11, 7), Vector2i(12, 7), Vector2i(13, 7)]:
		L.P(o, p.x, p.y, "y1")
	return o

# ================================================================== contrato da tela (1x, 640x360)
func layout() -> Dictionary:
	var pares := {}
	for nm in D.pares:
		pares[nm] = {"fighter": "fight_player_pegada_" + nm, "partner": "spar_partner_jj_pegada_" + nm}
	return {
		"_nota": "Polimento 2f (Diretor de Arte): contrato da tela da PEGADA (1x, 640x360). ESCALA x2: fundo 320x180 e folhas "
			+ "nativas desenhadas com escala 2 (nearest); pés/pontos abaixo já em pixels da tela. A barra e o HUD são do UI/UX "
			+ "(aqui as peças e a faixa reservada). Gerador: tools/art/make_arte_polimento2f.gd + poses_p2f.py + manifest_p2f.py. "
			+ "Prancha: docs/arte/mockups/polimento2f_prancha.png; detalhe: docs/fases/polimento2f-arte.md.",
		"bg": "pegada_bg", "scale": K, "pair_frame_size": [FW, FH], "pair_pivot": [int(PIV.x), int(PIV.y)],
		"pair_feet": [PAIR.x * K, PAIR.y * K], "osmar_feet": [OSM.x * K, OSM.y * K],
		"frame_topleft": {"pair": [PAIR.x * K - int(PIV.x) * K, PAIR.y * K - int(PIV.y) * K],
			"osmar": [OSM.x * K - int(OPIV.x) * K, OSM.y * K - int(OPIV.y) * K]},
		"frame_topleft_note": "canto do quadro na tela = pés - pivô x 2 (números pares: a grade de 2 px casa com o fundo).",
		"draw_order": "pegada_bg, Osmar, spar_partner_jj_pegada_<acao>, fight_player_pegada_<acao>[_glove_lN]_disc[_layered] (mesmo quadro), fx, HUD/barra.",
		"pairs": pares,
		"pairs_note": "Lutador e parceiro tocam SEMPRE o mesmo par e o mesmo quadro (o buraco do lutador só casa com o quadro do "
			+ "parceiro de mesmo índice). Ids do lutador sem sufixo: o jogo acrescenta a luva e _disc / _disc_layered, como no Choque.",
		"timing_note": "O ritmo vem do manifest (fps, contact_frames, hold_last, loop_count), nunca de constante na tela: pass/mount/"
			+ "finish = 3 quadros a 6 fps = 0,5 s = pass_s, contato no quadro 2; tap = 3 quadros a 9 fps, 3 voltas = 1,0 s (finish + tap "
			+ "= 1,5 s = break_s), contato no quadro 2 de cada volta (o da 3ª é a finalização); swept = quadro 0 por 0,2 s, contato no 1 "
			+ "e segura até hold_last 0,8 s = sweep_s. contact_point = relativo ao pivô do par, nativo: tela = pair_feet + contact_point x 2.",
		"sequence": D.sequencia,
		"bar_strip": [STRIP_X * K, 0, 640 - STRIP_X * K, 360],
		"bar_strip_note": "faixa LISA à direita (x >= 472): parede d1 e tatame b0 chapados. A barra vertical (24x240) e a barra da posição ficam aqui.",
		"bar": {"track": "pegada_bar_track", "band": "pegada_bar_band", "sleeve": "pegada_bar_sleeve", "rect": [544, 64, 24, 240],
			"useful_y": [68, 300], "position_bar": [580, 64, 6, 240],
			"note": "Sugestão: corda em [544, 64, 24, 240] (pegada_bar_track x2); útil de y 300 (0, pé) a 68 (1, topo). O nó "
				+ "(pegada_bar_band x2, 32 px de largura, 9-slice) centrado em x 556; a manga (pegada_bar_sleeve x2, pivô no ponto). "
				+ "Barra da posição fina à direita, degraus GUARDA/PASSAGEM/MONTADA em cima. Tudo dentro de bar_strip."},
		"text_wall": [128, 40, 320, 124],
		"text_wall_note": "parede lisa acima das cabeças (tela): PREPARAR e a frase em placa. Topo da cabeça mais alta da dupla: y ~180 "
			+ "(lutador ajoelhado/montado, parceiro por cima no raspado, punho dele no TEMPO); Osmar: y ~160 mas em x < 110, fora da parede. "
			+ "Deixar a placa acima de y 170.",
		"lamp": [int(LUZ.x) * K, 0, 2, 26],
		"osmar_actions": {"idle": "pegada_osmar_idle", "isso": "pegada_osmar_isso"},
		"osmar_note": "Osmar de joelhos à esquerda, de juiz, olhando a dupla (virado para a DIREITA). 'isso! bateu.' "
			+ "(pegada_osmar_finish) sai do head_anchor da folha isso, para cima e para a direita.",
	}

# ================================================================== PRÉVIA e PRANCHA
func cena(bg: Image, osm: Image, par: Image, lut: Image, extra := Callable()) -> Image:
	var im: Image = scaled(bg, K)
	if osm != null:
		L.blit(im, scaled(osm, K), (OSM.x - int(OPIV.x)) * K, (OSM.y - int(OPIV.y)) * K)
	if par != null:
		L.blit(im, scaled(par, K), (PAIR.x - int(PIV.x)) * K, (PAIR.y - int(PIV.y)) * K)
	if lut != null:
		L.blit(im, scaled(lut, K), (PAIR.x - int(PIV.x)) * K, (PAIR.y - int(PIV.y)) * K)
	if extra.is_valid():
		extra.call(im)
	return im

func par_cel(bg: Image, parf: Image, lutf: Image, k: int) -> Image:
	var r := Rect2i(PAIR.x - int(PIV.x), PAIR.y - int(PIV.y), FW, FH)
	var c: Image = bg.get_region(r)
	L.blit(c, parf, 0, 0)
	L.blit(c, lutf, 0, 0)
	return scaled(c, k)

func previa(bg: Image, parc: Dictionary, lut: Dictionary) -> void:
	var so := OS.get_environment("FC_PARES")
	var k := 3 if so == "" else 4
	var cols := 4 if so == "" else 2
	if so != "":
		var p2 := {}
		var l2 := {}
		for nm in so.split(","):
			p2[nm] = parc[nm]
			l2[nm] = lut[nm]
		parc = p2
		lut = l2
	var linhas := 0
	for nm in parc:
		linhas += int(ceil(float((parc[nm] as Array).size()) / cols))
	var W := cols * (FW * k + 4)
	var H := linhas * (FH * k + 14) + 4
	var out: Image = L.blank(W, H)
	out.fill(L.col("ink"))
	var y := 0
	for nm in parc:
		var fr: Array = parc[nm]
		for i in fr.size():
			var cx := (i % cols) * (FW * k + 4)
			var cy := y + (i / cols) * (FH * k + 14)
			L.text(out, "%s %d" % [(nm as String).to_upper(), i], cx + 2, cy + 2, "y1", 1)
			L.blit(out, par_cel(bg, fr[i], L.blank(FW, FH) if OS.get_environment("FC_SO_PARC") == "1" else lut[nm][i], k), cx, cy + 12)
		y += int(ceil(float(fr.size()) / cols)) * (FH * k + 14)
	out.save_png(OUT + "previa_pares.png")
	scaled(bg, 2).save_png(OUT + "previa_bg.png")

func rotulo(im: Image, s: String) -> void:
	L.R(im, 0, 0, 640, 14, "ink")
	L.text(im, s, 4, 3, "y1", 1)

## barra de mentira com as peças de verdade (só para a prancha; a montagem é do UI/UX)
func barra_fake(im: Image, barra: Dictionary, faixa_y: float, band_h: float, manga_y: float, firme: bool) -> void:
	L.blit(im, scaled(barra.track, K), 544, 64)
	var y_pe := 300.0
	var util := 232.0
	var h := int(round(band_h * util))
	var cy := int(round(y_pe - (faixa_y + band_h * 0.5) * util))
	var b: Image = barra.band[1 if firme else 0]
	var top := b.get_region(Rect2i(0, 0, 16, 7))
	var mid := b.get_region(Rect2i(0, 7, 16, 26))
	var bot := b.get_region(Rect2i(0, 33, 16, 7))
	var hn := maxi(h / K, 16)
	var col: Image = L.blank(16, hn)
	L.blit(col, top, 0, 0)
	var mm: Image = mid.duplicate()
	mm.resize(16, hn - 14, Image.INTERPOLATE_NEAREST)
	L.blit(col, mm, 0, 7)
	L.blit(col, bot, 0, hn - 7)
	L.blit(im, scaled(col, K), 556 - 16, cy - hn)
	var my := int(round(y_pe - manga_y * util))
	L.blit(im, scaled(barra.sleeve[1 if firme else 0], K), 556 - 7 * K, my - 5 * K)
	L.R(im, 580, 64, 6, 240, "ink")
	L.R(im, 581, 65 + 120, 4, 118, "gr2")

func prancha(bg: Image, parc: Dictionary, lut: Dictionary, osm: Dictionary, barra: Dictionary, icon: Image) -> void:
	var o0: Image = osm.pegada_osmar_idle[0]
	var cenas := []
	var defs: Array = D.prancha
	for d in defs:
		var nm: String = d[0]
		var i: int = d[1]
		var gs: String = d[3]
		var oi: Image = osm[d[4]][d[5]]
		var bb: Array = d[6]
		var c := cena(bg, oi, parc[nm][i], lut[nm + gs][i],
			func(im: Image) -> void: barra_fake(im, barra, bb[0], bb[1], bb[2], bb[3]))
		rotulo(c, d[2])
		cenas.append(c)
	var linhas := []
	for nm in D.pares:
		linhas.append([nm, parc[nm], lut[nm]])
	var k := 2
	var cols := 4
	var cel_w := FW * k + 4
	var cel_h := FH * k
	var alt := 0
	for l in linhas:
		alt += 16 + cel_h * int(ceil(float((l[1] as Array).size()) / cols))
	var W := 1280
	var nc := cenas.size()
	var H := 24 + int(ceil(nc / 2.0)) * 360 + 8 + alt + 16 + 5 * (FH * 2 + 4) + 300
	var out: Image = L.blank(W, H)
	out.fill(L.col("ink"))
	L.text(out, "POLIMENTO 2F - PEGADA (JIU-JITSU): ARTE PLACEHOLDER GERADA POR CODIGO, TUDO X2 (FUNDO 320X180, PAR 176X100)", 6, 6, "white", 1)
	for i in nc:
		L.blit(out, cenas[i], (i % 2) * 640, 24 + (i / 2) * 360)
	var y := 24 + int(ceil(nc / 2.0)) * 360 + 8
	for l in linhas:
		var fr: Array = l[1]
		L.text(out, "PAR %s  (%d QUADROS): spar_partner_jj_pegada_%s + fight_player_pegada_%s" % [(l[0] as String).to_upper(), fr.size(), l[0], l[0]], 6, y + 4, "y1", 1)
		y += 16
		for i in fr.size():
			var cx := (i % cols) * cel_w
			var cy := y + (i / cols) * cel_h
			L.blit(out, par_cel(bg, fr[i], l[2][i], k), cx, cy)
			L.text(out, str(i), cx + 4, cy + 4, "white", 1)
		y += cel_h * int(ceil(float(fr.size()) / cols))
	# as 5 luvas na montada
	L.text(out, "AS 5 LUVAS (MONTADA E RASPADO)", 6, y + 4, "y1", 1)
	y += 16
	var gi := 0
	for gs in GLOVES:
		L.blit(out, par_cel(bg, parc.mounted[0], lut["mounted" + gs][0], 2), (gi % 3) * cel_w, y + (gi / 3) * (FH * 2 + 4))
		gi += 1
	L.blit(out, par_cel(bg, parc.swept[1], lut["swept_glove_l4"][1], 2), 2 * cel_w, y + (FH * 2 + 4))
	y += 2 * (FH * 2 + 4)
	# Osmar
	L.text(out, "OSMAR DE JOELHOS (IDLE, ISSO!)  -  BARRA: CORDA, NO (SOLTO/ENCAIXOU), MANGA (NORMAL/BRILHO) X4  -  ICON_PEGADA_16 (1X, 4X)", 6, y + 4, "y1", 1)
	y += 16
	var ox := 0
	var ofundo: Image = scaled(bg.get_region(Rect2i(OSM.x - 56, OSM.y - 98, OW, OH)), 2)
	for id in ["pegada_osmar_idle", "pegada_osmar_isso"]:
		for f in osm[id]:
			L.blit(out, ofundo, ox, y)
			L.blit(out, scaled(f, 2), ox, y)
			ox += OW * 2 + 4
	y += OH * 2 + 8
	L.R(out, 0, y, 420, 260, "d1")
	L.blit(out, scaled(barra.track, 2), 8, y + 8)
	L.blit(out, scaled(barra.band[0], 4), 48, y + 8)
	L.blit(out, scaled(barra.band[1], 4), 120, y + 8)
	L.blit(out, scaled(barra.sleeve[0], 4), 200, y + 8)
	L.blit(out, scaled(barra.sleeve[1], 4), 270, y + 8)
	L.blit(out, icon, 340, y + 8)
	L.blit(out, scaled(icon, 4), 340, y + 30)
	y += 268
	out = out.get_region(Rect2i(0, 0, W, mini(y, H)))
	out.save_png(MOCK + "polimento2f_prancha.png")
	cenas[0].save_png(MOCK + "polimento2f_cena.png")
