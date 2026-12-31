# Relatório de testes — 1.3.0-alpha.1

**Data:** 2026-12-30 · Godot 4.8 stable (Steam), Windows 11.

## Automatizados
14 testes unitários e 2 de integração, todos com saída 0. Novos: `test_presentation` (escalas, céu, ícones, texturas, interior oculto e preferências) e as regras das montanhas em 1000 seeds.

## Verificações no jogo
| Item | Resultado |
|---|---|
| Telas em 1280×720, 1366×768, 1440×810, 1920×1080, 2560×1440 e 2560×1080 | Capturas conferidas; textos sem sobreposição |
| Pixels uniformes | 1920×1080: nenhum bloco 6×6 irregular na área medida, parado e andando |
| Subir e descer as duas montanhas e voltar | 12 de 12 seeds, sem dano |
| Save da 1.2.0-alpha.12 (cópia de um save real) | Carregado com itens, melhorias e recorde |
| FPS, sem vsync, 1440×810, mesmo trajeto | 1.2.0: 424 · 1.3.0: 892 (média, uma medição de 8 s em cada) |

## Falta validar com pessoas
- Ouvir os sons e ajustar volumes: o assistente não ouve.
- Aparência, no gosto do autor.
- FPS no computador do autor.
- Tela cheia (F11), que não foi testada.
- Uma pessoa que nunca jogou conseguir minerar, voltar e comprar sem explicação.
