extends SceneTree
## QA 10f2, com janela (rodar com --position 1950,40 --max-fps 30 e APPDATA temporario): o botao PASSAR O POSTO na cena de verdade.
## Confere: os 4 estados com captura (e a diferenca de pixels calmo x destaque), a janela aberta no exato momento dos 10 min,
## um clique so nunca passa o posto, o Espaco nao aciona o botao, a volta para LUTAR! depois de passar o posto.
const SAIDA := "C:/Users/deivi/AppData/Local/Temp/claude/4ea5d9e6a0b1fa65/ba632f0d-dc81-4067-8465-81b47bdd6b21/scratchpad/janela10f2/"

var gs: Node
var cena: Node
var falhas := 0


func _ck(ok: bool, msg: String) -> void:
	print(("OK    " if ok else "FALHOU ") + msg)
	if not ok:
		falhas += 1


func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(SAIDA)
	gs = root.get_node("GameState")
	gs.inicializar("user://test/qa10f2_janela/", "res://data/config.json")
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
	var barra: Node = cena.get_node("BarraBaixo")
	var fluxo: Node = cena.get_node("Fluxo")
	# fora do dojo (templo): LUTAR! igual
	_ck(barra._lutar.visible and not barra._posto.visible and barra._aposentar.visible, "fora do dojo: LUTAR! e icone do canto visiveis, PASSAR grande escondido")
	await _foto("00_templo")
	print("MUDAR: ", gs.mudar())
	gs._balao = {}
	for i in 40:
		await _esperar(0.25)
		if not gs.tem_balao() and not gs.acoes_bloqueadas():
			break
	gs.dojo_estado = {"base": gs.dojo_estado.base, "s": 30.0}
	await _esperar(1.4)
	_ck(gs.no_dojo(), "no dojo")
	_ck(barra._posto.visible and not barra._lutar.visible and not barra._aposentar.visible, "dojo: PASSAR grande visivel, LUTAR e icone escondidos")
	_ck(not barra._posto.disabled, "dojo calmo: habilitado (falas acabadas)")
	var rect: Rect2 = barra._posto.get_global_rect()
	var calmo := await _foto("01_calmo")
	# Espaco nao aciona o botao
	var ev := InputEventKey.new()
	ev.keycode = KEY_SPACE
	ev.physical_keycode = KEY_SPACE
	ev.pressed = true
	Input.parse_input_event(ev)
	await _esperar(0.3)
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await _esperar(0.3)
	_ck(fluxo.janela == null and gs.no_dojo(), "Espaco nao abre a confirmacao nem passa o posto")
	# 599,95 s: abre a janela exatamente antes dos 10 min e deixa o relogio passar
	gs.dojo_estado = {"base": gs.dojo_estado.base, "s": 599.95}
	await _esperar(0.05)
	barra._posto.pressed.emit()
	await _esperar(0.5)
	_ck(fluxo.janela != null, "clique abre a confirmacao")
	_ck(gs.no_dojo(), "um clique so nao passa o posto")
	_ck(barra._posto.disabled, "com a confirmacao aberta: botao apagado")
	await _esperar(1.6)
	print("s depois de 2 s com a janela aberta: ", gs.dojo_estado.s)
	_ck(float(gs.dojo_estado.s) >= 600.0, "o relogio passou dos 600 s com a janela aberta")
	_ck(barra._posto.disabled, "janela aberta passando os 10 min: botao continua apagado")
	_ck(bool(gs.acao_principal().highlight), "acao_principal ja em destaque")
	await _foto("02_janela_aberta")
	# VOLTAR
	var nao := _achar_botao(fluxo.janela, "VOLTAR")
	_ck(nao != null, "achou o botao VOLTAR")
	if nao != null:
		nao.pressed.emit()
	await _esperar(0.7)
	_ck(fluxo.janela == null, "VOLTAR fecha a confirmacao")
	_ck(not barra._posto.disabled, "fechou a janela: botao habilitado de novo")
	await _esperar(1.3)
	var aviso := await _foto("03_aviso")
	# diferenca de pixels do botao calmo x aviso
	var dif := _diferenca(calmo, aviso, rect)
	print("pixels diferentes no botao calmo x aviso: ", dif, " de ", int(rect.size.x * rect.size.y))
	_ck(dif > 0.25, "destaque se distingue do calmo (fracao de pixels diferentes %.2f)" % dif)
	var cor_calmo := _cor_media(calmo, rect)
	var cor_aviso := _cor_media(aviso, rect)
	print("cor media calmo=", cor_calmo, " aviso=", cor_aviso)
	# volta completa
	gs.dojo_estado = {"base": gs.dojo_estado.base, "s": 2400.0}
	await _esperar(1.4)
	await _foto("04_completo")
	_ck(bool(gs.acao_principal().done), "volta completa")
	# a confirmacao de verdade: PASSAR
	barra._posto.pressed.emit()
	await _esperar(0.5)
	var sim := _achar_botao(fluxo.janela, "PASSAR")
	_ck(sim != null and gs.no_dojo(), "janela com o botao PASSAR; ainda no dojo")
	if sim != null:
		sim.pressed.emit()
	await _esperar(1.0)
	_ck(not gs.no_dojo() or gs.tem_fim_pendente(), "confirmou: o posto foi passado (fim pendente=%s)" % str(gs.tem_fim_pendente()))
	await _foto("05_fim")
	# nova carreira: volta o LUTAR!
	gs.nova_carreira()
	await _esperar(0.05)
	var vis_logo: bool = barra._lutar.visible
	await _esperar(1.4)
	_ck(barra._lutar.visible and not barra._posto.visible and barra._aposentar.visible, "nova carreira: LUTAR! e icone de volta, PASSAR grande some (logo apos: LUTAR visivel=%s)" % str(vis_logo))
	print("INFO destaque residual do botao grande: ", barra._posto_destaque)
	await _foto("06_nova_carreira")
	print("TOTAL FALHAS: ", falhas)
	gs.apagar_save()
	quit(1 if falhas > 0 else 0)


func _achar_botao(no: Node, texto: String) -> Button:
	if no == null:
		return null
	if no is Button:
		for c in no.get_children():
			if c is Label and str(c.text) == texto:
				return no
		if str(no.text) == texto:
			return no
	for c in no.get_children():
		var r := _achar_botao(c, texto)
		if r != null:
			return r
	return null


func _esperar(s: float) -> void:
	await create_timer(s).timeout


func _foto(nome: String) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(SAIDA + nome + ".png")
	return img


func _escala(img: Image) -> float:
	return float(img.get_width()) / 640.0


func _diferenca(a: Image, b: Image, r: Rect2) -> float:
	var k := _escala(a)
	var n := 0
	var tot := 0
	for y in range(int(r.position.y * k), int((r.position.y + r.size.y) * k)):
		for x in range(int(r.position.x * k), int((r.position.x + r.size.x) * k)):
			tot += 1
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.15:
				n += 1
	return float(n) / maxf(1.0, float(tot))


func _cor_media(a: Image, r: Rect2) -> Color:
	var k := _escala(a)
	var s := Color(0, 0, 0, 0)
	var tot := 0
	for y in range(int(r.position.y * k), int((r.position.y + r.size.y) * k)):
		for x in range(int(r.position.x * k), int((r.position.x + r.size.x) * k)):
			s += a.get_pixel(x, y)
			tot += 1
	return s / float(maxi(1, tot))
