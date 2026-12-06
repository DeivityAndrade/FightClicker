# Polimento 2d: revisão do Diretor (Aparador + vagas do sorteio)

Diretor de Jogo, 2026-12-05. Branch `polimento-2d` (worktree `fase-8b`).
Li: `polimento2-escopo.md` (regras, P2d, riscos), `polimento2d-design.md` (com as decisões do dono D1–D6), `polimento2d-textos.md`,
`polimento2d-qa.md`. Vi os mockups `polimento2d_aparador/fundo/alvos/golpes_x3.png` e as 19 capturas `p2d_*`.

## Veredito
**Aprovado com ajustes pequenos.** O minigame cumpre a visão: verbo próprio (mirar), clique com impacto, erro cômico, nada de punição
que trave, economia igual à main. Os ajustes abaixo (B1, B2, B3 do QA + a frase de instrução) são de acabamento e entram **antes de
mostrar ao dono**, no mesmo PR. Não precisa de nova revisão minha: basta o UI/UX rodar o `ui_audit --estrito` (0 problemas) e o QA
conferir as 4 capturas citadas.

## O que ficou bom
- **Entende-se sozinho.** O Osmar segura um aparador grande no peito durante o PREPARAR, e o 1º alvo é sempre esse, com anel pulsando.
  A "aula" está na cena, não no texto.
- **Mirar paga, clicar a esmo não** (D5 funcionando na tela real: 190 cliques a esmo = 0 ponto). É o "clicker" que respeita o jogador.
- **Vagas do sorteio:** solução elegante. Quem não é do Muay Thai joga exatamente a main; quem é ganha variedade sem mudar FAMA,
  treino nem número de AQUECIDOs. A P2e e a P2f entram na mesma vaga sem mexer em nada.
- **Juice:** "+N" grande, nome do golpe, CHUTE RODADO com letreiro e o Osmar "opa! me tirou do chão.", ouro com "isso!". O tom
  pé no chão do Osmar (fita no aparador, "mira primeiro, bate depois.") é nosso, nada genérico.
- **Fundo próprio** (pedido do dono): o canto da academia com saco, corda e luz baixa ficou muito melhor que o Choque recortado; o
  personagem lê limpo contra a parede lisa, e o piso quadriculado conversa com a sala.
- Cotovelo só no minigame (0 ocorrências em `moves.json`), golpes nas 5 luvas com corpo idêntico, 14 folhas órfãs da Panfletagem apagadas
  sem quebrar o manifest.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em ≤ 5 s; robô médio ≥ 10 acertos na 1ª partida | **Cumpre.** 29 acertos em média, 100% das partidas ≥ 10, aula acertada em 99,6–100%. Na tela: 28 acertos e META. A frase é o ponto fraco (ajuste A1), mas a cena sozinha já ensina |
| 2 | Convites/h iguais à main; nada novo fora do Muay Thai | **Cumpre.** 14,90/h nas 8 linhas, mesmos instantes, sorteio com hash idêntico em 1.080.000 casos; Muay Thai troca só o tipo dentro da mesma vaga |
| 3 | Quem ignora: `foto.gd` idêntica | **Cumpre.** md5 igual à main |
| 4 | Teto ≤ 10% com 24 jogadores; AQUECIDO 1 por luta | **Cumpre.** Muay Thai 8,1%, pior geral 8,4% (o da P2c). Folga de 1,6 ponto para P2e/P2f. AQUECIDO é o mesmo `bool` do Choque, nunca acumula (provado em 6 sequências) |
| 5 | `ui_audit --estrito` = 0 | **Cumpre** (814 estados, 0 problemas, `ignore` em 12, nenhum novo). Refazer depois dos ajustes |

## Decisões sobre os pontos levantados
### Personagens em x3 (plano fechado)
**Combina, e vira regra.** O que quebraria a identidade é misturar tamanhos de pixel **na mesma tela**; isso não acontece: o fundo foi
pintado nativo (214×120) e ampliado ×3 junto com os personagens, então tudo na tela tem o mesmo pixel. Mesma paleta, mesmo contorno,
mesma luz. Plano fechado é linguagem de câmera ("chegamos perto do treino"), não troca de estilo.
Regra que fica registrada para o estúdio:
- **Uma escala de pixel por tela.** Fundo, personagens e objetos de cena sempre na mesma escala.
- **Plano fechado só em minigame cujo verbo exige precisão** (mirar, ler distância). Sala, luta e cutscenes continuam x1/x2.
- HUD e textos seguem a fonte e as placas de sempre, em qualquer escala (como já está).

### Frase de instrução
**Subir e destacar (ajuste A1).** No pé da tela ela divide espaço com os pés, a sombra e o piso quadriculado, e é a única coisa escrita
que o jogador de 1ª vez precisa ler. Pedido ao UI/UX:
- Na contagem, a frase vai para **logo abaixo do PREPARAR / VAI!** (centro, faixa da parede lisa, entre o letreiro e as cabeças),
  numa **placa** igual às do HUD, com a fonte um passo maior que a de hoje.
- Fica na tela até o **1º acerto** ou até a aula acabar (o que vier primeiro), depois some. Não volta durante a partida.
- Não pode encostar no anel do alvo do alto (centro y 124 na tela 640×360, anel até ~y 92 na janela; medir no `ui_audit`).
- Nas partidas seguintes (não é a 1ª da vida), pode continuar no mesmo lugar só na contagem.

### O que levar para a P2e (Na Medida) e a P2f (Pegada)
1. **A cena ensina antes do texto.** Em todo minigame, a pose da contagem já mostra o que fazer (o Osmar com o aparador no peito). Na Medida:
   o parceiro de guarda e a barra com o verde já visível parado na contagem. Pegada: os dois no chão e a faixa sobre o marcador.
2. **1º momento "de aula" fácil e fixo** (o peito grande parado 1,6 s). Na Medida: 1ª troca com verde largo e sem finta. Pegada: 1ª posição
   com marcador parado alguns segundos.
3. **Frase de instrução no centro, em placa**, desde o começo (já com o padrão do A1), não no pé da tela.
4. **Uma escala por tela; plano fechado só se o verbo pedir.** Na Medida pede leitura de distância (pode ser fechado, x2/x3). A Pegada no
   chão pede ver os dois corpos inteiros: provavelmente x2. Fundo pintado na escala escolhida desde o início (não recortar fundo de outra tela).
5. **Erro tem custo, mas é cômico e curto** (o "fora = 0 e cai" foi o que matou o "clica em tudo"). Cada um precisa do seu anti-afobado
   medido no simulador antes da arte (o escopo da P2e já pede: "clicar sempre no meio não tira nota máxima").
6. **Textos flutuantes com regra de fila:** um golpe novo apaga os flutuantes do anterior; números não caem sobre o rosto/tronco do parceiro
   (as lições B1/B2 viram padrão da tela, não remendo).
7. **Capturas do verificador no quadro do contato**, não depois (a `p2d_rodado` enganou o QA por 0,6 s).
8. **Vaga do sorteio:** entram como `slot: "train"` com `art` próprio; nada de peso extra. A economia já está provada; não reabrir.

## Ajustes antes de mostrar ao dono
| # | Quem | O quê |
|---|---|---|
| A1 | UI/UX | Frase de instrução no centro, abaixo do PREPARAR, em placa, até o 1º acerto (acima). Novo estado do `ui_audit` com a frase + alvo alto |
| B1 | UI/UX | "+N" da canela/rodado para fora do tronco do Osmar (tratar `low` no `DX_TEXTO`, não só `mid`); captura `p2d_rodado` no quadro do contato |
| B2 | UI/UX | Raspão apaga os flutuantes do golpe anterior (ou sobe uma linha); "PEGOU NA FITA" não cruza a cabeça do Osmar |
| B3 | Diretor de Arte | Nota do `manifest.json` que ainda cita `minigame/flyers_bg` |
| A2 | UI/UX (baixo) | O estado `p2d_premio_aquecido` do verificador mostra "58 PONTOS, 1 ACERTO", combinação impossível. Usar números coerentes (ex.: 58 pontos, 27 acertos) para o dono não estranhar a captura |

Fechamento: `ui_audit --estrito` = 0, `run_tests` verde, QA confere `p2d_contagem`, `p2d_primeira`, `p2d_rodado`, `p2d_raspao`.

## Fica para depois
- Osmar com figurino por local (D3 manteve um figurino só): só se o dono pedir; parceiros absurdos na **Fase 10**.
- Teclas 1–4 para os alvos (acessibilidade, D6): **tela de configurações**, junto com o som.
- Mostrar "AQUECIDO JÁ GUARDADO" também no Choque (`warm_kept`): retoque do Polimento, pode entrar na P2e se for barato; não bloqueia.
- Golpes novos de Muay Thai na luta (o cotovelo continua só no Aparador): **Fase 9**, se vier.
- Ajuste da meta 55 (Aparador mais generoso que o Choque do Muay Thai): fica como o dono aprovou; só se ele sentir fácil demais jogando.

## Resumo para o Produtor (repassar ao dono)
- O Aparador do Muay Thai está **aprovado**: entende-se sozinho, clicar a esmo não paga, e quem não é do Muay Thai joga exatamente como antes.
- Os personagens maiores (plano fechado) combinam com o jogo porque o fundo novo foi pintado na mesma escala; vira regra "uma escala por tela".
- Antes de você testar, o UI/UX sobe a frase de instrução para o meio da tela e arruma 2 textos que se empilham (retoques pequenos).
- **Para testar:** save de Muay Thai, ficar na sala até o Osmar chamar "aparador", jogar uma partida inteira (tentar 3 canelas seguidas para o
  CHUTE RODADO e pegar um ouro), depois clicar a esmo numa segunda partida e ver que não rende; conferir o AQUECIDO na luta seguinte.
