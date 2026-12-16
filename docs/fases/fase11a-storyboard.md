# Fase 11a — O reencontro e a última luta: storyboard (dojo, prévia, cena, luta, derrota, versão curta)

Diretor de Cutscenes, 2026-12-16. Worktree `fase-11`. Base: `fase11-escopo.md` (aprovado F1–F10 + luva igual remendada),
`docs/cutscenes/reencontro-final.md` (**v2 aprovado**, R1–R10, 21,6 s), `prancha-6b.md` (escolhas A 5–8), `gesto-assinatura.md`,
`balao-e-voz.md`, `linguagem.md` (registro **Simples**), `fase10f1-design.md` §6 (sinal), `fase10d1-storyboard.md` (molde da luta clara).
Arte de referência: `dojo_bg.png`, `fase10f_dojo_final.png`, `fase10f_dojo_sinal_x4.png` (sinal A aprovado).
Marcas: números **[DES]**, textos **[ROT]**, cenário/objetos **[ART]**, poses **[PER]**, telas **[UI]**, motor/dados/sons **[PRG]**.

**Fica de fora (11b):** cena Vitória final, foto no mural, créditos, revanche, cartaz. Aqui a vitória sobre o John usa o K.O. e a janela de
prêmio normais.

**A luta não é cutscene.** Entre `LUTEM!` e o fim o relógio anda, não há PULAR nem balão; a tela só mostra o que o motor decidiu (mesma
semente = mesmo resultado, com ou sem cena). Cenas de verdade: o Reencontro (1 vez por save), a versão curta e a fala do John na derrota.

---

## 0. O que muda do v2 aprovado (só o palco, F3)

| v2 (sala de concreto) | 11a (o próprio dojo) | Por quê |
|---|---|---|
| Sala de concreto, círculo de giz | **Arena do dojo** (`arena_dojo`): a parede de madeira de pé na página em branco, o assoalho, papel em volta. Sem torcida | F3 aprovado |
| Holofotes dos vinhetas da fase 10 | os mesmos 3 feixes, **brancos/creme** | proibido verde, dourado, brasa |
| Lâmpada da garagem em (320,62) | **igual** (mesmo sprite, mesmo zumbido), pendurada num fio que some no branco | é a única luz quente da página |
| Porta de enrolar de metal | a **mesma porta, em traço de grafite** sobre o papel, mesmo x da garagem; **o som continua o de metal** (o ouvido reconhece a garagem) | F3 |
| John para em (346,318) | para em (346,318) **em cima dos dois pés marcados da esteirinha** (o sinal do dojo, a mesma arte) | o sinal se paga |
| Luva velha | **par igual, também remendado, remendo em outro lugar** (aprovado) | a luva velha é do discípulo |
| Faixas `ink` da janela, nome na faixa de baixo | **iguais** (aprovado não mexe) | escolha 7 do dono |

Tempos, falas, cortes 2x e a ordem dos quadros **não mudam**.

---

## 1. As 7 regras do John (luta clara)

| # | Regra | Como vale aqui |
|---|---|---|
| J1 | **Dois toques = o golpe forte vem.** Entre `LUTEM!` e o fim, o John só bate as luvas antes do golpe forte, e o golpe forte só sai depois dos toques | teste no motor (critério 5). Na entrada (antes do `LUTEM!`) os toques são a assinatura dele, como sempre foram |
| J2 | **O aviso tem 3 canais, e o texto é o último.** Pose (gesto curto, luvas na altura do peito, 2 faíscas creme), som (`tap_glove` ×2, **0,22 s** entre eles, o som que o jogador mais ouviu nas 6a–6c) e só então o texto | se a régua calar o texto, pose e som continuam |
| J3 | **Tempo fixo.** Do 1º toque ao golpe: **sempre 1,0 s** [DES confirmar] | o jogador aprende o ritmo "toc, toc… pá" |
| J4 | **O golpe forte é um gancho largo, curvo.** Nunca um soco reto com rastro horizontal (nada que lembre bala ou tiro) | o arco é curvo, creme; poeira sai do pé de trás |
| J5 | **Interrupção só à vista.** Se o aviso começou e o golpe não sai, é porque o jogador fez algo que se vê (derrubou, prendeu, K.O.) | §6.4 |
| J6 | **O cenário não anda.** Na luta só a lâmpada zumbe; sem piscada, sem rasgo do crítico, sem feixe | a piscada é só do R7 |
| J7 | **K.O. e derrota à vista, primeiro e sozinhos** | também quando cai no meio do aviso |

---

## 2. O palco: arena do dojo [ART]

Tela de luta 640x360; HUD de luta em y 0..45. Lutadores nos pontos de sempre: discípulo **(296,318)** virado à direita, John **(346,318)**
virado à esquerda. Janela de cena (R2–R9): **(128,52,384,272)** com pilares e faixas `ink` (a de `linguagem.md`).

| Elemento | Posição | Observação |
|---|---|---|
| Fundo `arena_dojo_bg` | 640x360 | o dojo visto de perto: parede de madeira (com o R azul) atrás, assoalho de tábuas onde os lutadores pisam, papel e traço azul de lápis nas bordas. Parado (J6). **A parede termina antes de x 380**: o lado direito é papel, para a porta a lápis |
| Lâmpada | (320,62) | `lamp` da garagem, fio de 1 px que some no branco; poça de luz amarela no chão de ~x 250 a 400 (cobre os dois) |
| Porta de enrolar a lápis (`final_door_pencil`) | miolo x 382..463, y 154..253 | traço de grafite sobre papel; quadros: fechada, 1/3, emperrada (borda em **y 194**, altura do ombro), tranco de 1 px. Atrás dela, quando abre: o papel mais claro (`cream`), **nunca** verde nem escuro |
| Esteirinha (o sinal) | os **dois pés marcados alinhados com (346,318)** | a **mesma arte** do `dojo_sign` (esteira + poste lascado atrás, à direita dele). [ART] dá o ponto `arena_dojo_sign_spot` |
| Sem torcida, sem Osmar, sem COMPASSO | — | os dois e a lâmpada |

---

## 3. Antes da revelação: o dojo e a prévia

| Quadro | Onde | O que se vê | Som |
|---|---|---|---|
| P1 | sala do dojo | desde a chegada: o botão grande vira **ÚLTIMA LUTA** (modo `final`); **PASSAR O POSTO** menor ao lado. A esteirinha está no canto de sempre, igual (hover de sempre, sem clique) | — |
| P2 | prévia (1º clique) | retrato em **silhueta de grafite** (cinza com hachura de lápis, **nunca preta**: preto é do Mestre), título **QUEM TREINA AQUI**, números honestos, 1 linha [ROT]. Botão LUTAR | o de sempre |
| P3 | 2º clique: LUTAR | a tela de luta abre na arena do dojo e começa o R1 (1ª vez no save) ou a versão curta (§5) | — |

Antes do marco nenhum texto diz nome, bala, tiro, "primeiro" ou "mestre" (critério 3). A silhueta é a do John (mesmo corpo): quem
reconhece pela forma ganha o "é ele?" sem texto.

---

## 4. A cena Reencontro (1 vez por save, 21,6 s, pulável)

**Gatilho:** LUTAR na prévia da ÚLTIMA LUTA, sem o marco `cena_reencontro_final`. **Marco gravado no 1º quadro.** HUD escondido de R1 a R9.
**Voz do John mais velho:** timbre `first_old` = o `first` uma terça abaixo, **~145 Hz** (u·o·a·e·i ≈ 145 · 163 · 183 · 193 · 217), **24 c/s**,
1 blip a cada 2 letras, leve chiado. O discípulo não fala: a resposta dele é a luta.

| # | Tempo | Câmera | O que acontece | Pose / expressão [PER] | Fala / voz | Som |
|---|---|---|---|---|---|---|
| **R1** Entrada exagerada? | 0,0–1,6 | tela inteira | 3 holofotes **brancos** varrem a porta a lápis e a esteirinha vazia; letreiro grande **QUEM TREINA AQUI** (o `_texto_banner` 2x das entradas). **Ninguém entra.** Os feixes apagam um a um; o letreiro some com o último | discípulo `fight_player_idle` (guarda) | — | `intro_drums` que murcha; 3 estalos (`spot_off`) |
| **R2** Sobra uma lâmpada | 1,6–3,0 | a imagem fecha na janela (pilares e faixas em 0,4 s) | só a lâmpada acesa. **A poça de luz cai nos dois pés marcados, vazios.** Discípulo sozinho à esquerda. 0,5 s de silêncio | discípulo guarda | — | `lamp_hum` |
| **R3** A porta emperra | 3,0–5,0 | janela 1x | passos lentos e couro fora de quadro. A porta de grafite treme, sobe e **trava em y 194**. Vemos o John **do ombro para baixo**, luvas caídas | 4 passos (0,45 s); John `stand_arms_low` atrás da porta em (423,256) | — | `step_1`/`step_2`, `glove_rub`, `door_shake`, `door_roll`, `door_jam` + tranco de 1 px |
| **R4** O fecho, sem rosto | 5,0–6,6 | **corte seco 2x**, região (327,123,192,136) | a luva sobe e some atrás da borda; ouve-se o fecho. No 2x lê-se o **remendo da luva dele em outro lugar** | `old_gesture_slow` quadros 0–4 a 5 fps, cabeça escondida pela porta | — | `strap_rip` |
| **R5** Dois toques | 6,6–8,2 | 2x, mesmo plano | a luva desce e bate duas vezes na outra; 2 faíscas **creme**. 0,6 s de nada | quadros 5–7 no tempo normal | — | `tap_glove` ×2, **0,22 s** |
| **R6** Passa por baixo | 8,2–11,0 | **corte seco 1x** | passa por baixo da porta (a pose do discípulo na garagem), endireita e anda até a luz | `old_duck_under` (0,7 s); `old_walk` de (423,256) a (346,318), 2,1 s, 48 px/s | — | passos |
| **R7** O rosto e o nome | 11,0–13,6 | janela 1x | **ele para com os pés exatamente nas marcas da esteirinha.** A luz pega o rosto mais velho. **Só "John Bullet"**, pequeno, `cream`, na faixa de baixo (y 331, centrado em x 346). 2,6 s sem fala. 1 piscada da lâmpada. O discípulo ergue a cabeça 1 px | John `stand_arms_low`, rosto neutro (olhos no discípulo) | — | `lamp_hum` (nada novo) |
| **R8** "então vocês chegaram." | 13,6–17,6 | janela 1x | o nome some quando o balão entra. Ele baixa os olhos para o **símbolo da escola** no peito do discípulo (brilho de 2 quadros, `cream`) e, nos últimos 0,4 s, para as **luvas** do discípulo | `look_emblem` (segura 1,0 s) → `look_gloves` (olhar desce 2 px, 0,4 s) | `fim_chegaram` (21 c), voz `first_old` | blip |
| **R9** "quero ver o que aprenderam." | 17,6–20,4 | janela 1x | ele arma a guarda e sorri de leve | `old_guard` com rosto `smile` | `fim_ver` (2 linhas, 27 c), voz `first_old` | blip; couro |
| **R10** Luta | 20,4–21,6 | a janela abre para a tela inteira (0,4 s) | barras de vida com o **retrato e o nome dele**; daqui em diante o intro de sempre (`1º ROUND`, `LUTEM!`) | John `old_guard` (rosto sério) | — | `bell_start` |

Falas `fim_chegaram` e `fim_ver` são as aprovadas: o Roteirista só confere caracteres e quebra de linha, não reescreve.

### 4.1 Pular
- Clique, ESPAÇO ou ESC a partir de **0,3 s**: em 0,3 s fica o estado do R10 (John em (346,318) nas marcas, de guarda; porta emperrada ao
  fundo; lâmpada acesa; tela inteira; HUD com retrato e nome), sino, intro de sempre.
- O marco já estava gravado: a cena completa nunca volta, a prévia passa a mostrar quem ele é. Pular não muda nenhum número.

---

## 5. Versão curta (toda tentativa depois do marco, ≤ 1,5 s, dentro do `intro_seconds`)

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| C1 | 0,00 | tela inteira, HUD com retrato e nome. A porta **já está emperrada** e o John **já está nas marcas**, sob a lâmpada, braços baixos | `lamp_hum` baixo |
| C2 | 0,30–0,74 | `old_gesture_short` (os dois toques) e guarda. É a assinatura de entrada, **antes** do `LUTEM!` (J1) | `tap_glove` ×2, 0,22 s |
| C3 | 0,75–1,50 | o intro de sempre (`1º ROUND` / `LUTEM!` + sino) | `bell_start` |

Sem fala, sem janela, sem holofote. Não pulável (é o intro de toda luta). A revanche da 11b usa esta mesma versão.

---

## 6. A luta, quadro a quadro

### 6.1 Guarda (estado normal)
| Quadro | O que se vê | Som |
|---|---|---|
| G1 | `old_guard`: guarda alta, peso no pé de trás, 2 quadros a 2 fps (respira). Rosto **sério** (o `smile` foi só do R9). Os pés não saem das marcas | — |
| G2 — você acerta | `old_hit` (1 quadro, 0,12 s), número de sempre | o soco de sempre |
| G3 — ele esquiva / bloqueia | `old_dodge` / `old_block` (os de sempre do motor) | os de sempre |
| G4 — golpes comuns dele | `old_jab` e `old_cross_short`: curtos, compactos, números pequenos. **Nenhum soco comum tem arco largo** (o arco é a marca do golpe forte) | os de sempre |

### 6.2 O aviso: os dois toques (1,0 s) [DES confirma o 1,0 s]
**t = 0** é o início do aviso (T − 1,0; T = hora do golpe forte). Só começa se o motor disse que ele está livre.

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| A1 | 0,00–0,44 | `old_gesture_short`: punho recua, **toque**, separa, **toque**, com as 2 faíscas creme na altura do peito | `tap_glove` em 0,11 e 0,33 (0,22 s) |
| A2 | 0,00–0,70 (se a régua deixar) | texto **TOC, TOC.** [ROT `fight_john_taps`] sobe de cima da cabeça dele (y fixo), caminho de sempre dos avisos, some em 0,7 s. **Só no 1º aviso de cada luta** | — |
| A3 | 0,44–0,85 | `old_heavy_wind`: o ombro de trás gira para trás, o peso vai ao pé de trás, o queixo baixa (2 quadros). Lê como "carregando" | couro rangendo curto |
| A4 | 0,85–1,00 | `old_heavy_wind` quadro 3: antecipação (o braço de trás no ponto mais aberto) | — |
| — | 1,00 | **o golpe forte** (§6.3) | |

Acertar o John durante o aviso: `old_hit` **sem sair do aviso** (ele balança e continua carregando). Mostrar o aviso sumindo por um soco comum
seria mentir (J5).

### 6.3 O golpe forte: o gancho largo [DES: efeito, dano e se abre janela]
| Quadro | Tempo (desde T) | O que se vê | Som |
|---|---|---|---|
| H1 | 0,00–0,10 | `old_heavy_hook` quadro 1: o gancho fecha em arco **curvo** à altura da cabeça; arco creme de 2 px (J4); poeira do pé de trás que gira | `john_heavy` (couro + ar, grave) |
| H2 — acertou | 0,00 | o discípulo no quadro de dano de sempre; tremida de 2 px; número do motor (grande **só se for crítico**, regra do Polimento 1) | `hit_heavy` |
| H2 — bloqueado (Defensiva) | 0,00 | guarda fechada de sempre; tremida 1 px; número normal | `block` |
| H2 — esquivou (Contra-ataque) | 0,00 | o arco passa no vazio; esquiva de sempre; o contragolpe do motor, se houver | "fiu" + soco |
| H3 | 0,10–0,30 | `old_heavy_hook` quadro 2: o corpo segue o giro; volta à guarda em 0,1 s | — |

Se o Designer der uma janela depois do golpe, ela se lê pelo **corpo** (2 quadros de recuperação com a guarda baixa) e pela convenção de
números que o jogo já usa para janela aberta. Nada de partícula ou brilho dourado no John.

### 6.4 Quando o aviso começa e o golpe não sai (só à vista, J5)
| Caso | O que se vê |
|---|---|
| Não estava livre quando o aviso começaria (no chão, preso) | **não há toques**. Sem aviso, sem golpe forte |
| Derrubado no meio do aviso (Por cima) | a queda de sempre; os toques/carga param na queda; nenhum golpe forte |
| Preso no clinch no meio do aviso | o clinch de sempre; a carga morre presa; nenhum golpe forte |
| K.O. no meio do aviso | o K.O. (§6.5) primeiro e sozinho (J7) |

O texto TOC, TOC., se já saiu, termina a vida normal (cortar texto pisca). [DES] decide quais artes podem interromper; a tela segue a tabela.

### 6.5 O K.O. do John (vitória; nesta 11a com o letreiro e o prêmio normais)
| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| K1 | 0,00 | congelamento de sempre no golpe decisivo | impacto |
| K2 | 0,00–0,50 | `old_ko_sit`: ele **cai sentado** na esteirinha, uma mão no chão, a outra no joelho. Digno: sem olhos em X, sem estrelinha | queda curta |
| K3 | 0,50–fim | `old_ko_sit_hold`: sentado, olhos abertos, respira; letreiro K.O. de sempre | gongo final |

Vitória por pontos (`TEMPO!`): ele baixa a guarda (`stand_arms_low`) e fica nas marcas. A 11b começa a cena Vitória final a partir desses
estados.

### 6.6 Régua dos textos
Um aviso de texto por vez; **≥ 1,2 s** entre o fim de um e o começo do próximo; nenhum aviso com letreiro de round em tela (espera se sobrar
≥ 0,5 s, senão é descartado). Prioridade: **TOC, TOC.** > avisos comuns de sempre. Por ser só no 1º aviso de cada luta, quase nunca disputa vaga.
O aviso que importa é a pose e o som (J2).

---

## 7. A derrota que se entende (volta ao dojo, sem custo)

| Quadro | Tempo | O que se vê | Fala / som |
|---|---|---|---|
| X1 | 0,00 | o fim de sempre: K.O. do discípulo (congela, cai, letreiro) ou `TEMPO!` | gongo final |
| X2 | 0,00–0,80 | o John **não comemora**: baixa a guarda (`stand_arms_low`) nas marcas e olha o discípulo | — |
| X3 | 0,80–~2,6 | **1 fala curta** do John (balão de cena, voz `first_old`), passivo: clique completa, 2º clique fecha. Sorteada de uma lista de 3 [ROT] | blips |
| X4 | depois da fala (ou do clique) | janela de fim: **quanto faltou** ("FALTOU 23% DA VIDA DELE", [DES/ROT] formato) + **1 linha do motivo** + a dica de sempre; botão **VOLTAR AO DOJO** | — |

Motivos (rascunho [DES] define as regras, [ROT] as linhas; 1 linha, a 1ª que valer):
| Motivo | Linha (rascunho) | O que o jogador viu |
|---|---|---|
| `heavy` (golpes fortes ≥ 50% do dano) | O GANCHO DEPOIS DOS DOIS TOQUES DECIDIU | os toques e o arco largo |
| `guard` (pouco dano seu passou) | A GUARDA DELE SEGUROU QUASE TUDO | muitos bloqueios |
| `stamina` / resto | FALTOU PERNA NO 3º ROUND | a vida caindo no fim |

X2–X3 se pulam com o clique que já pula o pós-luta (a partir de 0,3 s). A derrota **não** é fim de campanha: volta ao dojo com o ÚLTIMA LUTA
no mesmo lugar ([UI/DES] se a janela ganha também TENTAR DE NOVO; com ou sem ele, da prévia à luta continuam ≤ 2 cliques).

---

## 8. Resumo dos tempos

| Momento | Duração | Pulável? | Para o jogo? |
|---|---|---|---|
| Reencontro (1 vez por save) | 21,6 s | sim, a partir de 0,3 s | só antes do relógio |
| Versão curta | ≤ 1,5 s (dentro do intro) | não (é o intro) | só antes do relógio |
| Aviso dos dois toques | 1,0 s | — | não |
| Golpe forte | 0,3 s | — | não |
| Derrota: guarda baixa + fala | ~2,6 s | sim | não |

---

## 9. Pedidos

### 9.1 Artista de Personagens [PER] (skill `padrao-personagem`, capricho do Bento/Credor)
John Bullet mais velho: **mesmo corpo da folha da 6a** (braço, perna, cabeça, calção), grisalho com barba por fazer (`g2`/`g3`), sobrancelha
mais pesada, **sem símbolo da escola**, **par de luvas igual ao velho, remendo em outro lugar** (legível no corte 2x do R4/R5). Vista de luta,
virado à esquerda (ou espelho, se servir). Nada verde, preto-sombra, dourado, bala, tiro ou sangue.

| Folha | Uso | Quadros / tempo |
|---|---|---|
| `old_stand_arms_low` | R3, R7, X2, `TEMPO!` | 1–2 (respira) |
| `old_gesture_slow` | R4–R5 | os 8 do gesto; 0–4 a 5 fps, 5–7 a 9 fps (toques a 0,22 s) |
| `old_gesture_short` | C2, aviso A1 | 4 a 9 fps; `tap_frames`, `tap_points` |
| `old_duck_under`, `old_walk` | R6 | 0,7 s; ciclo a 48 px/s |
| `old_look_emblem`, `old_look_gloves` | R8 | olhar no peito do discípulo; olhar desce 2 px |
| `old_guard` + rosto `smile` | R9 | 1 quadro de rosto |
| `old_guard` (sério), `old_hit`, `old_dodge`, `old_block`, `old_jab`, `old_cross_short` | luta | os de sempre do motor |
| `old_heavy_wind` | A3–A4 | 3 quadros (ombro de trás atrás, peso atrás, antecipação) |
| `old_heavy_hook` | H1–H3 | 2 quadros + arco **curvo** creme; poeira do pé de trás |
| `old_ko_sit`, `old_ko_sit_hold` | K2–K3 | cai sentado, digno |
| Retrato 32x32 + **silhueta de grafite** (não preta) | prévia, HUD | — |

Para a **amostra ao dono** (antes da folha completa): parado de braços baixos + guarda + retrato, **ao lado do John da 6a**, e o quadro R7 montado
(§10).

### 9.2 Diretor de Arte [ART]
- `arena_dojo_bg` (§2): o dojo de perto, parede terminando antes de x 380, papel à direita, parado. Poça de luz da lâmpada.
- `final_door_pencil`: a porta de enrolar em grafite (fechada, 1/3, emperrada em y 194, tranco), papel claro atrás.
- `arena_dojo_sign_spot`: a esteirinha **com a mesma arte** do sinal, pés marcados em (346,318).
- 3 feixes brancos para o R1 (reaproveitar os da fase 10, só a cor); faíscas creme dos toques; brilho creme do símbolo (R8).
- Sem rasgo do crítico na arena (J6).

### 9.3 Roteirista [ROT]
| id | O que | Rascunho / regra |
|---|---|---|
| `fim_chegaram`, `fim_ver` | R8, R9 | **aprovadas**; só conferir caracteres |
| `final_title_hidden` | título antes do marco (prévia, R1) | **QUEM TREINA AQUI** (aprovado F7) |
| `final_preview_line_hidden` | 1 linha da prévia antes do marco | "ELE AVISA ANTES DE BATER FORTE." (sem nome, bala, tiro, "primeiro", "mestre") |
| `final_preview_line` | 1 linha da prévia depois | "DOIS TOQUES: LÁ VEM O GANCHO." |
| `fight_john_taps` | aviso A2 | "TOC, TOC." |
| `final_defeat_1..3` | fala do John na derrota (≤ 20 c, minúsculas, registro Simples, verbo **ver** ou guarda) | "de novo." / "a guarda caiu." / "ainda não vi tudo." |
| `reason_john_heavy` / `_guard` / `_stamina`, `defeat_john_short` | motivos e "quanto faltou" | §7 |
| `final_name` | nome no HUD e na faixa | "John Bullet" (faixa: minúsculas como aprovado; HUD no padrão do HUD) |

### 9.4 Sons [PRG, gerados por código, originais]
Reusar: `intro_drums`, `lamp_hum`, `step_1/2`, `glove_rub`, `door_shake/roll/jam`, `strap_rip`, `tap_glove`, `bell_start`, `hit_heavy`, `block`.
Novos: `spot_off` (estalo de holofote, se não existir das vinhetas), `john_heavy` (gancho), timbre `first_old` (§4). Nota: o James Blindado
usa **1** `tap_glove`; o sinal do John é o **par** com 0,22 s, que ninguém mais faz.

### 9.5 Programador / UI [PRG, UI]
- Passos do player de cena na luta: `view: fight`, `frame` (janela abre/fecha), `name_card`, `light` (holofotes, piscada), `start_fight`; o
  relógio da luta parado em `-intro_seconds` enquanto a cena dura (mesma semente).
- Silhueta de grafite, título e linha na prévia; ÚLTIMA LUTA + PASSAR O POSTO no dojo; janela de derrota com "faltou" + motivo + VOLTAR AO DOJO;
  balão da fala de derrota antes da janela. `ui_audit`: prévia oculta, prévia revelada, R7 (nome na faixa), aviso TOC, TOC., derrota.
- Eu monto `data/cutscenes/reencontro_final.json` quando os passos de luta existirem (formato de `formato-dados.md`).

### 9.6 Designer [DES]
Confirmar: aviso de 1,0 s fixo; efeito do golpe forte (dano/crítico/janela); quais ações do jogador interrompem o aviso (§6.4); regras dos
motivos da derrota; formato do "quanto faltou".

---

## 10. Amostra ao dono (antes da folha completa)
1. John mais velho (parado, guarda, retrato) ao lado do John da 6a.
2. A arena do dojo com lâmpada, porta a lápis emperrada e a esteirinha.
3. **Quadro R7** montado: ele nas marcas, sob a lâmpada, "John Bullet" na faixa. (Reserva: R2, a luz nos pés vazios.)

## 11. Capturas para o QA (em movimento)
P2 (silhueta), R1, R2, R4 (2x), R7, R8, R10, C2, A1 (toques), A2 (TOC, TOC.), H1, K3, X3, X4. Conferir em todas: nada verde, preto-sombra,
dourado, bala, tiro ou sangue; nenhum texto antes do R7 com o nome.
