# Fase 9b (UI/UX): registra no manifest a arte da liga mundial (arena mundial + a luz que cai, banquinho do Bento, ícones das 4 passivas,
# cinturão mundial, peças do telão da entrada do Bento) e os DUBLÊS provisórios dos 4 lutadores mundiais. Rodar depois do make_arte_fase9b.gd:
#   python tools/art/manifest_9b.py
# Lê tools/art/fase9b_arte_sprites.json (gravado pelo gerador da arte) e só acrescenta/atualiza as chaves desta fase.
# Mantém o formato (tab, CRLF, UTF-8). Rodar de novo não muda nada.
# Dublês: opp_mun_1..3 e opp_mun_champ copiam as folhas de adversários que já existem (nac 1, nac 2, reg 3, campeão nacional) até o Artista
# de Personagens entregar os sprites próprios; quando chegarem, é só trocar as entradas by_data_id.opp_mun_* (a UI não muda).
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase9b_arte_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase9b.gd (+ manifest_9b.py). direcao-visual.md §46."
RES = "res://assets/sprites/"

NOTES = {
    "arena_mundial_bg": ("Fase 9b: ESTÁDIO DAS MIL BANDEIRAS (liga mundial), estádio aberto à noite com torres de refletor, bandeiras inventadas, "
                         "telão MUNDOVISÃO (moldura 188,49 264x82; vidro 231,57 178x56) e o ringue de sempre (lona y 262..342, pés em 318, chão livre 200..440)."),
    "arena_mundial_crowd_back": "Fase 9b: público do estádio (0 parado, 1 vibrando), mesmo pos e anim das outras arenas.",
    "arena_mundial_crowd_front": "Fase 9b: silhuetas da frente nos cantos e a câmera em cabo; nunca cobre x 138..502.",
    "arena_mundial_ropes_side": "Fase 9b: cordas laterais e postes da frente por cima dos lutadores (z 40); 0 px em x 200..440.",
    "arena_mundial_dark_bg": "Fase 9b: A LUZ CAI (entrada do Bento): o mesmo fundo 2 passos abaixo na rampa, refletores apagados, telão aceso. Troca as 4 camadas ao mesmo tempo, sem modulate.",
    "arena_mundial_dark_crowd_back": "Fase 9b: público com celulares acesos (versão escura de arena_mundial_crowd_back).",
    "arena_mundial_dark_crowd_front": "Fase 9b: versão escura de arena_mundial_crowd_front.",
    "arena_mundial_dark_ropes_side": "Fase 9b: versão escura de arena_mundial_ropes_side.",
    "belt_world_big": "Fase 9b: CINTURÃO MUNDIAL grande (janela de vitória e fim de carreira), 120x52, pivô (60,26). 0 parado, 1-2 brilho (loop).",
    "belt_world_raised": "Fase 9b: cinturão mundial ERGUIDO (40x22), pivô (20,15), pegadas (15,15) e (25,15). 0 parado, 1-2 brilho.",
    "fight_bento_stool": "Fase 9b: banquinho do Bento no canto do desafiante, 30x28, pivô (15,27) nos pés. 0 parado, 1 quique ao largar.",
    "icon_belt_world": "Fase 9b: cinturão mundial 16x16 (resumo, fim de carreira).",
    "icon_belt_world_9": "Fase 9b: cinturão mundial 9x9.",
    "adv_padlock": "Fase 9b: passiva do Cadeado (fecha o Boxe) 16x16.",
    "adv_padlock_9": "Fase 9b: CADEADO 9x9.",
    "adv_spin": "Fase 9b: passiva do Pião (fecha o Jiu-jitsu) 16x16.",
    "adv_spin_9": "Fase 9b: PIÃO 9x9.",
    "adv_tide": "Fase 9b: passiva da Maré (fecha o Muay Thai) 16x16.",
    "adv_tide_9": "Fase 9b: MARÉ 9x9.",
    "adv_legend_read": "Fase 9b: passiva do Bento (41 ANOS SEM CAIR, lê o seu jeito) 16x16: cabeço do cais com a corda e coroinha.",
    "adv_legend_read_9": "Fase 9b: 41 ANOS SEM CAIR 9x9.",
}

# Peças do telão da entrada do Bento (amostra aprovada, tools/art/make_amostra_fase9b_entrada.gd), todas 1x e do tamanho do vidro (178x56).
TELAO = {
    "telao_bento_montagem_a": ("world/telao_bento_montagem_a.png", [178, 56], 1, 0.0,
                               "Fase 9b: quadro 1 da montagem do telão (a escada de pedra do porto ao amanhecer). 178x56 = o vidro."),
    "telao_bento_montagem_b": ("world/telao_bento_montagem_b.png", [178, 56], 1, 0.0, "Fase 9b: quadro 2 da montagem (sacos de carga no armazém frio)."),
    "telao_bento_montagem_c": ("world/telao_bento_montagem_c.png", [178, 56], 1, 0.0, "Fase 9b: quadro 3 da montagem (ovos crus no copo americano)."),
    "telao_bento_placa_14976": ("world/telao_bento_placa_14976.png", [178, 56], 1, 0.0, "Fase 9b: placa DIAS SEM CAIR com 14.976 (a lenda, nunca derrubado)."),
    "telao_bento_placa_zero": ("world/telao_bento_placa_zero.png", [178, 56], 1, 0.0, "Fase 9b: placa zerada (0 DIAS SEM CAIR, o 0 em vermelho)."),
    "telao_bento_placa_base": ("world/telao_bento_placa_base.png", [178, 56], 1, 0.0,
                               "Fase 9b: placa sem as plaquinhas, para a contagem das campanhas seguintes (plaquinhas em placa_digitos)."),
    "telao_bento_placa_base_1": ("world/telao_bento_placa_base_1.png", [178, 56], 1, 0.0,
                                 "Fase 9b: a mesma placa_base com DIA SEM CAIR no singular (para 1 dia); mesmas vagas das plaquinhas."),
    "telao_bento_placa_digitos": ("world/telao_bento_placa_digitos.png", [14, 18], 11, 0.0,
                                  "Fase 9b: 11 plaquinhas 14x18: 0..9 em preto (quadros 0..9) e o 0 vermelho (quadro 10). Fileira em y 18, folga 2, ponto = 4 px, centrada."),
    "telao_fita_granulado": ("world/telao_fita_granulado.png", [178, 56], 2, 8.0, "Fase 9b: granulado de fita velha (2 quadros, transparente) por cima da montagem."),
}

EXTRA = {
    "arena_mundial_bg": {"pos": [0, 0], "layer": "fundo", "z": -100},
    "arena_mundial_crowd_back": {"pos": [0, 180], "layer": "fundo", "z": -60, "loop": True, "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_mundial_crowd_front": {"pos": [0, 312], "layer": "frente", "z": 50, "loop": True, "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_mundial_ropes_side": {"pos": [0, 196], "layer": "frente", "z": 40},
    "arena_mundial_dark_bg": {"pos": [0, 0], "layer": "fundo", "z": -100},
    "arena_mundial_dark_crowd_back": {"pos": [0, 180], "layer": "fundo", "z": -60, "loop": True, "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_mundial_dark_crowd_front": {"pos": [0, 312], "layer": "frente", "z": 50, "loop": True, "anim": {"idle": [0], "cheer": [1, 0, 1, 0]}},
    "arena_mundial_dark_ropes_side": {"pos": [0, 196], "layer": "frente", "z": 40},
    "belt_world_big": {"loop": True},
    "belt_world_raised": {"loop": True, "grips": [[15, 15], [25, 15]]},
    "fight_bento_stool": {"loop": False},
}

# dublê -> (entrada de origem em by_data_id, nome, cor)
DUBLES = {
    "opp_mun_1": ("opp_nac_1", "Cássio Trinco", "y0"),
    "opp_mun_2": ("opp_nac_2", "Bartolomeu Eixo", "gr2"),
    "opp_mun_3": ("opp_reg_3", "Marisol Maré", "b1"),
    "opp_mun_champ": ("opp_nac_champ", "Bento Arrimo", "br1"),
}

SIGNALS_BY_LOCK = {"counter_punch": "ui_banner_opp_cold_read", "shin": "ui_banner_opp_oak_leg", "submission": "ui_banner_opp_sub_escape",
                   "fast_hands": "ui_banner_opp_iron_chin", "top_control": "ui_banner_opp_wide_base", "thai_clinch": "ui_banner_opp_slippery"}


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B, FL = m["sprites"], m["by_data_id"], m["fight_layout"]
    for sid, d in meta.items():
        e = {"file": RES + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"], "fps": d["fps"], "pivot": d["pivot"]}
        e.update(EXTRA.get(sid, {}))
        e["note"] = NOTES.get(sid, "") + " " + GEN
        S[sid] = e
    for sid, (rel, fs, n, fps, nota) in TELAO.items():
        S[sid] = {"file": RES + rel, "frame_size": fs, "frames": n, "fps": fps, "pivot": [0, 0], "note": nota + " " + GEN}
    # arena por liga (league_world.json fight_arena = "arena_mundial"): a geometria é a da nacional; o telão ganha as asas (moldura maior)
    nac = copy.deepcopy(FL["arenas"]["arena_nacional"])
    nac["lugar"] = "Liga Mundial, ESTÁDIO DAS MIL BANDEIRAS [ROT] (estádio aberto à noite, telão MUNDOVISÃO, ringue)"
    nac["ropes_overlay"] = "arena_mundial_ropes_side"
    nac["belt_raise"]["sprite"] = "belt_world_raised"
    scr = nac["screen"]
    scr["frame_rect"] = [188, 49, 264, 82]
    scr["selo_rect"] = [193, 117, 56, 10]
    scr["note"] = ("Fase 9b: o telão ao vivo vale também na arena mundial (mesmo vidro 231,57 178x56 e mesmas vagas do nacional). A moldura cresce para os "
                   "lados (asas). O AO VIVO já vem pintado na tira de baixo (193,117): selo_rect = onde o selo do código cobre o pintado. "
                   "As peças da entrada do Bento (telao_bento_*) entram no vidro 1x.")
    nac["dark"] = {"bg": "arena_mundial_dark_bg", "crowd_back": "arena_mundial_dark_crowd_back", "crowd_front": "arena_mundial_dark_crowd_front",
                   "ropes_side": "arena_mundial_dark_ropes_side",
                   "note": "A luz cai: trocar as 4 camadas ao mesmo tempo (textura de cada uma pela dark_*), nada de modulate. Volta trocando de novo."}
    nac["stool"] = {"sprite": "fight_bento_stool", "spot": [150, 334], "z": 45,
                    "note": "Banquinho do Bento: pés em (150,334), canto do desafiante, fora do chão livre. 0 parado, 1 quique ao largar."}
    FL["arenas"]["arena_mundial"] = nac
    B["belt_world"] = {"icon": "icon_belt_world", "icon_9": "icon_belt_world_9", "big": "belt_world_big", "raised": "belt_world_raised"}
    op = B.setdefault("opp_passives", {})
    for pid, sp in (("adv_padlock", "ui_banner_opp_iron_chin"), ("adv_spin", "ui_banner_opp_sub_escape"), ("adv_tide", "ui_banner_opp_oak_leg")):
        op[pid] = {"icon": pid, "icon_9": pid + "_9", "signal": sp}
    # Bento: guarda dos 2 primeiros rounds (a chapa do Blindado) + o sinal do jeito que ele leu (signals_by_lock)
    op["adv_legend_read"] = {"icon": "adv_legend_read", "icon_9": "adv_legend_read_9", "signal_closed": "ui_banner_guard_closed",
                             "signal_open": "ui_banner_guard_open", "hit_fx": "fx_guard_clink", "signals_by_lock": dict(SIGNALS_BY_LOCK)}
    op["_nota_9b"] = ("Fase 9b: Cadeado, Pião e Maré travam uma arte inteira (sinais da trava de sempre). O Bento fecha a guarda 2 rounds "
                      "(signal_closed/open) e o sinal do jeito lido sai pela trava que segurou (signals_by_lock).")
    # lutadores mundiais: sprites finais do Artista de Personagens (tools/art/fase9b_mundial.json)
    art = json.load(open(os.path.join(ROOT, "tools", "art", "fase9b_mundial.json"), encoding="utf-8"))
    for sid, e in art["sprites"].items():
        S[sid] = e
    for oid, e in art["by_data_id"].items():
        B[oid] = e
    B["opp_mun_champ"]["fight_dx"] = 12  # a guarda do Bento (escala 1,15) encostava na do jogador: ele luta 12 px mais para a direita (UI/UX)
    # entrada do Bento: montagem do telão, placa, banquinho
    B["world_champ"] = {
        "montage": {"montage_stairs": "telao_bento_montagem_a", "montage_sacks": "telao_bento_montagem_b", "montage_eggs": "telao_bento_montagem_c"},
        "grain": "telao_fita_granulado",
        "sign": {"legend": "telao_bento_placa_14976", "zero": "telao_bento_placa_zero", "base": "telao_bento_placa_base", "base_1": "telao_bento_placa_base_1", "digits": "telao_bento_placa_digitos",
                 "row_y": 18, "plate": [14, 18], "gap": 2, "dot_w": 4, "dot": [1, 14, 2, 2], "glass": [231, 57, 178, 56]},
        "stool": "fight_bento_stool",
        "hermes": "",
        "_nota": ("Fase 9b (UI/UX): peças da entrada do Bento. montage: id do quadro (league_world.json moment.montage_frames) -> sprite do telão; "
                  "sign: placa pronta (legend/zero) ou base + plaquinhas (digits) para a contagem; hermes: sprite do Seu Hermes quando o Artista "
                  "entregar (vazio = só o Bento entra)."),
    }
    B["_nota_fase9b_arte"] = ("Fase 9b: fight_layout.arenas.arena_mundial (+ dark, stool, screen), belt_world, opp_passives (adv_padlock, adv_spin, adv_tide, "
                              "adv_legend_read), world_champ, dublês opp_mun_*. direcao-visual.md §46.")
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 9b já aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 9b aplicada (%d sprites da arte + %d do telão)" % (len(meta), len(TELAO)))


if __name__ == "__main__":
    main()
