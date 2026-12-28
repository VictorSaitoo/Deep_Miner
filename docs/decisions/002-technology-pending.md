# Decisão 002 — Engine e linguagem principal

**Data:** 2026-12-28  
**Estado:** aprovada

## Contexto
O projeto precisava escolher uma engine e uma linguagem principal antes de fixar convenções técnicas e iniciar a implementação.

## Decisão
Adotar **Godot 4.8** como engine e **GDScript tipado** como linguagem principal do Deep Miner.

## Motivos
- Ferramentas integradas adequadas a jogos 2D.
- Cenas, nós e `Resource`s atendem à composição de gameplay e conteúdo.
- Tilemaps, colisões, animação e interface estão no mesmo ambiente.
- Permite manter regras de domínio em scripts testáveis sem depender da árvore de cenas.
- Reduz a necessidade de construir infraestrutura básica manualmente.

## Consequências
- A arquitetura e os exemplos técnicos devem usar APIs e convenções compatíveis com Godot 4.8.
- Dados de conteúdo serão definidos por `Resource`s tipados; estado mutável de instâncias será separado das definições compartilhadas.
- A lógica pura de mineração, economia, progressão, geração e persistência deve ser testável sem cenas.
- Saves usarão JSON versionado em `user://`, conforme `ARCHITECTURE.md`.
- Scripts novos devem usar tipagem explícita em interfaces públicas e evitar `Variant` sem necessidade.

## Fora do escopo desta decisão
Esta decisão não fixa valores de balanceamento, resolução interna, tamanho de tile, controles finais, formato visual dos menus ou conteúdo completo de biomas.

## Revisão
A decisão só deve ser substituída por uma nova ADR que explique a motivação, impacto nos arquivos de projeto e plano de migração. O nome `002-technology-pending.md` é mantido por compatibilidade com referências existentes; o estado não está pendente.
