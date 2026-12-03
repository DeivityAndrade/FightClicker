# Fase 8b1 (Diretor de Arte): registra no manifest a arte da Liga Nacional (arena nacional, telão, cinturão nacional,
# cartaz/convite no centro, ícones das passivas dos nacionais e sinais). Rodar depois do make_arte_fase8b1.gd:
#   python tools/art/manifest_8b1.py
# Lê tools/art/fase8b1_sprites.json (gravado pelo gerador) e só acrescenta/atualiza as chaves desta fase.
# Mantém o formato do arquivo (tab, CRLF, UTF-8). Rodar de novo não muda nada. Não mexe nos lutadores (Artista de Personagens).
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase8b1_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase8b1.gd (+ manifest_8b1.py). direcao-visual.md §40."

NOTES = {
    "arena_nacional_bg": ("Fase 8b1: ARENA NACIONAL [ROT], ginásio grande coberto em noite de TV. Teto de treliça de aço, 2 anéis altos de "
                          "arquibancada com gente pequena e celulares acesos, faixa de LED (y 146..158) contornando o ginásio, TELÃO pendurado "
                          "no meio (moldura x 226..413, y 52..125; vagas de retrato 32x32 em (248,66) e (360,66), ver fight_layout.arenas."
                          "arena_nacional.screen), 4 refletores cruzando em X sobre o ringue, grua da TV à esquerda, mesa da TV NACIONAL à "
                          "direita, mesa dos juízes à esquerda. MESMO ringue da regional (lona y 262..342, saia até 357, pés em y 318, chão "
                          "livre x 200..440, y 0..45 ink liso). Saia azul-marinho com o patrocinador [ROT]."),
    "arena_nacional_crowd_back": ("Fase 8b1: o público do Ginásio Alvorada (mesmas figuras) com paleta da torcida nacional, meio passo mais "
                                  "escuro, recortado onde o ringue, a grua e as mesas ficam na frente. 0 parado, 1 vibrando. Mesmo pos e anim."),
    "arena_nacional_crowd_front": ("Fase 8b1: silhuetas da frente nos cantos (azul) e um cinegrafista com câmera de ombro da TV no canto direito "
                                   "(luz vermelha pisca). Nunca cobre x 138..502."),
    "arena_nacional_ropes_side": ("Fase 8b1 (opcional, como a regional): cordas LATERAIS e os 2 postes da frente (almofada de ouro), por cima "
                                  "dos lutadores (z 40). Mesmos pixels do fundo. 0 px em x 200..440."),
    "arena_nacional_screen_scan": ("Fase 8b1 (opcional): vidro do telão, 32x32: linhas de varredura (ink 35%, 1 linha a cada 2) e um brilho no "
                                   "canto. Desenhar por cima de cada retrato no telão (screen.slot_player / slot_opp)."),
    "belt_national_raised": ("Fase 8b1: o CINTURÃO NACIONAL erguido (40x22), mesmo desenho e pegadas do belt_regional_raised: pivô (20,15) = "
                             "meio das mãos, pegadas (15,15) e (25,15). 0 parado, 1-2 brilho (6 fps, loop)."),
    "belt_national_big": ("Fase 8b1: CINTURÃO NACIONAL grande (tela de vitória, fim de carreira), mesmo tamanho do Vale (120x52, pivô 60,26). "
                          "Couro vinho com borda de ouro, 6 plaquinhas com estrela, escudo de ouro com esmalte azul-marinho, estrela e louros. "
                          "0 parado, 1-2 brilho (loop)."),
    "icon_belt_national": "Fase 8b1: cinturão nacional 16x16 (resumo, fim de carreira com 3 cinturões, summary.belts).",
    "icon_belt_national_9": "Fase 8b1: cinturão nacional 9x9 (prévia 'SE VENCER', mural, HUD).",
    "wall_poster_league_national_center": ("Fase 8b1: CARTAZ/CONVITE da LIGA NACIONAL na parede do CENTRO (layout.center_league_poster_spot), "
                                           "a partir do marco national_league_opened. 38x54 (mesmo tamanho do cartaz da regional). Papel "
                                           "azul-marinho com borda de ouro: LIGA / NACIONAL / foto do campeão em 2 tons / CAMPEÃO. Texto inteiro "
                                           "no hover ou no zoom."),
    "ui_poster_league_national_zoom": ("Fase 8b1 (opcional): o convite grande (112x148): CONVITE, LIGA NACIONAL, foto, CAMPEÃO NACIONAL, 4 LUTAS, "
                                       "AO VIVO NA TV, ARENA NACIONAL [ROT]. Pode ampliar 2x inteiro."),
    "adv_cold_read": "Fase 8b1: passiva do adversário LEITURA FRIA [ROT] (Nacional 1, contragolpe) 16x16: olho azul-gelo bem aberto com floco de gelo, no escudinho vermelho (= dele).",
    "adv_cold_read_9": "Fase 8b1: LEITURA FRIA 9x9 (ao lado da vida dele, prévia, motivo).",
    "adv_oak_leg": "Fase 8b1: passiva do adversário CANELA DE PAU [ROT] (Nacional 2, chute rodado) 16x16: canela em tora de madeira, anéis no topo e um broto.",
    "adv_oak_leg_9": "Fase 8b1: CANELA DE PAU 9x9.",
    "adv_champion": "Fase 8b1: passiva do CAMPEÃO NACIONAL [ROT] 16x16 (lê todos os jeitos ×0,5): olho de ouro com 6 pontos em volta (os 6 jeitos) e coroinha na borda.",
    "adv_champion_9": "Fase 8b1: CAMPEÃO 9x9 (olho de ouro com coroa).",
    "ui_banner_opp_cold_read": "Fase 8b1: sinal LEU O CONTRA [ROT] (contragolpe travado: Nac 1, campeão, James). Família dos sinais da 8a1 (branco/aço, sombra r1). 2x sobre a cabeça dele.",
    "ui_banner_opp_oak_leg": "Fase 8b1: sinal PERNA DE PAU [ROT] (rodado travado: Nac 2, campeão, James). 2x sobre a cabeça dele.",
    "ui_banner_opp_sub_escape": "Fase 8b1: sinal SAIU DA CHAVE [ROT] (finalização travada: campeão, James). 2x sobre a cabeça dele.",
}

EXTRA = {
    "arena_nacional_bg": {"pos": [0, 0], "layer": "fundo", "z": -100},
    "arena_nacional_crowd_back": {"pos": [0, 180], "layer": "fundo", "z": -60, "loop": True,
                                  "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_nacional_crowd_front": {"pos": [0, 312], "layer": "frente", "z": 50, "loop": True,
                                   "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_nacional_ropes_side": {"pos": [0, 196], "layer": "frente", "z": 40},
    "arena_nacional_screen_scan": {"layer": "fundo", "z": -99},
    "belt_national_big": {"loop": True},
    "belt_national_raised": {"loop": True, "grips": [[15, 15], [25, 15]]},
}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B, LY, FL = m["sprites"], m["by_data_id"], m["layout"], m["fight_layout"]
    for sid, d in meta.items():
        e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"],
             "fps": d["fps"], "pivot": d["pivot"]}
        e.update(EXTRA.get(sid, {}))
        e["note"] = NOTES.get(sid, "") + " " + GEN
        S[sid] = e
    # arena por liga (league_national.json fight_arena = "arena_nacional")
    reg = FL["arenas"].get("arena_regional", {})
    FL["arenas"]["arena_nacional"] = {
        "lugar": "Liga Nacional, Arena Nacional [ROT] (ginásio coberto, noite de TV, ringue)",
        "lamp": False,
        "ring_canvas": {"top_y": 262, "top_x": [151, 489], "bottom_y": 342, "bottom_x": [104, 536], "skirt_bottom_y": 357},
        "ground_free_x": [200, 440],
        "ropes_overlay": "arena_nacional_ropes_side",
        "entrance": dict(reg.get("entrance", {}), spot="arena_regional_spot"),
        "belt_raise": {"sprite": "belt_national_raised", "pose": "victory",
                       "note": "Igual à regional: pivô (20,15) no meio de hand_front/hand_back do quadro de vitória; brilho 0,1,2 e o público toca cheer."},
        "screen": {
            "frame_rect": [226, 52, 188, 74],
            "glass_rect": [231, 57, 178, 56],
            "slot_player": [248, 66],
            "slot_opp": [360, 66],
            "slot_size": [32, 32],
            "portrait_player": "portrait_player",
            "portrait_opp": "portrait_<opp_id> (o mesmo do HUD), espelhado (flip_h) para olhar para a esquerda",
            "overlay": "arena_nacional_screen_scan",
            "z": -99,
            "note": ("Fase 8b1 (opcional, o 'telão com o rosto dos lutadores'): o fundo já traz 2 silhuetas nas vagas, então sem código a "
                     "arena fica certa. Ligado: TextureRect 32x32 com o retrato em cada vaga (1x, nearest) e o scan por cima. O telão fica "
                     "em y 52..125, abaixo do HUD (y 0..45). Mockup: docs/arte/mockups/fase8b1_arena_nacional.png."),
        },
    }
    # cartaz/convite no centro (marco da abertura da liga nacional)
    LY["center_league_poster_spot"] = [84, 92]
    LY["center_league_poster_spot_info"] = {
        "location": "center", "anchor": "canto de cima à esquerda", "size": [38, 54], "layer": "wall", "z": -45,
        "object_text": "national_poster", "sprite": "wall_poster_league_national_center",
        "click_rect": [84, 92, 38, 54], "requires_milestone": "national_league_opened", "zoom": "ui_poster_league_national_zoom",
        "_nota": ("Fase 8b1: parede de tijolo da ala esquerda do centro, embaixo do janelão (até y ~86) e acima do barrado azul (y 150), à "
                  "esquerda do recorte emoldurado (x 128). Só parede embaixo (conferido no gerador: cream/g3/white) e nenhum click_rect "
                  "dos outros objetos do centro encosta. object_text 'national_poster' = chave nova do Roteirista (hover)."),
    }
    B["belt_national"] = {"icon": "icon_belt_national", "icon_9": "icon_belt_national_9", "big": "belt_national_big",
                          "raised": "belt_national_raised"}
    op = B.setdefault("opp_passives", {})
    op["adv_cold_read"] = {"icon": "adv_cold_read", "icon_9": "adv_cold_read_9", "signal": "ui_banner_opp_cold_read"}
    op["adv_oak_leg"] = {"icon": "adv_oak_leg", "icon_9": "adv_oak_leg_9", "signal": "ui_banner_opp_oak_leg"}
    op["adv_champion"] = {"icon": "adv_champion", "icon_9": "adv_champion_9",
                          "signals_by_lock": {"counter_punch": "ui_banner_opp_cold_read", "shin": "ui_banner_opp_oak_leg",
                                              "submission": "ui_banner_opp_sub_escape", "fast_hands": "ui_banner_opp_iron_chin",
                                              "top_control": "ui_banner_opp_wide_base", "thai_clinch": "ui_banner_opp_slippery"}}
    # James preparado: a mesma chapa do Blindado (guarda do 1º round) + o sinal do jeito que ele estudou
    bs = {k: v for k, v in op.get("adv_blindado", {}).items()}
    bs["signals_by_lock"] = dict(op["adv_champion"]["signals_by_lock"])
    op["adv_blindado_study"] = bs
    op["_nota_8b1"] = ("Fase 8b1: o sinal sai pela TRAVA que segurou (signals_by_lock[tipo]), não pela passiva: o campeão e o James "
                       "preparado usam o sinal do jeito travado (o mesmo dos lutadores que já travavam aquele jeito). O James usa os ícones "
                       "do adv_blindado (adv_blindado_study = cópia da entrada do adv_blindado + signals_by_lock).")
    B["_nota_fase8b1_arte"] = ("Fase 8b1 (Diretor de Arte): fight_layout.arenas.arena_nacional (+ screen), layout.center_league_poster_spot, "
                               "belt_national, opp_passives (adv_cold_read, adv_oak_leg, adv_champion, signals_by_lock). direcao-visual.md §40.")
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 8b1 já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 8b1 aplicada (%d sprites)" % len(meta))


if __name__ == "__main__":
    main()
