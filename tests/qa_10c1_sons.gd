extends "res://tools/ui/ui_audit.gd"
## QA 10c1-sons: roda estados do ui_audit e registra cada som que COMECA a tocar (qualquer AudioStreamPlayer da arvore).
## Uso: --script res://tests/qa_10c1_sons.gd -- --estados a,b --saida <pasta> [--log <arq>]
var _ultimo := {}
var _log: Array = []
var _t0 := 0
var _arq := "user://qa_sons.txt"

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i] == "--log" and i + 1 < a.size():
			_arq = a[i + 1]
	_t0 = Time.get_ticks_msec()
	process_frame.connect(_amostra)
	await super._initialize()
	var f := FileAccess.open(_arq, FileAccess.WRITE)
	for l in _log:
		f.store_line(l)
	f.close()

func _amostra() -> void:
	_varre(root)

func _varre(n: Node) -> void:
	if n is AudioStreamPlayer:
		var p := n as AudioStreamPlayer
		var k := p.get_instance_id()
		if p.playing and p.stream != null:
			var pos := p.get_playback_position()
			var ant: float = _ultimo.get(k, 999.0)
			if pos < ant - 0.0001 or not _ultimo.has(k):
				_log.append("%6.2f %s pitch=%.2f vol=%.1f" % [(Time.get_ticks_msec() - _t0) / 1000.0, p.stream.resource_path.get_file(), p.pitch_scale, p.volume_db])
			_ultimo[k] = pos
		else:
			_ultimo[k] = 999.0
	for c in n.get_children():
		_varre(c)
