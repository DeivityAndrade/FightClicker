# Fase 8b2 (Diretor de Arte): registra no manifest a arte do COMPLEXO PICO AZUL (sala larga, luminárias, aparelhos _elite,
# área da Comissão técnica, cartaz do James assinado, crachá da mudança, região ELITE do mapa e os 4 ícones dos nós).
# Rodar depois do make_arte_fase8b2.gd:
#   python tools/art/manifest_8b2.py
# Lê tools/art/fase8b2_sprites.json (gravado pelo gerador) e só acrescenta/atualiza as chaves desta fase. Mantém o formato
# (tab, CRLF, UTF-8). Rodar de novo não muda nada. direcao-visual.md §41.
# ATENÇÃO: os ids que dependem do Designer (GEN_ID, LOCATION_ID, SUFFIX, REGION_ID, NODE_ICONS, TONE) estão nas constantes abaixo.
# Se o design final mudar algum, troque aqui (e no gerador, se for GEN_ID) antes de rodar.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase8b2_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase8b2.gd (+ manifest_8b2.py). direcao-visual.md §41."

LOCATION_ID = "elite"          # id do local em data/locations.json
SUFFIX = "_elite"              # apparatus_suffix
GEN_ID = "elite_staff"         # sprite da área da Comissão técnica (= GEN_ID do gerador)
GEN_DATA_ID = "elite_staff"    # id do gerador (design 8b2 D8: igual ao do sprite)
REGION_ID = "elite"
TONE = "marble"
NODE_ICONS = {"elt_catraca": "skill_elt_catraca", "elt_laudo": "skill_elt_laudo",
              "elt_vestiario": "skill_elt_vestiario", "elt_pico": "skill_elt_pico"}

# pontos (iguais aos do gerador)
GEN_POS = [432, 219]
JAMES_POS = [340, 66]
JAMES_SIZE = [46, 62]
LIGHTS = {"light_1": [118, 46], "light_2": [230, 40], "light_3": [392, 40], "light_4": [522, 46]}

MATERIAL = {
    "bag": "saco de laboratório: corpo branco com faixas azul-marinho (l1); couro grafite (l0)",
    "rope": "corda cronometrada: cabo dourado com punhos pretos (l1); cabo de aço com punhos azuis (l0)",
    "treadmill": "esteira com telemetria: preta com painel azul claro (l1); preta com faixa dourada (l0)",
    "speed_bag": "pera com sensor: pera de couro preto na plataforma de nogueira (l1); pera azul (l0)",
    "grappling_dummy": "boneco articulado de elite: couro preto com costura dourada (l1); lona azul-marinho (l0)",
    "kick_bag": "saco de lona tripla: azul-marinho com cintas de aço (l1); grafite (l0)",
}
COPY_KEYS = ("positions", "loop", "sort_y", "sort_y_offset", "layer", "z", "anim", "hit_frame", "facing", "frames_note", "tick_frames")

NOTES = {
    "elite_bg": ("Fase 8b2: COMPLEXO PICO AZUL, sala larga no padrão da 6d2/8a2 (640x360 em 0,0; parede do fundo x 70..569 até y 220; "
                 "chão até y 329; pilares x 164..174 e 468..478; ponto de fuga 320,-28; viga y 26..33 com os ganchos em x 258 e 336). "
                 "Concreto liso em placas, ripado de nogueira com filete de ouro (y 148..219), pilares pretos com sapata de latão, forro "
                 "escuro com spots, paredes laterais de vidro com a cidade lá embaixo, vidro interno para o salão do ringue (ala esquerda), "
                 "R da escola em aço com halo azul, espelho sem moldura com LED, placa PICO AZUL e nicho iluminado dos 3 cinturões (x 392..424, "
                 "y 66..106, ao lado do cartaz do James; relógio de round em 481,100), banco estofado, rack de halteres, planta, piso de borracha grafite com a área de treino azul (linha branca) "
                 "em volta do alvo e tatame vermelho com borda de ouro. A porta do centro virou parede: ali fica a Comissão técnica. "
                 "As 4 luminárias já estão acesas. Luz já aplicada."),
    "elite_light": ("Fase 8b2: luminária linear (56x6). O fundo já tem as 4 acesas: o sprite só serve para a falha opcional (quadro 1 = "
                    "apagada), como o center_led. Pivô = meio de cima. by_data_id.elite.light_positions."),
    GEN_ID: ("Fase 8b2: área da COMISSÃO TÉCNICA (gerador novo, só no complexo; 64x112, pivô = meio da base em %s, no pé da parede, "
             "onde ficava a porta do centro). TV de replay na parede, bancada alta com notebook, prancheta de aço e cronômetro, "
             "maleta de fisio e garrafas embaixo, tripé de câmera. 4 quadros a 4 fps: o replay anda, o REC pisca. Aparece com 1+ "
             "unidade do gerador (antes disso a parede fica lisa). Fica atrás de todo mundo (sort_y %d). PLACEHOLDER: as pessoas de "
             "colete (appears_as) são do Artista de Personagens." % (GEN_POS, GEN_POS[1])),
    "icon_" + GEN_ID: "Fase 8b2: retrato 16x16 da COMISSÃO TÉCNICA para o painel EQUIPE (prancheta de aço com vistos azuis e o cronômetro).",
    "wall_poster_james_signed_elite": ("Fase 8b2: o cartaz do James ASSINADO na parede do complexo (46x62, layout.elite_james_poster_spot): "
                                       "faixa BLINDADO, o retrato do James (portrait_opp_james), EU CONFIRMO e a assinatura em caneta azul "
                                       "passando pela foto. Só depois do reconhecimento (fase8b2-textos.md §7). Parede lisa embaixo "
                                       "(conferido). Passa da borda do painel fixado (x 506), como a vitrine do centro."),
    "ui_poster_james_signed_zoom": ("Fase 8b2 (opcional): o cartaz assinado grande (112x148): JAMES BLINDADO, foto 2x, O VALE TEM / UMA "
                                    "ESCOLA. / EU CONFIRMO. e - J. BLINDADO com o rabisco."),
    "icon_move_elite": "Fase 8b2: mudança para o complexo 16x16 = o CRACHÁ azul no cordão (no lugar da caixa de papelão do icon_move).",
    "icon_move_elite_9": "Fase 8b2: crachá 9x9 (bloco PRÓXIMA e dicas).",
    "ui_move_card_elite": "Fase 8b2: cartão da mudança para o complexo (20x20): crachá no cordão dourado sobre azul-marinho.",
    "ui_move_card_elite_ready": "Fase 8b2: mesmo cartão quando dá para pagar (azul mais claro).",
    "ui_move_card_elite_dim": "Fase 8b2: cartão sem dinheiro (escuro, crachá cinza).",
    "ui_badge_elite_zoom": ("Fase 8b2 (opcional): o crachá grande (80x56) para a janela da mudança ou a chegada: faixa azul com o pico e "
                            "PICO AZUL, o R da escola no lugar da foto, RAÍZES, linhas e código de barras."),
    "icon_region_elite": "Fase 8b2: ícone 16x16 da região ELITE do mapa (o pico azul com neve e a estrela de ouro).",
    "icon_region_elite_9": "Fase 8b2: ícone 9x9 da região ELITE. Também é o icon_location_elite do HUD.",
    "ui_map_region_label_elite": "Fase 8b2: plaquinha da região ELITE (9-slice 16x13, faixa de mármore com filete de ouro).",
    "map_tile_elite_region": "Fase 8b2: ladrilho 32x32 da região ELITE (mármore cinza com veios).",
    "map_node_s_owned_marble": "Fase 8b2: anel 'mármore' do nó pequeno comprado da região ELITE (troca de cor do anel azul; brilho de ouro).",
    "map_node_b_owned_marble": "Fase 8b2: anel 'mármore' do marco comprado da região ELITE.",
    "skill_elt_catraca": "Fase 8b2: nó Catraca (16x16): a coluna de aço com os 3 braços e a luz verde do crachá.",
    "skill_elt_laudo": "Fase 8b2: nó Laudo completo (16x16): a folha com a linha do pulso e o carimbo azul.",
    "skill_elt_vestiario": "Fase 8b2: nó Vestiário de mármore (16x16): armário de 2 portas de mármore, puxadores de ouro.",
    "skill_elt_pico": "Fase 8b2: nó Pico da forma (16x16): o pico azul com a bandeira vermelha no topo.",
}

# folhas do complexo que reaproveitam arquivos de antes
ALIASES = {
    "coach_idle_elite": ("coach_idle_gym", {}),
    "coach_talk_elite": ("coach_talk_gym", {}),
    "garage_crate_elite": ("garage_crate_gym", {}),
    "wall_mural_elite": ("wall_mural_gym", {}),
    "wall_photo_old_elite": ("wall_photo_old_gym", {}),
    "wall_clipping_black_cat_elite": ("wall_clipping_black_cat_gym", {}),
    "icon_location_elite": ("icon_region_elite_9", {}),
}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B, LY = m["sprites"], m["by_data_id"], m["layout"]
    for sid, d in meta.items():
        e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"],
             "fps": d["fps"], "pivot": d["pivot"]}
        src = d.get("from")
        if src:
            for k in COPY_KEYS:
                if k in S[src]:
                    e[k] = copy.deepcopy(S[src][k])
            base = sid.split("_l")[0]
            e["note"] = ("Fase 8b2: versão do COMPLEXO de %s (sufixo %s do locations.json): mesma forma, quadros, pivô, pontos e "
                         "anim; material novo (%s). %s" % (src, SUFFIX, MATERIAL.get(base, ""), GEN))
        else:
            e["note"] = NOTES.get(sid, "") + " " + GEN
        if sid == "elite_bg":
            e.update({"pos": [0, 0], "layer": "fundo", "z": -100})
        elif sid == "elite_light":
            e.update({"positions": LIGHTS, "layer": "frente_do_fundo", "z": -50, "anim": {"idle": [0], "flicker": [1, 0, 1, 0]}})
        elif sid == GEN_ID:
            e.update({"pos": GEN_POS, "layer": "aparelho", "sort_y": GEN_POS[1], "loop": True, "anim": {"idle": [0, 1, 2, 3]},
                      "click_rect": [GEN_POS[0] - 32, GEN_POS[1] - 111, 64, 112]})
        elif sid == "wall_poster_james_signed_elite":
            e.update({"pos": JAMES_POS, "point": "elite_james_poster_spot", "layer": "wall", "z": -45})
        elif sid == "ui_map_region_label_elite":
            e["nine_slice"] = {"left": 4, "top": 1, "right": 1, "bottom": 1}
        S[sid] = e
    for sid, (src, extra) in ALIASES.items():
        e = copy.deepcopy(S[src])
        e.update(copy.deepcopy(extra))
        e["note"] = "Fase 8b2: no complexo usa o mesmo arquivo de %s. %s" % (src, GEN)
        S[sid] = e
    # pontos novos do complexo (o resto = os do centro: center_*_spot)
    LY["elite_james_poster_spot"] = JAMES_POS
    LY["elite_james_poster_spot_info"] = {
        "location": LOCATION_ID, "sprite": "wall_poster_james_signed_elite", "anchor": "canto de cima à esquerda",
        "size": JAMES_SIZE, "layer": "wall", "z": -45, "object_text": "james_signed_poster",
        "click_rect": JAMES_POS + JAMES_SIZE, "zoom": "ui_poster_james_signed_zoom", "when": "depois do reconhecimento do James",
        "_nota": ("Fase 8b2: parede da ala direita, embaixo da placa PICO AZUL e ao lado do nicho dos cinturões. Parede lisa embaixo "
                  "(conferido). Com o painel fixado, a metade da direita fica atrás dele (como a vitrine do centro)."),
    }
    # recorte do vulto e recortes do beco: pontos PRÓPRIOS (os do centro caem atrás do cartaz do James); sem capuz no complexo
    LY["elite_clipping_black_cat_spot"] = [482, 66]
    cc = copy.deepcopy(LY["center_clipping_black_cat_spot_info"])
    cc.update({"location": LOCATION_ID, "click_rect": [482, 66, 23, 28],
               "_nota": "Fase 8b2: parede livre entre o pilar (x 478) e o painel fixado (x 506). Parede lisa (conferido no gerador)."})
    LY["elite_clipping_black_cat_spot_info"] = cc
    LY["elite_alley_clipping_spot"] = {"tire": [226, 58], "bike": [246, 58], "gate": [236, 74]}
    ca = copy.deepcopy(LY["center_alley_clipping_spot_info"])
    ca.update({"location": LOCATION_ID, "click_rect": [226, 58, 35, 34],
               "_nota": "Fase 8b2: parede livre entre o R e a porta de vidro, acima do metrônomo. Parede lisa (conferido no gerador)."})
    LY["elite_alley_clipping_spot_info"] = ca
    LY["elite_staff_spot"] = GEN_POS
    LY["elite_staff_spot_info"] = {
        "location": LOCATION_ID, "sprite": GEN_ID, "pivot": "meio da base", "sort_y": GEN_POS[1],
        "click_rect": [GEN_POS[0] - 32, GEN_POS[1] - 111, 64, 112],
        "_nota": ("Fase 8b2: no pé da parede do fundo, onde ficava a porta do centro (x 400..463, y 108..219). Nenhuma peça de "
                  "parede em cima (conferido); alunos 1 e 2 e o tio 2 passam na frente da bancada (profundidade normal: ~6% coberto)."),
    }
    # local
    B[LOCATION_ID] = {
        "bg": "elite_bg", "light": "elite_light", "light_positions": LIGHTS, "no_lamp": True,
        "icon": "icon_location_elite", "suffix": SUFFIX,
        "sprite_rule": ("nome do sprite + %s (bag_l1_idle -> bag_l1_idle%s); sem %s no manifest = usa o da garagem. Os 6 aparelhos "
                        "têm %s em TODAS as folhas. Osmar, caixote, mural, foto e recorte do vulto têm entradas %s que apontam para "
                        "os arquivos da academia; recorte do Vale e convite nacional usam os sprites e os pontos center_* (sem capuz no complexo; vulto e beco têm pontos elite_*)." % (SUFFIX, SUFFIX, SUFFIX, SUFFIX, SUFFIX)),
        "fighter": copy.deepcopy(B["center"]["fighter"]),
        "metronome": {"pos": [240, 118], "note": "Mesmo ponto: prateleira flutuante de nogueira."},
        "people_pos": copy.deepcopy(B["center"]["people_pos"]),
        "students_pos": copy.deepcopy(B["center"]["students_pos"]),
        "points": dict(copy.deepcopy(B["center"]["points"]), james_poster="elite_james_poster_spot", staff="elite_staff_spot",
                      black_cat_clipping="elite_clipping_black_cat_spot", alley_clipping="elite_alley_clipping_spot"),
        "chain": "bag_chain_tile (o mesmo): ganchos da viga em x 336 e 258, a corrente começa em y 33.",
        "no_scenes": "Sem cena no complexo (escopo §3.2): não há porta; a chegada é 1 balão do Osmar.",
        "move_arrive": "Ao mudar: corte seco para elite_bg + sprites %s (como o centro). Nenhuma caixa nova." % SUFFIX,
        "move_icon": "icon_move_elite", "move_icon_9": "icon_move_elite_9",
        "move_card": {"normal": "ui_move_card_elite", "ready": "ui_move_card_elite_ready", "dim": "ui_move_card_elite_dim"},
        "move_zoom": "ui_badge_elite_zoom",
        "note": ("Fase 8b2 (Diretor de Arte): os mesmos pontos do centro (8a2/8b1) para tudo que já existia. Novos: Comissão técnica "
                 "(elite_staff_spot) e cartaz do James assinado (elite_james_poster_spot). Conferência no gerador: 0 problemas. "
                 "direcao-visual.md §41."),
    }
    B[GEN_DATA_ID] = {"sprite": GEN_ID, "icon": "icon_" + GEN_ID, "spot": "elite_staff_spot", "people": [GEN_ID], "no_shadow": True,
                      "note": "Fase 8b2: Comissão técnica (id elite_staff, D8). people = a área inteira aparece com 1+ unidade (UI/UX); sem sombra no chão."}
    B.pop("staff", None)  # nome provisório de antes do design
    sm = B["skill_map"]
    sm["node"]["tone_by_branch_or_region"][REGION_ID] = TONE
    for k, kk in (("small", "s"), ("milestone", "b")):
        if k in sm["node"] and "owned_by_tone" in sm["node"][k]:
            sm["node"][k]["owned_by_tone"][TONE] = "map_node_%s_owned_marble" % kk
    sm["region_label"]["sprites"][REGION_ID] = "ui_map_region_label_elite"
    sm["region_icons"][REGION_ID] = "icon_region_elite"
    sm.setdefault("region_tiles", {})[REGION_ID] = "map_tile_elite_region"
    sm["elite_node_icons"] = dict(NODE_ICONS, _nota="Fase 8b2: ícones dos nós da região ELITE (ids do rascunho do Roteirista).")
    B["_nota_fase8b2_arte"] = ("Fase 8b2 (Diretor de Arte): by_data_id.%s, %s, skill_map (região ELITE, tom marble), layout elite_*. "
                               "direcao-visual.md §41." % (LOCATION_ID, GEN_DATA_ID))
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 8b2 já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 8b2 aplicada (%d sprites + %d atalhos)" % (len(meta), len(ALIASES)))


if __name__ == "__main__":
    main()
