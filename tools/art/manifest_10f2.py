# Fase 10f2 (UI/UX): registra no manifest a arte da regiao DOJO do mapa da arvore (icone 16x16, icone 9x9, plaquinha 9-slice, ladrilho 32x32),
# liga a regiao em skill_map (region_icons, region_label.sprites, region_tiles) e troca os 6 pontos do rasgo do critico pelos do design (§8.2).
#   python -I tools/art/manifest_10f2.py
# Idempotente (tab, CRLF, UTF-8). Gerador das pecas: tools/art/make_arte_fase10f2_regiao.gd.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
CASOS = os.path.join(ROOT, "tests", "data", "fase10f2_casos.json")
GEN = " Gerador: tools/art/make_arte_fase10f2_regiao.gd (+ manifest_10f2.py). Fase 10f2."

PECAS = {
    "icon_region_dojo": ("dojo/icon_region_dojo.png", [16, 16], "icone 16x16 da regiao DOJO (a folha quadriculada com o compasso)."),
    "icon_region_dojo_9": ("ui/icon_region_dojo_9.png", [9, 9], "regiao DOJO 9x9 para a plaquinha do mapa."),
    "ui_map_region_label_dojo": ("ui/map/ui_map_region_label_dojo.png", [16, 13], "plaquinha da regiao DOJO (9-slice 16x13)."),
    "map_tile_dojo_region": ("ui/map/map_tile_dojo_region.png", [32, 32], "ladrilho 32x32 da regiao DOJO (papel quadriculado a noite)."),
}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, LY = m["sprites"], m["layout"]
    for sid, (rel, fs, nota) in PECAS.items():
        e = {"file": "res://assets/sprites/" + rel, "frame_size": fs, "frames": 1, "fps": 0, "pivot": [0, 0], "note": "Fase 10f2: " + nota + GEN}
        if sid == "ui_map_region_label_dojo":
            e["nine_slice"] = dict(S["ui_map_region_label_elite"]["nine_slice"])
        S[sid] = dict(sorted(e.items()))
    sm = m["by_data_id"]["skill_map"]
    sm["region_icons"]["dojo"] = "icon_region_dojo"
    sm["region_label"]["sprites"]["dojo"] = "ui_map_region_label_dojo"
    sm["region_tiles"]["dojo"] = "map_tile_dojo_region"
    casos = json.load(open(CASOS, encoding="utf-8"))["tear_spots"]
    for c in casos:
        LY[c["spot"]] = list(c["value"])
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 10f2 ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 10f2 aplicada (4 pecas, regiao dojo, %d pontos do rasgo)" % len(casos))


if __name__ == "__main__":
    main()
