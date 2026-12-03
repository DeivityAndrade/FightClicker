# Fase 8b1 — Liga nacional: design

Designer de Jogo, 2026-11-27. Base: `fase8b-escopo.md` (§3.1, §5, critérios 1–6, 19, 20) com as decisões do Produtor (perguntas 1, 2,
4 e 5 pela recomendação do Diretor: divisão 8b1→8b4; o cinturão nacional fica com um **campeão nacional próprio** e o James preparado é a
**3ª luta**; nenhum prêmio de poder no Ringue; o Osmar só em balões). Padrão seguido: `fase8a1-design.md` (liga regional, passivas de
adversário, James Blindado) e `fase8a2-design.md` (centro).
Simulador: `tools/sim/fase8b1_sim.py` (roda em cima do `fase8a2_sim.py`; **só acrescenta**). Dados gravados: `data/league_national.json`
(novo). Casos exatos: `tests/data/fase8b1_casos.json` (192). **[ROT]** = nome ou texto provisório (Roteirista).

> **Remedido em 2026-12-03, com o P1d.** A medida de 2026-11-27 usava o robô da 8a2 (antes do Polimento 1). Agora o
> `fase8b1_sim.py` roda por padrão em cima do jogo de hoje (`SIM_BASE8B=p1d`: `polimento1d_sim` → `polimento1c_sim` →
> `polimento1_sim` → `ronda2a_sim`, importados depois dos remendos da liga), com o robô do P1d nos modos `fim_meio` (jogador ótimo,
> compra no meio) e `sala_p1c` (só abre a árvore na sala). `SIM_BASE8B=8a2` refaz a medida antiga. **O que mudou:** só o
> **campeão nacional**, de 1,95B/1,95B/3,5B (7,4B) para **2,4B/2,4B/4,4B (9,2B)**. Nacional 1, Nacional 2, James, dias, prêmios,
> travas e todos os textos do Roteirista ficam como estão. As seções marcadas "(remedido 2026-12-03, com o P1d)" trazem os números
> novos.

## 0. A ideia em uma frase
Quem vence o James regional (Cinturão do Vale) muda para o centro, e **do centro sai a liga nacional**: 4 lutas na arena nacional. Os 2
nacionais travam os 2 jeitos que a liga regional deixou livres (Contragolpista e Canela); o **James preparado** volta estudando o jeito com
que a escola o venceu da última vez; o **campeão nacional** "lê todo mundo" um pouco. Vencer o campeão dá o **cinturão nacional** e
"COMPLEXO DE ELITE LIBERADO".

| Ordem | id | Nome [ROT] | Perfil | F / A / R | Total | Passiva (id) | O que faz |
|---|---|---|---|---|---|---|---|
| 11 | `opp_nac_1` | Nacional 1 | RESISTENTE | 300M / 250M / 700M | 1,25B | `adv_cold_read` [ROT] | **Contragolpista**: o K.O. de contragolpe ×0,25 |
| 12 | `opp_nac_2` | Nacional 2 | FORTE | 900M / 500M / 1,2B | 2,6B | `adv_oak_leg` [ROT] | **Canela**: o chute rodado derruba ×0,25 |
| 13 | `opp_james_nac` | James Blindado (preparado) | RESISTENTE | 500M / 1,6B / 2,3B | 4,4B | `adv_blindado_study` | guarda do 1º round (×0,6) **+ a trava do jeito que ele estudou** |
| 14 | `opp_nac_champ` | Campeão nacional (Aurélio Soberano) | EQUILIBRADO | **2,4B / 2,4B / 4,4B** | **9,2B** | `adv_champion` [ROT] | **todos os 6 jeitos ×0,5** no golpe que decide |
Nomes do Roteirista (cc4b9e9): Nacional 1 = Teodoro Lince, Nacional 2 = Orlando Jequitibá, campeão = Aurélio Soberano.
Para comparar: James regional 560M; Apagão 2,5B. Ao chegar no centro o robô tem ~0,5B de atributos e, com o P1d, **as 3 artes crescem
parecido**: ~8B aos 20 min na 1ª campanha a 4/s, ~11B na 3ª (§8). **(remedido 2026-12-03, com o P1d:** campeão 7,4B → 9,2B; antes o
Jiu-jitsu crescia ~2,5× mais que as outras artes no centro, e isso acabou com o P1b/P1d.)

## 1. Como a liga abre
- A escada passa a ser `opponents.json` (6) + `league_regional.json` (4) + **`league_national.json` (4)**, nessa ordem. O índice só cresce:
  10 = Nacional 1, 13 = campeão, 14 = escada completa. Arquivo ausente = jogo da 8a2.
- Os nacionais têm `location: "center"` e `league: "national"`. **Não precisa de regra nova de abertura:** depois do James, o próximo
  adversário pede o centro, e o jogo já faz o resto (`estado_escada() == "move"`): o HUD mostra a mudança, o relógio da campanha **não
  conta** enquanto o jogador não muda (regra B3 da 5.3), e a data da 1ª luta nacional sai na chegada.
- **Some o "SEM LUTA NOVA POR ENQUANTO"** do centro (8a2): ele só aparecia porque a escada acabava no James. Agora o centro mostra
  `PRÓXIMA LUTA NACIONAL: {d} DIAS` [ROT] (chave `league_national_next`). "CAMPANHA COMPLETA" só volta depois do campeão.
- A janela de vitória do James ganha o convite (`league_national_invite_*` [ROT]), no lugar do `belt_regional_soon` quando a liga existe.
- **Fala do Osmar:** marco `national_league_opened` na 1ª chegada ao centro com a liga (1 vez na linhagem), 1 balão [ROT]. Save antigo
  parado no centro: ao carregar (padrão `liga_regional.ao_carregar`).
- **Dias de preparo** (regra da 5.3, contados da luta anterior; o nó `prep_days_bonus` e o `league_prep_days_bonus` da Ronda valem):
  Nacional 1 **16**, Nacional 2 **16**, James **18**, campeão **18** (8, 8, 9 e 9 min de sala; a liga cabe em ~34 min de centro).
- **Nada muda até a chegada ao centro:** tudo depende de o jogador ter passado do James. Perder um nacional encerra a carreira como hoje
  (Legado ×0,5); passar o posto no vermelho do dia também.
- **Convite do Osmar e AQUECIDO** seguem na liga nacional (o jogo já os corta só com a escada completa). A fama da Panfletagem continua
  limitada ao Kid (`indice_do_kid`), sem mudança.
- **Patrocínio (8a2):** vale nas vitórias nacionais como em qualquer vitória (+50% do prêmio base). Nenhum número novo.

## 2. Arena nacional
`league_national.json → fight_arena: "arena_nacional"`. A regra da 8a1 já cobre: `arena_da_luta(opp)` = a arena da liga do adversário.
Como agora há 2 ligas, `FightData` guarda a arena **por liga** (`ligas[id].fight_arena`), não uma só (`liga` vira lista; ver §11).
Direção (Diretor de Arte, mockup antes): degrau acima da regional — ginásio grande/estádio coberto, **telão** com o rosto dos lutadores,
**câmera de TV nacional** na lateral, luzes de cima em cruz, público em arquibancada alta (pode reaproveitar o público com paleta nova).
Nome [ROT] (`arena_nacional_name`).

## 3. As passivas dos nacionais (só dado; mesmo motor da 8a1)
Todas usam `locks` (multiplicador num campo da **sua** passiva, por tipo) e/ou `guard`, as duas contas que o motor já tem. **Nenhum
sorteio novo, nenhuma conta nova.** A prévia, o risco do HUD, o motivo e a luta usam a mesma função: a prévia continua honesta.

| Passiva | Campo | Valor | Efeito | Escapa quem |
|---|---|---|---|---|
| `adv_cold_read` (Nacional 1) | `locks.counter_punch.ko_per_charge`, `ko_cap` | ×0,25 / ×0,25 | o K.O. de contragolpe quase não sai; a carga e o contragolpe ainda batem | Mão rápida e as 4 de JJ/MT |
| `adv_oak_leg` (Nacional 2) | `locks.shin.spin_ko` | ×0,25 | o chute rodado quase não derruba; as marcas e o crítico ainda valem | Clinch e as 4 de Boxe/JJ |
| `adv_blindado_study` (James) | `guard` + `study[tipo]` | guarda 1 round ×0,6; trava do tipo estudado (§4) | — | quem **mudou de jeito** só pega a guarda |
| `adv_champion` (campeão) | `locks.<os 6>` | ×0,5 nos campos de K.O./queda/pegada/rodado/clinch de cada jeito (tabela abaixo) | todo jeito decide pior; ninguém fica sem saída | ninguém trava inteiro |

Travas do campeão (×0,5): `fast_hands {ko_per_streak, ko_cap}`, `counter_punch {ko_per_charge, ko_cap}`, `submission {sub_base, sub_cap}`,
`top_control {td_base, td_cap}`, `shin {spin_ko}`, `thai_clinch {clinch_base, clinch_cap}`.

**Por que estes jeitos:** a liga regional travou Mão rápida, Por cima e Clinch. A nacional trava os outros dois que ainda estavam livres de
uma arte para outra (Contragolpista e Canela). A **Finalização** fica sem trava de lutador nacional de propósito: era a mais lenta até o
Cinturão do Vale (8a1 §10.1). Cada jeito continua travado no máximo uma vez por um lutador fixo; o James e o campeão travam "de passagem".

### 3.1 Sinal na luta (só visual, o mesmo sorteio)
Os 3 sinais da 8a1 ficam. Os novos seguem a mesma regra exata ("sem a trava este `r_arte` teria dado certo, com ela não deu"), marcando
`opp_block` no evento:
| Trava | Quando marca | O que se vê [arte/ROT] |
|---|---|---|
| Contragolpe (Nac 1, campeão, James) | tentativa de K.O. de contragolpe com `ko_com ≤ r_arte < ko_sem` | ele recebe o contragolpe e não cai: "LEU O CONTRA" |
| Canela (Nac 2, campeão, James) | chute com a perna cheia e `spin_com ≤ r_arte < spin_sem` | o rodado acerta e ele fica de pé: "PERNA DE PAU" |
| Finalização (campeão, James) | tentativa de finalização com `sub_com ≤ r_arte < sub_sem` | ele escapa da chave: "SAIU DA CHAVE" |
| Queixo, base larga, ensaboado (campeão, James) | a regra da 8a1 | os sinais da 8a1 |
`*_sem` = o estado da passiva calculado sem `passiva_adv` (o motor já calcula duas vezes no preparo). Programador: 3 casos novos em
`_bloqueio`, só comparação, sem sorteio.

### 3.2 Prévia e motivo
`previa()` contra os nacionais traz as chaves da 8a1 (`opp_passive_id|name|line|hits|hits_text|icon`). O campeão sempre "atrapalha"
(`ATRAPALHA: {jeito} (METADE)` [ROT]). O motivo (`motivo.opp_note`) segue a 8a1: perdeu e `opp_blocks ≥ 1` (Nac 1, Nac 2, campeão) ou
sempre (James, pela guarda, como hoje). Textos `reason_opp_<id>` e `tip_opp_<id>` [ROT].

## 4. James preparado: ele estuda a escola
### 4.1 A regra (sem conta nova no motor)
- O jogo guarda, na linhagem, **o tipo da sua passiva** (`fast_hands`, `counter_punch`, `submission`, `top_control`, `shin`,
  `thai_clinch`) em **toda vitória da escola sobre o James** (regional ou nacional): `escola.rival.last_win_type` e
  `last_win_campaign`. Quando a vitória é de uma campanha nova, o valor anterior passa para `prev_win_type`.
- **Tipo estudado** = o jeito da última vitória da escola **numa campanha anterior**:
  `estudado = last_win_type se last_win_campaign < campanha atual; senão prev_win_type` ("" = nunca).
- A passiva efetiva dele na luta = `guard` + `locks: {estudado: study[estudado]}`. Com `estudado == ""` (a 1ª vez de toda linhagem, e
  save antigo sem o campo), ele usa **só a guarda** — a padrão, o Blindado da 8a1.
- `study` = a trava que já existe para aquele jeito: **Mão rápida** = queixo de ferro (×0), **Por cima** = base larga (×0,25), **Clinch** =
  ensaboado (×0,3 / solta ×2), **Contragolpista** = a do Nacional 1, **Canela** = a do Nacional 2. A única trava que só ele tem é a da
  **Finalização** (`sub_base` ×0,3, `sub_cap` ×0,3).
- É o mesmo caminho da 8a1 (`_passiva_ef(adv)` com `locks`): a passiva dele é montada **antes** da prévia, e prévia, risco, motivo e luta
  usam a mesma. **A prévia continua honesta por construção** (medida na §9.4).

**Por que "numa campanha anterior"** (e não a vitória sobre ele no regional, 15 min antes): o discípulo não troca de passiva no meio da
campanha (`passiva_carreira` é por carreira). Se o James estudasse a vitória da mesma campanha, ele travaria **sempre** o seu jeito e não
haveria escolha: viraria só um James mais forte. Assim, a escolha está no **próximo discípulo**: quem repete o jeito encontra o James pronto
para ele ("O BLINDADO ASSISTIU ÀS MINHAS LUTAS"); quem muda passa só pela guarda ("VOU MUDAR E PASSAR POR CIMA DELE"). Na 1ª campanha
nacional da linhagem ele ainda não estudou nada.

### 4.2 A prévia em 1 linha
| Situação | `opp_passive_hits` | `opp_passive_hits_text` [ROT] |
|---|---|---|
| Estudou o **seu** jeito | true | `ELE ESTUDOU O SEU {JEITO}` (ex.: "ELE ESTUDOU O SEU CONTRAGOLPE") |
| Estudou **outro** jeito | true (a guarda) | `ELE ESTUDOU O {JEITO}. VOCÊ MUDOU: SÓ A GUARDA` |
| Não estudou nada | true (a guarda) | `ATRAPALHA: TODOS NO 1º ROUND` (a da 8a1) |
`{JEITO}` = o nome do jeito (`passive_finish_*` / nome da passiva da 7b2). Chave nova na prévia: `opp_studied` (tipo, "" se nada).

### 4.3 Falas (caixa de diálogo, pulável; no máximo 1 antes e 1 depois por luta)
Ele **não** repete as falas do regional (risco do escopo §7). Grupos novos, escolhidos pelo `estudado` e pelo placar nacional:
| Momento | Quando | Grupos [ROT] |
|---|---|---|
| Antes | ao apertar LUTAR contra ele, 1 vez por campanha (`career.rival_spoke.before_nac`) | `rival_jn_intro_first` (estudado ""), `rival_jn_intro_studied` (estudou o seu), `rival_jn_intro_changed` (estudou outro) |
| Depois | fim da luta, 1 vez por campanha (`after_nac`) | `rival_jn_after_win_*` / `rival_jn_after_lose_*` × `first` (1ª luta nacional dele) / `many` |
Tom (escopo): continua arrogante, agora "levando a sério". O respeito é da 8b2 (não entra aqui).

## 5. O cinturão nacional
- **Cinturão nacional** = a escada passou do campeão (`national_belt: true` no dado). `cinturao_nacional()` = `indice_escada >
  índice(opp_nac_champ)` (não é salvo, como o regional).
- Tela de vitória: `belt_national_title` "CINTURÃO NACIONAL" [ROT], `belt_national_line` [ROT] e **"COMPLEXO DE ELITE LIBERADO"**
  (`belt_national_unlock`), com `belt_national_soon` "A MUDANÇA CHEGA NA PRÓXIMA VERSÃO" [ROT] (a mudança é da 8b2). Tela de fim da
  carreira: mostra os 3 cinturões; `summary.belts` conta os 3.
- Linhagem: `permanent.national_belts` (quantos) e `permanent.first_national_belt_campaign`. `escola.roster[].national_belt`. Marco
  `national_belt_first` (fala do Osmar 1 vez [ROT]).
- **Legado:** o pote continua `fama × 2 + 100 se cinturão amador`. Sem bônus pelo nacional. A fama nacional (600/700/800/1.000 = 3.100
  por campanha, antes dos nós) entra no pote normalmente; esse Legado sobra até a região ELITE da 8b2 (registrado, §9.6).
- **Honra:** a lista `per_win` repete o último valor (7): +7 por vitória nacional. Nada muda no hall.
- **Prêmios em dinheiro:** $45.000 / $60.000 / $80.000 / $120.000. Só compram LOJA no centro (não há mais mudança nesta fase).

## 6. Save (continua **v13**; só campos opcionais, sem migração)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `ladder_index` (já existe) | agora até 14 | 0..tamanho da escada. Save no centro com 10 (o "fim" da 8a2) abre com o Nacional 1 e **folga cheia** (`fight_day` −1 vira data nova, regra da 5.3) |
| `career` | `rival_spoke` (já existe) | ganha `before_nac`, `after_nac` (bool) | ausente = falso; zera em `_zerar_carreira` |
| `career.fight.result` | `opp_blocks` (já existe) | conta também os sinais novos | — |
| `escola.rival` (já existe) | `last_win_type`, `prev_win_type` (string, um dos 6 tipos ou ""), `last_win_campaign` (int ≥ 0), `nac_met`, `nac_school_wins` (int ≥ 0) | ausente = "" / 0; tipo desconhecido = "" (aviso); `last_win_campaign` > campanha atual = campanha atual. **Campos planos** (a foto apaga `rival` por regex sem chaves internas) |
| `permanent` | `national_belts`, `first_national_belt_campaign` | int ≥ 0 | ausente = 0 |
| `escola.roster[]` | `national_belt` | bool | só gravado quando verdadeiro |
| marcos | `national_league_opened`, `national_belt_first` | marcos novos | falas saem 1 vez |
- **Save antigo da 8a2 parado na academia depois do James** (sem mudar): abre com o MUDAR do centro e a liga esperando; o relógio não conta.
- A cópia do save do dono abre sem erro (ele não tem o Cinturão do Vale: nada aparece).
- `tools/refatoracao/foto.gd`: tira `national_belts`, `first_national_belt_campaign` (lista do `permanent`) e o `national_belt` do roster.
  Os campos novos do `rival` já saem com o `rival` inteiro.

## 7. Nada muda antes da chegada ao centro (critério 1)
- **Por construção:** os nacionais estão depois do James na escada, e nada da 8b1 é lido antes de `indice_escada ≥ 10`. O único dado lido
  antes é o `last_win_type` gravado na vitória sobre o James regional, que fica dentro de `escola.rival` (a foto já o apaga) e não mexe em
  número nenhum.
- **Simulador (`fase8b1_sim.py ident`):** o mesmo jogador com e sem a liga nacional, 11 jogadores × 6 combinações × 4 e 3/s, até 7
  campanhas: todas as campanhas antes da do 1º Cinturão do Vale **e** a do Vale até a vitória sobre o James são iguais (fim, vitórias,
  lutas, calendário, Legado, Honra, arte). Resultado na §9.7.
- **No jogo:** `foto.gd` igual à main com cada combinação até a vitória sobre o James; `qa_f8a1_ident.gd` passa com o
  `league_national.json` presente.

## 8. Números de referência (curva)
Robô padrão da 8a2 (calendário, Legado, hall, centro; antes da data só luta no VERDE, no dia luta no AMARELO e passa o posto no VERMELHO),
agora mudando para o centro **na hora** em que vence o James e seguindo o calendário nacional.
**(remedido 2026-12-03, com o P1d)** Robô do P1d (`fim_meio`), mudando para o centro na hora em que vence o James. Ao chegar no
centro (todas as combinações): ~0,5B de atributos. Crescimento medido (`sonda` com `SIM_SONDA_IMAX=6`, 12 jogadores × 13 campanhas,
mediana, F+A+R), na campanha do 1º Vale → 2 campanhas depois → 5+ depois:
| 4/s, minutos no centro | 0 | 8 | 15 | 20 | 30 |
|---|---|---|---|---|---|
| Boxe Mão rápida | 0,53B | 2,6 → 3,3 → 3,6B | 5,5 → 7,9 → 8,7B | 8,1 → 10,8 → 12,5B | 13,2 → 18,0 → 20,6B |
| Jiu-jitsu Por cima | 0,49B | 1,3 → 2,9 → 3,2B | 2,4 → 6,8 → 8,0B | 3,2 → 10,4 → 11,7B | 5,6 → 18,1 → 20,1B |
| Muay Thai Clinch | 0,49B | 1,3 → 3,0 → 3,7B | 2,6 → 7,1 → 9,5B | 3,5 → 10,7 → 13,6B | 6,3 → 18,6 → 22,9B |
| **3/s** Boxe Mão rápida | 0,54B | 1,9 → 2,6 → 3,1B | 3,6 → 5,5 → 7,1B | 5,0 → 8,0 → 10,5B | 9,1 → 13,0 → 17,7B |
- **As artes crescem igual no centro** (a 2 campanhas do Vale, 4/s, 20 min: 10,4–10,8B nas 3). O Jiu-jitsu deixou de crescer ~2,5× mais:
  é o D1 do P1b (bônus da equipe do JJ refeito) somado à equipe nova do P1d (Parceiro, reforços, Megafone, Metrônomo 6–8).
- **Dentro da campanha o robô cresce muito** (~×2,5 entre 10 e 20 min; ~×1,6 entre 20 e 30), **entre campanhas, pouco** (+30–40% a 4/s,
  +60–75% a 3/s, do Vale até 5 campanhas depois): a árvore do P1d ainda dá o que comprar, mas o grosso já vem na 1ª e 2ª campanha.
  Consequência para o campeão: o limiar vira um "degrau" — 20% mais forte já empurra 1 campanha; 50% mais forte mura o 3/s (§9.1).

## 9. Medidas (simulador)
**(remedido 2026-12-03, com o P1d)** Comandos (Python do Blender com `-I`, base `p1d`): `SIM_N8B=16 SIM_K8B=14 SIM_MODO8B=fim_meio
SIM_CACHE8B=... fase8b1_sim.py campanha` e o mesmo com `SIM_MODO8B=sala_p1c`; depois `trava saida honesta exportar` com o cache do
`fim_meio`; `ident` (`SIM_NI=11 SIM_K8B=8`); `teto` (`SIM_STUDY=own SIM_NF=12`) e `chefe` (`SIM_NC=11 SIM_KC=14`) (§10). As tabelas
abaixo são todas da base `p1d`; a medida de 2026-11-27 (robô da 8a2) fica citada só para comparar.
**Robô e o James:** o robô nunca troca de combinação. Então, da 2ª campanha nacional em diante, o James **sempre** estudou o jeito dele
(o pior caso: quem não muda). Na 1ª, só a guarda (16 de 16 linhagens em todas as linhas).

### 9.1 Como cheguei aos números
Medida de 2026-11-27 (robô da 8a2):
| Versão | Nac 1 / Nac 2 / James / campeão (total) | Dias | O que deu |
|---|---|---|---|
| 1ª | 1,6B / 3,2B / 5,2B / 11,5B | 16/16/18/22 | campeão **nunca** vencido por Boxe e Muay Thai; JJ em 0–1 campanha; tempo morto 11:48 |
| 2ª | 1,25B / 2,6B / 4,4B / 8,4B | 16/16/18/22 | Boxe 1, MT 2, JJ 0 campanhas depois do Vale (4/s); tempo morto 10:32–10:55 (passa de 10) |
| 3ª | idem / **8,0B** | **16/16/18/18** | tempo morto ≤ 9:47; mas MT 3/s quase murado (14 de 16 nunca; melhor tática no treino mediano 8–37% para MT e Contragolpista) |
| final de 11-27 | 1,25B / 2,6B / 4,4B / 7,4B | 16/16/18/18 | 4/s: 204–303 min (48%); 3/s: 235–396 min (69%); JJ 0 campanhas, MT 2–4 |

**Remedição de 2026-12-03 (robô do P1d; só o campeão muda; mediana por linha, `fim_meio` salvo indicação):**
| Campeão (total) | Jogadores | Campanhas do 1º Vale ao 1º nacional (med, 4/s; 3/s) | Diferença entre as 6 (4/s; 3/s) | Tempo morto no centro | O que deu |
|---|---|---|---|---|---|
| 7,4B (o de 11-27) | 16 | **1–3; 0–1** (10 de 12 linhas em 0–1) | 20%; 17% (`sala_p1c` 12%; 16%) | p90 ≤ 7:29 | equilíbrio quase cumprido, mas a liga **acaba na mesma campanha do Vale ou na seguinte**: meio do jogo comprimido (o alerta do Diretor no P1d) |
| 8,9B (×1,2) | 12 | 1–3; 1–3 | 24%; 26% | p90 ≤ 8:50 | quase todas em 2 |
| **9,2B (final)** | 16 | **1–3; 2–3** (`sala_p1c` 1–2; 1–3) | **28%; 17%** (`sala_p1c` **16%; 14%**) | p90 ≤ 8:50 (máx. 9:47) | tabelas abaixo |
| 9,6B (×1,3) | 12 | 1–3; 2–4 | 27%; 18% | p90 ≤ 9:05 (máx. 10:43) | JJ Finalização 3/s: 3 de 12 nunca |
| 11,1B (×1,5) | 12 | 2–5; 4–6 | 27%; 30% | p90 até **10:14** (falha) | 3/s: 2–4 de 12 nunca por linha |
| 14,8B (×2) | 12 | 5–nunca; nunca | — | p90 até 10:56 (falha) | mura: 3/s 9–12 de 12 nunca |
O degrau do §8 explica a escolha: o campeão é vencido perto da data dele (~20–25 min de centro), e entre campanhas o robô cresce pouco.
**9,2B** é o mais forte que põe a mediana em **2** sem passar do tempo morto e sem murar ninguém (o pior "nunca em 14" é 3 de 16).

### 9.2 Ritmo e equilíbrio (critério 5; `campanha`) (remedido 2026-12-03, com o P1d)
Modo `fim_meio`, 16 jogadores × 14 campanhas por linha. "Prévia" = a mostrada na luta contra o campeão (mediana).
| Combinação | cps | 1º Vale (campanha) | **1º cinturão nacional: mediana** / média / p90 | **Campanhas do 1º Vale ao 1º nacional** (med; p90; distribuição 0/1/2/3/4/5/6+) | Nunca em 14 | Prévia (campeão) | Fins no centro (os 3 mais comuns) |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 4 | 6 | **199:09** / 202:33 / 242:18 | **2**; 6; 3/3/7/1/0/0/1 | 1 | 90% | campeão 79, perdeu p/ Nac 2 10, Nac 1 9 |
| Boxe Contragolpista | 4 | 5 | **224:53** / 229:16 / 301:54 | **2**; 4; 3/2/5/3/2/0/1 | 0 | 90% | campeão 62, perdeu p/ campeão 17, Nac 1 11 |
| JJ Finalização | 4 | 7 | **239:54** / 239:22 / 296:31 | **1**; 5; 3/6/4/1/0/2/0 | 0 | 91% | campeão 40, perdeu p/ James 8, Nac 2 7 |
| JJ Por cima | 4 | 5 | **238:45** / 232:10 / 292:35 | **2**; 5; 2/3/5/4/0/2/0 | 0 | 90% | campeão 62, perdeu p/ James 10, campeão 8 |
| MT Canela | 4 | 6 | **188:06** / 209:34 / 269:47 | **3**; 5; 2/4/2/3/3/1/0 | 1 | 91% | campeão 61, perdeu p/ Nac 2 11, James 11 |
| MT Clinch | 4 | 4 | **201:42** / 207:47 / 253:32 | **2**; 3; 2/5/6/2/0/0/1 | 0 | 90% | campeão 58, passou no campeão 10, Nac 2 9 |
| Boxe Mão rápida | 3 | 6 | **255:45** / 247:03 / 297:08 | **2**; 4; 3/5/5/1/1/0/1 | 0 | 90% | campeão 76, Nac 2 8, passou no campeão 7 |
| Boxe Contragolpista | 3 | 5 | **295:08** / 280:05 / 321:42 | **3**; 8; 0/3/5/2/2/1/2 | 1 | 90% | campeão 50, perdeu p/ campeão 15, passou 11 |
| JJ Finalização | 3 | 7 | **253:04** / 253:36 / 296:33 | **2**; nunca; 3/3/4/0/1/0/2 | 3 | 91% | campeão 44, Nac 2 9, campeão 9 |
| JJ Por cima | 3 | 8 | **265:17** / 266:41 / 301:52 | **2**; 5; 0/7/3/4/0/1/0 | 1 | 90% | campeão 48, passou 10, campeão 9 |
| MT Canela | 3 | 7 | **275:06** / 260:34 / 344:04 | **2**; nunca; 3/2/6/0/0/1/2 | 2 | 90% | campeão 45, James 8, Nac 1 7 |
| MT Clinch | 3 | 8 | **268:38** / 269:31 / 330:44 | **2**; 5; 3/5/1/3/2/1/1 | 0 | 90% | campeão 51, passou 9, Nac 2 8 |
| **Diferença entre as 6** | | | **4/s: 188–240 (28%) · 3/s: 253–295 (17%)** | **4/s: 1 a 3 · 3/s: 2 a 3** | | | |
**Modo `sala_p1c`** (o jogador que só abre a árvore na sala; 16 × 14): 1º nacional **4/s 200–231 min (16%)**, **3/s 255–289 min (14%)**;
campanhas do 1º Vale ao 1º nacional (med) 4/s 2/1/1/2/2/2 e 3/s 1/3/2/2/1/2 (mesma ordem da tabela); "nunca em 14": 0–1 por linha.
- **Campanhas depois do 1º Vale (meta 2–4): cumprida na mediana geral (2)**; 10 de 12 linhas do `fim_meio` em 2–3; JJ Finalização 4/s
  dá 1. No `sala_p1c` metade das linhas dá 1 (o jogador da sala compra menos nó no meio e vence o Vale mais tarde, perto do campeão).
- **Equilíbrio (meta ≤ 15%): quase.** `sala_p1c` 16% / 14%; `fim_meio` 28% / 17%. A 4/s `fim_meio` a ponta rápida é o MT Canela
  (188 min, que já vence o Vale cedo e com dispersão grande: 184–217 min entre as rodadas de 12–16 jogadores); sem ele as outras 5 ficam a
  20%. **Já não é o Jiu-jitsu** que leva antes: ele agora é o mais lento a 4/s (JJ Finalização 240 min). Ver D1.
- **1º James e Apagão do robô de hoje** (com a liga): 1º Kid na campanha 2 (JJ Por cima 3/s: 5), 1º James na **4ª–8ª**, Apagão abre na
  **7ª–8ª** e é vencido na **7ª–8ª** em todas as linhas e nos 2 modos.
- **Quando cada luta vira vencível** (1ª campanha, contada a partir da do 1º Vale = 1, em que a prévia deu ≥ 50%; mediana): Nacional 1,
  Nacional 2 e James = **1** em todas as linhas. Campeão: **2–3** (MT Canela 4/s: 4). O robô chega no campeão aos **19–25 min** de centro.
- **Onde cada um empaca:** no **campeão** (perde ou passa o posto 10–26 vezes por linha); o Contragolpista é quem mais perde para ele
  (15–17), o JJ Finalização e o MT empacam um pouco no James estudado (8–11).

### 9.3 Nunca imbatível (critério 4; `saida`) (remedido 2026-12-03, com o P1d)
Treino de referência = mediana dos atributos que os robôs daquela combinação tinham **ao lutar** com aquele adversário (quem passou o posto
fica fora, como na 8a1). James com o **seu** jeito estudado. Melhor tática (e, entre parênteses, no treino mediano de todos os robôs):
| | Mão rápida | Contragolpista | Finalização | Por cima | Canela | Clinch |
|---|---|---|---|---|---|---|
| Nacional 1 | 94% A (90%) | 91% A (65%) | 90% A (76%) | 86% A (97%) | 90% A (84%) | 80% D (66%) |
| Nacional 2 | 91% A (78%) | 90% C (66%) | 88% A (72%) | 86% A (90%) | 86% A (72%) | 74% D (67%) |
| James preparado | 93% A (52%) | 92% A (66%) | 91% A (88%) | 92% A (82%) | 92% A (78%) | 90% A (52%) |
| Campeão | 90% A (68%) | 90% A (55%) | 88% A (44%) | 90% A (68%) | 89% A (76%) | 81% A (42%) |
**Todas ≥ 74%** no treino de quem luta com ele (meta ≥ 50%). Entre parênteses (o treino mediano de **todas** as combinações juntas, que
não é o critério), o campeão fica abaixo de 50% para JJ Finalização (44%) e MT Clinch (42%): eles chegam nele com mais treino que a
mediana geral, porque as travas ×0,5 da finalização e do clinch pesam mais neles. Registrado; não muda o critério.

### 9.4 Quanto cada passiva tira (`trava`, no treino mediano × 0,85, melhor tática com / sem) (remedido 2026-12-03, com o P1d)
| Adversário | Mão rápida | Contragolpista | Finalização | Por cima | Canela | Clinch |
|---|---|---|---|---|---|---|
| Nacional 1 (contragolpe) | 0 | **−7** | 0 | 0 | 0 | 0 |
| Nacional 2 (rodado) | 0 | 0 | 0 | 0 | **−12** | 0 |
| James: **estudou o seu** / só a guarda / sem passiva | 13 / 22 / 55% (**−42**) | 24 / 30 / 45% (**−21**) | 36 / 56 / 70% (**−34**) | 32 / 53 / 70% (**−38**) | 40 / 46 / 57% (**−17**) | 22 / 65 / 78% (**−56**) |
| Campeão (todos ×0,5) | −6 | −3 | −11 | −23 | −8 | −17 |
- Igual à medida de 11-27 na forma: os 2 nacionais tiram pouco (−7, −12), o James estudado é o degrau que se sente (−17 a −56), e quem
  **mudou de jeito** ganha **6–43 pontos** de volta (coluna "só a guarda"). O campeão tira um pouco de todos (−3 a −23).

### 9.5 Prévia honesta (critério 4; `honesta`, 1.000 lutas por adversário e combinação, atributos reais × 0,6..1,4, tática sorteada) (remedido 2026-12-03, com o P1d)
| Adversário | Mostrada (média das 6) | Real | Diferença | Pior combinação |
|---|---|---|---|---|
| Nacional 1 | 59,1% | 59,0% | −0,0 | Mão rápida +1,2 |
| Nacional 2 | 59,8% | 60,3% | +0,5 | Contragolpista +2,6 |
| James preparado (estudou o seu jeito) | 57,5% | 57,1% | −0,4 | Contragolpista +1,6 |
| Campeão | 55,8% | 56,4% | +0,6 | Contragolpista +2,0 |
**Pior combinação isolada: 2,6 pontos** (meta ±5). Tela **8,0–19,0 s** em todas.

### 9.6 Metas de pé (remedido 2026-12-03, com o P1d)
| Meta | Medido (`fim_meio`; `sala_p1c`) |
|---|---|
| Tempo morto no centro ≤ 10 min | p90 **6:23–8:50** (máximo 9:47, Boxe Contragolpista 3/s); antes do centro p90 4:15–6:38 |
| Luta 8–20 s | 8,0–19,0 s |
| 1 clique ≥ 25% da renda/s no cinturão nacional | **67–194%** (mediana; JJ 67%, Boxe 152%, MT 190–194%), mínimo 65% |
| Tempo no centro por campanha | mediana 13–20 min; p90 ≤ 26:33 |
| Legado por campanha com a liga (mediana, campanhas depois do 1º nacional) | ~4–36 mil (sem destino até a região ELITE da 8b2) |
| 1ª carreira, cinturão amador, Kid, Cinturão do Vale | iguais (§9.7) |

### 9.7 Nada muda até a chegada ao centro (`ident`) (remedido 2026-12-03, com o P1d)
Sem e com a liga nacional, robô do P1d (`fim_meio`), 11 jogadores × 6 combinações × 4 e 3/s (até a campanha 8): **132 de 132 jogadores
iguais**, **4.975 lutas comparadas** (todas as campanhas antes da do 1º Vale e, nela, todas as lutas até a vitória sobre o James,
inclusive). Depois da chegada ao centro quase todas as campanhas mudam (é a liga agindo). (Medida de 11-27, robô da 8a2: 132 de 132,
5.412 lutas.)

## 10. Pendências da 2a2 que entram aqui
### 10.1 `ronda2a_sim.py chefe` refeito, com a liga nacional (D6 da 2a1; "Fica para depois" da 2a2) (remedido 2026-12-03, com o P1d)
Rodado por `fase8b1_sim.py chefe` na base `p1d` (a Ronda, o P1d e o limiar do Apagão do P1d — 1 cinturão regional e lenda ≥ 100 — em cima
da liga nacional), Apagão dos dados (420M/840M/1,24B), 11 jogadores × 14 campanhas por linha, robô médio na Ronda, briga com ≥ 50%,
modo `fim` do P1c (o do `ronda2a_sim`). Para separar o efeito do campeão novo, a mesma corrida com o campeão antigo (7,4B):
| Medida (132 linhagens) | 8b1 de 11-27 (robô 8a2) | **hoje, campeão 9,2B** | hoje, campeão 7,4B |
|---|---|---|---|
| Chefe abre (campanha, mediana; p25–p75) | 8 (7–10) | **8 (7–9)** | 8 (7–9) |
| 1ª vitória (campanha) | 8 (7–10) | **8 (7–9)** | 8 (7–9) |
| Noites abertas até vencer (mediana; p25–p75) | 2 (1–3) | **2 (1–5)** | 2 (1–5) |
| Vence na 1ª noite aberta (meta ≤ 35%) | 32% | **40%** | 37% |
| Linha mais lenta (1ª vitória, mediana; meta ≤ 11) | 9 | **8** | 9 |
| Nunca até a 14ª (meta ≤ 10%) | 0% | **1%** (131 de 132) | 1% |
| Desafio "ANTES DO APAGÃO" por tentativa (meta ≤ 20%) | 14% | **14%** (663 tentativas) | 13% |
| Raro feito até a 14ª | 95 de 132 | 96 de 132 | 79 de 132 |
Nos modos do P1c com a liga (`campanha`, §9.2): Apagão abre na **7ª–8ª** e é vencido na **7ª–8ª** em todas as linhas.
- **Cumpre:** abre e é vencido na 8 (a condição do Diretor no P1d: mediana ≥ 8), linha mais lenta 8, nunca 1%, desafio 14%.
- **Fora: "vence na 1ª noite aberta" 40% (meta ≤ 35%).** Com o campeão antigo dá 37%: o grosso (32% → 37%) vem do P1d (o discípulo
  chega mais forte às noites), e o campeão mais forte põe mais 3 pontos (fica mais tempo no centro, mais noites com o vulto forte).
  **Não mexo na liga por isso** (ela não é a alavanca). Alavanca registrada, na ordem: (1) aceitar, como a 2a2 aceitou o (a); (2) o limiar
  do Apagão (`legend_min` 100 → ~110, dado da Ronda 2a), medindo de novo abre/1ª vitória ≥ 8. Ver D8.
A **noite animada cronometrada** (≤ ~60 s) é do QA, no jogo (não há como medir no Python).

### 10.2 Teto de 10% com tudo junto (`ronda2a_sim.py teto`, critério 6) (remedido 2026-12-03, com o P1d)
Rodado por `fase8b1_sim.py teto` na base `p1d` (o mesmo `_forca_um` da 2a2, com tudo do P1d — nós novos, loja, equipe, Metrônomo 6–8 —
até o campeão nacional, mudança para o centro na vitória sobre o James e o James estudando o jeito da combinação, `SIM_STUDY=own`),
12 jogadores, variantes `so_regiao` e `tudo_max` (+20%), CENTRO cheio e vazio (pior dos dois), 6 combinações × 4 e 3/s:
| Combinação | 4/s `so_regiao` / `tudo_max` | 3/s `so_regiao` / `tudo_max` |
|---|---|---|
| Boxe Mão rápida | 4,7 / 6,4% | 5,6 / 6,5% |
| Boxe Contragolpista | 3,8 / 4,9% | 8,8 / 8,8% |
| JJ Finalização | 5,7 / 7,1% | 7,7 / 9,5% (campeão) |
| JJ Por cima | 7,3 / 7,7% | 6,0 / **9,9%** (campeão) |
| MT Canela | 10,4 / 10,4% (Muralha) → **9,5 / 9,5%** com 24 | 10,2 / 10,2% (Muralha) → **9,7 / 9,7%** com 24 |
| MT Clinch | 5,8 / 5,8% | 6,8 / 7,2% |
- **Pior trecho nacional: 9,9% ≤ 10%** (JJ Por cima 3/s, CENTRO vazio, `tudo_max`, no campeão). Os outros trechos nacionais ficam em 2–9,5%.
- **Pior trecho de todos: o Muralha do MT Canela** (1ª luta, CENTRO vazio), 10,2–10,4% com 12 jogadores e **9,5% / 9,7% com 24** — o
  mesmo 9,7% que o P1d mediu ali. É um trecho de antes do James (igual com e sem a liga, §9.7): ruído de 12 jogadores, não a 8b1.
- **A liga nacional não abre margem nova:** não traz nó, região nem gerador. O campeão mais forte (9,2B) só alonga o último trecho; o
  ganho relativo fica igual. A margem segue curta (9,7–9,9%): se a 8b2 (região ELITE, gerador novo) passar de 10%, a regra da 2a vale —
  encolhe primeiro o ×1,2 da equipe do `cat_thanks`.
(Medida de 11-27, robô da 8a2: pior 9,4%, pior nacional 9,2%.)

## 11. Contrato de dados
### 11.1 `data/league_national.json` (gravado)
| Campo | Onde | O que é |
|---|---|---|
| `id`, `after`, `location`, `fight_arena` | topo | liga `national`, abre depois de `opp_james`, luta do `center`, arena `arena_nacional` |
| `opponents[]` | lista | mesmos campos de `league_regional.json → opponents` + `national_belt` (só o campeão) e `rival: "james"` (só o James preparado) |
| `passive.locks` / `passive.guard` | adversário | as regras da 8a1 (tipos válidos = os 6; mult 0–5; guard rounds 1–3, taken_mult 0–1) |
| `passive.study` | só o James | `{tipo: {campo: mult}}`, mesma validação de `locks`. Na luta: `locks = {estudado: study[estudado]}` |
Validação (`FightData`): arquivo ausente = sem liga nacional. `_ler_liga` passa a aceitar **várias ligas** (uma por arquivo, na ordem
regional → nacional), cada uma com a sua `fight_arena`. O "Kid" continua sendo o último adversário sem `league`.
### 11.2 O que generaliza no código (Programador)
- `_e_james(opp)` hoje é `regional_belt`; passa a ser `regional_belt` **ou** `rival == "james"`. As falas do regional e do nacional são
  grupos diferentes (§4.3). `registrar_luta` grava também `last_win_type`/`prev_win_type`/`last_win_campaign` e o placar `nac_*`.
- `cinturao_nacional()`, `indice_cinturao_nacional()`, `ao_vencer` com `national_belt` / `first_national_belt` no resumo da vitória.
- `estado_mudanca()` depois do James: o botão MUDAR do centro já aparece (requisito `regional_belt`); nada novo.
### 11.3 Chaves de texto novas (`ui_texts.json` / `dialogos.json`; todas **[ROT]**)
- Nomes e falas: `opp_nac_1`, `opp_nac_2`, `opp_nac_champ` → `name`, apelido (`description`), `entry`, `wins_line`, `loses_line`; a
  `description`/`entry`/linhas do `opp_james_nac` (diferentes das do regional).
- Liga e arena: `league_national_next`, `league_national_invite_title`, `league_national_invite_line`, `arena_nacional_name`.
- Passivas: `opp_passive_adv_cold_read_name|line`, `opp_passive_adv_oak_leg_name|line`, `opp_passive_adv_champion_name|line`,
  `opp_passive_adv_blindado_study_name|line`, `opp_passive_studied` ("ELE ESTUDOU O SEU {jeito}"), `opp_passive_studied_other`,
  `opp_passive_half` ("ATRAPALHA: {jeito} (METADE)").
- Sinais: `fight_opp_block_counter` ("LEU O CONTRA"), `fight_opp_block_spin` ("PERNA DE PAU"), `fight_opp_block_sub` ("SAIU DA CHAVE").
- Motivo: `reason_opp_<id>`, `tip_opp_<id>` para os 4.
- Cinturão: `belt_national_title`, `belt_national_line`, `belt_national_unlock` (**"COMPLEXO DE ELITE LIBERADO"**), `belt_national_soon`,
  `belt_national_lost`, `belt_national_label`.
- Falas: `rival_jn_intro_first_1..2`, `rival_jn_intro_studied_1..2`, `rival_jn_intro_changed_1..2`, `rival_jn_after_win_first_1`,
  `rival_jn_after_win_many_1`, `rival_jn_after_lose_first_1`, `rival_jn_after_lose_many_1`; Osmar `cl_liga_nacional` e
  `cl_cinturao_nacional`.
- **Originalidade:** os nomes dos 2 nacionais e do campeão são novos (não reaproveitar Capivarão, Rei Calota nem Roçador, que estão
  guardados para o Ringue), e nada de nomes de lutadores reais ou de outras obras.

## 12. Critérios de aceite da 8b1
1. **Nada muda antes:** com cada uma das 6 combinações (e sem arte), `foto.gd` igual à da main até a vitória sobre o James; `fase8b1_sim.py
   ident` com 100% dos jogadores iguais; `qa_f8a1_ident.gd` passa com o `league_national.json`.
2. **A liga abre:** depois do James, o HUD pede a mudança e o relógio não anda; ao chegar no centro aparece `PRÓXIMA LUTA NACIONAL: 16
   DIAS` (16 dias; mais os nós). "SEM LUTA NOVA" não aparece; "CAMPANHA COMPLETA" só depois do campeão. Save antigo no centro com
   `ladder_index` 10 abre com a folga cheia.
3. **James estudou:** com `last_win_type` de campanha anterior igual ao seu tipo, a prévia diz "ELE ESTUDOU O SEU {JEITO}" e a chance bate
   com a de `tests/data/fase8b1_casos.json` (`studied`); com outro tipo, só a guarda e a linha "VOCÊ MUDOU"; sem vitória anterior, só a
   guarda. Vitória na mesma campanha não muda o estudo daquela campanha.
4. **Nunca imbatível e honesto:** para cada nacional e cada combinação, a melhor tática tem ≥ 50% no treino mediano de quem luta com ele
   (§9.3); em 1.000 lutas por adversário e combinação, a vitória real fica a ±5 pontos da prévia (§9.4).
5. **Ritmo:** tempo morto no centro p90 ≤ 10 min; lutas 8–20 s; 1 clique ≥ 25% da renda/s no cinturão nacional; campanhas do 1º Vale ao
   1º nacional e diferença entre as 6 combinações como na §9.2 (ver a decisão D1).
6. **Casos exatos:** `tests/data/fase8b1_casos.json` (sem arte + 6 combinações × 4 nacionais, James com e sem estudo): `draws`, eventos, fim,
   `chance_200` iguais no Godot; os casos 7a1/7b1/7b2/8a1/8a2/Ronda continuam passando.
7. **Cinturão:** vencer o campeão mostra "CINTURÃO NACIONAL" e "COMPLEXO DE ELITE LIBERADO"; `permanent.national_belts` +1,
   `first_national_belt_campaign` na 1ª vez, `summary.belts` conta 3, roster com `national_belt`.
8. **Sinais:** contra os nacionais, os sinais da §3.1 aparecem só quando a trava segurou (mesmo sorteio), e o ícone da passiva dele fica ao
   lado da vida.
9. **Pendências:** BUG-2 do Dossiê fechado; `ronda2a_sim.py chefe` refeito com a liga (§10.1) e 1 noite animada cronometrada (≤ ~60 s,
   QA); `teto` ≤ 10% com a liga (§10.2).
10. `tools/run_tests.ps1` verde (save de teste, `--position 1950,40`, um Godot por vez, `--headless` sempre que der); `ui_audit --estrito`
    com 0 problemas nos estados novos (HUD da data nacional, prévia dos 4 com a linha da passiva e as 3 versões do James, arena nacional,
    sinais novos, vitória com o cinturão nacional, fim de carreira com 3 cinturões) e o placar de `ignore` ≤ 15.

### 12.1 Placar (remedido 2026-12-03, com o P1d)
| Critério | Meta | Medido | |
|---|---|---|---|
| 1 Nada muda antes (`ident`) | 100% iguais | 132 de 132, 4.975 lutas | ok |
| 4 Nunca imbatível (`saida`) | ≥ 50% | ≥ 74% (todas as 24 células) | ok |
| 4 Prévia honesta (`honesta`) | ±5 pontos | pior 2,6 | ok |
| 5 Campanhas do 1º Vale ao 1º nacional (`campanha`) | 2–4 (mediana) | **2** geral; linhas 1–3 (`fim_meio`), 1–3 (`sala_p1c`) | ok na mediana; JJ Finalização 4/s e metade do `sala_p1c` em 1 |
| 5 Diferença entre as 6 | ≤ 15% | `fim_meio` **28% / 17%**; `sala_p1c` **16% / 14%** | quase (D1) |
| 5 Tempo morto no centro | p90 ≤ 10 min | p90 ≤ 8:50 (máx. 9:47) | ok |
| 5 Luta | 8–20 s | 8,0–19,0 s | ok |
| 5 1 clique / renda no fim | ≥ 25% | 67–194% (mín. 65%) | ok |
| 6 Casos exatos | gravados | 192 (só os 39 do campeão mudaram) | ok |
| 9 Teto | ≤ 10% | 9,9% (nacional); 9,7% (Muralha, 24 jogadores) | ok, margem curta |
| 9 Chefe com a liga | abre/vence ≥ 8; 1ª noite ≤ 35%; nunca ≤ 10% | 8 / 8; **40%**; 1% | 1ª noite fora (D9) |

## 13. Quem faz o quê
### Programador
1. `FightData`: várias ligas (§11.1), `national_belt`, `rival`, `passive.study`; `arena_da_luta` por liga.
2. Estado (módulo novo sugerido `scripts/estado/liga_nacional.gd`, repasses em GameState, mapa atualizado): `cinturao_nacional()`, data e
   HUD, marcos e falas do Osmar, `ao_carregar` para save antigo; o estudo do James (§4.1) montado antes da prévia; falas do James nacional
   (§4.3, `rival_spoke.before_nac/after_nac`); campos de linhagem (§5).
3. `scripts/luta.gd`: só os 3 casos novos de `_bloqueio` (§3.1). **Nenhuma conta nova.** Referência: `tools/sim/fase8b1_sim.py` (a passiva
   do James = `PV[estudado]`).
4. Save §6 e foto §6. Prévia (`opp_studied`, textos da §4.2) e motivo.
5. Testes (APPDATA temporário, save de teste): (a) foto igual até o James; (b) casos `fase8b1_casos.json`; (c) estudo: 3 saves (sem
   vitória, vitória de campanha anterior com o mesmo tipo, com outro tipo) e 1 com vitória na mesma campanha; (d) save antigo no centro
   com índice 10 e na academia depois do James; (e) a escada termina no campeão; (f) cinturão nacional e campos.
### UI/UX
Primeira tarefa: **BUG-2 do Dossiê** (texto do bandido aberto e não vencido). Depois: HUD da data nacional, prévia (linha da passiva dos
4, as 3 linhas do James), sinais novos, ícones, vitória e fim de carreira com o cinturão nacional, cartaz/convite da liga no centro.
`alinhamento-ui` até 0 problemas.
### Roteirista
Chaves da §11.3: nomes, apelidos e falas dos 2 nacionais e do campeão (originais), James preparado (arrogante, "levando a sério"), Osmar
(2 balões), arena, cinturão. Rascunho em `docs/fases/fase8b1-textos.md`.
### Diretor de Arte
Arena nacional (mockup antes), cinturão nacional, cartaz da liga no centro, 3 ícones de passiva novos (podem sair por código).
### Artista de Personagens
Os 2 nacionais e o campeão no rig comum com 1 pose de assinatura cada (Nac 1: lê o contragolpe e sorri; Nac 2: rodado na canela e ele
nem se mexe; campeão: postura de quem já viu tudo). O campeão pode ter acabamento de "folha completa" se o custo couber (corte do
escopo §7: pose vira quadro parado). James reaproveitado, com um detalhe novo (caderno/fita de vídeo na entrada, "estudou").
### QA
Critérios 1–10. Rodar `fase8b1_sim.py ident campanha trava saida honesta` e o `teto`/`chefe` da §10. Cronometrar 1 noite animada.

## Decisões do Designer (revisar com o dono) (remedido 2026-12-03, com o P1d)
| # | Decisão | Por quê | Alternativa |
|---|---|---|---|
| D1 | **Reavaliada: o problema de 11-27 acabou.** Antes o Jiu-jitsu levava o cinturão nacional na mesma campanha do Vale e as 6 ficavam a 48% / 69%. Com o P1d **as artes crescem igual no centro** (§8), o JJ deixou de liderar (agora é o mais lento a 4/s) e a diferença caiu para **28% / 17%** (`fim_meio`) e **16% / 14%** (`sala_p1c`). **Aceitar** o resto, que fica fora dos 15% só no `fim_meio` a 4/s | a sobra vem de quando cada linha vence o Vale (campanha 4–8, antes da 8b1) e do MT Canela 4/s, que é a linha de maior dispersão (184–217 min entre as rodadas de 12–16 jogadores). O P1d mexeu no centro **a favor**: Metrônomo 6–8, Parceiro, reforços e Megafone valem para todas as artes | campeão de volta em 7,4B: 20% / 17% (`sala_p1c` 12% / 16%), mas a liga acaba 0–1 campanha depois do Vale (D8) |
| D2 | **Mantida.** O James estuda o jeito da última vitória **numa campanha anterior** | a passiva do discípulo não muda no meio da campanha; a escolha fica com o próximo discípulo. Medido de novo: quem repete o jeito perde 17–56 pontos; quem muda ganha 6–43 de volta | estudar a vitória da mesma campanha (sempre o seu jeito) |
| D3 | **Mantida.** As travas que o James estuda são as que já existem; só a da Finalização é nova (×0,3) | o jogador reconhece cada trava | travas próprias do James |
| D4 | **Mantida.** Os 2 nacionais travam Contragolpista e Canela | tiram pouco (−7, −12) e o sinal na tela é o que faz aparecer; a Finalização deixou de ser a mais lenta no Vale, mas o JJ Finalização é o mais lento a 4/s agora: não ganha trava nova | trocar o Nacional 2 para a Finalização (pioraria o JJ Finalização) |
| D5 | **Mantida.** O campeão trava todos os jeitos ×0,5 | justo com as 6 (−3 a −23); a melhor tática fica ≥ 81% no treino de quem luta com ele | guarda de 2 rounds |
| D6 | **Mantida.** Prêmios $45/60/80/120 mil e fama 600/700/800/1.000; sem bônus de Legado | o Legado já sobra (~4–36 mil por campanha depois do 1º nacional) até a ELITE da 8b2 | bônus de Legado pelo cinturão |
| D7 | **Mantida.** Dias 16/16/18/18 | tempo morto no centro p90 ≤ 8:50 (máximo 9:47) mesmo com o campeão mais forte | mais dias (mais espera) |
| D8 | **Nova: campeão 7,4B → 9,2B** (2,4B / 2,4B / 4,4B; só força, nada de texto) | com o P1d e o campeão antigo, o cinturão nacional vinha **0–1 campanha** depois do Vale (meta 2–4): era o "meio do jogo comprimido" que o Diretor pediu para vigiar. 9,2B põe a mediana em **2** (10 de 12 linhas do `fim_meio` em 2–3) sem passar do tempo morto e sem murar ninguém. 9,6B já deixa 3 de 12 JJ Finalização 3/s sem cinturão; 11,1B passa do tempo morto; 14,8B mura o 3/s | 8,9B (×1,2): mediana entre 1 e 2; 7,4B: equilíbrio melhor, liga curta |
| D9 | **Nova (pendência, não é da liga):** o Apagão é vencido **na 1ª noite aberta em 40%** (meta ≤ 35%; com o campeão antigo, 37%) | o grosso vem do P1d (discípulo mais forte nas noites); abre e é vencido na 8 como o Diretor pediu, linha mais lenta 8, nunca 1% | (1) aceitar, como a 2a2 aceitou o (a); (2) limiar do Apagão `legend_min` 100 → ~110 (dado da Ronda 2a), medindo de novo |

## Resumo (remedido 2026-12-03, com o P1d)
- **Liga nacional** depois do James: 4 lutas do centro, na arena nacional, com 16/16/18/18 dias. Escada = 6 + 4 regionais + **4 nacionais**
  (`data/league_national.json`). Abre sozinha pela regra de local; "CAMPANHA COMPLETA" só depois do campeão. Save **v13** com campos opcionais.
- **Adversários:** Teodoro Lince **1,25B** (trava o contragolpe ×0,25), Orlando Jequitibá **2,6B** (trava o chute rodado ×0,25), **James
  preparado 4,4B** (guarda do 1º round + a trava do jeito que ele estudou), **Aurélio Soberano 9,2B** (era 7,4B; todos os jeitos ×0,5).
  Prêmios $45k/60k/80k/120k, fama 600/700/800/1.000.
- **Remedição com o P1d** (`fase8b1_sim.py` agora roda em cima do `polimento1d_sim`, modos `fim_meio` e `sala_p1c`): só o campeão mudou.
- **Ritmo:** 1º cinturão nacional **2 campanhas** depois do 1º Vale (mediana geral; linhas 1–3); 4/s 188–240 min, 3/s 253–295 min.
  As 6 ficam a **28% / 17%** (`fim_meio`) e **16% / 14%** (`sala_p1c`): o JJ deixou de levar antes (D1 resolvido pelo P1b/P1d).
- **Medidas:** melhor tática ≥ 74% no treino de cada combinação; prévia honesta a ≤ 0,6 ponto por adversário (pior 2,6); tela 8–19 s;
  tempo morto no centro p90 ≤ 8:50; 1 clique 67–194% da renda/s. Nada muda até o James (132 de 132 jogadores iguais, 4.975 lutas).
- **Pendências:** teto **9,9% ≤ 10%** (pior trecho nacional; o Muralha do MT Canela dá 9,7% com 24 jogadores, igual ao P1d); `chefe` com
  a liga: abre e é vencido na 8, linha mais lenta 8, nunca 1%, desafio 14%, **mas 40% na 1ª noite** (D9). A noite animada cronometrada
  fica com o QA.
