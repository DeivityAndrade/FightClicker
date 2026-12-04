# Fase 8b3 (Diretor de Arte), D6: registra no manifest a camada de rua da LENDA NÍVEL 6 (`moon_vigil`).
# Rodar depois do make_arte_fase8b3_rua.gd:
#   python tools/art/manifest_8b3_rua.py
# Acrescenta o sprite ronda_layer_moon_vigil e a chave moon_vigil em minigame_layout.ronda.layers e
# by_data_id.black_cat.street_layers (o manifest_ronda.py também já lista a chave, para não perder ao rodar de novo).
# Mantém o formato (tab, CRLF, UTF-8). Rodar de novo não muda nada. direcao-visual.md §42.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
SID = "ronda_layer_moon_vigil"
NOTE = ("Ronda, nível 6 (8b3): a rua faz vigília para o RINGUE DA LUA: estêncil da lua vermelha com o capuz + RINGUE / DA LUA "
        "na porta de enrolar 07, 2 lambe-lambes da lua no muro do terreno, 6 velas em lata na base das fachadas e 3 vizinhos de "
        "capuz na laje do sobrado olhando a lua. Vai POR CIMA das 4 camadas do nível 5 (cumulativa). 640x360 em 0,0. "
        "0 px no HUD, no asfalto, na lua, na pose do telhado, no caminho do vulto e nos pés/queda dos ladrões. "
        "Gerador: tools/art/make_arte_fase8b3_rua.gd (+ manifest_8b3_rua.py). direcao-visual.md §42.")


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    m["sprites"][SID] = {
        "file": "res://assets/sprites/minigame/ronda_layer_moon_vigil.png",
        "frame_size": [640, 360], "frames": 1, "fps": 0.0, "pivot": [0, 0],
        "note": NOTE, "pos": [0, 0], "layer": "fundo", "z": -90,
    }
    m["minigame_layout"]["ronda"]["layers"]["moon_vigil"] = SID
    m["by_data_id"]["black_cat"]["street_layers"]["moon_vigil"] = SID
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: camada moon_vigil já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: camada moon_vigil aplicada")


if __name__ == "__main__":
    main()
