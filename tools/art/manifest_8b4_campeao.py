# Fase 8b4 (Artista de Personagens): registra no manifest o CAMPEÃO do Ringue da Lua, Dermeval Nogueira "O Açougueiro"
# (opp_ringue_campeao): folhas de luta (contrato 112x104, pivô 56,98), reações, assinatura (cleaver), ENTRADA e o MOMENTO
# (folhas 128x136, pivô 64,130), retrato 32x32, silhueta do Dossiê e a entrada by_data_id.
# Lê tools/art/fase8b4_campeao.json (gravado pelo make_sprites_elenco.gd modo "campeao" + make_sprites_fase8b4.gd) e só
# acrescenta/atualiza as chaves desse id. Idempotente. Mantém o formato do arquivo (tab, CRLF, UTF-8).
# NÃO mexe na chave do Esconderijo (ringue.steps[2] ainda aponta "???"/ui_ringue_slot_mystery: é do Programador/UI ligar
# o portrait/portrait_silhouette novos quando a 8b4 abrir o degrau 3).
#   python tools/art/manifest_8b4_campeao.py            grava assets/sprites/manifest.json
#   python tools/art/manifest_8b4_campeao.py --check    só diz o que mudaria (não grava)
#   python tools/art/manifest_8b4_campeao.py <arquivo>  grava em outro manifest (cópia de teste)
import json
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase8b4_campeao.json")
IDS = ("opp_ringue_campeao",)
GEN = " Gerador: tools/art/make_sprites_elenco.gd (modo campeao) + poses_8b4.py + acougueiro_lib.gd + make_sprites_fase8b4.gd; registro: manifest_8b4_campeao.py."


def inteiro(v):
    """O Godot grava 112.0; o manifest usa 112. Números inteiros viram int, o resto fica como está."""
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
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B = m["sprites"], m["by_data_id"]
    novos = mudados = 0
    for sid, e in meta["sprites"].items():
        if not any(sid.startswith("portrait_" + i) or sid.startswith(i + "_") for i in IDS):
            raise SystemExit("id fora da fase 8b4: " + sid)
        e = inteiro(e)
        if not str(e.get("note", "")).endswith(GEN):
            e["note"] = str(e.get("note", "")) + GEN
        if sid not in S:
            novos += 1
        elif S[sid] != e:
            mudados += 1
        S[sid] = e
    # toda ação do by_data_id precisa existir (no manifest ou nas entradas novas)
    for oid in IDS:
        ent = inteiro(meta["by_data_id"][oid])
        for acao, sid in ent["actions"].items():
            if sid not in S:
                raise SystemExit("%s.%s aponta para %s, que não existe no manifest" % (oid, acao, sid))
        for k in ("portrait", "portrait_dialog"):
            if k in ent and ent[k] not in S:
                raise SystemExit("%s.%s aponta para %s, que não existe no manifest" % (oid, k, ent[k]))
        B[oid] = ent
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    igual = out == raw
    print("8b4 campeão: %d sprites (%d novos, %d mudados), by_data_id %s; %s" % (
        len(meta["sprites"]), novos, mudados, ", ".join(IDS), "nada mudou" if igual else ("mudaria" if check else "gravado")))
    if not check and not igual:
        open(path, "wb").write(out.encode("utf-8"))


if __name__ == "__main__":
    main()
