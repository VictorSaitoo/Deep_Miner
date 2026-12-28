# Decisão 003 — Escala visual e lacunas do MVP

**Data:** 2026-12-28
**Estado:** aprovada (o autor delegou as escolhas)

## Decisões
- **Resolução interna:** 480×270, escala inteira (4× em 1080p). **Tile:** 16×16.
- **Morte no MVP:** dano de queda. Sem combustível/lanterna por enquanto. Implementação na Fase 5; altura segura e dano serão balanceados com testes.
- **Inventário no MVP:** sem limite de capacidade, para nenhum drop se perder. Revisar junto com a melhoria de capacidade.
- **Blocos:** `hardness` removido; `max_health` é a única medida de resistência. O requisito de ferramenta continua separado.
- **Plataformas:** de mão única; descer com baixo + pulo. Entram na Fase 2.

## Consequências
- Caminhos de subida devem considerar o pulo de pouco mais de 3 tiles.
- Dano de queda só pressiona quem se arrisca; avaliar no MVP se a tensão é suficiente.
