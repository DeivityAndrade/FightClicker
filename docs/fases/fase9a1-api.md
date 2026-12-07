# Fase 9a1 — o que mudou (QA e 9a2)

**Só o motor e as travas do Açougueiro.** Sem tela, sem save novo (continua v13), sem 2ª arte.

## Motor (`scripts/luta.gd`)
- `preparar()` calcula `pef = _passiva_ef(adv)` (passiva do jogador com `campo x mult` das travas do adversário). A tática do jogador usa `aplicar_passiva(t, pef)` e o cenário ganha `cen["pas"] = pef`; os 5 laços de passiva leem `P` de `cen.pas`.
- Antes só os campos que a prévia calcula (`_estado*`) levavam a trava. Agora `damage_mult`, `taken_mult`, `counter_power` etc. também, quando a trava os cita.
- Quem não tem trava sobre o seu jeito: `cen.pas == passiva` (nada muda). `aplicar_passiva(t)` sem o 2º argumento continua igual.
- Prévia e luta continuam batendo (a prévia já usava a trava; agora a luta usa a mesma).

## Dados (`data/ronda.json`, Açougueiro `adv_acougueiro`)
- `counter_punch`: ko_per_charge 0,5, ko_cap 0,5, **dodge_add 0,5, counter_power 0,5, damage_mult 0,8**.
- `submission`: **sub_base 1,25, sub_cap 1,25** (ele não trava a chave; "no chão ele cede").
- Resto igual (Mão rápida 0,5, Por cima 0,5, Canela 0,5, Clinch 0,85, antes 0,7: o QA achou 30,0% no limite).

## Provas
- Foto (`tools/refatoracao/foto.gd`) idêntica à origin/main.
- Comparação de 1.070 combinações (todos os adversários e o campeão × 7 artes/passivas × 3 forças × 4 táticas × 40 sementes): só mudam `opp_ringue_campeao` x Finalização e x Contragolpista.
- `tests/test_fase9a1.gd`: motor, 180 casos da regra de trava, T14 (400 sementes, melhor tática). Medido: sem arte 14,0%, Mão rápida 31,8%, Contragolpista 41,5%, Finalização 34,5%, Por cima 50,7%, Canela 32,0%, Clinch 34,3%; desafio a x1,25 de 0,8% a 9,5%.

## Para a 9a2
- Contra o Açougueiro o plano B **nunca entra**: ele tem entrada em `locks` para todos os jeitos (0 dos 12 casos dele em `fase9a_casos.json` são `plan_b: true`, nem com a Finalização como 2ª arte). A regra `usa_b` olha, do lado da passiva principal, `trava_ativa` (existe e algum mult < 1) e, do lado do plano B, só `locks.has` (qualquer valor).
- Implementada na 9a2 em `scripts/estado/linhagem.gd` (`usa_b`, `trava_ativa`); a cópia de teste `_usa_b` em `tests/test_fase9a1.gd` continua valendo.
