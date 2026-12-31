# Deep Miner

**Documentação do projeto — linha 1.2.0 em validação; planejamento aprovado da 1.3.0**

Deep Miner é um jogo 2D de plataforma e mineração com progressão roguelike. O jogador explora um mundo subterrâneo, minera blocos manualmente, coleta recursos, descobre regiões e estruturas e investe o que conquista em melhorias permanentes.

## Estado do projeto

- **Linha atual em validação:** versão 1.2.0, documentada até `1.2.0-alpha.11`; ainda não declarada concluída.
- **Próxima release planejada:** versão 1.3.0 — Golden, produção na base e perigos ambientais.
- **Foco da 1.3.0:** expansão vertical, ouro para fabricação, até três forjas, estruturas raras e sobrevivência ambiental anunciada.
- **Tecnologia:** Godot 4.8 + GDScript tipado.
- **Direção visual:** pixel art; câmera lateral (side view).
- **Mundo:** exploração subterrânea vertical, com regiões e áreas especiais.

A linha 1.2.0 introduziu, em alphas, mochila por peso, armazenamento automático, chunks, iluminação, Cavernas Cristalinas, Complexo Abandonado, cristais e dinamite. A validação final da 1.2.0 continua pendente. A 1.3.0 está planejada para expandir a mina até Golden e introduzir produção temporizada na base, estruturas raras e perigos ambientais anunciados.

## Como rodar

1. No Godot 4.8, **Importar** → selecione `project.godot`.
2. Aperte **F5**. Controles: A/D ou setas; Espaço/W/↑ pulam; S/↓ + pulo desce da plataforma; o mouse aponta o bloco; segure o botão esquerdo para minerar; entrar na base deposita e cura; nela, E abre a loja e N gera outra mina; R pede resgate; F3 mostra o desempenho; L reduz o escurecimento; F usa o cristal guardado; Esc mostra a ajuda e pausa.

Testes (no terminal, na pasta do projeto, depois de abrir o projeto uma vez):

```
godot --headless --script res://tests/unit/test_player_movement.gd
godot --headless --script res://tests/unit/test_world_grid.gd
godot --headless --script res://tests/unit/test_block_targeting.gd
godot --headless --script res://tests/unit/test_world_generator.gd
godot --headless --script res://tests/unit/test_progress.gd
godot --headless --script res://tests/unit/test_mining_rules.gd
godot --headless --script res://tests/unit/test_save_service.gd
godot --headless --script res://tests/unit/test_backpack.gd
godot --headless --script res://tests/unit/test_chunks.gd
godot --headless --script res://tests/unit/test_visibility.gd
godot --headless --script res://tests/unit/test_crystals.gd
godot --headless --script res://tests/unit/test_explosives.gd
godot --headless --script res://tests/unit/test_stats.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_room_smoke.gd
```

## Documentos

| Documento | Conteúdo |
|---|---|
| [GDD.md](docs/GDD.md) | Fonte da verdade para visão, pilares e escopo macro |
| [GAME_DESIGN.md](docs/GAME_DESIGN.md) | Regras e contratos operacionais de gameplay |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Stack, módulos, dados e persistência |
| [WORLD_GENERATION.md](docs/WORLD_GENERATION.md) | Geração procedural, regiões e áreas |
| [PROGRESSION.md](docs/PROGRESSION.md) | Economia, morte, equipamentos e melhorias |
| [ROADMAP.md](docs/ROADMAP.md) | Fases e critérios de conclusão |
| [PRE_EXPANSION_AUDIT.md](docs/PRE_EXPANSION_AUDIT.md) | Auditoria técnica anterior à expansão |
| [RELEASE_1.1.0_PLAN.md](docs/RELEASE_1.1.0_PLAN.md) | Histórico do planejamento da 1.1.0 |
| [RELEASE_1.2.0_PLAN.md](docs/RELEASE_1.2.0_PLAN.md) | Plano histórico da expansão 1.2.0 |
| [RELEASE_1.3.0_PLAN.md](docs/RELEASE_1.3.0_PLAN.md) | Plano aprovado da próxima release |
| [PRE_RELEASE_AUDIT_1.2.0.md](docs/PRE_RELEASE_AUDIT_1.2.0.md) | Verificações técnicas antes da 1.2.0 |
| [CHANGELOG.md](docs/CHANGELOG.md) | Histórico de versões |
| [decisions/](docs/decisions/) | Decisões de projeto e ADRs, incluindo a direção da 1.3.0 |

## Princípios de desenvolvimento

1. Separar regras de jogo, apresentação, dados e geração procedural.
2. Preferir sistemas configuráveis por dados em vez de regras duplicadas.
3. Usar GDScript tipado e `Resource`s tipados para definições de conteúdo.
4. Manter lógica de domínio testável sem depender de cenas ou nós.
5. Preservar saves existentes por migrações explícitas e versionadas.
6. Não tratar propostas de balanceamento como valores finais sem testes e aprovação.
7. Registrar decisões importantes em ADRs e mudanças no changelog.
8. Não declarar uma versão concluída antes de validar build, testes, migração de save e changelog.

## Convenção de versão

- `1.0.0`: baseline/MVP integrado, conforme declaração do responsável.
- `1.0.1`: estabilização.
- `1.1.0`: ferro, ferramentas, botas, loja e estabilização do save, conforme documentação da release.
- `1.2.0`: linha de alphas em validação; não declarada concluída.
- `1.3.0`: planejamento aprovado; implementação pendente.
- Incrementar MINOR para funcionalidades compatíveis; PATCH para correções; MAJOR para mudanças incompatíveis relevantes.
