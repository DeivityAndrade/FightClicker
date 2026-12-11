# Fase 10c1 — O Visitante (chefe final da lenda): revisão do Diretor

Diretor de Jogo, 2026-12-11. Branch `fase-10c`, commit `4b7b111c` (reteste do QA).
Li: `fase10c-conceito.md`, `fase10c1-storyboard.md`, `fase10c1-design.md`, `fase10c1-textos.md`, `fase10c1-qa.md` (QA + reteste),
as capturas em `%TEMP%\fc_cap10c1\` (antes das correções) e `%TEMP%\fc_capall2\` (depois).

## Veredito
**APROVADO, com 1 condição antes de mostrar ao dono: o B8 (nome `???` no balão).** É pequeno e já está em correção.
Não precisa de nova revisão minha: basta o QA confirmar com 1 captura do balão e o `ui_audit` em 0.

## Critério nº 1: clareza (o motivo da troca)
O dono reprovou o Naufrágio porque "não dá pra entender o que acontece, nem quando a gente derrota ele". O Visitante responde às duas coisas.

| Pergunta do dono | O que a fase entrega | Veredito |
|---|---|---|
| O que está acontecendo no começo? | O bairro apaga em onda, o disco desce, ele desce a escada, acena, **o nome vem no fim**, depois o `1º ROUND`/`LUTEM!` de sempre | Lê na hora |
| O que ele faz na luta? | 1 regra que se vê no número: **cinza no 1º round = quicou; branco depois**. No máximo 2 tipos de aviso (BOING!, ESCORREGOU!), nunca 2 ao mesmo tempo (medido: máx. 1 na tela, mínimo 1,4 s entre avisos) | Lê na hora |
| Quando eu derroto ele? | K.O. padrão primeiro e sozinho: congela, cai, máscara voa, `APAGOU!` + `VITÓRIA` + gongo, quadro parado. Nada cobre o corpo | Inequívoco |
| Ganhei ou perdi? | **A luz conta:** vitória = postes reacendem até a janela da Dona Neide; derrota = o bairro continua apagado | Lê sem ler |

A diferença para o Naufrágio é exatamente a que o storyboard prometeu (R1–R5): cenário parado, um aviso por vez, entrada que termina no gongo,
K.O. limpo, luz como resultado. E a passiva não pôs nenhuma peça nova no motor (guarda do Nonato + trava do Bento): risco técnico baixo.

## O que ficou bom
- **Arte:** o campinho do Brejo com o morro, o disco parado e o círculo queimado é das arenas mais bonitas do jogo. O contraste escuro/aceso
  no fim é forte e funciona como recompensa visual ("que coisa mais linda" está perto).
- **Tom:** começou no beco, terminou com um ET de fantasia de borracha mal feita no campinho do bairro. É o "pé no chão que escala para o absurdo"
  do PROMPT.md, e continua do bairro (Dona Neide, torcida de pijama, placar `BREJO 0 x 0 ???`). Original, sem cópia.
- **Piada sem texto:** o aceno com a mão errada e a máscara escorregando mostram o personagem antes de qualquer fala.
- **Vitória por pontos** agora tem texto próprio (`ELE DESISTIU / E VOLTOU PRO DISCO`) e a luz volta igual.
- **Qualidade:** 65 arquivos de teste, 0 falhas; `ui_audit` 1.061 estados, 0 problemas; `foto.gd` idêntica à main (o resto do jogo não mudou);
  saves sujos e antigos abrem; gravação única no LUTAR conferida (fechar em qualquer ponto não duplica nem perde nada).
- **Incremental:** o capítulo é opcional, relógio parado, não mexe em carreira, FAMA ou dias. Nada anti-incremental.

## Decisões pedidas
### B7 — entrada curta depois de qualquer luta (não só depois de vencer): **está certo, fica assim.**
- A regra do dono é "a entrada longa só na 1ª vez". Quem perdeu já viu a onda e o disco; fazer esperar 4 s de novo a cada REVANCHE seria tempo morto.
- O que continua guardado para a 1ª vitória está certo também: o **nome verdadeiro** (até vencer ele é `O HOMEM DA FANTASIA`) e a **ida embora longa**
  (o jogador ainda não viu a luz voltar).
- Ajuste só de documento: o Diretor de Cutscenes troca no storyboard §2.1 "(`_bandido_conhecido()` falso)" por "na 1ª luta contra ele
  (vencida ou perdida)". Não mexe em código.

### Sons próprios faltando: **não bloqueiam a 10c1. Viram tarefa pequena, logo depois do merge e antes da 10c2.**
- A luta já se entende sem eles (os sons reusados não confundem nada) e o QA não achou leitura errada por causa de som.
- Mas o "gostoso de jogar" pede: o BOING! com som de soco comum perde metade da piada, e o Visitante falando com a voz do rival é estranho.
- Por isso não vão para um polimento distante. Tarefa **"10c1-sons"** do Programador, sozinha (sem misturar com o motor da 10c2):
  1. `boing` (o mais importante: é o som da passiva);
  2. timbre `voice_visitor_a/e/i/o/u` (storyboard §6);
  3. `ufo_hum`, `ufo_beam`, `relay_tuc`;
  4. se couber: `ladder_clank`, `rubber_step`, `mask_fwip`, `cymbal_short`.
  Todos gerados por código em `tools/sfx`, semente fixa, depois dos existentes. Testar mudo com `--audio-driver Dummy`.

### Câmera lenta do K.O. do Visitante em 0,45 s (as outras ficam em 1,1 s): **aprovada.**
- O motivo é bom: com 1,1 s o `APAGOU!` chegava ~2 s depois do golpe e o PULAR ~3,3 s; agora ficam ~1 s e ~1,8 s, como no storyboard.
  Esse chefe tem uma cena longa depois do K.O. (senta, fala, disco, luz); somar 1,1 s de câmera lenta deixava o fim arrastado.
- A regra R4 (K.O. "de toda noite") continua valendo no que importa: congela, cai, letreiro, gongo, quadro parado, nada por cima.
- A troca está isolada (`alvo == 1 and _borracha()`); as outras lutas ficaram em 1,1 s. O QA conferiu pelo código e pelos testes, não em movimento.
  **Pedido ao QA:** 1 captura em movimento de um K.O. do beco ou do Cornélio para provar que não mudou (5 minutos, junto com o B8).
- Se o dono, jogando, achar o K.O. dele "rápido demais", a volta é só um número; aí o storyboard ajusta os tempos.

## O que desvia da visão (pequeno)
1. **B8 — nome `???` no balão da fala** (condição desta aprovação). O HUD já mostra `O HOMEM DA FANTASIA`; o balão tem que mostrar o mesmo nome.
   Obs.: o placar `BREJO 0 x 0 ???` **da arena** é de propósito (storyboard §1); só o do balão é bug. Se o placar do **menu** também diz `???`
   depois de vencer, ele deve mostrar o nome (ele já foi revelado).
2. **Janela de prêmio com cabeçalho do beco.** A vitória no último chefe da lenda abre com `BRIGA GANHA` e `O BECO FICOU QUIETO. O DOSSIÊ ANOTOU.`
   É o mesmo tipo de erro do B2: texto do beco no fim do mundo. Não bloqueia (a linha certa `AS LUZES VOLTARAM. O DISCO FOI EMBORA.` aparece
   logo abaixo), mas o fim da lenda merece título próprio. Roteirista + Programador, junto com a tarefa de sons. Pode reusar `world_final_win_line`
   no lugar do `alley_win_line`.
3. **Pontinha: o botão PULAR cobre a plaquinha `BREJO` do canto inferior direito** do cenário. Cosmético; Diretor de Arte move a placa alguns pixels
   quando mexer na arena.
4. **1 quadro com o balão e o fim do fade do `ELE DESISTIU` juntos** (reteste). Cosmético, pode ficar.

## Pendências (com dono e lugar)
| # | O quê | Quem | Quando |
|---|---|---|---|
| P1 | B8: nome no balão (e no placar do menu, se for o caso) | Programador | **antes de mostrar ao dono** |
| P2 | 1 captura em movimento de K.O. de outra luta (prova da câmera lenta 1,1 s) | QA | **antes de mostrar ao dono** |
| P3 | Sons próprios (lista acima) | Programador | tarefa "10c1-sons", depois do merge, antes da 10c2 |
| P4 | Cabeçalho da janela de prêmio do capítulo final | Roteirista + Programador | junto com P3 |
| P5 | Storyboard §2.1: "1ª vez" = 1ª luta (B7) | Diretor de Cutscenes | junto com P3 |
| P6 | Placa `BREJO` sob o PULAR | Diretor de Arte | próxima vez que mexer na arena |
| P7 | Derrota do jogador por K.O.: o vulto fica grogue ~3,5 s com a barra em 0 (vale para **todas** as lutas, não é desta fase) | Designer + UI/UX | próximo polimento geral; não mexer agora |

## O que o dono deve testar (sugestão para o Produtor)
1. Lutar contra ele uma vez e **perder**: a entrada longa, o BOING!, o bairro que continua apagado.
2. REVANCHE: a entrada curta (1,4 s).
3. **Vencer**: o K.O., a fala `vou contar lá em cima.`, o disco indo embora, os postes reacendendo até a janela da Dona Neide.
4. Perguntar a ele: "deu para entender o que acontece e quando você derrotou ele?" (é a régua desta fase).

## Resumo para o Produtor
- **10c1 aprovada.** O Visitante resolve o problema do Naufrágio: entrada que termina no gongo, 1 regra que se vê no número (cinza = quicou),
  K.O. limpo e a luz do bairro contando quem ganhou. Arte forte, tom absurdo e do bairro, 0 falhas nos testes e 0 problemas de tela.
- Antes de mostrar: corrigir o B8 (`???` no balão) e o QA filmar 1 K.O. de outra luta para provar que a câmera lenta de 1,1 s ficou igual.
- B7 fica como está (entrada curta depois de qualquer luta). Câmera lenta de 0,45 s só no Visitante: aprovada.
- Sons próprios e o cabeçalho `BRIGA GANHA` / texto do beco na janela de prêmio não bloqueiam, mas viram tarefa curta logo depois do merge, antes da 10c2.
