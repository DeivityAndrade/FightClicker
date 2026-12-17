class_name Sfx
extends Node
## Sons placeholder (assets/sfx/*.wav, sintetizados por tools/sfx/make_sfx.gd).
## Pool de players (vários sons ao mesmo tempo, a 8+ cliques/s), variação de amostra e de tom.

const PASTA := "res://assets/sfx/"
const VOZES := 10

var _fluxos: Dictionary = {}  # nome base -> Array[AudioStream]
var _ultimo: Dictionary = {}  # nome base -> último índice tocado
var _vozes: Array[AudioStreamPlayer] = []
var _proxima := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	for base in ["punch_", "rope_", "step_"]:
		_fluxos[base] = _carregar_variacoes(base)
	_fluxos["punch_crit"] = _carregar_variacoes("punch_crit")
	_fluxos["buy"] = _carregar_variacoes("buy")
	_fluxos["focus"] = _carregar_variacoes("focus")
	for base in ["hit_heavy", "whoosh", "block", "ko", "bell_start", "bell_end", "crowd", "win", "lose", "coin"]:
		_fluxos[base] = _carregar_variacoes(base)
	for i in VOZES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vozes.append(p)


func golpe(aparelho: String, critico: bool) -> void:
	match aparelho:
		"jump_rope":
			_tocar("rope_", -7.0, 0.07)
		"treadmill":
			_tocar("step_", -6.0, 0.06)
		_:
			_tocar("punch_", -5.0, 0.04)
	if critico:
		_tocar("punch_crit", -4.0, 0.03)


## Auto-soco do Metrônomo: o mesmo som do clique, bem mais baixo (o soco do jogador é o mais pesado).
func golpe_auto(aparelho: String) -> void:
	match aparelho:
		"jump_rope":
			_tocar("rope_", -15.0, 0.07)
		"treadmill":
			_tocar("step_", -14.0, 0.06)
		_:
			_tocar("punch_", -14.0, 0.05)


## Moedinha/clique da árvore: compra de um nó.
func no_aprendido() -> void:
	_tocar("buy", -3.0, 0.02)
	_tocar("coin", -9.0, 0.02)


func compra() -> void:
	_tocar("buy", -6.0, 0.02)


func foco() -> void:
	_tocar("focus", -10.0, 0.03)


func _carregar_variacoes(base: String) -> Array:
	var lista: Array = []
	if ResourceLoader.exists(PASTA + base + ".wav"):
		lista.append(load(PASTA + base + ".wav"))
	for i in range(1, 8):
		var caminho := "%s%s%d.wav" % [PASTA, base, i]
		if ResourceLoader.exists(caminho):
			lista.append(load(caminho))
	return lista


func _tocar(base: String, volume_db: float, variacao_tom: float, tom_base: float = 1.0, barramento: String = "Master") -> void:
	var lista: Array = _fluxos.get(base, [])
	if lista.is_empty():
		return
	# Nunca repete a mesma amostra duas vezes seguidas.
	var idx := _rng.randi() % lista.size()
	if lista.size() > 1 and idx == int(_ultimo.get(base, -1)):
		idx = (idx + 1 + _rng.randi() % (lista.size() - 1)) % lista.size()
	_ultimo[base] = idx
	var p := _vozes[_proxima]
	_proxima = (_proxima + 1) % _vozes.size()
	p.stream = lista[idx]
	p.volume_db = volume_db
	p.pitch_scale = tom_base * (1.0 + _rng.randf_range(-variacao_tom, variacao_tom))
	p.bus = barramento
	p.play()


# --- Fase 3: sons da luta e das telas (todos sintetizados por tools/sfx/make_sfx.gd) ---

## Golpe que acerta na luta: o soco da Fase 2; o forte (crítico, contra-golpe) soma um baque grave.
func golpe_luta(forte: bool, bloqueado: bool = false) -> void:
	_tocar("punch_", -7.0 if bloqueado else -4.0, 0.05)
	if forte:
		_tocar("hit_heavy", -3.0, 0.03)
		_tocar("punch_crit", -6.0, 0.03)


func esquiva() -> void:
	_tocar("whoosh", -8.0, 0.08)


func bloqueio() -> void:
	_tocar("block", -5.0, 0.05)


func queda() -> void:
	_tocar("ko", -2.0, 0.02)


func sino_inicio() -> void:
	_tocar("bell_start", -6.0, 0.0)


func sino_fim() -> void:
	_tocar("bell_end", -6.0, 0.0)


func publico(volume_db: float = -14.0) -> void:
	_tocar("crowd", volume_db, 0.04)


func vitoria() -> void:
	_tocar("win", -6.0, 0.0)


func derrota() -> void:
	_tocar("lose", -6.0, 0.0)


func moeda() -> void:
	_tocar("coin", -7.0, 0.02)


# --- Fase 6a: gesto do 1º lutador e selo da garagem salva ---

var _rip: AudioStreamPlayer


## Fecho puxado com os dentes. Tem um tocador só, para o clique poder cortar o som no meio.
func strap_rip() -> void:
	if _rip == null:
		_rip = AudioStreamPlayer.new()
		add_child(_rip)
		_rip.stream = load(PASTA + "strap_rip.wav")
	_rip.volume_db = -6.0
	_rip.pitch_scale = 1.0
	_rip.play()


func cortar_rip() -> void:
	if _rip != null and _rip.playing:
		_rip.stop()


func tap_glove() -> void:
	if not _fluxos.has("tap_glove"):
		_fluxos["tap_glove"] = _carregar_variacoes("tap_glove")
	_tocar("tap_glove", -6.0, 0.0)


## 10c1-sons: o BOING! da passiva BORRACHA, altura sorteada em ±2 semitons. Com o aviso de texto fica mais alto (-4 dB; sem ele, -10 dB).
func boing(com_texto: bool) -> void:
	if not _fluxos.has("id:boing"):
		_fluxos["id:boing"] = _carregar_variacoes("boing")
	_tocar("id:boing", -4.0 if com_texto else -10.0, 0.12)


## Batida do selo na tela de vitória (som que já existe: hit_heavy).
func selo() -> void:
	_tocar("hit_heavy", -5.0, 0.02)


# --- Fase 6b1: sons da cena de passar o posto e dos toques do mentor (assets/sfx/<id>.wav) ---

## Toca um som pelo id do arquivo (volume linear 0..1). Sem o arquivo, não faz nada.
func por_id(id: String, volume: float = 1.0) -> void:
	if not _fluxos.has("id:" + id):
		_fluxos["id:" + id] = _carregar_variacoes(id)
	_tocar("id:" + id, linear_to_db(maxf(volume, 0.01)) - 4.0, 0.0)


# --- Fase 10c2: O LENÇOL (pano) ---

const BARRAMENTO_ABAFADO := "Abafado"


## O barramento do soco debaixo do pano: filtro de graves (só deixa passar o som "de dentro do pano"). Criado 1 vez, na hora.
static func _garantir_abafado() -> void:
	if AudioServer.get_bus_index(BARRAMENTO_ABAFADO) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, BARRAMENTO_ABAFADO)
	AudioServer.set_bus_send(i, "Master")
	var filtro := AudioEffectLowPassFilter.new()
	filtro.cutoff_hz = 1300.0
	AudioServer.add_bus_effect(i, filtro)


## O pano cortando o ar (`sheet_whoosh`). `subida` = a saída do pano: o mesmo som 2 semitons acima. Sem o arquivo, cai no `whoosh` de sempre.
func pano(subida: bool = false) -> void:
	if not _fluxos.has("id:sheet_whoosh"):
		_fluxos["id:sheet_whoosh"] = _carregar_variacoes("sheet_whoosh")
		if (_fluxos["id:sheet_whoosh"] as Array).is_empty():
			_fluxos["id:sheet_whoosh"] = _carregar_variacoes("whoosh")
	_tocar("id:sheet_whoosh", -6.0, 0.02, 1.1225 if subida else 1.0)


## 10d1: os sons do urso. Procura `bear_<nome>.wav` (os sons próprios, quando a pasta tools/sfx os gerar) e, sem o arquivo, usa um som de sempre mais grave
## ou mais agudo (placeholder aceitável): stand = grunhido + tablado, paw = ar deslocado, scratch = rasgo seco, land = baque, breath = bafo,
## step = passo pesado, creak/break = o banco, drum = a batida do letreiro, cough = a tosse da torcida.
const URSO_SONS := {
	"stand": ["hit_heavy", -8.0, 0.5], "paw": ["whoosh", -3.0, 0.6], "scratch": ["whoosh", -8.0, 1.8], "land": ["crate_down", -5.0, 0.8],
	"breath": ["whoosh", -17.0, 0.5], "step": ["step_", -9.0, 0.6], "creak": ["rope_", -8.0, 0.6], "break": ["crate_down", -2.0, 1.3],
	"drum": ["hit_heavy", -6.0, 0.55], "cough": ["crowd", -24.0, 1.0],
}


func urso(nome: String) -> void:
	var chave := "id:bear_" + nome
	var def: Array = URSO_SONS.get(nome, ["whoosh", -12.0, 1.0])
	if not _fluxos.has(chave):
		var lista := _carregar_variacoes("bear_" + nome)
		_fluxos[chave] = lista if not lista.is_empty() else _carregar_variacoes(str(def[0]))
	var proprio: bool = ResourceLoader.exists(PASTA + "bear_" + nome + ".wav")
	_tocar(chave, float(def[1]) if not proprio else -6.0, 0.04, 1.0 if proprio else float(def[2]))


## 10d2: os sons da PRENSA. Procura `cib_<nome>.wav` (os sons proprios, quando a pasta tools/sfx os gerar) e, sem o arquivo, usa um som de sempre com o tom trocado
## (placeholder aceitavel): tss = o compressor no contato do direto, jam = o servo engasgando, slap = o tapa de lata no cotovelo, plim = a prensa destravando,
## land = a queda no chao, drop = ele cai do teto, spark = a faisca, drum = a batida do letreiro. Faltam os proprios: cib_tss, cib_jam, cib_plim, cib_slap, cib_land, cib_drop, cib_spark, cib_drum.
const CIB_SONS := {
	"tss": ["whoosh", -11.0, 2.3], "jam": ["frame_scrape", -6.0, 0.7], "slap": ["metal_bump", -7.0, 1.5], "plim": ["ring_clink", -6.0, 1.9],
	"land": ["crate_down", -2.0, 0.65], "drop": ["whoosh", -4.0, 0.55], "spark": ["relay_tuc", -10.0, 1.6], "drum": ["hit_heavy", -6.0, 0.55],
}


func cib(nome: String) -> void:
	var chave := "id:cib_" + nome
	var def: Array = CIB_SONS.get(nome, ["whoosh", -12.0, 1.0])
	if not _fluxos.has(chave):
		var lista := _carregar_variacoes("cib_" + nome)
		_fluxos[chave] = lista if not lista.is_empty() else _carregar_variacoes(str(def[0]))
	var proprio: bool = ResourceLoader.exists(PASTA + "cib_" + nome + ".wav")
	_tocar(chave, float(def[1]) if not proprio else -6.0, 0.04, 1.0 if proprio else float(def[2]))


## 10e1: os sons do VIGIA (definitivos: assets/sfx/mestre_*.wav, gerados em tools/sfx/make_sfx.gd). A tabela abaixo so e o reserva se um arquivo faltar: lantern_on = clique da lanterna
## (o som do sinal), shadow_rise = a sombra descolando do chao, echo_hit = o golpe da sombra (abafado), shadow_land = a sombra tocando o chao (a janela fechou),
## lantern_off = a lanterna apagando no K.O., keys = o chaveiro da ronda, whoosh = o direto no ar da vinheta, drum = a batida do letreiro.
const MESTRE_SONS := {
	"lantern_on": ["relay_tuc", -7.0, 1.5], "shadow_rise": ["whoosh", -12.0, 0.5], "echo_hit": ["hit_heavy", -10.0, 0.8], "shadow_land": ["crate_down", -10.0, 0.5],
	"lantern_off": ["relay_tuc", -8.0, 0.8], "keys": ["ring_clink", -15.0, 2.2], "whoosh": ["whoosh", -10.0, 1.0], "drum": ["hit_heavy", -6.0, 0.55],
}


func mestre(nome: String) -> void:
	var chave := "id:mestre_" + nome
	var def: Array = MESTRE_SONS.get(nome, ["whoosh", -12.0, 1.0])
	if not _fluxos.has(chave):
		var lista := _carregar_variacoes("mestre_" + nome)
		_fluxos[chave] = lista if not lista.is_empty() else _carregar_variacoes(str(def[0]))
	var proprio: bool = ResourceLoader.exists(PASTA + "mestre_" + nome + ".wav")
	_tocar(chave, float(def[1]) if not proprio else -6.0, 0.04, 1.0 if proprio else float(def[2]))


## 10e2: os sons do DONO (assets/sfx/dono_*.wav), todos a -6 dB como os do Vigia. Nomes: spur, draw_hit, draw_broken, fall, hat_roll, pistol_melt, ember, rise,
## soul_warn, soul_grab, soul_take, soul_back, soul_swallow, soul_keep, ko. Sem o arquivo, nao toca (silencio) em vez de erro.
func dono(nome: String) -> void:
	var chave := "id:dono_" + nome
	if not _fluxos.has(chave):
		_fluxos[chave] = _carregar_variacoes("dono_" + nome)
	_tocar(chave, -6.0, 0.02, 1.0)


## 11a: os sons do JOHN mais velho (assets/sfx/john_*.wav, quando existirem). Reserva sem o arquivo: heavy = o ar do gancho (grave), wind = o couro rangendo,
## spot_off = o estalo de holofote do Reencontro (sem o arquivo, relay_tuc), drum = a batida do letreiro.
const JOHN_SONS := {"heavy": ["whoosh", -3.0, 0.6], "wind": ["glove_leather", -14.0, 0.8], "spot_off": ["relay_tuc", -8.0, 0.9], "drum": ["hit_heavy", -6.0, 0.55]}


func john(nome: String) -> void:
	var chave := "id:john_" + nome
	var def: Array = JOHN_SONS.get(nome, ["whoosh", -12.0, 1.0])
	if not _fluxos.has(chave):
		var lista := _carregar_variacoes("john_" + nome)
		_fluxos[chave] = lista if not lista.is_empty() else _carregar_variacoes(str(def[0]))
	var proprio: bool = ResourceLoader.exists(PASTA + "john_" + nome + ".wav")
	_tocar(chave, float(def[1]) if not proprio else -6.0, 0.04, 1.0 if proprio else float(def[2]))


## O soco de sempre, abafado pelo pano: -4 dB e filtro de graves.
func golpe_abafado(forte: bool) -> void:
	_garantir_abafado()
	_tocar("punch_", -8.0, 0.05, 0.95, BARRAMENTO_ABAFADO)
	if forte:
		_tocar("hit_heavy", -7.0, 0.03, 0.95, BARRAMENTO_ABAFADO)
