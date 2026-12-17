extends RefCounted
## Estados do ui_audit.gd: Fase 11b (Vitória final, foto, créditos, revanche, pôster no menu). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).
## A renda é a REAL do robô (_montar da 10f2: ~2x10^11/s). As cenas tocam de verdade no CenaPlayer (automatico = false) e param no instante pedido.

const NOMES := [
	"f11b_creditos_3", "f11b_creditos_16", "f11b_creditos_40", "f11b_creditos_60",
	"f11b_cena_v3_ko", "f11b_cena_v3_sub", "f11b_cena_v3_pontos", "f11b_cena_v4", "f11b_cena_v7", "f11b_cena_k2", "f11b_cena_k7", "f11b_cena_e2",
	"f11b_lutar_final", "f11b_lutar_revanche", "f11b_previa_revanche", "f11b_previa_revanche_treinou", "f11b_revanche_vitoria", "f11b_revanche_derrota",
	"f11b_john_esteirinha", "f11b_john_hover",
	"f11b_foto_dojo", "f11b_foto_garagem", "f11b_foto_academia", "f11b_foto_centro", "f11b_foto_templo", "f11b_janela_foto",
	"f11b_mural_selo", "f11b_menu_cartaz", "f11b_botao_destaque",
]
const NOS_DOJO := ["doj_margin", "doj_pencil", "doj_ring", "doj_day"]

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


## Dojo com a renda real, carreira 3 e a 1ª vitória dada (`won` vitórias; `tipo` ko|submission|points). Marco gravado só se `marco`.
func _pos_vitoria(won: int, tipo: String = "ko", marco: bool = true) -> void:
	au._f10f2._montar(NOS_DOJO, 650.0)
	au.gs.permanente["career_number"] = 3
	au.gs.final_voltar()
	au.gs.permanente["final_john"] = {"won": won, "lost": 0, "first_win_campaign": 3, "win_kind": tipo,
		"photo": {"campaign": 3, "name": "Bento", "look": null, "art": "boxing"}}
	au.gs.escola["milestones"]["cena_reencontro_final"] = {"t": 1}
	if marco:
		au.gs.escola["milestones"]["cena_vitoria_final"] = {"t": 2}


func _rodar_fase11b() -> void:
	if not _alguma():
		return
	await _creditos()
	await _cenas()
	await _revanche()
	await _sala()
	await _telas()


# ---------------------------------------------------------------------------------------------- créditos

func _gens(n: int) -> Array:
	var r: Array = [{"campaign": 1, "name": "John", "look": null, "art": "boxing", "kind": "first", "beat_john": false}]
	for i in range(2, n):
		r.append({"campaign": i, "name": ["Ana", "Rui", "Bia", "Tom", "Lia", "Davi"][i % 6] + str(i), "look": null, "art": "boxing", "kind": "disciple", "beat_john": i == 3})
	return r


func _achar_passo(no: Variant, tipo: String) -> Dictionary:
	if no is Dictionary:
		if str(no.get("type", "")) == tipo:
			return no
		for v in no.values():
			var r := _achar_passo(v, tipo)
			if not r.is_empty():
				return r
	elif no is Array:
		for v in no:
			var r := _achar_passo(v, tipo)
			if not r.is_empty():
				return r
	return {}


func _creditos() -> void:
	var cena: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cutscenes/creditos.json"))
	var passo: Dictionary = _achar_passo(cena.steps, "credits")
	for q in [["f11b_creditos_3", 3], ["f11b_creditos_16", 16], ["f11b_creditos_40", 40], ["f11b_creditos_60", 60]]:
		if not au._quer(q[0]):
			continue
		_pos_vitoria(1)
		await au._abrir()
		await au._esperar(0.4)
		au._estado = q[0]
		au._exigir(not passo.is_empty(), q[0], "o passo credits existe em creditos.json")
		var c = au._cena._cena_ui._creditos  # o mesmo nó das cenas reais (um só registro no placar de ignore)
		var ev: Dictionary = passo.duplicate(true)
		ev["dados"] = {"generations": _gens(int(q[1])), "school_text": "A ESCOLA SEGUE.", "title": "FIGHTCLICKER"}
		c.iniciar(ev)
		c.set_process(false)
		for t in [1.0, 9.0, 17.5]:
			c.ir_para(t)
			await au._esperar(0.15)
			await au._ver("%s_t%d" % [q[0], int(t)])
		c.limpar()


# ---------------------------------------------------------------------------------------------- as cenas

## Toca a cena e para em `t` segundos (relógio da cena). A cadeia vai até a cena `alvo` (vitoria_final, creditos, fim_epilogo).
func _tocar_ate(alvo: String, t: float, tipo: String = "ko") -> void:
	_pos_vitoria(1, tipo, false)
	await au._abrir()
	await au._esperar(0.5)
	var cu = au._cena._cena_ui
	cu.player.automatico = false
	cu.player.ler_teclado = false
	cu.tocar_fim(false)
	var guarda := 0
	while str(cu.player.cena.get("id", "")) != alvo and guarda < 4000:
		guarda += 1
		if cu.player.ativa:
			cu.player.avancar(0.1)
		await au.process_frame
	while float(cu.player._t) < t - 0.001 and cu.player.ativa:
		cu.player.avancar(minf(0.05, t - float(cu.player._t)))
	if alvo == "creditos":
		cu._creditos.set_process(false)
		cu._creditos.ir_para(t)  # o fio tem relógio próprio (tempo real): põe no instante da cena
	await au._esperar(1.0)  # o papel, o balão e a digitação andam em tempo real


func _cenas() -> void:
	var casos := [["f11b_cena_v3_ko", "vitoria_final", 4.2, "ko"], ["f11b_cena_v3_sub", "vitoria_final", 4.2, "submission"], ["f11b_cena_v3_pontos", "vitoria_final", 4.2, "points"],
		["f11b_cena_v4", "vitoria_final", 6.4, "ko"], ["f11b_cena_v7", "vitoria_final", 15.0, "ko"], ["f11b_cena_k2", "creditos", 3.5, "ko"],
		["f11b_cena_k7", "creditos", 18.8, "ko"], ["f11b_cena_e2", "fim_epilogo", 1.4, "ko"]]
	for q in casos:
		if not au._quer(q[0]):
			continue
		await _tocar_ate(q[1], float(q[2]), q[3])
		au._estado = q[0]
		var cu = au._cena._cena_ui
		au._exigir(str(cu.player.cena.get("id", "")) == q[1], q[0], "a cena %s está tocando" % q[1])
		await au._ver(q[0])
		cu.player.pular()
		await au._esperar(0.3)


# ---------------------------------------------------------------------------------------------- revanche

func _revanche() -> void:
	# B1: o LUTAR da prévia (ÚLTIMA LUTA e REVANCHE) tem de chegar na luta (clica o botão de verdade, pelo sinal dele)
	for q in [["f11b_lutar_final", false], ["f11b_lutar_revanche", true]]:
		if not au._quer(q[0]):
			continue
		if q[1]:
			_pos_vitoria(1)
		else:
			au._f11a._no_dojo(650.0)
		await au._abrir()
		await au._esperar(0.4)
		var fl := _fluxo()
		if q[1]:
			fl.abrir_revanche()
		else:
			fl.abrir_previa_final()
		await au._esperar(0.6)
		au._estado = q[0]
		au._exigir(au._eh(fl.janela, "JanelaPreviaFinal"), au._estado, "a prévia abre")
		if fl.janela != null:
			fl.janela.lutar_pedido.emit()
			await au._esperar(0.6)
		au._exigir(fl.tela.visible and fl.janela == null, au._estado, "LUTAR leva à luta (tela visível=%s janela=%s)" % [str(fl.tela.visible), str(fl.janela)])
		await au._ver(q[0])
		fl.tela.encerrar()
	for q in [["f11b_previa_revanche", false], ["f11b_previa_revanche_treinou", true]]:
		if not au._quer(q[0]):
			continue
		_pos_vitoria(1 if not q[1] else 7)
		if q[1]:  # treinou muito: a prévia ganha a linha "ELE TAMBÉM TREINOU." (a janela cresce 12 px)
			au.gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
			au.gs._recalcular_bonus()
		await au._abrir()
		await au._esperar(0.4)
		var fl := _fluxo()
		fl.abrir_revanche()
		await au._esperar(0.6)
		au._estado = q[0]
		au._exigir(au._eh(fl.janela, "JanelaPreviaFinal"), au._estado, "a prévia da revanche abre")
		await au._ver(q[0])
	for q in [["f11b_revanche_vitoria", true], ["f11b_revanche_derrota", false]]:
		if not au._quer(q[0]):
			continue
		_pos_vitoria(1)
		await au._abrir()
		await au._esperar(0.4)
		var fl := _fluxo()
		var info: Dictionary = {"kind": "rematch", "win": q[1], "win_title": "REVANCHE VENCIDA", "win_count_text": "2 VITÓRIAS SOBRE O JOHN",
			"short": {"kind": "ko", "text": "Um soco que você não viu."}, "reason": "faltou fôlego", "tip": "Treine mais", "defeat_text": ""}
		fl._abrir_final(info, q[1])
		await au._esperar(0.6)
		au._estado = q[0]
		au._exigir(au._eh(fl.janela, "JanelaFinal"), au._estado, "a janela da revanche abre")
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------- sala

func _sala() -> void:
	for q in [["f11b_john_esteirinha", false], ["f11b_john_hover", true]]:
		if not au._quer(q[0]):
			continue
		_pos_vitoria(1)
		await au._abrir()
		await au._esperar(1.2)
		au._estado = q[0]
		var sala = au._cena._sala
		au._exigir(sala._dojo.john_visivel(), q[0], "o John mais velho aparece na esteirinha do dojo")
		if q[1]:
			var r: Rect2 = sala._dojo.retangulo_do_john()
			sala._hover_em(r.get_center())
			await au._esperar(0.8)
		await au._ver(q[0])
	var locais := {"f11b_foto_dojo": "dojo", "f11b_foto_garagem": "garage", "f11b_foto_academia": "gym", "f11b_foto_centro": "center", "f11b_foto_templo": "temple"}
	for nome in locais:
		if not au._quer(nome):
			continue
		_pos_vitoria(1)
		au.gs.local_id = locais[nome]
		au.painel_modo = "fechado"  # a loja do dojo em outro local mostra cartões de lá: fora do foco desta prova (a foto na parede)
		await au._abrir()
		au.painel_modo = "fixo"
		await au._esperar(0.8)
		au._estado = nome
		var sala = au._cena._sala
		sala._atualizar_parede()
		au._exigir(sala._foto_final != null, nome, "o nó da foto existe")
		await au._esperar(0.3)
		await au._ver(nome)
	if au._quer("f11b_janela_foto"):
		_pos_vitoria(1)
		await au._abrir()
		await au._esperar(0.4)
		_fluxo().abrir_janela_foto()
		await au._esperar(0.6)
		au._estado = "f11b_janela_foto"
		au._exigir(au._eh(_fluxo().janela, "JanelaFoto"), au._estado, "a janela da foto abre")
		await au._ver("f11b_janela_foto")


# ---------------------------------------------------------------------------------------------- mural, menu, botão

func _telas() -> void:
	if au._quer("f11b_mural_selo"):
		_pos_vitoria(1)
		au.gs.escola["roster"] = [{"campaign": 1, "kind": "first", "name": "John Bullet", "look": null, "end": "retire", "wins": 4, "belt": true,
			"art": "", "opponent": "", "legacy_gained": 100, "honor": 15},
			{"campaign": 2, "kind": "disciple", "name": "Rui", "look": null, "end": "retire", "wins": 3, "belt": false, "art": "boxing", "opponent": "", "legacy_gained": 10, "honor": 6},
			{"campaign": 3, "kind": "disciple", "name": "Bento", "look": null, "end": "retire", "wins": 22, "belt": true, "art": "boxing", "opponent": "", "legacy_gained": 10, "honor": 6}]
		au.gs.escola["mentors"] = ["first"]
		await au._abrir()
		await au._esperar(0.4)
		var fl := _fluxo()
		var j = load("res://ui/janela_mural.gd").new()
		fl._abrir(j)
		j.abrir_com(false)
		await au._esperar(0.6)
		au._estado = "f11b_mural_selo"
		await au._ver("f11b_mural_selo")
	if au._quer("f11b_menu_cartaz"):
		_pos_vitoria(3)
		au._estado = "f11b_menu_cartaz"
		var foto: Dictionary = au.gs.foto_final()
		au._novo_jogo()
		var m = load("res://ui/menu_principal.gd").new()
		m.dados_teste = {"tem_save": true, "camadas": [], "dojo": true, "templo": true, "foto_final": foto, "volume_geral": 0.8, "volume_efeitos": 0.5, "tela_cheia": false}
		m.animar = false
		au._cena = m
		au.root.add_child(m)
		await au.process_frame
		m.ir_para_ms(860.0)
		await au._esperar(0.2)
		au._exigir(m.find_child("CartazFotoFinal", true, false) != null, au._estado, "o cartaz da foto está na parede do menu")
		au._exigir(m.find_child("JohnNoMenu", true, false) != null, au._estado, "o John mais velho está parado no menu do dojo")
		await au._ver("f11b_menu_cartaz")
	if au._quer("f11b_botao_destaque"):
		_pos_vitoria(1)
		await au._abrir()
		await au._esperar(1.3)
		au._estado = "f11b_botao_destaque"
		var a: Dictionary = au.gs.acao_principal()
		au._exigir(str(a.mode) == "retire" and bool(a.highlight), au._estado, "PASSAR O POSTO grande em destaque na campanha da vitória (%s)" % str(a))
		await au._ver("f11b_botao_destaque")
