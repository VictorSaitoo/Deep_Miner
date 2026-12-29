# Decisão 004 — Regras da expedição no MVP

**Data:** 2026-12-28
**Estado:** histórica para regras do MVP; consultar decisões 005 e 006 para regras posteriores

- **Base:** área marcada na superfície, sobre uma plataforma de 12 tiles que não quebra. `E` deposita o cobre e restaura a vida; `N` deposita e gera outra mina.
- **Queda:** segura até cerca de 5 tiles; dano cresce com a velocidade; a partir de cerca de 8 tiles mata mesmo com vida cheia (revisto na 0.9.1). Velocidade máxima de queda passou de 360 para 500.
- **Derrota:** perde metade do cobre carregado (arredondado para cima) e volta à superfície, na mesma mina.
- **Resgate (`R`):** para quem ficar preso; custa o mesmo que a derrota.
- **Melhoria:** picareta nível 2 por 15 de cobre protegido (dano 4 → 7 por segundo).
- **Save:** `user://save.json`, versão 1: cobre protegido, picareta e profundidade máxima. Cobre carregado não é salvo.


## Atualização para 1.2.0
A capacidade ilimitada do MVP foi substituída pelo sistema de mochila por peso especificado em `006-expedition-backpack.md`. O descarregamento automático é especificado na decisão 006. As regras de morte/perda devem ser compatibilizadas com a mochila durante a implementação.
