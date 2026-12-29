# Decisão 011 — Mundo ampliado e carregamento por chunks

**Data:** 2026-12-29
**Estado:** implementada na 1.2.0-alpha.3 com os números propostos. Medido sem tela: geração 16 ms, pior carregamento 13,4 ms. Falta medir quadros por segundo no computador do autor
**Release-alvo:** 1.2.0 (Etapa 13B)

## Responsabilidades separadas
- **Geração:** produz todos os blocos a partir da seed, uma única vez por mina.
- **Estado:** `WorldGrid` guarda todos os blocos, o dano e os drops sorteados.
- **Carregamento:** `WorldView` instancia somente os chunks próximos à câmera.
- **Visibilidade:** decide o que o jogador percebe, sem alterar o estado.

## Regras
- Mira e mineração consultam o estado, não os nós.
- Descarregar um chunk remove apenas nós. Recarregar nunca gera nem sorteia de novo.
- A colisão deve existir antes de o jogador alcançar o chunk, inclusive em queda máxima.
- Luzes e oclusores existem apenas em chunks carregados.
- Nova mina descarta todo o estado.

## Números propostos (não aprovados)
- Chunk de 16×16 tiles.
- Margem de 1 chunk além da área visível.
- Mapa de 120×68 tiles (o atual é 60×68).
- Meta no computador do autor: 60 quadros por segundo, sem travadas acima de 33 ms ao carregar, e geração em menos de 2 s.

## Testes
- Remover e danificar blocos, descarregar, recarregar e comparar.
- Queda máxima atravessando limites de chunk sem atravessar o chão.
- Mesma seed produz o mesmo mapa, com qualquer ordem de carregamento.
