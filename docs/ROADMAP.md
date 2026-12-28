# Roadmap — Deep Miner

**Versão:** 0.3.0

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
- [ ] Implementar seed.
- [ ] Gerar terreno vertical.
- [ ] Distribuir materiais.
- [ ] Gerar espaços vazios e cavernas simples.
- [ ] Validar continuidade e jogabilidade.

**Critério de conclusão:** uma expedição gera um mapa reproduzível por seed e versão do gerador.

## Fase 5 — Expedição e progressão
- [ ] Criar estado de expedição.
- [ ] Implementar retorno à base.
- [ ] Separar recursos carregados e protegidos.
- [ ] Implementar encerramento por derrota.
- [ ] Implementar perda parcial.
- [ ] Implementar uma melhoria permanente.
- [ ] Salvar profundidade máxima em save versionado.

**Critério de conclusão:** o ciclo de expedição, retorno/derrota e melhoria funciona.

## Fase 6 — MVP integrado
- [ ] Integrar sistemas.
- [ ] Criar interface mínima.
- [ ] Corrigir bugs críticos.
- [ ] Testar seeds diferentes.
- [ ] Ajustar ritmo e dificuldade.
- [ ] Atualizar documentação e changelog.

**Critério de conclusão:** uma sessão completa é jogável do início ao fim, com progressão entre tentativas.

## Fora do primeiro ciclo

Chefes, múltiplos biomas completos, árvores extensas de habilidades, crafting complexo, história elaborada e grande variedade de inimigos e eventos serão avaliados depois do MVP.
