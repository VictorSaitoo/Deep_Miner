# Deep Miner — Plano da Release 1.2.0

**Estado:** planejamento aprovado em nível de direção e regras centrais; conteúdo e balanceamento detalhado ainda sujeitos a validação.
**Baseline:** 1.1.0.
**Tipo:** expansão de conteúdo e sistemas.
**Responsável pela implementação:** IA programadora, sob revisão do responsável pelo projeto.

## 1. Visão da release

A 1.2.0 deve aprofundar o ciclo de expedição, tornando a preparação, a coleta, a exploração e o retorno decisões relevantes. A atualização será equilibrada entre exploração, progressão e evolução da base. O escopo é maior que uma atualização corretiva, mas deve ser entregue em incrementos testáveis.

Pilares:
1. **Exploração:** duas áreas novas, geradas/selecionadas de forma que a ordem de descoberta não determine a progressão.
2. **Gerenciamento de expedição:** mochila limitada por peso, com coleta bloqueada ao atingir a capacidade.
3. **Identidade e leitura do mundo:** visibilidade limitada por iluminação; o jogador começa com alcance de visão reduzido e pode melhorá-lo.
4. **Mineração e progressão:** cristais leves, maior rendimento potencial e cristais consumíveis que concedem buffs temporários.
5. **Base:** descarregamento automático da mochila ao retornar à base e pontos de melhoria para mochila/iluminação/equipamentos.

## 2. Decisões centrais confirmadas

| Tema | Decisão |
|---|---|
| Capacidade da mochila | Peso total carregado |
| Mochila cheia | Bloquear novas coletas; não descartar automaticamente |
| Armazenamento na base | Depósito automático ao entrar na base; cura completa na entrada; `E` abre a loja |
| Estrutura de áreas | Duas áreas novas; ordem de acesso/descoberta não deve criar dependência de progressão entre elas |
| Visibilidade | Começar com alcance reduzido e permitir melhorias compradas/desbloqueadas |
| Cristais especiais | Buffs temporários; ativação imediata no início; luvas permitem levar um cristal. Cristal que não puder ser levado ativa na hora |
| Peso dos cristais | Peso normal na mochila; sem upgrades de peso (decisão 010, revista) |
| Áreas exploradas | Ficam mapeadas e escurecidas; o nunca visto fica oculto |

## 3. Sistema de mochila

### 3.1 Regras

- A mochila pertence à expedição e armazena recursos coletados.
- Cada definição de item/minério deve informar `weight_per_unit` (peso por unidade), além dos campos já existentes.
- A capacidade é medida em unidades de peso abstratas (ex.: kg apenas como apresentação de UI; a unidade de domínio deve ser consistente).
- A coleta só é aceita se `current_weight + drop_weight <= capacity`.
- Se a coleta exceder a capacidade, a coleta inteira é recusada por padrão. Não coletar parcialmente um drop nesta primeira versão.
- Não descartar nem substituir recursos automaticamente.
- Ao entrar na base, transferir automaticamente todos os recursos elegíveis para o armazenamento protegido e restaurar completamente a vida. Ambos os efeitos ocorrem uma única vez por entrada. `E` abre a loja e não deposita nem cura.
- O sistema deve impedir duplicação: uma unidade não pode permanecer na mochila e ser creditada no armazenamento ao mesmo tempo.
- O golpe final de mineração é recusado quando o drop não cabe: o bloco permanece intacto e o resultado aleatório do drop é preservado para a próxima tentativa, sem rerrolagem.
- As regras de morte dos cristais são específicas: estoque da base protegido; cristal portátil perdido na morte; buff ativo encerrado imediatamente. A seleção do cristal portátil é refeita na base.

### 3.1.1 Entrada na base

- "Entrar" é passar de fora para dentro da zona. Um novo depósito e cura exigem ter saído antes; pular dentro da zona não conta como saída.
- Ao começar o jogo, abrir uma mina nova ou renascer, o jogador já está na base: nada dispara.
- O dano de queda é aplicado antes. Se matar, vale a derrota e não há depósito nem cura; se não matar, ocorrem o depósito e a cura.
- UI deve mostrar peso atual, capacidade e feedback claro quando a coleta for bloqueada.

### 3.2 Fórmulas/contratos

`current_weight = sum(quantity[item_id] * item_definition.weight_per_unit)`

`can_add(item_id, quantity) = quantity > 0 AND current_weight + quantity * weight_per_unit <= capacity`

`add` deve ser atômico: ou adiciona a quantidade completa, ou não altera estado.

### 3.3 Balanceamento inicial (proposta, não valor aprovado)

- Mochila inicial: 100 unidades de peso.
- Melhorias sugeridas: 150, 225 e 325.
- Pesos de minérios devem ser definidos por `ItemDefinition`, com cristais da área cristalina mais leves que cobre/ferro em relação ao valor e rendimento esperado.
- Os valores finais precisam ser calibrados com sessões de jogo; não codificar números espalhados em scripts.

## 4. Iluminação e alcance de visão

- Remover a visibilidade global permanente do mapa durante a expedição.
- O jogador começa com alcance de visão reduzido, mas suficiente para navegar e minerar. Melhorias podem ampliá-lo.
- Um lampião/lanterna fornece a iluminação portátil. A luz física e a percepção são sistemas separados, com raios a definir.
- Áreas nunca vistas ficam completamente ocultas. Áreas já exploradas permanecem mapeadas e escurecidas, como foram vistas pela última vez. Essa memória vale para a mina atual e não é salva.
- O contorno da mira só aparece sobre blocos visíveis no momento.
- A base deve oferecer melhorias que aumentem o alcance, a intensidade ou a qualidade da iluminação.
- O mapa pode continuar existindo integralmente no estado do mundo; o que muda é a apresentação ao jogador (visibilidade/fog of war), não a geração nem a existência dos blocos.
- O minerador nunca deve ficar sem enxergar os blocos que alcança.
- Iluminação não deve revelar automaticamente todos os recursos através de paredes. Visibilidade de cenário e detecção de minério são sistemas separados.
- A implementação aprovada usa luzes e oclusores 2D nativos da Godot, integrados ao carregamento de chunks. Oclusão impede ver minérios através de paredes. A lógica de visibilidade/descoberta continua necessária, pois luzes 2D não ocultam sozinhas regiões distantes. Medir desempenho em mapas maiores.
- A implementação deve considerar acessibilidade: opção para reduzir efeitos de escurecimento/piscar e manter contraste suficiente.

### Melhorias propostas

Níveis de lampião podem aumentar o raio de iluminação. Valores de raio, custo e intensidade são parâmetros de balanceamento ainda não aprovados.

## 5. Áreas novas

As duas regiões fazem parte de uma única mina procedural e são conectadas fisicamente por passagens naturais, sem troca de mapa, cena ou tela. Cada região tem geração própria de estruturas e recursos, mas não depende de recursos exclusivos da outra. A ordem de descoberta é independente. A geração, o carregamento e a visibilidade devem ser sistemas separados. O carregamento usa chunks próximos à câmera, com margem contra pop-in, preservando alterações e estado dos chunks descarregados.

As duas áreas devem ser alternativas independentes, sem ordem fixa obrigatória. A geração ou seleção deve permitir que qualquer uma seja encontrada primeiro, mantendo requisitos de entrada, recompensas e dificuldade compatíveis com o estágio de progressão em que aparece.

### Área A — Cavernas Cristalinas (conceito aprovado)

Identidade:
- Cavernas com cristais luminosos e depósitos de minerais cristalinos.
- Minérios cristalinos têm peso-base inferior ao dos minérios comuns. Cristais consumíveis têm o peso definido no item.
- Depósitos podem conceder múltiplas unidades por bloco, com quantidade configurada por dados e balanceada por teste.
- Incluir dois consumíveis cristalinos distintos:
  - **Cristal de Foco** (nome provisório): buff temporário de velocidade de mineração.
  - **Cristal de Impulso** (nome provisório): buff temporário de velocidade de movimento e altura/impulso do pulo.
- Sem as luvas, coletar um cristal ativa o efeito na hora. Com as luvas, ele é levado no espaço portátil e ativado por um botão. Se o espaço estiver ocupado ou a mochila não comportar o peso, o cristal ativa na hora.
- Efeitos, duração, raridade, limites de acúmulo e regras de renovação ainda precisam de ADR/validação de balanceamento.
- Os buffs devem ter duração visível e comportamento determinístico; não permitir acumulação infinita.

### Área B — Complexo Abandonado (conceito escolhido; conteúdo detalhado em aberto)

Identidade provisória:
- Antiga instalação subterrânea de mineração, com salas, depósitos e estruturas abandonadas.
- Pode incluir máquinas quebradas, depósitos industriais, salas trancadas e rotas alternativas.
- Identidade industrial/artificial em contraste com as Cavernas Cristalinas naturais e brilhantes. Máquinas enferrujadas, estruturas artificiais, túneis construídos e desmoronados e obstáculos mecânicos são referências conceituais; recursos, inimigos e mecânicas específicas ainda não foram decididos.
- Recompensas devem complementar, não substituir, as da área cristalina.
- Não tornar a área obrigatória para desbloquear a área cristalina, nem o inverso.

### Regra de progressão independente

- Ambas as áreas devem ser acessíveis por caminhos/requisitos equivalentes em termos de progressão.
- Desbloquear ou visitar uma não pode ser pré-requisito para entrar na outra.
- A dificuldade pode variar, mas ambas devem ser viáveis no mesmo intervalo geral de progressão.
- A ordem aleatória não pode causar softlock, perda de conteúdo ou exigência de item encontrado exclusivamente na outra área.
- Seeds devem permitir reproduzir qual área apareceu e onde.

## 6. Base e progressão

Sistemas candidatos:
- Estação de mochila: comprar melhorias de capacidade.
- Estação de iluminação: melhorar lampião/lanterna.
- Armazém: visualizar recursos protegidos e confirmar descarregamento automático.
- Oficina: fabricar/comprar ferramentas e equipamentos.
- Elevador/pontos de retorno: avaliar como recurso de qualidade de vida, sem tornar a exploração trivial.

O descarregamento automático é regra confirmada. A interface pode exibir um resumo da transferência, mas não exigir uma ação manual de transferência.

## 7. Itens de mineração

Candidatos para avaliação, não todos obrigatórios:
- Scanner de minérios: detecta depósitos próximos sem revelar através de qualquer parede de forma ilimitada.
- Broca portátil: ferramenta alternativa com limitações/custo próprios.
- Lampião melhorável: equipamento central da visibilidade.
- Consumíveis cristalinos: buffs temporários da área cristalina.

Não adicionar itens redundantes. Cada item deve criar uma decisão ou utilidade claramente diferente.

## 8. Cristais consumíveis: transporte

- Sem as luvas, coletar ativa o efeito na hora e nada entra na mochila.
- O upgrade de luvas desbloqueia um espaço portátil, para um cristal, e a ativação manual por um botão. O cristal levado conta no peso da mochila.
- Se o espaço estiver ocupado ou a mochila não comportar o peso, o cristal ativa na hora. O bloco é quebrado normalmente e nada é enviado à base durante a expedição.
- Na base, o jogador escolhe o cristal da próxima expedição entre os do estoque protegido.
- Na morte, o estoque da base permanece, o cristal portátil é perdido e o buff ativo termina.
- Em aberto: como o estoque da base recebe cristais, já que a coleta não envia mais excedentes. Proposta: o cristal portátil não usado é guardado ao entrar na base.

## 9. Escopo mínimo obrigatório da 1.2.0

1. Mochila baseada em peso e coleta atômica bloqueada ao exceder capacidade.
2. Descarregamento automático na base, sem duplicação/perda indevida.
3. Sistema de iluminação com alcance inicial reduzido e pelo menos uma melhoria.
4. Cavernas Cristalinas com minérios leves e drops configuráveis.
5. Dois cristais consumíveis com os buffs temporários especificados.
6. Duas áreas novas com ordem de acesso independente; a segunda área deve ter identidade e recompensas definidas antes da implementação.
7. Integração com save, UI, progressão e economia.
8. Testes unitários, integração, migração de save e sessões manuais.

## 10. Fora do escopo até aprovação específica

- Multiplayer.
- Crafting complexo com árvore extensa de receitas.
- Combate/bosses obrigatórios.
- Sistema de fome, sede ou durabilidade de equipamento.
- Perda permanente de itens equipados.
- Elevadores e melhorias de elevador.
- Geração infinita do mundo; o carregamento por chunks próximos à câmera é infraestrutura de desempenho e preservação de estado, não geração infinita.
- Bloqueios de progressão entre as duas novas áreas.

## 11. Etapas de implementação

### Etapa 12 — Fechamento documental e auditoria
- Sincronizar estado real da 1.1.0.
- Confirmar versão e resultados de testes.
- Auditar save e inventário atual.
- Produzir ADRs da mochila, iluminação e áreas alternativas.

### Etapa 12B — Fundação técnica e correção de save
- Corrigir migração do save 1.1.0 antes de alterar schema: preservar cobre, ferro, botas, picareta e recorde/profundidade.
- Generalizar definições de itens/economia/melhorias sem alterar o comportamento atual.
- Resolver contrato de drop e testes de inventário antes de ligar a mochila.

### Etapa 13 — Mochila e armazenamento
- Definições de peso.
- Cálculo de capacidade.
- Coleta atômica.
- UI e feedback.
- Transferência automática.
- Save/migração e testes.

### Etapa 13B — Mundo ampliado e chunks
- Ver decisão 011. Vem antes da iluminação, que depende do carregamento.
- Mapa maior, ainda sem as novas regiões, com geração separada da instanciação.
- Carregar e descarregar chunks preservando o estado.
- Medir desempenho antes de seguir.

### Etapa 14 — Iluminação e lampião
- Alcance inicial reduzido.
- Melhorias compráveis.
- Integração com exploração e UI.
- Testes de visibilidade e acessibilidade.

### Etapa 15 — Cavernas Cristalinas e buffs
- Bioma/área.
- Depósitos cristalinos leves e drops múltiplos.
- Consumíveis e duração dos buffs.
- Balanceamento inicial.

### Etapa 16 — Complexo Abandonado
- Definir blocos, recursos, estruturas e recompensas próprias, sem presumir mecânicas ainda não aprovadas.
- Implementar a região conectada fisicamente às Cavernas Cristalinas no mesmo mundo.
- Testar geração em ordens/seeds diferentes e preservar estado dos chunks.

### Etapa 17 — Integração e release
- Testes completos.
- Migração de saves.
- Balanceamento de mochila, iluminação e recompensas.
- Revisão de documentação, changelog e versão.

## 12. Critérios de aceite

- Nenhuma coleta pode exceder a capacidade.
- Uma coleta recusada não altera inventário, mundo ou peso.
- Ao entrar na base, todos os itens elegíveis são transferidos e a vida é restaurada uma única vez por entrada; `E` abre a loja.
- O golpe final que produziria drop acima da capacidade é recusado sem destruir o bloco nem rerrolar o drop.
- Cristais portáteis respeitam o upgrade de luvas, o limite de um, o peso na mochila e as regras de morte.
- Um cristal que não puder ser levado ativa na hora.
- Áreas exploradas permanecem mapeadas; o nunca visto fica oculto.
- Chunks recarregados preservam blocos removidos, dano e drops já sorteados.
- As metas de desempenho da decisão 011 são medidas e registradas.
- Saves 1.1.0 carregam sem perder progresso; a migração é versionada e testada.
- O jogador não vê o mapa inteiro desde o início.
- Melhorias de lampião aumentam o alcance de forma verificável.
- Cristais da área cristalina são efetivamente mais leves por unidade que os minérios comuns definidos como referência.
- Drops múltiplos respeitam a capacidade da mochila.
- Buffs têm duração, efeito, expiração e regras de renovação testadas.
- Cada área pode ser encontrada primeiro sem bloquear a outra.
- Seeds reproduzem a distribuição/seleção das áreas.
- Todos os testes automatizados passam e os resultados são registrados com versão do build.
- Não há regressões no ciclo base → expedição → retorno → progressão.

## 13. Regras para a IA implementadora

- Não inventar valores finais de balanceamento quando o plano os marca como proposta.
- Não alterar regras aprovadas sem solicitar decisão.
- Usar `Resource`s tipados para definições de itens, cristais, upgrades, áreas e blocos.
- Manter lógica de peso, coleta, buffs, geração e migração testável sem cenas.
- Atualizar ADRs, `ARCHITECTURE.md`, `GAME_DESIGN.md`, `PROGRESSION.md`, `WORLD_GENERATION.md` e `CHANGELOG.md` quando a implementação mudar contratos.
- Trabalhar em commits separados por sistema; não misturar documentação, correção e feature no mesmo commit sem necessidade.
- Entregar resumo de arquivos alterados, testes executados, resultados e riscos restantes.
