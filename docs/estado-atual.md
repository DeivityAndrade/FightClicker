# Onde paramos (atualizado em 2026-12-07)

Documento do Produtor para retomar noutra sessão/conta. Vale sobre memórias antigas.

## Situação agora (2026-12-07, manhã): PAUSADO NO MEIO DA 9a2 (limite semanal em 95%)
O dono foi trabalhar e pediu para salvar tudo. Os agentes foram parados de propósito (limite semanal 95%; volta em 2026-12-11).

### O que está pronto e na main
| Bloco | PR | Resumo |
|---|---|---|
| Polimento 2 inteiro (P2a→P2f) | #75–#79 | Metrônomo/BUG-1, Demonstração na praça, Aparador (MT), Na Medida (Boxe), Pegada (JJ). Docs `polimento2*-*.md` |
| Escopo da Fase 9 | #80 | `docs/fases/fase9-escopo.md` + decisões do dono no fim (D7: tela de configurações só na Fase 13) |
| 9a design | #80 | `docs/fases/fase9a-design.md` (2ª arte como plano B, LINHAGEM 33 mil, decisões D1–D8 do dono no fim) |
| 9a1 (motor + travas do Açougueiro) | #80 | trava vale na passiva inteira; Açougueiro: Contragolpista 44,7%, Finalização 33,2%, Clinch 0,85 → 32,9% (QA aprovado no reteste, Diretor aprovou) |
| **9a2 — só a LÓGICA** | este PR | 2ª arte como plano B, região LINHAGEM, mentor que ensina, prévia honesta (OBS-3: "METADE" saiu), minigame com 2 artes, save v13. `run_tests` todo verde, `test_fase9a2` 151/151, foto idêntica para quem não compra a 2ª arte (só muda a região escondida no mapa). Textos (`fase9a2-textos.md`) e ícones (`fase9a2-arte.md`) também |
| 9b conceito e mockups | este PR | `docs/fases/fase9b-conceito.md` (3 propostas de campeão, nomes da liga aprovados pelo dono) e `docs/arte/mockups/fase9b_campeoes.png` + `_A/_B/_C.png` |

### O que NÃO está pronto (fazer nesta ordem)
1. **Telas da 9a2 — pela metade, na branch `fase-9a2-telas-wip`** (não está na main: não passou no verificador de alinhamento).
   O UI/UX parou no meio. Já mexidos: `ui/janela_arte.gd`, `janela_previa.gd`, `cartao_passiva.gd`, `cartao_adversario.gd`, `tela_luta.gd`,
   `janela_mural.gd`, `janela_mapa.gd`, `janela_vitoria.gd`, `fluxo.gd` e novos `ui/busto_mentor.gd`, `ui/janela_fala_mentor.gd`.
   Falta: terminar (lista no §13 [UI] do `fase9a-design.md` e no `fase9a2-api.md`), criar `tools/ui/audit/estados_9a2.gd`, rodar
   `ui_audit --estados todos --estrito` até **0 problemas / ignore 12**, `run_tests` verde. Na hora de retomar: `git merge refs/heads/fase-9a2-telas-wip`
   na branch nova da 9a2 (a partir da main) e mandar o UI/UX continuar.
   - Pendência anotada: o Programador encurtou 5 nomes/descrições de nós da LINHAGEM (limite 16/44 letras); o UI/UX vê se o cartão comporta as versões longas.
2. **QA da 9a2** (`fase9a2-qa.md`) → **revisão do Diretor** (`fase9a2-revisao.md`) → PR.
3. **9b — Liga mundial:**
   - **O dono precisa escolher o campeão mundial** entre A "O Poste" (Ladislau Prumo, recomendado), B "O Mesmo Cara" (Genésio Escala) e C "A Massa" (Cirilo Traço).
     Ver a imagem `docs/arte/mockups/fase9b_campeoes.png`. Ele pediu os mockups e ainda não respondeu.
   - Nomes aprovados: LIGA MUNDIAL, ESTÁDIO DAS MIL BANDEIRAS, MUNDOVISÃO, adversários Cadeado (Cássio Trinco), A Maré (Marisol Maré), O Pião (Bartolomeu Eixo), reserva A Costureira (Ofélia Rebite).
   - O design (`docs/fases/fase9b-design.md`) **é só o cabeçalho**: o Designer foi parado. Arquivos dele também incompletos: `data/league_world.json`,
     `tools/sim/fase9b_sim.py`, `fase9b_motor.gd`, `fase9b_vetores.json`. Recomeçar o Designer (pode aproveitar ou refazer).
   - Regras herdadas para a 9b: medir toda trava nova no motor real; nunca mexer na força total do Açougueiro; critério 6 (tempo até o campeão) medido de novo (28% aceito; hoje 22%).
4. Depois: 9c (templo na montanha, local 5) e 9d/9e (Gato Preto mundial) em paralelo; então Fases 10–14 (ver `docs/roadmap.md`).

### Pendências com o dono (testes)
- Jogar os 4 minigames novos (Demonstração, Aparador, Na Medida, Pegada) e o save `-Campeao` (o Açougueiro ainda parece chefe final? a Finalização dá vontade de tentar de novo?). Roteiros no fim de `polimento2f-revisao.md` e `fase9a1-revisao.md`.
- Na Pegada: observar se a ponta vermelha da faixa no pé da barra parece "zona ruim" (A1 da revisão).

### Lições desta rodada
- Não pedir ao Designer para mudar arquivos de teste (`tests/data/*`) enquanto o QA está rodando (deu falso vermelho na 9a1).
- Ver a captura de verdade antes de aceitar arte: o nó da Pegada parecia caveira e o braço do Osmar estava errado (o dono percebeu).

## Situação agora (2026-11-26, noite): RONDA 2a2 FECHADA
A **Ronda 2a2** (o chefe **Apagão**, Nélson Volt) foi integrada na main. QA aprovado (`docs/fases/ronda2a2-qa.md`) e Diretor aprovado (`docs/fases/ronda2a2-revisao.md`).
- **Destrave:** lenda 5, os 3 bandidos vencidos e o cinturão do Vale. Antes disso, o jogo mostra o que falta, uma coisa por vez.
- **Força:** 0,8× (420M/840M/1,24B), "mais forte, mas não tão mais forte". Abre por volta da campanha 8, vence em mediana na 2ª noite aberta e todas as artes vencem até a campanha 11.
- **Capuz:** a cada 5 min de sala (300 s). Limiares da lenda 1/10/24/42/64. O teto continua em 8,8%.
- **Prêmios:** ficha no Dossiê, capacete na prateleira, título da imprensa e cartaz no menu ("O VULTO QUE RELIGOU A LUZ").
  - O desafio "ANTES DO APAGÃO" (surpresa e K.O. até o 2º round, ~13% por tentativa) troca o capacete pelo raro aceso.
  - O mesmo desafio libera o calção FIO DESENCAPADO, que aparece na personalização do próximo discípulo.
- **Apagão:** só visual, cerca de 1 s depois do 2º round. Não muda a luta.
- **Fica para depois** (revisão): placar de `ignore` da rodada completa (26 → ≤ 15) e os estados instáveis, na abertura da 8b; passe de arte nas poses do meio (K.O. primeiro), depois do teste do dono; BUG-2 do Dossiê; refazer `ronda2a_sim.py chefe` e repetir o `teto` a cada mudança da 8b.
- **Próximo:** 8b (Nacional) com o Ringue da Lua.
- **Pendências com o dono:** testar a 2a1 e a 2a2; dizer se a capa do vulto ainda lembra morcego; confirmar D1–D12 da 8a2.
## Situação anterior (2026-11-26): RONDA 2a1 FECHADA
A **Ronda 2a1** (brigas de beco do Gato Preto) foi integrada na main. Passou no QA, com reteste, e o Diretor aprovou (`docs/fases/ronda2a1-revisao.md`).
- **Brigas:** 3 bandidos (Zeca Estepe, Fio e Seu Pé de Cabra), com nome escondido até a vitória. Usam o motor de luta na arena do beco, com o vulto de capuz e capa de lona.
- **Esconderijo:** quadro da noite, Dossiê, prateleira de troféus vazia, desafios e 3 estilos da noite (aparecem só na personalização). Os recortes dos bandidos vencidos ficam na parede da sala.
- **Corte:** o "Bairro agradece" baixou de +40% para **+20%** (o dono aprovou). O teto, medido com tudo junto, ficou em 8,8%.
- **Escolhas do dono:**
  - supervilão da 2a2: **Apagão** (eletricista);
  - **Capivarão** guardado para o futuro, Rei Calota de reserva;
  - no menu, só o botão em foco fica vermelho.
- **Próximo: Ronda 2a2**
  - Chefe: o Apagão. A lista do que entra está no D7 de `ronda2a1-revisao.md`.
  - Antes do elenco, mostrar ao dono uma amostra de arte do Apagão e da arena.
  - Depois vem a 8b, com o Ringue da Lua.
- **Pendências com o dono:**
  - testar a 2a1 (4 testes listados na revisão);
  - dizer se a capa nova do vulto ainda lembra morcego;
  - confirmar D1–D12 da 8a2.

## Situação anterior (2026-11-25, noite): IDENTIDADE VISUAL FECHADA
A fase **Identidade visual** (ID1–ID4) foi integrada na main pelos PRs #32 a #40 e aprovada com ressalvas pelo Diretor
(`docs/fases/identidade-revisao.md`).
- O dono escolheu a **direção C (cartaz de luta)**. O jogo inteiro usa o tema C (`docs/arte/tema-c-spec.md`).
- O **menu principal** tem a parede de cartazes, que se enche por marcos do save, a faixa animada, CONTINUAR, NOVO JOGO (com confirmação
  dupla e cópia de segurança), OPÇÕES (`user://opcoes.cfg`) e SAIR.
- O verificador ficou mais duro (`--estrito`): 0 achados em 586 estados do jogo e 16 do menu. O placar de `ignore` está em cerca de 19
  (meta 15).
- Tarefas futuras D1–D8 em `identidade-revisao.md`. Ainda depende do dono decidir se o CONTINUAR fica sempre vermelho (D4).

### Próximo: Ronda 2a do Gato Preto
Direção e prêmios em `docs/fases/ronda2-ideias.md`. Os capítulos andam junto da campanha (ver `docs/roadmap.md`):
R2a (regional) → Ringue da Lua na 8b → capítulo mundial na 9 → capítulo final na 10, com a arte marcial do Gato Preto.
Fazer antes ou junto: D2 da identidade (placar de `ignore` ≤ 15).

## Situação anterior (2026-11-25): RONDA NOTURNA FECHADA
A **Ronda Noturna do Gato Preto** foi terminada, testada pelo QA (`docs/fases/ronda-qa.md`, com reteste) e aprovada com
ressalvas pelo Diretor (`docs/fases/ronda-revisao.md`). Integrada na main pelo PR da branch `ronda-noturna`.
- Elenco completo (vulto em camadas por discípulo, faixa vermelha aprovada pelo dono; 3 ladrões), tela da Ronda, capuz no prego,
  prêmio, recortes por nível, região GATO PRETO no mapa. Audit `ronda_*`: 23 estados, 0 problemas, com checagens novas
  (margens do prêmio, ESCAPOU centrado, PREPARAR acima da placa, dica longe da borda, vulto inteiro dentro da tela).
- Falas do Osmar sobre a lenda (`cl_lenda_1..5`) cortadas desta fase e guardadas em `ronda-textos.md` para a Ronda 2.
- Pendências não bloqueantes: D2–D6 da revisão (quem só segura o botão; medir teto de 10% com tudo junto na Ronda 2; teste
  do dono com pessoa real; teste instável do QA; capturas do recorte no CENTRO).

### Ordem combinada com o dono (o Produtor escolhe o momento de cada item)
1. **Identidade visual + menu principal + varredura de alinhamento**: 3 direções em mockup (vidro pixelado estilo Apple,
   placa/lona de academia, cartaz de luta) com cores da história; **o dono escolhe**. Varredura: revisar todo `ui_align=ignore`
   (motivo escrito, nunca em botão/texto fixo), conferir centro de texto desenhado por código.
2. **Ronda 2 do Gato Preto**: noites de briga de verdade como o vulto (motor de luta), torneio clandestino "Ringue da Lua" para
   lenda alta, tensão de identidade (Osmar desconfia, James pode ligar as tramas). Opcional, relógio parado, tom mais sujo sem
   violência gráfica. Medir teto de 10% com tudo junto no simulador.
3. **8b (Nacional)**. Primeira coisa: destino do Legado que sobra.
- Ainda com o dono: confirmar D1–D12 da 8a2 e testar 8a1/8a2 (saves em `tools/teste/`).

## Situação anterior (2026-11-23) — PAUSADO NO MEIO DA RONDA NOTURNA
O dono pediu para parar tudo. Trabalho em andamento está no branch **`ronda-noturna`** (commit WIP, NÃO integrado na main;
a main tem tudo até a 8a2, PR #30). Para retomar: `git switch ronda-noturna` (ou abrir o worktree) e seguir a lista abaixo.

### O que foi feito nos últimos dias (todos na main)
- **7b2** (PR #27): 2ª passiva das 3 artes (Contragolpista, Por cima, Clinch), meta de 3 vitórias.
- **8a1** (PR #29): Liga Regional do Vale depois do Kid, 3 regionais com passiva + James Blindado, Cinturão do Vale.
- **8a2** (PR #30): Centro Raízes (mudança $25k, treino x4, Alunos da Raízes, 5ª melhoria, patrocínio, região CENTRO).
  Feita com o dono fora: ele ainda precisa CONFIRMAR as decisões D1–D12 (`docs/fases/fase8a2-revisao.md`).
- Saves de teste: `tools/teste/jogar_teste_7b2.ps1`, `jogar_teste_8a1.ps1`, `jogar_teste_8a2.ps1 -Vale | -Patrocinio`.

### Ronda Noturna do Gato Preto (em andamento, branch ronda-noturna)
- **Escopo aprovado** (`docs/fases/ronda-escopo.md`, com "Decisões do dono": lenda abre região GATO PRETO na árvore; futuro tipo de
  noite com luta contra bandidos — só o gancho de dados agora).
- **Design aprovado** (`docs/fases/ronda-design.md`: minigame "Estátua no telhado", lenda 5 níveis, região GATO PRETO 2 Tios /
  +2 dias liga / equipe +40%, rede da campanha 5). Simulador `tools/sim/ronda_sim.py`, casos `tests/data/ronda_casos.json`.
- **Textos prontos** (`docs/fases/ronda-textos.md`; gravados em `data/ronda.json`, `ui_texts.json`, `dialogos.json`).
- **Lógica pronta** (Programador): `scripts/ronda_data.gd`, `scripts/minigame_ronda.gd`, `scripts/estado/ronda.gd`,
  `tests/test_ronda.gd` 178/178. Tela provisória `ui/tela_ronda_minima.gd` (não ligada). API documentada em `docs/codigo/mapa.md`.
- **Cenário pronto** (Diretor de Arte): rua noturna, 5 camadas da lenda, capuz no prego (352,95) nos 3 locais, recortes por nível,
  HUD, região no mapa. `docs/arte/ronda-manifest.md`, direcao-visual §36, mockups `docs/arte/mockups/ronda_*.png`.
- **Amostra do vulto pronta** (`docs/arte/mockups/ronda_amostra_vulto.png`) — **o dono ainda NÃO aprovou** (estava dirigindo e mandou
  seguir; ele vai olhar depois). Faixa do vulto vermelha (troca fácil para azul: constante BAND no gerador).

### O que estava acontecendo no exato momento da pausa (os dois pararam no limite de uso, trabalho parcial no WIP)
1. **Artista de Personagens** (`tools/art/make_sprites_ronda_vulto.gd`, `tools/art/ronda_personagens.json`,
   `manifest_ronda_personagens.py`): fazendo o ELENCO completo — vulto em camadas por discípulo (+ espreitar, avançar agachado,
   congelar, visto) e os 3 ladrões (mexer no objeto, olhar/olhar falso, cair de bunda e fugir). Ele tinha acabado de começar
   (estava lendo tamanhos de pedestres do DA). Pedidos de melhoria: garras do SUSTO, capuz lendo como capuz em 1x, dobras da capa.
   Saída esperada: `docs/arte/mockups/ronda_elenco.png` e `docs/arte/ronda-personagens-manifest.md`.
2. **UI/UX**: montando a tela da Ronda, capuz na sala, prêmio, recortes por nível e a região GATO PRETO no mapa (estava nas edições
   do `ui/janela_mapa.gd`: estado `sealed` e região `black_cat` em ORDEM_REGIOES). Falta `tools/ui/audit/estados_ronda.gd` e o
   `alinhamento-ui` até 0 problemas.

### Próximos passos depois de retomar
1. Mostrar ao dono a amostra do vulto (e as imagens da Ronda) e pegar a aprovação.
2. Terminar elenco (Artista) e telas (UI/UX) — ligar personagens na tela.
3. QA (`docs/fases/ronda-qa.md`): suíte inteira `tools/run_tests.ps1`, foto contra a main, "quem não joga = igual", teto 10%.
4. Revisão do Diretor (`ronda-revisao.md`), PR e merge.
5. Depois: escopo da **8b** (Nacional). Primeira coisa: destino do Legado que sobra (recado da 8a2, em parte resolvido pela região GATO PRETO).

## Situação anterior (2026-11-22, noite)
- **Fase 8a2 fechada** (Centro Raízes), feita com o dono FORA ("siga até onde der"): depois do Cinturão do Vale, MUDAR para o centro
  ($25 mil), treino x4, gerador **Alunos da Raízes** (só no centro), 5ª melhoria dos aparelhos (só no centro), patrocínio
  **Autopeças Vale Forte** (só a partir da campanha seguinte ao 1º Cinturão do Vale, fama >= 200; +50% do prêmio por vitória, marca no
  calção; ignorar não custa nada; aviso "CHEGOU UMA PROPOSTA"), região CENTRO na árvore (3 nós, 22 mil). Nada muda até o 1º Cinturão do
  Vale. Save v13. Sem luta nova no centro até a 8b.
- **Pendente com o dono:** confirmar as 12 decisões D1–D12 do Designer (lista simples em `fase8a2-revisao.md`) e testar 8a1/8a2
  (`tools/teste/jogar_teste_8a1.ps1`, `jogar_teste_8a2.ps1 -Vale | -Patrocinio`). Ninguém ouviu a voz do James.
- Recado para a 8b: o Legado volta a sobrar depois da região CENTRO (7–18 mil na campanha 8, 22–42 mil na 10).
- **Próximo:** a Ronda Noturna do Gato Preto (entre 8a e 8b, decisão do dono) — escopo ainda não escrito; esperar o dono.

## Situação anterior (2026-11-22)
- **Fase 8a1 fechada** (Liga Regional do Vale): depois do Kid a carreira segue com 4 lutas no Clube Ferroviário (arena regional com
  ringue): Zé Bigorna (Queixo de ferro trava o K.O. de embalo), Tião Estaca (Base larga trava o Por cima), Rony Sabão (Ensaboado trava
  o Clinch) e o rival **James Blindado** (guarda fechada no 1º round; apresentação pulável ≤ 15 s e fala depois da luta conforme o
  placar da escola; continua arrogante ao perder). Campanha completa só depois do James; **Cinturão do Vale** na linhagem. Save v13.
- Dono aceitou 16,3% de diferença a 4/s (Finalização a mais lenta) e Queixo de ferro ×0. Personagens regionais ficaram no rig comum
  (dono reprovou corpos exagerados como "bizarro"); personalidade via rosto/roupa/pose é tarefa futura (E9).
- Save de teste: `tools/teste/jogar_teste_8a1.ps1` (2 dias antes do Kid; `-Contragolpista` para a 2ª passiva do Boxe).
- Docs: `fase8a-escopo.md` (8 decisões do dono), `fase8a1-design.md`, `-textos.md`, `-cutscene-james.md`, `-qa.md`, `-revisao.md`
  (aprovada com ressalvas; roteiro do dono lá).
- **Próximo: 8a2** (centro de treinamento, patrocínio pequeno, região CENTRO) — escopo já aprovado; esperar o dono testar ou mandar seguir.

## Situação anterior (2026-11-21, tarde)
- **Fase 7b2 fechada** (2ª passiva das 3 artes): Boxe **CONTRAGOLPISTA** (guarda alta, esquiva enche carga 0–3, contragolpe pode
  derrubar no 3º round; pede Contra-ataque), Jiu-jitsu **POR CIMA** (derruba e castiga no chão até o juiz parar; FORÇA + Agressivo),
  Muay Thai **CLINCH** (prende, joelhada crítica pode derrubar; FORÇA+RESISTÊNCIA + Defensivo). Escolhida no começo da carreira,
  substitui a 1ª e vale a carreira inteira. Libera com **3 vitórias pela 1ª passiva** somando a linhagem (dono reduziu de 5 para 3).
  Equilíbrio medido pela **mediana** (dono aceitou; cauda do Por cima a 3/s só em observação). Save v13.
- Letreiros de fim agora limpam os números de dano da área (vale também para os da 7b1/7a1).
- Docs: `fase7b2-design.md`, `fase7b2-textos.md`, `fase7b2-qa.md`, `fase7b2-revisao.md` (aprovada com ressalvas; roteiro do dono e
  tarefas futuras D2–D7 lá: prévia otimista contra Brutão/Dudu, medir a meta de 3 com o robô que busca a meta, arte à mão dos ícones).
- **Próximo:** esperar o dono testar a 7b ou mandar seguir para a próxima fase.

## Situação anterior (2026-11-21, manhã)
- **Fase 7b1 fechada** (Muay Thai): passiva **CANELA** (chute baixo marca a perna até 3 marcas, adversário manca, com a perna
  cheia o crítico vira **CHUTE RODADO**, que pode derrubar), crítico do clique 20% x4,1, **saco comprido de chute** (50/35/15),
  4 nós na região MUAY THAI (um é "Pé de pluma"), **Choque no compasso** (batida 0,5 s, 3º clique no tempo vira chute), liberação
  na 1ª vitória contra o Kid (fala do Osmar; save antigo com best_wins >= 6 recebe). Save v13.
- Balanço: dono pediu "as três mais ou menos na mesma %"; mediana do tempo até o Kid a ≤1% entre as artes. Na média a 4/s o
  Jiu-jitsu fica ~5% mais lento — dono: "seguir assim".
- Docs: `fase7b1-design.md`, `fase7b1-textos.md`, `fase7b1-qa.md`, `fase7b1-revisao.md` (aprovada com ressalvas; roteiro do dono lá).
- **Próximo: 7b2** (2ª passiva das 3 artes: Contragolpista, Por cima, Clinch; meta M1 de 5 vitórias pela passiva) — o dono já aprovou
  o escopo (`fase7b-escopo.md`). Esperar o dono testar a 7b1 ou mandar seguir.
- A pasta principal `E:\Fightclicker` (branch `fase-7b`) ainda tem cópias soltas e antigas do começo da 7b1, não commitadas.
  A versão certa é a do PR da 7b1. Descartar aquelas mudanças antes de usar a pasta (pedir ao dono).

## Situação anterior (2026-11-20)
- **Fase 7a2 fechada** ("Treino fora de hora"): convite do Osmar (300 s / 240 s, some em 60 s), minigames **Choque** (Boxe por
  cliques, JJ segurar/soltar; fôlego, rajada, pausa X2, finta; 6 níveis) e **Panfletagem** (sinais, FAMA), bônus **AQUECIDO** (+3%
  nos atributos na próxima luta, prévia honesta), relógio parado fora da sala (equipe só produz durante o minigame), semente do
  vulto mascarado (recorte na parede a partir da campanha 2 + boato do Osmar). Ignorar convites = jogo idêntico à main. Save v13.
  Docs: `fase7a2-design.md`, `fase7a2-textos.md`, `fase7a2-qa.md`, `fase7a2-revisao.md` (aprovada).
- **Teto de 10% dos minigames: em dias de campanha** (confirmado pelo dono em 2026-11-20; pior caso 9,2%).
- **Para o dono testar:** 7a1 e 7a2 (roteiro em `fase7a1-revisao.md` e `fase7a2-revisao.md`). Carro comprido de 2 portas fica anotado.
- **Próximo:** 7b (Muay Thai, 2ª passiva) só com ordem do dono. Poupar GPU: um Godot por vez, headless sempre que der.

## Situação anterior (2026-11-19, fim do dia)
- **Fase 7a1 fechada** (cada arte luta do seu jeito): Boxe "Mão rápida" (embalo, K.O. cedo, cansa no 3º round), Jiu-jitsu
  "Finalização" (barra de pegada, queda, chão, FINALIZOU!, especial "SUPER PEGADA!"), arena da liga **GINÁSIO ALVORADA** (opção A),
  prévia honesta (±2 pontos), sem arte idêntico. Docs: `fase7a-escopo.md` (§8 decisões do dono), `fase7a1-design.md`,
  `fase7a1-textos.md`, `fase7a1-qa.md`, `fase7a1-revisao.md` (aprovada). Save continua v13.
- **Próximo: 7a2** — minigames Choque (Boxe/JJ) e Panfletagem, bônus AQUECIDO, semente do Gato Preto. O dono autorizou seguir sem
  esperar teste dele ("pode tocar ficha"); ele testa tudo depois.
- **Anotado pelo dono (2026-11-19), fazer depois:** voltar ao **modelo do carro da 1ª versão da 6d3** (sedã comprido, de 2 portas,
  ~155 px — print do dono com o Osmar na frente), mas com a **lona cinza no estilo de antes** (a marrom saiu). Cuidado: o carro
  comprido foi encurtado porque cobria gente; conferir os pontos novos da garagem (Osmar 52,258; mentor 210,254; 2º mentor 26,304).
- Agentes: comandos longos (>180 s) vão para segundo plano sozinhos; mandar gravar saída em arquivo e esperar lendo o arquivo.

## Situação anterior (2026-11-19)
- **Rodada 6d3 fechada** (pedidos do dono depois de jogar a 6d): números com o nome inteiro do atributo; painel da direita
  só fecha quando o jogador manda (FIXAR removido); lutador piscando na luta corrigido (`ui/anim_sprite.gd`); garagem nova
  (carro azul com lona, pneus, geladeira, sem escada/ralo); varredura de arte (`docs/arte/fase6d3-varredura.md`);
  **símbolo da escola = "R de raiz"** (opção D) em todo lugar; botão SEGURAR na faixa de baixo; pontos da garagem mudaram
  (Osmar 52,258; mentor sentado 210,254; 2º mentor 26,304). QA `fase6d3-qa.md`, Diretor `fase6d3-revisao.md` (aprovada).
- Cor do R no peito: azul em roupa clara, amarelo em roupa escura (o dono aceitou manter assim para não sumir).
- Pendências pequenas: luz pintada do Osmar/John sentado é dos pontos antigos; público da luta, textura do mapa; o "SALVO"
  some com 4 focos; testes de QA regravam PNGs em `docs/arte/mockups/`.
- **Próximo: Fase 7a** (lutas por arte + minigame opcional em tela própria). O dono disse que, com tudo certo, pode seguir.

## Situação anterior (2026-11-18, noite)
- **Refatoração do GameState** na main (PR #19): núcleo + `scripts/estado/`; mapa em `docs/codigo/mapa.md`.
- **Fase 6d + 6d2 fechada** na main (PR #20): balão perto do cursor, números por atributo, cenas com o lutador criado,
  tela C (painel pela direita, FIXAR, atalhos L/E/H), sala larga repensada, aparelho invisível até a caixa, menos texto.
  QA em `docs/fases/fase6d-qa.md`; Diretor: aprovada com ressalvas (`docs/fases/fase6d-revisao.md`). Testes verdes, ui_audit 384/0.
- Pendências pequenas da 6d (não travam): 2 dicas sem item apontado (`painel_loja.gd:534`, `sala.gd:1172`); luz do vizinho
  da frente e do Nelson; painel fixado esconde Nelson/vizinho 3/ponta da esteira (ouvir o dono); "/CLIQUE" ao lado do +N; conferir o balão com o mouse real.
- **Próxima fase: 7a** (lutas por arte + minigame opcional em tela própria). **Não começar sem ordem do dono.**
- Os `.import` modificados na pasta só mudaram fim de linha (não commitar).

## Situação anterior (2026-11-18, manhã)
- **Fase 6c fechada.** A 6c2 está na main (PR #16), aprovada pelo QA (B1–B6 corrigidos) e pelo Diretor (`docs/fases/fase6c2-revisao.md`). Testes verdes e ui_audit com 358 estados e 0 problemas.
- O **PR #15** (6c2 feita por outra IA) foi **fechado sem integrar**, por decisão do dono. Tudo daquela IA é ignorado.
- Um **trio de adversários** (Bileco, Leslie Chow, Sapão), que veio dessa IA, foi tirado da 6c2. As mudanças soltas dela ficaram só na branch local `backup/outra-ia-2026-11-17` (não usar).
- **Pasta de trabalho:** `E:\Fightclicker`, branch `pos-6c` (igual à main). Os worktrees antigos em `.claude/worktrees/` e em `%TEMP%` sobraram e podem ser removidos.
- **Próximo passo:** o dono tem um comando antes de qualquer fase nova. **Não começar a 7a sem ordem dele.**

## Decisões do dono desta rodada
- Rival **James Blindado**: entra na 8a, menospreza a escola, termina em respeito; o **campeão mundial é outro** (fase 9).
- Saída do John: 1º momento calmo após a 1ª vitória de um discípulo na academia, ou campanha F+3.
- Modelos: Fable não é usado; pensadores em Opus médio (Designer em alto só na Honra da 6c2), executores em Sonnet.
- PR pode ser integrado na main sempre; executável só quando o dono pedir.

## Anotado para depois (não trava nada)
- Pixel artist humano: saco carregado menor que o pendurado (salto no `hang_bag` q1→q2); giro da esteira achatado; mãos simples; braço no agachamento do `john_pick_duffel`; peças de cenário do §25.4 da `direcao-visual.md`.
- Com a equipe máxima, vizinhos cobrem o Osmar na academia (aceito pelo dono, como na garagem; revisitar com arte à mão).
- OBS-2 do QA: com a vitória já armada, a saída do John sai logo depois da escolha da arte.
- Rodar `fase5_sim.py` antes do balanço da 6c2.
- Avisar os testadores que a saída do John é discreta de propósito (sem dizer quando acontece). O texto do John no mural da 6c2 ("foi seguir o rumo dele") espera a resposta deles.

## Como a equipe trabalha (lembretes práticos)
- Modelos: pensadores (Diretor de Jogo, Designer, Diretor de Arte, Artista, Diretor de Cutscenes) em Opus médio; executores (Programador, UI/UX, Roteirista, QA) em Sonnet. Fable não é usado. Na 6c2, o Designer usa raciocínio **alto** só no design da Honra.
- **Sessão em worktree:** os agentes só podem escrever dentro do worktree da sessão (um hook bloqueia `E:\Fightclicker`). Passe o caminho do worktree nos pedidos e `--path` do Godot nele (com `--import` antes).
- **Pasta principal `E:\Fightclicker`:** está na branch `fase-6c` com uma cópia **antiga e incompleta** da 6c1, nunca commitada. A versão certa está na main. Antes de usar essa pasta: descartar essas mudanças e voltar para a main (pedir ao dono).
- Commits: o worktree não tem identidade git; use `-c user.name=DeivityAndrade -c user.email=DeivityAndrade@users.noreply.github.com`.
- Testes sempre com `APPDATA` numa pasta temporária; janelas com `--position 1950,40`; telas passam pela skill `alinhamento-ui` até 0 problemas.
