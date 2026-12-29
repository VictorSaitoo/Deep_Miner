# Progression — Deep Miner

**Versão:** 0.1.0  
**Estado:** regras do MVP implementadas conforme decisão 004; expansão e balanceamento da 1.1.0 pendentes

## 1. Objetivo

Fazer cada expedição contribuir para o avanço geral do jogador, mesmo quando termina em derrota. A progressão deve recompensar exploração e planejamento, sem remover o risco de continuar descendo.

## 2. Categorias de recursos

### Recursos carregados
Materiais e valores coletados durante a expedição e ainda não protegidos. Podem ser perdidos parcialmente quando o jogador morre.

### Recursos protegidos
Recursos já depositados, convertidos ou guardados na base. Não são perdidos com a morte.

### Desbloqueios permanentes
Melhorias, ferramentas ou funcionalidades liberadas. Permanecem disponíveis entre expedições.

A nomenclatura final da economia pode mudar, mas a distinção entre recursos temporários e permanentes deve ser mantida.

## 3. Regra de morte

Decisão aprovada: perda parcial.

Diretriz inicial:
- O jogador perde uma parte dos recursos não protegidos que carrega.
- Recursos já protegidos permanecem.
- Melhorias e desbloqueios permanentes permanecem.
- A profundidade máxima registrada permanece.
- Recuperação de parte dos itens pode ser uma melhoria ou mecânica futura.

**Regra atual do MVP (decisão 004):** perde metade do cobre carregado, arredondada para cima. O cobre protegido, o nível da picareta e a profundidade máxima permanecem. A causa de derrota implementada é dano de queda; `R` solicita resgate e aplica a mesma perda.

A regra atual só afeta cobre porque ele é o único item de inventário implementado. Antes de adicionar ferro ou outros itens, definir explicitamente se todos os recursos carregados sofrem perda proporcional ou se existem categorias com tratamento diferente.

## 4. Melhorias permanentes

Categorias previstas:
- Mineração: velocidade, força e eficiência.
- Mobilidade: movimento e opções de exploração.
- Capacidade: espaço ou peso transportado.
- Exploração: identificação de recursos e pontos de interesse.
- Economia: melhores condições de venda ou serviços.

**Implementação atual:** uma melhoria de picareta, nível 1 para nível 2, custa 15 de cobre protegido e altera o dano de mineração de 4 para 7 por segundo. A progressão está codificada em `scripts/progression/progress.gd`; não há ainda uma árvore genérica orientada por `UpgradeDefinition`.

## 5. Ferramentas

Ferramentas podem evoluir por:
- Maior eficiência contra materiais.
- Acesso a materiais antes inacessíveis.
- Menor tempo de mineração.
- Propriedades especiais, em etapas futuras.

A progressão das ferramentas não deve tornar obsoleta toda a mineração inicial sem uma razão de design.

## 6. Economia da expedição

Durante a exploração, o jogador deve decidir se gasta recursos em serviços ou guarda o que encontrou para proteger na base. Lojas e postos podem oferecer ferramentas, consumíveis e serviços.

Preços, raridade e recompensas ainda não estão definidos.

## 7. Métricas de progressão

Registrar desde cedo:
- Profundidade atual.
- Profundidade máxima.
- Duração da expedição.
- Recursos coletados.
- Recursos protegidos.
- Motivo do encerramento.
- Melhorias compradas.

Essas métricas ajudarão a balancear a economia e a dificuldade.


## 8. Persistência atual e lacunas

**Atualizado na 1.0.1:** o `SaveService` grava um envelope (schema 2) com validação, backup e migração; o restante desta seção sobre o que não é salvo continua valendo. Antes da 1.0.1, o código salvava apenas `bank`, `pickaxe_level` e `max_depth` em `user://save.json`, com `version = 1`. Não salva seed, mapa, posição, blocos alterados ou inventário carregado. Portanto, fechar/reabrir o jogo não retoma a expedição ativa. O formato atual também ainda não implementa o envelope completo, escrita atômica, backup e validação estrita descritos como alvo em `ARCHITECTURE.md`.

Esses pontos são P0 da auditoria pré-expansão. Não adicionar novos IDs de item sem definir migração e política de compatibilidade.
