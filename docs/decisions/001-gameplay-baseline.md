# Decisão 001 — Baseline de gameplay

**Data:** 2026-12-28  
**Estado:** aprovada

## Contexto
Antes de detalhar a arquitetura e o escopo do MVP, era necessário definir as características centrais da experiência.

## Decisões
- Direção visual: pixel art.
- Câmera: lateral (side view).
- Mineração: manual, iniciada pelo jogador.
- Movimentação: híbrida — deslocamento livre, com mineração baseada em blocos.
- Retorno à superfície: combinação de elevadores/pontos de retorno, itens consumíveis e caminhos físicos.
- Mundo: híbrido — exploração contínua com regiões e biomas definidos.
- Morte: perda parcial de recursos, preservando progressão permanente.
- Nome de trabalho: Deep Miner.

## Consequências
- A movimentação não deve ficar limitada a uma grade.
- O sistema de mineração precisa identificar blocos-alvo e validar alcance.
- O mundo precisa suportar regiões contínuas e estruturas posicionadas proceduralmente.
- O estado da expedição deve ser separado dos dados permanentes.
- O sistema de retorno deve aceitar mais de um método.

## Pendências
- Método definitivo de seleção do bloco.
- Valores de perda na morte.
- Regras de capacidade do inventário.
- Frequência e distribuição de pontos de retorno.
- Engine e linguagem definitivas.
