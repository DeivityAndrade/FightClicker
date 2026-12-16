class_name LutaDono
extends RefCounted
## Fase 10e2: o que só a luta com o DONO DO TORNEIO (O COBRADOR, fase 1, e O CREDOR, fase 2) tem na tela. Tudo visual: o motor já decidiu a luta inteira
## (`luta.dono` de cada fase: events draw_warn | draw | draw_broken | open | close | warn_lost | jab | soul_warn | grab | soul_out | swallow | soul_back | soul_keep |
## souls_return | punch; e o bloco inteiro `dono` do topo, com a troca `turn`). A tela (`tela_luta.gd`) guarda o controlador em `_ur` (e em `_dn`, que sobrevive à troca de
## fase) e chama os mesmos ganchos da LutaMestre. As regras de leitura (luta clara):
##  D1 a MÃO NO COLDRE (fase 1) e a MÃO EM BRASA aberta (fase 2) são o sinal: pose + som + (uma vez) texto; com o pano em cima, o brilho `fx_signal_*` por cima dele;
##  D2 o duelo cortado e a alma que volta abrem a JANELA: números dourados, texto na altura da cabeça aceso a janela inteira (a mesma força do BATA!);
##  D3 a ALMA é o fio dourado na HORIZONTAL (2 px) do peito do discípulo à mão dele, e de volta; a barra dele sobe em dourado até a alma voltar ou a janela fechar;
##  D4 o RELICÁRIO (0, 1 ou 2 luzes) mostra as almas que ele guarda;
##  D5 a TROCA é só tela: cai, o chapéu rola, a pistola derrete, levanta demônio, a barra dele enche, o nome troca (3,0 s na 1ª vez, 1,0 s depois, pulável);
##  D6 nada sob o letreiro do round: o aviso e a troca esperam ou somem se o letreiro está na tela.
## Nada aqui sorteia ou calcula resultado; o relógio da luta só espera durante a vinheta (`_pre == "urso"`), como nas outras entradas.

const PREFIXO := "opp_sec_demonio_"
const Z_EFEITO := 880
const Z_PENUMBRA := 317
const Z_FIO := 1000
const AVISO_VIDA := 0.7
const AVISO_INTERVALO := 1.2

var t  # a TelaLuta (sem tipo: os membros são dela)
var todo: Dictionary = {}  # a info inteira (phase_infos + o bloco `dono` do topo)
var fase := 1  # a fase que a tela mostra agora (1 = O COBRADOR, 2 = O CREDOR)
var d: Dictionary = {}  # o bloco `dono` da fase
var tela: Dictionary = {}  # dono_screen
var momento: Dictionary = {}
var continua := false  # esta é a fase 1 e a luta segue para a fase 2
var estado_aviso := false  # a mão no coldre / a mão em brasa aberta
var janela := false  # duelo cortado (fase 1) ou olhos fechados engolindo (fase 2)
var preso := false
var almas := 0  # luzes acesas do relicário
var _pistola: AnimSprite
var _mesa: AnimSprite
var _arena_a: AnimSprite
var _arena_b: AnimSprite
var _relic: AnimSprite
var _sinal: LutaSinalPano
var _penumbra: ColorRect
var _linha_juiz: Control
var _aviso: Control
var _aviso_tr: Control
var _trava_t := -100.0
var _ouro: ColorRect
var _tween_ronda: Tween
var _tween_barra: Tween
var _tap_s: Dictionary = {}
var _pt := 0.0
var _proximo := 0
var _marcos: Array = []
var _completa := false
var _fim_real := 0.0
var _ligado := false
var _almas_ts: Array = []  # horas dos agarrões que levaram a alma (o número do agarrão sai dourado)
var _n_aviso := 0
var _n_quebra := 0
var _n_back := 0
var _ts := -1.0  # o relógio em que a troca começa (-1 = sem troca nesta fase)
var _troca_seg := 0.0
var _pulou := false
var _tok := 0


func _init(tela_, inteiro: Dictionary = {}) -> void:
	t = tela_
	todo = inteiro
	fase = 1
	_ler_fase(inteiro.get("phase_infos", [{}])[0] if inteiro.has("phase_infos") else inteiro)


## A luta que a tela recebeu é a do dono inteira? (o motor mandou o bloco `dono` do topo com as fases)
static func e_dono(luta: Dictionary) -> bool:
	return bool(luta.get("secret", false)) and luta.get("dono", {}) is Dictionary and (luta.get("dono", {}) as Dictionary).has("phases") and luta.get("phase_infos", []) is Array


## A luta de UMA fase (a info de `phase_infos`, com o bloco `dono` da fase)?
static func e_fase(luta: Dictionary) -> bool:
	return bool(luta.get("secret", false)) and luta.get("dono", {}) is Dictionary and (luta.get("dono", {}) as Dictionary).has("phase")


## Os dados da fase `n` (1 | 2) para a tela tocar: a info daquela fase.
func dados_da_fase(n: int) -> Dictionary:
	fase = n
	var infos: Array = todo.phase_infos
	var i: Dictionary = (infos[mini(n - 1, infos.size() - 1)] as Dictionary).duplicate()
	_ler_fase(i)
	return i


func _ler_fase(l: Dictionary) -> void:
	d = l.get("dono", {}) if l.get("dono", {}) is Dictionary else {}
	tela = l.get("dono_screen", {}) if l.get("dono_screen", {}) is Dictionary else (todo.get("dono", {}) as Dictionary).get("screen", {})
	momento = l.get("moment", {}) if l.get("moment", {}) is Dictionary else {}
	fase = int(d.get("phase", fase))
	var inteiro: Dictionary = todo.get("dono", {})
	continua = fase == 1 and int(inteiro.get("phase_end", 1)) == 2


func _info() -> Dictionary:
	return UiTema.manifest().get("by_data_id", {}).get("dono_hud", {})


func _l1() -> Dictionary:
	return t._l[1]


func _nome(sheet: String) -> String:
	return t._nome(1, sheet)


func _vivo() -> bool:
	if str(_l1().estado) == "ko":
		return false
	return not (t._pn != null and t._pn.em_cena())


func _estado_visual() -> String:
	if preso:
		return "clinch"
	if t._fase_visual == "ground" and t._pose_chao_ok():
		return "ground"
	return "stand"


## O nome da folha (gancho de `_nome`): a fase 1 usa `cacador_<acao>` (o K.O. dela é a queda da troca); as folhas da troca e as duas camadas têm nome próprio;
## a fase 2 usa o `actions` do manifest (retorna "" = o padrão).
func nome_folha(acao: String) -> String:
	if acao.begins_with("troca_") or acao in ["pistola", "relicario"]:
		return PREFIXO + acao
	if fase == 2:
		return ""
	var n := PREFIXO + "cacador_" + acao
	if not UiTema.sprite(n).is_empty():
		return n
	match acao:
		"ko", "ko_back", "ko_knees", "fall_spin":
			return PREFIXO + "troca_cai"
		"tired", "walk":
			return PREFIXO + "cacador_idle"
		"block", "signature":
			return PREFIXO + "cacador_hit"
	return n


func nome_hud(padrao: String) -> String:
	if fase == 2:
		var nomes: Array = (todo.get("dono", {}) as Dictionary).get("names", [])
		if nomes.size() > 1 and str(nomes[1]) != "":
			return str(nomes[1]).to_upper()
	return padrao


func retrato_hud(info_o: Dictionary) -> String:
	return str(info_o.get("portrait_f2", "")) if fase == 2 else ""


# ---------------------------------------------------------------------------------------------- montagem

func montar() -> void:
	_ler_fase(t.luta)
	_limpar()
	_tok += 1
	estado_aviso = false
	janela = false
	preso = false
	almas = 0
	_pt = 0.0
	_proximo = 0
	_n_aviso = 0
	_n_quebra = 0
	_n_back = 0
	_ts = -1.0
	_pulou = false
	_almas_ts.clear()
	_tap_s.clear()
	_completa = fase == 1 and bool(momento.get("full", false)) and float(momento.get("total_s", 0.0)) > 0.0
	var res: Dictionary = t.luta.get("result", {})
	_fim_real = float(res.get("t_ko", res.get("t_end", 0.0))) if bool(res.get("ko", false)) else float(res.get("t_end", 0.0))
	_marcos = (momento.get("marks", []) as Array).duplicate(true)
	_marcos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.t) < float(b.t))
	for e in d.get("events", []):
		if str(e.kind) == "soul_out":
			_almas_ts.append(float(e.t))
	var info := _info()
	var l := _l1()
	l.sombra.position = l.base + Vector2(0, -1)
	_sinal = LutaSinalPano.new(t)
	# as 2 camadas da arena (paradas): dourado na fase 1, brasa na 2 (a troca faz o cruzamento)
	var z_arena := int(info.get("arena_z", -90))
	_arena_a = t._anim(str(info.get("arena_f1", "arena_hangar_sunset")), Vector2.ZERO, z_arena)
	_arena_b = t._anim(str(info.get("arena_f2", "arena_hangar_ember")), Vector2.ZERO, z_arena)
	_arena_a.visible = fase == 1
	_arena_b.visible = fase == 2
	# a mesa do córner com a pistola (q.0 na fase 1; q.1 = derretida na fase 2)
	var mp: Array = info.get("mesa_pos", [478, 318])
	_mesa = t._anim(str(info.get("mesa", "hangar_bench")), Vector2(float(mp[0]), float(mp[1])), 316)
	_mesa.parar(int(info.get("mesa_quadro", 0)))
	var pa: Array = info.get("pistol_at", [-7, -24])
	_pistola = t._anim(str(info.get("pistol", PREFIXO + "pistola")), Vector2(float(mp[0]) + float(pa[0]), float(mp[1]) + float(pa[1])), 317)
	_pistola.parar(0 if fase == 1 else 1)
	_pistola.visible = not (_completa and not TelaLuta.pular_entrada)
	_relic = t._anim(str(info.get("relic", PREFIXO + "relicario")), Vector2.ZERO, Z_EFEITO)
	_relic.parar(0)
	_relic.visible = false
	_ouro = null
	if not _ligado:
		_ligado = true
		t.get_tree().process_frame.connect(_seguir)


func _limpar() -> void:
	for tw in [_tween_ronda, _tween_barra]:
		if tw != null and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_tween_ronda = null
	_tween_barra = null
	_penumbra = null
	_linha_juiz = null
	_aviso = null
	_aviso_tr = null
	_trava_t = -100.0
	_ouro = null
	_pistola = null
	_mesa = null
	_arena_a = null
	_arena_b = null
	_relic = null


## Todo quadro: o relicário segue o sprite dele (relic_at / relic_visible da folha, o quadro é o nº de almas); some com o sprite (pano em cima, fase 1).
func _seguir() -> void:
	if t == null or not is_instance_valid(t) or not t.is_inside_tree():
		if t != null and is_instance_valid(t) and t.get_tree() != null and t.get_tree().process_frame.is_connected(_seguir):
			t.get_tree().process_frame.disconnect(_seguir)
		_ligado = false
		return
	if _relic == null or not is_instance_valid(_relic) or t._l.size() < 2 or not is_instance_valid(_l1().spr):
		return
	var spr: AnimSprite = _l1().spr
	var def := UiTema.sprite(spr.nome_sprite)
	var ver := fase == 2 and spr.visible and def.has("relic_at")
	if ver:
		var vis: Array = def.get("relic_visible", [])
		var q := clampi(spr.frame, 0, maxi((def.relic_at as Array).size() - 1, 0))
		ver = (vis.is_empty() or bool(vis[mini(q, vis.size() - 1)]))
		if ver:
			var p: Array = (def.relic_at as Array)[q]
			_relic.position = spr.position + Vector2(float(p[0]), float(p[1]))
			_relic.z_index = spr.z_index + 1
	_relic.visible = ver
	_relic.parar(clampi(almas, 0, 2))


# ---------------------------------------------------------------------------------------------- pose

func pose_repouso() -> String:
	if preso:
		return "held_clinch"
	if fase == 2:
		if janela:
			return "soul_swallow"
		if estado_aviso:
			return "soul_warn"
		return "idle"
	if janela:
		return "draw_broken"
	if estado_aviso:
		return "draw_warn"
	return "idle"


## As folhas de 2 quadros (aviso, olhos fechados) giram os 2; a do duelo cortado fica no último quadro (ele cambaleia e espera).
func ajustar_repouso(spr: AnimSprite) -> void:
	if str(spr.nome_sprite).ends_with("draw_broken"):
		spr.parar(spr.hframes - 1)
		return
	if spr.hframes >= 4 or not spr.esta_tocando():
		return
	var seq: Array = []
	for q in spr.hframes:
		seq.append(q)
	spr.tocar(seq, float(UiTema.sprite(spr.nome_sprite).get("fps", 6.0)), true)


func filtrar_acao(acao: String) -> String:
	if acao == "dodge" and (estado_aviso or janela):
		return ""  # o sinal e a janela se leem na pose: ele não esquiva no meio
	if acao.begins_with("hit") and acao not in ["hit", "hit_clinch"]:
		return "hit"
	return acao


## A animação do golpe DELE pelo `bear_move` do motor: fase 1 draw (o saque) | jab; fase 2 grab (o agarrão) | punch (o direto).
func anim_do_ataque(e: Dictionary, anim: String, no_chao: bool) -> String:
	var estado := "ground" if no_chao else ("clinch" if preso else "stand")
	var mv := str(e.get("bear_move", ""))
	if fase == 1:
		if mv == "draw":
			return "heavy"
		return str({"stand": "jab", "ground": "ground_punch", "clinch": "clinch_punch"}.get(estado, "jab"))
	if mv == "grab":
		return "soul_grab"
	return str({"stand": "heavy", "ground": "ground_punch", "clinch": "clinch_punch"}.get(estado, "heavy"))


func reacao_do_golpe(_e: Dictionary, reacao: String) -> String:
	if reacao in ["hit_head", "hit_body", "hit_up", "hit_leg", "hit_spin", "block", "signature"]:
		return "hit"
	return reacao


func ao_golpe_seu(e: Dictionary) -> void:
	if int(e.get("who", 0)) != 0:
		return
	preso = bool(e.get("clinch", preso)) and str(e.get("phase_after", "standing")) != "ground"


## O número deste golpe é dourado? Seus golpes na janela; e o número do agarrão que levou a alma (sai do seu peito).
func dourado(e: Dictionary) -> bool:
	if int(e.get("who", 0)) == 0:
		return str(e.get("posture", "")) == "open"
	if str(e.get("bear_move", "")) == "grab" and str(e.get("type", "")) != "dodge":
		for ta in _almas_ts:
			if absf(float(ta) - float(e.get("t", -1.0))) < 1.0e-6:
				return true
	return false


func nome_ko(nome: String) -> String:
	return nome


## O K.O. final dele (fase 2) toca no chão (gancho de `_chao`): o som próprio; o resto (poeira, tremida, K.O.!) é o de sempre.
func ao_chao() -> void:
	if fase == 2:
		t.sfx.dono("ko")


# ---------------------------------------------------------------------------------------------- a régua dos avisos de texto

func aviso_livre() -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	return t._clock - float(t._aviso_t) >= AVISO_VIDA + AVISO_INTERVALO - 1.0e-6


func aviso_menor_livre() -> bool:
	return aviso_livre()


func aviso_trava(texto: String) -> bool:
	if texto == "" or t._clock - _trava_t < AVISO_INTERVALO:
		return false
	if t._banner.visible or t._banner_sub.visible:
		return false
	_trava_t = t._clock
	if is_instance_valid(_aviso_tr):
		_aviso_tr.queue_free()
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var x := clampf(roundf(base.x - 2.0 - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y - 99.0 - 34.0 - 24.0), 30.0)
	var a := _placa(texto, UiTema.WHITE, x, y, "AvisoTrava", w, esc)
	_aviso_tr = a
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, 0.15).set_delay(AVISO_VIDA * 0.9)
	tw.tween_callback(a.queue_free)
	return true


func _placa(texto: String, cor: Color, x: float, y: float, nome: String, w: float, esc: int) -> Control:
	var a := Control.new()
	a.name = nome
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(w, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	var placa := ColorRect.new()  # fundo escuro: o aviso lê limpo sobre o fundo claro do hangar
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(w + 6.0, 20)
	a.add_child(placa)
	var rot := UiTema.rotulo(a, texto, cor, 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	return a


## Aviso de texto na altura da cabeça dele (a mesma força e lugar do BATA! corrigido na 10e1). `forte` = aceso a janela inteira (duelo cortado, a alma volta);
## senão sobe e some em 0,7 s (QUEM SACA PRIMEIRO, ELE QUER A ALMA). Nunca sob o letreiro do round e só com a régua livre.
func _aviso_texto(chave: String, padrao: String, cor: Color, forte: bool) -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	if not forte and not aviso_livre():
		return false
	var texto := UiTema.txt(chave, padrao)
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var cab := Vector2(-6.0, -93.0 if fase == 1 else -108.0)  # a cabeça dele (head_at das folhas de guarda)
	var x := clampf(roundf(base.x + cab.x - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y + cab.y - 34.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := _placa(texto, cor, x, y, "AvisoDono", w, esc)
	_aviso = a
	if not forte:
		t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	t._aviso_t = t._clock
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, 0.15 if forte else AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, 0.15 if forte else AVISO_VIDA * 0.3).set_delay(0.55 if forte else AVISO_VIDA * 0.7)
	tw.tween_callback(a.queue_free)
	return true


# ---------------------------------------------------------------------------------------------- efeitos de código

func _quadrado(p: Vector2, tam: Vector2, cor: Color, z: int = Z_EFEITO) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = cor
	r.position = Vector2(roundf(p.x), roundf(p.y))
	r.size = tam
	r.z_index = z
	t._mundo.add_child(r)
	return r


func _poeira(p: Vector2) -> void:
	for i in 4:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var r := _quadrado(p + Vector2(0, -2), Vector2(3, 3), Color(UiTema.CREAM, 0.7))
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position", r.position + Vector2(lado * (5.0 + float(i) * 3.0), -2.0 - float(i % 3) * 2.0), 0.3)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.2).set_delay(0.1)
		tw.tween_callback(r.queue_free)


func brilho_do_numero(origem: Vector2, texto: String) -> void:
	var meia := UiTema.largura(texto) * UiTema.escala_numero(false) / 2.0
	var p := origem + Vector2(meia + 2.0, -5.0)
	for dd in [Vector2(0, 0), Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		var r := _quadrado(p + dd, Vector2(1, 1), UiTema.WHITE if dd == Vector2.ZERO else UiTema.Y2)
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "modulate:a", 0.0, 0.25)
		tw.tween_callback(r.queue_free)


## O peito do discípulo e a mão de brasa dele (a ponta do fio): o fio é sempre horizontal, na altura do peito.
func _peito() -> Vector2:
	var c: Array = (_info().get("thread", {}) as Dictionary).get("chest", [4, -61])
	var l: Dictionary = t._l[0]
	return (l.spr as AnimSprite).position + Vector2(float(c[0]), float(c[1])) * float(l.escala)  # onde o discípulo está AGORA (ele anda), não a base fixa


## Ponta do fio na hora do agarrão: o relicário pendurado no cinto dele (é para lá que a alma vai), na altura do peito do discípulo. A mão em brasa
## fica mais acima e à esquerda do relicário, por isso o fio passa por baixo dela e entra no relicário.
func _mao() -> Vector2:
	return Vector2(_relic_pos().x - 3.0, _peito().y)


func _relic_pos() -> Vector2:
	var l := _l1()
	return (l.spr as AnimSprite).position + Vector2(-2.0, -63.0) * float(l.escala)


## O fio dourado de `de` a `para` (B1): 4 px com halo (borda escura de 6, Y1 de 4, Y2 de 2 no meio), sempre horizontal. A ponta anda pelo caminho inteiro em 40% do tempo,
## o fio todo fica à vista e some no fim (0,5 s). Os números de dano que nascem no caminho saem dele (ver `_limpar_numeros_em`).
func _fio(de: Vector2, para: Vector2, dur: float, ao_fim: Callable = Callable()) -> void:
	var y := roundf(de.y)
	var x0 := roundf(minf(de.x, para.x))
	var x1 := roundf(maxf(de.x, para.x))
	var larg := maxf(x1 - x0, 2.0)
	t._limpar_numeros_em(Rect2(x0 - 6.0, y - 14.0, larg + 12.0, 28.0))
	var raiz := Control.new()
	raiz.name = "FioAlma"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.position = Vector2(x0, y - 3.0)
	raiz.size = Vector2(larg, 6)
	raiz.z_index = Z_FIO
	t._mundo.add_child(raiz)
	var camadas: Array = []
	for c in [[UiTema.INK, 0.0, 6.0, 1.0], [UiTema.Y1, 1.0, 4.0, 1.0], [UiTema.Y2, 2.0, 2.0, 1.0]]:
		var r := ColorRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.color = c[0]
		r.position = Vector2(0, float(c[1]))
		r.size = Vector2(0, float(c[2]))
		raiz.add_child(r)
		camadas.append(r)
	var para_direita := para.x >= de.x
	# a faísca: bolinha de 6 px (Y2 no meio, halo de INK e Y1) que anda na ponta do fio
	var fa := Control.new()
	fa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fa.z_index = Z_FIO + 1
	t._mundo.add_child(fa)
	for c in [[UiTema.INK, -5.0, 10.0], [UiTema.Y1, -4.0, 8.0], [UiTema.Y2, -2.5, 5.0]]:
		var q := ColorRect.new()
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		q.color = c[0]
		q.position = Vector2(float(c[1]), float(c[1]))
		q.size = Vector2(float(c[2]), float(c[2]))
		fa.add_child(q)
	var tw: Tween = raiz.create_tween()
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(raiz):
			return
		var w := roundf(larg * k)
		for r in camadas:
			(r as ColorRect).size.x = w
			(r as ColorRect).position.x = 0.0 if para_direita else larg - w
		fa.position = Vector2((x0 + w) if para_direita else (x1 - w), y)
		raiz.modulate.a = 0.8 + 0.2 * sin(k * 40.0), 0.0, 1.0, dur * 0.4)
	tw.tween_callback(func() -> void: fa.queue_free())
	tw.tween_interval(dur * 0.4)
	tw.tween_property(raiz, "modulate:a", 0.0, dur * 0.2)
	tw.tween_callback(func() -> void:
		raiz.queue_free()
		if ao_fim.is_valid():
			ao_fim.call())


## Um pontinho de luz que anda de `de` a `para` (a alma entrando no relicário / saindo dele).
func _faisca(de: Vector2, para: Vector2, dur: float, ao_fim: Callable = Callable()) -> void:
	var r := _quadrado(de, Vector2(3, 3), UiTema.Y2, Z_FIO)
	var tw: Tween = r.create_tween()
	tw.tween_property(r, "position", Vector2(roundf(para.x), roundf(para.y)), dur)
	tw.tween_callback(func() -> void:
		if is_instance_valid(r):
			r.queue_free()
		if ao_fim.is_valid():
			ao_fim.call())


func _relic_mudar(delta: int) -> void:
	almas = clampi(almas + delta, 0, 2)


## A parte da barra dele que subiu com a alma fica dourada até a alma voltar ou a janela fechar.
func _ouro_barra(de_pct: float, para_pct: float) -> void:
	_ouro_limpar()
	var b = t._barras[1]
	var w0 := roundf(b.largura * de_pct)
	var w1 := roundf(b.largura * para_pct)
	if w1 - w0 < 1.0:
		return
	var r := ColorRect.new()
	r.name = "OuroDaAlma"
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = UiTema.Y1
	r.position = Vector2(b.x + b.largura - w1, b._fill.position.y)
	r.size = Vector2(w1 - w0, 8)
	(b._fill as Control).get_parent().add_child(r)
	UiTema.ignorar(r, "a parte dourada da barra dele (a alma): posição e largura vêm da barra de vida, que anda sozinha", true)
	_ouro = r


func _ouro_limpar() -> void:
	if _ouro != null and is_instance_valid(_ouro):
		_ouro.queue_free()
	_ouro = null


# ---------------------------------------------------------------------------------------------- agenda da luta

func _ancora(folha: String) -> Vector2:
	var hs: Array = UiTema.sprite(PREFIXO + folha).get("hands", [])
	if hs.is_empty():
		return (_l1().base as Vector2) + Vector2(-20, -70)
	var h: Array = (hs[0] as Dictionary).get("hand_front", [-20, -70])
	return (_l1().base as Vector2) + Vector2(float(h[0]), float(h[1]))


## Os eventos do roteiro (`dono.events`) viram pose, sons, fio e avisos. Chamado por `_agendar_tudo` depois dos eventos de luta.
func agendar() -> void:
	t._cue(_fim_real + 0.02, func() -> void: _ko_visual())
	var warns := 0
	for e in d.get("events", []):
		var te := float(e.t)
		var k := str(e.kind)
		if te >= _fim_real - 1.0e-9 and k != "souls_return":
			continue
		match k:
			"draw_warn":
				var idx := warns
				warns += 1
				t._cue(te, func() -> void: _aviso_inicio(e, idx))
				_sinal.armar(te, float(e.until), _ancora("cacador_draw_warn"), "fx_signal_holster")
			"draw":
				t._cue(te, func() -> void: estado_aviso = false)
			"draw_broken":
				t._cue(te, func() -> void: _cortou(e))
			"close":
				t._cue(te, func() -> void: _fechar())
			"warn_lost":
				t._cue(te, func() -> void: _aviso_perdido())
			"soul_warn":
				var idx2 := warns
				warns += 1
				t._cue(te, func() -> void: _alma_aviso(e, idx2))
				_sinal.armar(te, float(e.until), _ancora("soul_warn"), "fx_signal_ember")
			"grab":
				t._cue(te, func() -> void: estado_aviso = false)
			"soul_out":
				t._cue(te, func() -> void: _alma_sai(e))
			"swallow":
				t._cue(te, func() -> void: _engole(e))
			"soul_back":
				t._cue(te, func() -> void: _alma_volta(e))
			"soul_keep":
				t._cue(te, func() -> void: _alma_fica())
			"souls_return":
				t._cue(te, func() -> void: _almas_voltam(e))


func _aviso_inicio(e: Dictionary, idx: int) -> void:
	estado_aviso = true
	if not _vivo():
		return
	t.sfx.dono("spur")
	t._cue(t._clock + 0.5, func() -> void:
		if estado_aviso and _vivo():
			t.sfx.dono("spur"))
	if idx == 0 and not t._banner.visible:
		_aviso_texto(str(tela.get("first_draw_text", "fight_dono_draw")), "BATA ANTES DELE!", UiTema.Y1, false)
	if _estado_visual() == "stand" and _pose_livre():
		_tocar_folha("draw_warn", true)
		if str(e.get("outcome", "paw")) != "paw":  # o saque que vai sair a tela já toca sozinha (heavy 0 a 9 a partir de S + 0,2)
			var te := float(e.t)
			t._cue(te + 0.2, func() -> void:
				if estado_aviso and _vivo() and _estado_visual() == "stand":
					var spr: AnimSprite = _l1().spr
					spr.definir(_nome("heavy"))
					spr.tocar([0, 1, 2, 3, 4, 5, 6, 7], 10.0, false))


## O duelo cortado: o golpe forte seu acertou no aviso. Ele cambaleia (a mão sai do coldre), os números dourados valem 1,8 s e o texto aparece nos 2 primeiros cortes.
func _cortou(e: Dictionary) -> void:
	estado_aviso = false
	janela = true
	if not _vivo():
		return
	_n_quebra += 1
	t.sfx.dono("draw_broken")
	if _n_quebra <= int(tela.get("broken_text_count", 2)) and not (t._banner.visible or t._banner_sub.visible):
		_aviso_texto(str(tela.get("broken_text", "fight_dono_broken")), "DUELO CORTADO!", UiTema.Y1, true)
	t._apos(0.1, func() -> void:
		if janela and _vivo() and _pose_livre_ou_reacao():
			_tocar_folha("draw_broken", false))


func _fechar() -> void:
	janela = false
	_ouro_limpar()
	if not _vivo():
		return
	var curto := _curto(_l1().spr.nome_sprite)
	if curto in ["draw_broken", "soul_swallow"]:
		t._repouso(1)


func _aviso_perdido() -> void:
	estado_aviso = false
	if not _vivo():
		return
	if _curto(_l1().spr.nome_sprite) in ["draw_warn", "soul_warn", "heavy", "soul_grab"]:
		t._repouso(1)


## A mão em brasa abre (0,8 s antes do agarrão): som, texto (1º aviso da fase 2) e, se o agarrão não vai sair, a mão sobe e para.
func _alma_aviso(e: Dictionary, idx: int) -> void:
	estado_aviso = true
	if not _vivo():
		return
	t.sfx.dono("soul_warn")
	if idx == 0 and not t._banner.visible:
		_aviso_texto(str(tela.get("first_soul_text", "fight_dono_soul")), "ELE QUER A ALMA!", UiTema.Y1, false)
	if str(e.get("outcome", "paw")) != "paw" and _estado_visual() == "stand" and _pose_livre():  # o agarrão que sai a tela toca sozinha (soul_grab desde S); o que não sai, a mão sobe e para
		var spr: AnimSprite = _l1().spr
		spr.definir(_nome("soul_grab"))
		spr.tocar([0, 1, 2, 3, 4, 5, 6, 7], 10.0, false)


## O agarrão acertou: o fio dourado sai do peito do discípulo até a mão de brasa e a luz entra no relicário; a barra dele sobe em dourado.
func _alma_sai(e: Dictionary) -> void:
	if not _vivo() and str(_l1().estado) == "ko":
		return
	t.sfx.dono("soul_grab")
	t._apos(0.12, func() -> void: t.sfx.dono("soul_take"))
	var vmax: float = maxf(float((t.luta.get("life_max", {}) as Dictionary).get("opponent", 1.0)), 1.0)
	var b = t._barras[1]
	var de: float = float(b.pct)
	var para := minf(1.0, de + float(e.get("heal", 0.0)) / vmax)
	b.definir(para, true)
	t._l[1].vida = para
	_ouro_barra(de, para)
	_relic_mudar(1)  # a contagem do relicário é a das almas de verdade, no instante do agarrão (sem agendamento solto)
	_fio(_peito(), _mao(), 0.6)


func _engole(_e: Dictionary) -> void:
	estado_aviso = false
	janela = true
	if not _vivo():
		return
	t._apos(0.3, func() -> void:
		if janela:
			t.sfx.dono("soul_swallow"))
	_n_back += 1
	if _n_back <= int(tela.get("back_text_count", 2)) and not (t._banner.visible or t._banner_sub.visible):
		_aviso_texto(str(tela.get("back_text", "fight_dono_back")), "BATA! ELA VOLTA!", UiTema.Y1, true)


## O seu golpe acertou na janela: a alma volta (o mesmo caminho ao contrário), a sua barra sobe e a parte dourada da dele some.
func _alma_volta(e: Dictionary) -> void:
	janela = false
	_ouro_limpar()
	t.sfx.dono("soul_back")
	var vmax0: float = maxf(float((t.luta.get("life_max", {}) as Dictionary).get("player", 1.0)), 1.0)
	var b0 = t._barras[0]
	var p0 := minf(1.0, float(b0.pct) + float(e.get("player_gain", 0.0)) / vmax0)
	b0.definir(p0, true)
	t._l[0].vida = p0
	_relic_mudar(-1)
	_fio(_mao(), _peito(), 0.6)
	if _vivo():
		t._apos(0.2, func() -> void:
			if not janela and _curto(_l1().spr.nome_sprite) == "soul_swallow":
				t._repouso(1))


## A janela fechou sem golpe seu: ele fica com a alma (o relicário continua aceso) e volta à guarda.
func _alma_fica() -> void:
	janela = false
	_ouro_limpar()
	t.sfx.dono("soul_keep")
	if _vivo() and _curto(_l1().spr.nome_sprite) == "soul_swallow":
		t._repouso(1)


## K.O. final com almas guardadas: todas voltam ao discípulo (um fio atrás do outro) antes do fim.
func _almas_voltam(e: Dictionary) -> void:
	var n := maxi(int(e.get("count", almas)), 1)
	for i in n:
		t._apos(0.12 + 0.3 * float(i), func() -> void:
			t.sfx.dono("soul_back")
			_relic_mudar(-1)
			_fio(_mao(), _peito(), 0.6))


## K.O. ou gongo: o aviso e a janela acabam (a brasa apaga com a folha do K.O.).
func _ko_visual() -> void:
	if str(_l1().estado) != "ko":
		return
	estado_aviso = false
	janela = false
	_ouro_limpar()


func _curto(nome: String) -> String:
	return str(nome).trim_prefix(PREFIXO).trim_prefix("cacador_")


func _pose_livre() -> bool:
	return _curto(_l1().spr.nome_sprite) in ["idle", "draw_warn", "draw_broken", "heavy", "soul_warn", "soul_swallow", "soul_grab", "held_clinch", "ground_bottom_idle", "ground_punch",
		"clinch_punch", "land"]


func _pose_livre_ou_reacao() -> bool:
	return _pose_livre() or _curto(_l1().spr.nome_sprite) in ["hit", "hit_clinch", "ground_hit", "dodge"]


func _tocar_folha(acao: String, loop: bool, ao_fim: Callable = Callable()) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome(acao))
	var seq: Array = []
	for q in spr.hframes:
		seq.append(q)
	spr.tocar(seq, float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), loop, ao_fim)


func _quadro(acao: String, q: int) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome(acao))
	spr.parar(q)


## Efeitos do ataque dele (chamado por `_agendar_evento` com o contato em `tc`): o saque estala (couro, nada de tiro) e o agarrão puxa.
func ao_agendar_ataque(e: Dictionary, tc: float, _antes: float, _anim: String) -> void:
	var mv := str(e.get("bear_move", ""))
	if mv == "draw":
		t._cue(tc, func() -> void:
			if str(_l1().estado) != "ko":
				t.sfx.dono("draw_hit"))


# ---------------------------------------------------------------------------------------------- o fim da fase 1 e a troca

## Chamado por `_agendar_tudo` na fase 1 que segue para a 2: no lugar do fim de sempre (comemoração, letreiros, câmera lenta) entra a TROCA, só tela:
## ele cai de costas e o chapéu rola; a pistola da mesa derrete; a brasa sobe; levanta demônio; a barra enche e o nome troca. O relógio da luta continua.
func agendar_fim_da_fase1() -> void:
	var res: Dictionary = t.luta.result
	var ko := bool(res.get("ko", false))
	var chao := str(res.get("finish", "")) in ["submission", "ground_stop"]
	var fim := float(res.get("t_end", 0.0))
	var tr: Dictionary = (todo.get("dono", {}) as Dictionary).get("turn", {})
	_troca_seg = float(tr.get("seconds", 3.0))
	var ts := fim + 0.06
	var tipo := "ko"
	if ko and not chao:
		var grog: Dictionary = t.luta.grogue
		if not grog.is_empty():
			t._cue(float(grog.from) + 0.3, func() -> void: t._estado(1, "tired"))
			ts = float(grog.to)
		else:
			ts = float(res.get("t_ko", fim)) + 0.06
		var tk := ts
		t._cue(tk, func() -> void: t._cair(1))
		t._cue(tk - 0.01, func() -> void: t._sair_do_chao(1))
		t._cue(tk + 0.375, func() -> void: _queda_no_chao())
		t._t_parada = float(res.get("t_ko", fim))
	elif chao:
		tipo = "chao"
		var tko := float(res.get("t_ko", fim))
		t._cue(tko + 0.5, func() -> void: t._banner_finalizou())
		t._cue(tko + 0.65, func() -> void: t.sfx.sino_fim())
		ts = tko + 1.7
		t._t_parada = tko
	else:
		tipo = "pontos"
		t._cue(fim, func() -> void:
			t._sair_do_chao(-1)
			t.sfx.sino_fim()
			t._texto_banner(UiTema.txt("fight_time", "TEMPO!"), UiTema.Y2, 2)
			t._estado(1, "tired"))
		ts = fim + 0.9
		t._t_parada = fim
	_ts = ts
	_agendar_troca(ts, tipo, tr)
	t._fim_total = ts + _troca_seg


func _agendar_troca(ts: float, tipo: String, tr: Dictionary) -> void:
	var curta := bool(tr.get("short", false))
	var tm: Array = (tr.get("times", [0.0, 0.5, 1.5, 2.25, 3.0]) as Array).duplicate()
	if curta:
		tm = [0.0, 0.15, 0.35, 0.5, 1.0]
	t._cue(ts, func() -> void: _troca_inicio(tipo, curta))
	t._cue(ts + float(tm[1]), func() -> void: _troca_pistola(curta))
	if not curta:
		t._cue(ts + float(tm[2]), func() -> void: _troca_levanta())
	t._cue(ts + float(tm[3]), func() -> void: _troca_hud(curta, tr))
	t._cue(ts + _troca_seg - 0.01, func() -> void: _troca_fim())


## O corpo bate no chão (a 3ª pose da queda): poeira e uma tremidinha. Nada de letreiro K.O., estrelas ou torcida: a troca é a leitura.
func _queda_no_chao() -> void:
	if _pulou:
		return
	_poeira((_l1().base as Vector2) + Vector2(-14, 0))
	t._tremer(1, 0.2)


func _troca_inicio(tipo: String, curta: bool) -> void:
	if _pulou:
		return
	t._esconder_banner()
	t._banner_sub.visible = false
	t._banner_ko.visible = false if t._banner_ko != null else false
	if not curta:
		t.sfx.dono("fall")
		t._apos(0.15, func() -> void:
			if not _pulou:
				t.sfx.dono("hat_roll"))
	if tipo == "chao":
		t._esconder_banner()
		var spr: AnimSprite = _l1().spr
		_l1().estado = "ko"
		spr.definir(_nome("troca_cai_chao"))
		spr.tocar([0, 1], 6.0, false)
	elif tipo == "pontos":
		t._cair(1)
	if tipo != "ko":
		_poeira((_l1().base as Vector2) + Vector2(-14, 0))


func _troca_pistola(curta: bool) -> void:
	if _pulou:
		return
	if _pistola != null and is_instance_valid(_pistola):
		_pistola.parar(1)
		_flash(_pistola)
	t.sfx.dono("pistol_melt")
	_cruzar_arena(0.4)
	if not curta:
		t.sfx.dono("ember")
		var spr: AnimSprite = _l1().spr
		_l1().estado = "ko"
		spr.definir(_nome("troca_brasa"))
		spr.parar(0)


func _troca_levanta() -> void:
	if _pulou:
		return
	t.sfx.dono("rise")
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome("troca_levanta"))
	spr.tocar([0, 1, 2], 4.0, false)


## A barra dele enche de novo, o nome e o retrato trocam e o letreiro curto da fase 2 aparece (nunca sob outro letreiro).
func _troca_hud(curta: bool, tr: Dictionary) -> void:
	if _pulou:
		return
	if curta:
		_quadro("troca_levanta", 2)
	_trocar_hud(0.7 if not curta else 0.4)
	var txt := UiTema.txt(str(tr.get("banner", "fight_dono_phase2")), "2ª FASE: O CREDOR")
	if txt != "":
		t._texto_banner(txt.to_upper(), UiTema.Y2, 2)
		t._apos(0.7, func() -> void:
			if t._banner.visible and t._banner.text == txt.to_upper():
				t._esconder_banner())


func _trocar_hud(seg: float) -> void:
	if t._hud_nome_o == null:
		return
	fase = 2  # o nome e o retrato já são os do Credor
	var nome := nome_hud("")
	t._hud_nome_o.text = nome
	t._hud_nome_o.position.x = roundf(t._hud_nome_x - UiTema.largura(nome))
	var info_o: Dictionary = UiTema.manifest().get("by_data_id", {}).get("opp_sec_demonio", {})
	var f2 := str(info_o.get("portrait_f2", ""))
	if f2 != "" and not UiTema.sprite(f2).is_empty():
		t._hud_ret_o.texture = UiTema.textura(f2)
		t._hud_ret_o.modulate = Color.WHITE
	fase = 1  # a fase só vira 2 na remontagem (os nomes das folhas ainda são os do caçador até lá)
	var b = t._barras[1]
	b.limpar_baixa()
	if _tween_barra != null and _tween_barra.is_valid():
		_tween_barra.kill()
	b.definir(0.0, false)
	_tween_barra = t.create_tween()
	_tween_barra.tween_method(func(v: float) -> void: b.definir(v, false), 0.0, 1.0, seg)


func _flash(s: AnimSprite) -> void:
	s.modulate = Color(2.2, 2.0, 1.6)
	s.create_tween().tween_property(s, "modulate", Color.WHITE, 0.3)


func _cruzar_arena(seg: float) -> void:
	if _arena_a == null or _arena_b == null or not is_instance_valid(_arena_a):
		return
	_arena_b.visible = true
	_arena_b.modulate.a = 0.0
	var tw: Tween = _arena_b.create_tween()
	tw.tween_property(_arena_b, "modulate:a", 1.0, seg)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_arena_a):
			_arena_a.visible = false)


func _troca_fim() -> void:
	_troca_pronta()


## O estado final da troca (também o do pulo): pistola derretida, arena em brasa, ele de pé, barra cheia, nome trocado.
func _troca_pronta() -> void:
	if _pistola != null and is_instance_valid(_pistola):
		_pistola.parar(1)
	if _arena_a != null and is_instance_valid(_arena_a):
		_arena_a.visible = false
		_arena_b.visible = true
		_arena_b.modulate.a = 1.0
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome("troca_levanta"))
	spr.parar(spr.hframes - 1)
	if _tween_barra != null and _tween_barra.is_valid():
		_tween_barra.kill()
	_trocar_hud(0.0)
	t._barras[1].definir(1.0, false)
	t._esconder_banner()


## A troca está rolando e já dá para pular (clique, ESPAÇO ou ESC a partir de `skip_after_s`)?
func troca_ativa() -> bool:
	if _ts < 0.0 or _pulou or t._pre != "":
		return false
	var tr: Dictionary = (todo.get("dono", {}) as Dictionary).get("turn", {})
	return t._clock >= _ts + float(tr.get("skip_after_s", 0.3)) and t._clock < _ts + _troca_seg


func pular_troca() -> void:
	if not troca_ativa():
		return
	_pulou = true
	t._clock = maxf(t._clock, _ts + _troca_seg)
	_troca_pronta()


## O fim da fase 1: a tela monta a fase 2 (chamado por `_process` quando o relógio chega em `_fim_total`).
func fim_da_fase() -> bool:
	if not continua or fase != 1 or _ts < 0.0:
		return false
	continua = false
	_ts = -1.0
	t._iniciar_fase2_dono()
	return true


## A LutaPano avisa: o pano cobriu / saiu (R1): o brilho do sinal aparece por cima dele.
func ao_pano(coberto: bool) -> void:
	if _sinal != null:
		_sinal.ao_pano(coberto)


# ---------------------------------------------------------------------------------------------- a entrada (a vinheta da ronda)

func tem_vinheta() -> bool:
	return fase == 1 and float(momento.get("total_s", 0.0)) > 0.0


## Começa a vinheta (chamado por `_iniciar_pre`). Completa (1ª luta): o sol baixo, ele anda devagar com a pistola pelo cano e a entrega à juíza (que a deixa na mesa e
## lê o verso da ficha), guarda a mão vazia e, antes do sino, MOSTRA a regra (a mão sobre o coldre vazio, a espora). Curta: entra, deixa a pistola, guarda. true = `_pre == "urso"`.
func entrada() -> bool:
	if TelaLuta.pular_entrada or not tem_vinheta():
		_posicionar_final()
		return false
	t._pre = "urso"
	t._pre_t = 0.0
	_pt = 0.0
	_proximo = 0
	_tap_s.clear()
	t.sfx.publico(-16.0)
	var l := _l1()
	if _completa:
		_penumbra = ColorRect.new()
		_penumbra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_penumbra.color = Color(UiTema.INK, 0.5)
		_penumbra.size = Vector2(640, 360)
		_penumbra.z_index = Z_PENUMBRA
		t._mundo.add_child(_penumbra)
		UiTema.ignorar(_penumbra, "penumbra da vinheta: cobre a arena inteira (640x360) até o sol baixo entrar", true)
		if _arena_a != null:
			_arena_a.modulate.a = 0.0
		l.spr.visible = false
		l.sombra.visible = false
	else:
		_colocar(Vector2(l.base.x + 90.0, l.base.y))
		l.spr.visible = true
		l.sombra.visible = true
		_andar(Vector2(l.base.x, l.base.y), 0.6)
		_tocar_folha("entrance", true)
		t.sfx.dono("spur")
	return true


func _colocar(p: Vector2) -> void:
	var l := _l1()
	p = Vector2(roundf(p.x), roundf(p.y))
	l.spr.position = p
	l.sombra.position = Vector2(p.x, l.base.y - 1.0)


func _andar(alvo: Vector2, dur: float) -> void:
	if _tween_ronda != null and _tween_ronda.is_valid():
		_tween_ronda.kill()
	var de: Vector2 = _l1().spr.position
	_tween_ronda = t.create_tween()
	_tween_ronda.tween_method(func(f: float) -> void: _colocar(de.lerp(alvo, f)), 0.0, 1.0, maxf(dur, 0.1))


func passo(delta: float) -> void:
	_pt += delta
	t._pre_t = _pt
	var total := float(momento.get("total_s", 4.0))
	if _completa:
		while _proximo < _marcos.size() and _pt >= float((_marcos[_proximo] as Dictionary).t) - 1.0e-9:
			_marco(_marcos[_proximo])
			_proximo += 1
		if _tap_s.has("passos") and _pt >= float(_tap_s["passos"]) + 0.5 and _pt < 1.6:
			_tap_s["passos"] = _pt
			t.sfx.dono("spur")  # uma espora a cada passo
	else:
		_curta()
	if _pt >= total:
		_terminar_entrada()


func _marco_t(passo_: String, padrao: float) -> float:
	for m in _marcos:
		if str(m.step) == passo_:
			return float(m.t)
	return padrao


func _marco(m: Dictionary) -> void:
	var l := _l1()
	match str(m.step):
		"sunset":  # a luz do hangar baixa e entra o sol da porta (a camada da final)
			if _arena_a != null:
				_arena_a.create_tween().tween_property(_arena_a, "modulate:a", 1.0, 1.2)
			if _penumbra != null:
				_penumbra.create_tween().tween_property(_penumbra, "color:a", 0.0, 1.4)
		"walk_in":
			l.spr.visible = true
			l.sombra.visible = true
			_colocar(Vector2(l.base.x + 300.0, l.base.y))
			_tocar_folha("entrance", true)
			_andar(Vector2(l.base.x, l.base.y), maxf(_marco_t("hand_over", 1.6) - _pt, 0.3))
			_tap_s["passos"] = _pt
			t.sfx.dono("spur")
		"hand_over":  # estende a pistola para trás, à juíza: ela a deixa na mesa
			if _tween_ronda != null and _tween_ronda.is_valid():
				_tween_ronda.kill()
			_colocar(l.base)
			_quadro("land", 0)
			_poeira(l.base + Vector2(-8, 0))
			t._apos(0.35, func() -> void:
				if is_instance_valid(_pistola):
					_pistola.visible = true
					_pistola.parar(0)
					_flash(_pistola))
			_linha_do_juiz(str(m.get("judge_line", "")))
		"verso":  # a juíza vira a ficha e lê o verso
			_linha_do_juiz(str(m.get("judge_line", "")))
		"guard":  # a mão volta vazia, guarda
			var spr: AnimSprite = l.spr
			spr.definir(_nome("land"))
			spr.tocar([1, 2], 4.0, false)
		"demo_draw":  # a regra antes do sino: a mão sobre o coldre vazio, a espora, sem saque
			estado_aviso = true
			_tocar_folha("draw_warn", true)
			t.sfx.dono("spur")
		"name":
			estado_aviso = false
			_quadro("land", 2)
			_letreiro_do_nome()


## A vinheta curta: entra andando (0,6 s), deixa a pistola na mesa, guarda e o nome sai em 0,5 s.
func _curta() -> void:
	if _pt >= 0.5 and not _tap_s.has("nome"):
		_tap_s["nome"] = true
		_letreiro_do_nome()
	if _pt >= 0.6 and not _tap_s.has("para"):
		_tap_s["para"] = true
		_quadro("land", 0)
		if is_instance_valid(_pistola):
			_pistola.visible = true
			_pistola.parar(0)
	if _pt >= 0.85 and not _tap_s.has("guarda"):
		_tap_s["guarda"] = true
		var spr: AnimSprite = _l1().spr
		spr.definir(_nome("land"))
		spr.tocar([1, 2], 4.0, false)


## A fala da juíza sobe do papel da mesa dela (2 linhas, sem caixa grande, 0,9 s).
func _linha_do_juiz(chave: String) -> void:
	var texto := UiTema.txt(chave, chave).to_upper()
	if texto == "":
		return
	if is_instance_valid(_linha_juiz):
		_linha_juiz.queue_free()
	var linhas := texto.replace(" / ", "\n").split("\n")
	var w := 0.0
	for ln in linhas:
		w = maxf(w, roundf(UiTema.largura(str(ln))))
	var x := roundf(630.0 - w)
	var topo := 284.0
	var grupo := Control.new()
	grupo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grupo.position = Vector2(0, topo + 8.0)
	grupo.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(grupo)
	var placa := ColorRect.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(x - 3.0, -1.0)
	placa.size = Vector2(w + 6.0, 10.0 * float(linhas.size()) + 3.0)
	grupo.add_child(placa)
	var y := 0.0
	for ln in linhas:
		UiTema.rotulo(grupo, str(ln), UiTema.CREAM, x, y, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		y += 10.0
	_linha_juiz = grupo
	var tw: Tween = grupo.create_tween()
	tw.tween_property(grupo, "position:y", topo, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.9)
	tw.tween_property(grupo, "modulate:a", 0.0, 0.15)
	tw.tween_callback(grupo.queue_free)


## O letreiro do nome, 2 linhas (1ª vez: O ORGANIZADOR / PROFISSÃO: COBRANÇA; depois O COBRADOR / A DÍVIDA É ANTIGA), mais uma batida.
func _letreiro_do_nome() -> void:
	var linhas := str(t.luta.get("intro_line", "")).to_upper().split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	t.sfx.dono("draw_hit")
	t._tremer(1, 0.15)


func _posicionar_final() -> void:
	var l := _l1()
	if _tween_ronda != null and _tween_ronda.is_valid():
		_tween_ronda.kill()
	for no in [_penumbra, _linha_juiz]:
		if is_instance_valid(no):
			no.queue_free()
	_penumbra = null
	_linha_juiz = null
	estado_aviso = false
	janela = false
	if _arena_a != null and is_instance_valid(_arena_a):
		_arena_a.modulate.a = 1.0
	if _pistola != null and is_instance_valid(_pistola):
		_pistola.visible = true
		_pistola.parar(0 if fase == 1 else 1)
	l.spr.visible = true
	l.sombra.visible = true
	_colocar(l.base)
	l.estado = "idle"
	t._repouso(1)


func _terminar_entrada() -> void:
	if t._pre != "urso":
		return
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	_posicionar_final()
	t._soltar_gesto()


## Clique, ESPAÇO ou ESC a partir de `skip_after_s`: corta para o estado final e entra o 1º ROUND. Não muda nada na luta.
func pular() -> void:
	if t._pre != "urso" or _pt < float(momento.get("skip_after_s", 0.3)):
		return
	_terminar_entrada()


## Ele vence (o discípulo perde): a pose de vitória séria da fase em que está; nenhum texto novo.
func volta_ao_banco() -> void:
	estado_aviso = false
	janela = false
	preso = false
	t._estado(1, "victory")
