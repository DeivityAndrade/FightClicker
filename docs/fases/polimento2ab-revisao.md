# Polimento 2, P2a + P2b — revisão do Diretor

Diretor de Jogo, 2026-12-05. Branch `polimento-2` (worktree `fase-8b`).
Li: `polimento2-escopo.md` (P2a, P2b, decisões do dono), `polimento2b-design.md`, `polimento2ab-qa.md`, `fase8b4-revisao.md` (P1–P7),
as correções que o Produtor listou depois do QA e as capturas `r4_momento_luz`, `r4_momento_perto`, `mm_A_q5`, `polimento2b_acougueiro`, `polimento2a_nicho`.
Não rodei `git log`/`git diff` (não tenho terminal nesta sessão). A lista do que mudou vem do QA e do Produtor.

## Veredito: APROVADO COM RESSALVAS
P2a e P2b podem ir para o dono testar e virar PR. As ressalvas abaixo não bloqueiam. A única que depende do dono é o critério 1 da P2b
("o dono reconhece o momento"): só ele fecha esse critério, jogando.

## O que ficou bom
- **O foco de luz funciona.** Em `r4_momento_luz` a arena some no escuro e sobra um cone de cima, a poça no chão e as correntes em volta dele.
  Está escrito "chefe" sem precisar de texto. É o que a 8b4 pediu.
- **A folha subiu de nível.** Punho nu, rede da touca, dobras do avental por quadro, correntes em pêndulo, cada uma na sua fase. No mockup,
  o antes e depois mostra melhora clara, no mesmo acabamento do elenco. Nada "feito às coxas".
- **O nicho dos cinturões** saiu de trás do painel e agora aparece ao lado do cartaz do James. O relógio ficou entre o nicho e o pilar. O complexo
  agora tem a "parede de troféus" que a 8b2 prometia.
- **As ferramentas que o dono pediu:** 4 saves do Ringue isolados, com guarda real e a opção `-Mudo`. Um teste tentou usar o save real e foi bloqueado.
- **Disciplina de fase:** foto idêntica, as outras 5 artes iguais à 8b4, `ignore` 14 → 12, 788 estados com 0 problemas. O BUG-1, um crash antigo
  que também existe na main, foi corrigido na causa e não escondido no teste.

## Critério por critério

### P2a
| # | Critério | Situação |
|---|---|---|
| 1 | Som ligado/desligado | **Fora por decisão do dono** (vai para a tela de configurações futura). Não conta. |
| 2 | Saves do Ringue no ponto prometido em ≤ 1 min, sem tocar no save real | **Cumpre.** 4 pontos conferidos pelo QA (~1 s para criar, ~17 s até o capuz). A guarda do `.ps1` agora é real (OBS-4). A medida "do comando ao Ringue" foi estimada, não cronometrada com janela: o dono confirma ao usar. |
| 3 | `run_tests` verde 3 vezes seguidas em paralelo | **Cumpre, depois da correção do BUG-1.** Antes o resultado era ~70% de chance. Depois: `qa_p2_race` 0/15, `test_fase8b2` 25/25, `run_tests` 3/3. O `test_fase4` não falhou mais. |
| 4 | `ignore` ≤ 12; `ui_audit --estrito` = 0 | **Cumpre.** 12 de 12 com motivo; 788 estados, 0 problemas. |
| 5 | `foto.gd` idêntica à main | **Cumpre**, e continua idêntica depois das correções. |
| — | Pendência 8b2 (cartaz, nicho, relógio) | **Cumpre.** Ver `polimento2a_nicho.png`. |
| — | B3 (Metrônomo limitado no save) | **Cumpre.** 108 casos válidos voltam iguais; 1.064 saves com dados inválidos não quebram o jogo. |

### P2b
| # | Critério | Situação |
|---|---|---|
| 1 | Luz nele e "visivelmente mais perto"; o dono reconhece | **Cumpre a parte da luz. O "mais perto" foi aceito por mim no formato atual (ver decisão 1). O dono confirma.** |
| 2 | Luta, sorteio e chance não mudam | **Cumpre.** Foto idêntica; as 6 artes iguais à 8b4, só o Clinch mudou. |
| 3 | ESC no meio não dá pulo nem vão | **Cumpre.** Provado antes do quadro 1, depois do quadro 1 e na saída. O BUG-2 (jogador pulando com a luz acesa) foi corrigido: agora ele só recua quando o véu passa de 0,6. |
| 4 | Clinch ≥ 25%, as outras 5 artes em 30–51% | **Cumpre.** Trava 0,5 → 0,7: Clinch 28% (vetor comum) e 30% (vetor dele). O escopo falava em "~0,6", e o Designer mostrou que 0,6 deixa o Clinch em 25%, no limite. Aceito 0,7. Teto 7,7%, igual à 8b4. |
| 5 | Folha no acabamento do elenco; `ui_audit` = 0 | **Cumpre.** Pixels soltos novos só na poça de luz em xadrez (de propósito). |

## Decisões que o Produtor pediu

### 1. OBS-5: o "mais perto" que não é mais perto
- **Aceito como está.** O critério pede que o dono **reconheça o momento**, e quem faz isso é a luz, não a distância. Em `r4_momento_luz` e `mm_A_q5`
  ninguém confunde aquele quadro com um golpe comum.
- **Não mexer na distância agora.** Encurtar a distância é exatamente o que já fez o Açougueiro cobrir o jogador uma vez. Ganhar 10–20 px não
  vale esse risco.
- **Se o dono jogar e disser que "não sentiu ele chegando"**, a correção é da **UI/UX**, nesta ordem e sem mexer no jogador:
  1. o jogador recua **menos** que ele (por exemplo, ele 30 px e o jogador 15 px), mantendo pelo menos a sobreposição que a luta normal já tem;
  2. ou um tremor curto da tela (2–3 px) no quadro em que a luz volta, para marcar o "chegou".
  Nada de aumentar o tamanho do sprite: estragaria a grade de pixels.
- **Ajuste pequeno, sem bloquear:** a borda esquerda do cone caía no x do jogador. O Produtor diz que o cone foi estreitado e agora pega só o
  Açougueiro; em `r4_momento_luz` o jogador já aparece no escuro. OK.

### 2. Clinch 0,7 agora; Contragolpista 76% e Finalização 15% na Fase 9
- **Sim.** Essas duas artes saem da faixa por causa de como o discípulo de cada uma chega (soma e forma do vetor), não por causa da trava do
  Clinch. Para mexer nelas seria preciso mudar a força ou a forma do Açougueiro, e isso o escopo deixou para a Fase 9 ("remedir com a 2ª arte").
- **Fica registrado para a Fase 9:** remedir as 6 artes com o vetor de cada uma. Meta: 30–51% para quem acabou de chegar.

### 3. `ui_audit` com `--audio-driver Dummy` travou 45 min em `f8a2_mapa_centro_aberto`
- **Vira tarefa agora, pequena, no começo da P2c. Não bloqueia o PR da P2a/P2b.** O motivo: mandamos o dono testar com `--audio-driver Dummy`.
  Se o travamento for do jogo, e não só da ferramenta, ele pode pegar justamente o dono.
- **Programador**, com tempo limitado:
  1. reproduzir o estado `f8a2_mapa_centro_aberto` com Dummy 3 vezes. Se travar, achar a causa (a primeira suspeita é a mesma família de thread do BUG-1);
  2. pôr um **limite de tempo por estado** no `ui_audit`: estado que passa de ~60 s é marcado como falha e a auditoria segue. Uma ferramenta não
     pode ficar 45 min parada sem avisar.
- **Até isso sair:** o Produtor pede ao dono que avise se o jogo congelar no mapa do centro testando com Dummy. A opção `-Mudo` do script do Ringue continua valendo.

## Pontos menores (não bloqueiam)
- **`r4_momento_perto.png` mostra o painel "DEGRAU VENCIDO" por cima, e não o momento.** O estado mede posições, mas a captura não serve
  como prova visual. **UI/UX:** fazer esse estado capturar o quadro 5 sem o painel, ou trocar o nome. Pode ser feito junto com a P2c.
- **Fita da viseira**: nos quadros 3–4 do idle e do victory, parece um fio de cabelo (observação do QA). Artista de Personagens, se sobrar tempo. Não é obrigatório.
- **OBS-3** (cache de importação velho): corrigido no `run_tests`. Vale fazer o mesmo no `ui_audit` quando alguém mexer nele.

## O que fica para depois
| Item | Onde |
|---|---|
| Som ligado/desligado e volume | Tela de configurações futura (decisão do dono); volume por canal na Fase 13 |
| Contragolpista 76% / Finalização 15% com o vetor próprio | Fase 9 |
| P7 (27% "nunca até a 20ª") | Parado até o dono jogar (decisão do dono) |
| "Mais perto" mais forte, se o dono pedir | UI/UX, ajuste pequeno (ver decisão 1) |
| Travamento com Dummy + limite de tempo no `ui_audit` | Programador, início da P2c |
| Captura do `r4_momento_perto` | UI/UX, junto com a P2c |
| P4 (minigames novos) | P2c → P2f, como planejado |

## Resumo para o Produtor
- P2a e P2b **aprovadas com ressalvas**: o Açougueiro ganhou o foco de luz e a folha caprichada, e o complexo ganhou o nicho dos cinturões. Saves do Ringue, testes estáveis e `ignore` 12 também prontos.
- O "mais perto" ficou na luz, não na distância. Aceitei assim para não voltar o problema de ele cobrir o jogador. Peça ao dono para dizer se reconhece o momento ao jogar o save `-Campeao`.
- Clinch com trava 0,7 aceito. Contragolpista (76%) e Finalização (15%) ficam para a Fase 9.
- O travamento com `--audio-driver Dummy` vira tarefa curta do Programador no começo da P2c, junto com um limite de tempo no `ui_audit`. Até lá, peça ao dono que avise se o jogo congelar no mapa do centro.
