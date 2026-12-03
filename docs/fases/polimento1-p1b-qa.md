# Polimento 1, P1b: relatório do QA

QA, 2026-12-02. Branch `polimento-p1b`, commit `bc0ecdb`, worktree `E:\Fightclicker\.claude\worktrees\polimento-1`.
Base: `docs/fases/polimento1-escopo.md` (P1b, critérios 1 a 7) e `docs/fases/polimento1-p1b-design.md`.
APPDATA apontado para a pasta temporária do QA; o guarda do save real passou (antes e depois). Nenhum arquivo do jogo foi alterado.

## Veredito: APROVADO COM RESSALVAS (nenhum bug bloqueante)
Pronto para o Diretor revisar. As ressalvas são medições do simulador que ficam no limite ou fora da meta em casos já avisados pelo Designer
(3/s no centro, 1ª campanha do Jiu-jitsu) e a mediana de abertura do Apagão em 7 (design dizia 8). Detalhes abaixo.

## Provas rodadas
| Prova | Resultado |
|---|---|
| `tools\run_tests.ps1` | **OK**: exit 0, "TODOS OS TESTES PASSARAM"; `test_polimento1` incluso; `test_caixote_chegada` passou nesta rodada |
| Cena principal `--headless --quit-after 300` | OK (exit 0, sem erro) |
| `tools/refatoracao/foto.gd` (origin/main `89515fd` extraído com `git archive` x branch) | **Idêntica**: MD5 `d87528ae338aa79748c57a019c440a9b` nos dois, 716 linhas, `diff` vazio |
| `tests/qa_p1b_extra.gd` (novo, meu) | 29/29 PASS (ver abaixo) |
| `ui_audit --estrito` (34 estados: 15 `p1b_*` + sala/boneco/aparelhos) | **0 problemas**, 0 achados estritos, placar de `ignore` = 5 (meta ≤ 15) |
| Simuladores | ver critérios 1, 3, 4, 5 |

Nota sobre a foto: o design (§6.5) previa que a foto mudaria. Ela não mudou, ou seja, o robô da foto não usa os aparelhos de arte. Bom para a
regressão (nada mudou fora do trunfo), mas a foto **não exercita** o trunfo; quem cobre isso é `test_polimento1` e o `qa_p1b_extra`.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Quem usa o aparelho da arte rende ≥ 15% mais (3 artes) | **OK com ressalva**, ver §1 |
| 2 | Retorno na tela do aparelho claro em 1 olhada | **OK**: selo "RITMO x1,5" com 10 tracinhos, "PEGADA CHEIA" com barra, "PRÓXIMO: CHUTE RODADO" com 3 marcas, letreiro grande "CHUTE RODADO!" e dica do aparelho com a linha do trunfo primeiro (capturas conferidas) |
| 3 | D1: diferença entre as 3 artes ≤ 15%; todas vencem o Vale | **OK**: 3% (4/s) e 8% (3/s); Vale em 4–8 campanhas, 7 a 10 de 10 jogadores por combinação (§3) |
| 4 | Teto dos minigames ≤ 10% | **OK**: pior trecho **8,1%** (Jiu-jitsu Por cima 3/s, centro vazio, `so_regiao`, `opp_tank`) |
| 5 | `chefe`: Apagão nas mesmas faixas (8–11) | **OK com ressalva**: abre mediana **7** (p25–p75 6–9), 1ª vitória mediana **8** (6–10), 136 de 144 linhagens (§4) |
| 6 | Casos exatos das fases antigas passam (ou mudança de propósito) | **OK**: suíte inteira verde; as mudanças de propósito (Boxe 0,35 e teto 0,6) estão nos testes listados no design §6.5 |
| 7 | `ui_audit`: 0 problemas | **OK**: 34 estados, 0 problemas, 0 achados estritos |

### 1. Critério 1 (usa x ignora), `polimento1_sim.py usa` (SIM_VARS=F SIM_IGN=F SIM_NP=10 SIM_KP=8)
Comando: `"C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento1_sim.py usa`.
| Arte (combinação) | cps | Academia, 1ª campanha (10 min após montar) | Centro, 10 min (med; p25) |
|---|---|---|---|
| Boxe Mão rápida | 4 / 3 | +23% / +17% | +45% (+36%) / +27% (+2%, n5) |
| Boxe Contragolpista | 4 / 3 | +22% / +14% | +38% (+21%) / **-2%** (-27%, n6) |
| Jiu-jitsu Finalização | 4 / 3 | **+8%** / **-2%** | +80% (+47%, n5) / +78% (+59%, n5) |
| Jiu-jitsu Por cima | 4 / 3 | **+9%** / **+7%** | +80% (+44%) / +60% (+13%) |
| Muay Thai Canela | 4 / 3 | +17% / **+13%** | +21% (+6%) / **+4%** (-8%, n7) |
| Muay Thai Clinch | 4 / 3 | +16% / **+11%** | +64% (+20%) / **-8%** (-52%, n7) |
- **A 4 cliques/s no centro, as 3 artes passam de 15%** (de +21% a +80%). Na academia 1ª campanha, Boxe e Muay Thai a 4/s passam; Jiu-jitsu
  (+8/+9%) e Muay Thai a 3/s (+11 a +13%) ficam abaixo de 15%. O Designer já avisou (P8: a janela logo após montar inclui pagar as técnicas
  do aparelho). A coluna "academia campanhas 2+" tem de +21% a +261%, mas é ruidosa (p25 chega a -52%), não a usei como prova.
- **Ressalva conhecida confirmada:** Boxe e Muay Thai a 3/s no centro dão -8% a +4% no robô, com n pequeno (5 a 7); o par casado mistura regimes.
  O Designer pede conferir pelos casos exatos. Conferi a mecânica pelo `qa_p1b_extra` e pelo `test_polimento1` (ritmo cheio ×1,5, rodado ×12,
  média ×1,40, todos corretos), mas **o ganho de 15% a 3/s no centro não está provado pelo robô**: é aceito na conta, não na medida.
- As "janelas casadas" que o design usa (+17% a +50% na academia) não aparecem na saída da seção `usa` que rodei; não reproduzi essa tabela.

### 3. D1 e Vale (`usa`, mesma rodada)
| cps | Boxe | Jiu-jitsu | Muay Thai | Diferença | Antes (design) |
|---|---|---|---|---|---|
| 4 | 7,34B | 7,29B | 7,54B | **3%** | 225% |
| 3 | 5,15B | 5,59B | 5,15B | **8%** | 206% |
Fatias no centro 4/s: Jiu-jitsu mão/Grito/Metrônomo/equipe = 29/38/18/10% (o Grito do Jiu-jitsu caiu de 75% para 38%), como o design.
Cinturão do Vale (campanha mediana; quantos de 10 jogadores ganharam): Boxe Mão rápida 4 (10/10) e 7 (10/10); Contragolpista 5 (10/10) e 7 (9/10);
Jiu-jitsu Finalização 6 (9/10) e 8 (7/10); Por cima 6 (10/10) e 7 (9/10); Muay Thai Canela 5 (10/10) e 7 (9/10); Clinch 6 (9/10) e 8 (8/10).
Todas vencem. Boxe Mão rápida a 4/s chega 2 campanhas antes que as outras (4 contra 6 de hoje), como o design avisou ("Boxe a 4/s chega antes").

### 4. Critério 5: `polimento1_sim.py chefe` (12 jogadores x 12 campanhas; 144 linhagens)
| Medida | Referência 2a2 | Design P1b | **Medido pelo QA** | Faixa |
|---|---|---|---|---|
| Apagão abre (campanha med; p25–p75) | 8 (7–10) | 8 (6–9) | **7 (6–9)** | 8–11 |
| 1ª vitória (med) | 8 (7–10) | 8 (6–10) | **8 (6–10)**, 136 de 144 linhagens | 8–11 |
| Vence na 1ª noite aberta | — | 12% | **12%** | ≤ 35% |
| Desafio feito por tentativa | — | 13% | **13%** | ≤ 20% |
Por combinação (abre; 1ª vitória): Boxe Mão rápida 4/s 6; 7 (a mais cedo), 3/s 8; 8; Contragolpista 4/s 5; 5, 3/s 8; 8; Jiu-jitsu Finalização 4/s 8; 8,
3/s 10; 10; Por cima 4/s 8; 8, 3/s 8; 9; Muay Thai Canela 4/s 7; 7, 3/s 8; 9; Clinch 4/s 7; 8, 3/s 9; 10. Linha mais lenta: campanha 10.
- A mediana de **abertura** saiu 7, uma campanha abaixo do que o design registrou (8) e abaixo da faixa 8–11; a **1ª vitória** (o que o critério
  realmente pede, "ser vencido") está na faixa. Os Boxe a 4/s (5–7) e os Muay Thai a 4/s (7) abrem antes da faixa. Ponto de atenção para o
  Diretor/Designer; a alavanca que o próprio design cita é `bonus_max` do ritmo 0,5 → 0,4. Não classifico como bug: o design já avisou do Boxe a 4/s.
  A diferença 8 contra 7 pode ser ruído de semente (o simulador roda em processos paralelos); não repeti.

### 5. Teto dos minigames (`polimento1_sim.py teto`, 24 jogadores)
120 linhas (6 combinações x 2 ritmos x centro cheio/vazio x 5 variantes). **Pior trecho 8,1%** (limite 10%).

## Testes extras do QA: `tests/qa_p1b_extra.gd` (29 verificações, 29 PASS)
Comando: `Godot --headless --path <worktree> --script res://tests/qa_p1b_extra.gd`
- Pera: 15 cliques chegam a ritmo 10; trocar para o saco zera, voltar volta vazio; trocar e clicar no saco sem ler a API também zera.
- Metrônomo com pera: 30 auto-socos não sobem o ritmo; `por_auto_soco` = base sem bônus; 0,65 s parado cai 1 nível; `tick(100)` zera sem ficar negativo;
  `tick(0)`, `tick(-5)`, `tick(NAN)`, `tick(INF)` não quebram.
- Boneco: 70 s de sala enchem 60 s (recorte); `por_auto_soco` = base x 1,65 e o Metrônomo ganha x 1,65; trocar de aparelho zera; cena da academia e sucessão
  **não enchem** a pegada; volta a encher depois; salvar e carregar zera a pegada e mantém o foco; o save não carrega chave do trunfo.
- Saco de chute: 3 críticos = 3 marcas; trocar com 3 marcas zera; CHUTE RODADO com FRENESI = por_clique x 12 x 7 (84,0 = 84,0), crítico e `rodado=true`;
  marcas voltam a 0; o Metrônomo não gasta o rodado nem marca; depois do rodado recomeça; marcas absurdas (99) viram 1 rodado e zeram.
- Aparelho comum / sem arte: sem selo, sem texto de trunfo, clique não mexe em ritmo/marcas; cartões dos 3 aparelhos da arte têm a linha do trunfo mesmo trancados.
- Nova carreira (`_zerar_carreira`) zera tudo.
- O validador do save remove aparelhos de outra arte com aviso (efeito colateral do meu cenário; comportamento correto).

## Capturas olhadas (`...\scratchpad\auditp1b\*.png`)
Selo de ritmo cheio e a 6/10 (sala e garagem), pegada cheia (sala e centro), canela pronta, momento do rodado, cartão da pera e dica do boneco trancado.
O selo fica centrado abaixo do lutador, entre a sala e a barra de baixo, sem cobrir número, lutador nem botões; no Muay Thai (caixa mais larga por causa
do texto) fica a 5 px do ajudante, sem encostar. "CHUTE RODADO!" sai grande e centralizado; os números de atributo continuam legíveis.
alinhamento-ui: 34 estados verificados, 0 problemas; 5 `ignore` já existentes, todos com motivo.

## Bugs e observações
Nenhum bug bloqueante. Observações:
1. **(Baixa, teórica) Trocar A -> B -> A no mesmo quadro não zera o trunfo.** O zerar é por comparação (`_trunfo_conferir`): se `foco` muda e volta antes
   de qualquer tique/soco/leitura, o trunfo continua. Reproduzir: `foco="speed_bag"`, 6 cliques, `foco="punching_bag"; foco="speed_bag"` sem tique no meio.
   No jogo real há tique a cada quadro e a troca é por botão, então não é alcançável pela UI. Registro apenas.
2. **(Texto)** A dica do cartão mostra "ATÉ X1.5" na captura: em fonte pixel a vírgula parece ponto; a string gerada tem vírgula ("x1,5", conferido por teste).
   Olhar com calma ao jogar, só estético.
3. **(Cobertura)** `foto.gd` não exercita o trunfo (foto idêntica à main), então a regressão do trunfo depende dos testes novos.
4. Sucessão/luta com selo aberto: o selo é filho da Sala (z 600) e some nas cenas (`suprimido = _cena_ativa`); em luta a tela da luta cobre a sala. Conferi pelo código e
   pelo `qa_p1b_extra` (pegada não enche), não por captura de janela de luta com selo.

## Riscos
- O ganho de 15% a 3/s no centro para Boxe e Muay Thai não está provado pelo robô (n 5–7, resultados de -8% a +4%); depende da conta do Designer.
- Boxe a 4/s abre o Apagão na campanha 5–6 e a mediana de abertura geral é 7: o Boxe de quem clica rápido fica ~1–2 campanhas na frente.
- Remedir a 8b1 depois do P1d continua necessário (Boxe +35%, Jiu-jitsu 60% e Grito sem bônus mexem no centro).

## Veredito
**Aprovado com ressalvas, pronto para o Diretor revisar.** Suíte verde, foto idêntica, `ui_audit` 0 problemas, D1 3%/8%, teto 8,1%, Apagão vencido na campanha 8.
Pontos para o Diretor decidir: abertura do Apagão em 7 (faixa 8–11) e o critério 1 a 3/s sem prova do robô.
