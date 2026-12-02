extends RefCounted
## Estados do ui_audit.gd: Polimento 1a (números flutuantes: normal pequeno, só o crítico grande, sem sopa).
## Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

var au


func _init(auditor) -> void:
	au = auditor


func _quer_p1a() -> bool:
	for n in ["p1a_sala_sopa", "p1a_bjj_sopa", "p1a_luta_sopa", "p1a_bjj_chao", "p1a_bjj_chao_l0", "p1a_bjj_chao_centro"]:
		if au._quer(n):
			return true
	return false


## [{texto, escala, grande}] dos números vivos de uma lista de Sala.Numero.
func _vivos(lista: Array) -> Array:
	var r: Array = []
	for n in lista:
		if n.ativo:
			r.append({"texto": str(n._principal.text), "escala": float(n._principal.scale.x), "grande": bool(n.grande)})
	return r


## Regra do P1a: só o crítico (grande) passa de 1x; o resto fica pequeno, e a sopa é limitada.
func _conferir(nome: String, vivos: Array) -> void:
	var normais := 0
	for v in vivos:
		if bool(v.grande):
			au._exigir(float(v.escala) >= 2.0, nome, "crítico deveria sair grande: '%s'" % v.texto)
		else:
			normais += 1
			au._exigir(float(v.escala) <= 1.0, nome, "número normal saiu grande (%.1fx): '%s'" % [float(v.escala), v.texto])
	au._exigir(normais <= load("res://ui/ui_tema.gd").NUM_MAX_NORMAIS, nome, "sopa de números: %d normais vivos (máx %d)" % [normais, load("res://ui/ui_tema.gd").NUM_MAX_NORMAIS])


func _rodar_p1a() -> void:
	if not _quer_p1a():
		return
	# --- Sala: clique rápido + Metrônomo ligado, aparelho de 1 atributo (soco) e de 3 atributos (Jiu-jitsu) ---
	for q in [["p1a_sala_sopa", false], ["p1a_bjj_sopa", true]]:
		if not au._quer(q[0]):
			continue
		au._novo_jogo()
		if q[1]:
			au._academia("bjj", ["treadmill", "jump_rope", "grappling_dummy"], 3000.0, "grappling_dummy")
		au.gs.nivel_metronomo = 3
		au.gs.dados.crit_chance = 0.12
		au.gs.dados.base_training = 100.0
		await au._abrir()
		await au._esperar(0.3)
		var sala: Node = au._cena.get_node("Sala")
		for i in 28:  # ~7 cliques por segundo, com um auto-soco do Metrônomo a cada 2 cliques
			au.gs.clicar()
			if i % 2 == 0:
				au.gs.auto_socar()
			await au._esperar(0.14)
		_conferir(q[0], _vivos(sala._numeros))
		await au._ver(q[0])
		au.gs.dados.crit_chance = 0.0
	await _chao_jj()
	# --- Luta: uma saraivada de golpes normais com um crítico no meio ---
	if au._quer("p1a_luta_sopa"):
		var achada = au._achar_luta(true, true)
		au._novo_jogo()
		au.gs.atributos = achada.atr
		await au._abrir()
		au.gs.rng.seed = int(achada.k)
		var fluxo: Node = au._cena.get_node("Fluxo")
		fluxo.abrir_previa()
		await au._esperar(0.3)
		fluxo.janela.lutar_pedido.emit()
		await au._esperar(0.25)
		var tela: Node = fluxo.tela
		tela._clock = 3.0
		await au._esperar(0.3)
		for i in 14:
			var p := Vector2(300 + (i % 5) * 14, 245 - (i % 3) * 5)
			if i == 7:
				tela._numero_de_dano(757800.0, "crit", false, p)
			else:
				tela._numero_de_dano(2400.0 + i * 37.0, "hit", false, p)
			await au._esperar(0.05)
		var vivos := _vivos(tela._numeros)
		_conferir("p1a_luta_sopa", vivos)
		var tem_crit := false
		for v in vivos:
			tem_crit = tem_crit or bool(v.grande)
		au._exigir(tem_crit, "p1a_luta_sopa", "o crítico não pode sumir no meio da sopa")
		await au._ver("p1a_luta_sopa")


## Polimento 1 (Artista de Personagens): jogo de chão do Jiu-jitsu no foco do boneco. 1º clique = entrada (de pé até a
## guarda), depois uma passagem por clique (raspou, passou, montou, finalizou, puxou para a guarda) e, parado, a respiração.
## O número sai no quadro de contato (não no clique). Grava <estado>_tira.png: a sala recortada em cada contato + parado.
func _chao_jj() -> void:
	for q in [["p1a_bjj_chao", "gym", 1], ["p1a_bjj_chao_l0", "gym", 0], ["p1a_bjj_chao_centro", "center", 1]]:
		if not au._quer(q[0]):
			continue
		au._novo_jogo()
		au._academia("bjj", ["treadmill", "jump_rope", "grappling_dummy"], 3000.0, "grappling_dummy")
		for lv in 6:
			au.gs.niveis_melhoria["grappling_dummy"] = lv
			if au.gs.nivel_visual("grappling_dummy") >= int(q[2]):
				break
		if q[1] == "center":
			au.gs.local_id = "center"
			au.gs.permanente["center_reached"] = true
		au.gs.dados.crit_chance = 0.0
		au.gs.dados.base_training = 100.0
		await au._abrir()
		await au._esperar(0.3)
		au._estado = q[0]
		var sala: Node = au._cena.get_node("Sala")
		au._exigir(str(sala._lutador.nome_sprite).begins_with("fighter_idle"), q[0], "antes do 1º clique o lutador está de pé: %s" % sala._lutador.nome_sprite)
		var cortes: Array = []
		for i in 6:
			var antes := _vivos(sala._numeros).size()
			au.gs.clicar()
			if i == 0:
				au._exigir(_vivos(sala._numeros).size() == antes, q[0], "o número espera o quadro de contato")
			await au._esperar(0.11)
			au._exigir(str(sala._lutador.nome_sprite).begins_with("fighter_jj_"), q[0], "clique %d: lutador no chão, na passagem ou já parado na posição (%s)" % [i, sala._lutador.nome_sprite])
			au._exigir(str(sala._boneco.nome_sprite).contains("_jj_") and str(sala._boneco.nome_sprite).begins_with("grappling_dummy_l%d" % int(q[2])), q[0], "clique %d: boneco junto (%s)" % [i, sala._boneco.nome_sprite])
			au._exigir(not q[1] == "center" or str(sala._boneco.nome_sprite).ends_with("_center"), q[0], "no centro o boneco é o _center")
			au._exigir(int(sala._jj_pos) == (0 if i == 0 else i % 5), q[0], "clique %d: posição %d" % [i, int(sala._jj_pos)])
			au._exigir(_vivos(sala._numeros).size() > antes or antes >= 3, q[0], "clique %d: o número saiu no contato" % i)
			cortes.append(await _corte_sala())
			await au._esperar(0.45)
		await au._esperar(0.8)
		au._exigir(str(sala._lutador.nome_sprite).begins_with("fighter_jj_hold") and sala._lutador.esta_tocando(), q[0], "parado: respira na posição (%s)" % sala._lutador.nome_sprite)
		cortes.append(await _corte_sala())
		if not au.sem_captura and cortes[0] != null:
			var w: int = cortes[0].get_width()
			var h: int = cortes[0].get_height()
			var tira := Image.create(w * cortes.size(), h, false, Image.FORMAT_RGBA8)
			for k in cortes.size():
				tira.blit_rect(cortes[k], Rect2i(0, 0, w, h), Vector2i(k * w, 0))
			tira.save_png(au.saida.path_join(str(q[0]) + "_tira.png"))
		await au._ver(q[0])


## Recorte 1x (base 640x360) da sala em volta do tatame do boneco: x 250..410, y 196..296.
func _corte_sala() -> Variant:
	if au.sem_captura:
		return null
	await au.process_frame
	await RenderingServer.frame_post_draw
	var img: Image = au.root.get_texture().get_image()
	if img == null or img.is_empty():
		return null
	var k := float(img.get_width()) / 640.0
	var c: Image = img.get_region(Rect2i(int(250 * k), int(196 * k), int(160 * k), int(100 * k)))
	c.resize(160, 100, Image.INTERPOLATE_NEAREST)
	return c
