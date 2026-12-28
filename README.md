# Deep Miner

**Documentação do projeto — versão 0.9.0**

Deep Miner é um jogo 2D de plataforma e mineração com progressão roguelike. O jogador controla um minerador que explora um mundo subterrâneo vertical, escava blocos manualmente, coleta recursos, encontra cavernas e estruturas especiais e investe parte do que conquista em melhorias permanentes.

## Estado do projeto

- Etapa: MVP integrado (Fase 6); falta a validação final jogando.
- Versão documental: `0.9.0`.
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

Enquanto o jogo estiver em desenvolvimento inicial, usar `0.MINOR.PATCH`.

- `0.1.0`: baseline inicial de planejamento.
- `0.2.0`: tecnologia e convenções arquiteturais aprovadas.
- Aumentar MINOR quando uma etapa ou conjunto relevante de funcionalidades for concluído.
- Aumentar PATCH para correções e ajustes menores na documentação ou implementação.
- Não sobrescrever decisões aprovadas sem registrar a alteração.
