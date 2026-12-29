# Decisão 009 — Duas áreas novas com progressão independente

**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
A atualização 1.2.0 deve incluir duas novas áreas subterrâneas. O responsável quer que a ordem em que elas aparecem ou são descobertas não determine a progressão.

## Decisões
- A 1.2.0 deve incluir duas áreas novas.
- A primeira área definida conceitualmente é **Cavernas Cristalinas**.
- A segunda área tem conceito provisório de complexo/instalação abandonada; tema e conteúdo precisam ser definidos antes da implementação.
- Uma área não pode exigir visita, recurso ou equipamento exclusivo da outra.
- A ordem de descoberta pode variar entre seeds/expedições sem criar softlock.
- As áreas devem ter recompensas distintas e dificuldade compatível com uma janela semelhante de progressão.

## Consequências
- A geração deve tratar as áreas como alternativas independentes.
- Testes precisam validar ambas as ordens.
- A versão da geração deve ser incrementada se a mudança alterar resultados para uma mesma seed.
- A posição e disponibilidade das áreas devem ser reproduzíveis com seed e versão do gerador.
