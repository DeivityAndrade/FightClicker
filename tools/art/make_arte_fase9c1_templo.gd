extends SceneTree
## Fase 9c1 (Diretor de Arte): ARTE FINAL DE JOGO do TEMPLO NA MONTANHA com o CICLO DO DIA (6 horas-chave).
## PLACEHOLDER gerado por código, 100% original. O desenho mora em tools/art/templo_lib.gd. Contrato: direcao-visual.md §48.
##
## Rodar de uma pasta temporária com project.godot vazio (não dispara import no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase9c1_templo.gd -- <repo> [--no-assets] [--frames <pasta>]
## Grava:
##   assets/sprites/temple/temple_*.png              camadas por hora, peças animadas, objetos do Osmar, lampião, máscaras de dither
##   tools/art/fase9c1_templo_sprites.json           registro para o manifest (passo separado, como nas outras fases)
##   docs/arte/mockups/fase9c1_templo_ciclo.png      prancha com as 6 horas e a troca em degraus
##   docs/arte/mockups/fase9c1_templo_hora_<h>.png   cada hora 1x (com gente, para escala)
## --frames <pasta>: quadros do ciclo acelerado para o GIF:
##   ffmpeg -framerate 12 -i <pasta>/ciclo_%04d.png -vf "split[a][b];[a]palettegen=reserve_transparent=0:max_colors=256[p];[b][p]paletteuse=dither=none" -loop 0 docs/arte/mockups/fase9c1_templo_ciclo.gif

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var repo := args[0].replace("\\", "/").trim_suffix("/") + "/"
	var frames := ""
	var fi := args.find("--frames")
	if fi >= 0 and fi + 1 < args.size():
		frames = args[fi + 1].replace("\\", "/").trim_suffix("/") + "/"
		DirAccess.make_dir_recursive_absolute(frames)
	var T = load(repo + "tools/art/templo_lib.gd").new()
	T.setup(repo)
	T.run_final(frames, not args.has("--no-assets"))
	print("9c1 templo: arte final gravada")
	quit()
