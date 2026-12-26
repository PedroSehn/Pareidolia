# CLAUDE.md — Survival Horror PSX

## 1. Visão geral do projeto

Desenvolvimento de um jogo de survival horror em primeira pessoa, utilizando Godot 4.x e GDScript.

Referências principais:

- **Five Nights at Freddy's:** vigilância por câmeras, noites como unidade de jogo e pressão de vários perigos ao mesmo tempo.
- **Papers, Please:** trabalho repetitivo sob pressão, pagamento por desempenho e orçamento apertado entre os turnos.
- **Silent Hill 1 e 2:** atmosfera, terror psicológico, espaços cotidianos deformados e ambiguidade narrativa.
- **Resident Evil 1, 2 e 4:** combate e munição como recurso escasso.
- **Look Outside:** horror dentro de um prédio residencial, encontros estranhos e descoberta gradual.
- **Cold Fear:** vulnerabilidade e combate em espaços fechados.
- **Cry of Fear:** perspectiva em primeira pessoa e atmosfera opressiva.
- **Fatal Frame:** terror em ambientes domésticos e exploração.

O objetivo não é reproduzir esses jogos, mas utilizar suas referências para construir uma identidade própria.

### Conceito central

O protagonista é o porteiro noturno de um prédio residencial habitado. Ele vive na guarita, no lobby, de frente para o portão que dá para a rua.

À noite, monstros aparecem no prédio. O trabalho dele é vigiar as câmeras e proteger os moradores até o fim do turno. Da guarita, ele tranca portas e acende luzes à distância, com energia limitada.

As câmeras falham. Quando isso acontece, ele perde a visão de uma área e precisa decidir se sai da guarita para consertá-la, entrando na escuridão do prédio, ou se continua o turno com um ponto cego.

Ele recebe por noite, conforme o desempenho. O dinheiro é apertado e compra a munição. Cada tiro tem um preço.

Quando um monstro consegue entrar em um apartamento, o jogador ainda pode ir até lá e tentar abatê-lo antes que ele mate os moradores.

Um morador alcançado por um monstro morre para sempre. O apartamento dele fica vago, e o prédio se esvazia conforme o jogador falha.

O prédio é baseado em um lugar real de Porto Alegre, que tem uma guarita sem uso no lobby.

### Loop de uma noite

1. Receber um alerta de movimento no painel e verificar pelas imagens o que é.
2. Responder à distância, com portas e luzes, gastando energia.
3. Sair da guarita quando uma câmera falha ou quando um monstro invade um apartamento.
4. Consertar, evitar, fugir ou atirar, sem acesso às câmeras enquanto está fora.
5. Chegar ao fim do turno, receber o pagamento e decidir como gastá-lo.

**Regra central:** estar na guarita e estar fora dela devem competir entre si. Fora, o jogador não vê as câmeras. Dentro, não resolve o que está quebrado. Uma funcionalidade que elimine esse conflito enfraquece o jogo.

### Escopo do mundo

O jogo acontece somente no prédio. A rua é vista pelo portão e pelas janelas, mas não é explorável.

### Pilares de gameplay

1. Vigilância por câmeras, com informação incompleta.
2. Conflito entre a proteção relativa da guarita e a necessidade de sair dela.
3. Proteção dos moradores, com perdas permanentes.
4. Dinheiro escasso e munição valiosa.
5. Atmosfera, terror psicológico e sensação de estar sendo observado.
6. Exploração de apartamentos com identidades e histórias próprias.

Atirar é uma resposta cara, não a resposta padrão. Deve existir alternativa ao tiro, para que ficar sem munição gere tensão, e não um beco sem saída.

A ansiedade é um sistema de apoio à atmosfera e ao combate, não um pilar. Ela permanece como está implementada, e sua expansão não é prioridade.

### Mudança de direção (dezembro de 2026)

Na versão anterior do conceito, o protagonista era um morador que acordava em um prédio vazio e inundado. Não fazem mais parte do design:

- Água negra e lobby inundado.
- Fome e alimentos.
- Inventário em grade.
- Cano como arma corpo a corpo, substituído pelo cassetete.
- Apartamento do protagonista como safe point.
- Ciclo de dia e noite com horário de dormir.
- Vael, VaelKor e o fantasma da meia-noite.

O projeto pode conter código, cenas e documentação dessa versão. Não expandir esses sistemas, nem apagá-los ou refatorá-los por conta própria. Quando um deles atrapalhar uma tarefa, apontar o conflito e propor a remoção ou adaptação.

### Decisões em aberto

Não assumir uma resposta para estes pontos. Perguntar antes de implementar algo que dependa deles:

- Desfecho do jogo e quantidade de noites.
- Em que horário a luz cai nas noites de tempestade: fixo ou variável.
- Se as noites de tempestade são fixas ou sorteadas, e se são anunciadas antes.
- Origem dos monstros e por que a guarita estava abandonada.
- Contagem para a demissão: se uma invasão conta mesmo quando os moradores são salvos, e se a conta vale por noite ou para o jogo inteiro.
- O que o dinheiro compra além de munição.
- Se o porteiro começa com a pistola ou precisa obtê-la.
- Quanto tempo o jogador tem entre o alerta e a invasão, e entre a invasão e a morte dos moradores.
- Como o jogador percebe uma invasão quando a câmera da área está com defeito. Sugestão: o interfone toca na guarita.
- Se o conserto de uma câmera exige peças.
- O que faz uma câmera quebrar: desgaste, monstros ou ambos.
- Custo de stamina de cada golpe e se a stamina é a mesma da corrida. Sugestão: a mesma, com uma barra cheia que não cubra os 4 golpes seguidos.
- Se os golpes interrompem o ataque de The Wrapper.
- Quantos tiros derrubam The Wrapper e o efeito do tiro na cabeça. A morte com um único tiro em um alvo lento enfraquece a escassez de munição.
- Se é possível atrair The Wrapper com barulho.
- Onde The Wrapper pode surgir. Sugestão: somente em áreas comuns, para que ele ainda precise quebrar a porta dos apartamentos.
- Se o game over obriga a recomeçar o jogo ou permite repetir a noite.
- Se os apartamentos vagos podem ser explorados fora de uma invasão.
- Como The Wrapper reage à luz.
- Se os elevadores funcionam.
- Quantos dos cerca de 12 apartamentos são habitados. Sugestão: de 6 a 8, para que cada perda pese.
- Uso do blockout do antigo apartamento do protagonista, no 4º andar.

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
- `security_camera.gd`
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
│   ├── security_cameras/
│   ├── apartments/
│   │   ├── resident_apartments/
│   │   └── special_apartments/
│   ├── building/
│   │   ├── corridors/
│   │   ├── stairwell/
│   │   ├── elevator/
│   │   ├── lobby/
│   │   ├── guard_booth/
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
│   │   └── interaction/
│   ├── systems/
│   │   ├── night_shift/
│   │   ├── economy/
│   │   ├── residents/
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
│   ├── camera_monitor/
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
└── AnxietyComponent
```

A estrutura pode evoluir conforme as necessidades reais.

Não colocar toda a lógica de gameplay dentro de `player_controller.gd`.

### Guarita

A guarita é a base do jogador e deve ser uma cena própria, dentro do lobby.

Responsável por:

- Tablet das câmeras.
- Controles à distância de portas e luzes.
- Porta e janela que a separam do lobby.

Os controles enviam comandos. O comportamento de cada porta, luz e câmera pertence à própria entidade.

### Câmeras de segurança

Cada câmera é uma entidade colocada no prédio, com identificador estável, imagem e estado próprio (funcionando ou com defeito). O ponto de conserto é um objeto interativo.

Renderizar somente as câmeras visíveis no monitor. Várias `SubViewport` ativas ao mesmo tempo custam desempenho. Baixa resolução e poucos quadros por segundo favorecem o desempenho e a estética.

### Apartamentos

Apartamentos são moradias com composição, conteúdo e estados próprios. O jogador entra neles durante uma invasão (ver 6.12).

Diretrizes:

- Os apartamentos podem compartilhar componentes, móveis, portas e objetos interativos.
- Não obrigar todos os apartamentos a utilizar o mesmo layout ou estrutura interna.
- Separar elementos reutilizáveis de cada composição de apartamento.
- Permitir que objetos e alterações relevantes mantenham seu estado entre visitas e noites.
- Prever que um apartamento habitado possa ficar vago.
- Não criar uma abstração universal de apartamento antes de haver exemplos suficientes para justificar essa abstração.

Um apartamento pode conter portas, armários, gavetas, documentos, itens coletáveis, eventos e anomalias.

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

O jogador tem duas armas:

- **Pistola:** a munição é escassa e comprada com o pagamento das noites.
- **Cassetete:** arma corpo a corpo, sem munição. Mata The Wrapper em 4 golpes, e cada golpe gasta stamina. Só funciona de perto e deixa o jogador mais vulnerável a ataques.

A pistola resolve à distância e com segurança, mas custa dinheiro. O cassetete não custa dinheiro, mas custa stamina e risco. Manter essa diferença ao balancear as duas.

Antes de implementar a stamina, verificar se o projeto já possui algo equivalente para a corrida.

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

### 6.3. Câmeras e defeitos

As câmeras são a principal fonte de informação do jogador, e essa informação deve ser incompleta.

Diretrizes:

- Há uma câmera no corredor de cada andar. O lobby e as escadas não têm câmera.
- O jogador só acessa as imagens na guarita, em um tablet que ele ergue, como em Five Nights at Freddy's 1.
- O tablet cobre a tela inteira: com ele erguido, o jogador não vê os arredores nem se move. O jogo continua, e ele ainda ouve.
- Portas e luzes ficam na parede da guarita, e não no tablet: olhar e agir são ações separadas.
- Uma câmera com defeito deixa de mostrar sua área até ser consertada no local.
- O conserto exige sair da guarita e leva tempo, durante o qual o jogador fica exposto.
- Para consertar, o jogador mexe nos fios da câmera de costas para o corredor. Ele não vê o que se aproxima e depende do som.
- O jogador deve poder interromper o conserto a qualquer momento para se virar ou fugir.
- Nem toda falha precisa ser urgente. Ignorar uma câmera quebrada deve ser uma escolha possível.
- Falhas não devem tornar a noite impossível. A frequência deve ser configurável.
- O trajeto até uma câmera deve ser tenso, e não apenas demorado.

#### Alerta de movimento

- Quando há movimento na área de uma câmera, o indicador dela pisca em vermelho no mapa do tablet.
- O alerta informa apenas que houve movimento. Ele não identifica a causa: o jogador precisa abrir a imagem e verificar.
- Moradores também disparam o alerta ao circular pelo prédio. Um alerta não significa, por si só, uma ameaça.
- Uma câmera com defeito não emite alerta. O painel deve distinguir "sem movimento" de "sem sinal".
- Se for um monstro e o jogador não fizer nada, o monstro quebra a porta e invade o apartamento (ver 6.12).

A câmera detecta o movimento, controla o próprio estado e informa ambos por sinais. O painel apenas os exibe.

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
- Interruptores.
- Câmeras com defeito.
- Monitores e controles da guarita.
- Elevadores.
- Documentos.
- Itens coletáveis.
- Objetos de puzzles.
- Objetos específicos de eventos e anomalias.

A interação deve ser independente da implementação visual do objeto.

Não criar um sistema complexo de interação antes de existir necessidade.

### 6.6. Inventário

O inventário deve ser simples. A grade no estilo de Resident Evil 4 saiu do design.

Deve suportar, conforme o escopo implementado:

- Pistola, munição e cassetete.
- Itens de recuperação.
- Chaves e ferramentas.
- Documentos ou itens de investigação, caso precisem ser armazenados.

Diretrizes:

- Itens coletados devem manter seu estado entre visitas e noites.
- Utilizar `Resources` para definir dados de itens quando apropriado.
- Não criar limite de espaço, sistema de peso ou armazenamento separado sem uma decisão explícita de design.

### 6.7. Estado persistente do mundo

O jogo precisa preservar alterações importantes nos ambientes durante a exploração.

Exemplos de estados que podem precisar persistir:

- Portas abertas, fechadas ou trancadas.
- Gavetas e armários já vasculhados.
- Moradores vivos e mortos, e apartamentos vagos.
- Dinheiro e munição.
- Noite atual.
- Câmeras com defeito ao fim de uma noite, se o design mantiver o defeito.
- Itens já coletados.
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

### 6.8. Guarita e controles à distância

A guarita é onde o porteiro vive e trabalha.

Funções:

- Observar as câmeras.
- Trancar portas e acender luzes à distância.
- Olhar o portão e a rua.
- Receber o pagamento e preparar a noite seguinte.

Diretrizes:

- Portas e luzes consomem uma energia limitada, compartilhada entre elas. Os valores devem ser configuráveis.
- Os controles compram tempo ou desviam uma ameaça. Eles não devem resolver a noite inteira sem o jogador sair.
- A guarita oferece segurança relativa, não invulnerabilidade.
- Layout: controles de portas e luzes na parede oposta à janela do portão, para que usá-los signifique dar as costas para a rua.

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
- Algo que aparece na câmera, mas não no local, ou o contrário.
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

O único monstro do jogo é **The Wrapper**, já implementado: um humanoide lento, de braços presos.

Diretrizes:

- Ele precisa funcionar em dois contextos: visto pela câmera e encontrado pessoalmente.
- Ele ameaça os moradores e o jogador. Não presumir que a implementação atual já procure apartamentos ou quebre portas.
- Ele surge do próprio prédio: sai da parede como mofo ou cai do teto como infiltração. Não entra pelo portão.
- Sugestão: uma mancha crescente anuncia o surgimento e pode ser vista pela câmera antes do alerta de movimento.
- Ele quebra portas batendo com a cabeça, em golpes sucessivos. As batidas são audíveis à distância e indicam que ainda há tempo de impedir a invasão.
- Moradores mortos não se transformam em The Wrapper.
- A lentidão dá ao jogador tempo para verificar, decidir e se deslocar.
- Mais de um pode estar ativo na mesma noite. A dificuldade pode crescer pela quantidade, posição e momento de aparição, e não por novos tipos de monstro.
- Não criar outros monstros nem variações dele sem uma decisão explícita de design.

Nem toda ameaça precisa utilizar uma IA tradicional. Alguns encontros podem ser eventos roteirizados ou anomalias com regras próprias.

### 6.11. Noites e turno

O jogo é dividido em noites. Cada noite é um turno de trabalho com começo e fim.

- Cada turno vai da 0h às 6h, no horário do jogo.
- O tempo avança continuamente durante o turno. O ritmo deve ser configurável. Valor inicial provisório: cerca de 10 minutos reais por turno.
- Entre uma noite e outra, o jogador vê o resultado, recebe o pagamento e faz compras.
- Provisório: o jogo salva entre as noites.
- A dificuldade cresce com mais ameaças simultâneas, mais falhas e menos folga no orçamento.
- O sistema de turno informa hora, início e fim por sinais. Iluminação, câmeras e eventos reagem a ele.

#### Condições de derrota

- **Morte:** morrer é game over.
- **Demissão:** o jogador não consegue proteger os moradores. Provisório: ele é demitido quando 3 monstros invadem apartamentos.

O limite deve ser configurável, e o jogador deve saber quão perto está da demissão.

### 6.12. Moradores

Os moradores são quem o jogador protege. Precisam parecer pessoas antes de poderem ser perdidos.

- Cada morador pertence a um apartamento e possui identidade reconhecível.
- Quando um monstro alcança um morador, ele morre para sempre (ver Invasão de apartamento).
- O apartamento dele fica vago, e o prédio deve mostrar a ausência.
- O jogador precisa de uma chance de perceber o perigo e reagir. Uma morte sem sinal prévio parece injusta.
- O jogo deve prever que qualquer morador possa estar morto em eventos posteriores.
- Os moradores têm vida própria: circulam pelo prédio durante a noite e aparecem nas câmeras.
- Cada um deve ter hábitos reconhecíveis, para que o jogador aprenda o que é normal e perceba o que não é.
- Começar com poucas rotinas simples, definidas em dados por morador. Não criar uma simulação completa de vida sem necessidade.
- Um morador morto deixa de cumprir sua rotina.

#### Invasão de apartamento

Um monstro pode conseguir entrar em um apartamento. A invasão não mata os moradores imediatamente: ela abre uma janela de tempo para o jogador intervir.

1. Um monstro é detectado por uma câmera, e o jogador não o impede. Ele quebra a porta e entra no apartamento.
2. O jogador decide se deixa a guarita ou se abandona os moradores.
3. Se for, ele entra no apartamento e tenta abater o monstro.
4. Se o monstro for abatido a tempo, os moradores sobrevivem. Se o tempo acabar, eles morrem.

Diretrizes:

- A porta quebrada deve ser visível pela câmera e audível de perto.
- Trancar a porta à distância atrasa o monstro, conforme a energia disponível, mas não o elimina (provisório).
- O tempo deve permitir o trajeto a partir da guarita, com pouca folga, e ser configurável.
- Os outros perigos continuam ativos enquanto o jogador está fora.
- Abandonar os moradores para poupar munição deve ser uma escolha possível.
- O interior deve ser legível o bastante para distinguir monstro e moradores antes de atirar.
- Chegar tarde também deve ter consequência visível, e não apenas uma mensagem.

### 6.13. Dinheiro e munição

O pagamento de cada noite depende do desempenho.

- Moradores perdidos reduzem o pagamento. Outros critérios ainda precisam ser definidos.
- A munição é comprada entre as noites e deve competir com outros gastos.
- O jogador deve sentir cada tiro como dinheiro gasto.
- Evitar a espiral em que uma noite ruim torna a seguinte impossível. O orçamento mínimo ainda deve permitir jogar sem atirar.
- O resultado da noite deve mostrar de forma clara o que foi ganho e o que foi descontado.
- Preços e pagamentos devem ficar em dados configuráveis.

---

### 6.14. Noites de tempestade

A maioria das noites tem clima normal. Em algumas, há tempestade e falta luz no prédio.

- Os raios são vistos pelas janelas das escadas e iluminam o espaço por instantes.
- Sem luz, o jogador precisa se guiar pelo som para fazer o trabalho.
- A luz volta sozinha 2 horas de jogo depois de cair. O jogador não a restaura, apenas resiste até lá. No ritmo provisório do turno (ver 6.11), são cerca de 3 minutos e 20 segundos reais. A duração deve ser configurável.
- A luz deve cair até as 4h, no máximo, para voltar antes do fim do turno, às 6h.
- Provisório: a falta de luz desliga as câmeras, o painel e os controles à distância.

Diretrizes:

- O som deve permitir decisões, e não apenas criar clima. Passos, batidas na porta e vozes precisam indicar direção, distância e andar.
- Sons de andares diferentes devem ser distinguíveis, por exemplo com volume e abafamento.
- O trovão pode encobrir sons importantes por instantes, mas não deve esconder o único aviso de uma invasão.
- O clarão do raio pode revelar uma silhueta. Usar com moderação.
- O jogador deve aprender os sons nas noites normais, antes da primeira tempestade.
- Prever legendas para sons importantes, para que a noite seja jogável por quem não ouve bem.
- O clima pertence aos dados da noite. A falta de luz é informada por sinal, e luzes, câmeras e painel reagem a ela.

## 7. Design dos ambientes

O jogo acontece em um prédio residencial. Não será um mundo aberto tradicional.

A estrutura deve favorecer trajetos curtos e tensos a partir da guarita, retornos a locais conhecidos e descoberta gradual de alterações sobrenaturais.

### 7.1. Estrutura do prédio

Áreas possíveis:

- Guarita.
- Lobby e portão.
- Corredores e halls.
- Escadarias.
- Elevadores.
- Apartamentos dos moradores.
- Áreas de serviço.
- Terraço.

O prédio tem:

- Um lobby seco no andar 0, com a guarita no lado oeste, de frente para o portão da rua.
- Piso do lobby em mármore claro. A faixa de mosaico existe só nos corredores dos andares.
- 4 andares acima dele, com cerca de 3 apartamentos por andar.
- Um terraço.
- Dois elevadores lado a lado. Por enquanto, não funcionam.
- Escadas que contornam os elevadores: em todo andar, sobe-se pela esquerda e desce-se pela direita.

Não existe garagem.

O protótipo deve usar poucos andares. Expandir somente depois de validar o tempo de trajeto entre a guarita e as câmeras.

Nem todos os apartamentos precisam ser acessíveis. Não assumir quais são sem uma decisão de design.

### 7.2. Apartamentos como espaços de exploração

Cada apartamento deve ter uma identidade própria, mesmo quando compartilhar componentes e elementos arquitetônicos.

Os apartamentos podem conter:

- Objetos pessoais e vestígios dos moradores.
- Recursos.
- Documentos e pistas.
- Chaves e ferramentas.
- Puzzles.
- Anomalias ambientais.
- Eventos específicos.
- Ameaças, quando apropriado.

O objetivo não é fazer cada apartamento conter obrigatoriamente um monstro ou um puzzle. A variedade de experiências é mais importante que uma fórmula repetida.

A narrativa ambiental deve permitir que o jogador descubra aspectos dos moradores através de seus objetos, ambientes e hábitos.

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
- A imagem de uma câmera deixa de corresponder ao lugar real.

O contraste entre o espaço cotidiano e suas alterações é mais importante do que tornar todos os ambientes grotescos desde o início.

### 7.5. O portão e a rua

A rua é observada pelo portão e pelas janelas. O jogador não sai para ela.

- O portão fica no campo de visão da guarita e é uma fonte de tensão própria.
- A cidade está viva durante o jogo. A madrugada pode ser silenciosa, mas não apocalíptica.
- Presenças na calçada podem ser usadas com moderação.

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

- O prédio deve transmitir a sensação de um local residencial real e habitado.
- Utilizar objetos cotidianos, mobiliário, iluminação e sinais de uso para construir familiaridade.
- Corredores compridos, iluminação irregular, elevadores antigos e áreas comuns podem reforçar a atmosfera.
- A guarita deve contrastar com o resto do prédio, transmitindo familiaridade e segurança relativa.
- O lobby é a área mais bem cuidada. Os andares podem ser mais escuros e gastos.
- Preservar elementos do lugar real: piso com faixa de mosaico nos corredores, mármore claro no piso do lobby, mármore escuro, portas de madeira dos elevadores e janelas de vidro texturizado.
- As janelas das escadas mostram os raios nas noites de tempestade.
- As imagens das câmeras devem ser degradadas, mas legíveis o bastante para uma decisão.
- O silêncio, sons distantes e ruídos estruturais do prédio são elementos importantes da experiência.

Não implementar shaders de estética PSX indiscriminadamente. Cada efeito deve ser avaliado visualmente e possuir uma finalidade.

---

## 9. Organização dos dados

Preferir `Resources` para dados configuráveis e reutilizáveis.

Exemplos:

- `WeaponData`.
- `EnemyData`.
- `ItemData`.
- Dados de moradores.
- Dados de cada noite, como duração, clima, ameaças e frequência de falhas.
- Dados de anomalias, quando houver casos suficientes para justificar reutilização.

Separar dados de comportamento.

Exemplo conceitual:

Uma pistola possui dados como dano, cadência e capacidade de munição. A cena da pistola implementa seu comportamento.

Uma noite possui dados como duração e ameaças possíveis. O sistema de turno utiliza esses dados para conduzi-la.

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

- Moradores vivos e mortos.
- Dinheiro, munição e noite atual.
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
- Teste de câmeras, alerta de movimento, falhas e conserto.
- Teste de invasão de apartamento, com chegada a tempo e atrasada.
- Teste de energia, portas e luzes à distância.
- Teste de falta de luz e localização de ameaças pelo som.
- Teste de pagamento e compra de munição.
- Teste de persistência de moradores e itens entre noites.

Não adicionar frameworks de testes ou dependências externas sem justificativa.

---

## 12. Roadmap de desenvolvimento

Desenvolver o projeto em etapas, evitando trabalhar em várias funcionalidades complexas simultaneamente.

O roadmap deve priorizar a validação da experiência central: vigiar as câmeras, perder uma delas, sair da guarita para consertá-la e querer voltar.

As etapas podem ser ajustadas conforme os resultados dos testes. Não avançar simplesmente porque uma etapa foi iniciada.

As mecânicas de combate foram desenvolvidas antes dos ambientes, em cenas de teste. O estado detalhado fica em `documentation/development_log.md`.

### Fase 1 — Fundação (concluída)

Projeto, controles, movimentação em primeira pessoa, câmera do jogador, interação básica e cena de teste.

### Fase 2 — Guarita e lobby (próxima)

O corredor, a escada e o saguão já possuem blockout, feito a partir das fotos e do vídeo do lugar real (`midia-do-predio-real/`). As medidas são estimadas.

- Criar blockout da guarita de frente para o portão.
- Conectar guarita, lobby, escada e um andar.
- Validar escala, visão e tempo de trajeto.

### Fase 3 — Protótipo do loop

Uma noite curta, de cerca de 5 minutos, sem dinheiro.

- Criar uma câmera por corredor e o tablet, com alerta de movimento.
- Fazer uma câmera falhar e ser consertada no local.
- Criar uma porta e uma luz controladas à distância, com energia.
- Posicionar The Wrapper. O surgimento pela parede ou pelo teto pode ser simplificado nesta fase.
- Fazer um morador simples circular e disparar o alerta.
- Implementar início e fim do turno.

**Critério de validação:** o jogador hesita antes de sair da guarita e quer voltar logo. Não avançar enquanto isso não funcionar.

### Fase 4 — Moradores

- Criar os primeiros moradores e seus apartamentos.
- Fazer a criatura ameaçar um morador, com sinais perceptíveis.
- Implementar a invasão de apartamento, com tempo para intervir.
- Permitir que o jogador entre e abata o monstro.
- Implementar morte permanente e apartamento vago.

### Fase 5 — Dinheiro e sequência de noites

- Implementar resultado da noite, pagamento e demissão.
- Implementar a compra de munição.
- Implementar a sequência de noites e o salvamento.
- Balancear a escassez.

### Fase 6 — Ameaças e combate no prédio

Já implementado: vida, pistola com munição e recarga, hitboxes e dano localizado, ansiedade e The Wrapper.

- Tornar The Wrapper reconhecível nas câmeras, mas confundível com um morador à primeira vista (sugestão).
- Implementar o surgimento pela parede e pelo teto.
- Implementar o cassetete e a stamina.
- Definir a reação dele à luz e às portas trancadas.
- Permitir mais de um ativo na mesma noite.
- Criar a primeira noite de tempestade, depois que os sons funcionarem nas noites normais.
- Adaptar navegação e percepção a corredores, portas e apartamentos.
- Garantir que fugir e evitar sejam respostas viáveis.

### Fase 7 — Exploração, anomalias e narrativa

- Ampliar os interiores dos apartamentos, com objetos e histórias dos moradores.
- Implementar documentos e objetos investigáveis.
- Criar anomalias ambientais e anomalias vistas pelas câmeras.
- Desenvolver a progressão narrativa.

### Fase 8 — Expansão do prédio

- Completar os 4 andares e adicionar câmeras, moradores e rotas conforme os testes justificarem.
- Implementar elevadores, se forem confirmados pelo design.

### Fase 9 — Polimento

- Ajustar ritmo e dificuldade das noites.
- Balancear dinheiro, munição, energia e falhas.
- Ajustar ansiedade.
- Melhorar áudio, iluminação e materiais.
- Otimizar desempenho, principalmente das câmeras.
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
- Câmeras, defeitos e consertos.
- Guarita, controles à distância e energia.
- Noites, clima, moradores e pagamento.
- Inventário.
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
