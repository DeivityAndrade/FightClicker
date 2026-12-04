# Fase 8b3 (Diretor de Arte): registra no manifest a arte do RINGUE DA LUA (arena TELHADO DA CAIXA, a chave de 3 degraus,
# ícones dos 2 estilos, fichas do Dossiê provisórias). Rodar depois do make_arte_fase8b3.gd:
#   python tools/art/manifest_8b3.py
# Lê tools/art/fase8b3_sprites.json (gravado pelo gerador) e só acrescenta/atualiza as chaves desta fase.
# Mantém o formato do arquivo (tab, CRLF, UTF-8). Rodar de novo não muda nada.
# Não cria by_data_id.opp_ringue_lobo / opp_ringue_vampiro (são do Artista de Personagens); se já existirem, não mexe.
# Os retratos portrait_opp_ringue_* daqui são PROVISÓRIOS: quando o Artista gravar os dele, as entradas dele valem.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase8b3_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase8b3.gd (+ manifest_8b3.py). direcao-visual.md §42."

NOTES = {
    "arena_ringue_bg": ("Fase 8b3: TELHADO DA CAIXA [ROT] (arena do RINGUE DA LUA), telhado de prédio à noite. Céu escuro com estrelas, "
                        "LUA CHEIA enorme (centro 470,116, raio 54), cidade ao fundo, CAIXA-D'ÁGUA em torre de cano à esquerda pichada "
                        "'RINGUE DA LUA', casinha da escada com a porta acesa à direita, gambiarra de lâmpadas (y 132..178), platibanda, "
                        "laje com poças. Ringue IMPROVISADO na mesma geometria da regional/nacional: lona azul de caminhão remendada "
                        "(y 262..342), estrado de palete no lugar da saia (até 357), postes de cano (fita azul = você, vermelha = ele; "
                        "frente com cobertor amarrado), 3 cordas de varal com pregadores. y 0..45 ink liso; pés em y 318; chão livre x 200..440."),
    "arena_ringue_crowd_back": ("Fase 8b3: gente de capuz e sombras em pé entre a platibanda e o ringue, sem rosto, borda pegando a lua; "
                                "algumas com lanterna. Recortada onde o ringue fica na frente. 0 parado, 1 vibrando (braços erguidos)."),
    "arena_ringue_crowd_front": "Fase 8b3: silhuetas grandes de capuz nos cantos. 0 px em x 138..502.",
    "arena_ringue_ropes_side": ("Fase 8b3 (opcional, como a regional): cordas de varal laterais e os 2 postes da frente (cobertor), "
                                "por cima dos lutadores (z 40). Mesmos pixels do fundo. 0 px em x 200..440."),
    "ui_ringue_bracket": ("Fase 8b3: a CHAVE do Ringue (300x160): quadro de compensado pregado, lua no canto, fita com RINGUE DA LUA [ROT], "
                          "3 vagas em escada ligadas a giz (moldura 36x36; retrato 32x32 em vaga+2): DEGRAU 1 embaixo à esquerda, 2 no meio, "
                          "3 no alto à direita com moldura de ouro. Embaixo de cada vaga, plaquinha 70x11 para o nome (texto da UI). "
                          "Pontos em by_data_id.ringue_lua.bracket."),
    "ui_ringue_slot_mystery": "Fase 8b3: '???' do degrau 3 (campeão escondido, 32x32): silhueta sem rosto com a lua vermelha atrás. Vai na vaga 3 até vencer.",
    "ui_ringue_slot_won": ("Fase 8b3: fita VENCIDO [ROT] + carimbo do gato por cima da vaga vencida (48x36: desenhar em vaga - (6,0); "
                           "a fita passa 6 px para cada lado da moldura)."),
    "ui_ringue_slot_lock": "Fase 8b3: vaga ainda trancada (36x36, por cima da moldura): escurece em dither e cadeado.",
    "icon_style_ringue_rasgado": "Fase 8b3: estilo CALÇÃO RASGADO [ROT] (Clóvis Barreto, disc_opt_shorts_ringue_rasgado) 16x16: calção com 3 rasgos de garra e o carimbo do gato.",
    "icon_style_ringue_vinho": "Fase 8b3: estilo FAIXA VINHO [ROT] (Lúcio Vespertino, disc_opt_headband_ringue_vinho) 16x16: faixa vinho com nó e pontas, carimbo do gato.",
    "portrait_opp_ringue_lobo": ("Fase 8b3 PROVISÓRIO: retrato 32x32 do lobisomem (Clóvis Barreto) para HUD e Dossiê, virado para a DIREITA. "
                                 "O Artista de Personagens troca pelo recorte do sprite de luta."),
    "portrait_opp_ringue_lobo_silhouette": "Fase 8b3 PROVISÓRIO: silhueta do Dossiê antes de vencer: só o CRACHÁ ('o homem do crachá') e um brilho de olho.",
    "portrait_opp_ringue_vampiro": ("Fase 8b3 PROVISÓRIO: retrato 32x32 do vampiro poeta (Lúcio Vespertino), cabelo preto comprido, gola de "
                                    "capa com forro vinho. O Artista de Personagens troca pelo recorte do sprite de luta."),
    "portrait_opp_ringue_vampiro_silhouette": "Fase 8b3 PROVISÓRIO: silhueta do Dossiê antes de vencer: só o forro VINHO da gola ('o homem de capa').",
}

EXTRA = {
    "arena_ringue_bg": {"pos": [0, 0], "layer": "fundo", "z": -100},
    "arena_ringue_crowd_back": {"pos": [0, 180], "layer": "fundo", "z": -60, "loop": True,
                                "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_ringue_crowd_front": {"pos": [0, 312], "layer": "frente", "z": 50, "loop": True,
                                 "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_ringue_ropes_side": {"pos": [0, 196], "layer": "frente", "z": 40},
    "portrait_opp_ringue_lobo": {"facing": "direita"},
    "portrait_opp_ringue_vampiro": {"facing": "direita"},
}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B, FL = m["sprites"], m["by_data_id"], m["fight_layout"]
    for sid, d in meta.items():
        e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"],
             "fps": d["fps"], "pivot": d["pivot"]}
        e.update(EXTRA.get(sid, {}))
        e["note"] = NOTES.get(sid, "") + " " + GEN
        if sid.startswith("portrait_") and sid in S and "PROVISÓRIO" not in S[sid].get("note", ""):
            continue  # o Artista de Personagens já registrou o retrato definitivo
        S[sid] = e
    FL["arenas"]["arena_ringue"] = {
        "lugar": "Ringue da Lua, TELHADO DA CAIXA [ROT] (telhado à noite, caixa-d'água, lua enorme, ringue improvisado, sem TV)",
        "lamp": False,
        "ring_canvas": {"top_y": 262, "top_x": [151, 489], "bottom_y": 342, "bottom_x": [104, 536], "skirt_bottom_y": 357},
        "ground_free_x": [200, 440],
        "ropes_overlay": "arena_ringue_ropes_side",
        "note": ("Fase 8b3: mesmas camadas e posições das outras arenas (_bg, _crowd_back em 0,180, _crowd_front em 0,312, "
                 "_ropes_side em 0,196). Sem _lamp e sem telão. A entrada no ringue pode usar a mesma da regional (corda em x ~118)."),
    }
    B["ringue_lua"] = {
        "arena": "arena_ringue",
        "bracket": {
            "sprite": "ui_ringue_bracket", "size": [300, 160],
            "slots": [[22, 98], [132, 62], [242, 26]],
            "slot_frame": [36, 36], "portrait_offset": [2, 2], "name_plate_offset": [-17, 39], "name_plate_size": [70, 11],
            "won_overlay": "ui_ringue_slot_won", "won_offset": [-6, 0],
            "lock_overlay": "ui_ringue_slot_lock", "mystery": "ui_ringue_slot_mystery",
            "_nota": ("Coordenadas relativas ao canto do ui_ringue_bracket (1x; pode ampliar 2x inteiro). Vaga i: retrato do lutador "
                      "(ou portrait_<id>_silhouette antes de vencer) em slot+portrait_offset; degrau vencido: won_overlay em slot+won_offset; "
                      "degrau ainda fechado: lock_overlay em slot. Degrau 3 = mystery até a 8b4. 'DEGRAU n' e o título já vêm pintados [ROT]."),
        },
        "steps": [
            {"opp": "opp_ringue_lobo", "portrait": "portrait_opp_ringue_lobo", "portrait_silhouette": "portrait_opp_ringue_lobo_silhouette",
             "style_icon": "icon_style_ringue_rasgado"},
            {"opp": "opp_ringue_vampiro", "portrait": "portrait_opp_ringue_vampiro",
             "portrait_silhouette": "portrait_opp_ringue_vampiro_silhouette", "style_icon": "icon_style_ringue_vinho"},
            {"opp": "???", "portrait": "ui_ringue_slot_mystery"},
        ],
        "style_icons": {"shorts_ringue_rasgado": "icon_style_ringue_rasgado", "headband_ringue_vinho": "icon_style_ringue_vinho"},
        "_nota": "Fase 8b3 (Diretor de Arte): ids provisórios do Roteirista (fase8b3-textos.md). direcao-visual.md §42.",
    }
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 8b3 já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 8b3 aplicada (%d sprites)" % len(meta))


if __name__ == "__main__":
    main()
