# Auditoria pré-expansão — Deep Miner 1.0.0

**Base analisada:** ZIP enviado nesta conversa.  
**Versão de referência informada pelo responsável:** 1.0.0.  
**Escopo desta auditoria:** leitura estática de documentação, scripts, recursos e testes; não houve execução do Godot nem validação manual nesta análise.

## 1. Bloqueadores antes de adicionar conteúdo (P0)

### 1.1 Identidade e versão do release
- `project.godot` informa `config/version="0.9.1"`.
- `README.md` e `CHANGELOG.md` ainda descrevem 0.9.1/0.9.0 e dizem que a validação final da 1.0.0 está pendente.
- A versão 1.0.0 foi informada pelo responsável, mas não está refletida no ZIP. A IA implementadora deve sincronizar metadados após confirmar que o build testado é o build publicado.

### 1.2 Persistência abaixo do contrato arquitetural
- `Progress.save()` grava diretamente no arquivo final; não usa temporário, backup nem confirmação de escrita.
- `Progress.load_from()` aceita somente `version`, converte campos com `int()` e não valida tipos/faixas de `bank` e `max_depth`.
- JSON inválido, versão incompatível ou arquivo inesperado retornam progresso novo silenciosamente; o usuário pode não perceber que o save foi ignorado.
- O código usa `user://save.json`, enquanto a arquitetura descreve `user://saves/` e metadados como `schema_version`, `game_version`, `generator_version` e `created_at`.
- A seed e o estado da expedição não são salvos. O código salva apenas progresso permanente (banco, nível da picareta e profundidade máxima). Portanto, não existe retomada da expedição após fechar o jogo; documentar isso como limitação ou implementar em tarefa separada.
- `Progress.save()` é chamado em alguns eventos e em `_exit_tree`; profundidade máxima atualizada em `_process` pode ser perdida em encerramento abrupto.

**Correção exigida:** criar serviço de save/load com envelope versionado, validação estrita, escrita temporária + backup, política de recuperação, migração explícita e testes de corrupção/versão futura. Não apagar nem substituir um arquivo original inválido automaticamente.

### 1.3 Regras de mineração não correspondem totalmente ao contrato
- `BlockDefinition` já declara `required_tool_id` e `minimum_tool_level`, mas `MiningController` não verifica esses campos.
- O `MiningController` recebe dano e mira, mas não retorna um resultado explícito ao chamador; o contrato arquitetural prevê resultados como fora de alcance, ferramenta insuficiente e bloco destruído.
- `MiningRules.damage()` não rejeita explicitamente dano zero/negativo ou valores não finitos.
- `roll_drops()` assume definições válidas; não valida `min_amount <= max_amount`, ID vazio ou referências inexistentes.
- O sorteio de drops está no controller, o que dificulta testar o fluxo inteiro e garantir drop único em todas as condições.

**Correção exigida:** mover validação e resultado para uma API de domínio testável; validar ferramenta/requisito; validar `DropEntry`; cobrir cada resultado e garantir que uma instância destruída nunca conceda drop duas vezes.

### 1.4 Economia e estado do inventário
- `Inventory` armazena apenas um `Dictionary[StringName, int]` em memória, sem serialização própria e sem validação de `item_id` vazio.
- `remove()` limita a remoção ao saldo disponível, mas não informa quanto foi removido; operações de compra/transação ainda não são abstraídas.
- `Progress` conhece diretamente cobre e picareta, e não existe um contrato genérico de item/valor para o ferro planejado.
- Não há teste explícito para saldo negativo, depósito repetido, compra sem saldo, compra no nível máximo ou persistência de novos IDs.

**Correção exigida:** definir contrato de item/inventário e transação antes de adicionar o ferro; validar quantidades positivas e IDs conhecidos; testar depósito, compra e derrota.

## 2. Riscos importantes (P1)

### 2.1 Geração procedural
- `WorldGenerator` é determinístico para a seed e tem `VERSION = 1`, mas o teste atual verifica somente seeds 1–50 e propriedades limitadas.
- O algoritmo coloca veios e cavernas por passeios aleatórios; não há validação geral de acessibilidade, conectividade de estruturas, caminho de retorno ou distribuição estatística por profundidade.
- A documentação fala em estruturas e regiões, mas a implementação atual do gerador descrita no código cria apenas blocos, cavernas simples e cobre.
- Mudanças futuras no algoritmo devem incrementar `WorldGenerator.VERSION` quando alterarem mapas gerados para a mesma seed.

**Correção recomendada:** ampliar testes para seeds e propriedades, validar spawn e caminho de descida, medir distribuição de cobre e registrar parâmetros. Não prometer biomas/estruturas até existirem.

### 2.2 Estado do mundo e retomada
- `WorldGrid` mantém blocos e estado mutável em memória; não há serialização de blocos removidos/danificados.
- Como o save atual não persiste expedição, a geração de uma nova mina é parte do fluxo atual. Não implementar “continuar de onde parou” sem definir snapshot/delta do mundo.

### 2.3 Testes e execução
- Os scripts de teste estão presentes, mas sua presença não prova que passaram na versão atual do ZIP.
- `README.md` lista comandos, porém não registra resultado, versão exata do executável nem data de execução.
- A sessão manual de ponta a ponta precisa cobrir também reinício com save existente, save corrompido e upgrade.

**Correção recomendada:** executar todos os comandos do README em Godot 4.8, guardar resultado e adicionar casos de regressão antes de expandir.

### 2.4 Separação de responsabilidades
- `Core/Expedition` instancia recursos, gera o mundo, cria UI e coordena o ciclo. Isso é aceitável para o MVP, mas está acumulando composição, save, progressão e regras de fluxo. Antes de crescer, avaliar extrair um `SaveService` e um coordenador de ciclo sem mover regras de domínio para a cena.
- `MiningController` mistura polling de Input, mira, dano, remoção e concessão de drops. Separar adaptador de entrada da regra de domínio.
- `Progress` implementa persistência junto com regra de progressão. Separar serialização/IO das operações de progressão.
- `MineralDefinition` é específico para minério, mas `Inventory` é genérico. Definir se o domínio passa a usar `ItemDefinition` antes de incluir ferramentas/consumíveis.

## 3. Divergências documentais identificadas

- `README.md` e `project.godot` ainda apontam 0.9.1; changelog fala em validação 1.0.0 pendente.
- `ARCHITECTURE.md` descreve save robusto e metadados que o código ainda não implementa.
- `PROGRESSION.md` ainda chama regras do MVP de “não definidas”, apesar da decisão 004 e do código definirem metade do cobre carregado, cobre protegido e melhoria de picareta.
- `GAME_DESIGN.md` diz que seleção/alvo e alcance serão validados no protótipo, mas já há seleção por mouse, alcance de 2 tiles e bloqueio de bloco escondido.
- `WORLD_GENERATION.md` menciona `R` como retorno provisório até existir retorno da Fase 5; a Fase 5 já foi implementada e `R` atualmente é resgate com perda parcial.
- Documentos usam “lojas, elevadores, estruturas e inimigos” como conteúdo previsto; a árvore de cenas atual não contém cenas concretas de `enemies/` ou `structures/`.

**Correção exigida:** atualizar a documentação para separar explicitamente estado atual, contrato-alvo e ideias futuras; remover afirmações que indiquem implementação inexistente.

## 4. Itens que não devem bloquear a 1.1.0

- Biomas completos, chefes, inimigos avançados, crafting complexo e multiplayer.
- Arte definitiva de todos os assets.
- Otimização por chunking/streaming do mundo, salvo se profiling revelar problema real.
- Sistema de save da expedição ativa, desde que a limitação de não retomar a mina seja clara e aprovada.

## 5. Checklist de encerramento da auditoria

- [ ] Metadados e documentos identificam a release 1.0.0 de forma consistente.
- [ ] Testes automatizados executados em Godot 4.8 e resultados registrados.
- [ ] Fluxo manual completo testado.
- [ ] Save validado, protegido contra corrupção e com migração explícita.
- [ ] Política de retomada de expedição documentada.
- [ ] Requisitos de ferramenta aplicados pela mineração.
- [ ] Drops e definições de conteúdo validados.
- [ ] Economia/inventário testados com dados inválidos e limites.
- [ ] Geração testada com seeds e invariantes ampliados.
- [ ] Documentação atualizada para refletir somente o que existe e o que está planejado.

**Regra de avanço:** não iniciar a Fase 8 (conteúdo novo) enquanto todos os itens P0 não estiverem concluídos ou explicitamente aceitos como dívida técnica pelo responsável do projeto.
