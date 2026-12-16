extends RefCounted
## Estados do ui_audit.gd: Fase 10f1 (DOJO NO FIM DA REALIDADE, "Página em branco"). O MUDAR do templo (sem o dono vencido, sem dinheiro, pronto), a chegada (a vista sem
## HUD por ~1,5 s e as 3 falas do Osmar), a sala do dojo (O COMPASSO com 0 unidades e com 25 + 4 reforços), o bloco VOLTA DA VITÓRIA (normal, aviso dos 10 min,
## VOLTA COMPLETA), o rasgo do crítico (os 6 pontos fora do alvo e dos números; quadro aberto), o hover do sinal, a tela de fim com a linha da volta e o menu com a vista.
## Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd). Reaproveita a montagem do templo de `estados_9c1.gd`.

const NOMES := [
	"f10f1_mudar_travado", "f10f1_mudar_faltando", "f10f1_mudar", "f10f1_chegada", "f10f1_fala_osmar",
	"f10f1_compasso_zero", "f10f1_compasso_cheio", "f10f1_volta", "f10f1_volta_aviso", "f10f1_volta_completa",
	"f10f1_rasgo", "f10f1_sinal_hover", "f10f1_fim_volta", "f10f1_menu", "f10f1_menu_sem_dojo",
]
const DONO := "opp_sec_demonio"
const FICHA := {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}
const POTE := 64780  # o pote da chegada medido pelo Designer (B)
const ALVO := Rect2(273, 150, 98, 142)  # a zona do alvo do design (o clique mira dentro dela)
const REFORCOS := ["compass_up_1", "compass_up_2", "compass_up_3", "compass_up_4"]

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _sala() -> Node:
	return au._cena.get_node("Sala")


func _painel() -> Node:
	return au._cena.get_node("PainelLoja")


func _tela() -> Rect2:
	return Rect2(0, 0, 640, 360)


## Carreira no templo (ou já no dojo) com o dono do torneio vencido nesta campanha (`dono_vencido`) e o dinheiro pedido.
## `local` "temple" = a mudança está à vista; "dojo" = já chegou, com `compasso` unidades, `reforcos` reforços e `segundos` de sala.
func _montar(local: String, dinheiro: float, dono_vencido: bool = true, compasso: int = 0, reforcos: int = 0, segundos: float = 0.0, treino: float = 2.0e13) -> void:
	au._f9c1._montar("boxing", "temple", dinheiro, 25, 4, true, treino)
	var gs = au.gs
	gs.permanente["secret"] = {DONO: FICHA.duplicate()}
	gs.indice_escada = gs.lutas.indice_adversario(DONO) + (1 if dono_vencido else 0)
	gs._escola._gravar_marco("secret_owner_won", {}, false)
	if local == "dojo":
		gs.local_id = "dojo"
		gs.permanente["dojo_reached"] = true
		gs.permanente["dojo_campaign"] = 3
		gs._escola._gravar_marco("dojo_arrival", {}, false)
		gs.escola["lines_seen"]["cl_primeiro_dojo"] = 3
		gs.geradores["dojo_compass"] = compasso
		var lista: Array = gs.reforcos_comprados.duplicate()
		for i in reforcos:
			lista.append(REFORCOS[i])
		gs.reforcos_comprados = lista
		gs.dojo_estado = {"base": POTE, "s": segundos}
	gs._academia._atualizar_passiva()
	gs._recalcular_bonus()


func _texto_do(no: Node) -> String:
	return au._f9c1._cartao_texto(no)


func _rodar_fase10f1() -> void:
	if not _alguma():
		return
	await _mudar()
	await _chegada()
	await _sala_do_dojo()
	await _volta()
	await _rasgo()
	await _sinal()
	await _fim()
	await _menu()


# ---------------------------------------------------------------------------------------------
# MUDAR (templo -> dojo)
# ---------------------------------------------------------------------------------------------

func _mudar() -> void:
	if au._quer("f10f1_mudar_travado"):
		_montar("temple", 5.0e6, false)
		await au._abrir()
		au._estado = "f10f1_mudar_travado"
		au._exigir(au._botao_mudar() == null, au._estado, "sem o dono do torneio vencido nesta campanha não existe botão MUDAR")
		au._exigir(not au.gs.no_dojo(), au._estado, "o jogo continua no templo")
		await au._ver("f10f1_mudar_travado")
	for q in [["f10f1_mudar_faltando", 500000.0, "missing"], ["f10f1_mudar", 1500000.0, "ready"]]:
		if not au._quer(q[0]):
			continue
		_montar("temple", float(q[1]))
		await au._abrir()
		au._estado = q[0]
		var m: Dictionary = au.gs.mudanca()
		au._exigir(str(m.get("state", "")) == q[2], au._estado, "estado da mudança %s (esperava %s)" % [str(m.get("state", "")), q[2]])
		var b: Button = au._botao_mudar()
		au._exigir(b != null, au._estado, "o botão MUDAR do dojo existe")
		if b != null:
			au._exigir(b.disabled == (q[2] == "missing"), au._estado, "botão %s" % ("apagado" if q[2] == "missing" else "aceso"))
			var t := _texto_do(b.get_parent())
			au._exigir(t.contains("DOJO"), au._estado, "o cartão diz o dojo: %s" % t)
			au._exigir(t.contains("X32") or t.contains("x32"), au._estado, "o cartão diz o multiplicador x32: %s" % t)
			au._exigir(t.contains("COMPASSO"), au._estado, "o cartão promete O COMPASSO: %s" % t)
			if q[2] == "missing":
				au._exigir(t.contains("FALTA"), au._estado, "o cartão apagado diz quanto falta: %s" % t)
		var tp := _texto_do(au._cena.get_node("PainelProxima"))
		au._exigir(tp.contains("DOJO"), au._estado, "o HUD pede a travessia para o dojo: %s" % tp)
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Chegada: a vista, o MUDAR e as 3 falas
# ---------------------------------------------------------------------------------------------

func _chegar() -> bool:
	_montar("temple", 1500000.0)
	await au._abrir()
	au.gs._ultimo_comentario = -1000.0
	var b: Button = au._botao_mudar()
	au._exigir(b != null and not b.disabled, au._estado, "o MUDAR está aceso")
	if b == null:
		return false
	b.pressed.emit()
	await au._esperar(0.2)
	return true


func _conferir_dojo(nome: String) -> void:
	au._estado = nome
	var sala := _sala()
	au._exigir(au.gs.no_dojo(), nome, "o jogo está no dojo (%s)" % au.gs.local_id)
	au._exigir(sala._dojo != null and sala._dojo.visible, nome, "o cenário do dojo está visível")
	au._exigir(sala._bg.visible and sala._bg_nome == "dojo_bg", nome, "o fundo é o dojo_bg (%s)" % sala._bg_nome)
	au._exigir(not sala._cenario.visible, nome, "o cenário do templo some")
	au._exigir(not sala._lampada.visible, nome, "a lâmpada não aparece")
	au._exigir(au.gs.texto_hud_local() == "TREINO x32", nome, "HUD do treino: %s" % au.gs.texto_hud_local())
	for ap in au.gs.aparelhos_da_carreira():
		var id := str(ap.id)
		if au.gs.aparelho_montado(id):
			var a = sala._anim_do(id)
			if a != null and a.visible:
				au._exigir(str(a.nome_sprite).ends_with("_dojo"), nome, "o aparelho %s usa a folha do dojo (%s)" % [id, str(a.nome_sprite)])
	au._exigir(not sala._dojo.sinal_em(Vector2(-10, -10)) and sala._dojo.retangulo_do_sinal().size != Vector2.ZERO, nome, "o sinal do último desafio está no cenário")


func _chegada() -> void:
	if not (au._quer("f10f1_chegada") or au._quer("f10f1_fala_osmar")):
		return
	au._estado = "f10f1_chegada"
	if not await _chegar():
		return
	au._exigir(au.gs.local_id == "dojo", au._estado, "mudou para o dojo (%s)" % au.gs.local_id)
	au._exigir(au.gs.cena_sala == "", au._estado, "a chegada ao dojo não toca cena")
	au._exigir(au.gs.marco("dojo_arrival"), au._estado, "o marco dojo_arrival foi gravado")
	au._exigir(bool(au.gs.permanente.get("dojo_reached", false)), au._estado, "permanent.dojo_reached gravado")
	au._exigir(au.gs.dinheiro >= 499999.0 and au.gs.dinheiro <= 500001.0, au._estado, "pagou $1.000.000 (sobra %s)" % str(au.gs.dinheiro))
	au._exigir(au._botao_mudar() == null, au._estado, "depois da chegada o cartão da mudança some")
	_conferir_dojo("f10f1_chegada")
	var hud: Control = au._cena.get_node("Hud")
	au._exigir(hud.modulate.a < 0.1, au._estado, "na chegada a interface some para a vista aparecer (alfa %.2f)" % hud.modulate.a)
	if au._quer("f10f1_chegada"):
		await au._ver("f10f1_chegada")  # a vista inteira, sem HUD
	await au._esperar(2.4)
	au._exigir(hud.modulate.a > 0.99, au._estado, "depois da vista a interface volta (alfa %.2f)" % hud.modulate.a)
	_compasso_na_tela(au._estado)
	if au._quer("f10f1_fala_osmar"):
		au._estado = "f10f1_fala_osmar"
		var ids: Array = au.gs.chegada_do_dojo().first_lines
		au._exigir(ids.size() == 3, au._estado, "a 1ª chegada tem 3 balões (%d)" % ids.size())
		for i in ids.size():
			var guarda := 0.0
			while not (au._balao().ativo() and str(au._balao().id) == str(ids[i])) and guarda < 16.0:
				await au._esperar(0.2)
				guarda += 0.2
			au._exigir(au._balao().ativo() and str(au._balao().id) == str(ids[i]), au._estado, "o balão %d (%s) abre na ordem" % [i + 1, str(ids[i])])
			if not au._balao().ativo():
				break
			au._balao().completar()
			await au._esperar(0.3)
			au._exigir(str(au._balao().speaker) == "coach", au._estado, "quem fala é o Osmar (%s)" % str(au._balao().speaker))
			au._checar_balao(au._estado, "coach")
			if i == 1:
				await au._ver("f10f1_fala_osmar")
			await au._esperar(2.0)


## O cartão do COMPASSO aparece inteiro dentro da janela da aba EQUIPE, sem o jogador rolar.
func _compasso_na_tela(nome: String) -> void:
	var p = _painel()
	var item: Dictionary = p._gens.get("dojo_compass", {})
	au._exigir(not item.is_empty() and item.cartao.visible, nome, "o cartão do COMPASSO existe na aba EQUIPE")
	if item.is_empty():
		return
	var topo: float = float(item.cartao.position.y) - float(p._rolagem)
	var base: float = topo + float(item.cartao.size.y)
	au._exigir(topo >= 0.0 and base <= float(p.ALTURA_JANELA), nome, "o cartão do COMPASSO aparece inteiro sem rolar (topo %.0f, base %.0f, janela %.0f)" % [topo, base, float(p.ALTURA_JANELA)])


# ---------------------------------------------------------------------------------------------
# A sala do dojo
# ---------------------------------------------------------------------------------------------

func _sala_do_dojo() -> void:
	if au._quer("f10f1_compasso_zero"):
		_montar("dojo", 1.0e6, true, 0, 0)
		await au._abrir()
		await au._esperar(0.5)
		_conferir_dojo("f10f1_compasso_zero")
		_compasso_na_tela(au._estado)
		var item: Dictionary = _painel()._gens.get("dojo_compass", {})
		au._exigir(not item.is_empty() and item.has("novo") and item.novo.visible, au._estado, "com 0 unidades o cartão traz a etiqueta NOVO")
		au._exigir(not _sala()._dojo._compasso.visible, au._estado, "sem unidades não há compasso na sala")
		await au._ver("f10f1_compasso_zero")
	if au._quer("f10f1_compasso_cheio"):
		_montar("dojo", 1.0e6, true, 25, 4)
		au.gs.niveis_melhoria["bag"] = 7
		await au._abrir()
		await au._esperar(0.6)
		_conferir_dojo("f10f1_compasso_cheio")
		var d = _sala()._dojo
		au._exigir(d._compasso.visible, au._estado, "com 25 unidades o compasso está na sala")
		var rodas := 0
		for r in d._rodas:
			if r.visible:
				rodas += 1
		au._exigir(rodas == 4, au._estado, "com 25 unidades as 4 rodas estão no chão (%d)" % rodas)
		var item2: Dictionary = _painel()._gens.get("dojo_compass", {})
		au._exigir(not item2.is_empty() and not item2.novo.visible, au._estado, "com unidades a etiqueta NOVO some")
		await au._ver("f10f1_compasso_cheio")


# ---------------------------------------------------------------------------------------------
# VOLTA DA VITÓRIA
# ---------------------------------------------------------------------------------------------

func _volta() -> void:
	var casos := [["f10f1_volta", 150.0], ["f10f1_volta_aviso", 650.0], ["f10f1_volta_completa", 2400.0]]
	for q in casos:
		if not au._quer(q[0]):
			continue
		_montar("dojo", 1.0e6, true, 12, 2, float(q[1]))
		await au._abrir()
		await au._esperar(0.4)
		au._estado = q[0]
		var v: Dictionary = au.gs.volta_vitoria()
		au._exigir(bool(v.get("show", false)), au._estado, "o bloco VOLTA DA VITÓRIA existe")
		var bloco: Node = au._cena.get_node("PainelProxima")
		var t := _texto_do(bloco)
		au._exigir(t.contains("VOLTA DA VIT"), au._estado, "o bloco diz o título: %s" % t)
		au._exigir(not t.contains("CAMPANHA"), au._estado, "no dojo o bloco não é mais CAMPANHA COMPLETA: %s" % t)
		match q[0]:
			"f10f1_volta":
				au._exigir(t.contains("LEGADO") and t.contains("MIN"), au._estado, "a linha mostra o Legado e o ritmo por minuto: %s" % t)
			"f10f1_volta_aviso":
				au._exigir(bool(v.hint) and t.contains("PRESSA"), au._estado, "aos 10 min a linha vira o aviso: %s" % t)
				au._exigir(bool(au.gs.dica_aposentar().get("show", false)), au._estado, "o APOSENTAR ganha o destaque da dica")
			"f10f1_volta_completa":
				au._exigir(bool(v.done) and t.contains("COMPLETA"), au._estado, "aos 40 min diz VOLTA COMPLETA: %s" % t)
		for c in bloco.find_children("*", "ColorRect", true, false):
			au._exigir(_tela().encloses(c.get_global_rect()), au._estado, "a barrinha cabe na tela")
		au._exigir(_tela().encloses(bloco.get_global_rect()), au._estado, "o bloco cabe na tela")
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Rasgo do crítico (6 pontos) e sinal
# ---------------------------------------------------------------------------------------------

func _rasgo() -> void:
	if not au._quer("f10f1_rasgo"):
		return
	_montar("dojo", 1.0e6, true, 12, 2, 30.0)
	await au._abrir()
	await au._esperar(0.4)
	au._estado = "f10f1_rasgo"
	var sala := _sala()
	var d = sala._dojo
	# cliques de verdade para haver números na tela
	sala._clique_em(Vector2(336, 222))
	sala._clique_em(Vector2(340, 222))
	await au._esperar(0.1)
	var numeros: Array[Rect2] = []
	for n in sala._numeros:
		var r: Rect2 = n.retangulo()
		if r.size != Vector2.ZERO:
			numeros.append(r)
	# o crítico normal não rasga; o crítico do clique rasga; o auto-soco não
	d._parar_rasgo()
	au.gs._dojo.ao_critico_do_clique({"critico": false})
	au._exigir(not d.rasgo_aberto(), au._estado, "clique normal não rasga o papel")
	au.gs._dojo.ao_critico_do_clique({"critico": true, "critico_real": true, "auto": true})
	au._exigir(not d.rasgo_aberto(), au._estado, "auto-soco crítico não rasga o papel")
	var vistos: Array = []
	for i in 7:
		au.gs._dojo.ao_critico_do_clique({"critico": true, "critico_real": true})
		au._exigir(d.rasgo_aberto(), au._estado, "o crítico %d rasga o papel" % (i + 1))
		var r: Rect2 = d.retangulo_do_rasgo()
		vistos.append(r.position)
		au._exigir(not r.intersects(ALVO), au._estado, "o rasgo %d não cobre o alvo (%s)" % [i + 1, au._fmt(r)])
		au._exigir(_tela().encloses(r), au._estado, "o rasgo %d cabe na tela (%s)" % [i + 1, au._fmt(r)])
		for nr in numeros:
			au._exigir(not r.intersects(nr.grow(2.0)), au._estado, "o rasgo %d não cobre os números do clique" % (i + 1))
		await au._esperar(0.02)
	au._exigir(vistos[0] == vistos[6], au._estado, "o rodízio dá a volta nos 6 pontos")
	au._exigir(float(au.gs.rasgo_do_dojo().tear_s) <= 1.0, au._estado, "o rasgo fecha em até 1 s (%.2f)" % float(au.gs.rasgo_do_dojo().tear_s))
	await au._esperar(0.2)
	au.gs._dojo.ao_critico_do_clique({"critico": true, "critico_real": true})
	await au._esperar(0.12)  # quadro 2 (aberto)
	au._exigir(d._rasgo.frame == 1, au._estado, "o quadro aberto do rasgo está na tela (quadro %d)" % d._rasgo.frame)
	await au._ver("f10f1_rasgo")
	await au._esperar(1.0)
	au._exigir(not d.rasgo_aberto(), au._estado, "o rasgo fecha sozinho")


func _sinal() -> void:
	if not au._quer("f10f1_sinal_hover"):
		return
	_montar("dojo", 1.0e6, true, 12, 2, 30.0)
	await au._abrir()
	await au._esperar(0.4)
	au._estado = "f10f1_sinal_hover"
	var sala := _sala()
	var r: Rect2 = sala._dojo.retangulo_do_sinal()
	au._exigir(_tela().encloses(r), au._estado, "o sinal cabe na tela: %s" % au._fmt(r))
	au._exigir(not r.intersects(ALVO), au._estado, "o sinal não cobre o alvo")
	var tip: String = sala._dojo.texto_sinal()
	au._exigir(tip != "" and not tip.contains("\n"), au._estado, "o hover do sinal tem 1 linha: %s" % tip)
	au._exigir(tip.length() <= 44, au._estado, "o hover do sinal tem até 44 letras (%d)" % tip.length())
	var antes: int = au.gs.marcos_gravados().size() if au.gs.has_method("marcos_gravados") else 0
	sala._hover_em(r.get_center())
	await au._esperar(0.5)
	var dica = au._dica_inst()
	var linhas_reais := 0
	if dica != null and dica._caixa != null:
		for l in dica._caixa.find_children("*", "Label", true, false):
			if l.visible and str(l.text) != "":
				linhas_reais += 1
	au._exigir(linhas_reais == 1, au._estado, "a dica real do sinal tem 1 linha na tela (%d)" % linhas_reais)
	au._exigir(sala._dojo._sinal.frame == 1, au._estado, "o sinal acende no hover")
	au._exigir(not au.gs.marco("dojo_sign_seen"), au._estado, "o hover não grava marco")
	if au.gs.has_method("marcos_gravados"):
		au._exigir(au.gs.marcos_gravados().size() == antes, au._estado, "o hover não grava nada")
	await au._ver("f10f1_sinal_hover")


# ---------------------------------------------------------------------------------------------
# Tela de fim e menu
# ---------------------------------------------------------------------------------------------

func _fim() -> void:
	if not au._quer("f10f1_fim_volta"):
		return
	_montar("dojo", 1.0e6, true, 12, 2, 650.0)
	var gs = au.gs
	var esperado: int = gs._dojo.legado_da_volta()
	gs.aposentar()
	await au._abrir()
	await au._esperar(0.9)
	au._estado = "f10f1_fim_volta"
	au._exigir(esperado > 0, au._estado, "a volta somou Legado (%d)" % esperado)
	var linha := str(gs.textos_fim().get("dojo_lap_line", ""))
	au._exigir(linha.contains("VOLTA DA VIT"), au._estado, "a conta do fim traz a linha da volta: %s" % linha)
	var fl: Node = au._cena.get_node("Fluxo")
	var achou := false
	if fl.janela != null:
		for l in fl.janela.find_children("VoltaDaVitoria", "Label", true, false):
			achou = true
			au._exigir(_tela().encloses(l.get_global_rect()), au._estado, "a linha da volta cabe na tela")
		au._exigir(_tela().encloses(fl.janela.painel.get_global_rect()), au._estado, "a janela de fim cabe na tela")
	au._exigir(achou, au._estado, "a linha VOLTA DA VITÓRIA aparece na tela de fim")
	await au._ver("f10f1_fim_volta")


func _menu() -> void:
	for q in [["f10f1_menu", true], ["f10f1_menu_sem_dojo", false]]:
		if not au._quer(q[0]):
			continue
		au._novo_jogo()
		var m = load("res://ui/menu_principal.gd").new()
		m.dados_teste = {"tem_save": true, "dojo": q[1], "camadas": ["soco", "luta_sabado", "luvas_velhas", "aluga_se"], "volume_geral": 0.8, "volume_efeitos": 0.5, "tela_cheia": false}
		m.animar = false
		au._cena = m
		au.root.add_child(m)
		await au.process_frame
		m.ir_para_ms(860.0)
		await au._esperar(0.2)
		au._estado = q[0]
		var fundo: TextureRect = m.get_node("Parede").get_child(0)
		var esperado := "menu_parede_dojo" if q[1] else "menu_parede"
		au._exigir(fundo.texture != null and str(fundo.texture.resource_path).ends_with(esperado + ".png"), q[0], "o fundo do menu é %s (%s)" % [esperado, str(fundo.texture.resource_path) if fundo.texture != null else "sem textura"])
		au._exigir((m.get_node("Parede").get_child_count() == 2) == bool(q[1]), q[0], "com o dojo não há camadas de cartaz (filhos da parede: %d)" % m.get_node("Parede").get_child_count())
		await au._ver(q[0])
