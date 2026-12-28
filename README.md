# Deep Miner

**Documentação do projeto — baseline declarada 1.0.0**

Deep Miner é um jogo 2D de plataforma e mineração com progressão roguelike. O jogador controla um minerador que explora um mundo subterrâneo vertical, escava blocos manualmente, coleta recursos, encontra cavernas e estruturas especiais e investe parte do que conquista em melhorias permanentes.

## Estado do projeto

- Etapa: MVP integrado; o responsável pelo projeto informa que a versão atual é `1.0.0`.
- **Atenção:** o `project.godot` incluído neste ZIP ainda informa `0.9.1`; sincronizar o metadado após validar a build 1.0.0.
- Próxima entrega planejada: `1.1.0`, condicionada à auditoria pré-expansão.
- Direção visual: pixel art.
- Câmera: lateral (side view).
- Mundo: vertical, contínuo na exploração, com regiões e biomas reconhecíveis.
- Tecnologia aprovada: **Godot 4.8 + GDScript tipado**.

## Como rodar

1. No Godot 4.8, **Importar** → selecione `project.godot`.
2. Aperte **F5**. Controles: A/D ou setas; Espaço/W/↑ pulam; S/↓ + pulo desce da plataforma; o mouse aponta o bloco; segure o botão esquerdo para minerar; na base, E deposita, U melhora a picareta e N gera outra mina; R pede resgate; Esc mostra a ajuda e pausa.

Testes (no terminal, na pasta do projeto, depois de abrir o projeto uma vez):

```
godot --headless --script res://tests/unit/test_player_movement.gd
godot --headless --script res://tests/unit/test_world_grid.gd
godot --headless --script res://tests/unit/test_block_targeting.gd
godot --headless --script res://tests/unit/test_world_generator.gd
godot --headless --script res://tests/unit/test_progress.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd
godot --headless --fixed-fps 60 --script res://tests/integration/test_room_smoke.gd
```

## Documentos

| Documento | Conteúdo |
|---|---|
| [GDD.md](docs/GDD.md) | Fonte da verdade para visão, pilares e escopo do MVP |
| [GAME_DESIGN.md](docs/GAME_DESIGN.md) | Regras e contratos operacionais de gameplay |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Stack, organização técnica, módulos, dados e persistência |
| [WORLD_GENERATION.md](docs/WORLD_GENERATION.md) | Geração procedural e organização do mundo |
| [PROGRESSION.md](docs/PROGRESSION.md) | Economia, morte e melhorias |
| [ROADMAP.md](docs/ROADMAP.md) | Fases de desenvolvimento e critérios de conclusão |
| [PRE_EXPANSION_AUDIT.md](docs/PRE_EXPANSION_AUDIT.md) | Correções e riscos que devem ser tratados antes de expandir |
| [RELEASE_1.1.0_PLAN.md](docs/RELEASE_1.1.0_PLAN.md) | Escopo, fases e critérios de aceite da próxima versão |
| [CHANGELOG.md](docs/CHANGELOG.md) | Histórico de versões |
| [decisions/](docs/decisions/) | Decisões de projeto registradas |

## Princípios de desenvolvimento

1. Manter o escopo pequeno até existir um ciclo de jogo funcional.
2. Separar regras de jogo, apresentação, dados e geração procedural.
3. Preferir sistemas configuráveis por dados em vez de regras duplicadas.
4. Registrar mudanças importantes nos documentos e no changelog.
5. Não implementar sistemas futuros antes de existir uma necessidade validada.
6. Usar GDScript tipado e `Resource`s tipados para definições de conteúdo.
7. Manter lógica de domínio testável sem depender de cenas ou nós.

## Convenção de versão

A versão atual é tratada como `1.0.0` por declaração do responsável pelo projeto. O metadado `config/version` em `project.godot` ainda precisa ser sincronizado com a release validada.

- `1.0.0`: baseline/MVP integrado, conforme declaração do responsável.
- `1.1.0`: próxima entrega planejada neste roadmap.
- Incrementar MINOR para funcionalidades compatíveis; PATCH para correções; MAJOR somente para mudanças incompatíveis relevantes.
- Não anunciar uma versão como concluída antes de validar build, testes e changelog.
