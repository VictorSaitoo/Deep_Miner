# Decisão 010 — Upgrades de peso dos cristais consumíveis

**Data:** 2026-12-29  
**Estado:** aprovada para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Decisões

- Todos os cristais consumíveis contam no peso da mochila normalmente no início.
- Haverá dois upgrades universais, aplicados a todos os tipos de cristal consumível:
  1. **Redução de peso:** cada cristal passa a ocupar 50% do peso original.
  2. **Peso zero:** cada cristal passa a ocupar 0% do peso original.
- O segundo upgrade é o nível final da melhoria; não haverá upgrades separados por tipo de cristal.
- A redução de peso não altera o limite de um cristal no espaço portátil, nem as regras de armazenamento, ativação ou morte definidas na decisão 008.

## Consequências técnicas

- O peso efetivo deve ser calculado a partir do peso-base do cristal e do nível de upgrade, sem alterar o peso-base da definição do item.
- Testar cálculo de carga, coleta atômica e migração/save com os três estados: peso normal, metade e zero.
- Custos dos upgrades e pesos-base continuam sendo parâmetros de balanceamento a definir.
