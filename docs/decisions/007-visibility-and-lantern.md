# Decisão 007 — Visibilidade subterrânea e lampião

**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
Na versão atual, o jogador consegue visualizar todo o mapa durante a expedição. Isso reduz a incerteza da exploração. A 1.2.0 introduzirá alcance de visão limitado e melhorias de iluminação.

## Decisões
- O jogador começa com alcance de visão reduzido.
- Um lampião/lanterna fornece iluminação portátil.
- Melhorias compradas/desbloqueadas na base aumentam a capacidade de iluminação.
- O estado real do mundo não depende da visibilidade: blocos e recursos continuam existindo e sendo gerados normalmente.
- Iluminação e detecção de minérios são sistemas separados.
- A iluminação não revela automaticamente recursos através de paredes.
- A implementação deve preservar legibilidade e acessibilidade.

## Pendências de design
- Raio inicial e valores de cada melhoria.
- Se áreas já exploradas ficam mapeadas quando deixam de estar iluminadas.
- Se o lampião é equipamento permanente, item equipável ou atributo da base.
- Custos e número de níveis de melhoria.

## Consequências técnicas
A apresentação deve consultar um serviço/estado de visibilidade sem modificar os dados do `World`. A implementação deve ser testável com cenários de oclusão e distância.
