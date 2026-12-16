# Fase 10f1 (Dojo no fim da realidade): relatório do QA

QA, 2026-12-16. Worktree `fase-10f`, commit `998d8702`. Save real do dono: fotografado (md5) antes e depois de tudo, **idêntico**. Janelas no 2º monitor
(`--position 1950,40 --max-fps 30`), com `APPDATA` temporário; nenhum processo ficou aberto.

## Veredito curto
**APROVADO COM RESSALVAS.** Nenhum bug grave ou que impeça jogar. Há **2 bugs médios** (hover do sinal com 2 linhas; relógio da volta anda durante os
balões 2 e 3 da 1ª chegada) e **1 baixo com efeito visível** (a linha "VOLTA DA VITÓRIA" some da tela de fim se o jogo for fechado e reaberto antes de
NOVO DISCÍPULO), mais itens de arte pendente e decisões. Recomendo corrigir os dois médios e o baixo da tela de fim antes do Diretor; o resto pode ir
para a 10f2 ou ficar anotado.

## Comandos e resultados
| O quê | Resultado |
|---|---|
| `powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1` (sozinho) | **TODOS OS TESTES PASSARAM** (9.707 PASS, 0 FAIL; cena principal 120 frames sem erro; guarda do save real ok) |
| `ui_audit --position 1950,40 --max-fps 30 --resolution 1280x720 --estrito` nos 15 estados `f10f1_*` + 41 `f9c1_*` | **ESTADOS 56 \| PROBLEMAS 0**; ESTRITO 0 achados; placar `ignore` **5** (todos com motivo; meta ≤ 15) |
| `tests/qa_10f1_extra.gd` (novo, headless, 166 checagens) | 164 PASS, **2 FAIL** (o bug B3 abaixo) |
| `tests/qa_10f1_rodado.gd` (novo, headless) | 4/4 PASS (comprova o comportamento do CHUTE RODADO, ver B5) |
| `tests/qa_10f1_janela.gd` (novo, com janela, jogo de verdade) | relógio, balões, respiração do APOSENTAR, 6 rasgos e hover real medidos (ver abaixo) |
| `tools/refatoracao/foto.gd` na `fase-10f` x na `main` | idênticas, **exceto** a chave nova `dojo_lap_line: ""` em `textos_fim` (inofensiva): critério 1 OK |

## Critérios de aceite (escopo §6, 10f1)
| # | Critério | Veredito | Evidência |
|---|---|---|---|
| 1 | Nada muda antes do dono | **OK** | `foto.gd` igual à main (só a chave vazia nova); `qa_10f1_extra` testa `MUDAR` em **todos os índices 0..22**: `locked` até o 21 (índice do dono) e `ready` a partir do 22; reserva da LOJA = 0 antes; campanha nova com dono vencido só na linhagem = `locked`; de garagem/academia/centro/complexo o destino nunca é o dojo; cópia do save real do dono abre sem nenhum campo do dojo e sem aviso |
| 2 | MUDAR | **OK** | $999.999,99 = FALTA e nada é descontado; $1.000.000 exatos muda e zera; 2ª `mudar()` no dojo recusa; dinheiro negativo = FALTA; 1e300 muda sem estourar; save gravado em disco no ponto certo reabre com MUDAR pronto e **sem aviso**; no ponto errado (índice 21) nada aparece; 1 clique no botão (audit `f10f1_mudar`); HUD pede "ATRAVESSE PARA O DOJO" na hora |
| 3 | 1ª tela: multiplicador, aparelhos `_dojo`, cartão do COMPASSO sem rolar | **OK** | `f10f1_compasso_zero`: cartão "O COMPASSO / NOVO / CHAMAR 10.0T" no topo da aba EQUIPE; HUD "TREINO X32"; audit confere aparelhos `_dojo` |
| 4 | Renda, 1º COMPASSO, tempo morto | **OK pelos dados do Designer; não re-simulado** | preços 0..40 e produção com 0-4 reforços batem com `tests/data/fase10f1_casos.json` (testes do Programador e as minhas checagens). Não refiz a simulação de 24 campanhas (o simulador é em Python; não há robô em GDScript). Ver risco R2 |
| 5 | Tudo do templo vale no dojo | **OK** | `local_alcanca`, nível 7, aparelhos e Comissão no dojo (teste do Programador + o meu de save/carregar com nível 7) |
| 6 | Rasgo | **OK com nota** | 2.000 cliques: rasgos = críticos (nenhum clique normal rasga); auto-soco nunca; no templo nunca; 6 pontos usados em rodízio; `tear_s` 0,8 s; os 6 retângulos medidos em jogo (62x92) ficam fora do alvo (273,150,98x142), da barra e dos números; capturas dos 6 pontos conferidas. Nota B5 (RODADO) e B8 (leitura visual) |
| 7 | Fala e sinal | **PARCIAL** | Fala do Osmar: 3 balões, 12,6 s no total (≤ 15), pulável; veja B2. Sinal: está no cenário desde a chegada; **hover tem 2 linhas, não 1** (B1) |
| 8 | Nada do 1º lutador | **OK** | busca em todas as chaves novas do `ui_texts.json` e nas 6 falas: 0 ocorrências de alma, brasa, sombra, eco, feixe, bala, tiro, "primeiro" (só nos ids), mestre, verde. Hover: "ALGUÉM TREINA AQUI. A LASCA É RECENTE." (38 letras), sem nome, sem gênero, sem pista; consultar sinal e rasgo 50 vezes não muda o save e não grava marco. A conferência da arte do sinal contra a folha do 1º lutador é do Diretor (não é do QA) |
| 9 | Arte | **PARCIAL** | cenário, aparelhos, COMPASSO, sinal, rasgo e menu existem e estão bonitos; faltam 2 peças (B6) |
| 12 | Volta da vitória | **OK** | curva de 96 pontos e 5 exemplos de APOSENTAR batem; ver detalhes abaixo |
| 14 | `teto` | **OK por construção** | o dojo só existe depois da última luta; não medi (é da 10f2) |
| 15-16 | run_tests e ui_audit | **OK** | tabela acima |

## Volta da vitória (detalhe)
- **Curva** igual à fórmula (96 pontos de `casos.json`); teto exato 30.000 para B=40.000 aos 2.400 s e nunca passa; `s` negativo = 0.
- **Relógio só anda com a sala ativa:** com `luta`, `fim`, `cena_sala`, `treino_fora` (minigame), `ronda_ativa`, `modal_aberto` (janela/árvore), fala do GameState,
  gesto da luva e `sucessao`, `tick(7)` não mexe em `s` (9 estados testados um a um). Com calendário real ligado e campanha completa o relógio anda e o dia
  da campanha **não** anda. Delta NaN, 0, negativo: ignorados. O jogo **não usa o relógio do sistema** em lugar nenhum (`grep Time.get_unix`: só o carimbo
  do save), então mudar a hora do Windows não adianta; sair e voltar não conta o tempo fechado (`s` volta igual do disco: testado com 599 s gravado em
  disco e reaberto = 599 s).
- **10 min:** com `s = 599` sem aviso; com 600+ `hint` e `dica_aposentar().show`. Em janela, o botão PASSAR O POSTO "respira" em roxo (modulate de 1,0 a 1,3 num
  ciclo de ~1,6 s). O destaque leva até 1 s para acender (a UI lê a dica 1 vez por segundo), tolerável.
- **40 min:** "VOLTA COMPLETA", barra cheia, ritmo 0, pote = teto exato.
- **Legado só com fim:** ficar e salvar não soma Legado; `aposentar()` soma uma vez (`legacy_gained` = prévia), 2ª chamada recusa, NOVA CARREIRA não soma de novo;
  `fim.summary.dojo_lap > 0`; aposentar com `s = 0` não grava `dojo_lap` e não mostra a linha. **Mas veja B3** (tela de fim recarregada perde a linha).
- **Salvar e carregar:** `career.dojo` com texto, null, bool, 1e308, -1e308, base 1e30, base texto/array/null, `{}`, array, número solto: todos presos ou
  recomeçados sem erro (`base ≤ pote`, `s` em 0..2400, finito). COMPASSO -7, 1e30, "muitos": preso em ≥ 0 e produção finita. Local "lua" volta a um local
  válido. `dojo_campaign` negativo vira ≥ 1.
- **Risco R1:** um único `tick(3600)` (computador suspenso ou janela travada; o `_process` do GameState usa o delta cru, sem limite) leva `s` direto a 2400
  e dá o teto da volta. O mesmo vale para a produção em geral (padrão antigo do jogo), mas aqui o design diz "nada de contar o jogo fechado". Sugestão: limitar o
  `dt` do relógio da volta (por exemplo 1 s por quadro) dentro de `_dojo.tick`.

## Bugs
| ID | Gravidade | Quem corrige | Bug |
|---|---|---|---|
| B1 | **Média** | UI/UX (e Roteirista, se encurtar o texto) | O hover do sinal quebra em **2 linhas**: "ALGUÉM TREINA AQUI. A LASCA / É RECENTE." Critério 7 e design §6 pedem 1 linha. Causa: `Dica.MAX_LARG = 150` px (`ui/dica.gd:13`) e o texto tem 38 letras, e `ui/sala.gd:1529` chama `Dica.pedir(tip)`. O verificador não pegou porque `f10f1_sinal_hover` só confere "sem `\n`" e "≤ 44 letras" e posiciona a dica à mão. Reproduzir: abrir o dojo, passar o mouse no poste/esteira à esquerda (capturas `scratchpad\janela\04_hover_sinal_real.png` e `audit_out\f10f1_sinal_hover.png`). Correção: dica sem quebra só para o sinal (largura própria) ou texto de ≤ ~24 letras; e o estado do audit deve medir as linhas reais |
| B2 | **Média/baixa** | Programador | O relógio da volta **anda durante os balões 2 e 3** da 1ª chegada. Os balões 2 e 3 são mostrados só pela UI (`ui/garagem.gd:320 _ao_balao_do_templo` -> `_balao.mostrar`) e não entram em `GameState._balao`, então `_treino._escondido()` (que o `_dojo.tick` usa) fica falso. Medido em janela: o 1º balão (pelo GameState) congela o relógio; do t=5,8 s ao 14,0 s (balões 2 e 3) o relógio andou ~8,2 s. Custo prático pequeno (8 s de 2.400), mas D6 e o pedido do dono dizem "nem durante falas". Correção: registrar o balão no GameState (ou uma flag "chegada em curso") enquanto os 3 balões tocam, ou o `tick` do dojo consultar `Balao.ativo()` via sinal |
| B3 | **Baixa** (visível, sem perda de Legado) | Programador | `SaveValidacao._validar_fim` (`scripts/estado/save_validacao.gd:397`) reconstrói o `summary` só com 7 chaves e **descarta `dojo_lap`**. Se o jogador aposenta no dojo e fecha o jogo antes de apertar NOVO DISCÍPULO, ao reabrir a tela de fim **não mostra mais** "VOLTA DA VITÓRIA: +n" (o Legado ganho continua certo). Prova: `qa_10f1_extra.gd` linhas "recarregar com fim pendente mantem o dojo_lap" e "tela de fim recarregada ainda mostra a linha da volta" (2 FAIL). Correção: copiar `dojo_lap` (inteiro validado) no `summary` |
| B4 | **Baixa** | UI/UX | Na tela de fim a linha "VOLTA DA VITÓRIA: +56.6K" usa formato compacto enquanto "LEGADO GANHO +56794" e "LEGADO TOTAL 56806" usam número inteiro, e a linha fica colada na linha de HONRA e nos botões (~6 px). Não reprovado pelo verificador; é acabamento |
| B5 | **Baixa / decisão do Designer** | Designer decide; Programador ajusta se mudar | O design (§5) diz "RODADO sem crítico: nunca". No código o **CHUTE RODADO rasga sempre** (`loja_geradores.gd:187-206`: o rodado força `critico = true` e `_dojo.ao_critico_do_clique` olha `info.critico`). Provado em `qa_10f1_rodado.gd` (kick_bag, `rodado=true critico=true`, 1 rasgo). A frase do design é ambígua (o rodado não depende do sorteio do crítico); o comportamento atual é coerente com "todo crítico do clique" e com o número grande do rodado. Peço decisão: manter (e corrigir a frase do design) ou excluir o rodado |
| B6 | **Baixa** (arte pendente, já documentada) | Artista/Diretor de Arte | Faltam `icon_location_dojo` (o HUD usa o ícone verde da academia ao lado de "TREINO X32": visível nas capturas) e `ui_move_card_dojo` (o cartão do MUDAR usa o ícone do compasso `icon_dojo_compass` e a moldura comum; ficou apresentável). Não impedem jogar. Aceitar agora e fechar na fase de arte final; o ícone do HUD é a falta mais visível |
| B7 | **Baixa** | Programador/UI/UX | Chave de texto `shop_new_tag` não existe no `ui_texts.json`; `painel_loja.gd:479` usa `UiTema.txt("shop_new_tag", "NOVO")` com valor padrão, então o jogo mostra "NOVO" certo. Só falta registrar a chave (higiene; texto aprovado = NOVO) |
| B8 | **Baixa / observação visual** | Diretor de Arte | (a) O rasgo lê como **rachadura/raio branco com linhas azuis sobre a parede de madeira**, e menos como "papel rasgado mostrando a página de baixo"; os pontos 1, 3 e 6 ficam colados no "R" azul da parede (não é alvo, não é número). (b) O COMPASSO fica entre a TV, os dois funcionários e a menina da corda: lê bem como compasso gigante, mas disputa espaço com os personagens. Nada cortado e 0 problemas no verificador; é gosto, para o Diretor julgar |
| B9 | **Baixa** (observação de arte) | Diretor de Arte / Diretor | **Sem parede de itens** (mural, foto, recortes) no dojo: confirmado e documentado (`_parede_oculta`, mapa §10f1). É decisão coerente com "página em branco" e com o sinal ser o único objeto; classifico como **decisão de design aceita**, não bug. Só avisar o dono que o Mural/foto do Osmar não aparecem nesse local (o MURAL continua na tela de fim) |

Observação sobre os estados do verificador: os avisos `WARNING` do log do `ui_audit` ("Save sem o discípulo", "Gerador do centro fora do centro", "Pote da volta maior que o pote atual (64780): ajustado para 100") vêm da **montagem** artificial de estados (valores à mão), não do jogo; não os contei como bug.

## Visual (capturas e jogo em janela)
Conferido: chegada (vista limpa), fala do Osmar, COMPASSO com 0 e com 12 unidades, volta (normal, aviso, completa), rasgo (6 pontos), hover do sinal, MUDAR
(travado, FALTA, pronto), tela de fim com a linha da volta, menu com a vista do dojo e sem. A página em branco com a sala de madeira ficou **bonita e legível**; o
bloco VOLTA DA VITÓRIA tem título, linha em 2 linhas, barrinha (roxa, e amarela cheia em VOLTA COMPLETA); o cartão do MUDAR no templo ("TREINO X32 / O COMPASSO
/ FALTA $500K") ficou um pouco apertado entre as linhas 2 e 3, mas 0 problemas no verificador. Menu: a vista do dojo troca o fundo e o resto fica igual.

## Regressões
`run_tests` completo verde (inclui os testes do templo, do complexo, do centro, do torneio secreto e da 10e2), `ui_audit` dos 41 estados `f9c1_*` (templo) sem problema e a
`foto.gd` igual à da main. O templo e os locais anteriores continuam iguais.

## Riscos
- **R1** Delta cru enchendo a volta de uma vez (acima).
- **R2** O balanceamento (1º COMPASSO p90 0:23, renda ×11–22, tempo morto) está só no simulador Python do Designer e nos casos exatos; não há robô em GDScript para
  confirmar. Em estados do verificador (renda ~6B/s, montada à mão) o 1º COMPASSO custaria dezenas de minutos, mas essa renda não é a de uma chegada real (~4×10¹¹/s).
  Recomendo o Diretor aceitar com o `teto` e a medição final na 10f2.
- **R3** A 1ª fala do Osmar só sai depois do intervalo de comentários (`_ultimo_comentario`); no jogo real isso vem dos minutos anteriores, e a vista de ~1,5 s
  funciona (o verificador usa o mesmo atalho do templo). Em janela medi: 1ª fala 1,4 s depois de mudar, 3 balões em 12,6 s.
- **R4** A sincronização do relógio com `balão` (B2) também vale para qualquer fala futura mostrada só pela UI.

## Arquivos do QA
`E:\Fightclicker\.claude\worktrees\fase-10f\tests\qa_10f1_extra.gd`, `...\tests\qa_10f1_rodado.gd`, `...\tests\qa_10f1_janela.gd` (este roda com janela, 2º monitor, APPDATA temporário).
Capturas do audit: `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\audit_out\`; do jogo em janela: `...\scratchpad\janela\`.

## Veredito
Pronto para o Diretor revisar **com ressalvas**: bugs B1 e B2 (médios) e B3 (baixo, visível) deveriam voltar ao UI/UX e ao Programador antes; B5 é decisão do Designer;
o resto é arte pendente e acabamento já conhecido.
