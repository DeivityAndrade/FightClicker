# Polimento 2d (Diretor de Arte): registra a arte do APARADOR no assets/sprites/manifest.json.
# Uso (depois dos dois geradores; ver o topo de tools/art/make_arte_polimento2d.gd):
#   python tools/art/manifest_p2d.py <tmp>/out_j <tmp>/out
#     <out_j> = saída do make_golpes_jogador.gd com golpes_p2d.json (lutador, 5 luvas + camadas)
#     <out>   = saída do make_arte_polimento2d.gd (p2d_sprites.json e p2d_layout.json)
# 1) copia as folhas do lutador de <out_j> para assets/sprites/fight e assets/sprites/disciple;
# 2) grava no manifest: sprites (fundo, Osmar, aparadores, ícone, lutador plano + _layered) e minigame_layout.pads.
# Só acrescenta/atualiza as chaves desta lista; lê o manifest na hora de gravar. Mantém tab, CRLF e UTF-8. Rodar de novo não muda nada.
import json, os, sys, shutil

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
GL = ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
GEN = " Gerador: tools/art/make_arte_polimento2d.gd + poses_p2d.py (lutador: make_golpes_jogador.gd com golpes_p2d.json) + manifest_p2d.py."
NOTA = {
    "pads_jab": "SOCO no aparador ALTO: 0 guarda, 1 o ombro recua, 2 CONTATO (jab de baixo para cima; segura 1 quadro), depois guarda.",
    "pads_elbow": "COTOVELO no aparador do MEIO (pose nova, só do Aparador; não é golpe de luta): passo para dentro, o braço da frente dobra fechado e a ponta do cotovelo bate na altura do ombro (segura), recua o passo.",
    "pads_knee": "JOELHADA no aparador do PEITO (os dois juntos): as mãos vão ao ombro dele, o joelho de trás sobe na horizontal (CONTATO, segura), desce.",
    "pads_low": "CANELA no aparador BAIXO (coxa): passo, gira o quadril, CONTATO da canela (segura), o joelho volta, pousa.",
    "pads_spin": "CHUTE RODADO no aparador BAIXO (3ª canela sem errar): passo, o pé de apoio gira, a perna vem armada, CONTATO com o corpo todo (segura 2), passa do alvo, termina o giro, pousa, recua o passo.",
    "pads_jab_graze": "SOCO DE RASPÃO (clique fora): o jab passa do ponto sem segurar e volta. O Osmar toca pads_osmar_miss_high junto.",
    "pads_elbow_graze": "COTOVELO DE RASPÃO: o cotovelo corta o ar e o corpo recua. O Osmar toca pads_osmar_miss_mid junto.",
    "pads_knee_graze": "JOELHADA DE RASPÃO: o joelho sobe no vazio e desce. O Osmar toca pads_osmar_miss_chest junto.",
    "pads_low_graze": "CANELA DE RASPÃO: a perna varre o ar e pousa. O Osmar toca pads_osmar_miss_low junto.",
}
ALVO = {"pads_jab": "high", "pads_elbow": "mid", "pads_knee": "chest", "pads_low": "low", "pads_spin": "low"}


def copia(J):
    n = 0
    for sub in ("fight", "disciple"):
        src = os.path.join(J, sub)
        dst = os.path.join(ROOT, "assets", "sprites", sub)
        for f in sorted(os.listdir(src)):
            if f.startswith("fight_player_pads_") and f.endswith(".png"):
                a, b = os.path.join(src, f), os.path.join(dst, f)
                if not os.path.exists(b) or open(a, "rb").read() != open(b, "rb").read():
                    shutil.copyfile(a, b)
                    n += 1
    return n


def layered(flat_id, base, gsuf, e, cam):
    d = "res://assets/sprites/disciple/"
    an = cam[base]["anchors"]
    for a in an:
        a.setdefault("flipped", False)
    h = an[0]["head"]
    lay = {"body": d + base + gsuf + "_disc_body.png",
           "top": {"tank": d + base + "_disc_top_tank.png", "tee": d + base + "_disc_top_tee.png"},
           "socks": d + base + "_disc_socks.png",
           "school_symbol": {"chest": d + base + "_disc_symbol_chest.png", "leg": d + base + "_disc_symbol_leg.png"},
           "head": {c: d + base + "_disc_head_%s.png" % c for c in ["short", "buzz", "volume", "bun"]},
           "band": d + base + "_disc_band.png", "front_mask": d + base + "_disc_front.png",
           "order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"]}
    out = {k: e[k] for k in ["action", "facing", "fps", "frame_size", "frames", "loop", "pivot", "hit_frame", "hit_point"] if k in e}
    out.update({"file": lay["body"], "palette_swap": "disciple_palette", "same_as": flat_id, "who": "discipulo",
                "layers": lay, "head_anchor": [h[0], h[1] - 10], "anchors": an,
                "note": "Discípulo EM CAMADAS (Polimento 2d): mesmos quadros, fps, pivô e hit de %s; montar na ordem de layers.order e "
                        "trocar as cores-chave (by_data_id.disciple_palette). Desenhar x3 (minigame_layout.pads)." % flat_id})
    return out


def lutador(J):
    gm = json.load(open(os.path.join(J, "golpes_manifest.json"), encoding="utf-8"))
    cam = json.load(open(os.path.join(J, "disciple", "camadas_golpes.json"), encoding="utf-8"))
    S = {}
    for nm in NOTA:
        for g in GL:
            k = "fight_player_%s%s_disc" % (nm, g)
            e = dict(gm[k])
            e["frame_size"] = [int(v) for v in e["frame_size"]]
            e["pivot"] = [int(v) for v in e["pivot"]]
            e["loop"] = False
            e["who"] = "discipulo"
            e["hit_frame"] = int(e["hit_frame"])
            e["hit_point"] = [float(v) for v in e["hit_point"]]
            if nm.endswith("_graze"):
                e["graze"] = True
                e["hit_note"] = "De raspão: hit_frame = quando o golpe passa pelo lugar do aparador (sem impacto, sem número)."
            else:
                e["target"] = ALVO[nm]
            e["note"] = ("Polimento 2d, Aparador: " + NOTA[nm] + " Começa e termina na guarda fight_player_mt_idle. Desenhar x3 com o "
                         "pivô em minigame_layout.pads.fighter_feet; no hit_frame o Osmar troca de folha.")
            S[k] = e
            S[k + "_layered"] = layered(k, "fight_player_" + nm, g, e, cam)
    return S


def main():
    J, O = sys.argv[1], sys.argv[2]
    nc = copia(J)
    S = json.load(open(os.path.join(O, "p2d_sprites.json"), encoding="utf-8"))
    for k in S:
        S[k]["note"] = S[k].get("note", "") + GEN
    S.update(lutador(J))
    for k, v in S.items():
        f = v["file"].replace("res://", "")
        assert os.path.exists(os.path.join(ROOT, f)), "falta o PNG de " + k + ": " + f
        for lv in (v.get("layers") or {}).values():
            for p in (lv.values() if isinstance(lv, dict) else [lv]):
                if isinstance(p, str) and p.startswith("res://"):
                    assert os.path.exists(os.path.join(ROOT, p.replace("res://", ""))), "falta camada " + p
    lay = json.load(open(os.path.join(O, "p2d_layout.json"), encoding="utf-8"))
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    for k, v in S.items():
        m["sprites"][k] = v
    m["minigame_layout"]["pads"] = lay
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: P2d já aplicado (%d PNG copiados)" % nc)
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: P2d aplicado (%d sprites, minigame_layout.pads; %d PNG do lutador copiados)" % (len(S), nc))


if __name__ == "__main__":
    main()
