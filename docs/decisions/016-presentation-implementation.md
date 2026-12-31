# Decisão 016 — Implementação da apresentação da 1.3.0

**Data:** 2026-12-30
**Estado:** implementada em `1.3.0-alpha.1`; aguarda revisão do responsável
**Relacionado:** decisões 007 e 015, `RELEASE_1.3.0_PLAN.md`

- **Luz:** um shader (`pixel_light.gdshader`) substitui a `PointLight2D` e os oclusores nativos da decisão 007. A luz nativa é suave e não desenha quadradinhos. A regra de percepção (`Visibility`) não mudou, e um bloco oculto é sempre opaco.
- **Escala:** o esticamento da janela foi desligado. `ViewScale` escolhe escalas inteiras separadas para a câmera e para a interface.
- **Visor:** o valor da melhoria passou de zoom (1,5 e 1,2) para altura vista (180 e 225 pixels), como na decisão 015. Custo e nível não mudaram.
- **Céu:** 32 linhas acima da superfície, em vez das 24 sugeridas, para cobrir também janelas pequenas com o visor.
- **Montanhas:** 14 a 19 blocos de largura, cume de 5 ou 6, degraus de até 2 e de 2 a 4 blocos de carvão no interior de cada uma. Usam sorteio próprio, então o subsolo de cada seed é o mesmo da v6.
- **Primeira linha do terreno:** fica sempre visível, para a grama aparecer. Ela só tem terra, então nada é revelado.
- **Preferências:** `save_settings.cfg`, ao lado do save, com volumes e escurecimento (a tecla L agora é lembrada).
- **Extra:** F11 alterna a tela cheia.
