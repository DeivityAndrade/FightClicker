# Fase 10c1 — O VISITANTE: storyboard da luta (entrada, passiva, K.O. e derrota)

Diretor de Cutscenes, 2026-12-11. Branch `fase-10c`. Base: `fase10b-propostas.md` (proposta B), amostras aprovadas
`docs/arte/mockups/fase10b_personagens.png` e `fase10b_cenas.png` (seção B), `fase10b-design.md` §2 (o padrão da virada),
`fase10a-design.md` §13 (lençol na entrada, sinais), `docs/cutscenes/linguagem.md` e `balao-e-voz.md`, e a tela guardada do Naufrágio
(`git show naufragio-guardado:ui/luta_naufragio.gd`). Mecânica, números e ids de dados são do Designer (`fase10c1-design.md`, em paralelo):
onde este documento depende dele, está marcado **[DES]**. Falas são rascunho **[ROT]**. Peças **[ART]** (Diretor de Arte) e **[PER]**
(Artista de Personagens).

---

## 0. As 5 regras desta luta (o que o Naufrágio ensinou)

O dono reprovou o Naufrágio: "não está nada fluido esse começo de luta, não dá pra entender muito o que acontece, nem quando a gente derrota ele".
A tela guardada tinha: entrada de 6 s em 8 quadros, fundo andando em 5 camadas com paralaxe, viaduto passando, água subindo em 3 degraus com régua,
3 sinais diferentes (MARÉ SOBE!, ONDA!, MARÉ BAIXA) e um fim em que a vela cobria o navio (o K.O. sumia debaixo do espetáculo).

| # | Regra | Como vale aqui |
|---|---|---|
| R1 | **O cenário não anda durante a luta.** | O disco fica parado no alto, os postes ficam apagados, o círculo fica no chão. Só a torcida de pijama mexe, como em toda arena |
| R2 | **Um aviso de texto por vez, no máximo 2 tipos por luta.** | BOING! (todo mundo) e ESCORREGOU! (só quem agarra). A máscara escorregando é **só imagem**, sem texto |
| R3 | **A entrada termina no gongo.** | O último quadro da entrada é o nome dele; depois vem o `1º ROUND` / `LUTEM!` + sino de sempre. A luta começa onde toda luta começa |
| R4 | **O K.O. é o K.O. de toda noite, primeiro e sozinho.** | Congela, cai, APAGOU! + gongo final. Só depois disso a cena dele começa. Nada cobre o corpo caído |
| R5 | **A luz conta o resultado.** | Vitória: os postes do bairro **voltam a acender**. Derrota: o bairro **continua apagado** e o disco fica. Dá para ler sem ler nada |

Planos: só o **plano da arena 1x** (a tela de luta inteira, 640x360). Sem corte para 2x, sem zoom, sem câmera andando. Tremida só nos impactos
(o padrão da tela de luta). Tudo em pixel inteiro.

---

## 1. A arena parada (referência dos quadros)

Campo do Brejo F.C. à noite (cena B2 da amostra). Coordenadas da base 640x360, a conferir na arte final **[ART]**:

| Camada | O que tem | Estado na luta |
|---|---|---|
| Longe (y 60..200) | o morro com as casas, a caixa-d'água no alto à esquerda, **6 postes da rua descendo o morro** até o campo, a **janela da Dona Neide** (perto do campo, à direita) | postes **apagados**, janelas apagadas |
| Céu | o **disco** parado no alto, centro (x ~320, y ~48), luzinhas do aro | parado; luzinhas em 2 quadros a 2 fps (pode cortar) |
| Fundo (y 150..230) | arquibancada de madeira de 3 degraus com o bairro de pijama, o placar pintado `BREJO 0 x 0 ???`, 2 **refletores velhos** em postes de ferro | refletores **acesos em verde** (firmes) |
| Meio (chão) | o **círculo queimado** na grama (o ringue), cordas amarradas nas traves de 2 gols portáteis e em 2 estacas | parado |
| Frente | alambrado com o buraco remendado, banco de reserva com garrafão e toalha, saco de bolas | parado |

A arena tem **2 estados desenhados**: `acesa` (postes e janelas acesos, refletores apagados, sem círculo; só aparece na entrada e no fim da vitória)
e `escura` (o estado da luta). A onda dos postes é uma folha de quadros por cima, como as luzes do Ginásio do Nonato (`ginasio_rua9_lights`).

Posições: o vulto no corner da esquerda e o Visitante no da direita, nos pontos de sempre da tela de luta. O Visitante tem 112 px (com a antena),
cabe no quadro dos vilões da noite (128x136, pivô 64,130), virado para a esquerda.

---

## 2. A ENTRADA — "O BAIRRO APAGA" (relógio parado, pulável)

### 2.1 Primeira vez (na 1ª luta contra ele, vencida ou perdida): **4,0 s**

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| E1 | 0,00–0,15 | arena `acesa`: o bairro com luz, a torcida de pijama conversando, o vulto em guarda no corner. **O Visitante não está.** Guarda de clique de 0,4 s (quem vinha clicando não pula sem ver) | torcida baixa (−16 dB) |
| E2 | 0,15–1,05 | **a onda:** os 6 postes apagam um por um **da caixa-d'água até o campo**, 0,15 s cada (folha `brejo_postes`, quadros 0→6). As janelas do morro apagam junto com o poste delas. A torcida para de falar no 4º poste | 1 "tuc" de relé por poste, cada um meio tom mais grave; a torcida corta seca |
| E3 | 1,05–1,25 | escuro; os **2 refletores velhos acendem sozinhos em verde**: 1 piscada, depois firmes | zumbido elétrico curto (0,2 s) |
| E4 | 1,25–1,95 | **o disco desce** de cima da tela (y −30) até pairar baixo, atrás do ringue (y ~120, na altura da cena B1), freando no fim. Em silêncio | 1 nota grave contínua, sobe de volume e para quando ele para |
| E5 | 1,95–2,25 | **a luz de baixo liga** (cone de dither, 1 quadro) e **pinta o círculo** na grama de dentro para fora em 3 quadros (0,1 s cada). O círculo fica queimado | "fuuum" curto + estalo de grama |
| E6 | 2,25–2,85 | a **escadinha** cai do disco até o chão (2 quadros, "clank") e **ele desce** os degraus em 2 pulinhos, ajeitando o chapéu; toca o chão no centro do círculo aos 2,75 e anda até o corner dele (72 px/s, passo cômico) | clank; 2 passos de borracha ("squik") |
| E7 | 2,85–3,25 | **o gesto:** no corner, ajeita a gravata e **acena com a mão errada** (a luva de 3 dedos virada para trás). Ao mesmo tempo o disco **sobe** para o alto (y ~48) e recolhe a escadinha; o cone apaga, fica só o círculo | torcida faz "ooh" baixo |
| E8 | 3,25–4,00 | **o nome:** letreiro grande no alto (o mesmo `_texto_banner` 2x das outras entradas) com o **nome que o HUD mostra** (na 1ª luta é sempre o apelido anônimo; o nome verdadeiro só depois da 1ª vitória) e embaixo, menor, a linha 2 | 1 batida de prato |
| → | 4,00 | some o letreiro; entra o `1º ROUND` de sempre e, 0,8 s depois, **`LUTEM!` + sino** (o intro padrão de 1,5 s, `intro_seconds`) | sino de início |

- **Sem balão de fala na entrada.** O aceno com a mão errada é a piada (é a MANIA da ficha). "O gesto antes da fala": a cena funciona sem texto.
  A fala da proposta (`saudações, terráqueo\ncomum como eu.`) vai para a derrota do jogador (§5), onde há tempo.
- **Texto mínimo:** só o letreiro do nome (2 linhas). Rascunho [ROT]: anônimo `O HOMEM DA FANTASIA` / `DESCEU DO DISCO NO CAMPINHO`; com nome:
  `O VISITANTE` / `VEIO DE MUITO LONGE PARA UMA LUTA SÓ`. Até 26 caracteres por linha (fonte do letreiro, conferir na `alinhamento-ui`).
- O letreiro entra **no fim**, não no começo (diferente das outras noites): assim o jogador olha a onda e o disco, e só lê quando o personagem já
  está parado no corner. É a única mudança no fluxo de entrada da tela [DES/Programador].

### 2.2 Depois da 1ª luta (ganha ou perdida): **1,5 s**

Quem perdeu já viu a onda e o disco: a REVANCHE usa esta entrada curta. O nome do letreiro segue o HUD (anônimo até a 1ª vitória).

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| C1 | 0,00–0,40 | arena `acesa`; os postes apagam em 2 passos (3 + 3, 0,2 s cada) e os refletores acendem verdes no 2º passo | 2 "tuc" |
| C2 | 0,40–0,80 | o disco já está **parado no alto**; o cone liga e o círculo pinta em 2 quadros | "fuuum" |
| C3 | 0,80–1,00 | ele **escorrega pelo cone** até o corner (2 quadros: a pose `desce` no ar, depois a guarda) | 1 "squik" |
| C4 | 1,00–1,50 | o letreiro do nome (0,5 s); depois o intro de sempre | prato |

### 2.3 Pular
- Clique, ESC ou o botão PULAR de sempre (`_mostrar_pular(true)`), depois da guarda de 0,4 s.
- Pular vai direto para o **estado da luta** (arena `escura`, disco no alto, círculo pintado, ele em guarda) e entra o `1º ROUND`. O letreiro do nome
  é pulado junto (o nome continua no HUD).
- A entrada não muda nada na luta: o relógio está parado, a semente e o resultado já foram decididos no LUTAR.

### 2.4 Pedidos da entrada
| Para | Peça / pose |
|---|---|
| [PER] | `desce`: 2 quadros na escadinha (pé no degrau; pulinho com a mão no chapéu). Serve também no ar, no cone (C3) |
| [PER] | `gravata_aceno`: 3 quadros (ajeita a gravata; acena com a mão errada, 2 quadros). **Reusada** na derrota do jogador e na subida da vitória |
| [ART] | arena `arena_brejo` em 4 camadas, estados `acesa` e `escura`; folha `brejo_postes` (7 quadros: 0 = todos acesos … 6 = todos apagados, com as janelas de cada poste); `brejo_refletores` (apagado, piscada, verde) |
| [ART] | `ufo_disco` (~96x28, 2 quadros das luzinhas), `ufo_cone` (cone de luz em dither, sem alfa parcial fora da paleta: dither), `ufo_escada` (3 quadros: recolhida, meio, no chão), `brejo_circulo` (3 quadros pintando + o queimado final) |
| Som [Programador, `tools/sfx`] | `relay_tuc`, `ufo_hum` (grave, 0,7 s), `ufo_beam` ("fuuum"), `ladder_clank`, `rubber_step` ("squik"), `cymbal_short`. Todos originais, gerados por código |

---

## 3. A PASSIVA NA LUTA — "BORRACHA" (relógio andando)

Regra do Designer (proposta B; números no design) **[DES]**: no **1º round** o soco quica (a guarda por rounds do Nonato: dano cinza);
contra os **jeitos de agarrar** (JJ Finalização, JJ Por cima, MT Clinch) há trava parcial. A tela só mostra o que o evento já diz.

### 3.1 O que aparece, onde e por quanto tempo

| Evento | O que se vê | Onde | Dura | Texto |
|---|---|---|---|---|
| **1º acerto do vulto que quica** (todo jogador bate no 1º round: 100% das lutas) | **O momento da borracha, uma vez só:** quadro `boing` (a barriga faz onda em anéis, a luva do vulto volta, o chapéu pula 4 px) 0,15 s → quadro `mascara` (a máscara escorrega para a nuca e aparece a **pele verde** com o olho amarelo) segurado 0,45 s → quadro `arruma` (ele puxa a máscara de volta) 0,2 s → guarda | no corpo dele | 0,8 s | **BOING!** (cinza claro), acima da cabeça dele |
| Outros acertos que quicam (resto do 1º round) | número de dano **cinza** + quadro `boing` (0,15 s). Nada mais | número no lugar de sempre | 0,15 s | **BOING!** só **1 a cada 3** acertos que quicam e nunca a menos de 1,2 s do último aviso |
| Crítico que quica | igual, número cinza grande | | | igual |
| Fim do 1º round (o sino e o `2º ROUND` de sempre) | **nada novo**: o próprio `2º ROUND` avisa. Daqui para frente os números voltam a ser brancos (é isso que o jogador lê). Opcional [corte se apertar]: 1 quadro `murcha` (ombros caem, "fsss" 0,3 s) | | | nenhum |
| Acerto de agarrar que a trava segurou (`opp_block`, só JJ e Clinch) | a luva/braço do vulto **escorrega** pelo corpo dele (o mesmo quadro `boing`, sem o chapéu pular) | | 0,15 s | **ESCORREGOU!** (no lugar do aviso), mesma régua de 1,2 s |

- **Onde nasce o aviso:** no mesmo caminho do SUMIU!/ATRAVESSOU/JÁ VI! (`_numero_aviso` + ícone 16x16 acima do `_ponto_cabeca(1)`), sobe 8 px e some em
  0,7 s. **Nunca dois avisos de texto ao mesmo tempo.** Se dois caírem juntos: ESCORREGOU! ganha (é o que muda o plano do jogador), o BOING! é descartado.
- **A máscara escorrega 1 vez por luta** (no 1º acerto), e só cai de vez no K.O. (§4). Se ele for atacar dentro dos 0,8 s, o momento encurta para
  0,3 s (só o quadro `mascara`) e o golpe dele segue: a tela nunca atrasa um evento.
- **Ícone da passiva no HUD dele** (o 9x9 do cartão do adversário): a luva com 3 anéis de quique. O 16x16 é o que sobe com o aviso.
- **Som:** cada quique toca `boing` (borracha, curto, altura sorteada em ±2 semitons), a −10 dB; com o texto BOING!, a −4 dB. A máscara: `mask_fwip`.
- **O que NÃO entra:** o disco não pisca a cada golpe, o círculo não pulsa, não há régua, contador nem barra nova. A informação é o número cinza.

### 3.2 Por que dá para entender em 2 s
O 1º acerto de toda luta mostra a ideia inteira num quadro só: o soco quica, a fantasia é de borracha e embaixo tem um bicho verde. Depois disso o
jogador só precisa de uma coisa: **número cinza = quicou**. Quando o número fica branco, a borracha cedeu.

### 3.3 Pedidos da passiva
| Para | Peça / pose |
|---|---|
| [PER] | `boing` (2 quadros: impacto com a barriga em anéis e o chapéu no ar; volta), `mascara` (1 quadro, o da amostra B3 "máscara escorregou"), `arruma` (1 quadro); opcional `murcha` (1 quadro) |
| [PER] | o conjunto padrão dos vilões da noite: guarda, golpe, dano, esquiva, cansado, K.O. (3 quadros, o 3º bate no chão), vitória — no acabamento da amostra B4 |
| [ART] | ícone `adv_borracha` 16x16 e 9x9 |
| Som | `boing`, `mask_fwip`; opcional `rubber_fsss` |
| [ROT] | `BOING!`, `ESCORREGOU!` (ids do Designer, ex.: `world_boing`, `world_escorregou`) |

---

## 4. A DERROTA DELE — "A LUZ VOLTA" (o jogador vence)

O K.O. vem **primeiro e sozinho** (R4). Ele usa o fim padrão das noites: o golpe decisivo já é **O LENÇOL** (golpe da noite da 10b, §8.1: a capa
cobre o vulto, ele some e aparece do outro lado acertando). O congelamento é no impacto desse golpe.

### 4.1 O K.O. (igual na 1ª vez e depois; **não é pulável**)

| Quadro | Tempo (desde o impacto) | O que se vê | Som |
|---|---|---|---|
| K1 | 0,00–0,25 | **congela no impacto:** os dois parados, flash branco de 1 quadro, tremida de 2 px. A máscara já se solta do rosto | soco crítico + silêncio da torcida |
| K2 | 0,25–1,20 | a queda em câmera lenta (a de sempre, `_congelar` 1,1 s a 0,3): ele cai de costas; **a máscara voa** num arco de ~24 px e cai virada no chão, ao lado dele | assobio da máscara |
| K3 | 1,20 | **o corpo bate no chão:** poeira, tremida, estrelinhas girando sobre o **rosto verde** (sem máscara, o olho amarelo zonzo). **`APAGOU!`** grande no meio (o letreiro da noite) e, embaixo, **`VITÓRIA`** (sub, creme) | queda + **gongo final** (sino de fim, 3 batidas) + a torcida de pijama levanta |
| K4 | 1,20–2,20 | **nada se mexe** além das estrelinhas e da torcida. É o quadro que o jogador tem que ver. O PULAR só aparece aos 1,8 s (o jogador está clicando rápido na hora do K.O.) | aplauso |

- `APAGOU!` + `VITÓRIA` ficam na tela **até o fim da cena** (a área do letreiro bloqueia números e avisos, como já faz `_limpar_area_do_letreiro`).
- **Vitória por pontos** (sem K.O.): `TEMPO!` + sino de sempre; o vulto faz O LENÇOL no gongo (10b); ele fica `cansado`, **a máscara escorrega**
  (quadro `mascara`, segurado 0,6 s) e ele não arruma mais; letreiro do pontos da noite + `VITÓRIA`. Depois segue igual ao §4.2 a partir de V2.

### 4.2 A ida embora — 1ª vitória: **3,8 s** depois do K4 (pulável)

| Quadro | Tempo (desde K4) | O que se vê | Som |
|---|---|---|---|
| V1 | 0,00–0,80 | ele **senta** no chão, pega a máscara e **põe torta** (2 quadros). Balão curto **[ROT]** `vou contar\nlá em cima.` (21 letras, ~0,75 s escrevendo) | voz `visitor` |
| V2 | 0,80–1,30 | o disco **desce baixo** de novo atrás do ringue e a escadinha cai **ao lado dele** | ufo_hum, clank |
| V3 | 1,30–2,10 | ele sobe a escadinha de costas e, no alto, **acena com a mão errada** (reusa `gravata_aceno`) | 2 squik |
| V4 | 2,10–2,60 | o disco recolhe a escada e **sobe** até sair por cima da tela; os refletores verdes apagam | ufo_hum subindo |
| V5 | 2,60–3,50 | **os postes voltam a acender em onda, na ordem contrária** (do campo até a caixa-d'água), 0,15 s cada; a torcida de pijama comemora | "tuc" subindo de tom |
| V6 | 3,50–3,80 | a **última luz que acende é a janela da Dona Neide** (1 piscada e firme). Fim; a tela devolve para o Esconderijo (prêmios de sempre) | 1 nota alta curta |

### 4.3 Depois da 1ª vitória: **1,3 s** depois do K4
| Quadro | Tempo | O que se vê |
|---|---|---|
| V1c | 0,00–0,40 | o disco já no alto liga o cone sobre ele; ele é **puxado para cima** com a máscara na mão (pose `desce` invertida) |
| V2c | 0,40–0,80 | o disco sobe e sai |
| V3c | 0,80–1,30 | os postes acendem em 2 passos (3 + 3) e a janela da Dona Neide junto |

### 4.4 Pular
Do K4 em diante (aos 1,8 s): pular vai para o quadro final (arena `acesa`, sem ele e sem o disco, `APAGOU!` + `VITÓRIA` na tela) e sai.
O resultado e os prêmios já foram gravados no LUTAR: pular não perde nada.

### 4.5 Pedidos da vitória
| Para | Peça / pose |
|---|---|
| [PER] | `ko` padrão com o 3º quadro **sem máscara** (o rosto verde de lado, olho amarelo zonzo; as estrelinhas de sempre por cima) |
| [PER] | `senta_mascara` (2 quadros: sentado pegando a máscara; pondo torta), `sobe` (2 quadros, de costas na escada) |
| [ART] | `mascara_solta` (objeto ~20x20: 3 quadros girando no ar + 1 caída virada no chão), a janela da Dona Neide como último quadro de `brejo_postes` (ou quadro próprio) |
| [ROT] | sub `VITÓRIA` (id novo ou reuso; conferir com o Designer), fala de derrota dele `vou contar\nlá em cima.` (`<id>_lose`) |

---

## 5. A DERROTA DO JOGADOR — "O BAIRRO CONTINUA APAGADO"

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| D1 | padrão | a queda do vulto (K.O.) ou `TEMPO!` (pontos), **exatamente como em toda noite**: letreiro `SAIU MANCANDO` / a linha de derrota da noite (`lose_line`) + gongo | sino de fim |
| D2 | 0,00–0,60 depois do letreiro | o Visitante, de pé no círculo, **ajeita a gravata e acena com a mão errada** para a torcida (reusa `gravata_aceno`). A máscara continua no lugar: ele "venceu disfarçado" | torcida "ooh" |
| D3 | 0,60–2,00 | balão **[ROT]** `saudações, terráqueo\ncomum como eu.` (a fala da proposta; aqui ela faz sentido: ele acha que passou por gente) | voz `visitor` |
| D4 | 2,00–2,40 | fim. **Os postes continuam apagados, o disco continua parado no alto, o círculo continua aceso.** A tela devolve para o Esconderijo (REVANCHE e a pista do Capivarão, como hoje) | — |

- Total ~2,4 s depois do letreiro, pulável (clique/ESC/PULAR, depois de 0,6 s). Igual na 1ª vez e depois (é curta).
- Sem pose nova: tudo reuso. O contraste com a vitória (a luz volta x a luz não volta) é a leitura.

---

## 6. Voz do Visitante (timbre novo `visitor`)

"Letras certinhas demais": ele imita a fala humana sem entender o ritmo.

| Item | Valor (proposta para `balao-e-voz.md` §6 e `tools/sfx/make_sfx.gd`) |
|---|---|
| Notas | **a mesma nota em todas as vogais** (300 Hz), onda quadrada fina, sem vibrato |
| Ritmo | 24 c/s, **12 blips/s exatos** (sem variação nenhuma de tempo, diferente dos outros timbres) |
| Detalhe | cada blip termina com um "ressoar" de 15 ms meio tom acima (o eco de quem fala de dentro de uma máscara de borracha) |
| Arquivos | `voice_visitor_a/e/i/o/u.wav` (o padrão: 5 vogais, mesmo formato); gerar **depois** de todos os sons existentes (semente fixa) |

---

## 7. Resumo dos tempos

| Momento | 1ª vez (entrada: 1ª luta; ida embora: 1ª vitória) | Depois | Pulável |
|---|---|---|---|
| Entrada (até o `1º ROUND`) | 4,0 s | 1,5 s | sim (após 0,4 s) |
| Momento da borracha (1º acerto) | 0,8 s (relógio andando, não para a luta) | igual | — |
| K.O. dele (congela → APAGOU! + VITÓRIA + gongo → quadro parado) | 2,2 s | igual | não (o PULAR aparece aos 1,8 s) |
| Ida embora (disco sobe, postes reacendem) | 3,8 s | 1,3 s | sim |
| Derrota do jogador (depois do letreiro) | 2,4 s | igual | sim (após 0,6 s) |

---

## 8. Combinado com o Designer (`fase10c1-design.md`) [DES]

1. **Dados do momento** (proposta de chaves, o Designer fecha): `moment {id "ufo", when "entrance", ufo_s 4.0, ufo_s_short 1.5, exit_s 3.8,
   exit_s_short 1.3, banner_at_end true}`; `signal {bounce_text, slip_text, bounce_text_every 3, gap_s 1.2, mask_slip "first_hit"}`;
   `lines {win, lose}`. Entrada longa só na 1ª luta contra ele (vencida ou perdida); depois de qualquer luta, a curta. A ida embora longa e o nome verdadeiro
   ficam para a 1ª vitória (`won ≥ 1` só depois dela); até vencer, o nome no HUD e no letreiro é `O HOMEM DA FANTASIA`.
2. **Desafio raro "VENÇA SEM A MÁSCARA CAIR"** (proposta B) **conflita com este storyboard:** aqui a máscara **sempre cai no K.O.** (é a prova de
   que ele perdeu). Sugestão: manter a regra (vencer com 70% da vida) e trocar o título por um que não fale da máscara (ex.: `VENÇA SEM
   QUE ELE TE ALCANCE`); o Designer e o Roteirista decidem. A tela não muda.
3. **"ESCORREGOU!" é só da trava de agarrar.** A máscara escorregando não tem texto. Se o Designer quiser outro nome para a trava, a tela segue.
4. **R5 (quem chega forte):** todo jogador acerta no 1º round, então o momento da borracha aparece em 100% das lutas; se a luta acabar **antes de
   qualquer acerto que quique** (ex.: o 1º acerto já é o K.O. no 1º round), o K1 mostra o quadro `boing` no impacto e a máscara voa do mesmo jeito.
   Pedido ao Designer: medir no simulador "luta com ≥ 1 acerto que quica antes do K.O." e informar (esperado ≥ 95%).
5. **O LENÇOL** (golpe da noite da 10b) continua sendo o golpe que decide: o K1 congela nele. Nada muda no evento.
6. Nada aqui muda evento, dano, sorteio, chance ou prévia: tudo é tela, com o resultado já decidido no LUTAR.

## 9. Quem faz o quê
| Papel | O que este storyboard pede |
|---|---|
| Artista de Personagens | folha completa do Visitante (§3.3) + `desce`, `gravata_aceno`, `boing`, `mascara`, `arruma`, `ko` sem máscara, `senta_mascara`, `sobe` (opcional `murcha`) |
| Diretor de Arte | `arena_brejo` (4 camadas, `acesa`/`escura`), `brejo_postes`, `brejo_refletores`, `brejo_circulo`, `ufo_disco`, `ufo_cone`, `ufo_escada`, `mascara_solta`, ícone `adv_borracha` |
| Roteirista | letreiro do nome (anônimo e com nome), `BOING!`, `ESCORREGOU!`, `VITÓRIA`, `vou contar\nlá em cima.`, `saudações, terráqueo\ncomum como eu.`, título do desafio (item 8.2) |
| Programador / UI-UX | a entrada com o letreiro no fim (§2), os avisos com a régua de 1 por vez e 1,2 s (§3.1), o momento da borracha 1 vez por luta, o K.O. com PULAR só aos 1,8 s e o sub `VITÓRIA` (§4.1), a ida embora e a derrota (§4.2–§5), os sons e o timbre `visitor` (§6). Tudo passa pela `alinhamento-ui` (letreiro do nome, `APAGOU!` + `VITÓRIA`, balões) |
| QA | conferir os tempos da §7, "um aviso de texto por vez", o cenário parado durante a luta, a luz que volta só na vitória |
