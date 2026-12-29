# Relatório de testes — 1.0.1

**Data:** 2026-12-28 · **Ambiente:** Godot 4.8 stable, Linux x86_64, headless.
**Comando:** `godot --headless --fixed-fps 60 --script res://tests/<arquivo>.gd` (após `godot --headless --import`).

## Resultado automatizado
```
== unit/test_player_movement (saída 0)
unit: 0 falha(s)
== unit/test_world_grid (saída 0)
world_grid: 0 falha(s)
== unit/test_block_targeting (saída 0)
block_targeting: 0 falha(s)
== unit/test_mining_rules (saída 0)
mining_rules: 0 falha(s)
== unit/test_progress (saída 0)
progress: 0 falha(s)
== unit/test_save_service (saída 0)
save_service: 0 falha(s)
== unit/test_world_generator (saída 0)
cobre por mapa: 144 a 214 (1000 seeds)
world_generator: 0 falha(s)
== integration/test_room_smoke (saída 0)
degrau y=480: ok
degrau y=448: ok
degrau y=416: ok
degrau y=384: ok
mineracao: 1 cobre
integracao: ok (pulo 54.6 px)
== integration/test_mine_smoke (saída 0)
seed=610391 gerador=v1
vida apos queda: 30
morte: ok
mina: ok
```

## Sessão manual (responsável: autor) — concluída (informado pelo autor)
- [x] Abrir com o save atual: banco, picareta e recorde preservados.
- [x] Minerar, depositar e comprar a melhoria.
- [x] Morrer por queda e usar o resgate.
- [x] Gerar nova mina, fechar e reabrir o jogo.

## Riscos registrados
- A expedição ativa não é retomada (decisão aprovada).
- O save continua em `user://save.json` (e não em `user://saves/`) para preservar o progresso.
- Leitura de entrada e entrega de drops continuam no `MiningController`.
- Caminho de descida é garantido por todo bloco gerado ser minerável com a picareta inicial; isso precisa ser revisto quando houver ferro. O caminho de volta depende de o jogador cavar degraus.
