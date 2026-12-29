# Decisão 006 — Mochila de expedição baseada em peso

**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
A 1.1.0 permite coletar recursos sem limite de capacidade. A 1.2.0 deve tornar o gerenciamento da carga parte das decisões de exploração e retorno à base.

## Decisões
- A mochila da expedição usa **peso total**, não slots.
- Cada item coletável define `weight_per_unit`.
- Quando a capacidade é atingida, novas coletas são bloqueadas.
- A coleta é atômica: se o drop inteiro não couber, nenhuma unidade daquele drop é coletada.
- Não há descarte ou substituição automática.
- Ao entrar na base, os recursos carregados são transferidos automaticamente ao armazenamento protegido. A transferência ocorre uma única vez por entrada.
- O retorno à base também restaura a vida completamente, uma única vez por entrada.
- A tecla `E` abre a loja; não executa depósito nem cura.
- A mochila e o armazenamento protegido são estados distintos.
- A interface mostra peso atual, capacidade e motivo de coleta recusada.

## Contrato mínimo
- `capacity`: peso máximo permitido, maior que zero.
- `current_weight`: soma das quantidades multiplicadas pelo peso unitário.
- `can_add(item_id, quantity)`: valida quantidade, definição e capacidade.
- `add(item_id, quantity)`: operação atômica; não altera estado se a validação falhar.
- `deposit_all()`: transfere todos os itens elegíveis uma única vez e zera a carga correspondente.

## Consequências e pendências
- É necessária migração de saves da versão 1.1.0.
- O comportamento de morte/resgate deve continuar coerente com a regra de perda de itens carregados.
- O golpe final de mineração é recusado se o drop não couber: o bloco permanece intacto. O resultado aleatório do drop é preservado para a próxima tentativa, sem novo sorteio por tentativa.
- Cristais consumíveis levados na mochila contam no peso. Não há upgrades de peso dos cristais (decisão 010, revista). Cristal que não couber ativa na hora.
- A entrada na base segue a seção 3.1.1 do plano da 1.2.0.
- Valores de capacidade e pesos individuais são balanceamento e não estão fixados por esta decisão.
- Não se deve usar o rótulo kg como unidade física real; é uma unidade de jogo até validação de apresentação.
