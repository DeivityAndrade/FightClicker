# 8b2 Complexo de elite: textos (rascunho do Roteirista)

Ids descritivos, o Designer pode renomear. Balões: até 26 caracteres por linha, sem "à". Tom: o complexo ainda é a Raízes, só que com crachá e catraca.

## 1. Lugar e árvore
- **Local 4:** `Complexo Pico Azul` (nome curto no menu: PICO AZUL). Linha de local: "Tem catraca, elevador e gente de jaleco."
- **Região da árvore:** `ELITE` (id `elite`, ícone `region_elite`).
- **Nós ELITE (3 a 4):**
  | id sugerido | nome | descrição |
  |---|---|---|
  | `elt_catraca` (raiz) | Catraca | Só entra quem tem crachá. Você tem. |
  | `elt_laudo` | Laudo completo | Mediram tudo. Só falta o jeito. |
  | `elt_vestiario` | Vestiário de mármore | Ninguém mais briga por armário. |
  | `elt_pico` | Pico da forma | O auge tem hora marcada. A sua é agora. |

## 2. Gerador novo (só no complexo)
- **Nome:** Comissão técnica. **Apelido (short_name):** COMISSÃO.
- **Descrição:** "Prancheta, cronômetro e opinião sobre tudo."
- **appears_as:** "Gente de colete com prancheta, cercando o ringue"
- **Upgrades (5):**
  1. Prancheta de aço: "Não amassa. Os planos amassam."
  2. Fisio de plantão: "Estala tudo no lugar. Tudo mesmo."
  3. Replay em câmera lenta: "Seu erro, em 4 ângulos."
  4. Nutri de bolso: "Marmita com planilha. Vem até o molho."
  5. Sala de vídeo com café: "Estuda o adversário. O café estuda você."

## 3. Aparelhos em versão nova (no complexo)
| aparelho | nome | descrição |
|---|---|---|
| saco (`punching_bag`) | Saco de laboratório | Enchimento calculado. Dá soco de planilha. |
| esteira | Esteira com telemetria | Mede passo, pulso e arrependimento. |
| corda | Corda cronometrada | Conta cada volta. Conta a que você pulou. |
| pera (Boxe) | Pera com sensor | Placar na parede. O eco ficou para trás. |
| boneco (JJ) | Boneco articulado de elite | Dobra em seis lugares. Reclama em todos. |
| saco de chute (MT) | Saco de lona tripla | Corrente de navio. Agora com seguro. |

## 4. Osmar na chegada (1 balão, sem cena)
> isso aqui tem elevador.
> eu moro no térreo mesmo.

(2 linhas, 23 e 24 caracteres.)

## 5. Fim do Arco 4: o James reconhece a escola
Dispara na 1ª vitória da escola sobre o James preparado com o complexo no jogo. Pulável, ~15 s de leitura (5 balões). Fala do James (minúsculas, como as rival_jn_*).

- `rival_jn_respect_1`: "estudei a escola o ano\ninteiro. achei defeito."
- `rival_jn_respect_2`: "só que o defeito era eu.\nvocês aprendem rápido."
- `rival_jn_respect_3`: "eu vim aqui pra rir\nda raízes. não ri."
- `rival_jn_respect_4`: "a escola de vocês é\nde verdade. eu vi."
- `rival_jn_respect_5`: "continuo querendo ganhar.\nmas agora com respeito."

(Linhas até 25 caracteres. O último balão é sem "parceiro": ele quer ganhar, só deixou de debochar.)

## 6. Falas seguintes do James (depois do reconhecimento)
Mesmos gatilhos das rival_jn_* (`james_nac_intro` e `james_nac_after`), grupos novos que substituem os de arrogância. Convenção atual: "win" = o James venceu, "lose" = o James perdeu.

**Intro (2 grupos de 2, o jogo já sabe se ele estudou ou não):**
- `rival_jr_intro_1`: "sem deboche hoje.\nvou lutar de verdade."
- `rival_jr_intro_2`: "me mostra o que mudou.\nanoto com respeito."
- `rival_jr_intro_studied_1`: "estudei de novo. por\nrespeito, não por medo."
- `rival_jr_intro_studied_2`: "o caderno cresceu.\nvocês também. vamos ver."

**Depois de vencer (o James venceu):**
- `rival_jr_after_win_1`: "foi justo. não comemoro\nmuito. vocês voltam."
- `rival_jr_after_win_many_1`: "de novo eu. mas sei que\nvocês chegam lá."

**Depois de perder (o James perdeu):**
- `rival_jr_after_lose_1`: "boa luta. a raízes\nmerece o cinturão."
- `rival_jr_after_lose_many_1`: "perdi de novo e aprendi.\nobrigado. não conta."

## 7. Cartaz do James no complexo (assinado)
- **Texto do cartaz:** "O VALE TEM UMA ESCOLA.\nEU CONFIRMO.\n- J. BLINDADO"
- **Hover:** "CARTAZ ASSINADO: O BLINDADO RECONHECE A RAÍZES"
- Só aparece depois do reconhecimento da seção 5.

## 8. Substitui `belt_national_soon`
- **Texto:** "A VAGA NO COMPLEXO ESPERA VOCÊ" (alternativa: "O COMPLEXO JÁ SEPAROU O SEU ARMÁRIO").
- Fala do mundo do jogo, não da versão.

## 9. Osmar de volta ao complexo (gatilho `elite_arrival`, grupo `complexo_volta`, `repeat: rest`, depois de `cl_primeiro_complexo`)
- `complexo_volta_1`: "catraca de novo.\npassa o crachá."
- `complexo_volta_2`: "o elevador sobe.\no suor também."
- `complexo_volta_3`: "jaleco pra todo lado.\neu, de camiseta."

## 10. Textos de interface do complexo (revisados)
- `move_arrived_elite`: "BEM-VINDO AO PICO AZUL!" (mantido)
- `hud_next_move_elite`: "MUDE PARA O COMPLEXO" (mantido)
- `move_no_fights_elite`: "SEM LUTA NOVA NO PICO AZUL" (era "POR ENQUANTO"; mesma largura, 26 caracteres)
- Nó "Vestiário" (limite 16): alternativas "Vestiário VIP" (13) ou "Vestiário azul" (14).
