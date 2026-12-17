# Fase 11b — O fim: design

Designer de Jogo, 2026-12-17. Worktree `fase-11`. Base: `fase11-escopo.md` (F1–F10 aprovadas; critérios 9–15), `fase11a-design.md` (aprovado:
a luta, `permanent.final_john {won, lost, first_win_campaign}`, save v13), `docs/codigo/mapa.md` (`ultima_luta.gd`, `dojo.gd`, `honra_mural.gd`,
`menu_opcoes.gd`). O storyboard da Vitória final e dos créditos é do **Diretor de Cutscenes** (em paralelo): aqui só **regra, estado e números**.
Simulador: **`tools/sim/fase11b_sim.py`** (em cima do `fase11a_sim.py`; só acrescenta). Casos: **`tests/data/fase11b_casos.json`**.
**[ROT]** Roteirista. **[UI]** Designer UI/UX. **[PRG]** Programador. **[CUT]** Diretor de Cutscenes. **[ART]** Diretor de Arte.

## 0. Em uma frase
Na 1ª vitória da escola sobre o John toca a cena **Vitória final** e os **créditos**; o jogo volta ao dojo com a campanha viva e o PASSAR O POSTO em
destaque. Ficam para sempre: a **foto** (o discípulo que venceu + o John), o título **ATÉ ONDE CHEGAMOS** e o **cartaz do menu**. Em toda estadia no
dojo depois disso o John treina na esteirinha; clicar nele abre a **revanche**: curta, prêmio zero, e **ele também treina** (a força dele acompanha a
sua, com piso no John da 1ª luta), para a luta nunca virar passeio.

| Peça | Quando | Estado no save |
|---|---|---|
| Cena Vitória final | 1ª vitória da escola, 1 vez por save (pendente ao carregar se não tocou) | marco `cena_vitoria_final` (1º quadro) |
| Foto no mural | gravada **na própria luta** da 1ª vitória (mesmo `salvar()` do `won`) | `permanent.final_john.photo` |
| Créditos | logo depois da cena; reveem-se clicando na foto | nenhum |
| ATÉ ONDE CHEGAMOS | cabeçalho do mural, selo no retrato de quem venceu, fim dos créditos | nenhum (derivado de `won ≥ 1`) |
| Cartaz no menu | com o marco `cena_vitoria_final` | nenhum (camada da parede) |
| Revanche | dojo, depois do marco, clicando no John | `won` / `lost` de sempre |

## 1. Decisões que já valem
| # | Decisão | Fica assim |
|---|---|---|
| F6 | Revanche | só no dojo, clicando no John na esteirinha; versão curta; **0 de Legado e 0 de poder** |
| F9 | Depois dos créditos | o jogo continua no dojo; foto, título, cartaz; sem prêmio de poder, sem região nova; o Legado que sobra espera a 12 |
| F10 | Créditos | curtos, puláveis, sobre as fotos das gerações do save |
| 11a D4 | Prêmio da vitória | zero (a 1ª e todas as revanches) |
| 11a §2.3 | `final_disponivel()` | exige `won == 0`: a ÚLTIMA LUTA **nunca volta** depois da 1ª vitória, em nenhuma campanha |
| Dono | Nomes dos créditos | Deivity Andrade (criação, direção, produção); Henrique Correa (testes); Matheus Cardoso (movimentações de personagem e testes) |

## 2. O estado depois da 1ª vitória
### 2.1 A sequência (uma vez por save)
```
luta (K.O. do discípulo)  ──  lutar() grava num salvar() só: won 0→1, first_win_campaign, photo (§4), marco do Reencontro se faltava
   → letreiro de K.O. de sempre (ele cai sentado, 11a)
   → cena Vitória final [CUT]  ── marco cena_vitoria_final no 1º QUADRO; pulável (0,3 s até os créditos)
   → créditos (§6)              ── puláveis a qualquer momento
   → volta ao dojo: campanha viva, PASSAR O POSTO grande em destaque, John na esteirinha
```
- A janela de prêmio da 11a (`final_prize_title/_line`) **sai** na 1ª vitória (a cena ocupa o lugar dela) e passa a ser a janela da **revanche
  vencida** (§5.5).
- **Sala parada** do K.O. até a volta ao dojo (como em toda cena): treino, volta da vitória e relógios não andam. Nenhum número muda com a cena.
- **Pendente ao carregar:** `won ≥ 1` e sem o marco `cena_vitoria_final` (o jogo fechou entre o K.O. e o 1º quadro) → a cena toca ao abrir o save,
  no dojo, antes de qualquer outra fala (como as falas que "nunca se perdem"). Se o save estiver fora do dojo (passou o posto sem ver: impossível
  pelo fluxo, mas possível com save mexido), a cena toca mesmo assim, ao abrir; o fim dela volta à sala de onde se estava.
- Fechou no meio dos créditos: **não** recomeçam sozinhos (o marco já foi gravado); a foto reabre os créditos (§6.4).

### 2.2 O botão grande no dojo (`acao_principal`)
| Estado | Botão grande | `highlight` |
|---|---|---|
| Dojo, `won == 0` (lutador ≠ John) | ÚLTIMA LUTA (11a, igual) | true, parado |
| Dojo, **campanha da 1ª vitória** (`first_win_campaign == numero_carreira()`) | PASSAR O POSTO | **true sempre** (critério 10: "PASSAR O POSTO em destaque" ao voltar dos créditos, mesmo se a vitória veio antes dos 10 min) |
| Dojo, outras campanhas depois da vitória | PASSAR O POSTO | regra da 10f2: `s ≥ hint_s` (600 s) |
| Fora do dojo | LUTAR! (igual) | false |
Fórmula (a única mudança no `dojo.gd`):
```
retire.highlight = dojo_estado válido ∧ (s ≥ hint_s ∨ final_john.first_win_campaign == numero_carreira())
```
`done` não muda (`s ≥ end_s`). Sem `secondary` (a revanche não é botão: é o John na sala). Casos `availability` (9).
Antes da 1ª vitória nada muda: o `first_win_campaign` é −1 e o `foto.gd` de campanha sem dojo é idêntico (critério 1 continua valendo).

### 2.3 O John na esteirinha
- `john_na_esteirinha()` → `{spot: "dojo_sign_spot", hover: "dojo_john_hover", clickable: revanche_pode_agora()}` quando
  `revanche_disponivel()`; senão `{}` e a sala mostra o sinal da 10f1 como hoje (esteirinha vazia, hover "ALGUÉM TREINA AQUI…").
- Laço calmo e gesto de vez em quando: [ART]/[UI] (o escopo corta para "parado + gesto curto" se faltar tempo). Intervalo do gesto: **sorteado na
  tela** entre 8 e 14 s (só visual, `randf` da tela, não do `gs.rng`).
- Clique quando não pode (janela aberta, fala, luta): nada (como os outros objetos da sala).

### 2.4 Outras campanhas depois da vitória
| Pergunta | Resposta |
|---|---|
| A ÚLTIMA LUTA volta? | **Não.** `final_disponivel()` exige `won == 0` (11a §2.3). No dojo de toda campanha seguinte o grande é PASSAR O POSTO. |
| O John aparece? | Em **toda** estadia no dojo (marco `cena_vitoria_final`), desde a chegada. |
| A chegada ao dojo muda? | Não. Mesma mudança, mesma fala de chegada, mesmo pote da volta. |
| O Reencontro toca de novo? | Não (marco). A revanche usa a versão curta da 11a (≤ 1,5 s). |
| Legado sobrando, região nova? | Nada (F9). A árvore é a da 10f2; o Legado se acumula como hoje e espera a 12. Nenhum texto promete nada. |
| Carreira 1 (lutador = John) | Nem final nem revanche (`lutador_atual() == "first"` → `{}`), testado (`dojo_john_lutador`). |

## 3. O título ATÉ ONDE CHEGAMOS
**Derivado, sem campo no save:** existe ⇔ `final_john.won ≥ 1`.
| Onde | O que | Quem |
|---|---|---|
| Janela do mural (todo local que tem mural) | faixa de título **ATÉ ONDE CHEGAMOS** em cima dos retratos (`mural().school_title`), e a foto final como 1º quadro da 1ª página, antes do John | [PRG] dado, [UI] layout |
| Retrato do discípulo que venceu (roster `campaign == photo.campaign`) | selo/linha **VENCEU O JOHN** (`mural_beat_john`) no `extra_key` | [ROT] texto |
| Último cartão dos créditos | ATÉ ONDE CHEGAMOS | [CUT] |
| Hover da foto na sala | `final_photo_hover`: "ATÉ ONDE CHEGAMOS. VITÓRIAS SOBRE O JOHN: {n}" | [ROT] |
O mural da campanha em andamento: a foto entra **na hora** (não espera o posto ser passado), porque vem do `photo`, não do roster.

## 4. A foto (o que se grava)
`permanent.final_john.photo = {campaign: int, name: String, look: Dictionary, art: String}` — o **discípulo da 1ª vitória**, gravado no mesmo
`salvar()` do `won` (critério 9: a foto existe mesmo se a cena for pulada ou o jogo fechar). O John da foto é sempre o John mais velho (arte fixa).
- `name` = `nome_lutador()` limpo (`limpar_nome`); `look` = `visual_lutador()`; `art` = `arte_id` principal (a 2ª arte não entra); `campaign` =
  `numero_carreira()` (= `first_win_campaign`).
- **Por que um retrato próprio** (e não ler o roster): o discípulo só entra no roster quando passa o posto; a foto tem de existir já nos créditos.
- **Revanche nunca troca a foto** (casos `counter`).
- **Onde aparece** (D2): pendurada **ao lado da foto antiga** em todo local que tem a foto antiga (garagem, academia depois do marco, centro,
  complexo, templo: `escola.json → old_photo`) e no **dojo** (no poste da esteirinha). Pontos novos no manifest: `final_photo_spot_<local>`
  [ART]; ponto ausente = não desenha (regra de sempre). Dado: `escola.json → final_photo {spot_by_location, object_text, requires: "cena_vitoria_final"}`.
- **Validação ao carregar** (casos `photo_validation`, 7):

| Save | Resultado |
|---|---|
| sem `final_john` | nada |
| `photo` com `won == 0` | descartada, aviso |
| `photo.campaign ≠ first_win_campaign` | corrigida para `first_win_campaign`, aviso |
| `won ≥ 1` sem `photo` (saves da QA da 11a) | refeita: entrada do roster com essa campanha → senão o discípulo atual se a campanha é a atual → senão `{campaign, name: "", look: null, art: ""}` com aviso (a tela desenha o visual padrão, sem nome) |
| `name` sujo / `look` inválido | `limpar_nome`; look inválido → visual padrão (validador de sempre do `disciples`) |

## 5. A revanche
### 5.1 Quando
`revanche_disponivel()` = **todas**: bloco `final_fight` válido; `no_dojo()`; `lutador_atual() != "first"`; `final_john.won ≥ 1`; marco
`cena_vitoria_final`. `revanche_pode_agora()` = disponível ∧ as condições do `pode_agora()` da 11a (nenhuma luta, fim, sucessão, cena, janela,
treino fora, ronda, escolha de arte; tela da última luta fechada).

### 5.2 Força: ele também treina (D1)
O motor é **homogêneo**: multiplicar os atributos dos dois pelo mesmo número não muda a chance (medido: 6 combinações × 3 escalas ×1/×10/×1000,
chance idêntica). Então a chance depende só da **razão de forças**, e basta o John acompanhar a soma dos seus atributos:
```
S_jog = F + A + R do lutador (os atributos crus da luta)
S_J   = (250T + 110T + 250T) × art_mult[arte principal]        (o John da 1ª luta)
k     = max(1, S_jog / (ρ × S_J))            ρ = final_fight.rematch.ratio = 0,96
John da revanche = [250T, 110T, 250T] × art_mult × k
```
- **Piso:** abaixo de `ρ × S_J` o John é o da 1ª luta (`k = 1`): na chegada ao dojo das campanhas seguintes a chance é ~0% e vai subindo com o
  treino, como na 1ª vez.
- **Acima do piso:** a razão fica parada em ρ, e a chance **para** num valor de luta parelha a seu favor, por mais que você treine.
- `k` é recalculado na prévia e no LUTAR com os atributos do momento (a prévia mostra a chance verdadeira, honesta). Com `k > 1` a prévia ganha a
  linha `rematch_preview_trained` [ROT] ("ELE TAMBÉM TREINOU."), para o jogador entender por que a chance não chega a 100%.
- `ρ` escolhido = média das razões que dão 75% nas 6 combinações (0,962).

**Medido** (`fase11b_sim.py calibrar`; vetor do ponto da luta da 11a de cada combinação, melhor tática, 200 sementes):
| Combinação | Razão p/ 50% / 65% / 75% / 85% | **Revanche com a regra (k = 1 / 10 / 1000)** | John FIXO: você ×1,0 / 1,1 / 1,2 / 1,3 / 1,5 do ponto da luta |
|---|---|---|---|
| JJ Finalização | 0,87 / 0,95 / 0,98 / 1,01 | **68%** / 68% / 68% | 48% / 60% / 92% / 100% / 100% |
| JJ Por cima | 0,82 / 0,88 / 0,92 / 0,95 | **88%** / 88% / 88% | 52% / 74% / 92% / 100% / 100% |
| Boxe Mão rápida | 0,83 / 0,92 / 0,97 / 1,00 | **74%** / 74% / 74% | 52% / 68% / 87% / 100% / 100% |
| Boxe Contragolpista | 0,83 / 0,89 / 0,94 / 1,01 | **78%** / 78% / 78% | 55% / 75% / 86% / 94% / 100% |
| MT Canela | 0,88 / 0,95 / 1,02 / 1,06 | **66%** / 66% / 66% | 52% / 70% / 88% / 96% / 100% |
| MT Clinch | 0,86 / 0,91 / 0,95 / 1,01 | **76%** / 76% / 76% | 42% / 70% / 86% / 95% / 100% |
- **Com a regra:** a revanche fica entre **66% e 88%** (mediana ~75%) para sempre: perde-se 1 em cada 4, a tática ainda decide (os dois toques
  continuam sendo o aviso), e nunca vira passeio.
- **Sem a regra (John fixo):** do ponto da luta (50%) a 100% bastam **×1,3** de atributos, que no dojo são **~2 min de treino** (11a §7.2: de ~0 a
  ~99% em ~2 min). Toda revanche depois disso seria um passeio de 100%.
- Alavanca: ρ menor → revanche mais fácil (ρ 0,88 ≈ 65% → 85%+ em quase todas; ρ 1,02 ≈ 50–75%). Um número em `data/dojo.json`.

### 5.3 Custo e "fazenda"
| O que | Revanche |
|---|---|
| Dinheiro, fama, Legado, Honra, atributo, bônus, nó | **0** (critério 12) |
| Conta para meta de passiva, cinturão, escada, dias, calendário, minigame | **não** (luta fora da escada, como a 11a §11.2) |
| Custo para lutar | **zero**; a sala fica parada durante a tela (~20–30 s sem renda): o único "preço", natural, não um castigo |
| Conta no histórico | `final_john.won` (vitória) ou `lost` (derrota); **mesmo contador** da 1ª luta (casos `counter`) |
| Muda a foto, `first_win_campaign`, título, cartaz | **nunca** |
**Por que não vira fazenda:** não há nada para colher (prêmio zero, nenhum desbloqueio ligado ao número de vitórias) e a chance não sobe com o
treino (§5.2). O contador é só memória. **Pedido à Fase 14 (conquistas):** nenhuma conquista por "N vitórias sobre o John" além da 1ª.

### 5.4 O fluxo (≤ 2 cliques)
`clique no John` → **prévia da revanche** (retrato e nome verdadeiros, chance honesta, as 3 táticas, linha `rematch_preview_trained` se `k > 1`,
"VITÓRIAS SOBRE O JOHN: {won}") → **LUTAR** → versão curta da 11a (≤ 1,5 s) → luta (roteiro do John de sempre, §3 da 11a, com o vetor × k).

### 5.5 O fim da revanche
| Fim | Janela | Fala do John |
|---|---|---|
| Vitória | `rematch_win_title` + "VITÓRIAS SOBRE O JOHN: {won}" + VOLTAR AO DOJO; sem números de prêmio | nenhuma (curta, D4) |
| Derrota | faltou + motivo + dica (as da 11a, §5.1–5.2) + VOLTAR AO DOJO | nenhuma (curta, D4) |
O rodízio `final_defeat_*` da 11a fica só para a ÚLTIMA LUTA (antes da 1ª vitória); a revanche não fala. Sem sorteio novo: a semente é a das lutas.

## 6. Créditos
### 6.1 Quando
- Logo depois da cena Vitória final (1ª vitória), **inclusive se a cena for pulada** (pular a cena leva aos créditos; pular os créditos leva ao dojo).
- **Rever:** clicar na foto final na sala → janela pequena com a foto, o hover e **VER OS CRÉDITOS** (D3). Não toca a cena de novo.
- Puláveis a qualquer momento (botão PULAR + Esc; ≤ 0,3 s até o dojo). Sala parada enquanto tocam.

### 6.2 O que mostram (dado; a encenação é do [CUT])
| Bloco | Conteúdo | Tempo (padrão) |
|---|---|---|
| Abertura | título do jogo | 2,5 s |
| As gerações | fotos de **todas** as gerações do save, em ordem: o John (Carreira 1), cada entrada do roster, e por último o discípulo atual (quem venceu), com o selo VENCEU O JOHN | 3,0 s por página |
| Quem fez | 3 cartões: Deivity Andrade — criação, direção e produção / Henrique Correa — testes / Matheus Cardoso — movimentações de personagem e testes | 2,5 s cada |
| Ferramenta | "Feito com Godot Engine" | 2,0 s |
| Fim | ATÉ ONDE CHEGAMOS | 3,0 s |
Cada foto: retrato (`look`, cabeça como no mural), nome, CARREIRA {n}, arte. Os dados vêm do `mural().entries` + o atual (`creditos()` §8).

### 6.3 Paginação (para nunca ficarem longos)
```
N         = gerações (John + roster + atual, se ainda não está no roster)
por_pag   = 6 se N ≤ 36, senão ceil(N / 6)        (no máximo 6 páginas)
páginas   = ceil(N / por_pag)
duração   = 2,5 + 3,0 × páginas + 3 × 2,5 + 2,0 + 3,0     (s)
```
| Gerações N | por página | páginas | duração |
|---|---|---|---|
| 2 (mínimo teórico) | 6 | 1 | 18,0 s |
| 13–17 (o típico: dojo na campanha 11–16) | 6 | 3 | **24,0 s** |
| 36 | 6 | 6 | 33,0 s |
| 60 | 10 | 6 | 33,0 s |
| 120 | 20 | 6 | 33,0 s |
Teto **33 s** em qualquer save. Casos `credits` (9). Página com mais de 6: a [UI] encolhe a grade (2 linhas); o retrato nunca fica menor que a
cabeça do mural ×1.

## 7. Cartaz no menu
- Camada nova em `assets/sprites/menu/parede.json`: `{"id": "foto_final", "requires": {"milestone": "cena_vitoria_final"}, ...}` (posição e
  arquivo do [ART]; o escopo corta para "reaproveita a foto"). Sem o marco não aparece (critério 13). Nenhum código novo: `parede_menu()` já
  lê `requires.milestone`.
- A foto do cartaz é a arte fixa (os dois de costas/silhueta, ou a foto com o discípulo padrão): o menu não lê o `look` do save (a parede é
  arte pronta, como os outros cartazes). [ART] decide.

## 8. Contrato (Programador)
### 8.1 Dados
`data/dojo.json → final_fight` ganha (valores do Designer):
```json
"rematch": { "_doc": "Fase 11b §5. k = max(floor, S_jog / (ratio x S_J)); John = vetor x art_mult x k. Premio 0.",
             "ratio": 0.96, "floor": 1.0, "short_intro": true, "speaks": false,
             "win_title": "rematch_win_title", "preview_trained": "rematch_preview_trained", "hover": "dojo_john_hover",
             "gesture_every_s": [8.0, 14.0] },
"credits": { "intro_s": 2.5, "page_s": 3.0, "page_size": 6, "max_pages": 6, "person_s": 2.5, "tool_s": 2.0, "end_s": 3.0,
             "people": [ {"name": "Deivity Andrade", "role": "credits_role_deivity"},
                         {"name": "Henrique Correa", "role": "credits_role_henrique"},
                         {"name": "Matheus Cardoso", "role": "credits_role_matheus"} ],
             "tool": "credits_tool_godot", "end": "credits_end_title" },
"victory_milestone": "cena_vitoria_final"
```
`data/escola.json` ganha `final_photo {spot_by_location {garage, gym, center, elite, temple, dojo}, requires: "cena_vitoria_final",
object_text: "final_photo"}`. Sem os blocos: o jogo é o da 11a (com aviso no log).

### 8.2 API (lógica no `ultima_luta.gd`; repasse de 1 linha no `game_state.gd`; mapa atualizado)
| Função | Devolve |
|---|---|
| `revanche_disponivel() -> bool` / `revanche_pode_agora() -> bool` | §5.1 |
| `revanche_fator() -> float` | `k` com os atributos de agora |
| `revanche_previa() -> Dictionary` | formato da `final_previa()` revelada + `won`, `trained: k > 1`, `trained_text` |
| `revanche_lutar(tatica) -> Dictionary` | formato do `final_lutar()` com `final.kind = "rematch"`, sem `defeat_line`, com `win_title`; grava só `won`/`lost` |
| `john_na_esteirinha() -> Dictionary` | §2.3 |
| `vitoria_final_pendente() -> bool` / `marcar_vitoria_final() -> bool` | §2.1 (marco no 1º quadro) |
| `foto_final() -> Dictionary` | `{campaign, name, look, art, won, hover_text}` ou `{}` antes |
| `foto_final_na_sala() -> Dictionary` | `{spot, object_text}` ou `{}` (local sem ponto, ou antes do marco) |
| `creditos() -> Dictionary` | `{generations: [{campaign, name, look, art, kind, beat_john}], page_size, pages, blocks: [...], seconds}` |
| `mural()` | ganha `school_title` ("" antes) e `final_photo` ({} antes); entrada com `beat_john: true` |
| `acao_principal()` | `retire.highlight` com a regra do §2.2 |
- `final_lutar()` (1ª vitória): grava `photo` no mesmo `salvar()`; `final.first_win = true` diz à tela para ir à cena em vez da janela de prêmio.
- A revanche reaproveita o caminho da 11a (`_ativa`, `voltar()`, `tick`), com o vetor × k. Nenhum laço de luta novo.

### 8.3 Save (continua **v13**, só opcionais)
| Onde | Campo | Regra |
|---|---|---|
| `escola.milestones` | `cena_vitoria_final` | `{campaign, version}` como os outros marcos; gravado no 1º quadro da cena |
| `permanent.final_john` | `photo {campaign, name, look, art}` | §4 (validação e reconstrução) |
Nada mais: título derivado, créditos sem estado, revanche nos contadores de sempre. `foto.gd`: acrescentar `photo` e o marco ao que já apaga da
11a. A cópia do save do dono abre sem erro e sem nada novo (não chegou ao dojo).

### 8.4 Testes (`tests/test_fase11b.gd`, headless, save em `user://test/f11b/`)
1. `rematch_k` (20 casos): `k` e vetor do John da revanche (tolerância 1e-6 relativa), as 3 artes + arte desconhecida (mult 1).
2. `availability` (9): `final_disponivel`, `revanche_disponivel`, `acao_principal().mode/highlight`.
3. `photo_validation` (7) e `counter` (3).
4. `credits` (9): `page_size`, `pages`, `seconds`.
5. **Custo zero** (critério 12): save de teste no dojo com `won = 1` e o marco: 3 revanches perdidas + 2 vencidas → atributos, treino, dinheiro,
   fama, dia, `legado_em_jogo()`, Honra, nós, metas de passiva **iguais**; só `won` +2 e `lost` +3; `photo` e `first_win_campaign` iguais.
6. **Homogeneidade** no motor (o que a regra supõe): 3 combinações, jogador e John × 1000 → mesma chance da prévia (200 sementes).
7. **Chance da regra no motor:** vetor `fight_points` (11a) escalado para `S_jog = 0,96 × S_J × 10`: chance da melhor tática entre **60% e 92%**
   nas 6 combinações (o simulador dá 66–88%).
8. Pendência: `won = 1` sem marco ao carregar → `vitoria_final_pendente() == true`; depois de `marcar_vitoria_final()` → false e `photo` intacta.

## 9. Teto (critério 7)
Nada da 11b paga nada: a 1ª vitória é prêmio 0 (11a), a revanche é prêmio 0, cena e créditos param a sala. O trecho novo continua **6,5%**
(11a §9) e o resto **6,1%** (10f2). Nenhuma variante do `teto` muda com a 11b.

## 10. Pedidos
### Roteirista [ROT]
| id | O que | Regra |
|---|---|---|
| `dojo_john_hover` | hover do John na esteirinha | ≤ 36 letras; convite à revanche sem a palavra "farm"/"de novo" cansativa |
| `rematch_preview_trained` | linha da prévia com `k > 1` | "ELE TAMBÉM TREINOU." (≤ 28) |
| `rematch_win_title` | janela da revanche vencida | curta; sem números de prêmio |
| `final_photo_hover` | hover da foto | "ATÉ ONDE CHEGAMOS. VITÓRIAS SOBRE O JOHN: {n}" ou melhor |
| `mural_school_title`, `mural_beat_john` | faixa do mural, selo do retrato | ATÉ ONDE CHEGAMOS / VENCEU O JOHN |
| `credits_role_*`, `credits_tool_godot`, `credits_end_title` | créditos | nomes exatos do dono (§6.2) |
### Diretor de Cutscenes [CUT]
Cena Vitória final ≤ 20 s, pulável, marco no 1º quadro; créditos com os blocos e tempos do §6.2 (pode mudar os tempos no dado, desde que o teto de
33 s fique); a foto da cena é a mesma do `photo` (o look do save).
### UI/UX [UI] (skill `alinhamento-ui`, até 0 problemas)
Estados `f11b_*`: `dojo_depois_creditos` (PASSAR O POSTO em destaque + John na esteirinha), `john_hover`, `previa_revanche` (com
"ELE TAMBÉM TREINOU."), `revanche_vitoria`, `revanche_derrota`, `creditos_pag1` e `creditos_pag_cheia` (N = 60), `mural_com_foto` (faixa + selo),
`foto_na_sala` (garagem e dojo), `janela_foto`, `menu_com_cartaz`. Números reais (renda 2–3×10¹¹/s, `won` 1 e 7).
### Programador [PRG]
§2.2, §4, §5, §6.3, §8 inteiro; mapa do código atualizado.
### QA
Critérios 9–13: pular a cena no 1º quadro (foto e marco gravados); fechar o jogo entre o K.O. e a cena (toca ao abrir); créditos com N real e com
N = 60 (save de teste); jogo continua (treinar, passar o posto, nova campanha, voltar ao dojo: ÚLTIMA LUTA não volta, John na esteirinha);
revanche com custo zero (teste 5) e a chance da prévia ~66–88% depois de treinar mais (não sobe para 100%); menu com e sem o marco; `foto.gd`.

## 11. Critérios da 11b → como provar
| # | Critério | Prova |
|---|---|---|
| 9 | Vitória final 1× por save, pulável; foto fica mesmo se pular | marco no 1º quadro; `photo` no `salvar()` da luta (§2.1, §4); teste 8 |
| 10 | Créditos puláveis, gerações reais, voltam ao dojo com PASSAR O POSTO em destaque | §6, casos `credits`, `availability` (`highlight` forçado na campanha da vitória) |
| 11 | O jogo continua, nada some | §2.4; QA |
| 12 | Revanche só no dojo, depois da 1ª vitória, curta, 0 Legado e 0 poder | §5.1, §5.3, teste 5 |
| 13 | Cartaz só com o marco | §7 |

## 12. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Força da revanche | **Ele também treina:** piso no John da 1ª luta; acima disso ele acompanha a sua força e a chance fica em **66–88%** para sempre (nunca passeio, nunca impossível depois de treinar) | **John fixo** (a mesma luta, ao pé da letra): ~2 min depois de vencível vira 100%, um passeio em toda revanche |
| D2 | Onde fica a foto | **Ao lado da foto antiga em todo local** (garagem, academia, centro, complexo, templo) **e no dojo**: o jogador vê o fim em toda campanha | só na garagem e no dojo (menos pontos de arte) |
| D3 | Rever os créditos | **Clicando na foto** na sala (a foto é a lembrança; o menu fica só com o cartaz) | botão CRÉDITOS no menu principal depois do marco |
| D4 | Fala do John na revanche | **Nenhuma** (curta de verdade: entra, luta, volta) | 1 fala em rodízio na derrota, como na ÚLTIMA LUTA |
| D5 | Título ATÉ ONDE CHEGAMOS | **Faixa no mural + selo VENCEU O JOHN no retrato de quem venceu + último cartão dos créditos** | só a faixa do mural |
| D6 | PASSAR O POSTO na volta dos créditos | **Destaque sempre na campanha da vitória** (critério 10) | regra dos 10 min da 10f2 (quem vence antes dos 10 min volta com o botão calmo) |

## Resumo
- **Depois da 1ª vitória:** cena Vitória final (marco no 1º quadro, pendente ao carregar) → créditos → dojo com PASSAR O POSTO grande **em
  destaque** (forçado na campanha da vitória). A ÚLTIMA LUTA nunca volta (`won ≥ 1`); o John fica na esteirinha em toda estadia no dojo.
- **Foto:** `permanent.final_john.photo {campaign, name, look, art}` gravada no mesmo save da vitória (existe mesmo pulando a cena); no mural, ao
  lado da foto antiga em todo local e no dojo. **Título** ATÉ ONDE CHEGAMOS derivado de `won ≥ 1`. **Cartaz** do menu = camada com o marco.
- **Revanche:** 2 cliques, versão curta, sem fala, **prêmio 0** (nem Legado, nem poder, nem metas); conta só em `won`/`lost`. Força
  `k = max(1, S_jog / (0,96 × S_J))`: o motor é homogêneo, então a chance fica parada em **66–88%** (mediana ~75%); com o John fixo seria 100% ~2 min
  depois de vencível.
- **Créditos:** gerações reais em páginas de 6 (no máximo 6 páginas), nomes do dono, Godot, ATÉ ONDE CHEGAMOS; **24 s** no típico, teto **33 s**.
- **Save v13:** só o marco `cena_vitoria_final` e `final_john.photo`. **Teto** intacto (6,5% / 6,1%). **6 decisões (D1–D6)**.

## Aprovação do dono (2026-12-17) — lista única (storyboard + design), "gostei"
1. Revanche: ele também treina (chance 66–88%). 2. Prêmio zero, só conta won/lost. 3. Uma fala curta do John quando o jogador vence a revanche (rodízio; vence o storyboard sobre o D4 deste doc).
4. Foto nova ao lado da foto antiga em todos os locais + uma pequena no dojo (muda a parede vazia da 10f1). Na cena, a foto é presa na garagem ao lado da foto da equipe.
5. Menu: foto grande com a faixa ATÉ ONDE CHEGAMOS + John na esteirinha. 6. Título: faixa no mural + selo VENCEU O JOHN + fim dos créditos.
7. Créditos: os 3 nomes + "Feito com Godot Engine"; Matheus Cardoso = "movimentos de personagem e testes".
8. Cada toque pula um bloco (cena → créditos → dojo); rever os créditos clicando na foto. 9. PASSAR O POSTO em destaque forçado na campanha da vitória.
Antes da arte final: amostra ao dono (foto, aperto de mão, um quadro dos créditos, menu).
Amostra de arte do fim aprovada pelo dono em 2026-12-17 ("Aprovo"): docs/arte/mockups/fase11b_amostra.png (gerador make_amostra_fase11b.gd). Foto 38x26, garage_final_photo_spot (194,76), cartaz do menu em (409,122). A arte final segue a amostra.
