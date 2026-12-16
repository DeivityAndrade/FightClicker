class_name CartaoAdversario
extends Control
## Fase 8a1: cartão da passiva DO ADVERSÁRIO, à esquerda da janela da prévia (o da sua passiva mora à direita). Mostra o ícone e o nome
## (QUEIXO DE FERRO / BASE LARGA / ENSABOADO / BLINDADO), a linha do efeito e, embaixo, a quem ela atrapalha ("ATRAPALHA: K.O. DE EMBALO"
## em vermelho ou "NÃO ATRAPALHA O SEU JEITO" em verde). Só lê as chaves `opp_passive_*` de `GameState.previa()`; a chance mostrada na
## prévia já vem com a passiva, e o texto de quem ela atrapalha vem pronto do GameState.

const LARG := 136.0
const PAD := 6.0
const INTERIOR := LARG - PAD * 2.0
const TIRA_ALT := 34.0  # 10e1: altura dos quadros da tirinha do Vigia
const PASSO := 10.0  # o rótulo de verdade gasta 10 px por linha (fonte 12 - 2 de espaçamento)

var _altura := 0.0
var linha_rotulo: Label
var hits_rotulo: Label
var placa_rotulo: Label  # 9b: "ESTÁ HÁ 14.976 DIAS SEM CAIR" (só contra o Bento)
var plano_rotulo: Label  # 9a2: "PLANO B: {passiva}" / "ELE TRAVA OS DOIS JEITOS" (só com 2ª arte; o texto muda com a tática)
var _dados: Dictionary = {}


func altura() -> float:
	return _altura


## `d` = a prévia: lê opp_passive_id | name | line | hits | hits_text | icon.
func montar(d: Dictionary) -> void:
	for c in get_children():
		c.queue_free()
	var nome := str(d.get("opp_passive_name", "")).to_upper()
	var linha := _quebrar(str(d.get("opp_passive_line", "")).to_upper(), INTERIOR)
	var atrapalha := bool(d.get("opp_passive_hits", false))
	_dados = d
	# 9a2 (OBS-3): quando o seu jeito NÃO é travado (o Açougueiro contra a Finalização) o texto é o "AJUDA: ...", em verde, nunca o ATRAPALHA.
	var aberto := str(d.get("opp_passive_open_text", ""))
	var hits_texto := aberto if aberto != "" else str(d.get("opp_passive_hits_text", ""))
	if aberto != "":
		atrapalha = false
	var hits := _quebrar(hits_texto.to_upper(), INTERIOR)
	var icone := str(d.get("opp_passive_icon", ""))
	var y := 6.0
	var y_nome := y
	y += 16.0 + 5.0
	var y_linha := y
	y += float(linha.size()) * PASSO + 4.0
	var y_hits := y
	y += float(hits.size()) * PASSO
	# 9a2: a linha do plano B reserva o espaço do texto mais comprido (a altura do cartão não muda com a tática).
	var reserva := 0
	var y_plano := y + 3.0
	if _tem_plano_b():
		for t in [_texto_plano_b(true), _texto_plano_b(false)]:
			reserva = maxi(reserva, _quebrar(t.to_upper(), INTERIOR).size())
		y += 3.0 + float(reserva) * PASSO
	# 9b: contra o Bento a placa DIAS SEM CAIR vem escrita no cartão (ele lê o seu jeito: a linha de cima já diz qual).
	var sinal: Variant = d.get("legend_sign", {})
	var placa_linhas: Array[String] = _quebrar(str((sinal as Dictionary).get("text", "")).to_upper(), INTERIOR) if sinal is Dictionary else []
	var y_placa := y + 4.0
	if not placa_linhas.is_empty():
		y += 4.0 + float(placa_linhas.size()) * PASSO
	# 9c1: contra o Bento, a dica de qual 2ª arte ajuda mais (só texto; some se a 2ª arte certa já está na carreira)
	var dica_linhas: Array[String] = _quebrar(str(d.get("plan_b_tip_line", "")).to_upper(), INTERIOR)
	var y_dica := y + 4.0
	if not dica_linhas.is_empty():
		y += 4.0 + float(dica_linhas.size()) * PASSO
	# 10d1: o urso do torneio secreto: a linha da luta e o DESAFIO RARO (texto, chance na tática escolhida e a dica)
	var linha_luta: Array[String] = []
	if bool(d.get("secret", false)):
		linha_luta = _quebrar(str(d.get("fight_line", "")).to_upper(), INTERIOR)
	var y_luta := y + 4.0
	if not linha_luta.is_empty():
		y += 4.0 + float(linha_luta.size()) * PASSO
	# 10e1: o Vigia: a tirinha de 3 quadros (lanterna acesa com a sombra de pé / o eco batendo / a sombra deitada: BATA!) logo depois da linha da luta
	var tira: Array = []
	var mes: Variant = d.get("mestre", {}) if bool(d.get("secret", false)) else {}
	if mes is Dictionary and not (mes as Dictionary).is_empty() and (mes as Dictionary).get("strip", []) is Array and ((mes as Dictionary).strip as Array).size() == 3:
		tira = ((mes as Dictionary).strip as Array).duplicate()
	var y_tira := y + 5.0
	if not tira.is_empty():
		y += 5.0 + TIRA_ALT + 1.0 + 9.0
	# 10e2: o dono: a tirinha de 4 quadros (29x34, em fileira) e, embaixo, as 4 regras numeradas, uma por linha, na cor do quadro
	var tira_dono: Array = []
	var don: Variant = d.get("dono", {}) if bool(d.get("secret", false)) else {}
	if don is Dictionary and not (don as Dictionary).is_empty() and (don as Dictionary).get("strip", []) is Array and ((don as Dictionary).strip as Array).size() == 4:
		tira_dono = ((don as Dictionary).strip as Array).duplicate()
	var y_tira_dono := y + 5.0
	if not tira_dono.is_empty():
		y += 5.0 + TIRA_ALT + 3.0 + float(tira_dono.size()) * PASSO
	var chance1 := str((d.get("phase1_chance", {}) as Dictionary).get("text", "")) if d.get("phase1_chance", {}) is Dictionary else ""
	var y_chance1 := y + 4.0
	if chance1 != "":
		y += 4.0 + PASSO
	var desafio: Dictionary = d.get("bear_challenge", d.get("cyborg_challenge", d.get("mestre_challenge", d.get("dono_challenge", {})))) if bool(d.get("secret", false)) else {}
	var des_linhas: Array[String] = []
	var tip_linhas: Array[String] = []
	var y_des := y + 5.0
	var y_tip := y_des
	if not desafio.is_empty():
		des_linhas = _quebrar(str(desafio.get("text", "")).to_upper(), INTERIOR)
		des_linhas.append(UiTema.txt("challenge_chance_line", "CHANCE DO DESAFIO: {n}%", {"n": int(desafio.get("percent", 0))}).to_upper())
		tip_linhas = _quebrar(str(desafio.get("tip", "")).to_upper(), INTERIOR)
		y += 5.0 + float(des_linhas.size()) * PASSO
		y_tip = y + 2.0
		if not tip_linhas.is_empty():
			y += 2.0 + float(tip_linhas.size()) * PASSO
	y += 7.0  # 5 de margem + 2 da sombra do c_cartao
	_altura = y
	size = Vector2(LARG, _altura)
	UiTema.nine_patch(self, "c_cartao", Rect2(0, 0, LARG, _altura))
	# Ícone 16x16 + nome, o grupo centralizado no cartão.
	var faixa := Control.new()
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.position = Vector2(PAD, y_nome)
	faixa.size = Vector2(INTERIOR, 16)
	faixa.set_meta("ui_margens", "h")
	add_child(faixa)
	var tem_icone := icone != "" and not UiTema.sprite(icone).is_empty()
	var lw := UiTema.largura_visivel(nome)
	var grupo := lw + (20.0 if tem_icone else 0.0)
	var gx := roundf((INTERIOR - grupo) / 2.0)
	if tem_icone:
		UiTema.textura_rect(faixa, icone, gx, 0)
	UiTema.rotulo(faixa, nome, UiTema.R3, gx + (20.0 if tem_icone else 0.0), 4)
	linha_rotulo = _texto(linha, UiTema.CREAM, y_linha)
	hits_rotulo = _texto(hits, UiTema.R3 if atrapalha else UiTema.GR3, y_hits)
	plano_rotulo = null
	if _tem_plano_b():
		plano_rotulo = _texto([], UiTema.GR3, y_plano)
		plano_rotulo.name = "LinhaPlanoB"
		plano_rotulo.size = Vector2(INTERIOR, float(reserva) * PASSO + 2.0)
		plano_rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		atualizar_plano_b(str(d.get("tactic", "")))
	placa_rotulo = null
	if not placa_linhas.is_empty():
		placa_rotulo = _texto(placa_linhas, UiTema.Y1, y_placa)
		placa_rotulo.name = "LinhaPlaca"
	if not dica_linhas.is_empty():
		var dica_rotulo := _texto(dica_linhas, UiTema.GR3, y_dica)
		dica_rotulo.name = "LinhaDicaBento"
	if not linha_luta.is_empty():
		_texto(linha_luta, UiTema.Y1, y_luta).name = "LinhaLutaUrso"
	if not tira.is_empty():
		_tirinha(y_tira, tira)
	if not tira_dono.is_empty():
		_tirinha_dono(y_tira_dono, tira_dono)
	if chance1 != "":
		var lc := _texto([chance1.to_upper()], UiTema.Y1, y_chance1)
		lc.name = "LinhaChancePasso1"
	if not des_linhas.is_empty():
		_texto(des_linhas, UiTema.GR3 if bool(desafio.get("done_before", false)) else UiTema.WHITE, y_des).name = "LinhaDesafioUrso"
	if not tip_linhas.is_empty():
		_texto(tip_linhas, UiTema.G3, y_tip).name = "LinhaDicaUrso"


## 10e1: a tirinha do Vigia: 3 quadros de 40x34 (a sombra atrás dele, o recorte do quadro em 1/4 de escala, suavizado) com o rótulo embaixo
## (LANTERNA / ECO / BATA!). Os quadros são os das folhas que já existem (`by_data_id.mestre_hud.tira_quadros`): nada de arte nova.
func _tirinha(y: float, rotulos: Array) -> void:
	var hud: Dictionary = UiTema.manifest().get("by_data_id", {}).get("mestre_hud", {})
	var quadros: Array = hud.get("tira_quadros", [])
	var cores := [UiTema.Y1, UiTema.P2, UiTema.Y0]
	var passo := 42.0
	for i in mini(3, quadros.size()):
		var x := PAD + passo * float(i)
		var caixa := ColorRect.new()
		caixa.name = "TirinhaQuadro%d" % (i + 1)
		caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caixa.color = UiTema.INK
		caixa.position = Vector2(x, y)
		caixa.size = Vector2(40, TIRA_ALT)
		caixa.set_meta("ui_fundo_escuro", true)
		add_child(caixa)
		var tex := _quadro_tirinha(quadros[i], hud.get("tira_recorte", [28, 20, 144, 128]))
		if tex != null:
			var img := TextureRect.new()
			img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			img.texture = tex
			img.position = Vector2(roundf((40.0 - float(tex.get_width())) / 2.0), roundf((TIRA_ALT - float(tex.get_height())) / 2.0))
			img.size = Vector2(tex.get_width(), tex.get_height())
			img.stretch_mode = TextureRect.STRETCH_KEEP
			caixa.add_child(img)
		var texto := str(rotulos[i]).to_upper()
		var w := roundf(UiTema.largura(texto))
		var lx := maxf(x + roundf((40.0 - w) / 2.0), PAD)  # LANTERNA (a mais larga) é mais larga que o quadro: sai à direita, nunca para fora da margem
		var l := UiTema.rotulo(self, texto, cores[i], lx, y + TIRA_ALT + 2.0)
		l.name = "TirinhaRotulo%d" % (i + 1)
		l.size = Vector2(w, 9)


## 10e2: a tirinha do dono: 4 quadros de 29x34 (a pose de cada regra, recorte da folha em 1/4) e as 4 regras numeradas embaixo, uma por linha, na cor do quadro.
func _tirinha_dono(y: float, rotulos: Array) -> void:
	var hud: Dictionary = UiTema.manifest().get("by_data_id", {}).get("dono_hud", {})
	var quadros: Array = hud.get("tira_quadros", [])
	var cores := [UiTema.Y1, UiTema.R3, UiTema.P2, UiTema.GR3]
	var larg_q := 29.0
	var folga := roundf((INTERIOR - larg_q * 4.0) / 3.0)
	for i in mini(4, quadros.size()):
		var x := PAD + (larg_q + folga) * float(i)
		var caixa := ColorRect.new()
		caixa.name = "TirinhaDonoQuadro%d" % (i + 1)
		caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caixa.color = UiTema.INK
		caixa.position = Vector2(x, y)
		caixa.size = Vector2(larg_q, TIRA_ALT)
		caixa.set_meta("ui_fundo_escuro", true)
		add_child(caixa)
		var tex := _quadro_dono(quadros[i], hud.get("tira_recorte", [40, 10, 112, 136]))
		if tex != null:
			var img := TextureRect.new()
			img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			img.texture = tex
			img.position = Vector2(roundf((larg_q - float(tex.get_width())) / 2.0), roundf((TIRA_ALT - float(tex.get_height())) / 2.0))
			img.size = Vector2(tex.get_width(), tex.get_height())
			img.stretch_mode = TextureRect.STRETCH_KEEP
			caixa.add_child(img)
		var num := UiTema.rotulo(self, "%d %s" % [i + 1, str(rotulos[i]).to_upper()], cores[i], PAD, y + TIRA_ALT + 3.0 + float(i) * PASSO, INTERIOR, HORIZONTAL_ALIGNMENT_CENTER)
		num.name = "TirinhaDonoRegra%d" % (i + 1)


static func _quadro_dono(spec: Array, rec: Array) -> Texture2D:
	var chave := "dono" + str(spec) + str(rec)
	if _tira_cache.has(chave):
		return _tira_cache[chave]
	var nome := "opp_sec_demonio_" + str(spec[0])
	var def: Dictionary = UiTema.sprite(nome)
	if def.is_empty() or UiTema.textura(nome) == null:
		return null
	var fonte: Image = UiTema.textura(nome).get_image()
	var fs: Array = def.get("frame_size", [176, 152])
	var q := int(spec[1])
	var reg := Rect2i(q * int(fs[0]) + int(rec[0]), int(rec[1]), int(rec[2]), int(rec[3])).intersection(Rect2i(0, 0, fonte.get_width(), fonte.get_height()))
	if reg.size.x <= 0 or reg.size.y <= 0:
		return null
	fonte.convert(Image.FORMAT_RGBA8)
	var base := Image.create(int(rec[2]), int(rec[3]), false, Image.FORMAT_RGBA8)
	base.blend_rect(fonte, reg, Vector2i(reg.position.x - q * int(fs[0]) - int(rec[0]), reg.position.y - int(rec[1])))
	base.resize(int(rec[2]) / 4, int(rec[3]) / 4, Image.INTERPOLATE_LANCZOS)
	var tex := ImageTexture.create_from_image(base)
	_tira_cache[chave] = tex
	return tex


## Um quadro da tirinha: a sombra (se houver) e o mestre empilhados no mesmo recorte, reduzidos a 1/4 e guardados (um por quadro).
static var _tira_cache: Dictionary = {}

static func _quadro_tirinha(spec: Array, rec: Array) -> Texture2D:
	var chave := str(spec) + str(rec)
	if _tira_cache.has(chave):
		return _tira_cache[chave]
	var base := Image.create(int(rec[2]), int(rec[3]), false, Image.FORMAT_RGBA8)
	var algum := false
	for k in [2, 0]:  # a sombra primeiro (atrás), depois ele
		var nome := "opp_sec_mestre_" + str(spec[k])
		var def: Dictionary = UiTema.sprite(nome)
		if def.is_empty():
			continue
		var fonte: Image = UiTema.textura(nome).get_image()
		if fonte == null:
			continue
		var fs: Array = def.get("frame_size", [220, 156])
		var q := int(spec[k + 1])
		var reg := Rect2i(q * int(fs[0]) + int(rec[0]), int(rec[1]), int(rec[2]), int(rec[3]))
		reg = reg.intersection(Rect2i(0, 0, fonte.get_width(), fonte.get_height()))
		if reg.size.x <= 0 or reg.size.y <= 0:
			continue
		fonte.convert(Image.FORMAT_RGBA8)
		base.blend_rect(fonte, reg, Vector2i(reg.position.x - q * int(fs[0]) - int(rec[0]), reg.position.y - int(rec[1])))
		algum = true
	if not algum:
		return null
	base.resize(int(rec[2]) / 4, int(rec[3]) / 4, Image.INTERPOLATE_LANCZOS)
	var tex := ImageTexture.create_from_image(base)
	_tira_cache[chave] = tex
	return tex


func _tem_plano_b() -> bool:
	return bool(_dados.get("plan_b_both_locked", false)) or str(_dados.get("plan_b_name", "")) != ""


## O texto da linha do plano B: `trava_os_dois` = "ELE TRAVA OS DOIS JEITOS"; senão "PLANO B: {passiva}".
func _texto_plano_b(trava_os_dois: bool) -> String:
	if trava_os_dois and bool(_dados.get("plan_b_both_locked", false)):
		return UiTema.txt("plan_b_both_locked", "ELE TRAVA OS DOIS JEITOS")
	return UiTema.txt("plan_b_preview_line", "PLANO B: {passiva}", {"passiva": str(_dados.get("plan_b_name", ""))})


## Troca de tática na prévia: o plano B aparece só nas táticas em que ele luta (`plan_b_tactics`); contra quem trava os dois, a linha fica sempre.
func atualizar_plano_b(tatica: String) -> void:
	if plano_rotulo == null:
		return
	var os_dois := bool(_dados.get("plan_b_both_locked", false))
	var usa := bool(_dados.get("plan_b_tactics", {}).get(tatica, false))
	plano_rotulo.visible = os_dois or usa
	plano_rotulo.text = _texto_plano_b(os_dois).to_upper() if plano_rotulo.visible else ""
	UiTema.pintar(plano_rotulo, UiTema.R3 if os_dois else UiTema.GR3)


func _texto(linhas: Array[String], cor: Color, y: float) -> Label:
	var l := UiTema.rotulo(self, "\n".join(linhas), cor, PAD, y, 0.0, HORIZONTAL_ALIGNMENT_CENTER)
	l.size = Vector2(INTERIOR, float(linhas.size()) * PASSO + 2.0)
	UiTema.alinhar(l, "center_h")
	return l


## Quebra por palavra em linhas de até `larg` px (a mesma conta do CartaoPassiva e do verificador).
func _quebrar(texto: String, larg: float) -> Array[String]:
	var linhas: Array[String] = []
	var atual := ""
	for palavra in texto.split(" ", false):
		var tentativa: String = palavra if atual == "" else atual + " " + palavra
		if atual != "" and UiTema.largura_visivel(tentativa) > larg:
			linhas.append(atual)
			atual = palavra
		else:
			atual = tentativa
	if atual != "":
		linhas.append(atual)
	return linhas
