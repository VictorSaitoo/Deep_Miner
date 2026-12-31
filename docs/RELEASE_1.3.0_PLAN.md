# Release 1.3.0 — Apresentação: HUD, arte e som

**Estado:** ordem aprovada pelo responsável; implementação não iniciada
**Baseline:** 1.2.0 (hoje em `1.2.0-alpha.12`, ainda a fechar)

## 1. Objetivo
Tornar o jogo legível e agradável para quem nunca o jogou, sem criar mecânicas nem conteúdo novo.

## 2. Escopo
### HUD e inventário
- HUD fixa só com vida, peso/capacidade e ferramenta. Cristal guardado, efeitos e avisos aparecem quando existem.
- Inventário à parte, com categorias, nome, ícone, quantidade, peso e saldo da base.
- Loja organizada por categorias, mostrando nível atual, efeito do próximo e custo.
- Telas de ajuda, morte, estatísticas e confirmação no mesmo estilo.

### Arte em pixel art
- Minerador: parado, andando, pulando, caindo e minerando.
- Blocos em 16×16, com rachaduras de dano; dinamite acesa e explosão.
- Base, céu e fundos da mina, das Cavernas Cristalinas e do Complexo.
- Ícones de itens e melhorias.

### Som
- Passos, pulo, queda, picareta, bloco quebrando, coleta, recusa, compra, cristal, pavio, explosão e morte.
- Ambiente por região (opcional).
- Volume de efeitos e de ambiente, salvo entre sessões.

## 3. Fora do escopo
Forjas, Golden, estruturas, perigos ambientais, elevador, itens novos e mudanças de balanceamento. Correções de bugs continuam permitidas.

## 4. Regras técnicas
- Arte e som apenas observam o domínio (sinais e estado); não alteram regras.
- Texturas e ícones referenciados pelos `Resource`s existentes (`BlockDefinition`, `ItemDefinition`).
- Preferências (volume, escurecimento) em arquivo próprio, sem mudar o save de progresso.
- Origem e licença de todo arquivo de arte e som registradas em documento de créditos.
- A névoa e a mira continuam sem revelar o que não está visível.

## 5. Etapas
1. Definições pendentes (seção 7).
2. HUD, inventário e loja.
3. Arte dos blocos e do minerador; depois base, fundos e ícones.
4. Sons e opções de volume.
5. Validação, desempenho e release.

## 6. Critérios de aceite e testes
- Todos os textos legíveis e sem sobreposição em 1440×810 e 1920×1080, em tela cheia e janela.
- Cada bloco é reconhecível sem depender só da cor, inclusive com o lampião no nível inicial.
- Pixels uniformes, sem tremor, com a câmera parada e em movimento, com e sem o visor.
- Cada evento listado tem um som; o volume zero silencia e é lembrado.
- Testes automatizados atuais aprovados e save anterior carregado sem perda.
- FPS comparado com a 1.2.0 no computador do autor.
- Uma pessoa que nunca jogou consegue minerar, voltar e comprar sem explicação.
- Aparência e som são validados pelo autor; o assistente não consegue ouvir os sons.

## 7. Definições pendentes
- Estilo: escuro e misterioso ou colorido e cartunesco.
- Origem da arte e dos sons: gerados no projeto (simples), feitos por terceiros ou bibliotecas com licença livre.
- Tecla do inventário e se ele pausa o jogo.
- Escala da câmera: o zoom atual de 1,5× gera escala não inteira em 1440×810 (4,5×), o que deforma pixel art. Opções: zoom inteiro (2×, visão mais fechada), outra resolução base, ou aceitar a irregularidade.
