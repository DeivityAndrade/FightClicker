extends SceneTree
## Gera os sons PLACEHOLDER (Fases 2 e 3) em assets/sfx/*.wav, 100% sintetizados por código
## (seno, ruído e envelopes). Nada baixado: origem = este script.
## Uso: godot --headless --path E:/Fightclicker --script res://tools/sfx/make_sfx.gd
## Depois rode `--import` uma vez para o Godot gerar os .import.

const TAXA := 22050
const PASTA := "res://assets/sfx/"

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 20261105
	# Impacto de soco: 4 variações de tom.
	var tons := [0.85, 1.0, 1.15, 1.3]
	for i in tons.size():
		_salvar("punch_%d" % (i + 1), _soco(tons[i], false))
	_salvar("punch_crit", _soco(1.0, true))
	_salvar("rope_1", _corda(1.0))
	_salvar("rope_2", _corda(1.18))
	_salvar("step_1", _passo(1.0))
	_salvar("step_2", _passo(1.2))
	_salvar("buy", _compra())
	_salvar("focus", _foco())
	# Fase 3 (depois dos antigos: a sequência do ruído dos sons da Fase 2 não muda).
	_salvar("hit_heavy", _golpe_forte())
	_salvar("whoosh", _whoosh())
	_salvar("block", _bloqueio())
	_salvar("ko", _queda())
	_salvar("bell_start", _sino(2, 0.34))
	_salvar("bell_end", _sino(3, 0.24))
	_salvar("crowd", _publico())
	_salvar("win", _vitoria())
	_salvar("lose", _derrota())
	_salvar("coin", _moeda())
	# Fase 6a (DEPOIS de todos os antigos: o ruído tem semente fixa e a ordem mudaria os sons que já existem).
	# Voz: um arquivo por timbre e por vogal (u, o, a, e, i = 0, +2, +4, +5, +7 semitons acima da base).
	var vogais := ["u", "o", "a", "e", "i"]
	var passos := [0, 2, 4, 5, 7]
	for timbre in [["first", 180.0], ["coach", 110.0], ["disciple", 260.0]]:
		for k in vogais.size():
			_salvar("voice_%s_%s" % [timbre[0], vogais[k]], _voz(timbre[0], timbre[1] * pow(2.0, passos[k] / 12.0)))
	_salvar("strap_rip", _fecho_rasgando())
	_salvar("tap_glove", _toque_de_luva())
	# Fase 6b1 (DEPOIS dos da 6a, pelo mesmo motivo): sons da cena da sucessão e do toque do mentor sem luva.
	_salvar("bag_catch", _saco_segurado())
	_salvar("chain_creak", _corrente_rangendo())
	_salvar("lamp_hum", _lampada_zumbindo())
	_salvar("strap_open", _fecho_abrindo())
	_salvar("glove_leather", _couro_deslizando())
	_salvar("ring_clink", _argola_tilintando())
	_salvar("door_shake", _porta_tremendo())
	_salvar("door_roll", _porta_de_enrolar())
	_salvar("door_jam", _porta_travando())
	_salvar("strap_close", _fecho_colando())
	_salvar("tap_fist", _toque_de_punho())
	# Fase 6c1 (DEPOIS dos da 6b1, pelo mesmo motivo): chegada à academia.
	_salvar("gym_door_open", _porta_da_rua(true))
	_salvar("gym_door_close", _porta_da_rua(false))
	_salvar("metal_bump", _ferro_batendo())
	_salvar("crate_down", _caixote_pousando())
	_salvar("nail_knock", _batida_na_madeira())
	_salvar("frame_scrape", _moldura_raspando())
	_salvar("tube_start", _tubo_acendendo())
	# Fase 8a1 (DEPOIS de todos os outros, pelo mesmo motivo): a voz do James Blindado (timbre "rival", 240 Hz base; serrilhada e nasal).
	for k in vogais.size():
		_salvar("voice_rival_%s" % vogais[k], _voz("rival", 240.0 * pow(2.0, passos[k] / 12.0)))
	# Fase 10c1-sons (DEPOIS de todos os antigos: o ruído tem semente fixa). O Visitante e a passiva BORRACHA.
	_salvar("boing", _boing())
	for k in vogais.size():
		_salvar("voice_visitor_%s" % vogais[k], _voz_visitante(vogais[k]))
	_salvar("ufo_hum", _ufo_zumbindo())
	_salvar("ufo_beam", _ufo_feixe())
	_salvar("relay_tuc", _rele_tuc())
	_salvar("ladder_clank", _escada_tilintando())
	_salvar("rubber_step", _passo_de_borracha())
	_salvar("mask_fwip", _mascara_fwip())
	_salvar("cymbal_short", _prato_curto())
	_salvar("sheet_whoosh", _pano_voando())  # 10c2: o pano do LENÇOL voando (na saída a tela toca o mesmo som 2 semitons acima)
	# Fase 10d1 (DEPOIS de todos: o ruido tem semente fixa). Os sons do urso, graves e pesados, nada gritante.
	_salvar("bear_stand", _urso_grunhido(0.45, 70.0, 0.5))
	_salvar("bear_paw", _urso_ar(0.22, 0.05))
	_salvar("bear_scratch", _urso_rasgo())
	_salvar("bear_land", _urso_baque(0.3, 52.0))
	_salvar("bear_breath", _urso_bafo())
	_salvar("bear_step", _urso_baque(0.2, 64.0))
	_salvar("bear_creak", _urso_rangido(0.3))
	_salvar("bear_break", _urso_madeira_quebrando())
	_salvar("bear_drum", _urso_baque(0.26, 78.0))
	_salvar("bear_cough", _urso_tosse())
	# Fase 10d2 (DEPOIS de todos: o ruido tem semente fixa). Os sons do ciborgue A PRENSA: maquina de usina feita em oficina.
	_salvar("cib_tss", _cib_vapor(0.16, 0.5))
	_salvar("cib_jam", _cib_travada())
	_salvar("cib_plim", _cib_plim())
	_salvar("cib_slap", _cib_tapa())
	_salvar("cib_land", _cib_pouso())
	_salvar("cib_drop", _cib_queda())
	_salvar("cib_spark", _cib_faisca())
	_salvar("cib_drum", _cib_batida())
	# Fase 10e1 (DEPOIS de todos): os sons do VIGIA e da sua sombra.
	_salvar("mestre_lantern_on", _mestre_lanterna(true))
	_salvar("mestre_shadow_rise", _mestre_sombra_sobe())
	_salvar("mestre_echo_hit", _mestre_eco())
	_salvar("mestre_shadow_land", _mestre_sombra_deita())
	_salvar("mestre_lantern_off", _mestre_lanterna(false))
	_salvar("mestre_keys", _mestre_chaveiro())
	_salvar("mestre_whoosh", _mestre_direto())
	_salvar("mestre_drum", _mestre_letreiro())
	# Fase 10e2 (DEPOIS de todos): os sons do DONO do torneio (Cobrador e Credor).
	_salvar("dono_spur", _dono_espora(false))
	_salvar("dono_draw_hit", _dono_saque())
	_salvar("dono_draw_broken", _dono_espora(true))
	_salvar("dono_fall", _dono_queda())
	_salvar("dono_hat_roll", _dono_chapeu())
	_salvar("dono_pistol_melt", _dono_pistola_derrete())
	_salvar("dono_ember", _dono_brasa(0.7, true))
	_salvar("dono_rise", _dono_levanta())
	_salvar("dono_soul_warn", _dono_brasa(0.5, false))
	_salvar("dono_soul_grab", _dono_agarrao())
	_salvar("dono_soul_take", _dono_alma(true))
	_salvar("dono_soul_back", _dono_alma(false))
	_salvar("dono_soul_swallow", _dono_engole())
	_salvar("dono_soul_keep", _dono_tampa())
	_salvar("dono_ko", _dono_ko())
	print("sfx gerados em ", PASTA)
	# Fase 11a (DEPOIS de todos: o ruido tem semente fixa). A voz do John mais velho: o `first` uma terca abaixo (145 Hz), mesmo molde.
	for k in vogais.size():
		_salvar("voice_first_old_%s" % vogais[k], _voz("first", 145.0 * pow(2.0, passos[k] / 12.0)))
	# Fase 11a (depois da voz): os 4 sons do Reencontro e da luta do John.
	_salvar("john_heavy", _john_gancho())
	_salvar("spot_off", _holofote_estala())
	_salvar("glove_rub", _luva_esfrega())
	_salvar("intro_drums", _tambor_letreiro())
	# Fase 11b (DEPOIS de todos: o ruido tem semente fixa). Os 3 sons da Vitoria final e dos creditos (pendentes no cena_player.json).
	_salvar("breath_old", _folego_velho())
	_salvar("post_thud", _poste_batendo())
	_salvar("pencil_scratch", _lapis_raspando())
	quit(0)


func _soco(tom: float, critico: bool) -> PackedFloat32Array:
	var dur := 0.34 if critico else 0.17
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		# Corpo grave: seno que desce de ~170 Hz para ~55 Hz.
		var f := (55.0 + 120.0 * exp(-t * 30.0)) * tom
		fase += TAU * f / TAXA
		var corpo := sin(fase) * exp(-t * 20.0)
		# Estalo de couro: ruído passa-baixa que morre rápido.
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.45
		var estalo := lp * exp(-t * 75.0) * 0.9
		var v := corpo * 0.9 + estalo
		if critico:
			v += sin(TAU * 880.0 * t) * exp(-t * 13.0) * 0.28
			v += sin(TAU * 1320.0 * t) * exp(-t * 17.0) * 0.18
		s[i] = tanh(v * 1.3)
	return s


func _corda(tom: float) -> PackedFloat32Array:
	var n := int(0.16 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / 0.16
		var r := _rng.randf_range(-1.0, 1.0)
		var c1 := 0.10 + 0.35 * x * tom
		a += (r - a) * c1
		b += (a - b) * 0.5
		var amp := sin(PI * x) * 0.8
		var v := (a - b) * 2.2 * amp
		# "Tec" da corda batendo no chão no fim.
		if t > 0.12:
			v += sin(TAU * 260.0 * tom * t) * exp(-(t - 0.12) * 120.0) * 0.5
		s[i] = tanh(v)
	return s


func _passo(tom: float) -> PackedFloat32Array:
	var n := int(0.09 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (95.0 * tom - 400.0 * t) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.25
		s[i] = tanh((sin(fase) * exp(-t * 45.0) + lp * exp(-t * 90.0) * 0.5) * 1.2)
	return s


func _compra() -> PackedFloat32Array:
	var n := int(0.26 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var f := 523.25 if t < 0.09 else 784.0
		var te := t if t < 0.09 else t - 0.09
		# Onda triangular: som de "moeda" suave.
		var ph := fmod(t * f, 1.0)
		var tri := 4.0 * absf(ph - 0.5) - 1.0
		s[i] = tri * exp(-te * 14.0) * 0.55
	return s


func _foco() -> PackedFloat32Array:
	var n := int(0.05 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		s[i] = sin(TAU * 660.0 * t) * exp(-t * 70.0) * 0.5
	return s


# --- Fase 3 ---

# Baque pesado (crítico, contra-golpe, K.O.): seno grave descendo e estalo abafado.
func _golpe_forte() -> PackedFloat32Array:
	var n := int(0.34 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (40.0 + 110.0 * exp(-t * 22.0)) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.18
		s[i] = tanh((sin(fase) * exp(-t * 11.0) * 1.1 + lp * exp(-t * 45.0) * 0.8) * 1.5)
	return s


# Vento de um soco que passa: ruído filtrado que sobe e desce.
func _whoosh() -> PackedFloat32Array:
	var n := int(0.24 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / 0.24
		var c := 0.06 + 0.5 * sin(PI * x)
		a += (_rng.randf_range(-1.0, 1.0) - a) * c
		b += (a - b) * 0.35
		s[i] = tanh((a - b) * 3.0 * sin(PI * x) * 0.9)
	return s


# "Tok" curto de luva em luva (defesa).
func _bloqueio() -> PackedFloat32Array:
	var n := int(0.13 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.5
		var v := sin(TAU * 330.0 * t) * exp(-t * 38.0) * 0.7 + sin(TAU * 495.0 * t) * exp(-t * 50.0) * 0.4
		s[i] = tanh(v + lp * exp(-t * 120.0) * 0.8)
	return s


# Queda: corpo no chão, uma batida grave e outra mais fraca (quicando).
func _queda() -> PackedFloat32Array:
	var n := int(0.7 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var fase2 := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (34.0 + 80.0 * exp(-t * 18.0)) / TAXA
		var v := sin(fase) * exp(-t * 7.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.12
		v += lp * exp(-t * 28.0) * 0.9
		if t > 0.2:
			var t2 := t - 0.2
			fase2 += TAU * (30.0 + 55.0 * exp(-t2 * 20.0)) / TAXA
			v += sin(fase2) * exp(-t2 * 12.0) * 0.5
		s[i] = tanh(v * 1.4)
	return s


# Sino de ringue: parciais inarmônicos; `batidas` pancadas espaçadas por `passo` segundos.
func _sino(batidas: int, passo: float) -> PackedFloat32Array:
	var dur := passo * (batidas - 1) + 0.9
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var parciais := [1.0, 2.76, 5.4, 8.93]
	var amps := [1.0, 0.55, 0.3, 0.15]
	var decs := [4.5, 6.5, 9.0, 13.0]
	for b in batidas:
		var t0 := b * passo
		var i0 := int(t0 * TAXA)
		for i in range(i0, n):
			var t := float(i - i0) / TAXA
			var v := 0.0
			for k in 4:
				v += sin(TAU * 620.0 * parciais[k] * t) * amps[k] * exp(-t * decs[k])
			s[i] += v * 0.42
	for i in n:
		s[i] = tanh(s[i])
	return s


# Torcida: ruído passa-baixa que cresce e some, com palmas picadas por cima.
func _publico() -> PackedFloat32Array:
	var n := int(1.4 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var palma := 0.0
	for i in n:
		var t := float(i) / TAXA
		var env := minf(t / 0.35, 1.0) * exp(-maxf(t - 0.35, 0.0) * 2.3)
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.22
		lp2 += (lp - lp2) * 0.4
		if _rng.randf() < 0.004:
			palma = 1.0
		palma *= 0.9
		s[i] = tanh((lp2 * 1.6 + r * palma * 0.25) * env * 1.5)
	return s


# Vitória: arpejo ascendente (dó, mi, sol, dó) com brilho no fim.
func _vitoria() -> PackedFloat32Array:
	var notas := [523.25, 659.25, 783.99, 1046.5]
	var n := int(1.0 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in notas.size():
		var i0 := int(k * 0.11 * TAXA)
		var dur_decay := 5.0 if k < 3 else 2.8
		for i in range(i0, n):
			var t := float(i - i0) / TAXA
			var ph := fmod(t * notas[k], 1.0)
			var tri := 4.0 * absf(ph - 0.5) - 1.0
			s[i] += (tri * 0.5 + sin(TAU * notas[k] * 2.0 * t) * 0.15) * exp(-t * dur_decay) * 0.55
	for i in n:
		s[i] = tanh(s[i])
	return s


# Derrota: três notas descendo, "wah wah wah" mole.
func _derrota() -> PackedFloat32Array:
	var notas := [440.0, 349.23, 293.66]
	var n := int(1.1 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in notas.size():
		var i0 := int(k * 0.26 * TAXA)
		for i in range(i0, n):
			var t := float(i - i0) / TAXA
			var f: float = notas[k] * (1.0 - 0.03 * minf(t * 4.0, 1.0))
			var ph := fmod(t * f, 1.0)
			var saw := 2.0 * ph - 1.0
			s[i] += (saw * 0.3 + sin(TAU * f * t) * 0.4) * exp(-t * (3.2 if k < 2 else 2.0)) * 0.55
	for i in n:
		s[i] = tanh(s[i])
	return s


# Moeda: dois "plim" agudos (mais brilhante que o `buy`).
func _moeda() -> PackedFloat32Array:
	var n := int(0.3 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var f := 987.77 if t < 0.07 else 1318.5
		var te := t if t < 0.07 else t - 0.07
		var v := sin(TAU * f * t) * 0.6 + sin(TAU * f * 2.0 * t) * 0.2 + sin(TAU * f * 3.0 * t) * 0.07
		s[i] = v * exp(-te * 13.0) * 0.6
	return s


func _salvar(nome: String, amostras: PackedFloat32Array) -> void:
	var bytes := PackedByteArray()
	bytes.resize(amostras.size() * 2)
	for i in amostras.size():
		bytes.encode_s16(i * 2, int(clampf(amostras[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = TAXA
	w.stereo = false
	w.data = bytes
	var erro := w.save_to_wav(PASTA + nome + ".wav")
	if erro != OK:
		push_error("make_sfx: falha ao gravar %s (%d)" % [nome, erro])


# --- Fase 6a: voz dos balões e sons do gesto (docs/cutscenes/balao-e-voz.md §6) ---

# Blip de voz de um timbre ("first", "coach" ou "disciple") na frequência f0. Sem tanh: a onda fica limpa.
func _voz(timbre: String, f0: float) -> PackedFloat32Array:
	var dur := 0.040
	var ataque := 0.003
	var queda := 38.0
	var soltura := 0.005
	var pico := 0.85
	if timbre == "coach":
		dur = 0.048
		ataque = 0.006
		queda = 26.0
		soltura = 0.006
		pico = 0.90
	elif timbre == "rival":
		dur = 0.036
		ataque = 0.002
		queda = 40.0
		soltura = 0.004
		pico = 0.75
	elif timbre == "disciple":
		dur = 0.034
		ataque = 0.002
		queda = 45.0
		soltura = 0.004
		pico = 0.78
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0  # começa em 0 para não estalar
	var lp := 0.0
	var lp_ruido := 0.0
	for i in n:
		var t := float(i) / TAXA
		var f := f0
		if timbre == "rival":
			f = f0 * (1.0 + 0.02 * sin(TAU * 30.0 * t))  # o tremidinho curto: o "serrilhado"
		elif timbre == "first":
			f = f0 * (1.0 + 0.10 * exp(-t * 90.0))  # o "bup": começa 10% acima e cai
		elif timbre == "coach":
			f = f0 * (1.0 - 0.05 * t / dur)
		else:
			f = f0 * (1.0 + 0.04 * t / dur)
		fase += TAU * f / TAXA
		var seno := sin(fase)
		var v := 0.0
		if timbre == "rival":
			# dente de serra, passa-alta de 1 polo (tira o peito da voz = nasal) e passa-baixa x0,45 (lixa o agudo)
			var x := 2.0 * fmod(fase / TAU, 1.0) - 1.0
			lp += (x - lp) * 0.10
			v = (x - lp) * 0.45
		elif timbre == "first":
			lp += (signf(seno) - lp) * 0.30
			v = lp + 0.15 * seno
		elif timbre == "coach":
			lp += (signf(seno) - lp) * 0.18
			v = lp
			lp_ruido += (_rng.randf_range(-1.0, 1.0) - lp_ruido) * 0.5
			if seno > 0.0:
				v += lp_ruido * 0.30  # a rouquidão só na metade positiva da onda
		else:
			var ph := fmod(fase / TAU, 1.0)
			v = 4.0 * absf(ph - 0.5) - 1.0
		var env := minf(t / ataque, 1.0) * exp(-maxf(t - ataque, 0.0) * queda)
		if t > dur - soltura:
			env *= maxf((dur - t) / soltura, 0.0)
		s[i] = v * env
	return _normalizar(s, pico)


# Fecho da luva puxado com os dentes: ruído passa-alta que fica mais agudo, em grãos que aceleram (70 a 150 por s).
func _fecho_rasgando() -> PackedFloat32Array:
	var dur := 0.16
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var inicio_grao := 0.0
	var proximo_grao := 1.0 / 70.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.25
		var alta := r - lp
		lp2 += (alta - lp2) * (0.35 + 0.45 * x)
		if t >= proximo_grao:
			inicio_grao = t
			proximo_grao += 1.0 / (70.0 + 80.0 * x)
		var v := lp2 * exp(-(t - inicio_grao) * 400.0) * pow(x, 0.6)
		if t > dur - 0.008:
			v *= maxf((dur - t) / 0.008, 0.0)
		s[i] = v
	return _normalizar(s, 0.5)


# Toque de luva em luva: mais seco e curto que o soco, mais grave que o bloqueio.
func _toque_de_luva() -> PackedFloat32Array:
	var n := int(0.075 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (150.0 + 90.0 * exp(-t * 60.0)) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.35
		var v := sin(fase) * 0.8 * exp(-t * 48.0) + lp * 0.6 * exp(-t * 170.0)
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.6)


# Escala a onda para que o pico (valor absoluto) seja `alvo`.
func _normalizar(s: PackedFloat32Array, alvo: float) -> PackedFloat32Array:
	var maximo := 0.0
	for v in s:
		maximo = maxf(maximo, absf(v))
	if maximo > 0.0:
		for i in s.size():
			s[i] = s[i] / maximo * alvo
	return s


# --- Fase 6b1: cena da sucessão (docs/cutscenes/pedidos-6b1.md §3) ---

# Duas mãos paradas no saco: baque grave e abafado, sem estalo (um 2º baque menor logo depois).
func _saco_segurado() -> PackedFloat32Array:
	var n := int(0.25 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var fase2 := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (48.0 + 52.0 * exp(-t * 26.0)) / TAXA
		var v := sin(fase) * exp(-t * 17.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.07  # ruído bem passa-baixa: couro, não estalo
		v += lp * exp(-t * 34.0) * 1.1
		if t > 0.05:
			var t2 := t - 0.05
			fase2 += TAU * (44.0 + 36.0 * exp(-t2 * 30.0)) / TAXA
			v += sin(fase2) * exp(-t2 * 22.0) * 0.4
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.85)


# Corrente do saco (laço de 0,9 s): rangidos metálicos irregulares. Cada rangido acaba antes do fim e nenhum
# começa colado no começo, então a emenda do laço fica em silêncio.
func _corrente_rangendo() -> PackedFloat32Array:
	var dur := 0.9
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var rangidos := [0.03, 0.14, 0.2, 0.36, 0.47, 0.52, 0.66, 0.75]
	for r in rangidos:
		var i0 := int(r * TAXA)
		var f1 := _rng.randf_range(1700.0, 2300.0)
		var f2 := f1 * _rng.randf_range(1.45, 1.75)
		var forca := _rng.randf_range(0.5, 1.0)
		var queda := _rng.randf_range(38.0, 70.0)
		for i in range(i0, mini(n, i0 + int(0.12 * TAXA))):
			var t := float(i - i0) / TAXA
			var env := minf(t / 0.002, 1.0) * exp(-t * queda)
			s[i] += (sin(TAU * f1 * t) * 0.6 + sin(TAU * f2 * t) * 0.4) * env * forca
	# Roçar contínuo e baixo por baixo dos rangidos.
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.3
		s[i] += lp * 0.05 * sin(PI * t / dur)
	return _normalizar(s, 0.7)


# Zumbido da lâmpada (laço de 1,0 s): 100 Hz com harmônicos. Todas as frequências são inteiras e a duração é 1 s,
# então o fim emenda no começo sem estalo.
func _lampada_zumbindo() -> PackedFloat32Array:
	var n := TAXA  # exatamente 1,0 s
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var v := sin(TAU * 100.0 * t) * 0.6 + sin(TAU * 200.0 * t + 0.7) * 0.28 + sin(TAU * 300.0 * t + 1.9) * 0.12
		v *= 1.0 + 0.08 * sin(TAU * 4.0 * t)
		s[i] = v
	return _normalizar(s, 0.5)


# Fecho abrindo devagar: o strap_rip ao contrário, mais longo e mais grave (grãos que desaceleram, ruído menos agudo).
func _fecho_abrindo() -> PackedFloat32Array:
	var dur := 0.35
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var inicio_grao := 0.0
	var proximo_grao := 1.0 / 130.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.12
		var alta := r - lp
		lp2 += (alta - lp2) * (0.55 - 0.35 * x)
		if t >= proximo_grao:
			inicio_grao = t
			proximo_grao += 1.0 / (130.0 - 90.0 * x)
		var v := lp2 * exp(-(t - inicio_grao) * 300.0) * pow(1.0 - x, 0.5)
		if t < 0.01:
			v *= t / 0.01
		if t > dur - 0.01:
			v *= maxf((dur - t) / 0.01, 0.0)
		s[i] = v
	return _normalizar(s, 0.5)


# Couro deslizando: ruído filtrado que sobe e desce devagar, com um leve ranger.
func _couro_deslizando() -> PackedFloat32Array:
	var dur := 0.3
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		var env := pow(sin(PI * x), 1.4)
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.28
		b += (a - b) * 0.5
		var v := (a - b) * 2.4 * env
		v *= 0.75 + 0.25 * sin(TAU * 38.0 * t)  # o ranger do couro
		s[i] = v
	return _normalizar(s, 0.6)


# Argola de metal: um tilintar agudo e seco.
func _argola_tilintando() -> PackedFloat32Array:
	var n := int(0.15 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var v := sin(TAU * 2650.0 * t) * exp(-t * 30.0) + sin(TAU * 4130.0 * t) * exp(-t * 42.0) * 0.55 \
			+ sin(TAU * 6020.0 * t) * exp(-t * 60.0) * 0.25
		if t < 0.0015:
			v *= t / 0.0015
		s[i] = v
	return _normalizar(s, 0.55)


# Chapa de aço tremendo: duas batidas rápidas e o chocalho que sobra.
func _porta_tremendo() -> PackedFloat32Array:
	var n := int(0.4 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for k in 2:
		var i0 := int(k * 0.13 * TAXA)
		var forca := 1.0 if k == 0 else 0.8
		var fase := 0.0
		for i in range(i0, n):
			var t := float(i - i0) / TAXA
			fase += TAU * (95.0 + 60.0 * exp(-t * 40.0)) / TAXA
			var corpo := sin(fase) * exp(-t * 24.0)
			a += (_rng.randf_range(-1.0, 1.0) - a) * 0.55
			b += (a - b) * 0.3
			var chocalho := (a - b) * 1.8 * exp(-t * 9.0) * (0.55 + 0.45 * sin(TAU * 42.0 * t))
			s[i] += (corpo * 0.8 + chocalho) * forca
	for i in n:
		s[i] = tanh(s[i] * 1.2)
	return _normalizar(s, 0.9)


# Porta de enrolar subindo: o chocalho das lâminas acelera e o tom sobe (estalinhos cada vez mais rápidos).
func _porta_de_enrolar() -> PackedFloat32Array:
	var dur := 0.8
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var proximo := 0.01
	var inicio := 0.0
	var f := 700.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		if t >= proximo:
			inicio = t
			proximo += 1.0 / (20.0 + 22.0 * x)  # 20 -> 42 lâminas por segundo
			f = 650.0 + 1150.0 * x * _rng.randf_range(0.9, 1.1)
		var te := t - inicio
		var estalo := sin(TAU * f * te) * exp(-te * 120.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * (0.2 + 0.4 * x)
		var v := estalo * 0.7 + lp * 0.18
		var env := minf(t / 0.04, 1.0) * minf((dur - t) / 0.06, 1.0)
		s[i] = v * env
	return _normalizar(s, 0.8)


# Tranco seco de metal travando, com a vibração que sobra.
func _porta_travando() -> PackedFloat32Array:
	var n := int(0.2 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (70.0 + 80.0 * exp(-t * 90.0)) / TAXA
		var v := sin(fase) * exp(-t * 45.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.5
		v += lp * exp(-t * 140.0) * 0.7
		v += (sin(TAU * 540.0 * t) * 0.35 + sin(TAU * 1130.0 * t) * 0.2) * exp(-t * 20.0) * (0.6 + 0.4 * sin(TAU * 55.0 * t))
		s[i] = tanh(v * 1.3)
	return _normalizar(s, 0.9)


# Velcro colando: um "kshh" curto e liso, sem os grãos do strap_rip, e um toquinho de apoio no fim.
func _fecho_colando() -> PackedFloat32Array:
	var dur := 0.12
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.4
		b += (a - b) * 0.45
		var env := minf(t / 0.02, 1.0) * exp(-maxf(t - 0.02, 0.0) * 22.0)
		var v := (a - b) * 2.0 * env
		if t > 0.07:
			var t2 := t - 0.07
			v += sin(TAU * 210.0 * t2) * exp(-t2 * 70.0) * 0.5  # o toquinho de apertar
		if x > 0.9:
			v *= maxf((1.0 - x) / 0.1, 0.0)
		s[i] = v
	return _normalizar(s, 0.5)


# Punho em punho, sem couro: o tap_glove mais seco e mais agudo (osso em osso).
func _toque_de_punho() -> PackedFloat32Array:
	var n := int(0.075 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (330.0 + 170.0 * exp(-t * 70.0)) / TAXA
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.5
		var v := sin(fase) * 0.7 * exp(-t * 75.0) + (alta - lp) * 0.7 * exp(-t * 240.0)
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.6)


# --- Fase 6c1 (DEPOIS de todos os antigos: ruído com semente fixa) ---

# Porta de madeira com mola da academia (0,3 s): rangido curto e batida macia. Abrindo: rangido que sobe e estalo de trinco.
# Fechando: rangido que desce e a batida macia no fim.
func _porta_da_rua(abrindo: bool) -> PackedFloat32Array:
	var dur := 0.3
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	var fim_rangido := 0.19 if abrindo else 0.16
	for i in n:
		var t := float(i) / TAXA
		var x := minf(t / fim_rangido, 1.0)
		var f := (260.0 + 160.0 * x) if abrindo else (420.0 - 170.0 * x)
		fase += TAU * f / TAXA
		var rangido := 0.0
		if t < fim_rangido:
			# Dente de serra suave com tremor: madeira esfregando.
			var ph := fmod(fase / TAU, 1.0)
			rangido = (ph * 2.0 - 1.0) * 0.45 * sin(PI * x) * (0.75 + 0.25 * sin(TAU * 38.0 * t))
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.2
		var v := rangido + lp * 0.12 * sin(PI * x)
		var t_batida := 0.2 if abrindo else 0.17
		if t >= t_batida:
			var te := t - t_batida
			var corpo := sin(TAU * 120.0 * te)
			v += corpo * exp(-te * (60.0 if abrindo else 35.0)) * (0.35 if abrindo else 0.75)
		s[i] = v
	return _normalizar(s, 0.7)


# Ferro oco batendo em madeira (0,25 s), com o chocalho da correia depois.
func _ferro_batendo() -> PackedFloat32Array:
	var n := int(0.25 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var v := sin(TAU * 135.0 * t) * exp(-t * 38.0) * 0.8
		v += (sin(TAU * 410.0 * t) * 0.35 + sin(TAU * 870.0 * t) * 0.22 + sin(TAU * 1430.0 * t) * 0.1) * exp(-t * 26.0)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.45
		# Chocalho: duas rajadas de ruído depois da batida.
		var rajada := exp(-pow((t - 0.07) / 0.02, 2.0)) + 0.7 * exp(-pow((t - 0.13) / 0.025, 2.0)) + 0.4 * exp(-pow((t - 0.19) / 0.02, 2.0))
		v += lp * rajada * 0.35
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.8)


# Caixote de madeira pousando no piso de borracha (0,15 s): batida surda, sem ressonância.
func _caixote_pousando() -> PackedFloat32Array:
	var n := int(0.15 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (115.0 - 45.0 * minf(t / 0.1, 1.0)) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.3
		var v := sin(fase) * exp(-t * 32.0) * 0.85 + lp * exp(-t * 110.0) * 0.45
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.7)


# Uma batida seca de palma em madeira (0,1 s). Uma só.
func _batida_na_madeira() -> PackedFloat32Array:
	var n := int(0.1 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.35
		var v := sin(TAU * 230.0 * t) * exp(-t * 80.0) * 0.7 + (alta - lp) * exp(-t * 180.0) * 0.6 + sin(TAU * 610.0 * t) * exp(-t * 110.0) * 0.25
		s[i] = tanh(v * 1.2)
	return _normalizar(s, 0.65)


# Moldura raspando na parede (0,25 s): ruído passa-banda que desliza e some.
func _moldura_raspando() -> PackedFloat32Array:
	var dur := 0.25
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		var c := 0.18 + 0.22 * sin(PI * x)  # a banda sobe e desce
		a += (_rng.randf_range(-1.0, 1.0) - a) * c
		b += (a - b) * 0.5
		var env := sin(PI * x) * (0.7 + 0.3 * sin(TAU * 47.0 * t))
		s[i] = (a - b) * 2.4 * env
	return _normalizar(s, 0.5)


# Reator de lâmpada de tubo (0,5 s): estalos irregulares e zumbido que sobe. Sem batida ritmada.
func _tubo_acendendo() -> PackedFloat32Array:
	var dur := 0.5
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var proximo := 0.03
	var inicio := -1.0
	var f := 900.0
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		if t >= proximo:
			inicio = t
			f = _rng.randf_range(700.0, 1900.0)
			proximo += _rng.randf_range(0.025, 0.11)  # intervalos irregulares de propósito
		var estalo := 0.0
		if inicio >= 0.0:
			var te := t - inicio
			estalo = sin(TAU * f * te) * exp(-te * 160.0) * (0.9 - 0.5 * x)
		fase += TAU * (60.0 + 60.0 * x * x) / TAXA
		var zumbido := (sin(fase) + 0.5 * sin(fase * 2.0) + 0.25 * sin(fase * 3.0)) * 0.2 * smoothstep(0.1, 0.9, x)
		s[i] = estalo * 0.7 + zumbido
	return _normalizar(s, 0.6)


# --- Fase 10c1-sons (DEPOIS de todos os antigos: ruído com semente fixa) ---

# BOING da passiva BORRACHA (0,3 s): mola de borracha. Seno cujo tom balança (vibrato que morre) e cai um pouco.
func _boing() -> PackedFloat32Array:
	var dur := 0.3
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		var f := 190.0 + 230.0 * exp(-t * 7.0) + 120.0 * exp(-t * 9.0) * sin(TAU * 24.0 * t)
		fase += TAU * f / TAXA
		var v := sin(fase) * 0.8 + sin(fase * 2.0) * 0.28 * exp(-t * 14.0) + sin(fase * 3.0) * 0.1 * exp(-t * 30.0)
		var env := minf(t / 0.004, 1.0) * exp(-t * 10.0)
		if t > dur - 0.02:
			env *= maxf((dur - t) / 0.02, 0.0)
		s[i] = v * env
	return _normalizar(s, 0.8)


# Voz do Visitante (storyboard 10c1 §6): mesma nota (300 Hz) em todas as vogais, onda quadrada fina (pulso 25%),
# sem vibrato, ritmo certinho (a tela toca 12 blips/s). No fim, um "ressoar" de 15 ms meio tom acima (máscara de borracha).
# A vogal só muda o abafamento (passa-baixa): u mais escura, i mais clara.
func _voz_visitante(vogal: String) -> PackedFloat32Array:
	var coef := {"u": 0.16, "o": 0.22, "a": 0.30, "e": 0.40, "i": 0.55}
	var c: float = coef[vogal]
	var corpo := 0.045
	var eco := 0.015
	var n := int((corpo + eco) * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var no_eco := t >= corpo
		fase += TAU * (300.0 * (1.0594631 if no_eco else 1.0)) / TAXA
		var ph := fmod(fase / TAU, 1.0)
		var x := 1.0 if ph < 0.25 else -1.0
		lp += (x - lp) * c
		var env := minf(t / 0.002, 1.0)
		if no_eco:
			env *= 0.35 * (1.0 - (t - corpo) / eco)
		else:
			env *= exp(-t * 14.0) * 0.9 + 0.1
		s[i] = lp * env
	return _normalizar(s, 0.2)  # R1: a quadrada é muito mais forte que a serrilhada do rival; pico 0,2 dá o mesmo RMS (~0,12)


# Zumbido do disco (0,7 s): grave com tremolo lento e um agudo que treme. Sobe de leve.
func _ufo_zumbindo() -> PackedFloat32Array:
	var dur := 0.7
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var f1 := 0.0
	var f2 := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		f1 += TAU * (82.0 + 14.0 * x) / TAXA
		f2 += TAU * (410.0 + 40.0 * x + 14.0 * sin(TAU * 7.0 * t)) / TAXA
		var trem := 0.75 + 0.25 * sin(TAU * 9.0 * t)
		var v := (sin(f1) + 0.4 * sin(f1 * 2.0)) * 0.6 * trem + sin(f2) * 0.22
		s[i] = v * sin(PI * x) * 1.0
	return _normalizar(s, 0.55)


# Feixe de luz do disco (0,5 s): varredura que sobe com brilho "pipipi" e termina num zum.
func _ufo_feixe() -> PackedFloat32Array:
	var dur := 0.5
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var f2 := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		fase += TAU * (260.0 + 900.0 * x * x) / TAXA
		f2 += TAU * (1300.0 + 1500.0 * x) / TAXA
		var brilho := 0.5 + 0.5 * sin(TAU * 26.0 * t)
		var v := sin(fase) * 0.6 + sin(f2) * 0.22 * brilho
		s[i] = v * sin(PI * minf(x * 1.15, 1.0)) * (0.5 + 0.5 * x)
	return _normalizar(s, 0.55)


# O "tuc" do relé de cada poste (0,08 s): estalo seco com batida grave pequena.
func _rele_tuc() -> PackedFloat32Array:
	var n := int(0.08 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.5
		var v := sin(TAU * 520.0 * t) * exp(-t * 110.0) * 0.6 + sin(TAU * 140.0 * t) * exp(-t * 60.0) * 0.55 + (alta - lp) * exp(-t * 400.0) * 0.5
		s[i] = tanh(v * 1.3)
	return _normalizar(s, 0.7)


# Escadinha de metal batendo (0,3 s): duas batidas com tilintar inarmônico.
func _escada_tilintando() -> PackedFloat32Array:
	var n := int(0.3 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var v := 0.0
		for golpe in [[0.0, 1.0], [0.11, 0.6]]:
			if t >= golpe[0]:
				var te: float = t - golpe[0]
				v += golpe[1] * (sin(TAU * 740.0 * te) * 0.5 + sin(TAU * 1180.0 * te) * 0.35 + sin(TAU * 1930.0 * te) * 0.2 + sin(TAU * 310.0 * te) * 0.3) * exp(-te * 22.0)
		s[i] = v
	return _normalizar(s, 0.6)


# Passo de sola de borracha (0,1 s): "squik" curto que sobe.
func _passo_de_borracha() -> PackedFloat32Array:
	var n := int(0.1 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (800.0 + 900.0 * smoothstep(0.0, 0.08, t)) / TAXA
		var v := sin(fase) * 0.6 + sin(fase * 2.0) * 0.2
		s[i] = v * minf(t / 0.004, 1.0) * exp(-t * 28.0)
	return _normalizar(s, 0.5)


# A máscara escorregando (0,18 s): sopro de ruído que sobe e some, como borracha deslizando.
func _mascara_fwip() -> PackedFloat32Array:
	var dur := 0.18
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * (0.12 + 0.5 * x)
		b += (a - b) * 0.4
		s[i] = (a - b) * 2.4 * sin(PI * x) * (1.0 - 0.4 * x)
	return _normalizar(s, 0.5)


# O pano voando (10c2, ~0,25 s): tecido pesado cortando o ar. Ruído grave filtrado, abre e fecha devagar, com um "fofo" de tecido
# (tom baixo curto) no meio. Mais surdo e mais gordo que o whoosh de soco.
func _pano_voando() -> PackedFloat32Array:
	var dur := 0.25
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	var c := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * (0.07 + 0.16 * sin(PI * x))
		b += (a - b) * 0.35
		c += (b - c) * 0.5
		var env := pow(sin(PI * minf(1.0, x * 1.05)), 0.8) * (1.0 - 0.3 * x)
		var fofo := 0.35 * sin(TAU * 95.0 * t) * exp(-pow((x - 0.45) / 0.18, 2.0))
		s[i] = (c * 3.2 + fofo) * env
	return _normalizar(s, 0.5)


# Uma batida de prato (0,35 s): ruído agudo que morre mais devagar e dois tons metálicos.
func _prato_curto() -> PackedFloat32Array:
	var n := int(0.35 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.6
		var v := (alta - lp) * exp(-t * 16.0) * 0.8 + (sin(TAU * 3100.0 * t) * 0.15 + sin(TAU * 4700.0 * t) * 0.1) * exp(-t * 12.0)
		var env := minf(t / 0.002, 1.0)
		if t > 0.33:
			env *= maxf((0.35 - t) / 0.02, 0.0)
		s[i] = v * env
	return _normalizar(s, 0.5)


# --- Fase 10d1: sons do urso (curtos, graves, normalizados baixo) ---

# Grunhido grave (rosnado): tom baixo com leve vibração e ruído abafado.
func _urso_grunhido(dur: float, f0: float, alvo: float) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var a := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		fase += TAU * f0 * (1.0 + 0.12 * sin(TAU * 7.0 * t) - 0.2 * x) / TAXA
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.12
		var v := sin(fase) * 0.6 + sin(fase * 2.0) * 0.25 + sin(fase * 3.0) * 0.1 + a * 0.5
		s[i] = v * minf(t / 0.05, 1.0) * pow(sin(PI * minf(1.0, x * 1.02)), 0.6)
	return _normalizar(s, alvo)


# Ar deslocado por uma pata grande: ruído grave que sobe e some.
func _urso_ar(dur: float, base: float) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var x := float(i) / TAXA / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * (base + 0.12 * x)
		b += (a - b) * 0.4
		s[i] = b * 3.0 * sin(PI * x) * sin(PI * x)
	return _normalizar(s, 0.4)


# Garras rasgando: três arranhões secos em ruído um pouco mais claro.
func _urso_rasgo() -> PackedFloat32Array:
	var dur := 0.28
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.35
		var env := 0.0
		for k in 3:
			var d := t - 0.02 - k * 0.07
			if d > 0.0:
				env += exp(-d * 30.0) * (1.0 - 0.2 * k)
		s[i] = (r - lp * 0.5) * env * minf(t / 0.003, 1.0)
	return _normalizar(s, 0.35)


# Baque pesado (pata, passo, batida do letreiro): tom que cai rápido mais um estalo surdo.
func _urso_baque(dur: float, f0: float) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var a := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (f0 * (1.0 + 1.2 * exp(-t * 30.0))) / TAXA
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.15
		s[i] = (sin(fase) * 0.9 + a * 0.5 * exp(-t * 50.0)) * exp(-t * (9.0 / dur * 0.3)) * minf(t / 0.003, 1.0)
	return _normalizar(s, 0.55)


# Bafo do urso: sopro longo e grave, entra e sai devagar.
func _urso_bafo() -> PackedFloat32Array:
	var dur := 0.6
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.06
		b += (a - b) * 0.3
		s[i] = (b * 3.0 + sin(TAU * 55.0 * t) * 0.08) * pow(sin(PI * x), 1.5)
	return _normalizar(s, 0.3)


# Madeira velha rangendo sob peso: tom grave que desliza com trepidação.
func _urso_rangido(dur: float) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		fase += TAU * (140.0 + 60.0 * x + 15.0 * sin(TAU * 23.0 * t)) / TAXA
		var serra := fmod(fase / TAU, 1.0) * 2.0 - 1.0
		var trep := 0.6 + 0.4 * sin(TAU * 31.0 * t)
		s[i] = serra * trep * sin(PI * x) * 0.6 + _rng.randf_range(-0.05, 0.05)
	return _normalizar(s, 0.3)


# O banco quebrando: estalo seco, lascas e baque grave.
func _urso_madeira_quebrando() -> PackedFloat32Array:
	var dur := 0.45
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.3
		fase += TAU * (60.0 * (1.0 + exp(-t * 20.0))) / TAXA
		var estalo := (r - lp) * exp(-t * 60.0)
		var lascas := (r - lp * 0.7) * exp(-t * 14.0) * (0.3 if fmod(t, 0.06) < 0.02 else 0.08)
		var baque := sin(fase) * exp(-t * 9.0) * minf(t / 0.003, 1.0) * (1.0 if t > 0.03 else 0.0)
		s[i] = estalo * 0.8 + lascas + baque * 0.8
	return _normalizar(s, 0.5)


# Tosse grave do urso: dois "uff" curtos, ruído com tom baixo.
func _urso_tosse() -> PackedFloat32Array:
	var dur := 0.4
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.1
		fase += TAU * 90.0 / TAXA
		var env := exp(-pow((t - 0.07) / 0.04, 2.0)) + 0.7 * exp(-pow((t - 0.2) / 0.05, 2.0))
		s[i] = (a * 2.0 + sin(fase) * 0.4) * env
	return _normalizar(s, 0.4)


# Fase 10d2 - ciborgue A PRENSA.
# Vapor curto de compressor: sopro filtrado que sobe e cai.
func _cib_vapor(dur: float, nivel: float) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.55
		var env := minf(t / 0.012, 1.0) * exp(-t * (5.0 / dur))
		s[i] = (r - lp * 0.6) * env
	return _normalizar(s, nivel * 0.6)


# Travada metalica seca: clack curto + rangido de piston.
func _cib_travada() -> PackedFloat32Array:
	var n := int(0.32 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var fase2 := 0.0
	for i in n:
		var t := float(i) / TAXA
		var clack := sin(TAU * 410.0 * t) * exp(-t * 55.0) + sin(TAU * 1130.0 * t) * exp(-t * 70.0) * 0.5
		fase += TAU * (180.0 + 60.0 * sin(t * 40.0)) / TAXA
		fase2 += TAU * 233.0 / TAXA
		var ranger := (signf(sin(fase)) * 0.25 + sin(fase2) * 0.15) * (1.0 if t > 0.07 else 0.0) * exp(-(t - 0.07) * 12.0) * minf((t - 0.07) / 0.02, 1.0)
		s[i] = clack * 0.9 + maxf(ranger, -1.0)
	return _normalizar(s, 0.45)


# Destrava: "plim" de mola/metal, tom que cai um pouco.
func _cib_plim() -> PackedFloat32Array:
	var n := int(0.28 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var f := 1320.0 * (1.0 + 0.05 * exp(-t * 30.0))
		s[i] = (sin(TAU * f * t) + 0.4 * sin(TAU * f * 2.41 * t) * exp(-t * 30.0)) * exp(-t * 16.0) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.35)


# Tapa de mao de gente no metal: "tonc" abafado.
func _cib_tapa() -> PackedFloat32Array:
	var n := int(0.16 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.2
		s[i] = (sin(TAU * 260.0 * t) * 0.7 + sin(TAU * 540.0 * t) * 0.25 * exp(-t * 40.0) + lp * 0.6 * exp(-t * 90.0)) * exp(-t * 28.0) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.45)


# Aterrissagem pesada de metal no ringue: baque grave + tilintar curto.
func _cib_pouso() -> PackedFloat32Array:
	var n := int(0.4 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (58.0 * (1.0 + 1.0 * exp(-t * 28.0))) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.3
		var metal := (sin(TAU * 310.0 * t) + sin(TAU * 497.0 * t) * 0.6) * exp(-t * 22.0) * 0.25
		s[i] = (sin(fase) * exp(-t * 8.0) * 0.9 + lp * exp(-t * 60.0) * 0.4 + metal) * minf(t / 0.003, 1.0)
	return _normalizar(s, 0.55)


# Assobio curto de queda: tom que desce rapido.
func _cib_queda() -> PackedFloat32Array:
	var n := int(0.3 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (1500.0 * exp(-t * 4.0) + 300.0) / TAXA
		s[i] = sin(fase) * minf(t / 0.03, 1.0) * exp(-pow(t / 0.2, 2.0))
	return _normalizar(s, 0.25)


# Faisca: chiado eletrico curto, em estalos.
func _cib_faisca() -> PackedFloat32Array:
	var n := int(0.22 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.7
		var estalos := 1.0 if fmod(t, 0.021) < 0.006 else 0.25
		s[i] = (r - lp * 0.3) * estalos * exp(-t * 11.0) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.3)


# Batida grave (tambor/bombo da oficina).
func _cib_batida() -> PackedFloat32Array:
	var n := int(0.28 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (68.0 * (1.0 + 0.9 * exp(-t * 35.0))) / TAXA
		s[i] = sin(fase) * exp(-t * 14.0) * minf(t / 0.003, 1.0)
	return _normalizar(s, 0.5)


# Fase 10e1 - o VIGIA e a sombra.
# Lanterna: clique de interruptor + zumbido fino que sobe (acende) ou clique + zumbido que morre (apaga).
func _mestre_lanterna(acende: bool) -> PackedFloat32Array:
	var dur := 0.3 if acende else 0.26
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var clique := (sin(TAU * 2100.0 * t) * 0.6 + sin(TAU * 900.0 * t) * 0.5) * exp(-t * 130.0)
		var zumbido := 0.0
		if acende:
			var f := 330.0 + 90.0 * minf(t / 0.2, 1.0)
			zumbido = (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * minf(maxf(t - 0.02, 0.0) / 0.05, 1.0) * exp(-maxf(t - 0.12, 0.0) * 14.0) * 0.35
		else:
			var f2 := 420.0 * exp(-t * 6.0)
			zumbido = sin(TAU * f2 * t) * exp(-t * 20.0) * 0.4
		s[i] = (clique + zumbido) * minf(t / 0.001, 1.0)
	return _normalizar(s, 0.4)


# Sombra subindo: sopro grave e frio, sem brilho, como pano se erguendo.
func _mestre_sombra_sobe() -> PackedFloat32Array:
	var n := int(0.4 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * (0.05 + 0.1 * t)
		lp2 += (lp - lp2) * 0.3
		fase += TAU * (70.0 + 60.0 * t) / TAXA
		var env := sin(PI * minf(t / 0.4, 1.0)) * 0.9
		s[i] = (lp2 * 2.2 + sin(fase) * 0.35) * env
	return _normalizar(s, 0.35)


# Eco do golpe: o mesmo "tump" do soco forte, abafado (passa-baixas) e com repeticoes curtas e secas.
func _mestre_eco() -> PackedFloat32Array:
	var n := int(0.5 * TAXA)
	var seco := PackedFloat32Array()
	seco.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (95.0 * (1.0 + 1.2 * exp(-t * 40.0))) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.12
		seco[i] = (sin(fase) * exp(-t * 18.0) + lp * exp(-t * 50.0) * 0.8) * minf(t / 0.002, 1.0)
	var s := PackedFloat32Array()
	s.resize(n)
	var atrasos := [0.0, 0.07, 0.14, 0.22]
	var ganhos := [1.0, 0.45, 0.25, 0.12]
	for k in atrasos.size():
		var d := int(float(atrasos[k]) * TAXA)
		for i in range(0, n - d):
			s[i + d] += seco[i] * float(ganhos[k])
	return _normalizar(s, 0.4)


# Sombra deitando: "tum" baixo e curto, fecha a janela.
func _mestre_sombra_deita() -> PackedFloat32Array:
	var n := int(0.3 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (48.0 * (1.0 + 0.6 * exp(-t * 30.0))) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.08
		s[i] = (sin(fase) * exp(-t * 13.0) + lp * exp(-t * 40.0) * 0.5) * minf(t / 0.004, 1.0)
	return _normalizar(s, 0.45)


# Chaveiro de vigia: tres tilintares metalicos desencontrados.
func _mestre_chaveiro() -> PackedFloat32Array:
	var n := int(0.45 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var inicios := [0.0, 0.07, 0.15, 0.24]
	var freqs := [2350.0, 3070.0, 2680.0, 3410.0]
	for i in n:
		var t := float(i) / TAXA
		var v := 0.0
		for k in inicios.size():
			var tt := t - float(inicios[k])
			if tt >= 0.0:
				var f := float(freqs[k])
				v += (sin(TAU * f * tt) + 0.5 * sin(TAU * f * 1.58 * tt)) * exp(-tt * 30.0) * minf(tt / 0.001, 1.0) * (0.9 - 0.15 * k)
		s[i] = v
	return _normalizar(s, 0.3)


# Direto no ar da vinheta: chiado de ar rapido, mais agudo que o sopro da sombra.
func _mestre_direto() -> PackedFloat32Array:
	var n := int(0.2 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * (0.25 + 0.4 * t / 0.2)
		s[i] = (r - lp) * sin(PI * minf(t / 0.2, 1.0)) * 0.9
	return _normalizar(s, 0.3)


# Batida do letreiro: toc seco de madeira + baque curto.
func _mestre_letreiro() -> PackedFloat32Array:
	var n := int(0.24 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (82.0 * (1.0 + 0.8 * exp(-t * 40.0))) / TAXA
		var toc := sin(TAU * 360.0 * t) * exp(-t * 70.0) * 0.5
		s[i] = (sin(fase) * exp(-t * 16.0) + toc) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.45)


# --- Fase 10e2 - o DONO do torneio. Fase 1: seco, couro e metal. Fase 2: grave, brasa. Sem tiro, sem grito. ---

# Espora: rodela de metal girando (3 tilintares agudos e curtos). "arrasta" = mais lenta, com bufo de ar.
func _dono_espora(arrasta: bool) -> PackedFloat32Array:
	var n := int((0.42 if arrasta else 0.34) * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var inicios := [0.0, 0.09, 0.2] if arrasta else [0.0, 0.06, 0.12]
	var freqs := [1900.0, 2460.0, 2150.0]
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var v := 0.0
		for k in 3:
			var tt := t - float(inicios[k])
			if tt >= 0.0:
				var f := float(freqs[k])
				v += (sin(TAU * f * tt) + 0.6 * sin(TAU * f * 2.41 * tt)) * exp(-tt * 38.0) * minf(tt / 0.001, 1.0) * (0.9 - 0.2 * k)
		if arrasta:
			lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.1
			v += lp * sin(PI * minf(t / 0.3, 1.0)) * 0.9
		s[i] = v
	return _normalizar(s, 0.3 if arrasta else 0.7)  # o sinal (espora sem arrasto) é o aviso do saque: +7 dB para dar para ouvir (QA)


# Saque: estalo de couro (ruido agudo curtissimo) + soco seco de quadril. Nada de tiro.
func _dono_saque() -> PackedFloat32Array:
	var n := int(0.2 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.35
		var estalo := (r - lp) * exp(-t * 90.0) * 0.9
		fase += TAU * (60.0 + 130.0 * exp(-t * 35.0)) / TAXA
		var corpo := sin(fase) * exp(-t * 22.0) * 0.8
		s[i] = (estalo + corpo) * minf(t / 0.001, 1.0)
	return _normalizar(s, 0.5)


# Queda de costas: pancada de corpo no chao, seca, com poeira.
func _dono_queda() -> PackedFloat32Array:
	var n := int(0.4 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (46.0 * (1.0 + 0.9 * exp(-t * 28.0))) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.09
		s[i] = (sin(fase) * exp(-t * 10.0) + lp * exp(-t * 18.0) * 0.7) * minf(t / 0.003, 1.0)
	return _normalizar(s, 0.5)


# Chapeu rolando na aba: tocs de madeira/feltro que vao ficando mais espacados e fracos.
func _dono_chapeu() -> PackedFloat32Array:
	var n := int(0.55 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var inicios := [0.0, 0.09, 0.19, 0.31, 0.45]
	for i in n:
		var t := float(i) / TAXA
		var v := 0.0
		for k in inicios.size():
			var tt := t - float(inicios[k])
			if tt >= 0.0:
				v += sin(TAU * (230.0 - 20.0 * k) * tt) * exp(-tt * 55.0) * (1.0 - 0.18 * k)
		s[i] = v * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.3)


# Pistola derretendo: chiado de metal esquentando, com bolhas graves estalando.
func _dono_pistola_derrete() -> PackedFloat32Array:
	var n := int(0.9 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * (0.5 - 0.35 * t / 0.9)
		var chiado := (r - lp) * sin(PI * minf(t / 0.9, 1.0)) * 0.55
		var bolha := 0.0
		if _rng.randf() < 0.0025:
			bolha = 1.0
		s[i] = chiado + bolha * 0.3
	# bolhas: baixa-passa e suaviza os estalos para um "blup" grave
	var b := 0.0
	for i in n:
		b += (s[i] - b) * 0.3
		s[i] = s[i] * 0.7 + b * 2.0 * 0.3
	return _normalizar(s, 0.28)


# Brasa: crepitar grave (estalinhos baixos) sobre um sopro quente. "sobe" faz o sopro crescer.
func _dono_brasa(dur: float, sobe: bool) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var fase := 0.0
	var estalo := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.06
		lp2 += (lp - lp2) * 0.3
		fase += TAU * (62.0 + (30.0 * t / dur if sobe else 8.0 * sin(TAU * 3.0 * t))) / TAXA
		if _rng.randf() < 0.004:
			estalo = _rng.randf_range(0.4, 1.0)
		estalo *= 0.985
		var env := 0.0
		if sobe:
			env = minf(t / dur * 1.4, 1.0) * (1.0 - 0.3 * t / dur)
		else:
			env = 0.55 + 0.45 * sin(TAU * 2.2 * t)
		env *= minf(t / 0.03, 1.0) * minf((dur - t) / 0.06, 1.0)
		s[i] = (lp2 * 2.4 + sin(fase) * 0.4 + estalo * lp * 1.4) * env
	return _normalizar(s, 0.35 if sobe else 0.8)  # a mão de brasa aberta (sobe=false) é o aviso da alma: +7 dB (QA)


# Demonio se levantando: arrasto grave que sobe, com peso e brasa.
func _dono_levanta() -> PackedFloat32Array:
	var n := int(0.7 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.07
		fase += TAU * (44.0 + 40.0 * t / 0.7) / TAXA
		var env := sin(PI * minf(t / 0.7, 1.0))
		var passo := exp(-maxf(t - 0.5, 0.0) * 25.0) * (0.0 if t < 0.5 else 1.0)
		s[i] = (sin(fase) * 0.8 + lp * 2.0 + sin(TAU * 38.0 * t) * passo) * env * minf(t / 0.02, 1.0)
	return _normalizar(s, 0.4)


# Agarrao: mao de brasa fechando. Estalo seco grave + aperto (ruido baixo curto).
func _dono_agarrao() -> PackedFloat32Array:
	var n := int(0.26 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (58.0 * (1.0 + 1.0 * exp(-t * 35.0))) / TAXA
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.15
		s[i] = (sin(fase) * exp(-t * 14.0) + lp * exp(-t * 25.0) * 1.1) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.5)


# Alma: tom dourado limpo. saindo = sobe; voltando = o mesmo tom ao contrario (desce, com ataque suave).
func _dono_alma(saindo: bool) -> PackedFloat32Array:
	var dur := 0.4
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		var u := t / dur  # os dois sobem o mesmo tom (a volta não é o som ao contrário)
		var f := 520.0 * pow(2.0, 1.4 * u)
		fase += TAU * f / TAXA
		var v := sin(fase) + 0.35 * sin(fase * 2.0) + 0.12 * sin(fase * 3.0)
		var env := 0.0
		if saindo:
			env = minf(t / 0.015, 1.0) * exp(-maxf(t - 0.1, 0.0) * 5.0)
		else:
			# ataque suave e fim limpo: sobe em 60 ms, cai devagar e fecha em 30 ms
			env = minf(t / 0.06, 1.0) * pow(1.0 - t / dur, 0.8) * minf((dur - t) / 0.03, 1.0)
		s[i] = v * env
	return _normalizar(s, 0.35)


# Engolir: gluc grave e curto de garganta.
func _dono_engole() -> PackedFloat32Array:
	var n := int(0.28 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / TAXA
		fase += TAU * (150.0 * exp(-t * 9.0) + 50.0) / TAXA
		var env := sin(PI * minf(t / 0.22, 1.0)) * (1.0 if t < 0.22 else 0.0)
		var seg := exp(-maxf(t - 0.17, 0.0) * 40.0) * (0.0 if t < 0.17 else 0.5) * sin(TAU * 90.0 * t)
		s[i] = (sin(fase) * env + seg) * minf(t / 0.01, 1.0)
	return _normalizar(s, 0.45)


# Tampa do relicario fechando: clique de metal pequeno + toc surdo.
func _dono_tampa() -> PackedFloat32Array:
	var n := int(0.2 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var clique := (sin(TAU * 1500.0 * t) * 0.5 + sin(TAU * 2300.0 * t) * 0.3) * exp(-t * 110.0)
		var toc := sin(TAU * 110.0 * t) * exp(-t * 35.0) * 0.8
		s[i] = (clique + toc) * minf(t / 0.001, 1.0)
	return _normalizar(s, 0.4)


# K.O. do dono: joelhos no chao (2 baques graves) e a brasa apagando (chiado que morre).
func _dono_ko() -> PackedFloat32Array:
	var n := int(0.9 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var v := 0.0
		for k in 2:
			var tt := t - 0.0 - 0.14 * k
			if tt >= 0.0:
				v += sin(TAU * 52.0 * (1.0 + 0.6 * exp(-tt * 30.0)) * tt) * exp(-tt * 14.0) * (1.0 - 0.3 * k)
		var r := _rng.randf_range(-1.0, 1.0)
		lp += (r - lp) * 0.2
		var apaga := (r - lp) * exp(-maxf(t - 0.2, 0.0) * 6.0) * (0.0 if t < 0.2 else 1.0) * minf((t - 0.2) / 0.05, 1.0) * 0.4
		s[i] = (v + apaga) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.45)


# Gancho do John: ar grave que sobe e um "fuf" de couro no fim (0,32 s).
func _john_gancho() -> PackedFloat32Array:
	var n := int(0.32 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var x := float(i) / float(n)
		a += (_rng.randf_range(-1.0, 1.0) - a) * (0.07 + 0.2 * x)
		b += (a - b) * 0.35
		var corpo := sin(TAU * (70.0 + 50.0 * x) * float(i) / TAXA) * 0.25 * x
		s[i] = (b * 3.0 + corpo) * pow(sin(PI * minf(1.0, x * 0.95 + 0.04)), 1.5)
	return _normalizar(s, 0.5)


# Estalo seco de holofote apagando: clique agudo + zumbido que cai (0,22 s).
func _holofote_estala() -> PackedFloat32Array:
	var n := int(0.22 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var clique := _rng.randf_range(-1.0, 1.0) * exp(-t * 220.0)
		var zumbido := sin(TAU * 120.0 * t) * exp(-t * 22.0) * 0.4
		s[i] = (clique * 0.8 + zumbido) * minf(t / 0.001, 1.0)
	return _normalizar(s, 0.5)


# Luva esfregando na luva: ruído médio curto, duas passadas (0,35 s).
func _luva_esfrega() -> PackedFloat32Array:
	var n := int(0.35 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var x := float(i) / float(n)
		lp += (_rng.randf_range(-1.0, 1.0) - lp) * 0.3
		var env := pow(sin(PI * fposmod(x * 2.0, 1.0)), 2.0) * (1.0 - 0.3 * x)
		s[i] = lp * env * 1.6
	return _normalizar(s, 0.35)


# Batida grave do letreiro: um tambor só, seco (0,5 s).
func _tambor_letreiro() -> PackedFloat32Array:
	var n := int(0.5 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / TAXA
		var v := sin(TAU * 58.0 * (1.0 + 0.8 * exp(-t * 26.0)) * t) * exp(-t * 7.0)
		v += _rng.randf_range(-1.0, 1.0) * exp(-t * 90.0) * 0.25
		s[i] = v * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.6)


# Fase 11b: o folego do John velho sentado (0,7 s): ar curto e grave, entra e sai suave, sem voz.
func _folego_velho() -> PackedFloat32Array:
	var dur := 0.7
	var n := int(dur * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 0.0
	var b := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / dur
		a += (_rng.randf_range(-1.0, 1.0) - a) * 0.12
		b += (a - b) * 0.25
		s[i] = (b * 2.6 + sin(TAU * 96.0 * t) * 0.04) * pow(sin(PI * x), 1.8)
	return _normalizar(s, 0.28)


# Fase 11b: o John treinando no poste (madeira de pe): baque seco e grave, curto (0,18 s). Vai a -16 dB nos creditos.
func _poste_batendo() -> PackedFloat32Array:
	var n := int(0.18 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.2
		var v := sin(TAU * 118.0 * (1.0 + 0.25 * exp(-t * 40.0)) * t) * exp(-t * 28.0) * 0.8 + lp * exp(-t * 90.0) * 0.5
		s[i] = tanh(v * 1.1) * minf(t / 0.002, 1.0)
	return _normalizar(s, 0.55)


# Fase 11b: lapis riscando papel (0,3 s): ruido agudo filtrado, duas passadas curtas, quase sem tom. Entra a cada texto dos creditos.
func _lapis_raspando() -> PackedFloat32Array:
	var n := int(0.3 * TAXA)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / TAXA
		var x := t / 0.3
		var alta := _rng.randf_range(-1.0, 1.0)
		lp += (alta - lp) * 0.5
		var env := pow(sin(PI * fposmod(x * 2.0, 1.0)), 1.5) * (1.0 - 0.4 * x)
		s[i] = (alta - lp) * env * 0.9
	return _normalizar(s, 0.22)
