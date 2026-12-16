class_name CartazDono
extends Control
## Fase 10e2: o cartaz PROCURA-SE do dono do torneio (112x152, pregado: o pivô do sprite é o prego). O rosto é o do DISCÍPULO (32x32 em 2x), o título e a recompensa vêm
## dos textos do roteirista (a UI só escreve). Depois que o dono é vencido o carimbo vermelho RECOMPENSA: PAGA cai sobre o retrato. Só desenho: o estado (`visible`, `paid`, dia)
## vem de `GameState.cartaz_dono()` ou do resumo da vitória sobre o Vigia (`secret_wanted`).

const LARG := 112.0
const ALT := 152.0
const TINTA := Color("3b2a1e")  # tinta escura do cartaz (br0 escurecido: lê limpo sobre o papel envelhecido)


## `d` = {title, reward, day, paid, stamp}. Devolve o cartaz pronto em (x, y) do `pai`.
static func montar(pai: Node, d: Dictionary, x: float, y: float) -> CartazDono:
	var c := CartazDono.new()
	c.name = "CartazDono"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = Vector2(x, y)
	c.size = Vector2(LARG, ALT)
	c.set_meta("ui_fundo_escuro", true)  # o texto fica sobre papel desenhado, não sobre a janela: a cor é a nossa
	pai.add_child(c)
	c._desenhar(d)
	return c


func _desenhar(d: Dictionary) -> void:
	var info: Dictionary = UiTema.sprite("secret_wanted_poster")
	var fundo := UiTema.textura_rect(self, "secret_wanted_poster", 0, 0)  # o papel é o pai de tudo o que se escreve nele
	fundo.name = "PapelDoCartaz"
	var rt: Array = info.get("title_rect", [8, 11, 96, 16])
	var rr: Array = info.get("reward_rect", [12, 102, 84, 38])
	var rp: Array = info.get("portrait_rect", [24, 34, 64, 64])
	# o rosto do discípulo em 2x dentro da moldura
	var nome_r := UiTema.nome_retrato_jogador()
	var ret := UiTema.textura_rect(fundo, nome_r, float(rp[0]), float(rp[1]))
	ret.texture = UiTema.textura_disc(nome_r)
	ret.stretch_mode = TextureRect.STRETCH_SCALE
	ret.size = Vector2(float(rp[2]), float(rp[3]))
	ret.name = "RostoDoCartaz"
	var tit := str(d.get("title", "")).to_upper()
	var lt := UiTema.rotulo(fundo, tit, TINTA, float(rt[0]), float(rt[1]) + 3.0, float(rt[2]), HORIZONTAL_ALIGNMENT_CENTER, false)
	lt.name = "TituloDoCartaz"
	lt.autowrap_mode = TextServer.AUTOWRAP_OFF
	lt.size = Vector2(float(rt[2]), 12.0)
	UiTema.alinhar_motivo(lt, "center_h", "título do cartaz centrado na faixa do título (title_rect) do sprite")
	var linhas := PackedStringArray()
	for ln in _quebrar(str(d.get("reward", "")).to_upper(), float(rr[2])):
		linhas.append(ln)
	var dia := int(d.get("day", 0))
	if dia > 0:
		linhas.append(UiTema.txt("wanted_day_line", "DIA {n}", {"n": dia}).to_upper())
	var yy := float(rr[1]) + roundf((float(rr[3]) - 10.0 * float(linhas.size())) / 2.0)
	for ln in linhas:
		var l := UiTema.rotulo(fundo, ln, TINTA, roundf((LARG - float(rr[2])) / 2.0), yy, float(rr[2]), HORIZONTAL_ALIGNMENT_CENTER, false)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.size = Vector2(float(rr[2]), 10.0)
		UiTema.alinhar_motivo(l, "center_h", "linha do cartaz centrada na caixa de recompensa (reward_rect) do sprite")
		yy += 10.0
	if bool(d.get("paid", false)):
		_carimbar(ret, float(rp[2]) / 2.0, float(rp[3]) / 2.0)


## O carimbo RECOMPENSA: PAGA (quadro 1 do sprite, com o texto) centrado sobre o retrato; o rosto continua aparecendo nas bordas.
func _carimbar(pai: Control, cx: float, cy: float) -> void:
	var tex := UiTema.textura("secret_wanted_stamp")
	if tex == null:
		return
	var fs: Array = UiTema.sprite("secret_wanted_stamp").get("frame_size", [103, 21])
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(float(fs[0]), 0, float(fs[0]), float(fs[1]))
	var r := TextureRect.new()
	r.name = "CarimboPago"
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture = at
	r.stretch_mode = TextureRect.STRETCH_KEEP
	r.size = Vector2(float(fs[0]), float(fs[1]))
	r.position = Vector2(roundf(cx - float(fs[0]) / 2.0), roundf(cy - float(fs[1]) / 2.0))
	pai.add_child(r)
	UiTema.ignorar(r, "carimbo sobre o retrato: centrado no centro do retrato do sprite (portrait_rect)")


static func _quebrar(texto: String, larg: float) -> Array[String]:
	var saida: Array[String] = []
	var atual := ""
	for palavra in texto.split(" "):
		var teste := palavra if atual == "" else atual + " " + palavra
		if UiTema.largura(teste) > larg and atual != "":
			saida.append(atual)
			atual = palavra
		else:
			atual = teste
	if atual != "":
		saida.append(atual)
	return saida
