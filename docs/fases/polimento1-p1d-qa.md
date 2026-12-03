# QA do Polimento 1, P1d (branch polimento-p1d, commit 50c0f36)

Veredito: **pronto para o Diretor revisar**. Nenhum bug de gravidade alta ou média. 3 bugs baixos (texto/organização), 1 limitação por save editado.

## O que rodei
| Item | Resultado |
|---|---|
| `tools/run_tests.ps1` (49 testes, APPDATA temporário) | TODOS PASSARAM, guarda do save real igual antes/depois |
| `tests/test_polimento1d.gd` sozinho | 349/349 PASS (casos de `polimento1d_casos.json` incluídos) |
| `tests/qa_p1d.gd` (novo, abaixo) | 21 de 22 PASS; o FALHOU é erro do meu teste (ver nota) |
| `ui_audit.gd --estados todos --estrito` com janela (`--position 1950,40 --max-fps 30`) | **696 estados, 0 problemas**; ESTRITO 0 achados; **placar de ignore 13 (meta ≤ 15)**, 13 com motivo, 0 sem |
| `tools/refatoracao/foto.gd` P1d x referência (worktree em 346c5ef, antes do código do P1d) | **61 de 61 hashes do robô idênticos**. Diferenças só em: chip `LEGADO: N NÓS` -> `ÁRVORE: N NÓS`, `arvore_mapa/arvore_nos/bonus_ativos` (12 nós e 8 tipos novos de efeito), `proximo_metronomo` (nome novo do Metrônomo) e os 5 campos novos do save + `generators.gym_sparring` |

Capturas olhadas: equipe cheia no centro (Parceiro, Coletes da rua, Tios de chuteira, Aula), loja do centro (Kit da escolinha), mapa no zoom máximo (lanterna do gato), Passar o posto com escola, Ronda feita com `+$2.00K`. Nada torto nem cortado.

## Critérios do design (§6.1 e §7) e condições do Diretor
- Contrato de dados §7 (12 nós, arestas nos dois sentidos, 8 tipos em `TIPOS_EFEITO`, Metrônomo 6-8 só no centro com nó, Megafone, Parceiro, 4 reforços, Escolinha, Material, chegada na academia, mutirão, banco, lanterna, patrocínio cedo, limiar do Apagão): **OK**, coberto por `test_polimento1d.gd` e confirmado nos meus testes.
- Chip sem "LEGADO" ("ÁRVORE: N NÓS"): **OK** (visto na foto e no mapa).
- Apagão exige `legend_min` 100: **OK**. Lenda 99: falta `legend_min`, texto "PRECISA DE 100 DE LENDA"; 100 e 101 abrem.
- Mapa da árvore com limites novos: **OK**, capturas de zoom mínimo, zoom máximo e bordas leste/norte com nó à vista, 0 problemas.
- `foto.gd` com rodado e ganho do clique: **OK** (já está na referência).
- Números do simulador (§6.1: 1 a 5, tempo morto, prova do centro a 3/s, teto 9,7%): **NÃO reproduzi**. O simulador é Python (`tools/sim/polimento1d_sim.py`) e não há Python na máquina. Aceito pelo texto do designer; o jogo bate com os casos exatos que o simulador exportou.

## Tentativas de quebrar (tests/qa_p1d.gd)
| Cenário | Resultado |
|---|---|
| Save v13 antigo sem campos novos | OK, tudo zerado, resto abre |
| Negativos, tipo errado, `crew_upgrades` string | OK, viram 0/vazio |
| Ids desconhecidos, repetidos, `null`, array, dict na lista | OK, fica só o id válido, sem repetição |
| `school_classes` 1e30 | Limitado a 1.000.000; custo da aula vira `inf` e `dar_aula` recusa. Pote 15.000.000 (só com save editado, ver B3) |
| Megafone sem Grito no save | OK, zerado |
| Reforço comprado 2 vezes | OK, cobra uma só vez; id inexistente e gerador ausente recusados |
| Aula/material com 0 e com saldo negativo | OK, recusados |
| 64 materiais seguidos com $1e15 | OK, dinheiro nunca negativo, custo cresce |
| Pote com 2 aulas + 3 materiais | OK, 125 = prévia = total ganho ao aposentar; zera na nova campanha |
| Chefe lenda 99 / 100 / 101 | OK |
| Compra de 5 nós no meio da campanha com Legado guardado | OK, Legado desce pelo custo, efeitos valem na hora |
| Metrônomo 6 recusado na academia (com nó) e no centro (sem nó) | OK |

## Bugs
**B1 (baixa, texto): `docs/fases/polimento1-p1d-textos.md` desatualizado.** Linhas 47 e 58 ainda dizem "Pêndulo quântico" e "Vizinhos de colete". O jogo (`data/shop.json:68`, `data/generators.json:38`) já usa "Pêndulo lunar" e "Coletes da rua". Corrigir o doc.

**B2 (baixa, cosmético em ferramenta): `tools/ui/audit/estados_p1d.gd:110`** a mensagem de falha ainda cita "Vizinhos de colete". Não afeta resultado; trocar o texto para não confundir quando alguém ler uma falha.

**B3 (baixa, só com save editado): Metrônomo nível 8 aceito no save na garagem sem nenhum nó.** Carga mostra `nivel=8` com `metronomo_cap()=5` (`save_validacao.gd:189` limita só por `metronomo_niveis()`). Quem edita o save ganha 3,33 socos/s fora do centro. Jogo normal não chega aí. Sugestão: limitar a carga por `metronomo_cap()` ou pelo local. Mesma classe: aulas/material até 1e6 no save editado inflam o pote (15.000.000).

**Nota sobre meu teste:** o único FAIL do `qa_p1d.gd` ("cap do metrônomo coerente") foi erro meu (pus nós em `skill_nodes` sem torná-los ativos); não é bug do jogo, o caso real está coberto por `test_polimento1d.gd`.

## Mudanças de última hora do Produtor
Pêndulo lunar, Coletes da rua, `school_class_give` e `night_money_line` estão em `data/ui_texts.json` (939-940) e em uso (`ui/painel_loja.gd:689`, `ui/janela_premio_ronda.gd:93`). Nenhum teste nem tela quebrou (suíte e `ui_audit` limpos).

## Riscos
- Simulador não re-rodado (sem Python). Os critérios de balanceamento dependem do relatório do designer.
- A primeira execução da suíte aparentou pular 3 testes no log (`test_polimento1d`, `test_arvore_apos_derrota`, `test_corda_clique`); na segunda, completa, os 49 apareceram e passaram. Os dois últimos usam formato próprio (sem cabeçalho do `test_base`). Sem ação, só vale conferir o log.
- O dono deve olhar, jogando, o ritmo da escolinha (aula custa 500.000 de Treino e rende só Legado) e se o Material à venda na academia a $2.000 não parece barato demais.

Arquivos: `E:\Fightclicker\.claude\worktrees\polimento-1\tests\qa_p1d.gd` (novo, não comitado), este relatório. Capturas: `...\scratchpad\appdata4\Godot\app_userdata\Fightclicker\ui_audit_saida\p1d_*.png`.
