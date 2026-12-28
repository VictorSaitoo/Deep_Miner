# Planejamento de desenvolvimento — Deep Miner 1.1.0

**Versão-alvo:** 1.1.0  
**Base declarada:** 1.0.0 (informada pelo responsável pelo projeto)  
**Estado:** proposta de planejamento; não iniciar expansão de conteúdo antes de concluir a Fase 7.  
**Stack:** Godot 4.8 + GDScript tipado.

## 1. Objetivo da versão

A 1.1.0 deve ampliar o ciclo principal sem comprometer a estabilidade do MVP. O foco de conteúdo será a progressão de mineração: novos materiais, requisitos de ferramenta e uma primeira evolução coerente da economia. Não é objetivo desta versão adicionar vários biomas, inimigos completos, crafting amplo ou uma grande árvore de habilidades.

## 2. Escopo proposto

### Incluído
- Um segundo minério (ferro), com identidade, valor, distribuição e função definidos antes da implementação.
- Uma segunda ferramenta/picareta e progressão de ferramenta orientada a dados.
- Requisitos de ferramenta por bloco, aplicados pelo sistema de mineração e cobertos por testes.
- Drops configuráveis e validação de suas definições.
- Integração do novo minério com inventário, depósito, save e interface.
- Uma primeira iteração de economia: preços/recompensas documentados e consistentes.
- Instrumentação mínima para acompanhar expedições e balancear o ciclo.

### Explicitamente fora do escopo
- Biomas completos adicionais.
- Chefes, combate complexo ou ecossistema amplo de inimigos.
- Crafting complexo, árvore extensa de habilidades ou multiplayer.
- Reescrita geral do gerador procedural.
- Arte final completa. Arte/áudio podem receber melhorias pontuais, mas não devem bloquear a entrega funcional.

## 3. Fases e entregáveis

### Fase 7 — Estabilização e auditoria da 1.0.0 (bloqueadora)

**Objetivo:** confirmar que a versão-base é reproduzível, segura para atualizar e documentada corretamente.

1. Sincronizar versão declarada `1.0.0` entre `README.md`, `project.godot`, changelog e documentação de release. A versão do projeto está em `0.9.1` no ZIP recebido; a IA implementadora deve atualizá-la após confirmar a build que será publicada.
2. Executar todos os testes existentes no Godot 4.8 e registrar comandos, resultados e ambiente. Não marcar testes como aprovados apenas por existirem.
3. Fazer uma sessão manual completa: nova campanha, mineração, depósito, compra da melhoria, derrota, resgate, nova mina, reinício do jogo e carregamento do save.
4. Endurecer persistência: validação de JSON/campos/faixas, escrita segura com temporário e backup, tratamento de save corrompido e migração explícita.
5. Decidir e documentar o que é persistido: progresso permanente, seed/estado de expedição e preferências. Não declarar suporte a retomar expedição se o estado do mundo não for salvo.
6. Cobrir invariantes de mineração: alvo ausente, fora de alcance, bloqueado, bloco destruído, ferramenta insuficiente, dano não positivo e drop único.
7. Cobrir economia/progressão: quantidades negativas, compra sem saldo, compra repetida, depósito idempotente e derrota com arredondamento documentado.
8. Verificar geração em um conjunto maior de seeds e medir propriedades relevantes (cobre mínimo/máximo, cavernas, acessibilidade, spawn e limites).
9. Remover ou atualizar instruções e descrições obsoletas; separar claramente “implementado”, “planejado” e “não validado”.

**Critério de saída:** todos os testes automatizados passam em Godot 4.8; fluxo manual completo validado; saves antigos preservados ou migrados de forma explícita; nenhuma divergência de versão/documentação; riscos restantes registrados.

### Fase 8 — Contratos de conteúdo e economia

1. Definir `ItemDefinition` (ou justificar manter `MineralDefinition`) para suportar recursos que não sejam minérios.
2. Definir IDs estáveis para cobre, ferro e ferramentas; nunca reutilizar IDs publicados.
3. Definir tabela de drops, chance, quantidade, valor e profundidade/região permitida.
4. Definir a progressão de ferramentas e a regra exata de bloqueio: ferramenta/nível mínimo, feedback ao jogador e comportamento de dano inválido.
5. Validar todos os `.tres` na inicialização de desenvolvimento ou por teste dedicado.

**Critério de saída:** conteúdo configurável por `Resource` tipado; dados inválidos falham com mensagem acionável; balanceamento inicial aprovado em planilha/documento.

### Fase 9 — Implementação do minério e ferramentas

1. Adicionar ferro como `Resource` e bloco de minério.
2. Integrar geração por profundidade/região, sem alterar silenciosamente o comportamento de seeds antigas.
3. Adicionar ferramenta de cobre e requisitos de mineração.
4. Integrar drops, inventário, depósito, valor e interface.
5. Garantir que compra e efeitos da ferramenta sejam validados no domínio, não na UI.

**Critério de saída:** ciclo completo do ferro testado: geração → mineração → drop → inventário → depósito → compra/equipamento → requisito de bloco.

### Fase 10 — Balanceamento e qualidade

- Testar sessões curtas, médias e longas.
- Medir tempo para primeira melhoria e profundidade alcançada.
- Verificar se o minério novo cria decisões e não apenas inflação de valor.
- Ajustar distribuição, resistência, drops e preços com base em testes.
- Corrigir regressões e atualizar changelog.

**Critério de saída:** progressão compreensível e sem bloqueios involuntários; valores documentados e validados pelo responsável do projeto.

## 4. Ordem de prioridade

| Prioridade | Entrega | Motivo |
|---|---|---|
| P0 | Save robusto e migração | Evita perda/corrupção de progresso antes de adicionar dados novos. |
| P0 | Validação de mineração e economia | Protege regras centrais contra estados inválidos. |
| P0 | Testes automatizados e sessão manual | Cria baseline verificável da 1.0.0. |
| P1 | Contratos de itens, ferramentas e drops | Evita retrabalho ao adicionar conteúdo. |
| P1 | Ferro + ferramenta de cobre | Primeiro incremento de gameplay da 1.1.0. |
| P2 | Instrumentação e balanceamento | Permite avaliar ritmo e valor das novas mecânicas. |
| P3 | Polimento visual/áudio pontual | Melhora leitura sem expandir o escopo. |

## 5. Critérios globais de aceite da 1.1.0

- Projeto abre e executa em Godot 4.8 sem erros ou avisos novos relevantes.
- Todos os testes unitários e de integração passam em execução limpa.
- Um save válido da versão anterior é carregado ou migrado sem perda; um save inválido não sobrescreve o válido.
- IDs e versões de save/conteúdo/gerador são estáveis e documentados.
- Nenhum módulo contorna a autoridade de outro (ver `ARCHITECTURE.md`, seção 10).
- Novo minério e ferramenta funcionam de ponta a ponta e possuem testes.
- O changelog descreve mudanças reais; a versão do projeto corresponde à versão publicada.

## 6. Instrução para a IA implementadora

Trabalhar por fase e por tarefa pequena. Antes de editar, inspecionar o estado atual e os testes. Não presumir que um recurso documentado já existe. Não inventar APIs de Godot; confirmar compatibilidade com Godot 4.8. Para cada alteração: listar arquivos tocados, explicar comportamento, adicionar/ajustar testes, executar os testes disponíveis e reportar resultados reais. Se uma decisão de design (preço, raridade, requisito, perda) não estiver definida, propor opções e pedir aprovação em vez de escolher silenciosamente.
