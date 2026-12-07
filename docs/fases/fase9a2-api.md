# Fase 9a2 — contrato para o UI/UX (segunda arte, plano B, LINHAGEM, mentor)

Lógica pronta e testada (`tests/test_fase9a2.gd`). Tudo é opcional: sem o nó `lin_mentor` e sem 2ª arte nenhuma chave nova aparece. Chamadas em `GameState`.

## 1. Janela da arte (fileira "2ª ARTE (PLANO B)")
- `segunda_arte_liberada()` -> bool (nó `lin_mentor` comprado). Falso = a fileira não existe.
- `segundas_artes_para(arte_id)` -> `[{id, name, mentor_name, mentor_campaign, mentor_look, mentor_kind, taught_by ("ENSINA: CAIO"), passive_name, selected}]`. Só artes de mentor do mural, nunca a principal. Lista vazia com a fileira liberada = mostrar `second_art_no_mentor`. A opção NENHUMA é da UI (`second_art_none`); textos: `second_art_title`, `second_art_hint`.
- A fileira vem marcada com `selected` (a última válida; nenhuma = NENHUMA). Quando o jogador troca a arte principal, chamar `segundas_artes_para` de novo.
- ESCOLHER: `escolher_arte(id, passiva, segunda)`; `segunda` = id escolhido, `""` = nenhuma, `"auto"` (padrão) = a última válida. Inválida devolve false e não muda nada.
- Forçar para o verificador: `gs.permanente["skill_nodes"] = ["lin_mentor"]` (e `gs.nos_ativos_ids`, `gs._arvore._recalcular_bonus()`), `gs.permanente["arts_unlocked"]` com as 3 artes, `gs.escola["roster"]` com entradas `{campaign, kind, name, look, end, wins, art}` de artes diferentes (o John tem `art: ""`).

## 2. Fala do mentor (depois do ESCOLHER)
- Sinal `segunda_arte_fala(arte)` (ou `fala_mentor_pendente()` -> arte ou ""). `fala_mentor(arte)` -> `{art, mentor {name, campaign, kind, look}, lines [{id, text}] (2 balões, "\n" já dentro, {discipulo} preenchido), line_seconds 4.0, max_seconds 15.0, voice (use com a voz do mentor)}`.
- Ao acabar ou pular: `fala_mentor_dita(arte)` (grava o marco; 1 vez por arte na linhagem). Sem cena.

## 3. Prévia
Chaves só com 2ª arte: `plan_b` (a tática escolhida usa o plano B), `plan_b_art`, `plan_b_name`, `plan_b_line` ("PLANO B: MÃO RÁPIDA" quando `plan_b`, ou "ELE TRAVA OS DOIS JEITOS" quando `plan_b_both_locked`), `plan_b_both_locked`, `plan_b_tactics {tática: bool}` (trocar de tática sem recalcular). Com `plan_b` o `passive_name/line/state` e `art_fight_text` já são os da 2ª arte (o cartão leva o selo PLANO B); em `passive_tactics` cada tática traz o bloco do motor que valeria nela. Mostrar `plan_b_line` abaixo do "ATRAPALHA".
- Forçar: com o estado do item 1, `gs.arte_id="muay_thai"; gs.passiva_carreira=1; gs.segunda_arte="boxing"; gs._academia._atualizar_passiva()`, escada no Zé Bigorna/Jequitibá (adversário que trava o jeito principal) e atributos baixos (~0,6 a 0,9 da força dele, ver o teste: `_teste_previa_e_luta` procura a combinação). "ELE TRAVA OS DOIS JEITOS": qualquer 2ª arte contra o Soberano (`opp_nac_champ`) ou o Açougueiro (`gs.plano_b_info(adv).both_locked`).
- OBS-3 (texto do Açougueiro): `opp_passive_line` troca para `opp_passive_adv_acougueiro_line_open` quando o jogador luta de Finalização; nova chave `opp_passive_open_text` ("AJUDA: FINALIZAÇÃO. NO CHÃO ELE CEDE"). `opp_passive_hits` continua true por causa da guarda dele no 1º round. "PESA PELA METADE" saiu do texto.

## 4. Luta
`lutar()` / `luta_atual()` ganham, só quando o plano B lutou: `plan_b: true`, `plan_b_art`, `plan_b_banner` ("PLANO B!", letreiro de ≤ 1 s na entrada, não para o relógio). `passive`, `art_passive` (1), golpes e HUD são os da 2ª arte. `opp_passive.block_kind` agora só existe com trava ativa (sem sinal de trava na Finalização contra o Açougueiro).
Vitória: `concluir_luta()` devolve `plan_b: true` e `plan_b_win_line` ("VENCEU NO PLANO B"). Derrota: o motivo (`passive_note`) já é o da passiva do plano B.

## 5. Mural
Cada entrada de `mural().entries` ganha, só com o nó `lin_mentor` e só no mentor de cada arte (mais vitórias; empate = a mais recente): `teaches: true`, `teaches_text` ("ENSINA BOXE"). Sem o nó as chaves nem existem.

## 6. Região LINHAGEM (mapa)
Região `lineage` (trava `lineage` = 1º cinturão nacional: `permanent.national_belts = 1` força). Fechada: `arvore_mapa_info().regions` traz `open: false` e os nós `hidden` (a linha até `ctr_metro_8` também fica escondida). Nós: `lin_mentor` [18,3] 5.000, `lin_cruzado` [20,5] 8.000, `lin_escola` [20,1] 8.000, `lin_raizes` [22,3] 12.000 (os pontos são ajustáveis). Ícones pedidos ao Diretor de Arte: `skill_lineage_mentor|cross|school|roots`, `region_lineage`. Efeito `second_art`: selo "VALE NO PRÓXIMO DISCÍPULO"; `plan_b_bonus`: vale na hora.
Forçar: `gs.permanente["national_belts"] = 1`, `gs.permanente["legacy_total"] = 100000`.

## 7. Minigame
Nada de tela nova: o convite pode vir como o minigame da 2ª arte (`pads` / `medida` / `pegada`); o prêmio já usa o aparelho da principal.

## 8. Save
Continua v13. Opcionais: `career.second_art`, `career.fight.plan_b`, `permanent.last_second_art`, marco `second_art_<arte>_taught`.
