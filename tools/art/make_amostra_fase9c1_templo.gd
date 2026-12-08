extends SceneTree
## Fase 9c1 (Diretor de Arte): AMOSTRA do TEMPLO NA MONTANHA (aprovada pelo dono em 2026-12-08, depois polida: chão, esteira,
## objetos finais do Roteirista). O desenho mora em tools/art/templo_lib.gd (o mesmo da arte final).
##
## Rodar de uma pasta temporária com project.godot vazio (não dispara import no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase9c1_templo.gd -- <repo> [--frames <pasta>]
## --frames <pasta>: grava também os 48 quadros da animação ambiente (tarde e manhã) em PNG, para o ffmpeg montar o GIF:
##   ffmpeg -framerate 10 -i <pasta>/tarde_%03d.png -vf "scale=iw*2:ih*2:flags=neighbor,split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none" -loop 0 docs/arte/mockups/fase9c1_templo_vivo_tarde.gif
##
## Grava em docs/arte/mockups/:
##   fase9c1_amostra_templo.png        prancha ampliada (cena x2 com HUD, manhã, comparação com o complexo, camadas, objetos, animações)
##   fase9c1_templo_tarde.png / _x2    cena completa 640x360 (pôr do sol) com o lutador, o Osmar e 2 alunos, sem HUD
##   fase9c1_templo_manha.png / _x2    a mesma cena ao nascer do sol (sol dentro do arco)
##   fase9c1_templo_camadas_tarde.png  as camadas de paralaxe separadas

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
	T.run_amostra(frames)
	print("9c1 templo: amostra gravada em ", T.MOCK)
	quit()
