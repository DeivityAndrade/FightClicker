# Fase 8b4 (Ringue da Lua: o campeão): textos (Roteirista)

Id: `opp_ringue_campeao`. Nada foi gravado em `data/`: é proposta para o Programador ligar. Tela em MAIÚSCULAS; balões em minúsculas, ≤ 26 caracteres por linha, sem "à", sem "º". Letreiro ≤ 40 caracteres por linha.

## Tom
- Fecha o Ringue da Lua com o mais pesado e o mais calado: um homem de turno longo, que trata a luta como expediente. Fala pouco, em frases de balcão.
- Sem sangue em nenhum texto (só existe no visual dele). Quem perde "fecha o caixa", "vai pra casa", "apaga".
- Vulto sem rosto, sem nome nas falas dos outros. Original: nada de vilão conhecido; o apelido vem do ofício, não de filme.

## 1. O campeão (degrau 3)
| Campo | Texto |
|---|---|
| Nome real (revelado ao vencer) | DERMEVAL NOGUEIRA |
| Apelido | O AÇOUGUEIRO |
| Anônimo (antes de vencer) | O HOMEM DA VISEIRA |
| Cartão fechado (já existe) | ??? / ??? |
| Entrada (letreiro, 2 linhas) | UMA CORRENTE ARRASTA NO ESCURO / E A VISEIRA EMBAÇA A LUA INTEIRA |
| Ficha (Dossiê) | O QUE FAZ: ABRE O AÇOUGUE ÀS 5H E SÓ FECHA DEPOIS DA LUTA. MANIA: PESA O ADVERSÁRIO ANTES, NA BALANÇA DO BALCÃO. |
| Prévia depois de vencer os 2 (já existe `ringue_champ_hidden`) | sem mudança; ao vencer o campeão o nome real aparece |

Visual de apoio (para o Artista, não vai em tela): touca de rede, viseira embaçada, avental branco, galocha, cutelo, corrente com gancho. Rosto nunca à mostra.

## 2. Falas dele (balões)
| Momento | Fala |
|---|---|
| Entrada | hoje o expediente\né mais longo. |
| Vitória dele | fechei o caixa.\npode ir pra casa. |
| Derrota dele | tá bom. o açougue\nabre amanhã mesmo. |

## 3. Prêmios
| Item | Texto |
|---|---|
| Troféu normal | GANCHO DA CÂMARA FRIA |
| Troféu raro (desafio) | CORRENTE DO BALCÃO |
| Título da imprensa | CAMPEÃO DO RINGUE DA LUA |
| Marco na parede do menu | FECHOU O AÇOUGUE DA LUA |
| Variação do capuz/capa (prêmio raro, só visual) | CAPUZ DE VISEIRA EMBAÇADA |

## 4. Desafio
| Chave sugerida | Texto |
|---|---|
| `ringue_ch_campeao` | VENÇA COM [DES]% DA VIDA |
(Se o Designer preferir rounds: VENÇA EM ATÉ [DES] ROUNDS. O texto acompanha o número dele.)

## 5. Recorte do Dossiê (campeão)
| Campo | Texto |
|---|---|
| Manchete | O AÇOUGUEIRO FECHOU MAIS CEDO. A LUA FICOU ATÉ O FIM |
| Testemunha | "ARRASTOU UMA CORRENTE, PESOU O OUTRO E ERROU O PESO. O VULTO ESPEROU." - SEU TIÃO, DA CAIXA-D'ÁGUA |
| Recorte curto (hover) | AÇOUGUEIRO FECHA O TELHADO |

Obs: se a fonte não tiver apóstrofo, "CAIXA DE ÁGUA" (igual à 8b3).

## 6. James (liga nacional, só para quem venceu o campeão e já teve o respeito dele)
| Onde | Texto |
|---|---|
| Fala (balão, no nacional) | vi um sujeito de capuz\nno Ringue. luta igual a vocês. |
| Recorte no Dossiê, manchete | JAMES VIU UM VULTO DE CAPUZ NO RINGUE. COMENTOU QUE LUTA PARECIDO |
| Recorte no Dossiê, fonte | "NÃO FALOU O NOME. NEM EU PERGUNTEI." - JAMES |
Limite do escopo: 1 fala só, diferente das do regional. Ninguém diz quem é.

## 7. Osmar desconfiando (`cl_lenda_*`, coach, `repeat: "once"`, ≤ 26 por linha)
Disparam depois de vencer o campeão. Não concluem nada.
| Fala |
|---|
| ouvi corrente arrastando\nno telhado. era a lua? |
| alguém lavou o telhado.\ncheiro de câmara fria. |

## Para o Programador
- Chaves novas em `ui_texts` após o bloco `ringue_*` da 8b3. `opp_ringue_campeao` herda nome/apelido/anônimo da tabela 1.
- A busca por batman/morcego/gotham e por "sangue" nos textos deste arquivo dá 0.
- [DES] só na linha do desafio; não inventei número.
