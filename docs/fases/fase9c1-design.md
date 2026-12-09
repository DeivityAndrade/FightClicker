# Fase 9c1 — Chegar ao templo: design

Designer de Jogo, 2026-12-08. Base: `fase9c-escopo.md` (§3.1, critérios 1–8, §5, §7; **decisões do dono 2026-12-08**: o templo tem de ser bem diferente
de tudo, com uma vista muito bonita, "uau"; P2–P6 como o Diretor recomendou), `fase9b-design.md` (§6 cinturão mundial, §8), `fase9b-revisao.md`
(pendências: anúncio, teto com prêmios mundiais, dica de 2ª arte; B1 já entrou), `fase8b2-design.md` (molde do local novo), `docs/codigo/mapa.md`.
Simulador: **`tools/sim/fase9c1_sim.py`** (roda em cima do `fase9b_sim.py`, **só acrescenta**). Dados: **`data/temple.json`** (novo).
**[TXT]** = texto do Roteirista (rascunhos já gravados no JSON). **[ART]** = Diretor de Arte / Artista. **[UI]** = Designer UI/UX.

## 0. A ideia em uma frase
Quem vence o **Bento** pela 1ª vez vê **"TEMPLO NA MONTANHA LIBERADO"**. Com o cinturão mundial e dinheiro aparece **MUDAR**: a escola sobe a serra
para o **Templo na Montanha**, um lugar antigo das histórias do Osmar que a escola reforma e ocupa. Lá o treino vale **×16**, chega **gente que sobe
a serra para treinar** (gerador novo, só no templo, com 4 reforços), cada aparelho ganha a **7ª melhoria**, e **4 objetos** no cenário provam que o
velho não estava mentindo. Nenhuma luta nova: como o complexo da 8b2, o templo é a **volta da vitória** da campanha.

| Peça | Quando aparece | O que faz |
|---|---|---|
| Anúncio "TEMPLO NA MONTANHA LIBERADO" | janela do cinturão mundial, 1ª vez da linhagem | troca "VOCÊ ESTÁ NO TOPO DA LIGA" |
| Aviso único (save antigo) | ao abrir um save que já tem cinturão mundial | 1 janela, 1 vez |
| MUDAR para o templo | na campanha em que o Bento foi vencido | **$500.000** → local `temple`, treino **×16** |
| Gerador `temple_climbers` | só no templo | **200B**, ×1,25, **500.000/s** + 4 reforços ×2 |
| 7ª melhoria dos aparelhos | só no templo | ×3 em cada aparelho (300B básicos, 600B o da arte) |
| Chegada | toda mudança | 1 fala do Osmar (1ª vez), sem cena |
| 4 objetos do Arco 5 | no cenário do templo | hover de 1 linha, cada um ligado a uma fala antiga do Osmar |
| Dica de 2ª arte contra o Bento | prévia do Bento, fim de carreira, janela da arte | só texto; nenhum número muda |

**Nada disso existe antes do 1º cinturão mundial da linhagem.** O templo só abre depois da última luta da campanha; por isso a foto de quem não tem
o cinturão mundial é idêntica por construção (§9).

## 1. Anúncio do templo (pendência da 9b)
- **1ª vitória da linhagem sobre o Bento** (o resumo da vitória já traz `first_world_belt: true`): a janela do cinturão mundial troca
  `belt_world_unlock` por **[TXT:temple_unlocked_title] "TEMPLO NA MONTANHA LIBERADO"** e `belt_world_soon` por **[TXT:temple_unlocked_line]**
  (rascunho: "O OSMAR JÁ SABE O CAMINHO. ELE SÓ NUNCA CONTOU"). O texto "A MUDANÇA CHEGA NA PRÓXIMA VERSÃO" não volta em lugar nenhum.
  Na mesma gravação grava o marco **`temple_notice_seen`** (para o aviso do save antigo nunca sair depois).
- **Vitórias seguintes** (`world_belt_again`): continua `belt_world_again`; a mudança é pedida pelo HUD (§2.1), sem texto novo na janela.
- **Save antigo que já tem o cinturão mundial** (`permanent.world_belts ≥ 1`) e **sem** o marco `temple_notice_seen`: **aviso único ao carregar**, no padrão
  dos avisos que o jogo já tem (o do Muay Thai liberado / "NOVO JEITO DE LUTAR"): [TXT:temple_notice_title] "TEMPLO NA MONTANHA LIBERADO" +
  [TXT:temple_notice_line] (rascunho: "VENÇA O POSTE DE NOVO E A ESCOLA SOBE A SERRA"). Fechar grava `temple_notice_seen`. Se o save está **parado no
  complexo com o Bento já vencido nesta campanha**, a linha é outra: [TXT:temple_notice_line_now] "O BOTÃO MUDAR JÁ ESTÁ NO COMPLEXO".
- O aviso não aparece por cima de luta, cena, fala, minigame ou Ronda (usa a fila de pendências do `fluxo.gd`, como os outros).

## 2. A mudança para o templo
### 2.1 Regra (mesmo caminho do centro e do complexo)
- Local novo `temple` em `temple.json → location_data` (o Programador copia para `locations.json` como **5º local** quando o requisito existir;
  com o `temple.json` ausente o jogo é o da 9b):
  `{"id": "temple", "training_mult": 16.0, "apparatus_suffix": "_temple", "move": {"id": "move_temple", "cost": 500000, "currency": "money",
  "requires": "world_belt"}}`.
- **Destino do MUDAR** = o próximo local: garagem → academia → centro → complexo → **templo**. Do templo não há destino.
- **Requisito novo `world_belt`** (`GymData.REQUISITOS`) = `cinturao_mundial()` (a escada passou do Bento **nesta** campanha). Sem ele o estado é
  `"locked"` e o botão **não existe**; com ele e sem dinheiro `"missing"`; com os dois `"ready"`. Reserva da LOJA só com o requisito do destino
  (regra da 8a2): antes do Bento = 0, nada muda.
- **Preço $500.000** < prêmio base do Bento ($600.000): vencer o Bento sempre paga a mudança. Medido: o robô tem **$2,2–2,3 milhões** ao vencer o
  Bento (§7.1); nenhuma estadia ficou sem mudar.
- **Multiplicador ×16** (cada local dobra o anterior: 1, 2, 4, 8, 16). `mult_local = training_mult × (1 + Σ gym_training_bonus)` (Ventilador, Piso,
  Catraca e Pico da forma valem lá). Com a árvore cheia: ×16 × 2,25 = **×36**.
- **HUD:** depois do Bento, com o templo disponível, o HUD pede a mudança [TXT:hud_next_move_temple] (como o centro depois do James e o complexo depois
  do Soberano). Depois de mudar: "CAMPANHA COMPLETA", como hoje.
- **Mudar nunca tira nada:** Alunos, Comissão, 5ª e 6ª melhorias e reforços continuam valendo (`location` = local **mínimo**, regra da 8b2). Os
  aparelhos trocam para o sprite `_temple` na hora, sem caixa.
- **Todo discípulo começa na garagem** (`_zerar_carreira`): o templo é por campanha, como o centro e o complexo. (Começar na academia é da 9c2.)
- **Lutas:** nenhuma. Depois do Bento a escada está completa; quem quiser enfrentar o Bento de novo faz isso na campanha seguinte, na arena mundial.

### 2.2 Chegada (sem cena)
- `mudar()` para o templo grava o marco `temple_arrival` no mesmo `salvar()`, `permanent.temple_reached = true` + `permanent.temple_campaign`
  (campanha da 1ª mudança, para a 9c2) e dispara o gatilho `temple_arrival`.
- **1ª chegada da linhagem:** [TXT:cl_primeiro_templo] (Osmar, caixa de diálogo, **pulável, ≤ 15 s**, até 3 balões), rascunho:
  "faz quarenta anos que\neu não subo essa escada." / "a vista continua igual.\neu é que mudei." Tom: lembrança, nada de mestre. Sem cena nova.
- **Voltas** (campanhas seguintes): grupo `templo_volta`, 2–3 frases de 1 balão (`repeat: rest`) [TXT].
- **A vista** (decisão do dono): é a 1ª coisa da tela. O cenário abre com a vista inteira por ~1,5 s antes do HUD voltar (o mesmo "respiro" da
  festa de chegada do centro), só na 1ª chegada. Não é cena: o jogo não para (o relógio da sala não conta enquanto a fala estiver aberta, como sempre).

## 3. Gerador novo: Gente que sobe a serra
| id | Nome (provisório) | Custo base | Crescimento | Produção (Treino/s por unidade, antes dos bônus) | Desenho |
|---|---|---|---|---|---|
| `temple_climbers` | Gente que sobe a serra (SUBIDORES) | **200.000.000.000** | ×1,25 | **500.000** | 1, 5, 12, 25 unidades |
- `custo(n) = teto3(200B × 1,25^n)` (`Economia.custo_gerador`). Produção como os outros: `500.000 × qtd × mult_reforços × (1 + passive_bonus) ×
  mult_local × Honra × bônus da arte`. Vive em `gs.elite.geradores` ou num `gs.templo` (como a Comissão vive no complexo), `location: "temple"`.
- **Quem são:** gente comum que sobe a serra para treinar com a escola (ex-alunos, veteranos, curiosos). **Não** é mestre nem animal (Fase 10).
  [ART] chegam pela escada de pedra, de casaco e mochila, e treinam no pátio.
- **Por que 200B e 500.000:** ao chegar o robô ganha **~0,8–1,1 ×10¹⁰ Treino/s** (renda total já com o ×16). A 1ª unidade custa ~20–25 s dessa renda:
  sai no **1º minuto** (p90 0:27). Cada unidade soma ~+5–10% da renda da chegada; com os reforços a renda cresce **×18–39** em 15 min (§7.1).
- Primeira tentativa: reforços pedindo 1/4/8/12 unidades (500B / 2T / 8T / 30T): só 2 saíam em 10 min. Com **1/3/6/10** e 500B / 1,5T / 4T / 12T
  saem 3–4 em 15 min, um a cada ~3–4 min, que é o que espalha as compras.

### 3.1 Os 4 reforços (mesma regra dos reforços do P1d e da Comissão; `temple.json → crew_upgrades`)
| id | Nome (provisório) | Precisa | Custo (Treino) | Efeito |
|---|---|---|---|---|
| `climb_up_1` | Corrimão novo | 1 | 500B | SUBIDORES ×2 |
| `climb_up_2` | Garrafa de café no portão | 3 | 1,5T | ×2 (×4) |
| `climb_up_3` | Lanterna na trilha | 6 | 4T | ×2 (×8) |
| `climb_up_4` | Alojamento | 10 | 12T | ×2 (×16) |
4 (e não 5, como na Comissão): a estadia típica no templo é mais curta (não há liga para esperar) e cada um continua sendo um ×2 inteiro.

## 4. Aparelhos no templo
### 4.1 Versão nova (visual) [ART]
`apparatus_suffix: "_temple"`: os 6 aparelhos com cara de templo, **mesmo papel**: saco de lona curtida na viga velha, **escadaria** no lugar da
esteira, corda de sino, e os 3 aparelhos assinatura (pera presa na rocha, boneco de corda trançada, tronco enrolado em lona). Ordem de corte (escopo
§7): reaproveitar o desenho do complexo com outra pele. Nada de dojo de filme.

### 4.2 A 7ª melhoria
Uma melhoria a mais em cada aparelho, só no templo, depois da 6ª (regra da 5ª no centro e da 6ª no complexo: `location: "temple"`, nível 7 fora do
templo volta a 6 com aviso). `melhorias_do_aparelho(id)` devolve 4 / 5 / 6 / **7**.
| Aparelho | id | Nome (provisório) | Custo (Treino) | Efeito |
|---|---|---|---|---|
| Saco | `bag_temple` | Saco de lona curtida | 300B | ×3 |
| Esteira | `treadmill_temple` | Escadaria | 300B | ×3 |
| Corda | `rope_temple` | Corda de sino | 300B | ×3 |
| Pera (Boxe) | `tech_boxing_temple` | Pera de couro na pedra | 600B | ×3 |
| Boneco (JJ) | `tech_bjj_temple` | Boneco de corda trançada | 600B | ×3 |
| Saco de chute (MT) | `tech_mt_temple` | Tronco enrolado | 600B | ×3 |
×3 é o salto de sempre; 300B/600B = ~20–50 s da renda da chegada.

## 5. Arco 5: os objetos das histórias do Osmar
Regra: cada objeto confirma uma coisa que o Osmar **já disse** numa fala que está no jogo hoje (nenhuma fala antiga muda). O hover tem **1 linha**
(≤ 44 letras, para caber sem corte). O Roteirista confere e refina; o Diretor de Arte desenha. Todos são **coisas**, nenhum é gente.
| id | Objeto no templo | Fala de origem (id, texto de hoje, quando sai) | Hover (rascunho [TXT]) |
|---|---|---|---|
| `obj_cement_sack` | um **saco de batata cheio de cimento**, duro feito pedra, ainda pendurado numa viga | `cl_compra_3`: "no meu tempo era cimento\nnum saco de batata." (compra grande, garagem) | "SACO DE BATATA COM CIMENTO. ERA VERDADE." |
| `obj_three_pins` | um **mapa velho na parede com três alfinetes** e três bilhetes de luta desbotados | `cl_primeira_derrota`: "todo mundo cai primeiro.\neu caí em três países." (1ª derrota) | "TRÊS ALFINETES. TRÊS PAÍSES. TRÊS QUEDAS." |
| `obj_post_marks` | um **poste de madeira** com três marcas gastas: de soco, de canela e de corda de pegada | `cl_arte_3`: "eu lutei de todo jeito." (escolha da arte) | "SOCO, CANELA E PEGADA. O MESMO POSTE." |
| `obj_worn_step` | um **degrau da escada de pedra afundado** no meio, de tanto alguém subir e descer | `cl_arte_4`: "no meu tempo era só\napanhar e aprender." (escolha da arte) | "UM DEGRAU GASTO. ALGUÉM SUBIU MUITO AQUI." |
- **Mínimo 3** (critério 5). Ordem de corte, se a Arte apertar: `obj_worn_step` sai primeiro (é o mais sutil). Os outros 3 não se cortam.
- **Fora de propósito:** nada de foto do Bento ou do Osmar jovem (a 9b já fechou o "poste"), nada de pergaminho, estátua de mestre ou animal.
- Pontos no manifest: `temple_obj_<id>_spot` (o [ART] posiciona longe do HUD, do caixote e do Osmar). Hover pelo mesmo caminho do recorte do Vale e do
  cartaz do James (`spot`, `hover`). Sem clique, sem prêmio: é só narrativa (critério: "o velho não estava mentindo").
- **Sem marco por objeto** nesta fase (hover não grava nada no save): mais simples e não muda nada para quem não olha.

## 6. Dica de qual 2ª arte serve contra o Bento (pendência da 9b; só texto e prévia)
### 6.1 O que o motor real diz (`fase9b_motor.gd -- so=opp_mun_champ n=200 esc=1,0.85`, 2026-12-08; melhor tática, treino ×0,85 = "faltou pouco")
| Seu jeito (principal) | Sem 2ª arte | + Boxe (Mão rápida) ×0,6 / ×0,8 | + JJ (Finalização) ×0,6 / ×0,8 | + MT (Canela) ×0,6 / ×0,8 | **Dica** |
|---|---|---|---|---|---|
| Boxe Mão rápida | 26% | — | **45 / 52** | 44 / 51 | **Jiu-jitsu** (MT quase igual) |
| Boxe Contragolpista | 43% | — | 49 / 56 | **52 / 58** | **Muay Thai** (JJ quase igual) |
| JJ Finalização | 22% | 22 / 22 | — | 22 / **28** | **Muay Thai**, fraca |
| JJ Por cima | 33% | 33 / 33 | — | 33 / 33 | nenhuma muda: **"treine mais"** (aponta MT) |
| MT Canela | 8% | **8 / 8** (não ajuda) | **25 / 31** | — | **Jiu-jitsu** |
| MT Clinch | 21% | 28 / 33 | **52 / 59** | — | **Jiu-jitsu** |
- Com treino ×1,0 todos ficam em 83–96% com ou sem plano B: a dica só pesa para quem chega "um pouco fraco", que é quem perde para ele.
- **A armadilha** que o QA da 9b achou: MT Canela com Boxe de 2ª arte fica em 8% (o Boxe não fecha luta contra a resistência dele). A dica corrige isso.
- **JJ:** perde na trocação, não no jeito (D6 da 9a, aceito). O texto é honesto: "nenhuma 2ª arte muda muito; o que pesa é o treino".

### 6.2 Onde aparece (nenhum número muda; a prévia continua honesta)
Dado: `temple.json → bento_plan_b_tip.by_type[tipo da passiva principal] = {art, weak}` (tabela §6.1).
| Onde | Quando | Texto [TXT] |
|---|---|---|
| **Prévia do Bento** (abaixo de "ELE LÊ O SEU {JEITO}…" / "PLANO B: …") | `segunda_arte_liberada()` **e** a 2ª arte da carreira ≠ a da dica (inclui "nenhuma") | `bento_tip_line` "CONTRA ELE, O PLANO B QUE MAIS AJUDA É {ARTE}"; com `weak`: `bento_tip_line_weak` "NENHUM PLANO B MUDA MUITO. O QUE PESA É O TREINO" |
| **Fim de carreira (derrota para o Bento)** | mesma condição | a mesma linha entra como 3ª dica, depois das 2 de `tip_opp_adv_legend_read` |
| **Janela da arte** (fileira 2ª ARTE, chegada à academia) | marco `world_champ_seen` na linhagem e a arte principal escolhida tem dica não `weak` | etiqueta pequena `bento_tip_choice_tag` "CONTRA O POSTE" no cartão da arte da dica (só uma etiqueta; não marca nada sozinha) |
- Quem já usa a 2ª arte da dica não vê a linha (a prévia já mostra "PLANO B: {passiva}"). Sem a 2ª arte liberada na linhagem, nada aparece (não se
  promete o que não dá para escolher).
- **Critério 6:** para as 6 combinações, a prévia do Bento ou o fim aponta a 2ª arte da tabela; prévia × real continua ≤ 5 pontos (9b: 3,2), porque
  nenhum número e nenhuma regra de luta mudam.

## 7. Números (simulador)
Robô da 9b (P1d `fim_meio` + liga nacional + complexo + ELITE + LINHAGEM + liga mundial), **4 cliques/s**, 11 jogadores × 18 campanhas por combinação,
sem 2ª arte. Na vitória sobre o Bento ele paga a mudança e fica **15 min** no templo comprando (gerador, reforços, 7ª melhoria, LOJA); depois passa o posto.
Comandos (Python do Blender, `-I`):
`SIM_N9=11 SIM_K9=18 SIM_CPS=4 python -I tools/sim/fase9c1_sim.py rodar base templo ident` e `SIM_NF=24 python -I tools/sim/fase9c1_sim.py teto`.

### 7.1 Estadia no templo (critério 4)
Todas as estadias (11 jogadores × 18 campanhas por linha; 31–42 estadias por linha, 10–11 delas a 1ª mudança da linhagem; 223 no total):
| Combinação | Dinheiro ao vencer o Bento (mín.; med) | Renda total na chegada | 1º gerador novo (med; p90; máx) | Maior intervalo sem compra nos 10 min (med; p90; máx) | Idem nos 15 min (p90; máx) | Gerador aos 5 / 10 / 15 min | Reforços aos 5 / 10 / 15 | 7ª melhoria: compradas / última (med; p90) | Renda 15 min ÷ chegada | 1 clique ÷ renda sem a mão: chegada → fim (mín.) |
|---|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | $2,23 mi; $2,24 mi | 7,9×10⁹ | 0:16; 0:24; 0:31 | 1:00; 1:22; 1:29 | 1:26; 2:15 | 8 / 14 / 19 | 1 / 2 / 3 | 1 / 6:13; 10:14 | ×20 | 198% → 200% (199%) |
| Boxe Contragolpista | $2,23 mi; $2,24 mi | 7,7×10⁹ | 0:12; 0:23; 0:41 | 1:01; 1:17; 1:32 | 1:31; 1:43 | 7 / 12 / 17 | 1 / 2 / 3 | 1 / 7:11; 9:51 | ×18 | 198% → 200% (199%) |
| JJ Finalização | $2,23 mi; $2,24 mi | 9,2×10⁹ | 0:12; 0:23; 0:32 | 0:54; 1:11; 1:19 | 2:55; 3:03 | 8 / 14 / 19 | 1 / 2 / 3 | 1 / 8:49; 13:04 | ×20 | 90% → 91% (91%) |
| JJ Por cima | $2,23 mi; $2,24 mi | 9,2×10⁹ | 0:20; 0:31; 0:40 | 0:54; 1:12; 1:22 | 2:32; 3:19 | 8 / 14 / 19 | 1 / 2 / 4 | 1 / 8:25; 13:19 | ×37 | 90% → 91% (91%) |
| MT Canela | $2,23 mi; $2,24 mi | 7,8×10⁹ | 0:09; 0:19; 0:35 | 0:54; 1:16; 1:34 | 3:24; 3:49 | 9 / 15 / 19 | 1 / 3 / 4 | 1 / 10:06; 13:08 | ×39 | 295% → 299% (270%) |
| MT Clinch | $2,23 mi; $2,24 mi | 11,3×10⁹ | 0:10; 0:25; 0:39 | 0:53; 1:11; 1:27 | 3:48; 4:07 | 10 / 18 / 19 | 1 / 3 / 4 | 1 / 9:25; 12:38 | ×39 | 295% → 299% (299%) |
- **1º gerador novo: p90 0:27, máximo 0:41** (meta ≤ 5 min). A 1ª compra de qualquer coisa sai no 1º segundo (LOJA ou gerador).
- **Tempo morto no templo: p90 ≤ 3:48 nos 15 min, máximo 4:07** (nos 10 min, p90 ≤ 1:22). Meta ≤ 10 min: folga larga. Mesmo só com aparelho,
  reforço e loja (sem contar unidade do gerador), p90 ≤ 5:28 nos 10 min.
- **Clique: 1 clique vale 91–299% da renda/s sem a mão no fim** (mínimo 91%; meta ≥ 25%). O "Grito da equipe" (P1d) põe parte da equipe no
  clique, então o clique acompanha o gerador novo.
- **Dinheiro:** menor saldo ao vencer o Bento **$2,23 milhões**; nenhuma estadia ficou sem mudar ($500.000).
- **Curva:** a renda dos 15 min fica ×18–39 a da chegada (o gerador com os reforços é a maior equipe do jogo). Como não há luta depois, é a
  "volta da vitória" (D3 da 8b2). Os 4 reforços saem em 15 min em quase todas as estadias (mediana 3–4); a 7ª melhoria sai na do aparelho que o
  robô usa (mediana 1, última ~6–10 min).

### 7.2 Nada muda antes (critério 1)
`fase9c1_sim.py ident`: o mesmo jogador (mesma semente) com o templo **ligado** e **desligado** (= robô da 9b), comparando lutas, vitórias (com o
tempo de cada uma), fim e Legado de cada campanha **até a campanha da 1ª vitória sobre o Bento, inclusive** (nela, até a vitória).
| Combinação | Jogadores iguais | Campanhas comparadas | Vitórias comparadas | Legado/campanha depois do 1º mundial (med): sem → com templo | Legado a mais na campanha do 1º mundial (med; máx) |
|---|---|---|---|---|---|
| Boxe Mão rápida | 11 de 11 | 122 | 1.142 | 23.684 → 23.684 | 0; 0 |
| Boxe Contragolpista | 11 de 11 | 132 | 1.289 | 18.029 → 18.029 | 0; 0 |
| JJ Finalização | 11 de 11 | 135 | 1.154 | 14.537 → 14.537 | 0; 0 |
| JJ Por cima | 11 de 11 | 123 | 1.098 | 18.029 → 18.029 | 0; 0 |
| MT Canela | 11 de 11 | 128 | 1.126 | 14.537 → 14.537 | 0; 648 |
| MT Clinch | 11 de 11 | 117 | 1.070 | 18.017 → 18.017 | 0; 389 |
- **66 de 66 jogadores iguais** até o 1º cinturão mundial (757 campanhas, 6.879 vitórias). Critério 1 no simulador: cumprido.
- **Depois:** a estadia no templo quase não mexe no Legado (mediana igual; no máximo +648 numa campanha, das aulas da escolinha compradas com o Treino
  do templo: a aula cresce ×1,15 por compra, então um treino ×2 rende só ~5 aulas a mais). O templo **não acelera** a linhagem: o 1º cinturão
  mundial cai na mesma campanha com e sem ele (10–13, mediana). O destino novo do Legado é a região TEMPLO da 9c2.

### 7.3 Teto com os prêmios e o ciclo mundiais (critério 7)
`SIM_NF=24 SIM_STUDY=own fase9c1_sim.py teto` = o `teto` da 2a/8b1/8b2 (força: campanha sem calendário, árvore e hall cheios, ELITE e LINHAGEM no
mapa, CENTRO cheio e vazio, 5 variantes da Ronda/minigames), **agora até o Bento**: na vitória sobre o Soberano o robô muda para o complexo (regra da
9b), recebe os prêmios mundiais (dinheiro e FAMA) e luta os 4 mundiais. **24 jogadores.** Medido **antes** de somar o gerador do templo, como o
escopo pede; e o templo não entra por construção (só existe depois da última luta da campanha, como a Comissão na 8b2).
| Combinação | cps | Pior trecho de todos (variante, CENTRO, trecho) | Pior trecho só nos 4 mundiais |
|---|---|---|---|
| Boxe Mão rápida | 4 | 6,1% (tudo_max, 1, Pião) | 6,1% (Pião) |
| Boxe Mão rápida | 3 | 6,5% (tudo_max, 1, Sabão) | 5,6% (Bento) |
| Boxe Contragolpista | 4 | 6,3% (tudo_max, 0, Cadeado) | 6,3% (Cadeado) |
| JJ Finalização | 4 | 6,9% (tudo_max, 0, Soberano) | 6,7% (Cadeado) |
| JJ Por cima | 4 | 6,6% (tudo_max, 1, Soberano) | 6,6% (Bento) |
| MT Canela | 4 | 7,5% (tudo_max, 1, James) | 6,1% (Bento) |
| MT Clinch | 4 | **9,3%** (tudo_max, 0, Sabão) | 6,4% (Bento) |
- **Pior trecho de todos: 9,3% ≤ 10%** (o mesmo trecho da 9b, 3º regional do MT Clinch; era 9,4% medido só até o Soberano). **Nos mundiais: ≤ 6,7%.**
- **Os prêmios mundiais não comem a folga:** o dinheiro mundial só compra LOJA/Comissão/reforços, que a "base" também compra; com o treino do
  complexo o ganho relativo das noites e dos minigames encolhe. **O corte reforço ×2 → ×1,5 não é preciso.**
- **Com o templo: 9,3%** (o gerador e a 7ª só existem depois do Bento, e o `ident` §7.2 mostra que o templo não muda a campanha seguinte).
- 3 cliques/s medido só no Boxe Mão rápida (6,5%) para caber no tempo da rodada; as outras 5 a 3/s ficam para o QA (`SIM_CPS=3`), como vigia. Na 8b2
  o 3/s ficou sempre na mesma faixa do 4/s.

### 7.4 Bento: prévia × real com a dica (critério 6)
A dica não muda número nem regra, então a prévia continua a da 9b. Remedido no motor real (`fase9b_motor.gd -- so=opp_mun_champ esc=1 honesta nh=200`,
treino ×0,6–1,4, tática sorteada, as 6 combinações com e sem cada 2ª arte): **pior 3,1 pontos** (meta ≤ 5).

## 8. Save (continua **v13**; só campos opcionais, sem migração)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `location` (já existe) | aceita `"temple"` | `temple` sem `cinturao_mundial()` volta para o complexo **com aviso** (gerador e reforços do templo zerados, 7ª volta a 6), no padrão de `complexo.corrigir_local_sem_cinturao` |
| `career.generators` | `temple_climbers` | int ≥ 0 | só gravado depois da 1ª compra; fora do templo é ignorado e zerado com aviso |
| `career.crew_upgrades` | `climb_up_1..4` | ids | lista de sempre; reforço sem o gerador no templo = removido com aviso |
| `career.apparatus` (nível) | nível 7 | 0..7 | 7 fora do templo volta a 6 (aviso) |
| `permanent` | `temple_reached` (bool), `temple_campaign` (int ≥ 1) | | só gravados na 1ª mudança; `temple_reached` sem `world_belts ≥ 1` = removido com aviso |
| marcos | `temple_arrival`, `temple_notice_seen` | marcos | falas e aviso saem 1 vez |
- Quem nunca vence o Bento não ganha campo nenhum. A cópia do save do dono abre sem erro e sem nada novo (critério do escopo §5).
- `tools/refatoracao/foto.gd` apaga `temple_reached` e `temple_campaign` (como faz com `elite_reached`).

## 9. Nada muda antes do cinturão mundial (critério 1)
- **Por construção:** tudo da 9c1 depende de `cinturao_mundial()` (mudança, HUD, anúncio), de `permanent.world_belts ≥ 1` (aviso), do local `temple`
  (gerador, reforços, 7ª) ou de enfrentar o Bento (dica). A árvore não ganha nó nesta fase (região TEMPLO é da 9c2), então nem as linhas de
  `arvore_mapa` mudam. Os arquivos antigos não mudam; o conteúdo novo mora em `data/temple.json`.
- **A dica** só aparece na prévia/fim do Bento e na janela da arte com o marco `world_champ_seen`: o robô da `foto.gd` nunca chega lá.
- **Simulador:** `ident` (§7.2).
- **No jogo:** `foto.gd` idêntica à main sem cinturão mundial (cada combinação).

## 10. Contrato para o Programador
### 10.1 Dados (`data/temple.json`, gravado)
Formato do `elite.json`: `location_data`, `generators[1]`, `crew_upgrades[4]`, `apparatus_upgrades[6]` (+ `arrival`, `announce`, `objects[4]`,
`bento_plan_b_tip`). Arquivo ausente = jogo da 9b. Complexo ausente = sem templo.
### 10.2 Código (ver `docs/codigo/mapa.md`; módulo novo `scripts/estado/templo.gd`, `_templo`, com repasses de 1 linha)
| Onde | O quê |
|---|---|
| `GymData` | `REQUISITOS` += `"world_belt"`; `destino_mudanca("elite")` = `temple` |
| `TemploData` (estende `EliteData`, como o `EliteData` estende o `CentroData`) | lê o `temple.json`; `absorver()` põe o gerador e a 7ª nas listas do `gs.centro` (`location "temple"`) e os reforços em `gs.dados.reforcos` |
| `academia_artes.mudar()` | para o templo: `_templo.ao_mudar_para` (marco, `permanent.temple_reached|temple_campaign`, gatilho `temple_arrival`) |
| `mudanca()` | chaves `move_*_temple` de `ui_texts.json`; `hud_next_move_temple` |
| `liga_mundial` (vitória sobre o Bento) | no resumo: `temple_unlocked: true` só com `first_world_belt` e o `temple.json`; grava `temple_notice_seen` no mesmo `salvar()` |
| `_templo.aviso_pendente() -> Dictionary` | `{}` ou `{title, line}` (save antigo, §1); `_templo.aviso_visto()` grava o marco |
| `_templo.objetos() -> Array` | `[{id, spot, sprite, hover}]` só com `local_id == "temple"` |
| `_templo.dica_bento() -> Dictionary` | `{}` ou `{art, art_name, weak, line}` (regra §6.2); `previa()` contra o Bento ganha `plan_b_tip_line`; `textos_fim()` ganha a 3ª dica; `segundas_artes_para()` ganha `bento_tip: true` no cartão certo |
| Save | §8 + validação; `foto.gd` |
| Simulador → testes | **`tests/data/fase9c1_casos.json` (já gerado** por `fase9c1_sim.py exportar`): preços do gerador (0..40, `teto3`), produção com 0–4 reforços, reforços, 7ª, mudança, `mult_local` com 0 / 0,5 / 1,25 de bônus, objetos e fala de origem, tabela da dica (6 tipos) |

## 11. Critérios de aceite da 9c1 → como provar
| # | Critério | Prova |
|---|---|---|
| 1 | Sem cinturão mundial, `foto.gd` idêntica à main | `foto.gd` (QA) + `ident` §7.2 |
| 2 | 1ª vitória sobre o Bento mostra "TEMPLO NA MONTANHA LIBERADO"; save antigo com cinturão mundial mostra o aviso 1 vez (e não de novo ao recarregar) | teste com save de teste: vencer o Bento; carregar save com `world_belts = 1` sem o marco, fechar, recarregar |
| 3 | Com cinturão mundial e $500.000, MUDAR → templo em ≤ 3 cliques; sem o cinturão o botão não existe; na 1ª tela do templo: multiplicador, aparelhos `_temple` e o gerador novo visíveis | QA + `ui_audit` (estado `f9c1_templo_chegada`) |
| 4 | 1º gerador novo em ≤ 5 min; 1 clique ≥ 25% da renda/s no fim; tempo morto no templo ≤ 10 min (p90) | §7.1 |
| 5 | ≥ 3 objetos ligados a falas antigas (fala citada); hover de 1 linha, sem corte | §5 + `ui_audit` (estado com hover de cada objeto) |
| 6 | Para cada combinação, a prévia do Bento ou o fim aponta a 2ª arte da tabela §6.1; prévia × real ≤ 5 pontos | teste das 6 combinações (`dica_bento()`); `fase9b_motor.gd honesta so=opp_mun_champ` |
| 7 | `teto` com 24 jogadores, prêmios mundiais e templo ≤ 10% | §7.3 |
| 8 | Dono aprova a amostra do templo antes do cenário completo | Produtor |
| 15–16 | `run_tests` verde; `ui_audit --estados todos --estrito` 0 problemas, `ignore` ≤ 15 | QA |

## 12. Quem faz o quê
### Roteirista (`docs/fases/fase9c1-textos.md`)
- Conferir os 4 objetos (§5) contra as falas de origem e refinar os hovers (≤ 44 letras, 1 linha). Nenhuma fala antiga muda.
- Nome final do gerador e dos 4 reforços, das 6 melhorias `_temple`, `name`/`ambience`/`move_description` do local.
- Chaves: `temple_unlocked_title|line`, `temple_notice_title|line|line_now`, `move_title_temple`, `move_effect_temple` ("TREINO x{mult} / GENTE
  SUBINDO A SERRA"), `move_no_fights_temple`, `move_arrived_temple`, `hud_next_move_temple`, `map_region_temple` (só na 9c2), `temple_obj_<id>_hover` (4),
  `cl_primeiro_templo` (≤ 3 balões, ≤ 15 s), grupo `templo_volta` (2–3), `bento_tip_line`, `bento_tip_line_weak`, `bento_tip_choice_tag`.
- Tom: lugar antigo, frio, silencioso; lembrança do Osmar; nada de mestre, urso, luta secreta (Fase 10).
### Programador
- §8, §10 inteiros; `tests/test_fase9c1.gd` com os casos (§10.2) e os critérios 1, 2, 4 (preço/ordem), 6 (tabela da dica); API para a tela em
  `docs/fases/fase9c1-api.md`; mapa atualizado. Rodar `fase9c1_sim.py` só se mudar número (o Designer é dono dos valores).
### Diretor de Arte / Artista de Personagens
- **Amostra ao dono antes do cenário completo** (critério 8; já em curso). Decisão do dono: muito diferente de tudo, **vista muito bonita**, reação "uau".
- Cenário do templo (`temple_bg` e camadas), 6 aparelhos `_temple` (pode reaproveitar o desenho do complexo com outra pele), os 4 objetos com os pontos
  no manifest, o gerador `temple_climbers` (1, 5, 12, 25; gente comum), ícone do local no mapa, caixote no ponto do local.
### UI/UX
- Janela do cinturão mundial (anúncio), aviso único do save antigo, botão MUDAR/HUD no complexo, chegada (vista por ~1,5 s + fala pulável), cartão do
  gerador e reforços na aba EQUIPE, 7ª melhoria, hovers dos objetos, linha da dica na prévia do Bento e no fim, etiqueta "CONTRA O POSTE" na janela da arte.
  Estados em `tools/ui/audit/estados_9c1.gd`; skill `alinhamento-ui` até **0 problemas**.
### QA
- Critérios §11 com save de teste (nunca o save do dono); save no complexo com o Bento vencido; save antigo com `world_belts = 1` sem o marco; save
  com `location: "temple"` sem cinturão (deve voltar ao complexo com aviso); `foto.gd` contra a main.

## 13. Decisões do Designer (revisar com o dono)
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Força do templo | **×16** (dobra, como todos os locais) | ×12 (menos salto; o templo não tem luta, então tanto faz para o ritmo) |
| D2 | Preço da mudança | **$500.000** (abaixo do prêmio do Bento: vencer sempre paga) | $1 milhão (o robô tem ~$2,2 mi; também paga) |
| D3 | Gerador | **gente comum que sobe a serra**, 4 reforços | 5 reforços como a Comissão (estadia mais longa) |
| D4 | 7ª melhoria | **sim, ×3**, no padrão da 5ª e da 6ª | sem 7ª (menos arte; o templo fica só com o gerador para comprar) |
| D5 | Objetos | **4** (saco de cimento, mapa com 3 alfinetes, poste com 3 marcas, degrau gasto) | 3 (corta o degrau) |
| D6 | Dica de 2ª arte | **prévia + fim + etiqueta na janela da arte** | só prévia e fim (sem mexer na janela da arte) |

## Resumo
- **Templo na Montanha** (local `temple`): MUDAR com o cinturão mundial e **$500.000** (o robô tem ~$2,2 mi ao vencer o Bento), treino **×16**, sem luta
  nova. Gerador **Gente que sobe a serra** (200B, ×1,25, 500.000/s) com **4 reforços ×2** e a **7ª melhoria ×3** dos aparelhos (300B/600B).
- **Estadia (4/s, 223 estadias):** 1º gerador novo p90 **0:27**; tempo morto p90 **≤ 3:48** em 15 min; 1 clique = **91–299%** da renda/s no fim.
- **Arco 5:** 4 objetos ligados a falas antigas do Osmar: saco de cimento (`cl_compra_3`), mapa com 3 alfinetes (`cl_primeira_derrota`), poste com
  3 marcas (`cl_arte_3`), degrau gasto (`cl_arte_4`). Hover de 1 linha (≤ 41 letras). Fala de chegada pulável ≤ 15 s; a vista abre a tela.
- **Anúncio:** "TEMPLO NA MONTANHA LIBERADO" na 1ª vitória sobre o Bento; aviso único para save antigo com cinturão mundial (marco `temple_notice_seen`).
- **Dica de 2ª arte contra o Bento** (só texto): Boxe Mão → JJ; Boxe Contra → MT; MT Canela e Clinch → JJ; JJ → "o que pesa é o treino". Prévia × real 3,1 pontos.
- **Nada muda antes:** 66/66 jogadores iguais até o 1º cinturão mundial. **Teto 9,3%** (prêmios mundiais dentro; mundiais ≤ 6,7%); o corte ×1,5 não é preciso.
- Save v13 só com campos opcionais. Dados em `data/temple.json`, rascunhos de texto em `ui_texts.json`, casos em `tests/data/fase9c1_casos.json`.

## Decisões do dono sobre o design (2026-12-08)
- O dono aprovou a amostra do templo ("gostei muito do fundo e do visual") e o design, com as recomendações D1 a D6.
- **O tempo passa aos poucos no templo:** o céu vai mudando devagar (manhã, tarde, pôr do sol, noite, madrugada). É só visual e não muda nenhum número.
- O Diretor de Arte tem liberdade para corrigir o que estiver mais fraco (chão de pedra e tapete).
- **Personagens e histórias "MUITO bem pensados e divertidos":** valem para os objetos do Osmar, para a gente que sobe a serra (gerador e reforços) e para as falas de chegada.
- Os objetos da arte e os do design são unificados pelo Roteirista numa lista final só.
