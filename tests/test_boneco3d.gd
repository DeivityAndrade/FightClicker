extends "res://tests/test_base.gd"
## Folhas do boneco 3D (manifest_boneco3d.json por cima do manifest.json): arquivos, medidas, quadros que as telas pedem,
## camadas do guarda-roupa e a chave que devolve a arte de antes.

const CAMINHO := "res://assets/sprites/manifest_boneco3d.json"
const BASE := "res://assets/sprites/manifest.json"
## Quadros que as telas tocam por número fixo (sala.gd e tela_luta.gd).
const MINIMO := {"fight_player_idle": 4, "fight_player_tired": 4, "fight_player_victory": 4, "fight_player_block": 3,
	"fighter_idle": 4, "fighter_punch": 4, "fighter_rope": 7, "rope_l0_swing": 7, "rope_l0_swing_back": 7, "opp_tank_idle": 4, "opp_tank_tired": 4,
	"opp_tank_victory": 4, "opp_tank_block": 3}

var U: GDScript
var D: GDScript


func rodar_testes() -> void:
	U = load("res://ui/ui_tema.gd")
	D = load("res://ui/disc_visual.gd")
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE)).sprites
	_teste_chave(base)
	for ficha: String in m.fichas:
		checar(bool(m.ligado.get(ficha, false)), "%s: ficha ligada" % ficha)
		_teste_folhas(ficha, m.fichas[ficha], base)
	_teste_minimos()
	_teste_camadas()


## Ligada troca a folha; desligada ou sem arquivo, o manifest fica exatamente como era.
func _teste_chave(base: Dictionary) -> void:
	var pasta := pasta_limpa("boneco3d")
	for ligado: bool in [true, false]:
		var caminho := pasta + "m_%s.json" % ligado
		var f := FileAccess.open(caminho, FileAccess.WRITE)
		f.store_string(JSON.stringify({"ligado": {"x": ligado}, "fichas": {"x": {"fighter_idle": {"file": "nova"}}}}))
		f.close()
		var man := {"sprites": base.duplicate(true)}
		U._por_cima(man, caminho)
		if ligado:
			checar_igual(man.sprites.fighter_idle, {"file": "nova"}, "ficha ligada troca a folha")
			checar(man.sprites.size() == base.size(), "ficha ligada não mexe nas outras folhas")
		else:
			checar(man.sprites == base, "ficha desligada devolve a arte de antes")
	var intacto := {"sprites": base.duplicate(true)}
	U._por_cima(intacto, pasta + "nao_existe.json")
	checar(intacto.sprites == base, "sem o arquivo, o manifest fica como era")


func _teste_folhas(ficha: String, folhas: Dictionary, base: Dictionary) -> void:
	var ruins: Array[String] = []
	for nome: String in folhas:
		var s: Dictionary = folhas[nome]
		var n := int(s.frames)
		var arquivos: Array = [s.file]
		if s.has("layers"):
			var c: Dictionary = s.layers
			arquivos += [c.body, c.socks, c.band, c.front_mask] + c.top.values() + c.head.values() + c.school_symbol.values()
		for a: String in arquivos:
			if not ResourceLoader.exists(a):
				ruins.append("%s: falta %s" % [nome, a])
				continue
			var t := load(a) as Texture2D
			if t.get_size() != Vector2(n * int(s.frame_size[0]), int(s.frame_size[1])):
				ruins.append("%s: tamanho de %s" % [nome, a])
		if not base.has(nome):
			ruins.append(nome + ": não existe no jogo")
		if int(s.get("hit_frame", 0)) >= n or int(s.get("ground_frame", 0)) >= n:
			ruins.append(nome + ": quadro de contato fora da folha")
		if s.has("hands") and (s.hands as Array).size() != n:
			ruins.append(nome + ": mãos por quadro")
		if s.has("anchors") and (s.anchors as Array).size() != n:
			ruins.append(nome + ": âncoras por quadro")
		if base.get(nome, {}).get("positions", {}) != s.get("positions", {}):
			ruins.append(nome + ": posição na sala mudou")
		if U.sprite(nome) != s:
			ruins.append(nome + ": o jogo não está usando a folha")
	checar(ruins.is_empty(), "%s: %d folhas certas %s" % [ficha, folhas.size(), str(ruins.slice(0, 8))])


func _teste_minimos() -> void:
	for nome: String in MINIMO:
		checar(int(U.sprite(nome).get("frames", 0)) >= int(MINIMO[nome]), "%s tem os quadros que a tela pede" % nome)


## A montagem do jogo com o visual padrão e regata branca = folha _disc pronta, pixel a pixel; e cada peça do guarda-roupa muda a imagem.
func _teste_camadas() -> void:
	var m: Dictionary = U.manifest().by_data_id.disciple_palette
	for nome: String in ["fighter_idle", "fighter_run", "fighter_rope", "fight_player_jab_glove_l3", "fight_player_ko_knees"]:
		var padrao: Dictionary = (m.default as Dictionary).merged({"hair_style": "short", "top": "none", "headband": "none", "socks": "none"}, true)
		var pronto: Image = (load(str(U.sprite(nome + "_disc").file)) as Texture2D).get_image()
		var montado: Image = D.textura(nome + "_disc_layered", padrao, false).get_image()
		var de_regata: Image = D.textura(nome + "_disc_layered", padrao.merged({"top": "tank"}, true), false).get_image()
		checar(_diferentes(pronto, de_regata) == 0, "%s: camadas montadas = folha pronta (%d px diferentes)" % [nome, _diferentes(pronto, de_regata)])
		for troca: Array in [["hair_style", "bun"], ["hair_style", "buzz"], ["hair_style", "volume"], ["top", "tank"], ["top", "tee"], ["socks", "on"], ["headband", "band"]]:
			var look := padrao.duplicate()
			look[troca[0]] = troca[1]
			checar(_diferentes(D.textura(nome + "_disc_layered", look, false).get_image(), montado) > 0, "%s: %s %s aparece" % [nome, troca[0], troca[1]])


func _diferentes(a: Image, b: Image) -> int:
	if a.get_size() != b.get_size():
		return -1
	var n := 0
	for y in a.get_height():
		for x in a.get_width():
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if p.a8 != q.a8 or (p.a8 > 0 and p != q):
				n += 1
	return n
