# Decisão 008 — Cavernas Cristalinas e consumíveis de buff

**Estado:** aprovada em nível conceitual para especificação da 1.2.0.
**Release-alvo:** 1.2.0.

## Contexto
A 1.2.0 adicionará uma área subterrânea cristalina e itens especiais que incentivem a exploração e ampliem as escolhas de expedição.

## Decisões
- Criar a área **Cavernas Cristalinas**.
- Recursos cristalinos devem ter peso por unidade inferior ao de minérios comuns de referência, para aumentar a eficiência de carga da mochila.
- Depósitos cristalinos podem soltar múltiplas unidades; a quantidade deve ser configurável por definição de conteúdo.
- Incluir dois consumíveis distintos:
  1. Cristal de Foco (nome provisório): aumenta temporariamente a velocidade de mineração.
  2. Cristal de Impulso (nome provisório): aumenta temporariamente a velocidade de movimento e o impulso/altura do pulo.
- Buffs precisam ter duração, expiração e regra explícita de renovação/acúmulo.
- Efeitos e valores numéricos não estão aprovados e devem ser balanceados.

## Consequências
- Buffs devem ser representados por dados configuráveis e estado temporário de expedição.
- O peso reduzido e os drops múltiplos devem ser testados em conjunto com o limite da mochila.
- Buffs não podem ignorar requisitos de ferramenta ou quebrar colisões/física.
- Inicialmente, coletar um cristal ativa seu efeito imediatamente.
- Um upgrade de luvas desbloqueia o transporte de um cristal portátil e sua ativação manual por um único botão. O espaço portátil comporta apenas um cristal.
- Se o espaço portátil estiver ocupado, cristais coletados em seguida vão diretamente para o armazenamento da base. Na base, o jogador pode selecionar/trocar o cristal que levará.
- O espaço portátil é separado do estoque protegido da base. Ativar manualmente consome o cristal portátil e inicia o buff.
- Na morte, cristais guardados na base permanecem protegidos; o cristal carregado na expedição é perdido; qualquer buff ativo termina imediatamente. Para uma nova expedição, o jogador escolhe novamente um cristal na base.
- O peso dos cristais consumíveis segue a decisão 006: peso normal no início, reduzido à metade no primeiro upgrade universal e zerado no segundo upgrade universal.
