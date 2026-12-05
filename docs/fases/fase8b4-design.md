# Fase 8b4 — Ringue da Lua: o campeão (design)

Designer de Jogo, 2026-12-04. Base: `fase8b-escopo.md` §3.4 e critérios 11–18, `fase8b3-design.md` (D1–D6 aprovados),
`fase8b3-revisao.md` (R4), `fase8b3-api.md`, `fase8b4-textos.md` (Roteirista: nomes, falas e prêmios, **[ROT]**), `ronda2a2-design.md`
(o Apagão: troféu, título, marco no menu, apagão só visual) e `docs/codigo/mapa.md`.
Simulador: `tools/sim/fase8b4_sim.py` (novo; roda em cima do `fase8b3_sim.py`, **só acrescenta**: um robô da chave inteira com várias
trilhas na mesma carreira). Motor real: `tools/sim/fase8b4_motor.gd` (headless, mede a chance contra o campeão nas 7 regras).
Dados: `data/ronda.json → nights.ringue.fighters[2]` (preenchido; ver §11). **[ART]** = Diretor de Arte / Artista de Personagens.

## 0. A ideia em uma frase
O 3º degrau do Ringue da Lua deixa de ser "???": é **O AÇOUGUEIRO** (Dermeval Nogueira), o mais pesado e o mais calado da chave. Mesma
noite da briga (aproximação + luta no motor), com letreiro de entrada e um **"momento" só visual** (a luz apaga, as correntes com gancho
descem e ele aparece mais perto). A passiva dele é a **soma de duas que já existem** (a guarda do Blindado + as travas do Campeão
nacional). Vencer dá troféu, título da imprensa e marco na parede do menu; o desafio dá o troféu raro e o **capuz de viseira** (só visual).
Para quem venceu e já teve o respeito do James, ele comenta o vulto 1 vez na liga nacional, e o Dossiê ganha o recorte.

## 1. Regras fixas (as mesmas da 8b3; nenhuma regra nova)
Opcional, relógio parado, 1 capuz = 1 noite, **só `_rng_ronda`**, atributos crus, lenda da noite 1 a 4, `pagar_noite()` igual a qualquer
noite, gravação única no LUTAR, perder só gasta o capuz e marca REVANCHE, degrau nunca volta, nada no complexo, vulto sem rosto.
**Sangue:** só no visual dele (avental, cutelo e mãos, decisão do dono de 2026-12-02). Nenhum golpe, evento, partícula ou texto tem sangue.

## 2. R4 da revisão da 8b3: a chave inteira com uma régua só
Corrida: `fase8b4_sim.py chave`, **6 jogadores × 20 campanhas** por linha, as 6 combinações a 4/s + Boxe (as 2) a 3/s = 8 linhas,
48 linhagens; Apagão `legend_min` 110; robô da 8b3 (prévia ≥ 50% na melhor tática; depois de vencer, volta pelo DESAFIO). Corte "nunca até
a Nª" = a linhagem não venceu aquele lutador até a campanha N (quem nunca abriu o Ringue conta como "nunca").
Cada trilha roda **na mesma carreira** (o Ringue é observador), então as trilhas só diferem no Ringue.

### 2.1 Placar (trilha final: lenda 6 = 120, Vampiro 0,7, campeão 7,7B, desafio 80% da vida)
| Linha | Ringue abre (camp.) | 1ª vitória Lobo / Vampiro / campeão (camp., med) | nunca até a 17ª L/V/C (de 6) | nunca até a 20ª L/V/C (de 6) | Lobo→Vampiro | Vampiro→campeão |
|---|---|---|---|---|---|---|
| Boxe Mão rápida 4/s | 10 | 10 / 11 / 14 | 0/0/1 | 0/0/0 | 1 | 3 |
| Boxe Mão rápida 3/s | 10 | 10 / 12 / 15 | 0/1/1 | 0/0/1 | 1 | 2 |
| Boxe Contragolpista 4/s | 9 | 10 / 13 / nunca | 0/1/4 | 0/1/4 | 4 | 3 |
| Boxe Contragolpista 3/s | 10 | 11 / 13 / 15 | 0/0/0 | 0/0/0 | 1 | 2 |
| Jiu-jitsu Finalização 4/s | 11 | 11 / 15 / 20 | 0/1/4 | 0/0/2 | 2 | 5 |
| Jiu-jitsu Por cima 4/s | 9 | 9 / 11 / 16 | 0/0/1 | 0/0/0 | 2 | 3 |
| Muay Thai Canela 4/s | 9 | 12 / 15 / nunca | 0/0/4 | 0/0/3 | 4 | 3 |
| Muay Thai Clinch 4/s | 11 | 11 / 13 / nunca | 1/1/3 | 0/1/3 | 2 | 2 |
| **Todas (48)** | | **10 / 12 / 16** (p75 do campeão: nunca) | **2% / 8% / 38%** | **0% / 4% / 27%** | **2** (p25 1, p75 4) | **2** (p25 2, p75 3) |

### 2.2 Os gatilhos da R4
| Meta | Medido | Decisão |
|---|---|---|
| Vampiro "nunca até a 17ª" ≤ 10% | **8%** | **cumpre**: lenda 6 fica **120** (com 110: 6%, dentro do ruído; não compensa mexer) |
| Lobo → Vampiro (mediana) ≤ 3 campanhas | **2** | **cumpre**: Vampiro fica na escala **0,7** (com 0,6: 2% "nunca", mas o desafio dele sobe a 57%) |
| Campeão "nunca até a 20ª" ≤ 15% | **27%** | **não cumpre**, e **não é a força dele** (§2.3). Vai para o dono (D1) |

### 2.3 Por que o campeão fica em 27% e baixar a força não resolve
Trilhas na mesma corrida (48 linhagens cada; 2 corridas: 7,7B/7,4B/lenda 110/Vampiro 0,6 e 7,0B/6,6B):
| Campeão (soma) | nunca até a 20ª | prévia de quem acabou de chegar (med; p25–p75) | desafio por tentativa |
|---|---|---|---|
| **7,7B** (final) | **27%** | **36%** (3–80%) | 2% |
| 7,4B | 29% | 80% (36–95%) | 6% |
| 7,7B com lenda 6 = 110 | 35% | 68% | 0% |
| 7,0B | 23% | 75% (18–98%) | 5% |
| 6,6B | 19% | 88% (26–100%) | 11% |
| 7,0B com desafio 70% da vida | 27% | 92% | 12% |
- Quem não vence até a 20ª são **as linhas que chegam tarde ao Vampiro** (Muay Thai Canela e Jiu-jitsu Finalização vencem o Vampiro na
  15ª–16ª; Contragolpista 4/s e Clinch na 13ª com 4 de distância). O Ringue abre na 9ª–11ª (as 3 travas) e a chave anda ~1 degrau a cada
  2 campanhas; com 20 campanhas sobram 4–5 para o último degrau. Mesmo com o campeão a 6,6B (prévia ~90% para quem chega, "fácil") o
  Muay Thai Canela fica com 2 de 6 sem vencer.
- O robô só luta com prévia ≥ 50%; um jogador de verdade tenta a 30–40% e às vezes ganha. O "nunca" do robô é o pior caso.
- **Recomendação:** manter 7,7B (é o único que acerta os 30–50% do critério 14) e aceitar ~27% "nunca até a 20ª" como o preço do último
  degrau de uma chave opcional (a sensação do escopo é "demorei, mas o troféu está na prateleira"). Alternativas no D1.

## 3. O campeão
| Campo | Valor |
|---|---|
| id / degrau | `opp_ringue_campeao` / 3 |
| Nome / apelido / anônimo [ROT] | DERMEVAL NOGUEIRA / O AÇOUGUEIRO / O HOMEM DA VISEIRA (nome real só depois de vencer) |
| Perfil | **FORTE** |
| Força / Agilidade / Resistência | **2,77B / 1,54B / 3,39B** (soma **7,7B**; forma FORTE 36% / 20% / 44%) |
| Passiva | **`adv_acougueiro`** = guarda do Blindado **+** travas do Campeão nacional (§4) |
| Desafio | **VENÇA COM 80% DA VIDA** (`clean_win`, `min_life` 0,8; texto `ringue_ch_campeao` [ROT] com [DES] = 80) |
| Aproximação | `ringue_campeao`, spot `telhado_corrente`, `gap` 0,9–1,4 s, `warn_s` 0,38, `look_s` 1,9, AVISO falso 30% (entre o Vampiro e o Apagão) |
| Arena | `arena_ringue` (o mesmo telhado; o "momento" muda a luz, §5) |
| Letreiro de entrada [ROT] | UMA CORRENTE ARRASTA NO ESCURO / E A VISEIRA EMBAÇA A LUA INTEIRA (`entrance_s` 1,5) |
| Balões [ROT] | entrada "hoje o expediente\né mais longo." (vai no `transform_line`; ele **não se transforma**); vitória dele / derrota dele (§10 dos textos) |

Para comparar (soma F+A+R): Lobo 6,0B, Vampiro 5,95B, campeão nacional 9,2B (com passiva mais fraca e AQUECIDO/liga do lado do jogador).

### 3.1 Como cheguei aos números
1. **Alvo do escopo (critério 14):** 30–50% na prévia para **quem acabou de chegar** (1ª noite com ele no cartão, depois de vencer o
   Vampiro); desafio raro **≤ 20% por tentativa** e **> 0** em algum ponto alcançável (x1,5 ou x2,0, igual ao Vampiro).
2. **Ponto de partida:** o discípulo que vence o Vampiro tem soma ~7,1B (8b3 §9.2: F 2,39B / A 2,10B / R 2,49B).
3. **Sonda rápida** (`scratchpad/8b4/calib.py`, motor Python, 200 sementes, contra esse vetor): forma FORTE (36% / 20% / 44% da soma) com a
   passiva do §4. A chance cai muito depressa com a soma: 7,0B → 51–79%; 7,5B → 23–56%; **7,7B → 14–48%**; 8,0B → 6–40%; 8,5B → 2–30%.
   Forma EQUILIBRADA fica mais injusta entre as artes (Boxe Mão rápida 6% contra Muay Thai Canela 28% em 7,8B). Fiquei com FORTE.
4. **Trilhas na carreira** (§2): 7,7B e 7,4B, com o mesmo desafio.

## 4. A passiva: `adv_acougueiro` (só peças que já existem)
| Peça | De onde vem | O que faz | Número |
|---|---|---|---|
| `guard` | Blindado (`adv_blindado`, Vampiro, James) | no 1º round ele leva só 60% do dano | `rounds` 1, `taken_mult` 0,6 |
| `locks` | Campeão nacional (`adv_champion`, Aurélio Soberano) | trava metade do seu jeito de lutar, qualquer que seja a arte | os 6 tipos × 0,5 (mesmos campos do `adv_champion`) |
- **Motor:** nada novo. `_pas_adv` já lê `guard` e `locks` juntos (é o que o James preparado faz com `guard` + a trava estudada). O Python
  (`fase8a1_sim._com_adv`) também.
- **Por que "mais forte":** é a única passiva do jogo que tem as duas coisas inteiras (guarda **e** trava de todos os jeitos). O James tem
  guarda + 1 trava; o Aurélio, as travas sem guarda.
- **O que precisa de código (pequeno, Programador):** `nota_adversario` hoje só trata a guarda pelo id (`adv_blindado`,
  `adv_blindado_study`). Trocar para "**tem `guard`** → pesa sempre (n = % que a guarda segurou)"; o resto igual. Não muda nenhuma luta
  (só o motivo da derrota), e nenhum adversário antigo tem `guard` sem ser um desses dois.
- **Textos [ROT] que faltam:** `opp_passive_adv_acougueiro_name` (proposta: "CÂMARA FRIA"), `_line` (proposta: "NO 1º ROUND NÃO SENTE
  NADA, E TRAVA METADE DO SEU JEITO"), `reason_opp_adv_acougueiro`, `tip_opp_adv_acougueiro`; ícone = o do Blindado com a trava do
  Campeão (o UI/UX decide; sem ícone novo, usa o do `adv_champion`).

## 5. O "momento" (só visual)
`blackout` do Apagão, reaproveitado com 2 campos de arte:
`{after_round: 1, dark_s: 1.2, visual_only: true, chains: true, closer: true}`.
- Na virada do round 1 para o 2 (t = 5,33 s), se a luta não acabou: a luz do telhado apaga por 1,2 s, **as correntes com gancho descem**
  do alto ([ART], 3–4 quadros) e, quando a luz volta, ele está **mais perto** (a posição de luta dele avança uns pixels e fica assim até o
  fim). Som: `chain_creak` (já existe).
- **Não muda evento, sorteio, dano nem chance.** A prévia não sabe dele. Escolhi o round 1 porque é quando a guarda dele acaba: "a luz
  apaga e ele vem buscar". Quase toda luta passa de 5,3 s, então quase todo mundo vê o momento.

## 6. Prêmios (só visual e lore)
| Quando | Prêmio | Onde | Campo (derivado do save) |
|---|---|---|---|
| Vencer (1ª vez) | ficha no Dossiê (nome real revelado, ficha [ROT], manchete, testemunha, carimbo "VENCIDO NA {n}ª CAMPANHA") + recorte curto | Dossiê, bloco RINGUE DA LUA (3ª ficha deixa de ser "VENÇA {nome} PRIMEIRO") | `ringue.opp_ringue_campeao.won ≥ 1` |
| Vencer (1ª vez) | **troféu normal** GANCHO DA CÂMARA FRIA | prateleira do Esconderijo, **lugar 1** (o 0 é do Apagão) | idem |
| Vencer (1ª vez) | **título da imprensa** CAMPEÃO DO RINGUE DA LUA (`press_title_ringue`) | janela de prêmio + Dossiê, como o do Apagão | idem |
| Vencer (1ª vez) | **marco na parede do menu** FECHOU O AÇOUGUE DA LUA (`menu_layer` `ringue`) | parede de cartazes do menu (`parede_menu`), ao lado do cartaz do Apagão | idem |
| Desafio cumprido | **troféu raro** CORRENTE DO BALCÃO (o mesmo lugar troca de sprite, como o Apagão) | prateleira | `…challenge == true` |
| Desafio cumprido | **CAPUZ DE VISEIRA EMBAÇADA** (variação do capuz, prêmio raro) | o capuz no prego da sala e o vulto nas noites (aproximação, luta, prêmio) | idem |
- **Capuz de viseira:** só troca de sprite (`hood_variant: {id: "capuz_viseira", sprite_suffix: "viseira", text: "ringue_hood_viseira"}`: as folhas `*_viseira` do vulto).
  Liga sozinho quando o desafio é cumprido e fica para sempre (sem escolha, sem botão). Não muda o tamanho do clique do capuz nem o
  tempo dele. Não é um estilo de discípulo (não entra em `disciples.json`), é do vulto.
- **Condição do raro:** igual à 8b3: `challenge` só vira true numa vitória que cumpre o desafio. Vencer sem cumprir dá o resto e deixa
  o cartão DESAFIO no quadro. Nunca se perde.
- **Quadro depois de tudo:** com os 3 vencidos e os 3 desafios cumpridos, o cartão do Ringue some do quadro (como os bandidos); o
  Ringue fica no Dossiê. Enquanto faltar desafio, só os cartões DESAFIO dos que faltam.

## 7. O James liga as tramas
- **Quando:** `ringue.opp_ringue_campeao.won ≥ 1` **e** `james_respeita()` (respeito da 8b2 já visto), na **próxima luta contra o James
  preparado** (liga nacional). Uma vez na linhagem.
- **O que:** 1 balão a mais **antes** da luta, depois das falas de entrada dele: "vi um sujeito de capuz\nno Ringue. luta igual a vocês."
  (`rival_jr_ringue`, [ROT]). Sem sorteio (fala fixa), não usa `_rng_fala`, não muda `rival_spoke`/placar, não entra em
  `school.lines_seen`. Grava `permanent.black_cat.james_ringue_said = true` no mesmo `salvar()` do LUTAR.
- **Recorte no Dossiê:** depois da fala, o bloco RINGUE DA LUA ganha 1 recorte a mais: manchete JAMES VIU UM VULTO DE CAPUZ NO RINGUE.
  COMENTOU QUE LUTA PARECIDO / fonte "NÃO FALOU O NOME. NEM EU PERGUNTEI." - JAMES. Derivado de `james_ringue_said`.
- **Ninguém diz quem é o vulto** (critério 16). Quem nunca venceu o campeão, ou nunca teve o respeito, não vê nada disso.
- Ordem: se o respeito e a vitória no Ringue existem, mas o James nacional já ficou para trás nesta campanha, a fala espera a próxima
  campanha (nada de fala fora da luta).

## 8. O Osmar (2 balões a mais, canal da lenda)
Os 2 balões [ROT] §7 saem pelo **mesmo canal sem sorteio da 8b3** (`legend_line_due`/`legend_lines_said`), com ids 7 e 8:
- 7 = "ouvi corrente arrastando\nno telhado. era a lua?" → devido na 1ª vitória sobre o campeão;
- 8 = "alguém lavou o telhado.\ncheiro de câmara fria." → devido no desafio do campeão cumprido.
Regras do §7 da 8b3: 4 s fixos, depois da janela do prêmio, fora do `_rng_fala`, do `lines_seen` e da ociosidade; 1 vez cada.
Se cair junto com uma subida de nível (`legend_line_due` já ocupado), o do Ringue espera o próximo retorno à sala.
(`legend_line_due` passa a aceitar 1..8; `legend_lines_said` aceita 1..8.)

## 9. Prévia "VOLTE MAIS FORTE" (opcional da R4, entra)
Na prévia de qualquer cartão do **Ringue**, se a chance do desafio da tática escolhida for **0%** (0 de 200), a linha do desafio mostra
`ringue_ch_come_back` ("VOLTE MAIS FORTE", [ROT]) no lugar de "CHANCE DO DESAFIO: 0%". Qualquer número > 0 aparece como sempre. Só texto;
a conta não muda. Vale para o Vampiro também (é onde o 0% mais aparece).

## 10. Curva e critério 14 (o campeão)
### 10.1 No robô (carreira, §2)
- Quem acabou de chegar (o discípulo da noite em que venceu o Vampiro, soma med **7,1B**): prévia contra o campeão **36%** na mediana
  (p25 3%, p75 80%), meta 30–50%. A dispersão é grande porque a chance muda muito com a soma (±0,5B = ±30 pontos).
- (A 1ª noite com o campeão no cartão costuma cair no começo de uma campanha, discípulo novo, prévia ~0%: o mesmo desenho do Apagão e do
  Vampiro. Por isso a medida de "quem acabou de chegar" é o discípulo que fechou o Vampiro.)
- 1ª vitória: campanha **16** (mediana; 2 campanhas depois do Vampiro, p75 3). Vence na prateleira: 35 de 48 linhagens até a 20ª.
- Desafio: **2% por tentativa** (53 tentativas), 1 de 35 campeões vencidos com o desafio até a 20ª. É o prêmio mais raro do jogo.

### 10.2 No motor real (`tools/sim/fase8b4_motor.gd`, 400 sementes, melhor tática; desafio só nas táticas com vitória ≥ 50%)
Jogador = F 2,39B / A 2,10B / R 2,49B (quem acabou de chegar) × escala:
| Escala | sem arte | Boxe Mão rápida | Boxe Contragolpista | JJ Finalização | JJ Por cima | MT Canela | MT Clinch |
|---|---|---|---|---|---|---|---|
| x1,0 vitória | 14% | 30% | 37% | 35% | 51% | 45% | 22% |
| x1,0 desafio | 0% | 0% | 0% | 0% | 2% | 0% | 0% |
| x1,25 vitória / desafio | 96% / 2% | 100% / 5% | 95% / 4% | 95% / 2% | 97% / 12% | 97% / 6% | 89% / 5% |
| x1,5 desafio | 14% | 24% | 30% | 17% | 33% | 20% | 22% |
| x2,0 desafio | 63% | 79% | 79% | 66% | 79% | 70% | 73% |
- **Critério 14:** prévia de quem chega 30–50% → **cumpre** nas artes (30–51%; mediana do robô 36%); **sem arte** fica em 14% (só quem nunca
  escolheu arte, raro nesta altura). Desafio ≤ 20% por tentativa → **cumpre** (2% no robô; ≤ 12% até x1,25). Desafio > 0 em ponto
  alcançável → **cumpre**: x1,5 dá 14–33%, x2,0 dá 63–79% (igual ao desenho do Vampiro: o raro é de quem volta mais forte).
- Motor real e Python batem (diferença ≤ 5 pontos, 400 contra 200 sementes). O teste T14 refaz esta tabela com o `data` (o script lê o
  campeão do `ronda.json` quando `hidden` for false).
- Desafio por arte: o 80% da vida é parecido entre as 6 (x1,5: 17–33%); o "vença em até N rounds" foi descartado: em até 2 rounds sai 50–98%
  já em x1,25 (fácil demais); em 1 round, com a guarda dele, fica 0–41% mesmo em x2,0, conforme a arte (injusto).

## 11. Contrato de dados
### 11.1 `data/ronda.json → nights.ringue.fighters[2]` (gravado, com `hidden: true` até o Programador ligar)
| Campo | Valor |
|---|---|
| `id`, `step` | `opp_ringue_campeao`, 3 |
| `hidden` | **true** (gravado assim para não abrir a luta antes do código da 8b4; o Programador troca para `false`) |
| `approach` | `{id: ringue_campeao, name: ringue_occ_campeao, spot: telhado_corrente, gap_min 0.9, gap_max 1.4, warn_s 0.38, look_s 1.9, fake_warn 0.3}` |
| `name`, `nickname`, `anon` | `ringue_campeao_name`, `ringue_campeao_nick`, `ringue_campeao_anon` |
| `profile` | `FORTE` |
| `strength`, `agility`, `endurance` | 2.77e9, 1.54e9, 3.39e9 |
| `passive` | `{id: adv_acougueiro, guard: {rounds 1, taken_mult 0.6}, locks: (os 6 tipos do adv_champion × 0,5)}` |
| `challenge` | `{type: clean_win, min_life: 0.8, text: ringue_ch_campeao}` |
| `dossier`, `clipping` | `ringue_campeao_portrait/_rap/_headline/_witness`, `ringue_campeao_clipping` |
| `entrance_banner`, `transform_line` | `ringue_campeao_entrance`, `ringue_campeao_transform` (= o balão de entrada; sem sprite de transformação) |
| `win_line`, `lose_line` | `ringue_campeao_win`, `ringue_campeao_lose` (os balões dele, como `ringue_*_win` da 8b3) |
| `blackout` | `{after_round 1, dark_s 1.2, visual_only true, chains true, closer true}` |
| `trophy` | `{id: ringue_gancho, slot: 1, sprite: trophy_ringue_gancho, sprite_rare: trophy_ringue_corrente, name: trophy_ringue_name, name_rare: trophy_ringue_rare_name}` |
| `press_title`, `menu_layer` | `press_title_ringue`, `ringue` |
| `hood_variant` | `{id: capuz_viseira, sprite_suffix: viseira, text: ringue_hood_viseira}` (as folhas `*_viseira` do vulto que a Arte já gerou) |
| `osmar_lines` | `{win: 7, challenge: 8}` (ids `cl_lenda_7`, `cl_lenda_8`) |
| `james_line` | `{line: rival_jr_ringue, clipping_headline: ringue_james_headline, clipping_source: ringue_james_source}` |
Textos (`ui_texts`/`dialogos`, [ROT] já escritos no `fase8b4-textos.md`): os ids acima + `ringue_ch_campeao`, `ringue_ch_come_back`,
`opp_passive_adv_acougueiro_*`, `reason_opp_adv_acougueiro`, `tip_opp_adv_acougueiro`. Arte [ART]: retrato, silhueta, folha de luta
(rig próprio, corpo pesado no estilo do jogo), entrada, correntes do momento, 2 troféus, cartaz do menu, folhas `*_viseira` do vulto (já em andamento).

### 11.2 Save (v13, só campos opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.ringue.opp_ringue_campeao` | `{won, lost, first_win_campaign, challenge}` (o mesmo da 8b3) | a mesma `_beco.validar`; campeão com `won ≥ 1` e Lobo ou Vampiro com `won = 0` = conserta os anteriores para `won = 1` (degrau nunca volta), com aviso |
| `permanent.black_cat.james_ringue_said` | bool | sem o campeão vencido = false, com aviso |
| `permanent.black_cat.legend_line_due` / `legend_lines_said` | int 0..8 / lista 1..8 | fora da faixa = 0 / removido |
Troféu, título, marco, capuz e recorte do James são **derivados** (nada gravado à parte). A foto (`foto.gd`) já apaga `permanent.black_cat`.

### 11.3 API (no `ringue.gd`; repasses de 1 linha; mapa atualizado)
- `ringue_degrau()` passa a ir até 4 (4 = chave fechada). `ronda_ir("ringue", "opp_ringue_campeao")` funciona como os outros.
- O info da luta ganha `blackout` (o mesmo formato do Apagão + `chains`, `closer`).
- O prêmio ganha os campos do chefe: `trophy_new`, `trophy_line`, `trophy_rare_line`, `press_title_new`, `press_title`, `press_title_line`,
  e `hood_new` (true só na vitória que cumpre o desafio pela 1ª vez) com `hood_line` ("CAPUZ NOVO: {nome}").
- `esconderijo().shelf` (prateleira) passa a ter o lugar 1 do Ringue; `parede_menu()` ganha a camada `ringue`; `capuz_info()` ganha
  `variant` ("" | "capuz_viseira").
- `james_ringue_pendente() -> bool` (puro) e a fala entra em `falas_da_luta()` do James nacional como 1 item a mais em `intro_falas`.

## 12. Casos de teste (Programador/QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | Lobo e Vampiro vencidos | cartão "DEGRAU 3 DE 3", anônimo O HOMEM DA VISEIRA, IR ligado; prévia com a passiva e o desafio |
| T2 | só o Lobo vencido | o campeão não aparece (cartão do Vampiro); `ronda_ir` com o id do campeão recusado |
| T3 | perder do campeão | capuz gasto, `lost` +1, REVANCHE, degrau 3; carreira, Legado, FAMA, dias, AQUECIDO iguais; nenhum prêmio |
| T4 | vencer sem o desafio | ficha (nome real), troféu normal no lugar 1, título, camada `ringue` no menu, Osmar 7 devido; cartão DESAFIO no quadro; sem capuz novo |
| T5 | vencer de novo cumprindo | troféu raro no lugar 1, `capuz_info().variant == "capuz_viseira"`, `hood_new` só nesta vez, Osmar 8 devido |
| T6 | momento | luta que passa de 5,33 s traz `blackout` no info; eventos, sorteios e resultado iguais aos da mesma luta sem o campo |
| T7 | James, sem respeito | campeão vencido, sem respeito: nenhuma fala nova, nenhum recorte |
| T8 | James, com respeito | campeão vencido + respeito: a próxima luta com o James nacional traz `rival_jr_ringue` 1 vez; recorte no Dossiê; `rival_spoke`, placar, `_rng_fala`, `lines_seen` iguais aos de quem não viu |
| T9 | James, ordem inversa | respeito só depois do campeão: a fala vem na 1ª luta com o James depois do respeito |
| T10 | VOLTE MAIS FORTE | prévia do Ringue com desafio 0% na tática: texto `ringue_ch_come_back`; com 1%: "CHANCE DO DESAFIO: 1%" |
| T11 | save sujo | campeão vencido sem o Lobo → Lobo e Vampiro `won = 1` com aviso; `james_ringue_said` sem campeão → false; `legend_line_due` 9 → 0 |
| T12 | lutas exatas | `tests/data/fase8b4_casos.json` (gerar com o `exportar` da 8b3 apontado para o campeão, ou o Programador acrescenta o campeão ao `fase8b3_casos.json` com o mesmo formato): sem arte + 6, 3 tamanhos, todas as táticas, semente 77 |
| T13 | prévia honesta | 1.000 lutas: vitória real a ±5 pontos da prévia |
| T14 | critério 14 | `tools/sim/fase8b4_motor.gd` com os números do data: a tabela do §10.2 bate (±3 pontos) |
| T15 | critério 11 | `foto.gd` de uma campanha inteira sem capuz = foto da main antes da 8b4 |
| T16 | critério 12 | `_teste_quem_briga_igual` com a noite do campeão: tudo igual a quem só faz SUSTO, menos `permanent.black_cat`, as falas do Osmar e a do James |
| T17 | critério 17 | busca por batman/morcego/gotham e por "sangue" nos textos novos = 0 |

## 13. Critérios 11–18 (parte da 8b4)
| # | Critério | Por que vale (design) | Como se prova | Placar |
|---|---|---|---|---|
| 11 | Sem capuz = igual (foto idêntica à da main antes da 8b4) | tudo da 8b4 mora em `permanent.black_cat` (ficha, `james_ringue_said`, falas) e em dados do Ringue; o James só ganha 1 balão com o campeão vencido (impossível sem capuz); nada entra no `rng` | T15 (`foto.gd`, campanha inteira sem capuz) | cumpre no design; prova do QA |
| 12 | Quem vai ao Ringue = quem só faz SUSTO | a noite do campeão é a da briga (relógio parado, `pagar_noite()`, só `_rng_ronda`, lenda 1–4); o momento é só visual; a fala do James é fixa (sem `_rng_fala`, sem `rival_spoke`); Osmar no canal sem sorteio | T16 + T8 | cumpre no design; prova do QA |
| 13 | `teto` ≤ 10% com tudo junto, **24 jogadores**, corrida inteira | o campeão não dá economia (é observador como o Lobo e o Vampiro) → o teto é o da 8b2/8b3 | `SIM_NF=24 SIM_STUDY=own SIM_BOSS_REQ=lenda=110 fase8b4_sim.py teto` (= o da 8b3), as 6 combinações em paralelo | **cumpre: corrida inteira, 24 jogadores, 6 combinações × 4/s e 3/s × CENTRO 0/1 (24 linhas): pior trecho 8,1%** (Muay Thai Canela 4/s, CENTRO 1); as outras 4,1–8,0%. Saídas em `scratchpad/8b4/teto_*.txt` |
| 14 | Destrave e dificuldade | destrave = o da 8b3 + Vampiro vencido; prévia de quem chega 36% (robô), 30–51% nas artes (motor real); desafio 2% por tentativa, > 0 em x1,5 | §10; T1, T2, T14 | **cumpre** (sem arte: 14%, ver §10.2) |
| 15 | Perder é pequeno | §1: perder só gasta o capuz e marca REVANCHE; não mexe em Legado, FAMA, dias, AQUECIDO; degrau 3 não volta | T3 | cumpre no design |
| 16 | Osmar e James não dizem quem é o vulto; só para quem chegou | §7 e §8; textos [ROT] revisados ("luta igual a vocês", "era a lua?") | T7–T9; revisão do Diretor | cumpre no design; Diretor revisa |
| 17 | Sem sangue (exceção: só o visual dele); batman/morcego/gotham = 0 | textos do campeão sem sangue (Roteirista conferiu); golpe, partícula e K.O. iguais aos de sempre | T17 + amostra de arte ao dono | depende da [ART] |
| 18 | Prêmios no lugar certo, persistem, não mudam número | §6: tudo derivado do save; prateleira lugar 1, título, camada `ringue`, capuz `capuz_viseira`, recorte do James | T4, T5, T8 | cumpre no design |

## 14. Decisões que precisam do dono
| # | Decisão | O que eu fiz | Alternativa |
|---|---|---|---|
| D1 | Campeão "nunca até a 20ª" = **27%** (meta da R4: ≤ 15%) | **aceitar**: manter 7,7B, que é o único que dá 30–50% para quem chega. Quem fica sem são as linhas lentas (Muay Thai Canela, JJ Finalização, Contragolpista 4/s, Clinch), por chegarem tarde ao Vampiro, não pela força dele | (a) 6,6B: 19% "nunca", mas prévia de quem chega 88% (fácil, quebra o critério 14); (b) abrir o Ringue mais cedo pela trava do Apagão (`legend_min` 110 → 100) ou da lenda 6 (120 → 110: medido, não ajudou: 35%) |
| D2 | Desafio do campeão | **VENÇA COM 80% DA VIDA** (2% por tentativa; 14–33% em x1,5): o mais raro do jogo | 70% da vida (igual ao Vampiro): ~6–12% por tentativa, mais gente com o capuz de viseira |
| D3 | Passiva `adv_acougueiro` = guarda do Blindado + travas do Campeão nacional | id novo com 4 textos [ROT] e a troca pequena no `nota_adversario` (guarda pelo campo, não pelo id) | reaproveitar o id `adv_champion` e só pôr a guarda (sem texto novo, mas a prévia não falaria da guarda) |
| D4 | Momento na virada do **round 1** (luz apaga 1,2 s, correntes descem, ele volta mais perto) | quase todo mundo vê; casa com o fim da guarda | round 2, como o Apagão (quem vence rápido não vê) |
| D5 | Capuz de viseira | liga sozinho e fica para sempre | botão para trocar de volta ao capuz de sempre (pede tela; fica para um polimento) |
| D6 | Lenda 6 e Vampiro (R4) | **sem mudança**: 120 e 0,7 (Vampiro 8% "nunca até a 17ª", Lobo → Vampiro 2) | — |

## 15. Resumo
- **R4 medida com uma régua só** (6 × 20, 8 linhas, 48 linhagens): Lobo 0% e Vampiro **8%** "nunca até a 17ª", Lobo → Vampiro **2**
  campanhas → lenda 6 fica 120 e o Vampiro fica 0,7. O campeão fica em **27%** "nunca até a 20ª" (meta 15%): é o atraso das linhas lentas
  na chave, não a força dele (com 6,6B ainda 19%). Vai para o dono (D1).
- **O Açougueiro** (`opp_ringue_campeao`, Dermeval Nogueira, FORTE): **2,77B / 1,54B / 3,39B** (7,7B), passiva `adv_acougueiro` = guarda do
  Blindado (1º round 60%) + travas do Campeão nacional (metade de cada jeito). Prévia de quem chega 36% (robô), 30–51% nas artes (motor
  real). 1ª vitória na 16ª campanha (2 depois do Vampiro).
- **Desafio:** VENÇA COM 80% DA VIDA: 2% por tentativa, 14–33% em x1,5, 63–79% em x2,0. Dá o troféu raro e o **capuz de viseira**.
- **Momento:** na virada do round 1 a luz apaga 1,2 s, as correntes descem, ele volta mais perto. Só visual.
- **Prêmios:** troféu (lugar 1 da prateleira), título CAMPEÃO DO RINGUE DA LUA, marco FECHOU O AÇOUGUE DA LUA no menu; raro: CORRENTE DO
  BALCÃO + capuz de viseira. James: 1 fala fixa + recorte, só com o campeão vencido **e** o respeito. Osmar: 2 balões no canal da lenda.
- **Dados:** `nights.ringue.fighters[2]` gravado com `hidden: true` (o Programador troca para false ao ligar a 8b4); `test_fase8b3` segue
  183/183 com o bloco novo. Critérios 11, 12, 15, 16, 18 cumprem no design; 14 cumpre (sem arte 14%); 13 cumpre (corrida inteira com 24 jogadores, pior trecho 8,1%).

## Aprovação do dono (2026-12-04)
- D1: aceitar os 27% de "nunca até a 20ª" (força 7,7B fica).
- D2: desafio em 80% da vida.
- D3: id novo `adv_acougueiro` (padrão do Designer).
- D4: momento na virada do round 1.
- D5: **MUDOU** — o capuz de viseira é **escolha**: quem ganhou pode ligar/desligar na personalização (padrão ligado ao ganhar). Campo opcional no save.
- D6: lenda 6 e Vampiro sem mudança.

## Exceções aceitas no critério 14 (revisão do Diretor, R3)
Medido no motor real pelo QA (fase8b4-qa.md): a prévia de quem acabou de chegar fica em 30–51% em 5 das 6 artes. **Muay Thai Clinch (2ª passiva) dá 22%** e **sem arte dá 14%**. As duas ficam aceitas na 8b4 (o prêmio é só visual; com +25% de atributos o Clinch já vence 89%). Alavanca no Polimento 2: medir o Clinch com os atributos de quem joga Clinch e, se ficar abaixo de 25%, subir a trava do jeito dele no `adv_acougueiro` de 0,5 para ~0,6 (só em `data/ronda.json`).
