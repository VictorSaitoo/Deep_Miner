# Architecture — Deep Miner

**Versão:** 0.2.0  
**Estado:** aprovada para a stack Godot 4.8 + GDScript tipado  
**Escopo:** arquitetura inicial de implementação; detalhes de balanceamento continuam nos documentos de design.

## 1. Objetivo

Manter o projeto modular, testável e fácil de modificar. Cada sistema deve ter uma responsabilidade explícita e expor contratos pequenos. Cenas cuidam da composição e apresentação; regras de jogo ficam em scripts independentes da cena sempre que possível; dados configuráveis ficam em `Resource`s tipados.

## 2. Tecnologia aprovada

- **Engine:** Godot 4.8.
- **Linguagem principal:** GDScript tipado.
- **Projeto:** 2D, câmera lateral, pixel art.
- **Dados de conteúdo:** `Resource`s customizados e tipados (`class_name`), salvos como `.tres` quando forem dados autorais.
- **Persistência:** JSON versionado em `user://` para estado serializado da campanha/expedição e preferências. Recursos de conteúdo estático não são copiados para o save.
- **Testes:** lógica de domínio pura deve ser executável sem depender de cenas, nós, viewport ou entrada física. Testes automatizados ficam em `tests/`; integração com a árvore de cenas é coberta por testes de integração/manuais.

A decisão formal está em `decisions/002-technology-pending.md`, cujo nome histórico é mantido para não quebrar referências. O estado da ADR é **aprovada**.

## 3. Convenções técnicas

1. Usar tipagem explícita em variáveis, parâmetros, retornos e propriedades públicas. Evitar `Variant` quando o tipo real é conhecido.
2. Usar `class_name` apenas para tipos de domínio reutilizados; evitar registrar classes globais para scripts específicos de uma cena.
3. Representar definições de conteúdo com `Resource`s imutáveis em runtime sempre que possível. Ex.: `BlockDefinition`, `MineralDefinition` e `UpgradeDefinition`.
4. Separar definição (`Resource`) de estado mutável da instância. A resistência restante de um bloco no mapa não deve alterar o `.tres` compartilhado.
5. Manter cálculo de dano, drops, transações, progressão e validação de geração em funções/classes sem dependência de `Node`. Adaptadores de cena chamam essas funções.
6. Usar `Node`/`Node2D`/`CharacterBody2D` para comportamento ligado ao ciclo de vida, física, sinais e apresentação.
7. Usar sinais para notificar mudanças entre sistemas sem criar dependência circular. Sinais notificam; não substituem validação de regras.
8. Evitar acesso global a nós por caminhos frágeis. Injetar referências ou usar autoload somente para serviços transversais bem definidos.
9. Não usar `TileMap`/camadas de tile como fonte única dos dados de domínio. A representação visual deve poder ser reconstruída a partir do estado do mundo.
10. Manter geração determinística: mesma seed, versão do gerador e parâmetros devem produzir o mesmo resultado.

## 4. Estrutura de pastas

```text
DEEP_MINER/
├── assets/
│   ├── sprites/
│   ├── tilesets/
│   ├── animations/
│   ├── audio/
│   ├── fonts/
│   └── ui/
├── scenes/
│   ├── main/
│   ├── player/
│   ├── world/
│   ├── mining/
│   ├── enemies/
│   ├── structures/
│   └── ui/
├── scripts/
│   ├── core/
│   ├── player/
│   ├── world/
│   ├── generation/
│   ├── mining/
│   ├── enemies/
│   ├── structures/
│   ├── ui/
│   ├── progression/
│   ├── economy/
│   └── data/
├── resources/
│   ├── blocks/
│   ├── minerals/
│   ├── upgrades/
│   ├── items/
│   └── enemies/
├── tests/
│   ├── unit/
│   └── integration/
├── docs/
└── project.godot
```

As pastas podem ser criadas sob demanda, mas os caminhos acima são os destinos oficiais. Scripts que controlam cenas de UI ficam em `scripts/ui/`; cenas visuais ficam em `scenes/ui/`. A pasta `resources/` contém definições serializadas, não scripts de comportamento.

## 5. Responsabilidades dos módulos

### Core
Inicialização, estado global da aplicação e coordenação do ciclo base → expedição → encerramento. Não implementa regras internas de mineração, economia ou geração.

### Player
Movimentação, física, vida, animação e emissão de comandos do personagem. Não decide drops, não altera diretamente inventário e não gera mundo.

### World
Estado do mundo ativo: blocos posicionados, regiões, coordenadas e instâncias de estruturas/inimigos. Mantém a representação de mundo e oferece operações controladas para consultar/substituir/remover elementos. Não decide como o conteúdo é gerado.

### Generation
Gera terreno, depósitos, cavernas e posicionamento inicial de estruturas/inimigos a partir de seed, versão e parâmetros. Valida conectividade e viabilidade. Não controla o personagem nem executa mineração durante o jogo.

### Mining
Resolve alvo, alcance, ferramenta, resistência, progresso e resultado da quebra. Solicita ao `World` a remoção/alteração do bloco e à `Economy` a concessão de drops. Não desenha HUD nem escolhe a disposição do mapa.

### Enemies
Comportamento de inimigos durante a sessão: percepção, estados, movimento, dano e interação com o jogador. Definições estáticas (vida-base, dano, drops e cenas) ficam em `resources/enemies/`; cenas em `scenes/enemies/`; scripts em `scripts/enemies/`. A geração apenas posiciona inimigos; `Enemies` controla seu comportamento em runtime.

### Structures
Comportamento de estruturas interativas ou persistentes no mundo, como elevadores, lojas, postos e entradas de cavernas. Cenas em `scenes/structures/`, scripts em `scripts/structures/`. A geração escolhe posições e tipos; `Structures` implementa interação e efeitos. Uma loja solicita transações à `Economy`, sem possuir a lógica econômica.

### Economy
Inventário da expedição, recursos carregados/protegidos, limites de capacidade, compras, vendas e transações. É a autoridade para alterar saldos e quantidades.

### Progression
Melhorias permanentes, desbloqueios, profundidade máxima e estatísticas persistentes. Não depende de uma cena específica nem de elementos visuais.

### Data
Tipos e contratos de dados compartilhados, validação de definições e conversões de serialização. Definições concretas podem ser organizadas por categoria em `resources/`.

### UI
Apresenta estado e recebe comandos do jogador. Cenas em `scenes/ui/`; controladores e componentes em `scripts/ui/`. A UI não é dona de regras de mineração, economia, progressão ou persistência: envia intenções aos sistemas e apresenta os resultados.

## 6. Contratos mínimos de dados

Os exemplos abaixo definem o contrato inicial, não valores finais de balanceamento.

### Definição de bloco

```gdscript
class_name BlockDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var max_health: float = 1.0
@export var required_tool_id: StringName = &""
@export var minimum_tool_level: int = 0
@export var drops: Array[DropEntry] = []
@export var collision_enabled: bool = true
@export var texture: Texture2D # variantes de 16x16 lado a lado
```

`id` é estável e único. `max_health` deve ser positivo. `drops` referencia definições de item/minério, nunca nós de cena. O estado de uma ocorrência no mundo guarda `definition_id` e `current_health` separadamente.

### Definição de minério e drop

```gdscript
class_name MineralDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var base_value: int = 0
@export var icon: Texture2D
```

```gdscript
class_name DropEntry
extends Resource

@export var item_id: StringName
@export_range(0.0, 1.0) var chance: float = 1.0
@export_range(1, 999) var min_amount: int = 1
@export_range(1, 999) var max_amount: int = 1
```

A validação exige `min_amount <= max_amount`, chance entre 0 e 1 e `item_id` resolvível. O drop é calculado uma única vez quando o bloco é destruído.

### Definição de melhoria

```gdscript
class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var max_level: int = 1
@export var costs_by_level: Array[Dictionary] = []
@export var effects_by_level: Array[Dictionary] = []
```

`id` não muda depois de publicado em um save. Custo e efeito de cada nível devem ter índice correspondente; a implementação valida limites e pré-requisitos antes de comprar. Dicionários devem usar chaves documentadas e tipos validados; para conteúdo mais complexo, substituir por `Resource` tipado específico.

### Estado de bloco em runtime

```gdscript
class_name BlockState
extends RefCounted

var definition_id: StringName
var grid_position: Vector2i
var current_health: float
var is_destroyed: bool = false
```

`BlockState` é mutável e pertence ao `World`; não é salvo como referência direta a um `Resource`.

## 7. Fluxo e invariantes de mineração

Contrato de fluxo:

1. `Player` emite uma intenção com posição/direção de mira e ferramenta equipada.
2. `Mining` resolve um único alvo válido no mundo.
3. `Mining` valida alcance, existência, estado não destruído, ferramenta e nível mínimo.
4. Se válido, calcula e aplica progresso/dano à instância de `BlockState`.
5. Se a resistência chegar a zero, `Mining` marca a operação como concluída e pede ao `World` para remover o bloco.
6. `Mining` calcula drops uma única vez e solicita à `Economy` adicionar os itens ao inventário carregado.
7. `World`/`Mining` emitem evento de alteração; `UI` atualiza a apresentação a partir do estado resultante.

Invariantes:
- Um bloco destruído não pode receber dano nem gerar drop novamente.
- Uma tentativa inválida não altera bloco, inventário ou mundo.
- O drop é concedido no máximo uma vez por instância destruída.
- A UI nunca concede item diretamente.
- O sistema deve retornar resultado explícito (sucesso, alvo inválido, fora de alcance, ferramenta insuficiente ou já destruído) para permitir testes e feedback.

## 8. Persistência e compatibilidade

**Contrato-alvo da arquitetura; não corresponde integralmente ao código atual.** Desde a 1.0.1, `scripts/core/save_service.gd` cumpre validação, backup e migração em `user://save.json` (ver `TEST_REPORT_1.0.1.md`). Histórico anterior: A implementação presente em `scripts/progression/progress.gd` grava somente progresso permanente em `user://save.json`, versão 1, sem escrita atômica, backup, envelope completo ou migrações. A auditoria em `PRE_EXPANSION_AUDIT.md` define as correções P0 antes de ampliar os dados salvos.

### Formato
Usar JSON UTF-8 em `user://saves/`. Cada arquivo de save contém `schema_version`, `game_version`, `generator_version`, `created_at` e os dados persistentes. Escrita deve ser atômica: gravar arquivo temporário, validar resultado e então substituir o arquivo principal. Se a plataforma não permitir rename atômico, manter backup anterior antes de substituir.

### Separação dos dados
- **Permanentes:** melhorias, desbloqueios, recursos protegidos, profundidade máxima e estatísticas.
- **Expedição ativa:** seed, versão do gerador, parâmetros, posição do jogador, estado do mundo alterado e recursos carregados.
- **Configurações:** volume, controles e preferências, em arquivo separado do progresso.

### Invariantes
- Nunca salvar referências a `Node`, `Object`, `Resource` em memória ou caminhos de cena como estado mutável. Salvar IDs estáveis e valores serializáveis.
- Não sobrescrever um save válido com dados inválidos ou incompletos.
- `schema_version` deve ser validado antes de carregar.
- O carregador deve rejeitar versões futuras desconhecidas sem modificar o arquivo.
- Migrações são explícitas, sequenciais e testadas; não inferir conversões silenciosamente.
- Uma falha ao salvar não pode apagar o último save válido.
- Recursos protegidos e melhorias permanentes sobrevivem ao encerramento/morte de uma expedição; recursos carregados seguem a regra de perda de `PROGRESSION.md`.
- A seed e a versão do gerador devem ser preservadas para reprodução. O save de uma expedição ativa deve registrar alterações feitas no mundo ou dados suficientes para reconstruí-las.

### Compatibilidade
Incrementar `schema_version` quando a estrutura persistida mudar. Mudanças compatíveis podem receber migração automática; mudanças sem migração segura exigem aviso e preservação do arquivo original. `game_version` é informativa e não substitui `schema_version`.

## 9. Testabilidade

Priorizar testes unitários de lógica pura para resistência/quebra, drops, inventário, transações, progressão, migração de save e geração determinística. Testes de integração verificam comunicação entre nós, cenas, sinais e estado visual. O domínio não deve exigir uma cena carregada para testar regras.

## 10. Limites de responsabilidade

- `Generation` decide onde e com quais parâmetros elementos são criados; não controla personagem, IA de inimigos ou interação de estruturas em runtime.
- `World` mantém estado e operações do mundo; não escolhe regras de geração nem calcula transações.
- `Enemies` controla comportamento em runtime; não decide onde os inimigos surgem nem concede drops de mineração.
- `Structures` controla interação e efeitos de estruturas; não escolhe distribuição procedural nem executa regras econômicas por conta própria.
- `Mining` valida e resolve quebra; não desenha UI nem altera saldos sem passar pela `Economy`.
- `Economy` valida transações e inventário; lojas e HUD apenas solicitam/apresentam operações.
- `Progression` é dona de melhorias/desbloqueios persistentes; não depende de cena específica.
- `UI` apresenta estados e envia intenções; não é fonte definitiva de dados.
- `Core` coordena o ciclo de jogo; não absorve regras pertencentes aos módulos.

## 11. Revisão

Revisar a arquitetura quando houver mudança aprovada de stack, alteração relevante no modelo do mundo, persistência/migração ou divisão de módulos. A stack atual só muda por nova decisão registrada.

**Nota de estado:** esta arquitetura descreve contratos-alvo. Ao avaliar o código, distinguir o que já está implementado do que ainda é requisito. Em particular, o save robusto da seção 8 e os contratos de resultado explícito da mineração ainda precisam ser implementados e testados, conforme `PRE_EXPANSION_AUDIT.md`.


## 12. Preparação arquitetural para a 1.2.0 (planejado)

Os sistemas abaixo são escopo planejado, não implementação confirmada.

### Backpack / ExpeditionInventory
- A autoridade de capacidade e quantidades deve ficar em `Economy` ou em um serviço de inventário de expedição explicitamente pertencente a `Economy`.
- `ItemDefinition` deve fornecer `weight_per_unit`; peso total é derivado das quantidades e definições.
- Operações de coleta devem ser atômicas: aceitar o drop inteiro ou rejeitá-lo sem mutação.
- O retorno à base solicita uma transferência única para o armazenamento protegido.
- UI apenas apresenta peso/capacidade e envia comandos; não calcula nem altera saldos diretamente.

### Visibility / Lantern
- A visibilidade é apresentação derivada da posição do jogador, alcance de iluminação e oclusão.
- O estado do `World` permanece independente da visibilidade.
- Detecção de recursos não deve ser acoplada ao lampião.
- Melhorias são dados de progressão; o efeito é aplicado por um serviço/componente de iluminação.

### Temporary buffs
- Buffs são estado temporário da expedição, não mutação das definições de `Resource`.
- Definir duração, origem, efeito e regra de renovação.
- A aplicação deve passar por um serviço de atributos/efeitos com testes puros.
- Buff de mineração não pode ignorar requisitos de ferramenta; buff de movimento/pulo não pode quebrar física ou limites.

### New areas
- `Generation` escolhe/gera áreas com seed e versão; `World` mantém instâncias ativas; `Structures` controla interações.
- As duas áreas novas devem ser independentes em requisitos de progressão.
- Dados de área, depósitos, itens e buffs devem ser configuráveis por `Resource`s tipados.


## Diretrizes arquiteturais aprovadas para 1.2.0

- **Mochila:** inventário de expedição por peso; `can_add` e `add` devem garantir coleta atômica. O golpe final que não comporta o drop não destrói o bloco; o resultado do drop é preservado para nova tentativa.
- **Base:** entrada na base dispara depósito automático e cura completa uma vez por entrada. A interação `E` abre a loja.
- **Cristais:** estoque protegido separado do único espaço portátil. Luvas habilitam transporte e ativação manual; cristal que não puder ser levado ativa na hora. Sem upgrades de peso.
- **Exploração:** áreas vistas ficam mapeadas; a memória pertence à expedição e não é salva. Chunks seguem a decisão 011.
- **Mundo:** regiões conectadas no mesmo mundo procedural. Separar geração de blocos, carregamento/instanciação por chunks e visibilidade/percepção. Chunks descarregados preservam estado e alterações; não rerrolar sua geração ao recarregar.
- **Iluminação:** luzes e oclusores 2D nativos da Godot, instanciados apenas para conteúdo carregado. Visibilidade lógica continua separada da luz física.
- **Save:** corrigir e testar migração 1.1.0 antes de alterar schema; preservar todos os campos existentes de progresso.
