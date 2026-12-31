# Decisão 007 — Visibilidade subterrânea e lampião

**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
Na versão atual, o jogador consegue visualizar todo o mapa durante a expedição. Isso reduz a incerteza da exploração. A 1.2.0 introduzirá alcance de visão limitado e melhorias de iluminação.

## Decisões
- O jogador começa com alcance de visão/percepção reduzido; melhorias também podem aumentar esse alcance.
- Um lampião/lanterna fornece iluminação portátil.
- Melhorias compradas/desbloqueadas na base aumentam a capacidade de iluminação.
- Áreas nunca vistas ficam completamente ocultas. Áreas exploradas permanecem mapeadas e escurecidas, como vistas pela última vez, somente na mina atual.
- O contorno da mira só aparece sobre blocos visíveis no momento.
- A iluminação física do lampião e o alcance de percepção/visão são sistemas separados; seus raios/limites exatos ainda precisam ser definidos.
- O estado real do mundo não depende da visibilidade: blocos e recursos continuam existindo e sendo gerados normalmente.
- Iluminação e detecção de minérios são sistemas separados.
- A iluminação não revela automaticamente recursos através de paredes.
- A implementação deve preservar legibilidade e acessibilidade.
- A solução técnica aprovada usa luzes e oclusores 2D nativos da Godot. Oclusão deve impedir a visualização de minérios através de paredes.
- A lógica de descoberta/visibilidade deve cooperar com as luzes 2D; luzes, isoladamente, não implementam a ocultação de regiões distantes.
- Integrar luzes e oclusores ao carregamento de chunks, evitando instanciar elementos visuais para blocos descarregados; medir desempenho em mapas maiores.

## Pendências de design
- Se o lampião é equipamento permanente, item equipável ou atributo da base.
- Raios iniciais e melhorias numéricas de iluminação e percepção.
- Custos e número de níveis de melhoria.

## Consequências técnicas
A apresentação deve consultar um serviço/estado de visibilidade sem modificar os dados do `World`. A implementação deve ser testável com cenários de oclusão e distância.

## Implementação (1.2.0-alpha.4)
Percepção calculada pela grade (`Visibility`), névoa e memória em `FogOfWar`, luz e oclusores nativos. Lampião como melhoria permanente. Raios e custos provisórios. Câmera com zoom 1,5×; um upgrade de afastamento fica para o futuro.

**Atualização (1.3.0):** a luz e os oclusores nativos foram substituídos por um shader em pixels (decisão 016). A percepção não mudou.
