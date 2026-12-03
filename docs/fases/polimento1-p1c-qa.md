# Polimento 1, parte P1c: relatório do QA

QA, 2026-12-02. Branch `polimento-p1c` (worktree `E:\Fightclicker\.claude\worktrees\polimento-1`), último commit `5e55038`.
Base: `docs/fases/polimento1-escopo.md` (P1c, critérios 1 a 7) e `docs/fases/polimento1-p1c-design.md`.
Save real do dono: não tocado (APPDATA temporário no scratchpad; `test_real_save_guard` passou antes e depois).

## Veredito
**APROVADO, com 1 bug de gravidade média (B1, tela vazia no zoom máximo) e 1 observação de balanceamento (O1).**
Os 7 critérios passam. Nenhum bug de regra, de save ou de economia. B1 não é de alinhamento (o verificador dá 0 problemas),
mas é visível na captura; recomendo corrigir antes do P1d, que aumenta a árvore. A decisão de bloquear ou não é do Diretor.

## Critérios de aceite
| # | Critério | Resultado | Evidência |
|---|---|---|---|
| 1 | Achar e comprar um nó no meio da campanha em < 30 s, sem sair dela | **OK** | `tests/qa_p1c_ui.gd` (cena principal real, campanha viva, 2 nós já comprados, Legado guardado 300, pote em jogo 10000): selo "5" no botão do mapa e dica "5 NÓS PARA COMPRAR AGORA"; **2 cliques** (botão do mapa + nó), 0,9 s de script; 5 nós pagáveis e os 5 dentro da vista sem arrastar nem dar zoom; comprou `body_muscle_memory`, ativo na hora, saldo 300 -> 270 (só o guardado), `fim` vazio e sem luta (nunca saiu da campanha). Um jogador humano leva uns 3 a 6 s. |
| 2 | Saldo gasto = Legado guardado; o da campanha atual nunca aparece como gastável | **OK** | `legado_em_jogo()` = 10000 e `arvore_mapa_info().legacy` = 300 / `nos_compraveis()` = 0 com guardado 0 e pote 500000 (`tests/qa_p1c.gd` cenário 1). Único lugar da UI que mostra saldo gastável é o mapa (`ui/janela_mapa.gd:97,1165`, `legado_disponivel()`), com o rótulo "LEGADO GUARDADO" e a nota "O LEGADO EM JOGO ENTRA QUANDO VOCÊ PASSAR O POSTO". O pote só aparece no HUD e na tela de vitória, como "LEGADO EM JOGO". Com a tela de fim pendente o saldo é o guardado já com o ganho recém-entrado, como hoje. |
| 3 | Todo nó comprado no meio mostra o efeito na hora ou "vale no próximo discípulo" | **OK** | `test_polimento1c` (16 casos + 6 bloqueios, 100% PASS) e `qa_p1c`: todo `ultimo_efeito_no()` traz `tag` + `line` preenchidos; capturas `p1c_cartao_agora_*`, `p1c_cartao_proximo_*`, `p1c_compra_selo_*` mostram o selo e a linha ("VALE AGORA / A CORDA CHEGA AGORA", "VALE NO PRÓXIMO DISCÍPULO / NÃO HÁ MAIS LUTAS NESTA CAMPANHA"). A prévia (`efeito_se_comprar`) antes da compra bate com o efeito da compra em todos os casos. |
| 4 | Simulador: aceleração por arte; tempo morto p90 <= 10 min; teto <= 10% | **OK** | Ver "Simulador" abaixo. Reproduz exatamente os números do Designer. |
| 5 | `ui_audit` cobre zoom mínimo, máximo e arrastado até as bordas: 0 problemas | **OK** (ver B1) | 41 estados (todos `p1c_*` + árvore/mapa: `f54_*`, `f7b1_arvore_mt`, `f8a2_mapa_centro_aberto`, `ronda_mapa_*`) com `--estrito`: `ESTADOS 41 | PROBLEMAS 0`, `ESTRITO ... 0 achados`. Capturas olhadas uma a uma (lista abaixo). |
| 6 | Save antigo abre igual; nada se perde | **OK** | `test_polimento1c._teste_save_antigo` (v13 com `gar_tape` comprado fora de `active_nodes`: continua fora, `next_campaign` true, `por_clique` igual ao pré-P1c, vira ativo na NOVA CAMPANHA) e `_teste_save_carga` (carregar 2x não reaplica nada). `qa_p1c` 9: `ultimo_efeito`/`buy_tag` não vão para o save. Versão do save continua v13. |
| 7 | `foto.gd` não vale (regra mudou); testes de sucessão continuam passando | **OK** | `tools/run_tests.ps1`: todos os `test_fase6b*`, `test_fase6c*`, fim de carreira e `test_polimento1c` passam. `qa_p1c` 3 e 3b: compra com tela de fim pendente vale só no próximo discípulo (e entra ativo depois de RECEBER); compra com a sucessão em andamento vale na hora. |

## Provas rodadas

### Suíte automática
`powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1` (APPDATA temporário): **todos os grupos passam, menos `test_caixote_chegada.gd`**,
que dá `22/22 PASS` mas o harness marca falha por `ERROR: 1 resources still in use at exit` (vazamento do motor ao sair, o mesmo intermitente
que existe na main). Rodado isolado: mesmo `22/22 PASS` + a mesma mensagem de saída. Não é regressão do P1c (o teste nem toca em árvore).
Cena principal: `--quit-after 300` e 120 do script, 0 erros. Guarda do save real: PASS antes e depois.

### Testes novos do QA (mantidos no repositório, só testes)
- `tests/qa_p1c.gd`: **220/220 PASS** (headless). Cenários:
  1. Legado em jogo nunca gastável (pote 500000, guardado 0 e 1): 0 compráveis, saldo 0, todos os nós à vista com `can_buy` falso.
  2. Sem Legado, repetida, nó escondido, id inexistente e vazio: todas recusadas, gasto exato 1x.
  3. Tela de fim pendente: `campaign_live` false, compra vale no próximo (ativos e `por_clique` iguais), `fim.legacy_total` acompanha; depois de RECEBER o nó está ativo; compra na sucessão em andamento vale na hora.
  4. "Começa com" tendo mais: 9 Vizinhos + `gar_crew_start` fica 9 ("VOCÊ JÁ TEM ISSO AGORA"); Metrônomo 3 + `body_muscle_memory` fica 3.
  5. Corda (`gar_rope`): monta na hora, selo "A CORDA CHEGA AGORA", foco continua no saco.
  6. Compra em sequência de **todos** os nós compráveis (46, 40910 de Legado, Muay Thai, centro aberto): gasto exato de cada um, nenhum gerador nem o Metrônomo diminui, ativos == comprados; salvar e carregar logo depois mantém `por_clique` e `producao_total`; 200 cliques + ticks depois sem erro.
  7. Dia da luta bloqueia a compra. 8. Dias de preparo e prévia. 9. Nada do efeito vai para o save.
- `tests/qa_p1c_ui.gd`: o critério 1 acima (cena real, com janela no 2º monitor, `--max-fps 30`).

### Simulador (critério 4) — `tools/sim/polimento1c_sim.py` (Python do Blender com `-I`)
Rodei `ident`, `teto` e `curva` (3 combinações, 11 jogadores x 14 campanhas, 4 modos, mesmas sementes do Designer). Reproduz a tabela do design.
- **ident:** modo `fim` = `ronda2a_sim` + trunfos, 4 de 4 linhagens idênticas.
- **Aceleração (mediana, mesmo jogador):** jogador ótimo (fim -> fim_meio): **0%** nas 3 artes. Quem compra na sala (sala_hoje -> sala_p1c): Boxe Kid +37,3% / James +33,8%; Jiu-jitsu +36,6% / +15,3%; Muay Thai +37,4% / +25,9%. Sala_p1c fica igual ao ótimo de hoje (-1,1% a +7,6%, ruído do robô).
- **Tempo morto p90 por campanha:** 8,0 min em todos os modos (máx 10,3 no `fim`, 10,1 no `sala_p1c`). Por linha de combinação o pior valor é 9,9 min (Jiu-jitsu 4/s, `sala_hoje`, regra de hoje) e 9,4 min no `sala_p1c`. **Passa (<= 10)**, mas a folga do pior caso individual é curta.
- **Teto dos minigames (`teto`, 120 linhas):** **pior trecho 8,1%** (Jiu-jitsu Por cima, 3/s, CENTRO 0, `so_regiao`, adversário "tank"). **Passa (<= 10%)**. O design diz 8,0%; a diferença de 0,1 ponto é arredondamento da amostra, sem consequência.
- **Apagão:** jogador ótimo igual a hoje (abre na campanha 8, 1ª vitória 8). Quem compra na sala com P1c: abre mediana 7 (p25-p75 6-8; mais cedo na 5), 1ª vitória mediana 7. Ver O1.

### Verificador de alinhamento (`--estrito`, 1 rodada com janela, `--position 1950,40 --max-fps 30`)
`ESTADOS 41 | PROBLEMAS 0`, `ESTRITO: 0 achados`. Capturas olhadas: `p1c_zoom_min`, `p1c_zoom_max`, `p1c_borda_*` (4), `p1c_botoes_meio`,
`p1c_botao_selo_dica`, `p1c_cartao_agora_min`, `p1c_selo_longo_max`, `p1c_compra_selo_min`. Textos, selos, botões + - = (canto
inferior direito, desabilitados nos extremos) e cartões centrados e sem corte; o selo mais longo ("VALE NO PRÓXIMO DISCÍPULO" +
"NÃO HÁ MAIS LUTAS NESTA CAMPANHA") cabe no cartão em 2 linhas. Única coisa torta: B1.

### Foto (`tools/refatoracao/foto.gd`)
- **Determinística: sim.** Duas execuções seguidas, mesmo SHA-256 (`028B605F...FCB09`, 493.239 bytes, 64 s cada).
- **Canela não fica com 0 marcas: é leitura errada, não bug.** Na parte `## TRUNFO` do Muay Thai as marcas amostradas a cada 50 cliques
  são 2, 1, 0, 2, 3, 0 (passo 250: `ready: true`, texto "PRÓXIMO: CHUTE RODADO"; passo 300: voltou a 0 porque o rodado gastou as 3).
  O 0 aparece nos passos 150 e 300 porque o ciclo (crítico marca; 3 marcas liberam o rodado; o rodado zera) passou por ali. Já `mult` e
  `clique` ficam fixos em 1.0 na linha da Canela porque a Canela não é multiplicador contínuo (`mult_trunfo()` devolve 1.0 para `marks`,
  `scripts/estado/aparelhos.gd:393`); o ganho dela é o CHUTE RODADO (x12 no clique), e a foto não registra `rodado` do `clicar()`.
  Sugestão (opcional, para o P1d): gravar `info.rodado` e o `ganho` do clique na foto, para o Canela mostrar o x12.

## Bugs

### B1 (média): no zoom máximo dá para arrastar até uma tela totalmente vazia
- Passos: abrir a árvore cheia (ou a do meio da campanha), clicar em "+" até o zoom máximo (3x), arrastar o mapa para um canto diagonal.
- Esperado: o comentário em `ui/janela_mapa.gd:775` diz "sempre ~90 px de tela de borda, nunca tela vazia".
- Obtido: `p1c_borda_noroeste`, `p1c_borda_sudoeste` e `p1c_borda_sudeste` são telas **100% vazias** (só a neblina escura e os botões + - =);
  `p1c_borda_nordeste` mostra um pedaço de região no canto e meio nó. O limite usa a caixa que envolve todos os nós; num canto diagonal
  dessa caixa não há nó nenhum.
- Impacto: o jogador pode "se perder" num mapa vazio; o botão "=" (CENTRALIZAR) resolve, e não perde nada nem corta nada, por isso
  o verificador dá 0. Fica pior no P1d, com a árvore maior.
- Sugestão: limitar a câmera para que ao menos um nó à vista fique dentro da vista, ou limitar à caixa dos nós com a folga em função do
  tamanho da vista (e não de 90 px fixos).
- Quem corrige: UI/UX (`ui/janela_mapa.gd`, `_prender_camera`).

## Riscos e observações
- **O1 (balanceamento, só aviso):** o jogador que compra na sala fica com o Apagão abrindo na campanha **7 (mais cedo 5)**, mais cedo que a
  faixa 8–11 do P1b e que a condição "nada antes da 6" que o Designer registrou para o P1d. O jogador ótimo não muda (já tinha 4 como
  mais cedo antes do P1c). Não está nos critérios do P1c; o Designer já anotou que isso é do P1d (ritmo da pera 0,5 -> 0,4 ou limiar de abertura).
- Tempo morto: pior linha individual 9,9 min (regra de hoje) e 9,4 (P1c): sobra pouco para o P1d, que adiciona nós.
- O chip da sala "LEGADO: 9 NÓS" (`legacy_nodes_label`, `carreira.resumo_legado`) mostra a quantidade de nós ativos, não saldo; já existia, mas
  agora cresce no meio da campanha e o nome "LEGADO" pode confundir com o saldo gastável. Sugestão ao Roteirista: "NÓS: 9" ou "TRAZIDO: 9 NÓS". Não é bug.
- Nó de outra arte comprado no meio entra em `nos_ativos` (a foto o recebe, `_recalcular_bonus` o ignora pela arte) com selo "PRÓXIMO"; o cartão
  do nó comprado não mostra mais a faixa "VALE NO PRÓXIMO DISCÍPULO" (`next_campaign` false), porque ele já está nos ativos. Coerente com o design, só aviso.
- Rodar o `qa_p1c_ui.gd` com janela, num dos disparos, imprimiu 3 `ERROR: err != OK (shader_gles3.cpp:802)` na inicialização do renderizador (não
  aparecem no audit nem em outro teste). Parece do driver/janela com o simulador rodando junto; não reproduzi, sem efeito no jogo.
- Processos: nenhum Godot ou Python do QA ficou rodando; `git status` limpo, exceto os 2 testes novos do QA e `tools/teste/criar_save_2a2.gd.uid` (anterior).

## Arquivos
- `E:\Fightclicker\.claude\worktrees\polimento-1\docs\fases\polimento1-p1c-qa.md` (este)
- `E:\Fightclicker\.claude\worktrees\polimento-1\tests\qa_p1c.gd`, `tests\qa_p1c_ui.gd` (testes novos, sem commit)
- Capturas: `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\audit_p1c\`
- Saídas: `...\scratchpad\qa_p1c_tests.txt`, `qa_p1c_sim1.txt` (ident + teto), `qa_p1c_sim2.txt` (curva), `foto1.txt`, `foto2.txt`
