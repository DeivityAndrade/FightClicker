class_name LutaSinalPano
extends RefCounted
## Fase 10e2 (regra R1 `signal_over_sheet`): o sinal do chefe aparece POR CIMA do pano de O LENCOL. Quando o pano esconde o adversario o sinal dele (a lanterna do Vigia,
## a mao no coldre do Cobrador, a mao de brasa do Credor) some junto com o sprite; este auxiliar desenha o brilho (`fx_signal_*`, 3 quadros 24x24, laco 0-1-2-1 a 8 qps) no ponto
## da ancora, acima do pano, enquanto o sinal esta ativo E o pano esta em cima. So tela: nao muda evento, sorteio, dano nem chance. O som do sinal quem toca e o controlador
## do chefe (no inicio do sinal, com ou sem pano). A `LutaPano` avisa por `ao_pano(coberto)` (via `_ur.ao_pano`).

const Z_BRILHO := 340  # acima do pano (317), dos lutadores (318-320) e das cordas da frente (330)

var t  # a TelaLuta
var _glow: AnimSprite
var _ativo := false
var _coberto := false


func _init(tela_) -> void:
	t = tela_


## Agenda o sinal: ativo de `inicio` a `fim` (relogio da luta), brilho `nome` na posicao `ponto` (mundo).
func armar(inicio: float, fim: float, ponto: Vector2, nome: String) -> void:
	if UiTema.sprite(nome).is_empty():
		return
	if _glow == null or not is_instance_valid(_glow):
		_glow = t._anim(nome, ponto, Z_BRILHO)
		_glow.visible = false
	t._cue(inicio, func() -> void:
		_ativo = true
		_coberto = t._pn != null and t._pn.em_cena()
		_glow.definir(nome)
		_glow.position = Vector2(roundf(ponto.x), roundf(ponto.y))
		_atualizar())
	t._cue(maxf(fim, inicio + 0.05), func() -> void:
		_ativo = false
		_atualizar())


## A LutaPano disse: o pano cobriu (true) ou saiu (false).
func ao_pano(coberto: bool) -> void:
	_coberto = coberto
	_atualizar()


func visivel() -> bool:
	return _glow != null and is_instance_valid(_glow) and _glow.visible


func _atualizar() -> void:
	if _glow == null or not is_instance_valid(_glow):
		return
	var ver := _ativo and _coberto
	if ver and not _glow.visible:
		_glow.tocar([0, 1, 2, 1], 8.0, true)
	_glow.visible = ver
