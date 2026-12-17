# Fase 11b — O fim: storyboard (vitória final, foto, créditos, volta ao dojo, revanche, cartaz do menu)

Diretor de Cutscenes, 2026-12-17. Worktree `fase-11`. Base: `fase11-escopo.md` (F1–F10 aprovados; luva igual remendada; nomes dos
créditos respondidos), `fase11a-storyboard.md` (§5 versão curta, §6.5 K.O. sentado, §7 derrota), `fase11a-design.md` §6 (vitória com prêmio
zero; a 11b troca a janela pela cena), `docs/cutscenes/reencontro-final.md` (v2), `ideia-do-dono.md` (Vitória final), `cenas-curtas.md` §4,
`gesto-assinatura.md` (o gesto é só do John "até a última imagem do jogo"), `prancha-6c1.md` (foto pendurada, sons `nail_knock`/`frame_scrape`),
`fase6c2-design.md` §5 (mural e retratos do `school.roster`), `fase10f1-design.md` §2.3/§6 (menu do dojo, sinal), `fase10f1-revisao.md`
(sem mural na parede do dojo), `assets/sprites/menu/parede.json`, mockups `fase10f_dojo_final.png`, `fase10f_dojo_menu.png`,
`fase11_arena_dojo_final.png`.
Marcas: números **[DES]**, textos **[ROT]**, cenário/objetos **[ART]**, poses **[PER]**, telas **[UI]**, motor/dados/sons **[PRG]**.

**Regras que valem em tudo daqui:** calmo, sem fogos, sem confete, sem música (música é da 13). Nada verde, nada de sombra preta, nada de
brasa ou partícula dourada, nada de bala, tiro ou sangue. **Cara própria:** traço de lápis (grafite) + a **luz amarela da lâmpada** da garagem,
a única luz quente. O amarelo é o da lâmpada (poça de luz), nunca brilho dourado.

---

## 0. O que acontece, em uma linha por bloco

| Bloco | Quando | Duração | Pulável | Toca quantas vezes |
|---|---|---|---|---|
| **V — Vitória final** | 1ª vitória da escola sobre o John (sem o marco `cena_vitoria_final`) | **19,4 s** | sim, a partir de 0,3 s | 1 vez por save |
| **K — Créditos** | logo depois do V (ou do pulo do V) | **24,0 s** | sim, a partir de 0,3 s | 1 vez por save (rever: decisão D5) |
| **E — Volta ao dojo** | logo depois dos créditos | **2,6 s** preso + 0,8 s com controle | sim (clique) | 1 vez por save |
| **Dojo depois** | toda estadia no dojo com o marco | — | — | sempre: John na esteirinha, foto na parede |
| **Revanche** | clicar no John na esteirinha | versão curta da 11a | — | quantas quiser, sem prêmio |
| **Menu** | com o marco | — | — | sempre: a foto na parede do dojo do menu |

**Marco e prêmio gravados no 1º quadro do V** (`grants`): `cena_vitoria_final`, a foto (`school.final_photo`), o título ATÉ ONDE CHEGAMOS.
Pular, fechar o jogo no meio ou assistir tudo dão o **mesmo save** (critério 9). Nenhum número de poder muda (prêmio 0, como na 11a).

---

## 1. O ponto de partida (o fim da luta)

A luta acaba do jeito de sempre (11a §6.5): congela no golpe decisivo, letreiro K.O. / TEMPO! e gongo. **No lugar da janela de prêmio** da 11a
(`final_prize_title`/`_line`) entra o V. As três formas de vencer chegam ao mesmo V3:

| Como venceu | Estado do John no fim da luta | Ajuste no V1–V3 |
|---|---|---|
| K.O. (todas as artes de pé) | `old_ko_sit_hold`: sentado na esteirinha, mão no chão e no joelho | nenhum (é o caso base) |
| Finalização (JJ) | `old_tap_out` → no chão | **V1 começa com `old_ground_to_sit`** (0,0–0,6 s, NOVA): ele se senta. Daí igual ao K.O. |
| Pontos (`TEMPO!`) | de pé, `old_stand_arms_low` nas marcas | V2: a mão estendida vai na **altura do peito**; V3: ele pega a mão **sem levantar** (aperto firme, 1 balanço). Mesmos tempos |

---

## 2. V — Vitória final (19,4 s, 1 vez por save)

Palco: **arena do dojo** (`arena_dojo`, a mesma da luta), depois **corte para a parede da garagem**, depois a **página em branco**.
John em (346,318) nas marcas da esteirinha; discípulo em (296,318). Janela de cena (128,52,384,272) com pilares e faixas `ink` (a do Reencontro).
Vozes: John `first_old` (~145 Hz, 24 c/s); discípulo `disciple` na altura do nome dele (220/260/300 Hz, 30 c/s), timbres que já existem.

| # | Tempo | Câmera | O que acontece | Pose [PER] (NOVA em negrito) | Fala | Som |
|---|---|---|---|---|---|---|
| **V1** O fôlego | 0,0–2,0 | a imagem fecha na janela 1x (0,4 s); HUD sai junto | O John, sentado na esteirinha sob a lâmpada, recupera o fôlego (peito sobe 1 px, 2 fps). O discípulo baixa a guarda. Ninguém comemora | John `old_ko_sit_hold`; discípulo **`fight_player_guard_down`** (1 quadro: guarda caída, ombros soltos) | — | `lamp_hum`; **`breath_old`** ×2 (NOVO) |
| **V2** A mão | 2,0–3,6 | janela 1x | O discípulo dá um passo curto (8 px) e **estende a mão** para ele. **0,8 s parados**: o John olha a mão (olhos descem 2 px) | discípulo **`fight_player_offer_hand`** (2 quadros: braço desce, mão aberta para baixo); John `old_ko_sit_hold` com o olhar na mão | — | 1 passo; couro |
| **V3** Ele aceita | 3,6–5,4 | janela 1x | Ele ergue a mão e pega a do discípulo. O discípulo puxa; o John **levanta** e fica de pé **nas marcas**, as mãos ainda dadas | John **`old_sit_reach`** (2 q, 0,3 s) → **`old_rise_pulled`** (4 q, 0,7 s); discípulo **`fight_player_pull_up`** (3 q, junto) → os dois em **`handclasp`** | — | `glove_rub`; passo pesado; `breath_old` |
| **V4** "essa eu não te ensinei." | 5,4–8,6 | janela 1x | Com a mão ainda presa, ele olha o discípulo e sorri de leve. Fala | John **`old_handclasp`** rosto `smile` | `fim_ensinei` (John, 23 c) | blips `first_old` |
| **V5** "você ensinou quem me ensinou." | 8,6–11,8 | janela 1x | O discípulo responde. No fim da linha o John **baixa os olhos e acena uma vez** com a cabeça (1 px). 0,4 s de silêncio | discípulo **`fight_player_handclasp`** (2 q: neutro, fala); John **`old_handclasp`** quadro `nod` | `fim_ensinou` (discípulo, 29 c) | blips `disciple` |
| **V6** A lâmpada | 11,8–13,0 | **corte seco 2x** na lâmpada, região (256,30,128,92) | Só a lâmpada acesa. Em 12,6 s, **corte seco para a lâmpada da garagem**: mesmo sprite, mesmo lugar no quadro; só o fundo atrás muda (do papel do dojo para o teto da garagem). É a ponte: a mesma luz, onde tudo começou | — | — | `lamp_hum` sem parar no corte |
| **V7** A foto | 13,0–16,4 | **corte seco 2x** na parede da memória da garagem, região (172,48,192,136) | A parede como está no save (foto antiga, recorte, **foto da equipe** com o John jovem). Uma **mão** entra pela borda com a foto nova e a prende **ao lado da foto da equipe**. A mão sai. **1,4 s parado:** o John jovem e o John velho lado a lado. A foto nova fica reta, sem piada (a piada da foto torta já é da academia e do centro) | prop **`hand_pin_photo`** (mão e manga do Osmar, 3 q: entra, prende, sai); prop `final_photo` (§4) | — | `nail_knock` (uma batida, o da 6c1); `lamp_hum` |
| **V8** A escola continua | 16,4–19,4 | 2x, mesmo plano | A parede da garagem **vira papel**: o branco come a cor a partir das bordas (como a borda de papel do dojo), em 0,8 s; ficam as fotos, agora em traço de lápis, presas num **fio de lápis**. A foto nova é a única ainda na luz amarela. Ao longe, **alguém treinando**: o saco, em ritmo calmo, e uma batida seca de madeira entre elas | transição [ART] | — | **`bag_hit` ao longe** (−14 dB, a cada 0,7 s) + **`post_thud`** (NOVO, madeira, −16 dB) alternando. Seguem nos créditos |

Em 19,4 s: **corte seco** para o começo do fio de fotos e entram os créditos (§3).

### 2.1 Pular o V
Clique, ESPAÇO ou ESC a partir de 0,3 s: vai direto ao **começo dos créditos** (K1), com os sons de treino já tocando. O marco, a foto e o
título já estavam gravados. (Alternativa de 1 toque só: decisão D4.)

### 2.2 Por que assim
- **V2 tem 0,8 s de nada** de propósito: o "nó na garganta" do escopo é ele olhando a mão estendida antes de aceitar.
- A troca de falas é a da direção narrativa e do escopo (§4.2). O discípulo fala **pela 1ª vez na história final**: no Reencontro a resposta dele
  foi a luta; aqui é a frase.
- O corte pela **lâmpada** (V6) liga dojo e garagem sem texto e sem mapa: é o mesmo objeto que acompanhou a linhagem.
- A mão do V7 é "alguém" (como na ideia do dono): manga do Osmar, mas sem corpo, porque a parede da memória fica alta demais para a folha dele.

---

## 3. K — Créditos (24,0 s, 1 vez por save)

**O que passa por trás:** o **fio das gerações**, desenhado a lápis na página em branco. Da esquerda para a direita, na ordem do
`school.roster`: a **foto antiga** (Osmar, "bem antes das histórias"), o retrato do **John jovem** (1ª entrada) e **um retrato por geração** do
save (as cabeças do mural da 6c2, em molduras de papel com percevejo, nome embaixo). No fim do fio, a **foto nova** (John velho + discípulo
desta campanha), a única dentro da poça amarela da lâmpada, que fica pendurada acima dela.
A câmera anda devagar para a direita, sempre na mesma altura. **Os textos ficam parados na faixa de baixo** (centrados em x 320); só o fundo
anda. A campanha atual não está no roster ainda: ela aparece só na foto nova.

| # | Tempo | Fundo (câmera anda) | Texto [ROT] na faixa | Som |
|---|---|---|---|---|
| **K1** | 0,0–3,0 | foto antiga + John jovem | logo **FIGHTCLICKER** (o do menu, 1x) | treino ao longe; **`pencil_scratch`** (NOVO) quando cada texto entra |
| **K2** | 3,0–7,0 | primeiras gerações | **DEIVITY ANDRADE** / CRIAÇÃO, DIREÇÃO E PRODUÇÃO | idem |
| **K3** | 7,0–10,0 | gerações | **HENRIQUE CORREA** / TESTES | idem |
| **K4** | 10,0–13,0 | gerações | **MATHEUS CARDOSO** / MOVIMENTAÇÕES DE PERSONAGEM E TESTES | idem |
| **K5** | 13,0–16,0 | gerações | FEITO COM GODOT ENGINE (decisão D3; sem ela, K2–K4 ganham 1 s cada) | idem |
| **K6** | 16,0–18,0 | últimas gerações | {school_name} · {n} GERAÇÕES | idem |
| **K7** | 18,0–21,5 | **a câmera para na foto nova**, sob a lâmpada | **ATÉ ONDE CHEGAMOS** (o título, 2x) | só o treino e o `lamp_hum` |
| **K8** | 21,5–24,0 | idem; nos últimos 0,8 s o papel abre para o dojo | OBRIGADO POR JOGAR. | idem |

### 3.1 Regras do fio (para caber qualquer save) [UI decide o layout com a `alinhamento-ui`]
- O fio leva **18,0 s** do começo até a foto nova, em velocidade constante, **no máximo 72 px/s** (pixel inteiro, sem tremer).
- Até 16 gerações: **1 fileira**. 17–40: **2 fileiras** (fio duplo, molduras alternadas). Mais de 40: 3 fileiras, e o nome embaixo vira
  "C{n}". Nunca some geração (critério 10: "mostram as gerações reais do save").
- Save com poucas gerações (ex.: 3): o fio é curto; a câmera anda mais devagar e o fio começa mais perto do centro. Nunca fica tela vazia.
- Cada retrato: moldura de papel (lápis cinza), percevejo, nome em `ink`. Selo "saiu por cima" do mural pode ir pequeno no canto (opcional, [UI]).
- Nenhum texto em cima de rosto: a faixa de texto fica abaixo do fio (y ≥ 290).

### 3.2 Pular os créditos
Clique, ESPAÇO ou ESC a partir de 0,3 s, com "PULAR" pequeno no canto (o de sempre das cenas): vai ao E1.

---

## 4. A foto nova (`final_photo`) [ART + PRG]

- **O que mostra:** o momento do V4–V5, os dois de pé, **mãos dadas sob a lâmpada**, em enquadramento de busto: John velho (3/4, sorriso
  leve) à direita, o discípulo vencedor à esquerda **com a aparência, a luva e o símbolo dele**. Fundo: o papel com o traço de lápis da parede de
  madeira e a poça amarela da lâmpada. Moldura de papel/madeira clara (nunca dourada).
- **Montada por código** a partir das camadas do discípulo (como o `CartazDono` e os retratos do mural) + o busto fixo do John velho. Por isso
  **o save guarda quem venceu**: `school.final_photo = {name, look, art, campaign}` [PRG/DES]. Campanhas seguintes não trocam a foto.
- **Tamanhos:** 1x na parede (~34x26, paisagem), 2x no V7 (a mesma arte ampliada), versão do menu (§7), versão do fio dos créditos.
- **Onde fica para sempre:**

| Lugar | Onde | Hover [ROT] |
|---|---|---|
| Dojo | **parede de madeira, à direita do R**, ponto novo `dojo_final_photo_spot` (proposta (262,104), [ART] confere a folga do R, do saco e do rasgo do crítico) | `objects.final_photo` |
| Garagem | parede da memória, **ao lado da foto da equipe** (é onde o V7 a prende), ponto `garage_final_photo_spot` | `objects.final_photo` |
| Academia, centro, templo | ao lado da foto antiga, como ela acompanha a escola (pontos novos ao lado dos `*_photo_spot`) | `objects.final_photo` |
| Janela MURAL | a entrada do discípulo vencedor (quando a campanha dele terminar) ganha a linha extra `mural_beat_john` | — |
| Menu | §7 | — |

Ordem de corte se pesar (escopo §8): academia/centro/templo saem primeiro; **dojo, garagem, mural e menu não saem**.
Nota sobre o dojo: a 10f1 deixou a parede do dojo sem mural para o sinal ser o único objeto com história. Depois do fim o sinal já se pagou (o
John está em cima dele); **uma** foto pequena não divide o olho. Sem mais nada na parede.

---

## 5. E — Volta ao dojo (o "jogo continua")

Vista da sala do dojo, como sempre, com duas novidades: **o John na esteirinha** (pés nas marcas, treinando no poste) e **a foto nova na parede**.
O discípulo está no alvo (saco), socando; o Osmar no ponto dele. Os sons de treino dos créditos **são** estes dois: o saco é o discípulo, a
madeira é o John.

| # | Tempo | Câmera | O que acontece | Pose [PER] | Som |
|---|---|---|---|---|---|
| **E1** | 0,0–0,8 | 1x, sala inteira (UI escondida) | o papel dos créditos vira o dojo (o dojo já é papel nas bordas: fusão de 0,8 s) | discípulo soco no saco (o de sempre); John **`john_old_room_train`** | `bag_hit` e `post_thud` normais |
| **E2** | 0,8–1,7 | 1x | **O discípulo para e faz o gesto pela 1ª vez:** os dois toques. É a última imagem da história (gesto-assinatura) | `fighter_gesture_short` **com as camadas do discípulo** (0,44 s, 9 fps) | `tap_glove` ×2, **0,22 s**; o `post_thud` para |
| **E3** | 1,7–2,6 | 1x | O John para no poste, **vira a cabeça para o som**, sorri de leve, e volta a treinar | **`john_old_room_look`** (2 q, 0,6 s) → `train` | — |
| **E4** | 2,6–3,4 | 1x | **o controle volta**: a UI entra em 0,3 s; o botão grande é **PASSAR O POSTO em destaque** (como a 11a deixou) | laços normais | `post_thud` volta |

- Preso só de 0,0 a 2,6 s. Clique em qualquer ponto: estado do E4 na hora (gesto conta como feito; não repete).
- Se o discípulo for de arte sem luva (sem `glove` na folha), os toques são de punho (`tap_fist`), mesmo ritmo, como o John mentor fazia.

---

## 6. O dojo depois do fim (toda estadia, em toda campanha com o marco)

| Item | Como fica |
|---|---|
| John | **na esteirinha, pés nas marcas, desde a chegada**. Laço `john_old_room_train` (soco curto no poste da amarração, 6 q a 6 fps, pausa de 1,5–3 s). Gesto curto (`john_old_room_gesture_short`) a cada 30–60 s com a sala parada, no máx. 3 por período parado, som −6 dB (regra da garagem da 6a). Nunca na frente de janela, luta, balão ou cena |
| Sinal | **a arte não muda**: o John fica em cima dela. O hover do sinal some enquanto ele está lá (o hover passa a ser o dele) |
| Foto | na parede, com hover |
| Botão grande | PASSAR O POSTO (11a); ÚLTIMA LUTA não volta |
| Hover no John | contorno de clicável do padrão da ficha + ele **vira a cabeça para o cursor** (`john_old_room_look`). Texto [ROT] `john_room_hover`, 1 linha ≤ 44 letras, rascunho: "JOHN BULLET TREINA AQUI. REVANCHE?" |
| Clique no John | **`john_old_room_ready`** (2 q, 0,25 s: ergue a guarda) → abre a prévia da revanche (§6.1). Não abre com janela, luta, cena ou balão |

O jogador **não precisa ler** nada: o contorno e o cursor dizem "clicável", e a prévia mostra os números.

### 6.1 A revanche (versão curta, sem prêmio)
| Passo | O que se vê | Cliques |
|---|---|---|
| R1 Prévia | a prévia da 11a já revelada (retrato e nome), título **REVANCHE** [ROT `rematch_title`], linha "SEM PRÊMIO. SÓ CONTA NO HISTÓRICO." [`rematch_line`], "VITÓRIAS SOBRE O JOHN: {n}" [`rematch_count`]; números honestos; botões LUTAR / VOLTAR | 1 (no John) |
| R2 Entrada | arena do dojo, **versão curta C1–C3 da 11a** (porta já emperrada, ele nas marcas, dois toques, `1º ROUND`, `LUTEM!`). Nada novo | 2 (LUTAR) |
| R3 Luta | a mesma luta da 11a (regras J1–J7) | — |
| R4a Vitória | K1–K3 da 11a (ele cai sentado). Depois **1 fala curta** dele (balão, passivo, rodízio de 3 [ROT `rematch_win_1..3`]) e a janela **REVANCHE VENCIDA** [`rematch_win_title`] com "VITÓRIAS SOBRE O JOHN: {n}" e **VOLTAR AO DOJO**. Sem dinheiro, fama, Legado ou poder | — |
| R4b Derrota | a derrota da 11a §7 inteira (faltou + motivo + fala + VOLTAR AO DOJO) | — |
| R5 Volta | sala do dojo; o John já está de novo na esteirinha, no laço | — |

Só conta em `permanent.final_john.won/lost` (critério 12: Legado e atributos iguais antes e depois). A cena V **nunca** toca na revanche.

---

## 7. O cartaz novo no menu

Com `permanent.dojo_reached` o menu já usa a **vista do dojo** (10f1 §2.3), que não desenha a parede de cartazes. Por isso o "cartaz" mora
**na parede de madeira do dojo do menu**, no mesmo lugar da foto na sala.

| Peça | O que é | Onde | Requisito |
|---|---|---|---|
| `menu_item_foto_final` [ART] | a foto nova em versão grande (~44x52): moldura de papel, percevejo, e embaixo uma tira de papel escrita a lápis **ATÉ ONDE CHEGAMOS** | proposta **(258,96)** na vista do dojo: à direita do R, à esquerda da corda do saco, fora da coluna dos botões (x 25..145) e do logo. [ART] confere a folga de 2 px | `milestone: cena_vitoria_final` |
| John no menu (D2) | o quadro parado de `john_old_room_idle` nos pés marcados da esteirinha | ponto do sinal na vista do menu | idem |

Como a foto é montada por código (§4), o menu monta a mesma imagem com o `school.final_photo` do save carregado. [PRG] registra a camada
(no `parede.json` com um campo de "vista" ou num bloco próprio da vista do dojo) e o caso novo em `menu_opcoes._requisito_ok`.

---

## 8. Resumo dos tempos

| Momento | Duração | Preso? | Pulável |
|---|---|---|---|
| V — Vitória final | 19,4 s | sim | sim (→ créditos) |
| K — Créditos | 24,0 s | sim | sim (→ E) |
| E — Volta ao dojo | 2,6 s preso | sim | sim (clique) |
| Revanche: entrada | ≤ 1,5 s (intro) | não | não (é o intro) |
| Revanche: fala na vitória | ~2 s | não | sim |

Quem pula tudo: 2 toques + 1 clique, menos de 2 s.

---

## 9. Dados (para o player de cena único)

Três arquivos, que eu monto quando o player tiver os passos novos (formato de `docs/cutscenes/formato-dados.md`):

| Arquivo | Gatilho | `grants` | `end_state` |
|---|---|---|---|
| `data/cutscenes/vitoria_final.json` | `fight_won` (`opponent: final_john`) sem o marco | marco `cena_vitoria_final`; `photo` (`final_photo` com o discípulo atual); título `ate_onde_chegamos` | vai para `creditos` |
| `data/cutscenes/creditos.json` | fim (ou pulo) do anterior | — | vai para `fim_epilogo` |
| `data/cutscenes/fim_epilogo.json` | fim (ou pulo) do anterior | — | sala do dojo, John no laço, foto na parede, PASSAR O POSTO em destaque, `return_control` |

**Passos novos que peço ao Programador** (nada de cena "na mão"):
1. `stage_cut` — troca de palco **dentro** da cena, com corte seco: `{view: "room", location: "garage", camera: {scale: 2, rect: [...]}}` (V6→V7).
2. `next_scene` — no fim (ou no pulo) toca outra cena (`vitoria_final` → `creditos` → `fim_epilogo`). Pular uma pula só ela.
3. `paper_wipe` — o branco come a cor a partir das bordas (V8) e o inverso (E1): `{dir: "in"|"out", seconds}`.
4. `credits` — monta o fio a partir do `school.roster` + `final_photo` (regras §3.1), anda a câmera e mostra a lista de `lines` com tempos.
5. `photo` já existe: acrescentar `wall: "garage"` com `slot: "garage_final_photo_spot"` e o sujeito `current_player + first_fighter_old`.
6. Atores: `first_fighter_old` em vista de sala (folhas `john_old_room_*`) e `current_player` em vista de sala usando `fighter_gesture_short`.

---

## 10. Pedidos por papel

### 10.1 Artista de Personagens [PER] (skill `padrao-personagem`, capricho do Bento/Credor; o John velho já tem as folhas `opp_john_old_*`)
**Só poses NOVAS.** Mesmo corpo, mesma luva remendada, nada verde/preto-sombra/dourado.

| Folha | Vista | Uso | Quadros | Observação |
|---|---|---|---|---|
| `opp_john_old_ground_to_sit` | luta | V1 (vitória por finalização) | 3, ~5 fps | do `ground_bottom_idle` até o `ko_sit_hold` |
| `opp_john_old_sit_reach` | luta | V3 | 2 | sentado, ergue a mão para a do discípulo; ponto `hand` por quadro |
| `opp_john_old_rise_pulled` | luta | V3 | 4 (0,7 s) | levanta puxado; a mão presa fica no ponto da mão do discípulo; termina nas marcas (346,318) |
| `opp_john_old_handclasp` | luta | V4–V5, e o caso pontos | 3: neutro, `smile`, `nod` | de pé, mão dada à altura do peito (+1 quadro "estende a mão de pé" para o caso pontos) |
| `fight_player_guard_down` | luta, corpo do discípulo | V1 | 1 | guarda caída, ombros soltos |
| `fight_player_offer_hand` | luta, corpo do discípulo | V2 | 2 (+1 na altura do peito, caso pontos) | mão aberta para baixo, para quem está sentado |
| `fight_player_pull_up` | luta, corpo do discípulo | V3 | 3 | peso para trás, em sincronia com o `rise_pulled` |
| `fight_player_handclasp` | luta, corpo do discípulo | V4–V5 | 2: neutro, fala | olhar no John |
| `john_old_room_idle` | sala 3/4, 48x72, pivô (22,67) | dojo, menu | 2 (respira) | **o John velho em vista de sala ainda não existe** |
| `john_old_room_train` | sala | dojo (laço) | 6, ~6 fps | soco curto no poste da amarração; pés nas marcas; nada voa |
| `john_old_room_gesture_short` | sala | dojo | 4 a 9 fps | `tap_frames` como o `fighter_gesture_short` |
| `john_old_room_look` | sala | E3, hover | 2 | vira a cabeça para o discípulo/cursor, sorriso leve |
| `john_old_room_ready` | sala | clique (revanche) | 2 (0,25 s) | ergue a guarda |
| busto `final_photo_john` | 3/4, busto | foto nova (§4) | 1 | sorriso leve, mão dada saindo do quadro |
| Conferir | — | E2 | — | se `fighter_gesture_short` aceita as camadas do look do discípulo (`DiscVisual`) e as luvas l1–l4; se alguma arte tem corpo próprio de luta, as 4 poses `fight_player_*` acima saem para cada corpo |

### 10.2 Diretor de Arte [ART]
- **Amostra ao dono antes da arte final** (molde da 11a): (1) a `final_photo` montada com um discípulo de exemplo, 1x e 2x; (2) o quadro V5
  (mãos dadas sob a lâmpada); (3) um quadro dos créditos (fio de lápis, retratos, a foto nova na poça amarela); (4) o dojo com o John na
  esteirinha e a foto na parede; (5) o menu com o cartaz.
- `final_photo` (moldura, fundo de papel com a parede a lápis e a poça amarela) e as versões de tamanho (§4).
- `hand_pin_photo` (mão e manga do Osmar, 3 quadros) — pode ser do Artista de Personagens se preferirem.
- Pontos: `dojo_final_photo_spot`, `garage_final_photo_spot`, os de academia/centro/templo; a parede da memória da garagem montada inteira
  para o 2x do V7.
- V8/E1: o `paper_wipe` (borda de papel que come a cor, na família da borda do dojo) e a versão a lápis das peças da parede (ou a regra do
  shader, se der: cor → grafite).
- Créditos: moldura de papel dos retratos, percevejo, o fio de lápis, a lâmpada pendurada sobre a foto nova.
- Menu: `menu_item_foto_final` e o posicionamento na vista do dojo; o John parado no menu se D2 = sim.

### 10.3 Roteirista [ROT] (registro Simples; minúsculas nas falas como as aprovadas)
| id | Onde | Rascunho / regra |
|---|---|---|
| `fim_ensinei` | V4, John | "essa eu não te ensinei." (23 c) — do escopo; só conferir caracteres e quebra |
| `fim_ensinou` | V5, discípulo | "você ensinou quem me ensinou." (29 c) — idem |
| `objects.final_photo` | hover da foto | "{disciple_name} e John Bullet.\nAté onde chegamos." (≤ 2 linhas; usa o nome guardado na foto) |
| `john_room_hover` | hover do John | "JOHN BULLET TREINA AQUI. REVANCHE?" (≤ 44 letras) |
| `rematch_title`, `rematch_line`, `rematch_count` | prévia da revanche | REVANCHE / "SEM PRÊMIO. SÓ CONTA NO HISTÓRICO." / "VITÓRIAS SOBRE O JOHN: {n}" |
| `rematch_win_title` | janela | "REVANCHE VENCIDA" |
| `rematch_win_1..3` | fala do John na vitória da revanche (≤ 20 c, verbo **ver** ou guarda) | "essa eu já vi." / "amanhã tem mais." / "a guarda melhorou." (não usar "agora sim.": é do Osmar) |
| `mural_beat_john` | linha extra no retrato do vencedor | "VENCEU JOHN BULLET" |
| `credits_*` | K1–K8 | nomes como o dono respondeu: Deivity Andrade (criação, direção, produção — ele disse "fez tudo"), Henrique Correa (testes), Matheus Cardoso ("algumas movimentações de personagem e testes"; o Roteirista decide se o "algumas" fica). `credits_godot` (D3), `credits_school` "{school_name} · {n} GERAÇÕES" (singular com 1), `title_until` "ATÉ ONDE CHEGAMOS", `credits_thanks` "OBRIGADO POR JOGAR." |

### 10.4 Programador [PRG]
- Passos novos do §9; os 3 arquivos de cena eu escrevo.
- Save (v13, campos opcionais): `school.final_photo {name, look, art, campaign}`, título na linhagem, marco. Gravados no 1º quadro do V.
- A janela de prêmio da 11a sai: **1ª vitória da escola → cena V; vitórias seguintes (revanche) → janela REVANCHE
  VENCIDA** (§6.1).
- John na sala do dojo: ator clicável com hover, laço, gesto ocioso (regra da 6a), bloqueios de clique de sempre; o hover do sinal some com ele lá.
- Menu: camada da foto na vista do dojo + `_requisito_ok` com o caso do marco.
- Sons gerados por código, originais: **novos** `breath_old`, `post_thud`, `pencil_scratch`; reusar `lamp_hum`, `glove_rub`, passos,
  `nail_knock`, `bag_hit`, `tap_glove`, `tap_fist`, vozes `first_old` e `disciple`.
- Teste: Legado, atributos, dinheiro e fama iguais antes e depois da cena e da revanche (critério 12); pular em cada bloco dá o mesmo save.

### 10.5 UI/UX [UI] (skill `alinhamento-ui`)
- Layout do fio dos créditos (§3.1) e da faixa de texto (centrada em x 320, nada em cima de rosto, nada cortado com nomes longos e 1/16/40/60
  gerações).
- Prévia e janela da revanche; hover do John; botão PASSAR O POSTO em destaque depois do E4.
- Estados do `ui_audit` (critério 15): V4 (balão), V7 (foto na garagem), créditos K2 com 3, 16, 40 e 60 gerações, K7, E2, dojo com o John e a foto
  (+ hover dos dois), prévia da revanche, REVANCHE VENCIDA, menu com o cartaz.

### 10.6 Designer [DES]
- Confirmar: revanche só conta `won/lost`; campos do `final_photo`; a regra do gesto ocioso do John (máx. 3 por período parado); se a 2ª, 3ª…
  vitória (revanche) também ganha linha no mural (recomendo **não**: só o vencedor da 1ª).

---

## 11. Capturas para conferir (em movimento)
V1, V2 (a mão parada), V3 (meio do levantar), V4, V5, V6 (os dois lados do corte da lâmpada), V7 (as duas fotos lado a lado), V8 (meio do
papel), K2, K7, E2 (os toques), E3, dojo com o John + hover, prévia da revanche, R4a, menu. Em todas: nada verde, preto-sombra, dourado,
bala, tiro ou sangue; nenhum texto cortado.

---

## 12. Decisões para o dono

| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Onde a foto é presa na cena | **Na garagem**, ao lado da foto da equipe (o John jovem e o velho lado a lado), com o corte pela lâmpada | no próprio dojo, na parede de madeira (sem ir à garagem) |
| D2 | O John aparece parado na esteirinha no menu? | **Sim** (custo quase zero: um quadro da folha de sala) | só a foto |
| D3 | Linha "FEITO COM GODOT ENGINE" nos créditos | **Sim** (pequena, crédito justo à ferramenta) | só os três nomes |
| D4 | Pular | **1 toque pula o bloco** (cena → créditos → dojo; menos de 2 s para pular tudo) | 1 toque pula tudo direto ao dojo |
| D5 | Rever os créditos depois | **Botão CRÉDITOS em OPÇÕES** depois do marco (mesmo player, só o bloco K) | não dá para rever |
