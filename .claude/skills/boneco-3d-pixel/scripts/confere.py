# Conferência automática de um personagem renderizado: pega erro de clipe ANTES de gerar em série (sem olhar imagem).
# uso: python confere.py <ficha> [clipes...]  (run.py chama no fim)
# Lê os marcadores de cada clipe (luvas, cabeça, frente do rosto) e os strips; grava out/<nome>/confere.json com
# quadro de impacto + ponto de contato de cada golpe e a lista de problemas. Personagem virado para a direita (+x).
# No clipes.json: "janela": [a, b] = só esse trecho do mocap (quadros-fonte) vai pro jogo, e só ele é conferido;
#                 "loop": true = o fim tem que emendar no começo.
import json, os, sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ficha

ATAQUE = ("jab", "heavy", "hook", "uppercut", "body_shot", "crit")
ENCADEIA = ATAQUE + ("block", "dodge", "hit")  # começa e termina na guarda (o jogo emenda com o idle)
LIM = {
    "guarda_px": 12,     # luva a mais que isso de qualquer pose do idle = não está em guarda
    "alcance_px": 12,    # golpe: a luva precisa passar pelo menos isso à frente da cabeça
    "salto_px": 14,      # cabeça andando mais que isso de um quadro pro outro = corte/teletransporte
    "salto_hit_px": 20,  # quem apanha joga a cabeça longe de verdade
    "loop_px": 8,        # loop: luvas e cabeça do último quadro a mais que isso do primeiro = tranco na emenda
    "rosto_px": -1.5,    # frente do rosto atrás do centro da cabeça (em pé) = rosto virado pra trás
}


def tipo(clip):
    return next((p for p in ENCADEIA + ("ko", "victory", "idle") if clip.startswith(p)), "outro")


def luva_da_frente(l):
    return l["glove_left"] if l["glove_left"][0] >= l["glove_right"][0] else l["glove_right"]


def confere(clip, locs, idle, cc=None, strip=None, info=None, fw=112):
    cc = cc or {}
    de, ate = cc.get("janela", [0, len(locs) - 1])
    dentro = range(de, min(ate, len(locs) - 1) + 1)
    t, prob, aviso = tipo(clip), [], []  # problema = não vai pro jogo; aviso = olhar/cortar (o tocador guiado esconde o começo)
    luvas = lambda l: (l["glove_left"], l["glove_right"])
    longe = lambda g: min(np.hypot(g[0] - i[0], g[1] - i[1]) for l in idle for i in luvas(l))  # distância à guarda
    if "janela" not in cc and t in ENCADEIA and max(longe(g) for g in luvas(locs[0])) > LIM["guarda_px"]:
        aviso.append("não começa na guarda (luva a %.0f px)" % max(longe(g) for g in luvas(locs[0])))
    if "janela" not in cc and t in ENCADEIA and max(longe(g) for g in luvas(locs[-1])) > LIM["guarda_px"]:
        aviso.append("não termina na guarda (luva a %.0f px)" % max(longe(g) for g in luvas(locs[-1])))
    for k in dentro[1:]:
        d = np.hypot(locs[k]["head"][0] - locs[k - 1]["head"][0], locs[k]["head"][1] - locs[k - 1]["head"][1])
        if d > LIM["salto_hit_px" if t in ("hit", "ko") else "salto_px"]:
            prob.append("salto de %.0f px no quadro %d" % (d, k))
    if cc.get("loop"):
        a, z = locs[de], locs[dentro[-1]]
        d = max(np.hypot(a[n][0] - z[n][0], a[n][1] - z[n][1]) for n in ("glove_left", "glove_right", "head"))
        if d > LIM["loop_px"]:
            prob.append("loop não fecha (%.0f px entre o fim e o começo)" % d)
    if t in ATAQUE + ("block", "dodge", "idle", "victory"):  # reação (hit) pode jogar a cabeça pra trás de verdade
        atras = [k for k in dentro for l in [locs[k]] if l["head_front"][0] - l["head"][0] < LIM["rosto_px"]]
        if atras:
            prob.append("rosto virado pra trás em %d quadros (1º: %d)" % (len(atras), atras[0]))
    out = {"tipo": t}
    if t in ATAQUE:
        # impacto = quadro em que uma luva vai mais à frente da cabeça (horizontal: o alvo está na frente, não em cima)
        k, g = max(((k, g) for k in dentro for g in luvas(locs[k])), key=lambda kg: kg[1][0] - locs[kg[0]]["head"][0])
        alc = g[0] - locs[k]["head"][0]
        out.update(impacto=k, contato=[round(g[0], 1), round(g[1], 1)], alcance_px=round(alc, 1))
        if alc < LIM["alcance_px"]:
            prob.append("golpe não vai pra frente (luva só %.0f px à frente da cabeça)" % alc)
        # luva acima do olho e atrás da cabeça ANTES do impacto = golpe pra trás; depois do impacto é só o embalo
        # (o uppercut passa pelo alvo no meio do arco e o braço segue subindo por cima da cabeça, e isso é certo)
        tras = [j for j in range(de, k + 1) for l in [locs[j]] for g in luvas(l) if g[1] < l["head"][1] and g[0] < l["head"][0] - 2]
        if tras:
            prob.append("luva por cima/atrás da cabeça em %d quadros (1º: %d)" % (len(set(tras)), tras[0]))
    if strip is not None:
        a = strip[:, :, 3] > 0
        src = info["src"] if info else dentro
        bordas = [j for j in range(a.shape[1] // fw) if src[j] in dentro and (a[:, j * fw].any() or a[:, j * fw + fw - 1].any() or a[0, j * fw:(j + 1) * fw].any())]
        if bordas:
            prob.append("encosta na borda do quadro em %d quadros (cortado?)" % len(bordas))
    if strip is not None and info and t in ATAQUE:  # info = strip.json do pixelize: o contato tem que cair na luva desenhada
        if "hit_frame" not in info:
            prob.append("sem quadro de impacto no strip.json")
        else:
            x, y = info["hit_point"]
            box = strip[max(0, y - 2):y + 3, info["hit_frame"] * fw + max(0, x - 2):info["hit_frame"] * fw + min(fw, x + 3), 3]
            if not (box > 0).any():
                prob.append("contato (%d, %d) fora da luva no quadro %d" % (x, y, info["hit_frame"]))
    out["problemas"], out["avisos"] = prob, aviso
    return out


# auto-teste: guarda parada passa; golpe pra trás antes do impacto é pego; embalo do uppercut depois do impacto passa
_g = {"head": [50, 30], "head_top": [50, 24], "head_front": [55, 30], "glove_left": [60, 50], "glove_right": [52, 52]}
_idle = [_g]
assert confere("idle", [_g, _g], _idle)["problemas"] == []
_soco = [_g, dict(_g, glove_left=[80, 45]), _g]
assert confere("jab", _soco, _idle)["problemas"] == [] and confere("jab", _soco, _idle)["impacto"] == 1
_b = dict(_g, glove_left=[52, 50])  # guarda com a luva recolhida (alcance 2 px)
_ruim = [_b, dict(_b, glove_left=[44, 26]), dict(_b, glove_left=[80, 45])]  # vai pra trás e por cima ANTES de bater
assert any("atrás da cabeça" in p for p in confere("hook", _ruim, [_b])["problemas"])
_upper = [_b, dict(_b, glove_left=[80, 45]), dict(_b, glove_left=[44, 26]), _b]  # bate no meio do arco e o braço segue
assert confere("uppercut", _upper, [_b])["problemas"] == [] and confere("uppercut", _upper, [_b])["impacto"] == 1
assert any("não vai pra frente" in p for p in confere("jab", [_b, dict(_b, glove_left=[56, 40])], [_b])["problemas"])
assert confere("uppercut", _ruim, [_b], {"janela": [2, 2]})["problemas"] == []  # fora da janela não conta
assert any("loop" in p for p in confere("run", [_g, dict(_g, head=[62, 30])], _idle, {"loop": True})["problemas"])

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    cfg = ficha.carrega(sys.argv[1])
    ONLY = set(sys.argv[2:])
    OUT = os.path.join(ficha.TMP, "out", cfg["name"])
    fw = ficha.le(OUT, "meta.json")["frame"][0]
    metas = {c: ficha.le(OUT, c, "meta.json") for c in cfg["clips"] if os.path.exists(os.path.join(OUT, c, "meta.json"))}
    idle = metas["idle"]["locators"]
    path = os.path.join(OUT, "confere.json")
    res = ficha.le(path) if os.path.exists(path) else {}
    for clip, info in metas.items():
        if ONLY and clip not in ONLY:
            continue
        sp = os.path.join(OUT, clip, "strip.png")
        strip = np.array(Image.open(sp).convert("RGBA")) if os.path.exists(sp) else None
        sj = ficha.le(OUT, clip, "strip.json") if strip is not None else None
        r = confere(clip, info["locators"], idle, cfg["clips"][clip], strip, sj, fw)
        if "impacto" in r:
            r["impacto_s"] = round(r["impacto"] / info["fps"], 3)
        res[clip] = r
    res = {k: v for k, v in res.items() if k in metas}
    with open(path, "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1)
    ruins = {k: v["problemas"] for k, v in res.items() if v["problemas"] and (not ONLY or k in ONLY)}
    for k, v in res.items():
        if not ONLY or k in ONLY:
            for nivel, ps in (("PROBLEMA", v["problemas"]), ("aviso", v.get("avisos", []))):
                if ps:
                    print("CONFERE|%s|%s|%s" % (nivel, k, "; ".join(ps)))
    print("CONFERE|%d clipes, %d com problema -> %s" % (len(res if not ONLY else ONLY), len(ruins), path))
