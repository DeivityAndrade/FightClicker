extends "res://tests/test_base.gd"
## QA 9a1: amostra de lutas do motor para comparar branch x origin/main (o mesmo arquivo roda nos dois).
## Todos os adversarios de data/*.json (opponents, league_regional, league_national, ronda), 7 combinacoes de arte (sem arte + 3 artes x passiva 1/2),
## 4 forcas, todas as taticas, 20 sementes. Grava "chave|hash" por combinacao (sementes juntas) em --out=caminho.
## godot --headless --path . --script res://tests/qa_9a1_amostra.gd -- --out=C:\caminho\amostra.txt

const GameStateScript := preload("res://scripts/game_state.gd")
const ARQ := ["data/opponents.json", "data/league_regional.json", "data/league_national.json", "data/ronda.json"]
const FORCAS := [[2.5e8, 2.5e8, 2.5e8], [2.4e9, 2.1e9, 2.5e9], [2.5e9, 2.9e9, 2.5e9], [1.5e10, 3.0e9, 3.0e9]]
const ARTES := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]


func _achar(o: Variant, arq: String, out: Array) -> void:
	if o is Dictionary:
		if o.has("strength") and o.has("agility") and o.has("endurance") and o.has("id"):
			out.append([arq + ":" + str(o.id), o])
		for k in o:
			_achar(o[k], arq, out)
	elif o is Array:
		for v in o:
			_achar(v, arq, out)


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("qa9a1_amostra"), "res://data/config.json")
	gs.autosave_ativo = false
	var gym := GymData.carregar()
	var advs: Array = []
	for a in ARQ:
		var f := FileAccess.open("res://" + a, FileAccess.READ)
		_achar(JSON.parse_string(f.get_as_text()), a, advs)
	var linhas := PackedStringArray()
	var arrays: Array = []  # [rotulo, array]
	for par in advs:
		var o: Dictionary = par[1]
		var base: Array = [float(o.strength), float(o.agility), float(o.endurance)]
		var pv = o.get("passive", null)
		if pv is Dictionary and not pv.is_empty():
			if pv.has("study"):
				arrays.append([par[0] + "#nostudy", base + [pv]])
				for est in pv.study:
					var r := {"id": str(pv.id)}
					if pv.has("guard"):
						r["guard"] = pv.guard
					r["locks"] = {est: pv.study[est]}
					arrays.append([par[0] + "#" + est, base + [r]])
			else:
				arrays.append([par[0], base + [pv]])
		else:
			arrays.append([par[0], base])
	var n := 0
	for ar in arrays:
		for rg in ARTES:
			var m := Luta.new(gs.lutas)
			if str(rg[0]) != "":
				m.passiva = gym.arte(str(rg[0])).get("passive" if int(rg[1]) == 1 else "passive_2").duplicate(true)
			for fi in FORCAS.size():
				for t in gs.lutas.taticas:
					var h := ""
					for s in range(1, 21):
						var r: Dictionary = m.lutar(FORCAS[fi], ar[1], str(t.id), s)
						h += "%s,%.9f,%s,%s;" % [str(r.win), float(r.pct_player), str(r.get("finish", "")), str(r.get("pct_opponent", ""))]
					linhas.append("%s|%s%d|F%d|%s|%s" % [ar[0], rg[0], rg[1], fi, t.id, h.md5_text()])
					n += 1
	var out := "user://test/qa9a1_amostra.txt"
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--out="):
			out = str(a).substr(6)
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string("\n".join(linhas) + "\n")
	f.close()
	checar(n > 1000, "amostra gerada: %d combinacoes, %d adversarios" % [n, arrays.size()])
	gs.aguardar_motivo()
	gs.free()
