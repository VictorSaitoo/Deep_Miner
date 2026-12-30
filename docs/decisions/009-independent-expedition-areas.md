# Decisão 009 — Duas áreas novas com progressão independente

**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
A atualização 1.2.0 deve incluir duas novas áreas subterrâneas. O responsável quer que a ordem em que elas aparecem ou são descobertas não determine a progressão.

## Decisões
- A 1.2.0 deve incluir duas regiões novas dentro de uma única mina procedural.
- **Cavernas Cristalinas** é a primeira região definida.
- **Complexo Abandonado** é a segunda região escolhida para a 1.2.0: tema artificial/industrial em contraste com as cavernas naturais e brilhantes. Máquinas enferrujadas, estruturas artificiais, túneis construídos/desmoronados e obstáculos mecânicos são referências conceituais, não mecânicas ou conteúdo final aprovados.
- Uma área não pode exigir visita, recurso ou equipamento exclusivo da outra.
- A ordem de descoberta pode variar entre seeds/expedições sem criar softlock.
- As áreas devem ter recompensas distintas e dificuldade compatível com uma janela semelhante de progressão.

## Consequências
- As regiões são conectadas fisicamente no mesmo mundo, por passagens naturais, sem troca de mapa, cena ou tela.
- Cada região terá geração própria de estruturas e recursos; a ordem de descoberta é aleatória/independente. Não haverá dependência de recursos exclusivos entre regiões.
- Preparar a geração procedural para adicionar novos biomas em atualizações futuras.
- A geração deve tratar as áreas como regiões independentes dentro do mesmo mundo.
- Testes precisam validar ambas as ordens.
- Separar geração (quais blocos existem), carregamento (quais blocos estão instanciados) e visibilidade (quais blocos o jogador consegue perceber).
- Implementar carregamento por chunks próximos à câmera, com margem para evitar aparecimento tardio, preservando estado e alterações de chunks descarregados e sem rerrolar a geração.
- A versão da geração deve ser incrementada se a mudança alterar resultados para uma mesma seed.
- A posição e disponibilidade das áreas devem ser reproduzíveis com seed e versão do gerador.

## Complexo Abandonado (1.2.0-alpha.7)
Aprovado pelo autor: sucata para novas melhorias e dinamite que explode depois de golpeada. Fica do lado oposto às Cavernas Cristalinas. A explosão quebra terreno e paredes, poupa minérios, cristais e sucata, e acende outras dinamites. Valores provisórios.
