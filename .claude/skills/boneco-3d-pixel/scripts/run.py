# Pipeline inteiro de um personagem: Blender (corpo + clipes + passes) -> pixel art -> folha de contato -> conferência.
# Ficha com "acoes" = personagem do jogo: renderiza só os quadros do acoes.json e o exporta.py grava as folhas em assets/.
# uso (da raiz do projeto): python .claude/skills/boneco-3d-pixel/scripts/run.py <ficha> [clipes...]
#   --so-pixel   pula o Blender (só refaz a pixelização; use ao mexer só no estilo/paleta)
#   --so-meta    Blender só recalcula os marcadores (sem render), depois pixeliza
# Ambiente: BLENDER (executável), BONECO_TMP (pasta com mocap/ e out/; padrão: tmp/ do projeto), BONECO_PARALELO (nº de Blenders).
import os, shutil, subprocess, sys
import ficha

HERE = os.path.dirname(os.path.abspath(__file__))
BLENDER = os.environ.get("BLENDER") or shutil.which("blender") or r"D:\Program Files\Blender\blender.exe"
PARALELO = int(os.environ.get("BONECO_PARALELO", max(1, min(4, (os.cpu_count() or 4) // 4))))

nome, *clips = [a for a in sys.argv[1:] if not a.startswith("--")]
cfg = ficha.carrega(nome)
pedidos = clips or list(cfg["clips"])
if "--so-pixel" not in sys.argv:
    falta = sorted({cfg["clips"][c]["fbx"] for c in pedidos if not os.path.exists(os.path.join(ficha.TMP, cfg["clips"][c]["fbx"]))})
    if falta:
        sys.exit("Faltam mocaps em %s (baixar do Mixamo, sem skin, ver SKILL.md):\n  %s" % (ficha.TMP, "\n  ".join(falta)))
    # um Blender por fatia de clipes: cada um grava só as pastas dos seus clipes
    extra = [a for a in sys.argv if a == "--so-meta"]
    fatias = [f for f in (pedidos[i::PARALELO] for i in range(PARALELO)) if f]
    procs = [subprocess.Popen([BLENDER, "-b", "--factory-startup", "-t", str(max(1, (os.cpu_count() or 4) // (len(fatias) + 1))), "--python",
                               os.path.join(HERE, "build_render.py"), "--", ficha.TMP, nome, *f, *extra],
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace") for f in fatias]
    ruim = False
    for p in procs:
        saida = p.communicate()[0]
        print("\n".join(l for l in saida.splitlines() if l.startswith(("CLIP|", "OK|"))))
        if p.returncode != 0 or "OK|" not in saida:
            print(saida[-3000:])
            ruim = True
    if ruim:
        sys.exit("Blender falhou")
out = os.path.join(ficha.TMP, "out", cfg["name"])
for cmd in ([["exporta.py", nome]] if "folhas" in cfg else
            [["pixelize.py", nome, *clips], ["sheet.py", out, os.path.join(out, "_folha.png"), "3", "8", *pedidos], ["confere.py", nome, *clips]]):
    subprocess.run([sys.executable, os.path.join(HERE, cmd[0]), *cmd[1:]], check=True)
