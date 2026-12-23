# CLAUDE.md — Survival Horror PSX

## 1. Visão geral do projeto

Desenvolvimento de um jogo de survival horror em primeira pessoa, utilizando Godot 4.x e GDScript.

O projeto busca inspiração nos survival horrors da geração PlayStation 1 e PlayStation 2 e em jogos posteriores do gênero, especialmente:

- **Look Outside:** estrutura de exploração, sobrevivência, encontros estranhos e descoberta gradual do horror.
- **Silent Hill 1 e 2:** atmosfera, terror psicológico, espaços cotidianos deformados e ambiguidade narrativa.
- **Resident Evil 1, 2 e 4:** exploração, combate, gerenciamento de recursos, progressão e puzzles.
- **Cold Fear:** vulnerabilidade e combate em espaços fechados.
- **Cry of Fear:** perspectiva em primeira pessoa e atmosfera opressiva.
- **Fatal Frame:** terror em ambientes domésticos e exploração.

O objetivo não é reproduzir esses jogos, mas utilizar suas referências para construir uma identidade própria.

### Conceito central

O protagonista acorda em seu apartamento depois de um dia comum de trabalho. A cidade, que antes era ativa e podia ser vista e ouvida pela janela, está silenciosa. Não há pessoas ou trânsito. Uma água negra cobre a rua.

O prédio onde mora parece ser o mesmo de sempre, mas está vazio. Alguns detalhes mudaram, há sinais de que algo está observando o protagonista e os apartamentos dos vizinhos escondem situações inexplicáveis.

Ao visitar o apartamento de um vizinho conhecido, o protagonista encontra o lugar vazio e percebe que não está seguro fora de sua própria casa.

A experiência acontece dentro desse prédio residencial. O jogador explora corredores, escadarias, áreas comuns e apartamentos, procurando recursos, investigando o desaparecimento dos moradores e encontrando anomalias. O apartamento do protagonista funciona como um ponto de segurança relativa, onde é possível armazenar itens, comer, descansar, organizar recursos e salvar o progresso.

O jogador sente fome e precisa procurar alimentos, inclusive vasculhando geladeiras e armários de outros apartamentos. A sobrevivência deve incentivar a exploração sem transformar o jogo em um simulador excessivamente complexo de necessidades humanas.

A água negra é um elemento visual e narrativo recorrente. Sua origem e seu comportamento não precisam ser explicados imediatamente.

O objetivo do protagonista é sobreviver, entender o que está acontecendo e buscar alguma forma de escapar.

O prédio é baseado em um lugar real de Porto Alegre. A rua alagada também remete aos desastres naturais que marcaram a cidade.

### Escopo do mundo

O jogo acontece somente no prédio. A rua e a cidade são vistas de janelas e do terraço, mas não são exploráveis. Os acontecimentos surreais transformam o próprio prédio, em vez de levar o jogador a outro lugar.

### Pilares de gameplay

1. Exploração e investigação de um prédio residencial interconectado.
2. Atmosfera, terror psicológico e sensação de estar sendo observado.
3. Exploração de apartamentos com identidades e histórias próprias.
4. Sobrevivência e gerenciamento de recursos, incluindo alimentos.
5. Apartamento do protagonista como safe point de segurança relativa.
6. Anomalias ambientais, eventos sobrenaturais e encontros imprevisíveis.
7. Combate e fuga como respostas possíveis a ameaças específicas.
8. Alterações persistentes nos ambientes e progressão narrativa através da exploração.

O combate não deve dominar toda a experiência. Nem toda anomalia precisa ser uma criatura hostil ou resultar em uma luta.

A ansiedade é um sistema de apoio à atmosfera e ao combate, não um pilar. Ela permanece como está implementada, e sua expansão não é prioridade.

### Decisões em aberto

Não assumir uma resposta para estes pontos. Perguntar antes de implementar algo que dependa deles:

- Desfecho do jogo e se o protagonista consegue escapar.
- A que horas o protagonista acorda depois de desmaiar em casa e quanta fome isso acrescenta.
- Se tiros afetam o fantasma da meia-noite, como ele percebe o jogador e o que faz ao alcançá-lo antes das 2h.
- O que muda no prédio de um dia para o outro.
- Qual é a arma corpo a corpo e onde ela é encontrada. A referência atual é um cano, como o de Silent Hill 2.

---

## 2. Regras fundamentais de desenvolvimento

Estas regras devem ser respeitadas durante todo o desenvolvimento.

### 2.1. Simplicidade arquitetural

- Não criar abstrações sem necessidade concreta.
- Não implementar sistemas genéricos quando uma solução específica for suficiente.
- Não antecipar funcionalidades que ainda não fazem parte do escopo atual.
- Evitar scripts gigantes e responsabilidades misturadas.
- Preferir composição em vez de herança profunda.
- Cada sistema deve possuir responsabilidades bem definidas.
- Evitar dependências desnecessárias entre sistemas.
- Não criar managers globais para funcionalidades que podem pertencer a uma cena ou entidade.
- Não criar um framework de eventos, missões ou persistência antes de existir uma necessidade concreta.

### 2.2. Organização

- Cada cena deve possuir uma responsabilidade clara.
- Scripts devem ficar próximos das cenas ou sistemas aos quais pertencem.
- Recursos reutilizáveis devem ser armazenados em diretórios próprios.
- Não duplicar implementações existentes.
- Não criar arquivos sem necessidade.
- Não deixar scripts antigos, duplicados ou experimentais misturados com código de produção.
- Utilizar nomes descritivos para arquivos, cenas, variáveis e funções.
- Apartamentos e áreas comuns devem reutilizar componentes quando isso reduzir duplicação sem apagar suas diferenças de composição.

### 2.3. Desenvolvimento incremental

Implementar uma funcionalidade por vez.

Antes de implementar uma funcionalidade:

1. Verificar a arquitetura existente.
2. Identificar os sistemas envolvidos.
3. Reutilizar componentes existentes quando apropriado.
4. Definir quais arquivos precisam ser criados ou modificados.
5. Implementar a solução mais simples que atenda ao requisito.

Depois da implementação:

1. Verificar erros de sintaxe.
2. Verificar referências entre cenas e scripts.
3. Testar o comportamento implementado.
4. Verificar se a implementação introduziu responsabilidades indevidas.
5. Atualizar a documentação quando necessário.

Nunca reescrever sistemas inteiros sem necessidade justificada.

---

## 3. Tecnologias e padrões

### Engine

- Godot 4.x.
- GDScript.
- Renderizador inicialmente Compatibility, salvo decisão técnica justificada em contrário.

### Padrões de código

Utilizar GDScript tipado sempre que possível.

Exemplo:

```gdscript
extends CharacterBody3D
class_name PlayerController

@export var movement_speed: float = 4.0
@export var acceleration: float = 12.0

var is_moving: bool = false

func _physics_process(delta: float) -> void:
	handle_movement(delta)
```

Regras:

- Declarar tipos de variáveis, parâmetros e retornos sempre que possível.
- Utilizar `@export` para configurações que precisam ser ajustadas pelo Inspector.
- Utilizar `@onready` para referências aos nós da própria cena.
- Evitar caminhos de nós excessivamente longos.
- Evitar `get_node()` repetidamente quando uma referência pode ser armazenada.
- Evitar valores mágicos espalhados pelo código.
- Utilizar constantes para valores fixos.
- Preferir sinais para comunicação entre sistemas independentes.
- Evitar dependências circulares.
- Utilizar comentários para explicar decisões ou comportamentos não óbvios, não para descrever cada linha.

### Convenção de nomenclatura

| Elemento | Convenção |
|---|---|
| Arquivos | snake_case |
| Variáveis | snake_case |
| Funções | snake_case |
| Classes | PascalCase |
| Constantes | UPPER_SNAKE_CASE |
| Sinais | snake_case |
| Nós | PascalCase descritivo |

Exemplos:

- `player_controller.gd`
- `anxiety_component.gd`
- `hunger_component.gd`
- `EnemyBase`
- `current_health`
- `MAX_HEALTH`
- `health_changed`

---

## 4. Estrutura de diretórios

Manter a seguinte organização como referência:

```text
res://
├── assets/
│   ├── audio/
│   │   ├── music/
│   │   ├── ambient/
│   │   └── sfx/
│   ├── materials/
│   ├── models/
│   │   ├── environment/
│   │   ├── props/
│   │   ├── characters/
│   │   └── weapons/
│   ├── textures/
│   ├── fonts/
│   └── animations/
│
├── scenes/
│   ├── player/
│   ├── enemies/
│   ├── weapons/
│   ├── interactables/
│   ├── apartments/
│   │   ├── player_apartment/
│   │   ├── neighbor_apartments/
│   │   └── special_apartments/
│   ├── building/
│   │   ├── corridors/
│   │   ├── stairwell/
│   │   ├── elevator/
│   │   ├── lobby/
│   │   └── rooftop/
│   ├── anomalies/
│   ├── equipment/
│   ├── effects/
│   └── test/
│
├── scripts/
│   ├── components/
│   │   ├── health/
│   │   ├── damage/
│   │   ├── anxiety/
│   │   ├── hunger/
│   │   └── interaction/
│   ├── systems/
│   │   ├── inventory/
│   │   ├── world_state/
│   │   ├── progression/
│   │   └── scene_transition/
│   └── utilities/
│
├── resources/
│   ├── enemies/
│   ├── weapons/
│   ├── items/
│   ├── surfaces/
│   └── anomalies/
│
├── ui/
│   ├── hud/
│   ├── menus/
│   ├── subtitles/
│   └── inventory/
│
├── documentation/
│   ├── architecture.md
│   ├── gameplay.md
│   └── development_log.md
│
└── project.godot
```

Esta estrutura é uma referência, não uma obrigação de criar todos os diretórios imediatamente.

Criar pastas somente quando houver conteúdo que justifique sua existência.

Não duplicar funcionalidades entre `scripts/` e `scenes/`. Scripts específicos de uma cena podem permanecer junto dela. `scripts/` deve conter componentes e sistemas reutilizáveis.

Não criar uma pasta ou sistema apenas porque ele aparece nesta estrutura. A organização real deve acompanhar o conteúdo existente.

---

## 5. Arquitetura de cenas

Utilizar cenas independentes e reutilizáveis.

### Player

Responsável por:

- Movimentação em primeira pessoa.
- Câmera.
- Interação com objetos.
- Recebimento de dano.
- Gerenciamento do equipamento e utilização de armas.

Estrutura conceitual:

```text
Player (CharacterBody3D)
├── CollisionShape3D
├── CameraPivot (Node3D)
│   └── Camera3D
│       └── InteractionRay (RayCast3D)
├── WeaponHolder (Node3D)
├── HealthComponent
├── AnxietyComponent
└── HungerComponent (quando a fome for implementada)
```

A estrutura pode evoluir conforme as necessidades reais.

Não colocar toda a lógica de gameplay dentro de `player_controller.gd`.

### Apartamentos

Apartamentos são espaços exploráveis com composição, conteúdo e estados próprios.

Diretrizes:

- O apartamento do protagonista deve ser uma cena identificável e possuir suas interações específicas de safe point.
- Apartamentos de vizinhos podem compartilhar componentes, móveis, portas e objetos interativos.
- Não obrigar todos os apartamentos a utilizar o mesmo layout ou estrutura interna.
- Separar elementos reutilizáveis de cada composição de apartamento.
- Permitir que objetos e alterações relevantes mantenham seu estado entre visitas.
- Não criar uma abstração universal de apartamento antes de haver exemplos suficientes para justificar essa abstração.

Um apartamento pode conter portas, armários, geladeira, gavetas, documentos, itens coletáveis, eventos e anomalias.

### Áreas comuns do prédio

Corredores, escadarias, elevador, lobby e terraço devem ser organizados em cenas ou módulos reutilizáveis quando apropriado.

Esses espaços precisam formar uma estrutura navegável e coerente. O prédio deve ser compreensível para o jogador antes que suas alterações sobrenaturais comecem a quebrar essa compreensão.

### Enemies

Criaturas podem utilizar uma estrutura reutilizável.

Estrutura conceitual:

```text
Enemy (CharacterBody3D)
├── CollisionShape3D
├── Visuals (Node3D)
├── AnimationPlayer
├── NavigationAgent3D
├── HealthComponent
├── HitboxContainer
└── DetectionArea (Area3D)
```

Cada criatura poderá possuir comportamento, animações e hitboxes específicos.

Evitar obrigar todas as criaturas a utilizar exatamente a mesma anatomia. Utilizar `NavigationAgent3D` somente quando houver necessidade de navegação.

### Weapons

As armas devem ser entidades independentes.

Cada arma pode controlar:

- Disparo.
- Cadência.
- Munição.
- Recarga.
- Dano base.
- Alcance.
- Dispersão.
- Efeitos de disparo.

Não implementar a lógica de armas diretamente no `PlayerController`.

Além da pistola, o jogador terá uma arma corpo a corpo, ainda não definida.

O protagonista começa o jogo desarmado e encontra a pistola explorando o prédio. O local ainda não está definido.

---

## 6. Sistemas de gameplay

Os sistemas devem ser implementados conforme a necessidade do protótipo e da progressão. A existência de uma descrição neste documento não significa que o sistema já precise ser desenvolvido, nem que ainda não exista. O que já está implementado é descrito em `documentation/gameplay.md` e `documentation/architecture.md`.

### 6.1. Sistema de vida e dano

Utilizar um componente reutilizável de vida.

Responsabilidades:

- Armazenar vida atual e máxima.
- Receber dano.
- Emitir sinal quando a vida mudar.
- Emitir sinal quando a entidade morrer.

O sistema não deve conhecer detalhes de interface ou animações.

### 6.2. Dano localizado

O combate pode utilizar hitboxes independentes para identificar a região atingida.

Cada região poderá definir:

- Multiplicador de dano.
- Efeito de impacto.
- Possibilidade de atordoamento.
- Possibilidade de morte instantânea.
- Reação ou animação específica.

Exemplo:

| Região | Comportamento esperado |
|---|---|
| Cabeça | Dano crítico ou hit kill |
| Tórax | Dano normal |
| Braços | Possibilidade de interromper ataques |
| Pernas | Possibilidade de derrubar ou reduzir mobilidade |

Não implementar regras anatômicas fixas no sistema genérico de vida.

O componente de dano localizado deve determinar o resultado do impacto e comunicar o dano ao sistema de vida. Nem toda criatura precisa utilizar todas essas regiões.

### 6.3. Sistema de fome

O jogador possui um nível de fome que aumenta ao longo do tempo e pode ser reduzido através do consumo de alimentos.

Responsabilidades previstas:

- Armazenar o nível atual de fome.
- Controlar o aumento da fome.
- Permitir o consumo de alimentos.
- Aplicar os efeitos definidos para cada alimento.
- Emitir sinais quando o estado mudar.

Os alimentos devem possuir dados configuráveis, como quantidade de fome reduzida e possíveis efeitos adicionais.

Diretrizes:

- Ignorar a fome enfraquece o protagonista:
  - a vida máxima diminui, até o mínimo de 50% do valor normal;
  - ele aparece visivelmente mais fraco;
  - fica mais difícil manter a arma apontada;
  - sacar a arma e a lanterna fica mais lento;
  - os golpes corpo a corpo causam menos dano.
- Sem comer, a fome vai de 0 a 100 em cerca de 2 dias de jogo (60 minutos reais no ritmo inicial). Os efeitos entram por faixas.
- A fome não mata diretamente. Comer recupera a vida máxima e remove todas as penalidades.
- O componente de fome fornece o estado. Vida, armas, lanterna e interface reagem a ele por sinais, como na ansiedade.
- A fome deve incentivar a exploração de apartamentos e áreas do prédio.
- Geladeiras, armários e despensas são fontes naturais de alimentos.
- Alimentos podem possuir condições diferentes, como normais, vencidos ou contaminados, caso isso seja necessário ao design.
- Não implementar efeitos complexos de intoxicação ou doenças sem uma necessidade de gameplay definida.
- Não transformar a fome em uma obrigação excessivamente frequente que interrompa a exploração.

A fome deve ser uma pressão de sobrevivência, não o foco principal da experiência.

### 6.4. Sistema de ansiedade

Sistema de apoio, já implementado. O jogador possui um nível de ansiedade que aumenta conforme sua exposição a situações ameaçadoras.

Responsabilidades:

- Armazenar o nível atual de ansiedade.
- Controlar o aumento e a redução.
- Emitir sinais quando o valor mudar.
- Expor informações para os sistemas que dependem desse estado.

Possíveis fontes de ansiedade:

- Proximidade de criaturas.
- Perseguições.
- Recebimento de dano.
- Eventos sobrenaturais.
- Exposição prolongada a situações perturbadoras.
- Determinadas anomalias ambientais.

Possíveis consequências:

- Tremulação da mira.
- Alterações na respiração.
- Efeitos sonoros.
- Alterações visuais.
- Possíveis alterações perceptivas.

IMPORTANTE:

O sistema de ansiedade não deve controlar diretamente todas essas funcionalidades.

Ele deve fornecer o estado psicológico do jogador. Câmera, armas, áudio e efeitos visuais devem reagir a esse estado através de sinais ou interfaces bem definidas.

Evitar acoplar ansiedade diretamente ao código de movimentação.

Não assumir que toda anomalia deve aumentar ansiedade. O efeito de cada evento deve ser definido pelo design.

### 6.5. Sistema de interação

Utilizar `RayCast3D` para identificar objetos interativos.

Definir um contrato comum para objetos que podem ser utilizados pelo jogador.

Exemplos:

- Portas e fechaduras.
- Gavetas e armários.
- Geladeiras.
- Interruptores.
- Elevadores.
- Documentos.
- Itens coletáveis.
- Objetos de puzzles.
- Objetos específicos de eventos e anomalias.

A interação deve ser independente da implementação visual do objeto.

Não criar um sistema complexo de interação antes de existir necessidade.

### 6.6. Inventário e armazenamento

O inventário deverá suportar, conforme o escopo implementado:

- Alimentos.
- Munição.
- Armas.
- Itens de recuperação.
- Chaves.
- Ferramentas.
- Objetos de puzzles.
- Documentos ou itens de investigação, caso precisem ser armazenados.

O inventário pessoal e o armazenamento do apartamento do protagonista são responsabilidades distintas.

Diretrizes:

- O inventário pessoal tem capacidade limitada, em um sistema parecido com a maleta de Resident Evil 4: uma grade em que cada item ocupa um espaço conforme seu tamanho. A grade tem 10 x 5 espaços, os itens podem ser girados e só a munição empilha. O tamanho de cada item fica nos dados dele.
- O apartamento oferece armazenamento persistente, para o que não cabe no inventário pessoal.
- Itens coletados devem manter seu estado entre visitas e transições.
- Utilizar `Resources` para definir dados de itens quando apropriado.
- Não implementar um inventário completo enquanto o protótipo não exigir isso.
- Não criar sistema de peso nem outras regras de organização além da grade sem uma decisão explícita de design.

### 6.7. Estado persistente do mundo

O jogo precisa preservar alterações importantes nos ambientes durante a exploração.

Exemplos de estados que podem precisar persistir:

- Portas abertas, fechadas ou trancadas.
- Gavetas e armários já vasculhados.
- Alimentos e itens já coletados.
- Apartamentos já explorados.
- Objetos movidos ou alterados.
- Anomalias ativadas, resolvidas ou modificadas.
- Eventos narrativos já disparados.
- Rotas e acessos desbloqueados.

Diretrizes:

- Identificar quais alterações precisam persistir antes de implementar o sistema.
- Separar o estado persistente da representação visual dos objetos quando necessário.
- Não depender exclusivamente da existência de um nó na cena para preservar seu estado.
- Utilizar identificadores estáveis para elementos que precisem ser reconhecidos entre carregamentos.
- Evitar criar um sistema genérico de persistência excessivamente complexo para o primeiro protótipo.
- O sistema deve evoluir conforme as necessidades reais de salvamento e transição entre cenas.

### 6.8. Apartamento do jogador e safe point

O apartamento do protagonista funciona como o principal ponto de segurança e preparação.

Funções possíveis:

- Armazenar itens.
- Preparar e consumir alimentos.
- Dormir e encerrar o dia, a partir das 22h.
- Salvar o progresso, somente ao dormir.
- Consultar documentos e pistas.
- Organizar equipamentos.
- Acompanhar mudanças percebidas no mundo.

O apartamento representa segurança relativa, não invulnerabilidade absoluta.

Na maior parte do tempo, o apartamento é seguro, e as criaturas não entram nele por comportamento próprio. A segurança só é quebrada por eventos roteirizados, usados com moderação. Se o jogador nunca puder confiar no safe point, ele deixa de cumprir sua função de contraste e preparação.

Não implementar todas as funções de uma vez. Começar pelas interações realmente necessárias ao primeiro protótipo.

### 6.9. Anomalias e eventos sobrenaturais

As anomalias são parte central da identidade do jogo.

Elas não precisam ser criaturas hostis. Devem existir diferentes tipos de acontecimentos:

1. **Anomalias ambientais:** alterações no espaço, iluminação, objetos, sons ou arquitetura.
2. **Anomalias interativas:** situações que exigem observação, investigação, interação ou uma decisão.
3. **Ameaças:** criaturas ou fenômenos capazes de perseguir ou ferir o jogador.

Exemplos conceituais:

- Sons vindos de apartamentos vazios.
- Portas que aparecem abertas ou mudam de comportamento.
- Elevador que chega sem ser chamado.
- Interfone tocando sem uma origem identificável.
- Objetos que mudam de posição.
- Ambientes maiores ou diferentes do que deveriam ser.
- Água negra vista em locais inesperados, fora do alcance do jogador.
- Presenças observando o jogador à distância.

Diretrizes:

- Cada anomalia deve ter uma finalidade de experiência ou gameplay.
- Não transformar toda interação em um susto.
- Variar tensão, curiosidade, estranheza e perigo.
- Não implementar um sistema universal de anomalias antes de existir mais de um caso concreto que justifique sua estrutura.
- Quando eventos precisarem ocorrer apenas uma vez ou alterar o mundo, registrar seu estado de forma persistente.

### 6.10. Inteligência artificial

Utilizar uma máquina de estados para controlar o comportamento das criaturas.

Estados iniciais possíveis:

- Idle.
- Patrol.
- Investigate.
- Chase.
- Attack.
- Stunned.
- Dead.

Utilizar `NavigationAgent3D` quando houver necessidade de navegação.

Evitar criar uma arquitetura genérica de IA sem que as criaturas existentes demonstrem essa necessidade.

Criaturas já implementadas, que fazem parte do jogo:

- **Vael:** olho gigante que observa e não ataca fisicamente.
- **VaelKor:** olho com pernas, que se esconde e depois caça o jogador.
- **The Wrapper:** humanoide lento, de braços presos.

Prevista, ainda não implementada: um fantasma que vaga pelo prédio a partir da meia-noite (ver 6.11). É a silhueta preta de um homem de sobretudo e chapéu, distinta das criaturas acima. Ele nunca entra no apartamento do protagonista.

Vael e VaelKor sustentam diretamente a sensação de estar sendo observado.

Nem toda ameaça precisa utilizar uma IA tradicional. Alguns encontros podem ser eventos roteirizados ou anomalias com regras próprias.

### 6.11. Tempo e dias

O tempo passa durante o jogo, dividido em dias.

- Cada dia começa às 7h.
- A partir das 22h o jogador pode dormir no apartamento, o que encerra o dia e inicia o seguinte.
- Dormir é a única forma de salvar, então existe uma oportunidade de salvamento por dia. Ao morrer, o jogador volta ao último salvamento.
- À noite a atmosfera fica mais densa. O risco de perder o progresso do dia é o que incentiva o jogador a dormir.
- A partir da meia-noite, tentar sair do apartamento é impedido, e uma legenda diz que está tarde e que o protagonista deveria dormir.
- Também a partir da meia-noite, o prédio fica mais escuro e uma entidade vaga por ele em busca do jogador. Quem estiver fora ainda pode voltar ao apartamento, e esse retorno deve ser um momento de tensão.
- Às 2h, o protagonista desmaia de sono:
  - **em casa:** acorda mais tarde que o normal, com mais fome e sem salvar;
  - **fora de casa:** a entidade o alcança e ele morre, voltando ao último salvamento.
- Ritmo inicial, a ajustar em testes: 1 minuto de jogo a cada 2 segundos reais (30 minutos das 7h às 22h), com o tempo parado nos menus e no inventário. O valor deve ser configurável.
- O dia e a hora atuais são estado persistente e devem ser salvos.
- O sistema de tempo informa a hora e a mudança de dia por sinais. Iluminação, fome e eventos reagem a ele.

---

## 7. Design dos ambientes

O jogo acontece em um prédio residencial. Não será um mundo aberto tradicional.

A estrutura deve favorecer exploração controlada, conexões entre áreas, retornos a locais conhecidos e descoberta gradual de alterações sobrenaturais.

### 7.1. Estrutura do prédio

Áreas possíveis:

- Apartamento do protagonista.
- Apartamentos dos vizinhos.
- Corredores e halls.
- Escadarias.
- Elevador.
- Lobby, inundado.
- Áreas de serviço.
- Terraço.

Inicialmente, o prédio tem:

- 7 andares, com cerca de 3 apartamentos por andar.
- Um terraço.
- Um elevador.
- Um lobby abaixo dos 7 andares, inundado pela água negra, que o jogador pode ver, mas não atravessar.

O protagonista mora no 4º andar. Não existe garagem.

Nem todos os apartamentos precisam ser acessíveis. Não assumir quais são sem uma decisão de design.

### 7.2. Apartamentos como espaços de exploração

Cada apartamento deve ter uma identidade própria, mesmo quando compartilhar componentes e elementos arquitetônicos.

Os apartamentos podem conter:

- Objetos pessoais e vestígios dos moradores.
- Alimentos e recursos.
- Documentos e pistas.
- Chaves e ferramentas.
- Puzzles.
- Anomalias ambientais.
- Eventos específicos.
- Ameaças, quando apropriado.

O objetivo não é fazer cada apartamento conter obrigatoriamente um monstro ou um puzzle. A variedade de experiências é mais importante que uma fórmula repetida.

A narrativa ambiental deve permitir que o jogador descubra aspectos dos antigos moradores através de seus objetos, ambientes e hábitos.

### 7.3. Exploração e navegação

Regras de level design:

- Criar conexões compreensíveis entre apartamentos e áreas comuns.
- Permitir exploração horizontal e vertical quando a estrutura do prédio justificar.
- Utilizar portas, fechaduras e bloqueios para controlar progressão.
- Criar atalhos e rotas alternativas quando forem relevantes.
- Reutilizar áreas conhecidas com alterações significativas.
- Utilizar iluminação, composição e áudio para orientar o jogador.
- Evitar percursos excessivamente lineares. Corredores podem ser longos, desde que ofereçam escolhas ou descobertas.
- Evitar áreas sem função de exploração, narrativa ou atmosfera.
- Garantir que o jogador consiga construir um mapa mental do prédio antes de subvertê-lo.

### 7.4. Alterações do ambiente

O prédio deve parecer familiar antes de começar a se tornar estranho.

As alterações podem acontecer de forma gradual:

- Objetos mudam de posição.
- Portas apresentam estados diferentes.
- Sons surgem em locais anteriormente silenciosos.
- Ambientes parecem ter proporções diferentes.
- Novos acessos aparecem.
- Corredores e apartamentos deixam de corresponder à memória do jogador.
- A água negra começa a ser vista de áreas internas, sempre fora do alcance do jogador.

O contraste entre o espaço cotidiano e suas alterações é mais importante do que tornar todos os ambientes grotescos desde o início.

### 7.5. A cidade e a água negra

A cidade é observada através das janelas e do terraço. O jogador não sai para a rua.

Elementos estabelecidos:

- A cidade era ativa antes do acontecimento.
- Após o despertar do protagonista, está silenciosa.
- Não há o movimento habitual de pessoas e veículos.
- Uma água negra cobre a rua e inunda o lobby do prédio.
- A água nunca entra em contato com o jogador e não é uma mecânica de dano.
- Ela impede que o jogador tente sair do prédio e dá estranheza ao ambiente.

A água negra deve funcionar como elemento visual e narrativo recorrente. Sua origem, natureza e relação com as anomalias permanecem indefinidas até que o design narrativo estabeleça uma resposta.

Não inventar uma explicação definitiva para a água negra durante a implementação de sistemas ou ambientes.

---

## 8. Direção artística: PSX

A direção visual é inspirada nos jogos de PlayStation 1 e PlayStation 2.

Características desejadas:

- Modelos low-poly.
- Texturas de baixa resolução.
- Filtragem nearest-neighbor quando apropriado.
- Paletas de cores controladas.
- Iluminação escura e atmosférica.
- Neblina para controlar visibilidade quando fizer sentido.
- Geometria simples.
- Animações com características retrô.
- Efeitos visuais inspirados nas limitações técnicas da geração PS1.

A estética não deve comprometer a legibilidade do gameplay.

Especialmente durante o combate:

- Criaturas devem ser identificáveis.
- Pontos de impacto devem ser compreensíveis.
- A mira deve permanecer funcional.
- Elementos interativos devem ser reconhecíveis.

### Diretrizes específicas de atmosfera

- O prédio deve transmitir a sensação de um local residencial real e habitado antes do desaparecimento dos moradores.
- Utilizar objetos cotidianos, mobiliário, iluminação e sinais de uso para construir familiaridade.
- Corredores compridos, iluminação irregular, elevadores antigos e áreas comuns podem reforçar a atmosfera.
- O apartamento do protagonista deve contrastar inicialmente com os espaços externos, transmitindo familiaridade e segurança.
- A água negra deve possuir presença visual marcante, sem exigir explicações explícitas.
- O silêncio, sons distantes e ruídos estruturais do prédio são elementos importantes da experiência.

Não implementar shaders de estética PSX indiscriminadamente. Cada efeito deve ser avaliado visualmente e possuir uma finalidade.

---

## 9. Organização dos dados

Preferir `Resources` para dados configuráveis e reutilizáveis.

Exemplos:

- `WeaponData`.
- `EnemyData`.
- `ItemData`.
- Dados de alimentos, caso tenham propriedades configuráveis.
- Dados de anomalias, quando houver casos suficientes para justificar reutilização.

Separar dados de comportamento.

Exemplo conceitual:

Uma pistola possui dados como dano, cadência e capacidade de munição. A cena da pistola implementa seu comportamento.

Um alimento possui dados como nome e quantidade de fome reduzida. A lógica de consumo pertence ao sistema ou objeto responsável por essa ação.

Não duplicar valores de configuração entre scripts, cenas e `Resources` sem necessidade.

Não transformar todo objeto do jogo em um Resource por conveniência. Utilizar Resources quando a separação entre dados e comportamento trouxer benefício concreto.

---

## 10. Gerenciamento de estado e comunicação

Utilizar sinais para comunicação entre sistemas independentes.

Exemplo:

Quando a ansiedade mudar:

- O componente de ansiedade emite `anxiety_changed`.
- O sistema de câmera recebe a atualização.
- O sistema de armas recebe a atualização, se aplicável.
- O sistema de áudio recebe a atualização.

Evitar referências diretas entre componentes sempre que uma comunicação por sinais for mais apropriada.

### Estado local e estado persistente

Distinguir:

- **Estado local:** informações temporárias de uma cena ou entidade, que podem ser descartadas ao sair dela.
- **Estado persistente:** informações que precisam continuar existindo após sair de uma cena, retornar a um apartamento ou carregar outro setor.

Exemplos de estado persistente:

- Itens coletados.
- Portas e acessos alterados.
- Apartamentos vasculhados.
- Eventos já disparados.
- Anomalias modificadas.
- Progressão narrativa.

Não armazenar todo o estado do jogo em um único objeto global sem necessidade.

### Autoloads

Utilizar Autoload somente para sistemas realmente globais.

Possíveis candidatos futuros:

- Gerenciamento de cenas.
- Estado global de jogo.
- Gerenciamento de configurações.
- Sistema de salvamento, caso sua implementação justifique esse escopo global.

Não criar um Autoload para cada sistema.

Player, inimigos, armas e componentes locais não devem ser transformados em singletons.

---

## 11. Testes e qualidade

Após cada implementação:

- Verificar erros de sintaxe.
- Executar o projeto quando possível.
- Verificar erros no console.
- Testar a funcionalidade na cena correspondente.
- Verificar referências de recursos.
- Verificar se os sistemas continuam independentes.
- Verificar se alterações persistentes continuam corretas após sair e retornar à cena, quando aplicável.

Não considerar uma funcionalidade concluída apenas porque o script foi escrito.

Sempre que possível, criar pequenas cenas de teste para componentes complexos.

Exemplos:

- Teste de hitboxes.
- Teste de ansiedade e tremulação da mira.
- Teste de movimentação.
- Teste de IA.
- Teste de interação.
- Teste de consumo de alimentos.
- Teste de persistência de portas e itens entre visitas.

Não adicionar frameworks de testes ou dependências externas sem justificativa.

---

## 12. Roadmap de desenvolvimento

Desenvolver o projeto em etapas, evitando trabalhar em várias funcionalidades complexas simultaneamente.

O roadmap deve priorizar a validação da experiência central: explorar o prédio, descobrir algo estranho, encontrar recursos e retornar ao apartamento.

As etapas podem ser ajustadas conforme os resultados dos testes. Não avançar simplesmente porque uma etapa foi iniciada.

As mecânicas de combate foram desenvolvidas antes dos ambientes, em cenas de teste. Por isso, parte do roadmap já está pronta. O estado detalhado fica em `documentation/development_log.md`.

### Fase 1 — Fundação (concluída)

- Criar projeto Godot.
- Configurar estrutura de diretórios.
- Configurar controles.
- Implementar movimentação em primeira pessoa.
- Implementar câmera.
- Implementar interação básica.
- Criar uma cena de teste.

### Fase 2 — Primeiro trecho do prédio (em andamento)

O blockout do apartamento do protagonista existe, feito a partir de uma planta provisória. O restante aguarda fotos e planta do lugar real. Até lá, desenvolver em cenas de teste as mecânicas das fases seguintes que não dependem do prédio.

- Criar blockout do apartamento do protagonista.
- Criar um corredor com algumas portas.
- Criar um apartamento vizinho explorável.
- Implementar portas e objetos interativos.
- Configurar iluminação e atmosfera inicial.
- Criar uma janela com vista para a rua silenciosa e inundada.
- Validar escala, navegação e sensação espacial.

### Fase 3 — Exploração e interação

- Implementar interação com geladeiras, armários e gavetas.
- Estender a coleta de itens, já existente para munição, armas e cura, aos novos itens.
- Implementar documentos e objetos investigáveis.
- Criar o primeiro fluxo de exploração e retorno.
- Validar se os espaços despertam curiosidade e incentivam a exploração.

### Fase 4 — Sobrevivência e safe point

- Transformar o inventário existente em uma grade com capacidade limitada e incluir alimentos e chaves.
- Implementar a passagem do tempo e dos dias.
- Implementar consumo de alimentos.
- Implementar fome e seus efeitos de fraqueza.
- Implementar armazenamento no apartamento do protagonista.
- Implementar as primeiras funções do safe point.
- Definir quais estados precisam persistir entre visitas.
- Implementar dormir e salvar no apartamento.

### Fase 5 — Primeiras anomalias

- Criar uma ou mais anomalias ambientais.
- Implementar eventos de áudio e alterações de objetos.
- Implementar persistência dos eventos necessários.
- Criar uma situação de exploração com tensão crescente.
- Implementar uma alteração no apartamento ou corredor após o retorno do jogador.

### Fase 6 — Combate e ameaças no prédio

Já implementado: vida, pistola com munição e recarga, hitboxes e dano localizado, ansiedade, Vael, VaelKor e The Wrapper.

- Fazer o jogador começar desarmado e encontrar a pistola no prédio.
- Definir e implementar a arma corpo a corpo.
- Implementar o fantasma da meia-noite.
- Posicionar as criaturas nos ambientes do prédio.
- Adaptar navegação e percepção a corredores, portas e apartamentos.
- Balancear dano, munição e frequência dos encontros.
- Garantir que fugir e evitar sejam respostas viáveis.
- Validar se o combate contribui para a experiência sem dominar o jogo.

### Fase 7 — Expansão do prédio

- Construir novos apartamentos.
- Expandir corredores e áreas comuns.
- Implementar escadarias, elevador e outras áreas conforme o escopo definido.
- Criar novas rotas e acessos.
- Desenvolver novas anomalias e eventos.
- Expandir a progressão narrativa.
- Integrar a presença da água negra em novos ambientes.

### Fase 8 — Polimento

- Ajustar exploração e ritmo.
- Balancear fome e recursos.
- Balancear combate.
- Ajustar ansiedade.
- Melhorar áudio.
- Otimizar desempenho.
- Revisar iluminação, materiais e atmosfera.
- Testar persistência e progressão de ponta a ponta.

---

## 13. Instruções específicas para Claude Code

Você deve atuar como um engenheiro de software experiente, com foco em Godot e desenvolvimento de jogos.

Seu papel não é apenas produzir código, mas ajudar a manter a arquitetura organizada durante todo o desenvolvimento.

Também deve considerar o design de gameplay descrito neste documento. Decisões técnicas precisam atender à experiência pretendida, sem inventar mecânicas ou requisitos que ainda não foram definidos.

### Antes de implementar

1. Analise os arquivos e a estrutura atual do projeto.
2. Leia a documentação existente.
3. Identifique os sistemas envolvidos.
4. Verifique se já existe uma implementação semelhante.
5. Apresente uma proposta objetiva quando a tarefa envolver mudanças arquiteturais relevantes.
6. Considere se a funcionalidade precisa manter estado entre cenas ou visitas.
7. Não assuma que todos os sistemas descritos neste documento já estão implementados.

### Durante a implementação

- Trabalhe somente no escopo solicitado.
- Não refatore arquivos sem necessidade.
- Não crie sistemas adicionais por conveniência.
- Não substitua soluções existentes sem explicar o motivo.
- Preserve a organização atual.
- Utilize tipagem estática.
- Prefira componentes pequenos e reutilizáveis.
- Mantenha os scripts focados em suas responsabilidades.
- Evite duplicação de código.
- Não introduza dependências externas sem autorização.
- Não implemente mecânicas ainda não solicitadas apenas porque aparecem como possibilidades neste documento.
- Não transforme sugestões de design em requisitos definitivos.
- Quando houver mais de uma solução razoável, priorize a mais simples que preserve a possibilidade de evolução.

### Depois da implementação

Apresente um resumo contendo:

1. O que foi implementado.
2. Quais arquivos foram criados.
3. Quais arquivos foram modificados.
4. Como os sistemas se comunicam.
5. Como testar a funcionalidade.
6. Quais limitações ou pendências existem.
7. Se alguma decisão de arquitetura ou gameplay foi tomada durante a implementação.

### Quando houver dúvidas

Não invente requisitos.

Se uma decisão puder afetar significativamente a arquitetura ou a experiência de gameplay, apresente as alternativas e explique suas consequências antes de implementá-la.

Para decisões pequenas e reversíveis, escolha a solução mais simples e prossiga.

Diferencie claramente:

- Requisitos já definidos.
- Sugestões de implementação.
- Decisões que ainda precisam ser tomadas.

### Regra de ouro

Não priorize velocidade de implementação em detrimento da clareza arquitetural.

O projeto deve continuar compreensível para um desenvolvedor que não participou da implementação original.

Evite complexidade prematura. A arquitetura deve evoluir conforme as necessidades reais do jogo.

---

## 14. Documentação contínua

Manter os seguintes documentos atualizados:

### architecture.md

Descrever:

- Organização geral.
- Responsabilidades dos sistemas.
- Comunicação entre componentes.
- Autoloads existentes.
- Dependências importantes.
- Como cenas e estados persistentes são organizados.

### gameplay.md

Descrever:

- Mecânicas implementadas.
- Controles.
- Regras de exploração.
- Inventário e armazenamento.
- Fome e consumo de alimentos.
- Funcionamento do safe point.
- Regras de combate.
- Sistema de ansiedade.
- Comportamento das criaturas.
- Anomalias e eventos já implementados.

### development_log.md

Registrar:

- Funcionalidades concluídas.
- Decisões arquiteturais importantes.
- Decisões relevantes de gameplay.
- Problemas conhecidos.
- Próximas tarefas.

Não documentar funcionalidades que ainda não existem como se já estivessem implementadas.

O `CLAUDE.md` deve permanecer como documento principal de orientação do projeto. Os demais documentos devem complementar suas instruções, não contradizê-las.
