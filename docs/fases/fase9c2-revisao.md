# Fase 9c2 — Região TEMPLO e começar mais à frente: revisão

Diretor de Jogo, 2026-12-09. Branch `fase-9c2`, ponta `acf011a6`. Base: `fase9c-escopo.md` (§3.2, critérios 9–16), `fase9c2-design.md`
(D1–D7 aprovados, limite no centro), `fase9c2-textos.md`, `fase9c2-qa.md` (1ª rodada reprovada pela B1, reteste aprovado).
Conferi no código a correção da B1 (`scripts/estado/carreira.gd` `_local_permite` + `templo.gd` `local_ate`). O jogo não foi rodado por mim.

## Veredito: **APROVADO**
Nada bloqueia. As pendências abaixo são pequenas e têm lugar marcado.

## O que ficou bom
- **O pedido do dono virou regra simples:** cada degrau comprado adianta um local (academia, depois centro), a ordem não importa, vale sempre
  e só na campanha seguinte. Nenhuma tela nova; o cartão de início diz "COMEÇA NA ACADEMIA / NO CENTRO".
- **Recompensa medida, sem virar atalho:** com o degrau 1 o Vale sai em 55–71% do tempo; com o 2, o nacional em 57–64% (meta 50–75%).
  O Bento continua difícil (78–84%). Tempo morto igual ao de quem não compra.
- **Boa decisão de limite:** o complexo foi medido e descartado com motivo claro (o discípulo chega ao Bento cedo e passa o posto). Os dados já
  aceitam mais degraus se o dono quiser depois.
- **Degraus no fim da região:** quem poupa para eles não atrasa o 1º cinturão mundial (vigia 3/s igual: p75 do Contragolpista 7 ≤ 10).
- **Lutas iguais:** mesma escada, mesmos adversários, mesma ordem, mesmas arenas. Depois da correção da B1, a campanha que nasce no centro anda
  a escada inteira; quem não comprou degrau não ganha a regra nova.
- **Região TEMPLO** só com efeitos que já existem (equipe, clique, treino fora da garagem), aberta só depois da 1ª subida. Nada anti-incremental.
- **Textos no tom:** Dona Neusa, 900 degraus, a foto torta; nada de mestre (Fase 10 protegida). O Roteirista tirou um personagem que não
  existia e corrigiu "mil" para "novecentos".
- **Save e regras da casa:** v13 com campos opcionais; save do dono abre igual; `foto.gd` só muda as linhas da árvore; `run_tests` verde
  (8.525 PASS); `ui_audit` 0 problemas, `ignore` 12 (≤ 15).

## Critérios de aceite
| # | Critério | Situação |
|---|---|---|
| 9 | Quem não compra = igual | OK (QA) |
| 10 | TEMPLO só depois da mudança; destino do Legado por 4–7 campanhas | OK. Mediana 4–8 (o Contragolpista a 4/s dá 8): 1 campanha acima, aceito |
| 11 | Degraus: trava, custo 2–3 campanhas, lutas iguais, cena não repete | OK depois do reteste. Custo varia de 1,4 a 3,5 campanhas conforme a combinação: dentro na média, aceito |
| 12 | Recompensador 50–75%; tempo morto ≤ 10 min | OK (simulador do Designer) |
| 13 | Vigia 3/s | OK (não mudou) |
| 14 | `teto` ≤ 10% | OK com CENTRO cheio (8,4–8,7%). Ressalva R1 abaixo |
| 15–16 | `run_tests` e `ui_audit` | OK |

## O que desvia da visão (pequeno, aceito)
- **R1 — teto 10,8% com o CENTRO vazio a 3/s.** Já era 10,7% na 9c1; não é desta fase. Estado raro (árvore quase cheia sem o CENTRO).
  Vai para o balanço do Polimento, não segura a 9c2.
- **O simulador não foi refeito depois da B1.** A regra corrigida agora bate com o que o simulador supunha, então os números do degrau 2 valem.
  Não peço rodada nova.
- **R2 — save de depuração sem o marco da academia perde a fala de começo.** Não acontece em jogo normal. Só registro.

## O que deve mudar antes de mostrar ao dono
- Nada obrigatório. Recomendo só que o Produtor, ao mostrar, deixe pronto um save de teste com os 2 degraus comprados, para o dono ver a
  campanha nascer na academia e no centro sem jogar 15 campanhas.

## Pendências para depois
| Item | Onde |
|---|---|
| R1: apertar o teto com CENTRO vazio a 3/s (1 ponto) | Polimento (balanço) |
| Folhas próprias do templo que ficaram com arte do complexo (mural e foto, caixote, recorte do gato), herdado da 9c1 | Polimento 2 |
| R2 da 9c1 (`_nota` velho no manifest) | quando os dublês forem trocados |
| Degrau 3 (começar no complexo): só com regra nova de calendário para o Bento | só se o dono pedir depois de jogar |
| Depois de fechar TEMPLO + degraus, o Legado volta a sobrar (~40 mil por campanha) | Fase 10 (região nova do local 6) |

## Fechamento da Fase 9 e o que passa para a Fase 10
**Atenção:** a Fase 9 previa também a **9d e a 9e (Gato Preto mundial: chave com 2 vilões e o chefe)**. Elas não foram feitas. Se a Fase 9
fecha agora, o dono precisa decidir o destino delas (pergunta abaixo).

Passa para a Fase 10 (Absurdo), sem mudança de visão:
- **Local 6:** o dojo no fim da realidade, com novo `mult_local`, gerador e cenário (amostra de arte ao dono antes, como no templo).
- **Torneios secretos** com arena própria: as primeiras lutas que acontecem "depois" do Bento. O templo continua sem luta até lá.
- **Elenco absurdo:** urso (já reservado), ciborgue, mestres impossíveis. Lobisomem e vampiro ficam onde estão (Ringue).
- **Capítulo final do Gato Preto:** a arte marcial dele, golpe "da noite", aliado/informante da rua.
- **Arco 5 (fim):** o que o Osmar contou deixa de ser história; o último desafio é anunciado (sem revelar quem é, isso é a Fase 11).
- **Novo destino do Legado:** região da árvore do local 6, porque depois da 9c2 o Legado volta a sobrar em 4–8 campanhas.
- **Degrau no templo:** pela regra do dono, só pode existir depois que o 6º local existir. Avaliar na Fase 10 junto com o calendário do Bento.

### Pergunta para o dono
| # | Pergunta | Recomendo | Alternativa |
|---|---|---|---|
| P1 | O que fazer com o Gato Preto mundial (9d e 9e), que não foi feito? | **Entra no começo da Fase 10 como a 1ª subfase**, junto com o capítulo final do Gato Preto (mesma arte, mesmo elenco noturno, menos troca de contexto) | fazer 9d/9e antes de abrir a Fase 10 (mantém a Fase 9 completa, atrasa o absurdo) |

## Resumo para o Produtor repassar ao dono
- A 9c2 está **aprovada**: a árvore ganhou a região TEMPLO (3 nós) e os 2 degraus para a campanha começar na academia ou no centro.
- Com o degrau, o cinturão do Vale sai em ~60–70% do tempo e o nacional em ~60%; as lutas continuam as mesmas, e o Bento continua difícil.
- O travamento de quem começava no centro foi corrigido e retestado; o resto das ressalvas é pequeno e vai para o Polimento.
- A Fase 9 fecha aqui, mas o Gato Preto mundial (9d/9e) não foi feito: recomendo que ele abra a Fase 10, que traz o local 6, os torneios
  secretos, o elenco absurdo e o capítulo final do Gato Preto.
