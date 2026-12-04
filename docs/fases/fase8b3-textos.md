# Fase 8b3 (Ringue da Lua: a chave): textos (Roteirista)

Ids provisórios: `opp_ringue_lobo` e `opp_ringue_vampiro`. Nada foi gravado em `data/`: é proposta para o Programador ligar. Tela em MAIÚSCULAS; balões do Osmar em minúsculas, ≤ 26 caracteres por linha, sem "à", sem "º".

## Tom
- Continua o sujo de bairro da Ronda 2a, um degrau acima: o lobisomem é um homem com crachá, o vampiro é um poeta de sarau. Os dois levam a sério demais a própria lenda.
- Sem sangue em nenhum texto. Quem perde "apaga", "sai tonto", "volta pra casa". Mordida, presa e capa viram piada de condomínio e de sarau.
- Vulto sem rosto, sem nome. Testemunhas descrevem o que viram, nunca quem é.
- Originalidade: nada de conde nem de nome de filme/jogo. O vampiro é "VESPERTINO" (palavra de horário), não um nome de Drácula.

## 1. Arena e torneio
| Item | Texto |
|---|---|
| Torneio | RINGUE DA LUA |
| Arena (`arena_ringue_name`) | TELHADO DA CAIXA |
| Subtítulo da arena | CAIXA-D'ÁGUA, UM RING DE CORDA DE VARAL E UMA LUA ENORME. SEM TV. |
| Tela do Esconderijo (cartão) | RINGUE DA LUA |
| Chave (degraus) | 1º LOBO / 2º VAMPIRO / 3º ??? |

Obs: "D'ÁGUA" usa apóstrofo. Se a fonte não tiver, escrever CAIXA DE ÁGUA (subtítulo: CAIXA DE ÁGUA, RING DE CORDA DE VARAL E UMA LUA ENORME. SEM TV.). O "1º" também só se a fonte tiver "º"; senão "DEGRAU 1".

## 2. Os 2 lutadores
### Lobisomem (degrau 1)
| Campo | Texto |
|---|---|
| Nome | CLÓVIS BARRETO |
| Apelido | O LOBO DO CONDOMÍNIO |
| Anônimo (antes de vencer) | O HOMEM DO CRACHÁ |
| Ficha (Dossiê) | O QUE FAZ: SÍNDICO DE DIA, LOBO DE LUA CHEIA. MANIA: SAI DO TRABALHO ÀS 17H PARA NÃO PERDER A VIRADA. |
| Entrada (letreiro, 2 linhas) | ENTRA DE CRACHÁ, ANDANDO DEVAGAR / E OLHA PRA LUA COMO QUEM LEMBROU DE ALGO |
| Fala ao transformar (balão, ele) | agora eu estou\nde folga. |
| Vitória dele (balão) | reunião encerrada.\nvolta quando for convidado. |
| Derrota dele (balão) | foi só uma transformação.\nsem rancor. |
| Manchete do recorte | O LOBO DO CONDOMÍNIO ESTAVA DE FOLGA. A LUA TAMBÉM |
| Testemunha | "ELE ENTROU COM CRACHÁ E SAIU SEM CAMISA. NINGUÉM PERGUNTOU." - SEU TIÃO, DA CAIXA-D'ÁGUA |
| Recorte curto (hover) | LOBO DO CONDOMÍNIO FICA PRA PRÓXIMA ASSEMBLEIA |

### Vampiro (degrau 2)
| Campo | Texto |
|---|---|
| Nome | LÚCIO VESPERTINO |
| Apelido | O POETA DO SERENO |
| Anônimo (antes de vencer) | O HOMEM DE CAPA |
| Ficha (Dossiê) | O QUE FAZ: CHEGA VOANDO, DECLAMA E SÓ LUTA DEPOIS DO TERCEIRO VERSO. MANIA: DELINEADOR PRETO ATÉ NA TERÇA DE MANHÃ. |
| Entrada (letreiro, 2 linhas) | UMA ASA PRETA POUSA NO TELHADO / E DEIXA A CAPA CUIDAR DO RESTO | **FINAL (D5)**; sem "morcego"
| Fala ao transformar (balão, ele) | a noite é longa,\nmas eu sou pior. |
| Vitória dele (balão) | escrevi um poema pra isso.\nnão te dou. |
| Derrota dele (balão) | que final tão\nsem rima. |
| Manchete do recorte | O POETA DO SERENO PERDEU A RIMA. E O SARAU |
| Testemunha | "VOOU ATÉ O TELHADO, POUSOU DE CAPA, RECITOU. O VULTO ESPEROU TERMINAR." - DONA GILDA, DO 4º ANDAR |
| Recorte curto (hover) | POETA DO SERENO CALA O SARAU |

(Cabelo: preto e comprido com mecha caída, o Artista decide o resto. Idade: uns 50 e poucos, rugas e olheira. Nunca branco.)

## 3. Desafios e estilos
Texto de 1 linha. Se o Designer mudar round ou vida mínima, o texto acompanha.
| Lutador | Chave | Texto |
|---|---|---|
| Lobo | `ringue_ch_lobo` | VENÇA EM ATÉ 2 ROUNDS |
| Vampiro | `ringue_ch_vampiro` | VENÇA COM 70% DA VIDA |

| Estilo (1 por lutador) | Chave | Texto | Vem de |
|---|---|---|---|
| Lobo | `disc_opt_shorts_ringue_rasgado` | CALÇÃO RASGADO | Clóvis Barreto |
| Vampiro | `disc_opt_headband_ringue_vinho` | FAIXA VINHO | Lúcio Vespertino |
Se esses slots já estiverem em uso, trocar a peça e manter o nome (alternativa: ATADURA DE LUA). Os 2 aparecem com o gato, como os da 2a.

## 4. Destrave (Esconderijo, uma coisa por vez)
Mostrar só a primeira condição que falta, nesta ordem.
| Falta | Chave | Texto |
|---|---|---|
| Lenda 6 | `ringue_lock_legend` | UM TELHADO TE ESPERA. PRECISA DA LENDA {n} |
| Apagão | `ringue_lock_apagao` | A LUZ VOLTOU, MAS O TELHADO AINDA ESTÁ ESCURO. VENÇA O APAGÃO |
| Cinturão nacional | `ringue_lock_belt` | O TELHADO SÓ RECEBE QUEM É CAMPEÃO NACIONAL |
| Aberto | `ringue_open` | A LUA SUBIU. O RINGUE ESPERA |

Cartão do Esconderijo quando lacrado: título RINGUE DA LUA, subtítulo "???" (`node_sealed_name`).
Cartão do campeão (degrau 3):
| Campo | Texto |
|---|---|
| Nome | ??? |
| Apelido | ??? |
| Prévia | `ringue_champ_hidden` : ALGO DESCE QUANDO A LUZ APAGA. AINDA NÃO É ESTA LUA | (troca do QA 8b3: só aparece com os dois vencidos)
| Ficha no Dossiê (fechada) | `dossier_missing_prev` já existe: VENÇA {nome} PRIMEIRO |
(O Açougueiro tem nome definitivo na 8b4; aqui nada o nomeia.)

## 5. Resultado e Esconderijo
| Chave | Texto |
|---|---|
| `ringue_win_title` | DEGRAU VENCIDO |
| `ringue_win_line` | O TELHADO FICOU QUIETO. A CHAVE AVANÇOU. |
| `ringue_lose_sub` | O CAPUZ VOLTA NO PRÓXIMO RELÓGIO. O DEGRAU CONTINUA SEU. |
| `ringue_key_step` | DEGRAU {n} DE 3 |

## 6. Falas do Osmar (`cl_lenda_1..6`, coach, `repeat: "once"`)
Revisão: ele desconfia mais a cada nível (o bairro, as orelhas, o telhado) e nunca conclui. Nenhuma diz "Gato Preto = alguém da escola". A 1 e a 5 têm ajuste de leve; a 6 é nova. Todas ≤ 26 caracteres por linha.
| Nível | Fala |
|---|---|
| 1 | jornal diz: gato preto.\nserá o gato do vizinho? |
| 2 | estepe, bicicleta, portão.\no bairro tá animado. |
| 3 | tem faixa pintada na rua.\nnem a nossa tem faixa. |
| 4 | tem criança de orelhinha.\nnão olha pra mim, não. |
| 5 | parou o busão com uma mão.\ndevia treinar aqui. |
| 6 (novo) | vi luz num telhado, ontem.\ntem gente lutando lá. |
Alternativa para o 6 se o dono achar claro demais: "vi luz num telhado, ontem.\nhoje a lua tá bonita."

## Para o Programador
- Chaves novas em `ui_texts`, bloco após `alley_*`. `cl_lenda_6` entra em `dialogos.json` (gatilho `legend_level_up`, condição `legend_level` = 6).
- O letreiro de entrada é de duas linhas separadas por `\n`, cada uma ≤ 40 caracteres (letreiro, não balão).
- D5 (FINAL): "morcego" foi removido de todo texto da 8b3; a busca por "morcego" no jogo deve dar 0 (critério 17). Não precisa mais de exceção.
- D6 (FINAL): recorte do nível 6, chave `black_cat_clipping_6` em `ui_texts` (após `black_cat_clipping_5`):
  `GATO PRETO CONVIDOU A LUA PRO TELHADO. O BAIRRO JURA QUE ELA FOI` (mesmo tom e tamanho dos 1 a 5)
