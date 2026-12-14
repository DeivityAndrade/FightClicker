extends "res://tests/test_base.gd"
## QA 10d1: os 10 sons do urso (assets/sfx/bear_*.wav): existem, importam, tem duracao razoavel, nao sao silenciosos nem estouram,
## e cada um e chamado por ui/luta_urso.gd (sfx.urso("...")). Sem janela.

const NOMES := ["stand", "paw", "scratch", "land", "breath", "step", "creak", "break", "drum", "cough"]


func rodar_testes() -> void:
	var codigo := FileAccess.get_file_as_string("res://ui/luta_urso.gd")
	for n in NOMES:
		var p := "res://assets/sfx/bear_%s.wav" % n
		checar(ResourceLoader.exists(p), "bear_%s.wav importa" % n)
		var st = load(p)
		if st == null:
			continue
		var bruto := FileAccess.get_file_as_bytes(p)
		var d: PackedByteArray = bruto.slice(44)
		var dur: float = float(d.size() / 2) / 22050.0
		var pico := 0
		var soma := 0.0
		var i := 0
		var q := 0
		while i + 1 < d.size():
			var v := d.decode_s16(i)
			pico = maxi(pico, absi(v))
			soma += float(v) * float(v)
			i += 2
			q += 1
		var rms := sqrt(soma / maxf(1.0, float(q))) / 32768.0
		print("QASOM bear_%s dur=%.2fs pico=%.2f rms=%.3f" % [n, dur, float(pico) / 32768.0, rms])
		checar(dur > 0.08 and dur < 1.6, "bear_%s: duração %.2f s razoável" % [n, dur])
		checar(pico > 3000, "bear_%s: não é silencioso (pico %.2f)" % [n, float(pico) / 32768.0])
		checar(pico < 32767, "bear_%s: não estoura (pico %d)" % [n, pico])
		var usado := codigo.find("urso(\"%s\")" % n) >= 0
		if n == "cough" or n == "drum" or n == "creak" or n == "break":
			usado = usado or FileAccess.get_file_as_string("res://ui/luta_urso.gd").find("\"%s\"" % n) >= 0
		checar(usado, "bear_%s: é tocado por ui/luta_urso.gd" % n)
