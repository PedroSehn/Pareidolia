\# CLAUDE.md — Survival Horror PSX



\## 1. Visão geral do projeto



Desenvolvimento de um jogo de survival horror em primeira pessoa, utilizando Godot 4.x e GDScript.



O projeto busca inspiração nos survival horrors da geração PlayStation 1 e PlayStation 2, especialmente:



\- Silent Hill 1 e 2: atmosfera, terror psicológico, ambientes surreais e exploração.

\- Resident Evil 1, 2 e 4: combate, gerenciamento de recursos, progressão e puzzles.

\- Cold Fear: combate em primeira pessoa e vulnerabilidade.

\- Cry of Fear: perspectiva em primeira pessoa e atmosfera opressiva.

\- Fatal Frame: terror em ambientes domésticos e exploração.



O objetivo não é reproduzir esses jogos, mas utilizar suas referências para construir uma identidade própria.



\### Conceito central



O jogo começa em uma reprodução de uma casa real de dois andares.



O protagonista realiza atividades cotidianas antes de dormir. Ao acordar, percebe que alguma coisa está errada e decide sair de casa em direção a uma estação de trem.



O trajeto é baseado em uma localização real, mas progressivamente sofre alterações sobrenaturais.



A experiência começa em ambientes familiares e evolui para espaços impossíveis, surreais e perturbadores.



\### Pilares de gameplay



1\. Exploração e investigação.

2\. Atmosfera e terror psicológico.

3\. Combate com armas de fogo, principalmente pistola.

4\. Gerenciamento de recursos e munição.

5\. Sistema de ansiedade que interfere no desempenho do jogador.

6\. Dano localizado e pontos vitais nas criaturas.

7\. Puzzles ambientais.

8\. Progressão por ambientes interconectados.



\---



\## 2. Regras fundamentais de desenvolvimento



Estas regras devem ser respeitadas durante todo o desenvolvimento.



\### 2.1. Simplicidade arquitetural



\- Não criar abstrações sem necessidade concreta.

\- Não implementar sistemas genéricos quando uma solução específica for suficiente.

\- Não antecipar funcionalidades que ainda não fazem parte do escopo atual.

\- Evitar scripts gigantes e responsabilidades misturadas.

\- Preferir composição em vez de herança profunda.

\- Cada sistema deve possuir responsabilidades bem definidas.

\- Evitar dependências desnecessárias entre sistemas.

\- Não criar managers globais para funcionalidades que podem pertencer a uma cena ou entidade.



\### 2.2. Organização



\- Cada cena deve possuir uma responsabilidade clara.

\- Scripts devem ficar próximos das cenas ou sistemas aos quais pertencem.

\- Recursos reutilizáveis devem ser armazenados em diretórios próprios.

\- Não duplicar implementações existentes.

\- Não criar arquivos sem necessidade.

\- Não deixar scripts antigos, duplicados ou experimentais misturados com código de produção.

\- Utilizar nomes descritivos para arquivos, cenas, variáveis e funções.



\### 2.3. Desenvolvimento incremental



Implementar uma funcionalidade por vez.



Antes de implementar uma funcionalidade:

1\. Verificar a arquitetura existente.

2\. Identificar os sistemas envolvidos.

3\. Reutilizar componentes existentes quando apropriado.

4\. Definir quais arquivos precisam ser criados ou modificados.

5\. Implementar a solução mais simples que atenda ao requisito.



Depois da implementação:

1\. Verificar erros de sintaxe.

2\. Verificar referências entre cenas e scripts.

3\. Testar o comportamento implementado.

4\. Verificar se a implementação introduziu responsabilidades indevidas.

5\. Atualizar a documentação quando necessário.



Nunca reescrever sistemas inteiros sem necessidade justificada.



\---



\## 3. Tecnologias e padrões



\### Engine

\- Godot 4.x.

\- GDScript.

\- Renderizador inicialmente Compatibility, salvo decisão técnica justificada em contrário.



\### Padrões de código



Utilizar GDScript tipado sempre que possível.



Exemplo:



```gdscript

extends CharacterBody3D

class\_name PlayerController



@export var movement\_speed: float = 4.0

@export var acceleration: float = 12.0



var is\_moving: bool = false



func \_physics\_process(delta: float) -> void:

&#x20;   handle\_movement(delta)

```



Regras:



\- Declarar tipos de variáveis, parâmetros e retornos sempre que possível.

\- Utilizar `@export` para configurações que precisam ser ajustadas pelo Inspector.

\- Utilizar `@onready` para referências aos nós da própria cena.

\- Evitar caminhos de nós excessivamente longos.

\- Evitar `get\_node()` repetidamente quando uma referência pode ser armazenada.

\- Evitar valores mágicos espalhados pelo código.

\- Utilizar constantes para valores fixos.

\- Preferir sinais para comunicação entre sistemas independentes.

\- Evitar dependências circulares.

\- Utilizar comentários para explicar decisões ou comportamentos não óbvios, não para descrever cada linha.



\### Convenção de nomenclatura



| Elemento | Convenção |

|---|---|

| Arquivos | snake\_case |

| Variáveis | snake\_case |

| Funções | snake\_case |

| Classes | PascalCase |

| Constantes | UPPER\_SNAKE\_CASE |

| Sinais | snake\_case |

| Nós | PascalCase descritivo |



Exemplos:



\- `player\_controller.gd`

\- `anxiety\_component.gd`

\- `EnemyBase`

\- `current\_health`

\- `MAX\_HEALTH`

\- `health\_changed`



\---



\## 4. Estrutura de diretórios



Manter a seguinte organização como referência:



```text

res://

│

├── assets/

│   ├── audio/

│   │   ├── music/

│   │   ├── ambient/

│   │   ├── sfx/

│   │   └── creatures/

│   │

│   ├── materials/

│   ├── models/

│   │   ├── environment/

│   │   ├── props/

│   │   ├── characters/

│   │   └── weapons/

│   │

│   ├── textures/

│   ├── fonts/

│   └── animations/

│

├── scenes/

│   ├── player/

│   ├── enemies/

│   ├── weapons/

│   ├── interactables/

│   ├── puzzles/

│   ├── environments/

│   │   ├── house/

│   │   ├── streets/

│   │   ├── station/

│   │   └── surreal/

│   └── ui/

│

├── scripts/

│   ├── components/

│   │   ├── health/

│   │   ├── damage/

│   │   ├── anxiety/

│   │   └── interaction/

│   │

│   ├── systems/

│   │   ├── inventory/

│   │   ├── interaction/

│   │   └── scene\_transition/

│   │

│   └── utilities/

│

├── resources/

│   ├── enemies/

│   ├── weapons/

│   ├── items/

│   └── puzzles/

│

├── ui/

│   ├── hud/

│   ├── menus/

│   └── inventory/

│

├── documentation/

│   ├── architecture.md

│   ├── gameplay.md

│   └── development\_log.md

│

└── project.godot

```



Esta estrutura é uma referência, não uma obrigação de criar todos os diretórios imediatamente.



Criar pastas somente quando houver conteúdo que justifique sua existência.



Não duplicar funcionalidades entre `scripts/` e `scenes/`. Scripts específicos de uma cena podem permanecer junto dela. `scripts/` deve conter componentes e sistemas reutilizáveis.



\---



\## 5. Arquitetura de cenas



Utilizar cenas independentes e reutilizáveis.



\### Player



Responsável por:



\- Movimentação em primeira pessoa.

\- Câmera.

\- Interação com objetos.

\- Recebimento de dano.

\- Equipamento e utilização de armas.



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



Não colocar toda a lógica de gameplay dentro de `player\_controller.gd`.



\### Enemies



Criaturas devem utilizar uma estrutura reutilizável.



Estrutura conceitual:



```text

Enemy (CharacterBody3D)

├── CollisionShape3D

├── Visuals (Node3D)

├── AnimationPlayer

├── NavigationAgent3D

├── HealthComponent

├── HitboxContainer

│   ├── HeadHitbox (Area3D)

│   ├── TorsoHitbox (Area3D)

│   ├── ArmHitbox (Area3D)

│   └── LegHitbox (Area3D)

└── DetectionArea (Area3D)

```



Cada criatura poderá possuir comportamento, animações e hitboxes específicos.



Evitar obrigar todas as criaturas a utilizar exatamente a mesma anatomia.



\### Weapons



As armas devem ser entidades independentes.



Cada arma deve controlar:



\- Disparo.

\- Cadência.

\- Munição.

\- Recarga.

\- Dano base.

\- Alcance.

\- Dispersão.

\- Efeitos de disparo.



Não implementar a lógica de armas diretamente no PlayerController.



\---



\## 6. Sistemas de gameplay



\### 6.1. Sistema de vida e dano



Implementar um componente reutilizável de vida.



Responsabilidades:

\- Armazenar vida atual e máxima.

\- Receber dano.

\- Emitir sinal quando a vida mudar.

\- Emitir sinal quando a entidade morrer.



O sistema não deve conhecer detalhes de interface ou animações.



Exemplo conceitual:



```gdscript

signal health\_changed(current: float, maximum: float)

signal died



@export var max\_health: float = 100.0



var current\_health: float



func apply\_damage(amount: float) -> void:

&#x20;   pass

```



A implementação deve ser concluída quando o sistema for desenvolvido.



\### 6.2. Dano localizado



O combate utiliza hitboxes independentes para identificar a região atingida.



Cada região poderá definir:

\- Multiplicador de dano.

\- Efeito de impacto.

\- Possibilidade de atordoamento.

\- Possibilidade de morte instantânea.

\- Reação ou animação específica.



Exemplo:



| Região | Comportamento esperado |

|---|---|

| Cabeça | Dano crítico ou hit kill |

| Tórax | Dano normal |

| Braços | Possibilidade de interromper ataques |

| Pernas | Possibilidade de derrubar ou reduzir mobilidade |



Não implementar regras anatômicas fixas no sistema genérico de vida.



O componente de dano localizado deve determinar o resultado do impacto e comunicar o dano ao sistema de vida.



\### 6.3. Sistema de ansiedade



O jogador possui um nível de ansiedade que aumenta conforme sua exposição a situações ameaçadoras.



Responsabilidades:

\- Armazenar o nível atual de ansiedade.

\- Controlar o aumento e a redução.

\- Emitir sinais quando o valor mudar.

\- Expor informações para os sistemas que dependem desse estado.



Possíveis fontes de ansiedade:

\- Proximidade de criaturas.

\- Perseguições.

\- Recebimento de dano.

\- Eventos sobrenaturais.

\- Exposição prolongada a situações perturbadoras.



Possíveis consequências:

\- Tremulação da mira.

\- Alterações na respiração.

\- Efeitos sonoros.

\- Alterações visuais.

\- Possíveis alterações perceptivas.



IMPORTANTE:



O sistema de ansiedade não deve controlar diretamente todas essas funcionalidades.



Ele deve fornecer o estado psicológico do jogador. Câmera, armas, áudio e efeitos visuais devem reagir a esse estado através de sinais ou interfaces bem definidas.



Evitar acoplar ansiedade diretamente ao código de movimentação.



\### 6.4. Sistema de interação



Utilizar RayCast3D para identificar objetos interativos.



Definir um contrato comum para objetos que podem ser utilizados pelo jogador.



Exemplos:

\- Portas.

\- Gavetas.

\- Interruptores.

\- Documentos.

\- Itens coletáveis.

\- Objetos de puzzles.



A interação deve ser independente da implementação visual do objeto.



Não criar um sistema complexo de interação antes de existir necessidade.



\### 6.5. Inventário



O inventário deverá suportar:

\- Munição.

\- Armas.

\- Itens de recuperação.

\- Chaves.

\- Objetos de puzzles.



Utilizar Resources para definir dados de itens quando apropriado.



Não implementar um inventário completo enquanto a primeira versão jogável não exigir isso.



\### 6.6. Inteligência artificial



Utilizar uma máquina de estados para controlar o comportamento das criaturas.



Estados iniciais possíveis:



\- Idle.

\- Patrol.

\- Investigate.

\- Chase.

\- Attack.

\- Stunned.

\- Dead.



Utilizar NavigationAgent3D quando houver necessidade de navegação.



Evitar criar uma arquitetura genérica de IA antes de implementar a primeira criatura funcional.



\---



\## 7. Design dos ambientes



O jogo não será um mundo aberto tradicional.



Será estruturado em setores interconectados, com exploração controlada e caminhos alternativos.



\### Estrutura narrativa inicial



1\. Casa original.

2\. Rua residencial.

3\. Avenida e estabelecimentos comerciais.

4\. Passagem subterrânea.

5\. Estação de trem.

6\. Ambientes surreais e dimensões impossíveis.



O trajeto é inspirado em uma localização real.



A intenção é preservar referências geográficas reconhecíveis, mas não reproduzir necessariamente as distâncias reais.



\### Regras de level design



\- Preferir ambientes semiabertos.

\- Utilizar bloqueios naturais para controlar caminhos.

\- Criar caminhos alternativos que possam se reconectar.

\- Utilizar iluminação e composição visual para orientar o jogador.

\- Reutilizar elementos arquitetônicos conhecidos.

\- Criar versões distorcidas de ambientes previamente visitados.

\- Evitar corredores excessivamente lineares.

\- Evitar áreas abertas sem função de gameplay.



Cada setor deve possuir uma finalidade clara.



\### Transições entre setores



Utilizar pontos de transição definidos.



As transições devem ser controladas por um sistema específico, sem espalhar lógica de carregamento por scripts de gameplay.



Não implementar carregamento assíncrono ou gerenciamento complexo de mundo até existir necessidade de desempenho.



\---



\## 8. Direção artística: PSX



A direção visual é inspirada nos jogos de PlayStation 1 e PlayStation 2.



Características desejadas:



\- Modelos low-poly.

\- Texturas de baixa resolução.

\- Filtragem nearest-neighbor quando apropriado.

\- Paletas de cores controladas.

\- Iluminação escura e atmosférica.

\- Neblina para controlar visibilidade.

\- Geometria simples.

\- Animações com características retrô.

\- Efeitos visuais inspirados nas limitações técnicas da geração PS1.



A estética não deve comprometer a legibilidade do gameplay.



Especialmente durante o combate:

\- Criaturas devem ser identificáveis.

\- Pontos de impacto devem ser compreensíveis.

\- A mira deve permanecer funcional.

\- Elementos interativos devem ser reconhecíveis.



Não implementar shaders de estética PSX indiscriminadamente. Cada efeito deve ser avaliado visualmente e possuir uma finalidade.



\---



\## 9. Organização dos dados



Preferir Resources para dados configuráveis e reutilizáveis.



Exemplos:

\- WeaponData.

\- EnemyData.

\- ItemData.



Separar dados de comportamento.



Exemplo conceitual:



Uma pistola possui dados como dano, cadência e capacidade de munição.



A cena da pistola implementa seu comportamento.



Não duplicar valores de configuração entre scripts, cenas e Resources sem necessidade.



\---



\## 10. Gerenciamento de estado e comunicação



Utilizar sinais para comunicação entre sistemas independentes.



Exemplo:



Quando a ansiedade mudar:

\- O componente de ansiedade emite `anxiety\_changed`.

\- O sistema de câmera recebe a atualização.

\- O sistema de armas recebe a atualização.

\- O sistema de áudio recebe a atualização.



Evitar referências diretas entre componentes sempre que uma comunicação por sinais for mais apropriada.



\### Autoloads



Utilizar Autoload somente para sistemas realmente globais.



Possíveis candidatos futuros:

\- Gerenciamento de cenas.

\- Estado global de jogo.

\- Gerenciamento de configurações.



Não criar um Autoload para cada sistema.



Player, inimigos, armas e componentes locais não devem ser transformados em singletons.



\---



\## 11. Testes e qualidade



Após cada implementação:



\- Verificar erros de sintaxe.

\- Executar o projeto quando possível.

\- Verificar erros no console.

\- Testar a funcionalidade na cena correspondente.

\- Verificar referências de recursos.

\- Verificar se os sistemas continuam independentes.



Não considerar uma funcionalidade concluída apenas porque o script foi escrito.



Sempre que possível, criar pequenas cenas de teste para componentes complexos.



Exemplos:

\- Teste de hitboxes.

\- Teste de ansiedade e tremulação da mira.

\- Teste de movimentação.

\- Teste de IA.

\- Teste de interação.



Não adicionar frameworks de testes ou dependências externas sem justificativa.



\---



\## 12. Roadmap de desenvolvimento



Desenvolver o projeto nesta ordem, evitando trabalhar em várias funcionalidades complexas simultaneamente.



\### Fase 1 — Fundação

\- Criar projeto Godot.

\- Configurar estrutura de diretórios.

\- Configurar controles.

\- Implementar movimentação em primeira pessoa.

\- Implementar câmera.

\- Implementar interação básica.

\- Criar uma cena de teste.



\### Fase 2 — Primeiro ambiente

\- Construir blockout da casa.

\- Implementar portas e objetos interativos.

\- Configurar iluminação.

\- Configurar estética PSX.

\- Criar a sequência inicial de exploração.



\### Fase 3 — Sistemas de combate

\- Implementar vida.

\- Implementar pistola.

\- Implementar disparo.

\- Implementar munição e recarga.

\- Implementar hitboxes.

\- Implementar dano localizado.



\### Fase 4 — Primeira criatura

\- Criar modelo e animações.

\- Implementar IA.

\- Implementar detecção do jogador.

\- Implementar perseguição.

\- Implementar ataque.

\- Implementar reações a dano.



\### Fase 5 — Ansiedade

\- Implementar componente de ansiedade.

\- Implementar fontes de ansiedade.

\- Integrar com câmera.

\- Integrar com mira.

\- Integrar com áudio.



\### Fase 6 — Mundo exterior

\- Criar trajeto semiaberto.

\- Construir setores da rua.

\- Implementar caminhos alternativos.

\- Criar bloqueios e transições.

\- Construir a estação.



\### Fase 7 — Dimensão surreal

\- Criar ambientes distorcidos.

\- Implementar alterações arquitetônicas.

\- Criar puzzles.

\- Desenvolver novas criaturas.

\- Implementar progressão narrativa.



\### Fase 8 — Polimento

\- Ajustar gameplay.

\- Balancear combate.

\- Ajustar ansiedade.

\- Melhorar áudio.

\- Otimizar desempenho.

\- Revisar iluminação e atmosfera.



As fases podem ser ajustadas conforme os resultados dos testes. Não avançar simplesmente porque uma etapa foi iniciada.



\---



\## 13. Instruções específicas para Claude Code



Você deve atuar como um engenheiro de software experiente, com foco em Godot e desenvolvimento de jogos.



Seu papel não é apenas produzir código, mas ajudar a manter a arquitetura organizada durante todo o desenvolvimento.



\### Antes de implementar



1\. Analise os arquivos e a estrutura atual do projeto.

2\. Leia a documentação existente.

3\. Identifique os sistemas envolvidos.

4\. Verifique se já existe uma implementação semelhante.

5\. Apresente uma proposta objetiva quando a tarefa envolver mudanças arquiteturais relevantes.



\### Durante a implementação



\- Trabalhe somente no escopo solicitado.

\- Não refatore arquivos sem necessidade.

\- Não crie sistemas adicionais por conveniência.

\- Não substitua soluções existentes sem explicar o motivo.

\- Preserve a organização atual.

\- Utilize tipagem estática.

\- Prefira componentes pequenos e reutilizáveis.

\- Mantenha os scripts focados em suas responsabilidades.

\- Evite duplicação de código.

\- Não introduza dependências externas sem autorização.



\### Depois da implementação



Apresente um resumo contendo:



1\. O que foi implementado.

2\. Quais arquivos foram criados.

3\. Quais arquivos foram modificados.

4\. Como os sistemas se comunicam.

5\. Como testar a funcionalidade.

6\. Quais limitações ou pendências existem.



\### Quando houver dúvidas



Não invente requisitos.



Se uma decisão puder afetar significativamente a arquitetura, apresente as alternativas e explique suas consequências antes de implementá-la.



Para decisões pequenas e reversíveis, escolha a solução mais simples e prossiga.



\### Regra de ouro



Não priorize velocidade de implementação em detrimento da clareza arquitetural.



O projeto deve continuar compreensível para um desenvolvedor que não participou da implementação original.



Evite complexidade prematura. A arquitetura deve evoluir conforme as necessidades reais do jogo.



\---



\## 14. Documentação contínua



Manter os seguintes documentos atualizados:



\### architecture.md

Descrever:

\- Organização geral.

\- Responsabilidades dos sistemas.

\- Comunicação entre componentes.

\- Autoloads existentes.

\- Dependências importantes.



\### gameplay.md

Descrever:

\- Mecânicas implementadas.

\- Controles.

\- Regras de combate.

\- Sistema de ansiedade.

\- Comportamento das criaturas.



\### development\_log.md

Registrar:

\- Funcionalidades concluídas.

\- Decisões arquiteturais importantes.

\- Problemas conhecidos.

\- Próximas tarefas.



Não documentar funcionalidades que ainda não existem como se já estivessem implementadas.



O CLAUDE.md deve permanecer como documento principal de orientação do projeto. Os demais documentos devem complementar suas instruções, não contradizê-las.
