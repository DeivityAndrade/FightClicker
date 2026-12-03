# Polimento 1, parte P1d (Diretor de Arte): registra no manifest a arte do P1d.
#   - sprites: os 15 ícones 16x16 (10 nós, 2 da loja, 3 da equipe) e as folhas sparring_1/sparring_2 (48x72, 4 quadros);
#   - by_data_id.gym_sparring: people (sparring_1 com 1, sparring_2 com 10) e icon;
#   - by_data_id.skill_map.icon_by_node: os 12 nós novos (ctr_metro_6/7/8 dividem o skill_ctr_metro).
# Lê tools/art/p1d_sprites.json (gravado pelo make_arte_p1d.gd) e só acrescenta/atualiza essas chaves. Idempotente.
# Mantém o formato do arquivo (tab, fim de linha do original, UTF-8).
#   python tools/art/manifest_p1d.py            grava assets/sprites/manifest.json
#   python tools/art/manifest_p1d.py --check    só diz o que mudaria (não grava)
#   python tools/art/manifest_p1d.py <arquivo>  grava em outro manifest (cópia de teste)
import json
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "p1d_sprites.json")
GEN = " Gerador: tools/art/make_arte_p1d.gd (+ manifest_p1d.py). Prancha: docs/arte/mockups/p1d_icones.png."

NOTES = {
    "skill_body_second_wind": "Nó body_second_wind 'Segundo fôlego' (FRENESI mais longo): a luva dourada do evento soprada por 3 rajadas de vento.",
    "skill_career_agent": "Nó career_agent (Patrocínio mais cedo): o envelope PROPOSTA do centro e a caneta do contrato.",
    "skill_gar_mutirao": "Nó gar_mutirao (Vizinho e Tio x2): o vizinho de boné e o tio de bigode lado a lado, com o x2 dourado.",
    "skill_camp_bank": "Nó camp_bank (começa com $800): cofrinho de porco com a moeda entrando.",
    "skill_gym_sparring_crew": "Nó gym_sparring_crew (5 Parceiros na chegada): o capacete vermelho de sparring e o 5 dourado.",
    "skill_box_tempo": "Nó box_tempo (ritmo da pera): a pera no estrado, balançando rápido.",
    "skill_bjj_mount": "Nó bjj_mount (pegada do boneco): quimono de frente com a faixa azul e o punho agarrando a gola.",
    "skill_mt_spin": "Nó mt_spin (chute rodado): a canela esticada com a faixa vermelha e o rastro laranja de uma volta.",
    "skill_ctr_metro": "Nós ctr_metro_6/7/8 (Metrônomo 6-8 na loja do centro): o metrônomo de aço do centro com o pêndulo em rastro. Um ícone para os 3.",
    "skill_black_cat_lantern": "Nó cat_lantern ($2.000 por noite): o lampião aceso, a moeda e o carimbo do Gato Preto (o mesmo dos outros nós da Ronda).",
    "icon_school_gear": "LOJA school_gear 'Material da escolinha': caixa de papelão com a luvinha azul e o cone.",
    "icon_megaphone": "LOJA crew_click_2 'Megafone': megafone elétrico branco de boca vermelha, 3 ondas (o icon_crew_click tem 2).",
    "icon_gym_sparring": "Retrato 16x16 do Parceiro de sparring para o painel EQUIPE (recorte do sparring_1, como o icon_students).",
    "icon_crew_upgrade": "EQUIPE: linha de reforço (crew_up_*): a camisa da equipe com o 2 e a seta dourada.",
    "icon_school_class": "EQUIPE school_class 'Aula na escolinha': o quadro-negro no cavalete com a matéria e o bonequinho de giz.",
}
NODE_ICONS = {
    "body_second_wind": "skill_body_second_wind", "career_agent": "skill_career_agent", "gar_mutirao": "skill_gar_mutirao",
    "camp_bank": "skill_camp_bank", "gym_sparring_crew": "skill_gym_sparring_crew", "box_tempo": "skill_box_tempo",
    "bjj_mount": "skill_bjj_mount", "mt_spin": "skill_mt_spin", "ctr_metro_6": "skill_ctr_metro", "ctr_metro_7": "skill_ctr_metro",
    "ctr_metro_8": "skill_ctr_metro", "cat_lantern": "skill_black_cat_lantern",
}
PEOPLE = ["sparring_1", "sparring_2"]


def inteiro(v):
    """O Godot grava 48.0; o manifest usa 48. Números inteiros viram int, o resto fica como está."""
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, list):
        return [inteiro(x) for x in v]
    if isinstance(v, dict):
        return {k: inteiro(x) for k, x in v.items()}
    return v


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv
    path = args[0] if args else PATH
    raw = open(path, "rb").read().decode("utf-8")
    eol = "\r\n" if "\r\n" in raw else "\n"
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B = m["sprites"], m["by_data_id"]
    novos = mudados = 0
    for sid, e in meta.items():
        e = inteiro(dict(e))
        rel = e.pop("rel")
        ent = {"file": "res://assets/sprites/" + rel, "frame_size": e["frame_size"], "frames": e["frames"], "fps": e["fps"],
               "pivot": e["pivot"]}
        if sid in PEOPLE:
            ent["loop"] = True
            ent["pos"] = e["pos"]
            ent["facing"] = e["facing"]
            ent["note"] = e["note"] + GEN
            ent["pos_note"] = ("P1d (Diretor de Arte): os dois treinam juntos entre o Osmar e o alvo (o 1 vira para a direita, o 2 "
                               "para a esquerda, 28 px adiante). Conferido pixel a pixel com todos os quadros na academia e no centro "
                               "cheios: 0 sobreposição, fora da zona do alvo. Mesmo fps e mesmo início = os golpes casam.")
        else:
            ent["note"] = NOTES[sid] + GEN
        if sid not in S:
            novos += 1
        elif S[sid] != ent:
            mudados += 1
        S[sid] = ent
    gs = B.setdefault("gym_sparring", {})
    gs["people"] = list(PEOPLE)
    gs["icon"] = "icon_gym_sparring"
    gs["_nota"] = ("pessoa i aparece se GameState.pessoas_desenhadas('gym_sparring') > i (draw_thresholds 1, 10). Cada uma com "
                   "floor_shadow nos pés. Na academia e no centro (o mesmo ponto nos dois).")
    ibn = B["skill_map"]["icon_by_node"]
    for k, v in NODE_ICONS.items():
        ibn[k] = v
    for sid in meta:
        arq = S[sid]["file"].replace("res://", "")
        if not os.path.exists(os.path.join(ROOT, arq)):
            print("AVISO: falta o arquivo " + arq)
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", eol) + eol
    igual = out == raw
    print("p1d: %d sprites (%d novos, %d mudados), by_data_id.gym_sparring, %d icon_by_node; %s" % (
        len(meta), novos, mudados, len(NODE_ICONS), "nada mudou" if igual else ("mudaria" if check else "gravado")))
    if not check and not igual:
        open(path, "wb").write(out.encode("utf-8"))


if __name__ == "__main__":
    main()
