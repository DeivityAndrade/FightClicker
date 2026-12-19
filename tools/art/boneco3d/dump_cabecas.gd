extends SceneTree
## Exporta as cabeças desenhadas do jogo para tools/art/boneco3d/cabecas.json, que o gerador do boneco 3D carimba.
## Fonte única continua sendo personagem_lib.gd e make_sprites_elenco.gd: mudou uma cabeça lá, rode isto de novo.
##   godot --headless --path . --script res://tools/art/boneco3d/dump_cabecas.gd
## Só lê os geradores antigos (não grava sprite nenhum). `rows` já vem com bigode, barba e faixa do personagem aplicados.

const SAIDA := "res://tools/art/boneco3d/cabecas.json"
const ELENCO := ["opp_warmup", "opp_strong", "opp_fast", "opp_tank", "opp_gym_1", "opp_gym_2", "opp_reg_1", "opp_reg_2", "opp_reg_3",
	"opp_james", "opp_nac_1", "opp_nac_2", "opp_nac_champ"]


func _init() -> void:
	var lib: GDScript = load("res://tools/art/pixel_lib.gd")
	var pers: GDScript = load("res://tools/art/personagem_lib.gd")
	var l = lib.new()
	var p = pers.new(l)
	var out := {"_gerado": "por tools/art/boneco3d/dump_cabecas.gd; não editar à mão"}
	out["primeiro"] = _cabeca(p, p.build(p.identidade("primeiro")))
	out["padrao"] = _cabeca(p, p.build({}))
	for corte in pers.CUT_ORDER:
		out["disc_" + corte] = _cabeca(p, p.build(p.cut_opts(corte)))
		var faixa: Dictionary = p.cut_opts(corte)
		faixa["disc_band"] = true
		out["disc_" + corte + "_faixa"] = _cabeca(p, p.build(faixa))
	# O elenco é um SceneTree cujo _init gera sprites: copia o texto sem o _init, só para usar opp_def e make_opp_build.
	var fonte: String = load("res://tools/art/make_sprites_elenco.gd").source_code
	var copia := GDScript.new()
	copia.source_code = fonte.substr(0, fonte.find("\nfunc _init() -> void:")).replace("extends SceneTree", "extends RefCounted")
	var erro := copia.reload()
	assert(erro == OK, "make_sprites_elenco.gd mudou de formato")
	var e = copia.new()
	e.L = l
	e.P = p
	for oid in ELENCO:
		out[oid] = _cabeca(p, e.make_opp_build(oid))
	var f := FileAccess.open(SAIDA, FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "\t", true) + "\n")
	f.close()
	print("cabecas.json: %d cabeças" % (out.size() - 1))
	quit()


func _cabeca(p, b: Dictionary) -> Dictionary:
	var normal: Array = p.head_rows(b, "side", "normal")
	var rostos := {}
	for nome in b.faces_side:
		var linhas: Array = p.head_rows(b, "side", nome)
		var muda := {}
		for j in linhas.size():
			if linhas[j] != normal[j]:
				muda[str(j)] = linhas[j]
		rostos[nome] = muda
	var leg := {}
	var bruta: Dictionary = p.head_legend(b)
	for k in bruta:
		leg[k] = bruta[k] if bruta[k] is String else (bruta[k] as Color).to_html(false)
	return {"rows": normal, "faces": rostos, "anchor": [b.head_anchor_side.x, b.head_anchor_side.y], "legend": leg}
