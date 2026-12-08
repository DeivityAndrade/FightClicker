class_name TelaoAoVivo
extends Control
## 8b1: o telão da arena nacional passa a luta AO VIVO. Sem segunda simulação e sem SubViewport: um shader lê a própria tela
## (hint_screen_texture), recorta uma janela ao redor dos dois lutadores, ampliada e em pixel grosso, com brilho e as linhas de
## varredura da arte (arena_nacional_screen_scan). O recorte segue os lutadores (suavizado); em golpe crítico e na queda ele dá um
## zoom rápido no impacto (replay de TV, ~0,5 s) e volta. O selo AO VIVO (ponto vermelho piscando) fica na tira de baixo do telão.
## Só é criado na arena nacional (TelaLuta._montar_telao). Fica dentro do mundo, acima dos lutadores e abaixo dos letreiros.

const SHADER := """
shader_type canvas_item;
uniform sampler2D tela : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 recorte = vec4(0.0, 0.0, 178.0, 56.0); // x, y, largura, altura em pixels da tela 640x360
uniform vec2 vidro = vec2(178.0, 56.0);
uniform float celula = 2.0;                          // pixel grosso do telão (em pixels de saída)
uniform float brilho = 0.0;                          // pulso do replay
void fragment() {
	vec2 p = (floor(UV * vidro / celula) + 0.5) * celula / vidro;
	vec2 sp = (recorte.xy + p * recorte.zw) / vec2(640.0, 360.0);
	vec3 c = texture(tela, sp).rgb;
	c *= vec3(0.94, 1.0, 1.1);
	c += max(c - 0.65, 0.0) * 0.4;
	c = c * 1.1 + brilho;
	vec2 d = UV - 0.5;
	c *= 1.0 - dot(d, d) * 0.9;
	COLOR = vec4(c, 1.0);
}
"""

const ZOOM_BASE := 1.3
const ZOOM_REPLAY := 2.7
const DUR_REPLAY := 0.5
const Y_MIN := 130.0  # abaixo da moldura do telão (nunca lê o próprio telão)

var _lutadores: Array = []
var _mundo: Node2D
var _vidro := Rect2(231, 57, 178, 56)
var _mat: ShaderMaterial
var _centro := Vector2(320, 255)
var _zoom := ZOOM_BASE
var _alvo_zoom := ZOOM_BASE
var _replay_t := -1.0
var _replay_ponto := Vector2.ZERO
var _replay_zoom := ZOOM_REPLAY
var _ponto: ColorRect
var _rotulo: Label
var _t := 0.0
var _scan: TextureRect
var baixo := Callable()  # devolve true quando a luta está no chão ou alguém caiu (a câmera desce)


## `lutadores` = os 2 AnimSprite (jogador, adversário); `mundo` = Node2D da arena (a tremida entra na leitura da tela).
func montar(lutadores: Array, mundo: Node2D, cfg: Dictionary) -> void:
	_lutadores = lutadores
	_mundo = mundo
	var g: Array = cfg.get("glass_rect", [231, 57, 178, 56])
	_vidro = Rect2(float(g[0]), float(g[1]), float(g[2]), float(g[3]))
	position = _vidro.position
	size = _vidro.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 560
	UiTema.ignorar(self, "telão ao vivo: imagem reprojetada da luta, posição e tamanho vêm da arte (glass_rect); o selo é desenhado por cima da tira da arte")
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("vidro", size)
	var cor := ColorRect.new()
	cor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cor.size = size
	cor.material = _mat
	add_child(cor)
	# Linhas de varredura da arte (ladrilho 32x32) por cima do vidro.
	var nome_scan := str(cfg.get("overlay", "arena_nacional_screen_scan"))
	if not UiTema.sprite(nome_scan).is_empty():
		_scan = TextureRect.new()
		_scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_scan.texture = UiTema.textura(nome_scan)
		_scan.stretch_mode = TextureRect.STRETCH_TILE
		_scan.size = size
		add_child(_scan)
	_montar_selo(cfg)
	_atualizar(0.0, true)


## Selo AO VIVO na tira escura embaixo do vidro (cobre o texto pintado, para não haver dois): ponto vermelho piscando + texto.
func _montar_selo(cfg: Dictionary) -> void:
	var f: Array = cfg.get("frame_rect", [226, 52, 188, 74])
	var tira := Rect2(_vidro.position.x, _vidro.end.y + 1.0, 56.0, 11.0)
	var sr: Variant = cfg.get("selo_rect", null)  # 9b: na arena mundial o AO VIVO pintado fica noutra tira (a da moldura maior)
	if sr is Array and (sr as Array).size() >= 4:
		tira = Rect2(float(sr[0]), float(sr[1]), float(sr[2]), float(sr[3]))
	var fundo := ColorRect.new()
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.color = UiTema.INK
	fundo.position = tira.position - position
	fundo.size = tira.size
	add_child(fundo)
	_ponto = ColorRect.new()
	_ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ponto.color = UiTema.R2
	_ponto.size = Vector2(5, 5)
	_ponto.position = Vector2(fundo.position.x + 3.0, fundo.position.y + roundf((tira.size.y - 5.0) / 2.0))
	add_child(_ponto)
	_rotulo = UiTema.rotulo(self, UiTema.txt("live_tag", "AO VIVO"), UiTema.WHITE, fundo.position.x + 11.0, fundo.position.y + roundf((tira.size.y - 7.0) / 2.0))
	UiTema.alinhar_motivo(_rotulo, "left", "selo colado à esquerda da tira do telão, depois do ponto")
	_rotulo.set_meta("ui_texto_dinamico", true)  # vira REPLAY durante o replay
	fundo.set_meta("ui_align", "ignore")


## Replay de TV: aproxima do ponto (coordenadas da arena) por ~0,5 s e volta.
func replay(ponto: Vector2, zoom_alvo: float = ZOOM_REPLAY) -> void:
	_replay_t = 0.0
	_replay_zoom = zoom_alvo
	_replay_ponto = ponto
	_rotulo.text = UiTema.txt("live_replay", "REPLAY")
	_rotulo.add_theme_color_override("font_color", UiTema.Y2)
	_mat.set_shader_parameter("brilho", 0.28)


func em_replay() -> bool:
	return _replay_t >= 0.0


func zoom_atual() -> float:
	return _zoom


func centro_atual() -> Vector2:
	return _centro


func _process(delta: float) -> void:
	if not visible or _lutadores.is_empty():
		return
	_t += delta
	_atualizar(delta, false)


func _atualizar(delta: float, direto: bool) -> void:
	# Alvo: ponto médio entre os dois (cabeça e peito do que estiver em pé; corpo inteiro se estiver caído).
	var soma := Vector2.ZERO
	var n := 0
	var xmin := 100000.0
	var xmax := -100000.0
	var chao := bool(baixo.call()) if baixo.is_valid() else false
	for s in _lutadores:
		var a := s as Sprite2D
		if a == null or not is_instance_valid(a):
			continue
		# Os pés ficam no pivô do sprite; a câmera mira a cabeça e o peito em pé (62 px acima) ou o corpo no chão (20 px).
		soma += Vector2(a.position.x, a.position.y - (20.0 if chao else 62.0))
		xmin = minf(xmin, a.position.x)
		xmax = maxf(xmax, a.position.x)
		n += 1
	if n == 0:
		return
	var alvo := soma / float(n)
	var zoom := ZOOM_BASE
	var largura := xmax - xmin + 96.0  # os dois inteiros com folga (na entrada eles estão longe um do outro)
	if largura > _vidro.size.x / ZOOM_BASE:
		zoom = maxf(1.0, _vidro.size.x / largura)
	_alvo_zoom = zoom
	# Replay: sobe até ZOOM_REPLAY e volta (curva em sino: sobe rápido, segura, desce).
	var k := 0.0
	if _replay_t >= 0.0:
		_replay_t += delta
		var u := _replay_t / DUR_REPLAY
		if u >= 1.0:
			_replay_t = -1.0
			_rotulo.text = UiTema.txt("live_tag", "AO VIVO")
			_rotulo.add_theme_color_override("font_color", UiTema.WHITE)
			_mat.set_shader_parameter("brilho", 0.0)
		else:
			k = clampf(minf(u / 0.25, (1.0 - u) / 0.3), 0.0, 1.0)
			k = k * k * (3.0 - 2.0 * k)
			_mat.set_shader_parameter("brilho", 0.28 * (1.0 - u))
	var z_alvo := lerpf(_alvo_zoom, _replay_zoom, k)
	var c_alvo := alvo.lerp(_replay_ponto, k)
	if direto:
		_centro = c_alvo
		_zoom = z_alvo
	else:
		var f := 1.0 - exp(-9.0 * delta)
		_centro = _centro.lerp(c_alvo, f if k == 0.0 else 1.0 - exp(-30.0 * delta))
		_zoom = lerpf(_zoom, z_alvo, f if k == 0.0 else 1.0 - exp(-30.0 * delta))
	var w := _vidro.size.x / _zoom
	var h := _vidro.size.y / _zoom
	var tremida := _mundo.position if _mundo != null else Vector2.ZERO
	var x := clampf(roundf(_centro.x - w * 0.5 + tremida.x), 0.0, 640.0 - w)
	var y := clampf(roundf(_centro.y - h * 0.5 + tremida.y), Y_MIN, 360.0 - h)
	_mat.set_shader_parameter("recorte", Vector4(x, y, w, h))
	# Ponto vermelho: 0,6 s aceso, 0,4 s apagado.
	_ponto.modulate.a = 1.0 if fmod(_t, 1.0) < 0.6 else 0.2
