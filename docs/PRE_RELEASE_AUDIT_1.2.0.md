# Auditoria pré-release — Deep Miner 1.2.0

**Estado:** checklist de pré-produção; itens precisam ser verificados no repositório de código antes de liberar a implementação completa.
**Baseline documental:** 1.1.0.

## 1. Objetivo

Identificar dependências e riscos introduzidos pela mochila, iluminação, buffs e duas áreas alternativas. Esta auditoria não afirma que os itens estão corrigidos ou que os testes passaram; é uma lista de verificações para a IA implementadora e para a revisão humana.

## 2. Bloqueadores P0

### Inventário e persistência
- [ ] Confirmar modelo atual de inventário e formato real do save 1.1.0.
- [ ] Definir migração explícita do inventário ilimitado para mochila com peso.
- [ ] Garantir que recursos carregados não sejam creditados duas vezes no retorno.
- [ ] Garantir que save interrompido/corrompido não destrua o último save válido.
- [ ] Validar IDs de itens desconhecidos, quantidades negativas, pesos inválidos e capacidades inválidas.
- [ ] Definir o que acontece com itens carregados ao morrer, resgatar ou gerar uma nova mina.
- [ ] Testar compatibilidade com saves anteriores e preservar progresso permanente.

### Mochila
- [ ] Operação `add` atômica: quantidade inteira ou nenhuma alteração.
- [ ] Peso recalculado a partir de definições, não mantido em múltiplos lugares divergentes.
- [ ] Definições sem peso válido são rejeitadas.
- [ ] Capacidade e peso não podem ser negativos ou não finitos.
- [ ] UI atualiza após coleta, perda, descarregamento e mudança de capacidade.

### Iluminação
- [ ] Separar visibilidade visual de estado real do mundo.
- [ ] Evitar revelar depósitos através de paredes sem uma mecânica explícita.
- [ ] Verificar custo de renderização/oclusão em mapas grandes.
- [ ] Oferecer contraste suficiente e opção de reduzir efeitos visuais.
- [ ] Confirmar que menus/base/tutorial não ficam inutilizáveis com visão reduzida.

### Áreas alternativas
- [ ] Não existe dependência obrigatória entre Área A e Área B.
- [ ] Nenhuma área exige item exclusivo da outra.
- [ ] Seeds reproduzem seleção, posição e conteúdo.
- [ ] Validar rotas de entrada/saída e evitar softlocks.
- [ ] Verificar distribuição de recompensas para que ambas sejam viáveis e complementares.

## 3. Riscos P1

- [ ] Buffs temporários expiram corretamente após morte, retorno, pausa e carregamento.
- [ ] Buffs não acumulam sem limite; definir renovação/substituição.
- [ ] Buff de movimento e pulo não quebra colisões, plataformas ou dano de queda.
- [ ] Buff de mineração não ignora requisitos de ferramenta nem causa dano negativo/infinito.
- [ ] Drops múltiplos não contornam a capacidade da mochila.
- [ ] Peso dos cristais não torna a área cristalina uma fonte de valor excessivo por expedição.
- [ ] Melhorias de mochila e lampião têm custo, efeito e feedback consistentes.
- [ ] O retorno automático não dispara em duplicidade ao entrar/sair da zona da base.
- [ ] O jogador recebe mensagem compreensível quando a coleta é bloqueada.

## 4. Matriz mínima de testes

| Área | Cenário | Resultado esperado |
|---|---|---|
| Mochila | Adicionar item dentro do limite | Quantidade e peso atualizados |
| Mochila | Adicionar item acima do limite | Operação recusada sem alteração |
| Mochila | Drop múltiplo parcialmente excede limite | Drop inteiro recusado |
| Mochila | Melhorar capacidade | Capacidade aumenta sem alterar peso |
| Base | Retornar com itens | Transferência única para armazenamento |
| Save | Carregar save 1.1.0 | Migração preserva progresso |
| Save | Item desconhecido/quantidade inválida | Tratamento seguro e registrado |
| Lampião | Começar nova expedição | Visão limitada ao alcance inicial |
| Lampião | Comprar melhoria | Alcance aumenta conforme configuração |
| Visibilidade | Parede entre jogador e minério | Minério não é revelado indevidamente |
| Cristais | Quebrar depósito | Drop múltiplo conforme definição |
| Buff | Consumir cristal de mineração | Velocidade aumenta temporariamente |
| Buff | Consumir cristal de movimento | Movimento e pulo aumentam temporariamente |
| Buff | Expirar efeito | Atributos retornam ao valor correto |
| Áreas | Área B aparece antes da A | Progressão continua possível |
| Áreas | Área A aparece antes da B | Progressão continua possível |
| Geração | Repetir mesma seed/versão | Resultado reproduzível |

## 5. Evidências exigidas para fechar a auditoria

A IA implementadora deve entregar:
- Versão exata do Godot usada.
- Lista de testes executados e saída relevante.
- Testes de migração com cópia de save 1.1.0.
- Seeds usadas para validar as áreas.
- Capturas ou gravação curta da mochila, lampião e buffs.
- Lista de riscos não resolvidos.
- Confirmação de que nenhum dado de produção foi sobrescrito durante testes.

A auditoria só pode ser marcada como concluída após revisão das evidências; marcar uma tarefa como implementada não equivale a validada.


## Acompanhamento das decisões — 29/12/2026

Após a auditoria, foram fechadas as seguintes decisões de design: golpe final de mineração bloqueado quando o drop não cabe (bloco preservado e drop sorteado preservado); depósito automático e cura ao entrar na base, com `E` reservado à loja; regiões no mesmo mundo procedural, fisicamente conectadas; sistema de chunks separado de geração e visibilidade; ocultação completa fora do alcance de visão; luzes e oclusores 2D nativos da Godot; sistema híbrido de cristais com upgrade de luvas e perda do cristal portátil/buff na morte; segunda região definida como Complexo Abandonado; elevadores adiados; dois upgrades universais de peso dos cristais (50% e 0%).

**Atenção:** essas decisões resolvem questões de design, mas não substituem os itens de auditoria técnica. A correção da migração de save 1.1.0, o contrato de drop, os testes de desempenho/chunks, o comportamento de buffs e os ajustes de UI/loja continuam sendo trabalho obrigatório antes da release. Valores numéricos de balanceamento e detalhes de conteúdo ainda não aprovados permanecem em aberto.

**Revisão posterior:** os upgrades de peso dos cristais foram removidos (decisão 010); cristal que não puder ser levado ativa na hora; áreas exploradas ficam mapeadas; os chunks ganharam etapa própria (13B, decisão 011).
