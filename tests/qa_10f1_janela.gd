extends SceneTree
## QA 10f1, com janela (rodar com --position 1950,40 --max-fps 30 e APPDATA temporario): jogo de verdade no dojo.
## Confere: o APOSENTAR "respira" aos 10 min, os 6 pontos do rasgo (capturas), o hover real do sinal (linhas na tela), HUD do dojo.
const SAIDA := "C:/Users/deivi/AppData/Local/Temp/claude/4ea5d9e6a0b1fa65/ba632f0d-dc81-4067-8465-81b47bdd6b21/scratchpad/janela/"

var gs: Node
var cena: Node


func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(SAIDA)
	gs = root.get_node("GameState")
	gs.inicializar("user://test/qa10f1_janela/", "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte("boxing", 1)
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.dinheiro = 1000000.0
	gs.fight_day = -1
	gs.fama = 20000
	gs.treino = 3.0e13
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await _esperar(0.6)
	gs._ultimo_comentario = -1000.0
	print("MUDAR via API: ", gs.mudar())
	var t_ini := Time.get_ticks_msec()
	var vistos := []
	var s_prev := -1.0
	var ultimo := ""
	for i in 150:
		await _esperar(0.2)
		var id := str(cena._balao.id) if cena._balao.ativo() else ""
		var id_gs := str(gs._balao.get("id", ""))
		var s_now := float(gs.dojo_estado.s)
		if id != ultimo:
			print("t=%.1fs balao '%s' s=%.2f" % [(Time.get_ticks_msec() - t_ini) / 1000.0, id, s_now])
			ultimo = id
			if id == "cl_primeiro_dojo" and not vistos.has(id):
				await _foto("01_fala1")
			vistos.append(id)
		if id != "" and s_prev >= 0.0 and absf(s_now - s_prev) > 0.0001 and ultimo == id:
			print("   RELOGIO ANDOU COM FALA ABERTA (%s, gs._balao='%s'): +%.3f" % [id, id_gs, s_now - s_prev])
		s_prev = s_now
		if vistos.has("cl_primeiro_dojo_3") and id == "":
			break
		if i > 80:
			break
	print("fim das falas: t=%.1fs s=%.2f" % [(Time.get_ticks_msec() - t_ini) / 1000.0, float(gs.dojo_estado.s)])
	await _foto("01_chegada_logo_depois")
	# 10 min
	gs.dojo_estado = {"base": gs.dojo_estado.base, "s": 599.0}
	await _esperar(3.0)
	var barra: Node = cena.get_node("BarraBaixo") if cena.has_node("BarraBaixo") else null
	print("s agora=", gs.dojo_estado.s, " dica show=", gs.dica_aposentar().get("show"))
	if barra != null:
		var cores := []
		for i in 8:
			await _esperar(0.17)
			cores.append(snapped(barra._aposentar.modulate.r, 0.01))
		print("modulate.r do APOSENTAR ao longo de 1,4 s: ", cores)
	await _foto("02_aviso_10min")
	# rasgo nos 6 pontos
	var sala: Node = cena.get_node("Sala")
	var d = sala._dojo
	for i in 6:
		d._parar_rasgo()
		gs._dojo.ao_critico_do_clique({"critico": true})
		await _esperar(0.14)
		var r: Rect2 = d.retangulo_do_rasgo()
		print("rasgo ", i + 1, " rect=", r, " quadro=", d._rasgo.frame)
		await _foto("03_rasgo_%d" % (i + 1))
		await _esperar(1.0)
	# hover real do sinal
	var rs: Rect2 = d.retangulo_do_sinal()
	sala._hover_em(rs.get_center())
	await _esperar(0.5)
	var inst = load("res://ui/dica.gd").instancia
	print("dica visivel=", inst.visible if inst != null else null)
	await _foto("04_hover_sinal_real")
	# tira o save de teste
	gs.apagar_save()
	quit()


func _esperar(s: float) -> void:
	await create_timer(s).timeout


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(SAIDA + nome + ".png")
