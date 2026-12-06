extends SceneTree
## QA P2f: paridade da PegadaLogica (GDScript) com a classe Pegada do simulador do Designer (tools/sim/polimento2f_sim.py).
## Lê um JSON gerado pelo Python (robô determinístico "x": reac 0,25, sem ruído, sem lapso, mesma sequência de movimentos) e joga o mesmo robô aqui.
## godot --headless --path . --script res://tests/qa_p2f_paridade.gd -- <caminho do det.json>
const PASSO := 0.02
var erros := 0


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0], FileAccess.READ)
	var dados: Array = JSON.parse_string(f.get_as_text())
	var mg := MinigamesData.carregar()
	var difs := 0
	var tot := 0
	for o in dados:
		var rng := RandomNumberGenerator.new()
		var j := PegadaLogica.new(mg.pegada, int(o.lv), rng, false, o.seq)
		var hist: Array = []
		var prox_troca := 0.0
		var guard := 0
		var evl: Array = []
		while j.fase != "fim" and guard < 4000:
			guard += 1
			if j.fase == "jogando":
				hist.append([j.m, j.y + j.h / 2.0, j.v])
				if j.t >= prox_troca - 1e-9:
					var k := int(0.25 / PASSO + 0.4999)  # Python round(12.5) = 12
					var i := maxi(0, hist.size() - 1 - k)
					var i2 := maxi(0, i - 5)
					var vm: float = (hist[i][0] - hist[i2][0]) / (PASSO * maxi(1, i - i2))
					var alvo: float = hist[i][0] + 0.6 * vm * 0.25
					var kc := maxi(0, hist.size() - 1 - k / 2)
					var vdes: float = 0.6 * vm + 3.0 * (alvo - float(hist[kc][1]))
					var quer: bool = float(hist[kc][2]) < vdes
					if quer != j.segurando:
						j.segurar(quer)
						prox_troca = j.t + 0.08
			else:
				hist = []
			j.passo(PASSO)
			for e in j.pegar_eventos():
				evl.append("%.2f %s" % [j.t, e])
		tot += 1
		var igual := j.vitorias == int(o.v) and j.derrotas == int(o.d) and j.raspadas == int(o.r) and absf(j.t - float(o.t)) < 0.03 and j.pontos() == int(o.p)
		if not igual:
			difs += 1
			if difs == 1:
				print("  eventos gd: ", evl)
			if difs <= 8:
				print("DIF lv%d seed %d: py %d-%d r%d t%.2f p%d | gd %d-%d r%d t%.2f p%d" % [int(o.lv), int(o.sd), int(o.v), int(o.d), int(o.r), float(o.t), int(o.p), j.vitorias, j.derrotas, j.raspadas, j.t, j.pontos()])
	print("%s  %d partidas, %d diferentes" % ["PASS" if difs == 0 else "FAIL", tot, difs])
	quit(0 if difs == 0 else 1)
