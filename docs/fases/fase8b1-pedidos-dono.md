# 8b1: pedidos do dono durante a fase

## Telão ao vivo (2026-12-03)
Pedido do dono: o telão da arena nacional deve funcionar "como um telão mesmo", passando a luta AO VIVO.

Combinado pelo Produtor (implementação na 8b1, com o UI/UX e o Programador):
- O telão mostra a imagem real da luta, em tempo real: um recorte ampliado dos dois lutadores, que segue o meio da luta.
- Visual de TV: pixel grosso, linhas de varredura, um leve brilho e a moldura do telão desenhada pelo Diretor de Arte.
- Por cima, um selo pequeno "AO VIVO" com um ponto vermelho piscando.
- Nos golpes fortes (crítico, knockdown), o telão faz um zoom rápido no impacto, como um replay de TV, que dura ~0,5 s e volta.
- Leve: um shader que lê a tela (screen texture) ou um SubViewport pequeno, sem segunda luta simulada. Não pode pesar a GPU nem atrasar a luta.
- Fora da arena nacional, nada muda.
- O `ui_audit` precisa cobrir o estado da arena nacional com o telão ligado.
