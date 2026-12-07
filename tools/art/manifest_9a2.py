# Fase 9a2 (Diretor de Arte): registra no manifest a região LINHAGEM (ícones dos 4 nós, ícone da região, plaquinha, ladrilho,
# anel "raiz") e o selo PLANO B. Rodar depois do make_arte_fase9a2.gd:
#   python tools/art/manifest_9a2.py
# Lê tools/art/fase9a2_sprites.json (gravado pelo gerador) e só acrescenta/atualiza as chaves desta fase. Mantém o formato
# (tab, CRLF, UTF-8). Rodar de novo não muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase9a2_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase9a2.gd (+ manifest_9a2.py)."

REGION_ID = "lineage"  # data/linhagem.json -> region.id
TONE = "root"
NODE_ICONS = {"lin_mentor": "skill_lineage_mentor", "lin_cruzado": "skill_lineage_cross",
              "lin_escola": "skill_lineage_school", "lin_raizes": "skill_lineage_roots"}

NOTES = {
    "icon_region_lineage": "Fase 9a2: ícone 16x16 da região LINHAGEM (a árvore da escola que abre em 2 galhos, as 2 artes, com raízes).",
    "icon_region_lineage_9": "Fase 9a2: ícone 9x9 da região LINHAGEM (árvore pequena). Vai na plaquinha do mapa.",
    "ui_map_region_label_lineage": "Fase 9a2: plaquinha da região LINHAGEM (9-slice 16x13, faixa escura com a ponta de madeira e filete verde; texto claro).",
    "map_tile_lineage_region": "Fase 9a2: ladrilho 32x32 da região LINHAGEM (terra escura com raízes finas e musgo).",
    "map_node_s_owned_root": "Fase 9a2: anel 'raiz' do nó pequeno comprado da LINHAGEM (troca de cor do anel azul: madeira e verde).",
    "map_node_b_owned_root": "Fase 9a2: anel 'raiz' do marco comprado da LINHAGEM.",
    "skill_lineage_mentor": "Fase 9a2: nó Segunda arte (lin_mentor, 16x16): o pergaminho do mentor aberto com o B do plano B.",
    "skill_lineage_cross": "Fase 9a2: nó Cruzado (lin_cruzado, 16x16): 2 faixas de mão em X (azul e vermelha) com o nó de ouro.",
    "skill_lineage_school": "Fase 9a2: nó Escola (lin_escola, 16x16): fachada com telhado vermelho, porta e bandeirinha verde.",
    "skill_lineage_roots": "Fase 9a2: marco Raízes (lin_raizes, 16x16): árvore pequena com as raízes grossas embaixo da terra.",
    "ui_seal_plan_b": ("Fase 9a2: selo PLANO B (9-slice 18x13, 6/3/6/3; mesma altura da ui_seal_revenge). Contorno ink, borda gr3, "
                       "fundo gr1. Texto pela UI: PLANO B em white (ou cream) 1x, centralizado, y 3. Prévia (cartão da passiva) e letreiro da luta."),
    "ui_seal_plan_b_text": "Fase 9a2: o mesmo selo já com PLANO B em letra 3x5 (33x11), para lugar pequeno onde a fonte não cabe.",
}
NINE = {"ui_map_region_label_lineage": {"left": 4, "top": 1, "right": 1, "bottom": 1},
        "ui_seal_plan_b": {"left": 6, "top": 3, "right": 6, "bottom": 3}}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B = m["sprites"], m["by_data_id"]
    for sid, d in meta.items():
        e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"],
             "fps": d["fps"], "pivot": d["pivot"], "note": NOTES.get(sid, "") + " " + GEN}
        if sid in NINE:
            e["nine_slice"] = NINE[sid]
        S[sid] = e
    # data/linhagem.json chama o ícone da região de "region_lineage": atalho para o mesmo arquivo
    al = copy.deepcopy(S["icon_region_lineage"])
    al["note"] = "Fase 9a2: atalho (data/linhagem.json region.icon) para icon_region_lineage. " + GEN
    S["region_lineage"] = al
    sm = B["skill_map"]
    sm["node"]["tone_by_branch_or_region"][REGION_ID] = TONE
    for k, kk in (("small", "s"), ("milestone", "b")):
        if k in sm["node"] and "owned_by_tone" in sm["node"][k]:
            sm["node"][k]["owned_by_tone"][TONE] = "map_node_%s_owned_root" % kk
    sm["region_label"]["sprites"][REGION_ID] = "ui_map_region_label_lineage"
    sm["region_icons"][REGION_ID] = "icon_region_lineage"
    sm.setdefault("region_tiles", {})[REGION_ID] = "map_tile_lineage_region"
    for nid, ic in NODE_ICONS.items():
        sm["icon_by_node"][nid] = ic
    B["plan_b"] = {"seal": "ui_seal_plan_b", "seal_text": "ui_seal_plan_b_text", "text_color": "white", "height": 13,
                   "note": ("Fase 9a2: selo PLANO B da prévia e do letreiro da luta. Lutador: nenhum sprite novo, o plano B usa as "
                            "folhas fight_player_*_disc(_layered) de sempre (as 28 ações valem para as 3 artes).")}
    B["_nota_fase9a2_arte"] = ("Fase 9a2 (Diretor de Arte): skill_map (região LINHAGEM, tom root, ícones dos 4 nós em icon_by_node), "
                               "plan_b (selo). docs/fases/fase9a2-arte.md.")
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 9a2 já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 9a2 aplicada (%d sprites + 1 atalho)" % len(meta))


if __name__ == "__main__":
    main()
