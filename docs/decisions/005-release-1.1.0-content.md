# Decisão 005 — Conteúdo da 1.1.0

**Data:** 2026-12-28
**Estado:** aprovada pelo responsável

1. **Itens:** `ItemDefinition` (id, nome, valor, ícone) substitui `MineralDefinition`. IDs fixos: `copper`, `iron`, `pickaxe`.
2. **Picareta:** nível 0 básica (dano 4); nível 1 de cobre (dano 7, 15 de cobre). O save atual continua valendo.
3. **Ferro:** bloco `iron_ore`, resistência 8, exige picareta nível 1, solta 1 ferro.
4. **Distribuição:** só substitui pedra, a partir da linha 35; cerca de 30 veios de 2 a 4 blocos. Gerador passa à versão 2, aplicando o ferro por último para manter terreno e cobre das seeds antigas.
5. **Função do ferro:** nova melhoria "botas reforçadas", 12 de ferro, reduz o dano de queda em 25% (era 40%; revisto na 1.1.0-beta.2).
6. **Valores:** cobre 5, ferro 12 (referência para uma loja futura; melhorias custam materiais).
7. **Derrota:** perde metade de cada item carregado, arredondada para cima.
8. **Bloqueio:** sem picareta suficiente não há dano; contorno roxo e aviso "Precisa da picareta de cobre".
