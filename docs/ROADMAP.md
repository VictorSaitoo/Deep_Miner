# Roadmap — Deep Miner

**Versão documental:** 0.4.0

**Baseline informada:** jogo 1.0.0 (metadado `project.godot` ainda pendente de sincronização). Próxima versão planejada: 1.1.0.

## Fase 1 — Fundação e pré-produção
- [x] Definir conceito e pilares iniciais.
- [x] Definir câmera lateral e direção pixel art.
- [x] Definir mineração manual.
- [x] Definir movimentação híbrida.
- [x] Definir retorno combinado.
- [x] Definir mundo híbrido.
- [x] Aprovar engine Godot 4.8 e GDScript tipado.
- [x] Confirmar resolução interna e escala visual.
- [x] Aprovar arquitetura técnica inicial e convenções de persistência.

**Critério de conclusão:** documentação base aprovada e tecnologia escolhida.

## Fase 2 — Protótipo de movimentação
- [x] Criar projeto Godot 4.8 e cena principal.
- [x] Criar personagem provisório.
- [x] Implementar movimento lateral, pulo e queda.
- [x] Implementar colisão com terreno.
- [x] Configurar câmera.
- [x] Testar controles e sensação de movimento.

**Critério de conclusão:** personagem consegue navegar em uma área de teste estável.

## Fase 3 — Protótipo de mineração
- [x] Definir seleção/alvo de bloco.
- [x] Implementar mineração manual.
- [x] Implementar resistência dos blocos.
- [x] Implementar terra, pedra e cobre via `Resource`s tipados.
- [x] Implementar coleta e inventário básico.

**Critério de conclusão:** jogador consegue escavar, coletar e visualizar recursos.

## Fase 4 — Mundo procedural
- [x] Implementar seed.
- [x] Gerar terreno vertical.
- [x] Distribuir materiais.
- [x] Gerar espaços vazios e cavernas simples.
- [x] Validar continuidade e jogabilidade.

**Critério de conclusão:** uma expedição gera um mapa reproduzível por seed e versão do gerador.

## Fase 5 — Expedição e progressão
- [x] Criar estado de expedição.
- [x] Implementar retorno à base.
- [x] Separar recursos carregados e protegidos.
- [x] Implementar encerramento por derrota.
- [x] Implementar perda parcial.
- [x] Implementar uma melhoria permanente.
- [x] Salvar profundidade máxima em save versionado.

**Critério de conclusão:** o ciclo de expedição, retorno/derrota e melhoria funciona.

## Fase 6 — MVP integrado
- [x] Integrar sistemas.
- [x] Criar interface mínima.
- [x] Corrigir bugs críticos.
- [x] Testar seeds diferentes.
- [x] Ajustar ritmo e dificuldade.
- [x] Atualizar documentação e changelog.

**Critério de conclusão:** uma sessão completa é jogável do início ao fim, com progressão entre tentativas.

## Fora do primeiro ciclo

Chefes, múltiplos biomas completos, árvores extensas de habilidades, crafting complexo, história elaborada e grande variedade de inimigos e eventos serão avaliados depois do MVP.


## Fase 7 — Estabilização e auditoria da 1.0.0 (bloqueadora)
- [x] Sincronizar versão declarada 1.0.0 em `project.godot`, README e changelog após validar a build.
- [x] Executar todos os testes listados no README em Godot 4.8 e registrar resultados reais.
- [x] Validar manualmente nova campanha, mineração, depósito, melhoria, derrota, resgate, nova mina e reinício.
- [x] Endurecer save: validação estrita, escrita temporária, backup, recuperação e migrações.
- [x] Definir/documentar a política de retomada: o save atual guarda apenas progresso permanente, não a expedição ativa.
- [x] Aplicar requisitos de ferramenta na mineração e retornar resultados explícitos.
- [x] Validar drops, IDs, inventário, economia e progressão com testes de borda.
- [x] Ampliar testes de geração procedural e registrar propriedades verificadas.
- [x] Corrigir divergências documentais listadas em `PRE_EXPANSION_AUDIT.md`.

**Critério de conclusão:** todos os P0 da auditoria concluídos ou aceitos formalmente como dívida técnica; testes automatizados e fluxo manual registrados; release 1.0.0 consistente.

## Fase 8 — Contratos de conteúdo e economia (1.1.0)
- [x] Definir contrato genérico de item ou justificar o uso de `MineralDefinition`.
- [x] Definir dados de ferro, ferramenta de cobre, drops, valores e profundidade/região de ocorrência.
- [x] Definir requisitos de ferramenta, feedback e regras de progressão.
- [x] Validar `.tres` e IDs estáveis por teste.

**Critério de conclusão:** contratos tipados aprovados e balanceamento inicial documentado antes da implementação de conteúdo.

## Fase 9 — Minério e ferramentas (1.1.0)
- [x] Adicionar ferro como recurso e bloco configurável.
- [x] Integrar distribuição do ferro ao gerador com versão explícita.
- [x] Adicionar ferramenta de cobre e requisitos de mineração.
- [x] Integrar drops, inventário, depósito, valor e interface.
- [x] Testar o ciclo geração → mineração → drop → inventário → depósito → ferramenta.

**Critério de conclusão:** novo conteúdo funciona de ponta a ponta e possui testes unitários/integração.

## Fase 10 — Balanceamento e qualidade (1.1.0)
- [ ] Testar expedições curtas, médias e longas. (não registrado; levar para a 1.2.0)
- [ ] Medir tempo até a primeira melhoria e profundidade alcançada. (não medido; só a impressão do autor)
- [x] Ajustar distribuição, resistência, drops e preços com base em sessões reais.
- [x] Corrigir regressões e atualizar changelog.

**Critério de conclusão:** progressão compreensível, sem bloqueios involuntários, e critérios de aceite de `RELEASE_1.1.0_PLAN.md` cumpridos.

**Regra:** não iniciar expansão de conteúdo antes de concluir a Fase 7 ou registrar aprovação explícita para cada dívida P0 restante.

## Ideias para a 1.2.0 (do teste do autor)

- Voltar do fundo ao topo demora muito (por exemplo, um elevador).
- Depois de comprar tudo falta objetivo: mais conteúdo e melhorias.
