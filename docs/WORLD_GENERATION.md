# World Generation — Deep Miner

**Versão:** 0.1.0  
**Estado:** proposta de design

## 1. Objetivo

Criar um mundo subterrâneo vertical que pareça contínuo durante a exploração, mas apresente regiões com identidade própria. A geração deve produzir variedade sem criar mapas impossíveis, inacessíveis ou sem progressão.

## 2. Modelo híbrido

O mundo combina:
- Continuidade espacial: o jogador explora e desce sem tratar cada camada como uma fase independente.
- Regiões definidas: profundidades e zonas possuem identidade visual, materiais, estruturas e perigos próprios.
- Geração procedural: formatos de cavernas, depósitos e detalhes variam entre expedições.
- Conteúdo controlado: pontos importantes e regras de progressão não ficam sujeitos apenas ao acaso.

## 3. Etapas de geração

### A. Definição da expedição
- Criar ou receber uma seed.
- Definir parâmetros da expedição.
- Determinar a sequência de regiões e regras aplicáveis.

### B. Geração do terreno
- Criar a massa de terreno.
- Definir espaços vazios e túneis naturais.
- Aplicar materiais conforme a profundidade e região.
- Garantir continuidade e áreas jogáveis.

### C. Distribuição de recursos
- Posicionar depósitos de minérios.
- Respeitar raridade e regiões permitidas.
- Evitar concentrações que prejudiquem o balanceamento.

### D. Inserção de estruturas
- Cavernas secundárias.
- Lojas ou postos de serviço.
- Elevadores e pontos de retorno.
- Salas de recompensa e estruturas especiais.

### E. Validação
- Verificar acesso ao caminho principal.
- Verificar que estruturas obrigatórias podem ser alcançadas.
- Verificar colisões e espaços insuficientes.
- Registrar a seed para reprodução de bugs.

## 4. Regras de geração

- O caminho de progressão principal deve permanecer viável.
- Estruturas obrigatórias devem obedecer a limites de profundidade.
- Conteúdo opcional pode variar por chance.
- Regiões devem ter transições compreensíveis.
- Recursos raros devem ser distribuídos de forma controlada.
- A geração não pode depender da posição atual do jogador para produzir resultados inconsistentes.

## 5. Regiões iniciais conceituais

| Região | Identidade inicial | Materiais/elementos |
|---|---|---|
| Superfície | Área segura e base | Solo, instalações |
| Terra | Região introdutória | Terra, cobre |
| Pedra | Região mais resistente | Pedra, novos depósitos |
| Profundezas | Ambiente mais hostil | Recursos raros e cavernas |
| Abismo | Região avançada | Conteúdo de alto risco |

Os nomes e a quantidade de regiões não são definitivos.

## 6. Cavernas especiais

Cavernas podem ser entradas laterais conectadas ao mundo principal. Elas podem conter:
- Depósitos concentrados.
- Salas de recompensa.
- Rotas alternativas.
- Personagens e serviços.
- Desafios específicos.

Cada tipo de caverna deve possuir regras próprias de entrada, conteúdo e saída.

## 7. Seed e depuração

Cada expedição deve poder ser reproduzida por uma seed. A seed deve ser registrada junto de informações úteis para depuração, como versão do gerador e parâmetros relevantes.

Alterações no algoritmo podem mudar mapas antigos; a versão do gerador deve ser identificável.

## Implementação atual (gerador v1)

Mina de 60×68 blocos; superfície na linha 8; pedra por volta da linha 30 (±2 por coluna); 16 cavernas por passeio aleatório, nunca nas 5 primeiras linhas; 55 veios de cobre. A descida é possível porque os blocos gerados são mineráveis. A subida depende de cavar degraus; no ciclo atual, `R` solicita resgate e aplica a penalidade de derrota (não é retorno gratuito).

## 8. Escopo do MVP

Para o MVP:
- Gerar um trecho vertical limitado.
- Usar terra e pedra.
- Distribuir cobre.
- Criar espaços escaváveis e algumas cavidades.
- Garantir um caminho de descida funcional.
- Usar seed reproduzível.

Lojas variadas, biomas avançados, eventos complexos e grandes cavernas ficam para etapas posteriores.


## 9. Limites da implementação atual e preparação da 1.1.0

O gerador v1 cria uma mina fixa de 60×68 células, com terra/pedra, cavernas simples e veios de cobre. Não implementa regiões/biomas distintos, estruturas posicionadas, inimigos ou validação de conectividade geral. A seed é usada durante a geração, mas não é persistida no save atual.

Antes de adicionar ferro ou alterar distribuição, ampliar testes de seeds e invariantes; incrementar `WorldGenerator.VERSION` quando a alteração mudar o resultado para uma mesma seed. Documentar os parâmetros do gerador e manter testes que confirmem spawn, limites, distribuição e caminho jogável.

## Gerador v2 (1.1.0)

Ferro: 30 veios de 2 a 4 blocos, só sobre pedra, da linha 35 para baixo, aplicados depois do cobre.
