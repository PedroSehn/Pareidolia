# Arquitetura

Documento complementar ao `CLAUDE.md`. Descreve apenas o que já está implementado.

## Organização atual

```text
res://
├── assets/audio/sfx/
│   ├── weapons/                   # Sons da pistola, cortados do pacote Firearm FX, de JDSherbert
│   ├── equipment/                 # Clique provisório da lanterna
│   ├── impacts/                   # Tiro em concreto, metal, madeira e terra (provisórios, gerados por script)
│   ├── player/                    # Uma batida do coração
│   ├── source/                    # Gravações originais, ignoradas pelo Godot (.gdignore)
│   └── creatures/                 # watched_loop.wav (som de "sendo observado", loop), wrapper_breath.ogg (loop)
├── assets/textures/effects/       # Geradas por script: blood_splat_1..4 (cor vem do material), bullet_hole_*, dust_puff, impact_flash
├── assets/shaders/psx/            # Shaders PSX (pack CC0 de addons/psx_shader): psx*.gdshader (material) e psx_screen.gdshader (tela)
├── assets/materials/              # psx_screen_horror.tres (preset "Horror" do efeito de tela)
├── assets/audio/sfx/footsteps/    # Passos por superfície, uma pasta para cada
├── assets/materials/floors/       # Materiais de chão, já ligados à superfície (metadado "surface")
├── assets/textures/               # wood/, industrial/ (pacotes), ground/ (provisórias, geradas), effects/
├── assets/fonts/gravewire/        # Fonte do jogo (Gravewire, de LESED) e sua licença
├── assets/textures/ui/            # protagonist_portrait.png (retrato provisório, gerado por script)
├── assets/models/viewmodels/      # Braços em primeira pessoa com pistola e lanterna (PSX Horror FPS Kit)
├── assets/models/props/ammo_boxes/ # Caixas de munição: pistol_9mm/, revolver_38_special/, shotgun_12g/
├── assets/models/props/healing_items/ # health_bottle/ (frasco verde), first_aid_kit/ (kit vermelho); pacote PSXHealingItems
├── assets/models/props/interior/  # Móveis e objetos de casa (pacote Objects_Interior Village Demo): meshes/, materials/, textures/
├── assets/models/props/food/      # Alimentos (pacote Foods): uma cena por alimento, meshes/, materials/, textures/
├── assets/models/characters/      # Modelos de criaturas (pasta source/ de cada uma é ignorada pelo Godot)
│   ├── vael/                      # vael.glb, vael_kor.glb, texturas
│   ├── wrapper/                   # wrapper.glb (exportado do FBX sem as malhas de controle do rig)
│   ├── vilewing/                  # vilewing.glb (gárgula; ainda sem cena)
│   └── straw_reaper/              # straw_reaper.fbx + texture/ (espantalho; ainda sem cena)
├── resources/surfaces/
│   ├── surface_data.gd            # Som e impacto de tiro de uma superfície, e como achá-la (class_name SurfaceData)
│   └── wood.tres, concrete.tres, metal.tres, stone.tres, gravel.tres, dirt.tres, grass.tres, stairs.tres
├── resources/items/
│   ├── healing_item_data.gd       # Dados de item de cura (class_name HealingItemData)
│   └── health_bottle.tres, first_aid_kit.tres
├── resources/weapons/
│   ├── weapon_data.gd             # Dados de arma (class_name WeaponData)
│   ├── pistol.tres                # Valores da pistola (9mm)
├── scenes/
│   ├── player/
│   │   ├── player.tscn            # Cena do jogador
│   │   ├── player_controller.gd   # Movimentação e olhar (class_name PlayerController)
│   │   ├── camera_effects.gd      # Coice, tremor e zoom da câmera (class_name CameraEffects)
│   │   ├── watched_feedback.gd    # Bordas vermelhas + som ao ser observado (class_name WatchedFeedback)
│   │   ├── watched_feedback.gdshader
│   │   ├── player_faint.gd        # Desmaio das 2h (class_name PlayerFaint)
│   │   ├── eyelids.gdshader       # Pálpebras fechando
│   │   ├── anxiety_audio.gd       # Coração conforme a ansiedade (class_name AnxietyAudio)
│   │   ├── static_feedback.gd     # Estática na visão perto de criaturas (class_name StaticFeedback)
│   │   └── static_feedback.gdshader
│   ├── equipment/flashlight/
│   │   ├── flashlight.tscn        # Feixes, luz rebatida, som
│   │   └── flashlight.gd          # Comportamento da lanterna (class_name Flashlight)
│   ├── effects/blood/
│   │   ├── blood_spurt.tscn       # Névoa (CPUParticles3D) + gotas (MultiMesh)
│   │   └── blood_spurt.gd         # Jorro em pulsos e manchas (class_name BloodSpurt)
│   ├── effects/bullet_impact/
│   │   ├── bullet_impact.tscn     # Impacto padrão (concreto); base das variações _metal, _wood e _dirt
│   │   └── bullet_impact.gd       # Efeitos e marca do tiro no cenário (class_name BulletImpact)
│   ├── enemies/vael_kor/
│   │   ├── vael_kor.tscn          # Olho com pernas: corpo, modelo, hitboxes presas aos ossos, navegação
│   │   └── vael_kor.gd            # Comportamento (class_name VaelKor)
│   ├── enemies/vael/
│   │   ├── vael.tscn              # Olho gigante: corpo, modelo, hitboxes, detecção
│   │   └── vael.gd                # Comportamento (class_name Vael)
│   ├── enemies/wrapper/
│   │   ├── wrapper.tscn           # Criatura The Wrapper
│   │   └── wrapper.gd             # Comportamento (class_name Wrapper)
│   ├── weapons/
│   │   ├── firearm.gd             # Comportamento comum às armas de fogo (class_name Firearm)
│   │   ├── pistol/pistol.tscn     # Braços animados com a pistola, mira de ferro, clarão e áudio
│   ├── interactables/door/
│   │   └── door.tscn              # Porta de giro para vão de 0.9 x 2.1 m, com batente
│   ├── interactables/furniture/
│   │   └── fridge.tscn, cabinet.tscn, drawer_unit.tscn # Móveis que abrem e guardam itens
│   ├── interactables/pickups/
│   │   ├── weapon_pickup.gd       # Arma no mundo (class_name WeaponPickup)
│   │   ├── healing_pickup.gd      # Item de cura no mundo (class_name HealingPickup)
│   │   ├── health_bottle.tscn, first_aid_kit.tscn
│   │   └── ammo_box_9mm.tscn, ammo_box_38_special.tscn, ammo_box_12g.tscn
│   └── test/
│       ├── test_map.tscn          # Mapa único de testes (cena principal): corredor com oito ambientes
│       ├── test_color_switch.gd   # Objeto exclusivo de teste
│       ├── door_test.tscn         # Corredor e quatro cômodos ligados por seis portas; móveis com itens na sala grande
│       ├── player_apartment_test.tscn # Apartamento do protagonista, com jogador e HUD
│       ├── clock_test_panel.tscn, .gd # Exclusivo de teste: mostra e adianta a hora
│       ├── navigation_bake_on_start.gd # Exclusivo de teste: gera a malha de navegação ao iniciar
│       └── blood_spurt_test_spawner.gd # Exclusivo de teste
├── scenes/anomalies/midnight_ghost/ # Fantasma da meia-noite (class_name MidnightGhost)
├── scenes/building/corridors/
│   └── floor_corridor.tscn        # Corredor do andar, baseado no prédio real
├── scenes/building/stairwell/
│   ├── floor_stairs.tscn          # Escada de um andar ao seguinte
│   └── stairwell_window.tscn, .gd # Janela do patamar, clara ou escura conforme a hora (class_name StairwellWindow)
├── scenes/building/lobby/         # lobby.tscn: saguão, no andar 0
├── scenes/building/elevator/
│   └── elevator_door.tscn         # Porta de elevador, sem funcionar
├── scenes/building/building.tscn  # Andares empilhados e navegação
├── scenes/apartments/player_apartment/
│   ├── home_area.gd               # Área que conta como estar em casa (class_name HomeArea)
│   ├── player_apartment.tscn      # Blockout do apartamento
│   └── bed.tscn, bed.gd           # Cama: dormir e encerrar o dia (class_name Bed)
├── scripts/systems/time/
│   └── game_clock.gd              # Dia e hora (autoload GameClock)
├── scripts/utilities/
│   ├── collider_material.gd       # Material visível de um colisor; usado pela lanterna e pelos passos (class_name ColliderMaterial)
│   └── corpse_collision.gd        # Desliga colisão e gatilhos de criatura morta (class_name CorpseCollision)
├── scripts/components/
│   ├── audio/
│   │   └── footsteps.gd           # Som dos passos de um CharacterBody3D (class_name Footsteps)
│   ├── arms/
│   │   └── first_person_arms.gd   # Braços animados com um item na mão (class_name FirstPersonArms)
│   ├── weapons/
│   │   └── weapon_inventory.gd    # Armas carregadas, troca e munição sem arma (class_name WeaponInventory)
│   ├── items/
│   │   └── item_inventory.gd      # Itens de cura carregados e seu uso (class_name ItemInventory)
│   ├── interaction/
│   │   ├── interactable.gd        # Contrato de objeto interativo (class_name Interactable)
│   │   ├── openable_panel.gd      # Porta, porta de armário ou gaveta (class_name OpenablePanel)
│   │   ├── interaction_ray.gd     # Detecção e acionamento (class_name InteractionRay)
│   │   └── player_thought.gd      # Falas do protagonista ao usar um objeto (class_name PlayerThought)
│   ├── perception/
│   │   ├── noise_emitter.gd       # Ruído do jogador: tiros e corrida (class_name NoiseEmitter)
│   │   └── watched_component.gd   # Estado "sendo observado" (class_name WatchedComponent)
│   ├── health/
│   │   └── health_component.gd    # Vida e morte (class_name HealthComponent)
│   ├── damage/
│   │   └── hitbox.gd              # Região atingível e dano localizado (class_name Hitbox)
│   └── anxiety/
│       ├── anxiety_component.gd   # Estado de ansiedade (class_name AnxietyComponent)
│       └── anxiety_zone.gd        # Fonte de ansiedade por área (class_name AnxietyZone)
├── ui/game_theme.tres             # Tema padrão do projeto: fonte e tamanho 22
├── ui/subtitles/
│   └── subtitles.tscn, subtitles.gd # Legenda do protagonista (class_name Subtitles)
├── ui/hud/
│   ├── hud.tscn                   # Mira, interação, munição, ansiedade (provisório)
│   ├── hud.gd                     # (class_name HUD)
│   └── spread_reticle.gd          # Círculo da área de disparo (class_name SpreadReticle)
├── ui/inventory/
│   ├── inventory_screen.tscn      # Grade de itens; retrato e monitor de batimentos no canto
│   ├── inventory_screen.gd        # Abre, pausa o jogo, usa, organiza e solta itens (class_name InventoryScreen)
│   ├── inventory_grid.gd          # Desenha a grade (class_name InventoryGrid)
│   ├── dashed_area.gd             # Área tracejada de apoio ou de soltar (class_name DashedArea)
│   ├── item_menu.gd               # Janela Usar / Mover / Soltar (class_name ItemMenu)
│   ├── item_slot.tscn / .gd       # Espaço da grade: modelo 3D como ícone (class_name ItemSlot)
│   └── heart_monitor.gd           # Desenha os batimentos conforme a vida (class_name HeartMonitor)
└── documentation/
```

## Cena do jogador

```text
Player (CharacterBody3D) — PlayerController
├── CollisionShape3D (cápsula 0.35 x 1.75)
├── CameraPivot (Node3D, altura dos olhos 1.6)
│   └── Camera3D — CameraEffects
│       ├── InteractionRay (RayCast3D, alcance 2 m) — InteractionRay
│       ├── WeaponHolder (Node3D, na origem da câmera) — armas instanciadas pelo WeaponInventory
│       └── Flashlight (instância, na origem da câmera; o LightPivot fica um pouco abaixo e à esquerda dos olhos)
├── WeaponInventory (starting_weapons = pistola)
├── ItemInventory (grade com tudo o que é carregado)
├── ItemDropper (solta itens no chão)
├── HungerComponent (fraqueza → vida máxima)
├── AnxietyComponent
├── HealthComponent (dano → impacto na câmera; morte → reinicia a cena, provisório)
├── WatchedComponent
├── Footsteps (default_surface = concreto) — Audio
├── WatchedFeedback (CanvasLayer, layer 0) — ScreenEffect (ColorRect + shader), Audio (loop)
├── NoiseEmitter
├── AnxietyAudio — Heartbeat (ligado a anxiety_changed)
├── StaticFeedback (CanvasLayer, layer 0) — ScreenEffect (ColorRect + shader)
├── Subtitles (instância, CanvasLayer, layer 1: abaixo do inventário)
├── PlayerFaint (CanvasLayer, layer 3: desmaio das 2h; roda com o jogo pausado) — Eyelids, Day
├── InventoryScreen (instância, CanvasLayer, layer 2: acima do HUD; roda com o jogo pausado)
└── PsxScreen (CanvasLayer, layer 0, último dos efeitos de tela: aplicado depois dos outros efeitos e abaixo do HUD)
    └── ScreenEffect (ColorRect com psx_screen_horror.tres)
```

- `PlayerController`: movimento, gravidade, olhar pelo mouse e captura do cursor. O yaw gira o corpo e o pitch gira o `CameraPivot`. Mirando, a velocidade e a sensibilidade são reduzidas (`set_aiming`).
- `CameraEffects`: usa apenas a rotação local da `Camera3D` (coice, golpes e tremor) e o FOV (zoom), então não compete com o olhar controlado pelo `PlayerController`.

## Armas de fogo

A pistola é a única arma por enquanto. O script `firearm.gd` (`Firearm`) serve também às próximas. Cada cena de arma segue a mesma estrutura:

```text
<Arma> (Node3D, nos olhos) — Firearm
├── SwayPivot  — gira em torno dos olhos: tremor (ansiedade) + atraso do mouse. Define a direção do tiro.
│   └── Model  — posição baixa ou de mira, balanço do passo, coice visual
│       ├── Arms (braços animados com a arma)
│       └── Muzzle (FlashLight, FlashSprite)
├── ShotAudio (polifonia 4)
└── MechanismAudio (seco, mecanismo, recarga)
```

- **Dados e comportamento separados**: `WeaponData` (`.tres`) guarda a munição usada (`ammo`), dano, cadência, projéteis por disparo, pente, recarga, dispersão (sem mirar e mirando), FOV de mira e coice. `firearm.gd` implementa o comportamento. Posições do modelo, peça do mecanismo e sons são `@export` da cena.
- **Mecanismo**: `action_part` é a peça que se move a cada disparo (ex.: um pump; sem uso atual), com curso (`action_travel`, no espaço do nó pai da peça), espera, ida e volta configuráveis. `action_locks_when_empty` trava o mecanismo aberto sem munição (pistola, cujo ferrolho é animado pelos braços).
- **Projéteis**: com `pellet_count` > 1, cada disparo sorteia um ponto na área de disparo e espalha os projéteis em volta dele (`pellet_spread_degrees`). Cada projétil é um raio próprio, com dano próprio.
- **Escala e pose**: o tamanho na tela é ajustado pela escala do nó `Model` na cena (o script só altera posição e rotação dele); `aim_position.y` acompanha a escala. `hip_rotation_degrees` gira a arma baixa para mostrar a lateral e volta a zero ao mirar.
- **Ativação**: `set_active(bool)` saca ou guarda a arma. Guardada, fica invisível e parada (`PROCESS_MODE_DISABLED`); se estava mirando, emite `aim_changed(false)` para não prender o zoom. Ao sacar, a arma sobe de baixo da tela em 0.3 s e só atira ou mira depois disso.
- Os modelos de arma na mão não projetam sombra (`_disable_shadows`), para a lanterna não jogar a sombra deles no cenário.
- **Disparo hitscan em área**: o tiro sai dos olhos e cai num ponto aleatório dentro de um cone de raio `current_spread_degrees` (base + movimento + instabilidade, suavizado). O centro do cone é o centro da tela sem mirar e o `SwayPivot` mirando, interpolado pela transição de mira. O movimento é medido pelo deslocamento da própria arma, sem depender do `PlayerController`.
- **Mira de ferro**: `aim_position` coloca o topo da massa de mira no centro da tela. A posição é interpolada entre `hip_position` e `aim_position` em `aim_time`.
- **Coice em duas camadas**: o modelo sobe e recua (visual, não afeta o tiro). A câmera sobe e treme via sinal `fired` (afeta o próximo tiro até se recuperar).

## Braços em primeira pessoa (FirstPersonArms)

- Modelos em `assets/models/viewmodels/` (pistola na mão direita, lanterna na esquerda), do PSX Horror FPS Kit Free Sampler (bitkiln; licença na pasta). Cada `.glb` traz braços, item e clipes, no espaço da câmera.
- `FirstPersonArms` escolhe sozinho entre Idle, Walk e Run pela própria velocidade. Os outros clipes são pedidos com `play()` por `Firearm` (exportação opcional `arms`) e `Flashlight`.
- **Pistola**: `Model` tem a origem na arma, e `Arms` tem o deslocamento inverso. Por isso `hip_position`/`hip_rotation_degrees` reproduzem a pose original do kit, e rotação zero alinha as miras. Mirando, `is_steady` congela o Idle. Com `arms`, o balanço do passo, o saque e a pose de recarga feitos por código são desligados.
- **Sincronia da recarga**: `reload_moments` e `locked_reload_moments` (frações da duração da recarga) seguem os eventos dos clipes `Reload` e `ReloadEmpty`. O clipe é ajustado para essa duração: `reload_time`, multiplicado por até `instability_reload_multiplier` conforme a instabilidade passa de 0.6. Ela é fixada no início da recarga.
- **Ferrolho travado**: os clipes de repouso o fecham, então `is_action_locked` reabre o osso `Slide` depois de cada quadro da animação.
- **Mão esquerda**: na recarga de qualquer arma, `weapon_reloading_changed` chama `Flashlight.set_lowered`. Mirando, `weapon_aim_changed` chama `Flashlight.set_aiming`, que afasta a mão da arma.
- **Luz**: os braços ficam na camada visual 2, ignorada pelos dois feixes da lanterna (`light_cull_mask`), que os estourariam. Recebem a luz rebatida, o clarão e a do ambiente.

## Armas carregadas (WeaponInventory)

- Componente do jogador. Instancia as armas no `WeaponHolder`, mantém só a equipada ativa e troca com `weapon_slot_1..3` (ordem em que foram obtidas) e a roda do mouse. Não troca durante a recarga.
- Repassa os sinais da arma equipada (`weapon_fired`, `weapon_aim_changed`, `weapon_reloading_changed`), para que câmera e `PlayerController` não se liguem a uma arma específica. Emite `weapon_changed(weapon)` para o HUD.
- `set_aim_instability` vale para todas as armas, inclusive as obtidas depois.
- **Espaço e munição**: a arma ocupa lugar na grade do `ItemInventory`, e a munição existe só lá. A cada `contents_changed`, o `WeaponInventory` informa a cada arma a quantidade do calibre dela (`Firearm.set_reserve_ammo`). Ao recarregar, a arma emite `reserve_spent`, e a quantidade sai da grade.
- **Carregar pelo inventário**: `load_weapon(weapon, entry)` passa balas da pilha escolhida para o pente (`Firearm.load_instantly`), sem animação. O som é tocado pelo `InventoryScreen`, porque a arma fica parada na pausa.
- **No mundo**: `WeaponPickup` entrega a arma (`acquire_weapon`), com as balas que estavam no pente. Quem já tem a arma recebe só as balas. `remove_weapon` tira a arma e saca a próxima.

## Itens carregados (ItemInventory)

- Guarda tudo o que o jogador carrega numa grade de 10 x 5: uma lista de `InventoryEntry` (item, quantidade, quadradinho, giro e, nas armas, o `Firearm`). Diz o que cabe, empilha munição e aplica o uso.
- `ItemData` (`.tres`) guarda nome, descrição, ícone, `grid_size` e a cena do item no mundo. É a base de `HealingItemData` (vida recuperada), `FoodItemData` (fome reduzida), `AmmoItemData` (tamanho da pilha) e `WeaponData`.
- `pickup_scene_path` é um caminho, e não uma `PackedScene`: a cena do item já usa o recurso, e a referência seria circular.
- `is_outside` marca os itens fora da grade durante a organização. Eles continuam carregados, e `return_outside_entries()` os devolve.
- `ItemPickup` entrega cura, alimentos e munição (`amount`). `add_item` devolve o que não coube, e isso continua no mundo.
- `ItemDropper` tira um item do inventário e cria a cena dele no chão. Os itens esperam o fim da pausa e saem um por quadro, para cada um enxergar os anteriores ao procurar lugar.
- **Item novo**: criar o `.tres`, com `grid_size` e `pickup_scene_path`, e uma cena com `ItemPickup`, como `apple.tscn`.
- Itens iniciais: `starting_items` do `ItemInventory` e `starting_weapons` do `WeaponInventory`, em `player.tscn`.
- Os modelos dos alimentos vêm do pacote Foods. A cena de cada um em `assets/models/props/food/` é usada pelo item no mundo e pelo ícone.

## Fome (HungerComponent)

- Guarda o nível (0 a 100) e a faixa atual (`stage`). `add_hunger(amount)` aumenta; `eat(hunger_reduction)` reduz. O ritmo é `minutes_to_max`; os limites e a fraqueza das faixas são constantes do componente.
- Emite `weakness_changed` (0 a 1) só ao trocar de faixa. Como na ansiedade, o componente não conhece quem reage: novos efeitos da fome devem se ligar a esse sinal.
- `HealthComponent.set_weakness` reduz `max_health` até metade de `normal_max_health` e ajusta a vida atual na mesma proporção.
- O HUD lê `level` e `stage` a cada quadro para a barra de fome, com as cores do `InventoryScreen`. O `InventoryScreen` lê `stage` para o texto. O monitor de batimentos usa a vida normal como referência, para a fraqueza também aparecer nele.

## Tempo e dias (GameClock)

- Guarda `day`, `hour` e `minute`. O dia vai das 7h às 7h: a madrugada pertence ao dia que ainda não terminou.
- Emite `hour_changed(hour)` a cada hora cheia e `day_started(day)` quando o dia começa. Quem reage à hora se liga a esses sinais; o relógio não conhece ninguém.
- O ritmo é `real_seconds_per_minute` (2 s), no próprio script. Para com a árvore pausada.
- `advance(minutes)` passa por todas as horas no caminho. `start_next_day()` pula direto para as 7h, ou para outra hora informada, sem emitir as horas da noite.
- `Bed` (`scenes/apartments/player_apartment/`) consulta `can_sleep()`, pausa o jogo, escurece a tela, chama `start_next_day()` e soma a fome da noite (`night_hunger`). A transição (`SleepScreen`) fica na própria cama e roda com o jogo pausado.
- O `InventoryScreen` lê a hora ao abrir. `PlayerController.die` chama `reset()` antes de recarregar a cena (provisório, até existir salvamento).

## Desmaio (PlayerFaint)

- Nó de `player.tscn` ligado a `GameClock.hour_changed`. Às 2h, pausa o jogo e roda a sequência com um `Tween`: move o `CameraPivot` (queda) e as pálpebras (`eyelids.gdshader`, parâmetro `closed`), e tira da visão a arma e a lanterna (`held_items`).
- **Em casa ou fora**: `HomeArea.has_body(body)`. A `HomeArea` fica no apartamento do protagonista e inclui as sacadas. Uma cena sem essa área conta como fora de casa.
- Em casa: `start_next_day(WAKE_HOUR)`, soma `faint_hunger` e devolve câmera e mãos à posição original. Fora: despausa e chama `HealthComponent.kill()`.

## Vida e dano localizado

- `HealthComponent`: vida atual e máxima; `apply_damage(amount, direction)`, `heal(amount)` (devolve se teve efeito), `kill()`; sinais `health_changed(current, maximum)`, `damaged(amount, direction)` (só ao sofrer dano) e `died`. `direction` é o sentido do golpe no mundo, opcional; as criaturas o informam ao acertar o jogador. Não conhece regiões do corpo, interface nem animações.
- `Hitbox` (Area3D): região atingível de uma criatura. Define `damage_multiplier` e `instant_kill`, aplica o resultado no `HealthComponent` indicado e emite `hit_received(hitbox, damage, position, normal)` para a criatura reagir.
- Cada projétil é um raio que também detecta áreas e ignora a camada `creatures` (os corpos): o corpo pode envolver as hitboxes e pararia o tiro. **Toda criatura precisa de hitboxes para ser atingida.** Se atingir uma `Hitbox`, chama `receive_hit(dano_base, ...)`; caso contrário, cria um `BulletImpact` (ver Impacto de tiro).
- `Hitbox.lethal_hit_effect` (PackedScene, opcional): criado no ponto do impacto quando um acerto naquela região mata. É adicionado à cena (e não à hitbox, para não herdar a escala do modelo), apontado para a normal do impacto e, se tiver a propriedade `anchor`, acompanha a hitbox.
- **Queima-roupa**: o `Firearm` compara a distância do impacto com `WeaponData.point_blank_distance` e informa a `Hitbox`. Se ela for `is_critical`, dobra o dano e, num acerto fatal, passa `amount_multiplier = 2` ao efeito, se ele tiver essa propriedade (`BloodSpurt`: gotas e névoa). **Criatura nova**: marcar `is_critical` nos pontos vitais.
- `Hitbox.hit_effect` (opcional): o mesmo, para acertos com dano que não matam. O Wrapper usa `blood_hit.tscn`.
- Áreas que não são hitboxes (detecção, zonas de ansiedade) ficam sem camada de colisão (`collision_layer = 0`), para não bloquear tiros.
- **Cadáveres**: ao morrer, cada criatura chama `CorpseCollision.disable(self)` (`scripts/utilities/corpse_collision.gd`). O corpo sai de todas as camadas (não bloqueia jogador, criaturas, tiros nem raios de interação) e a máscara fica só com `world`: continua apoiado no chão, mas não colide com o jogador nem com criaturas (com a máscara antiga, o próprio cadáver se afastava ao ser sobreposto, como se fosse empurrado). Todas as `Area3D` da criatura (hitboxes, `DetectionArea` e qualquer outro gatilho) ficam sem `monitoring`, sem `monitorable` e sem camada. Tudo é deferido, porque a morte acontece durante a consulta de física do tiro.

## Vael (primeira criatura)

```text
Vael (CharacterBody3D) — vael.gd
├── CollisionShape3D (esfera 0.5)
├── EyePivot — orientado para o jogador (-Z = íris)
│   └── Visuals (vael.glb, escala 0.6, girado 180° porque o modelo olha para +Z)
│       ├── Armature/Skeleton3D, AnimationPlayer (do modelo)
│       └── HitboxContainer
│           ├── SkinHitbox (esfera do olho inteiro, dano normal)
│           └── IrisHitbox (esfera pequena sobre a íris, instant_kill) — segue o osso Bone.011
├── HealthComponent
└── DetectionArea (esfera 14 m, sem camada) — encontra o jogador pelo AnxietyComponent
```

- Estados: `RESTING` (no chão, visão em cone de 120°), `FLYING` (esquiva em volta do jogador), `LANDING` (desce após 8 s sem ver o jogador), `DEAD` (olho fecha e cai).
- Visão: raio do centro do olho até a altura dos olhos do jogador; precisa atingir o próprio jogador.
- Ansiedade: enquanto vê o jogador, chama `AnxietyComponent.add_anxiety` (mesmo padrão da `AnxietyZone`).
- Ao começar ou parar de ver o jogador (e ao morrer), chama `WatchedComponent.set_watcher(self, bool)`.
- Esquiva: escolhe pontos ao lado do jogador, dentro de faixas de distância (4–9 m) e altura (1.3–2.4 m), encurtando o trajeto se houver parede; pausa curta entre esquivas.
- O modelo não tem animações de ataque, dano ou morte: a reação ao tiro (empurrão + piscar) e a morte (pálpebras fechadas + queda) são feitas por código.

## Sendo observado

- **Exclusivo do Vael e do VaelKor.** O Wrapper e as próximas criaturas não devem chamar `WatchedComponent.set_watcher`.
- `WatchedComponent` (no jogador): lista de criaturas que o observam. Emite `watched_changed(is_watched)` quando a lista passa de vazia para não vazia, e vice-versa. Remove sozinho observadores que saíram da cena.
- `WatchedFeedback` reage ao sinal: a intensidade sobe em cerca de 0.5 s e desce em cerca de 1.2 s.
  - **Tela**: bordas vermelhas com granulado, pulsando numa batida dupla.
  - **Som**: loop de 10 s (zumbido grave, chiado de zumbido no ouvido, sussurros e coração), com volume conforme a intensidade.
  - **Sincronia**: a pulsação da tela usa a posição de reprodução do som (1.4 batidas/s), então coincide com as batidas do coração no áudio.
- Separado da ansiedade: estar sendo observado é um fato percebido, não o estado psicológico.

## VaelKor (segunda criatura)

```text
VaelKor (CharacterBody3D) — vael_kor.gd; gira o corpo inteiro para olhar
├── CollisionShape3D (cápsula 0.5 x 1.5)
├── EyePoint (Marker3D, centro do olho) — origem da visão
├── Visuals (vael_kor.glb, escala 0.6, girado 180°; filhos editáveis)
│   ├── Armature (cópia duplicada do olho que veio no arquivo) — oculta
│   └── Armature_001/Skeleton3D
│       ├── SkinAttachment (BoneAttachment3D "Bone") / SkinHitbox (dano normal)
│       ├── IrisAttachment ("Bone.011") / IrisHitbox (instant_kill + jorro de sangue)
│       └── 8 x Leg*Attachment / Leg*Hitbox (coxa e canela de cada perna; dano 0)
├── NavigationAgent3D (raio 0.5)
├── HealthComponent
└── DetectionArea (esfera 14 m, sem camada)
```

- Estados: `INVESTIGATING` → (primeira vez que vê o jogador) `ALERTED` → `HIDING` → `AMBUSH`. Ao entrar em emboscada, fica **agressivo** (`_aggressive`) para sempre. A partir daí, qualquer avistamento ou tiro leva a `CHASING` (persegue pela navegação, refazendo o caminho a cada 0.25 s) → (≤ 4 m com linha de visão) `ATTACKING` → pausa de 1.2 s em `CHASING` → novo bote. Se perde o jogador de vista e chega à última posição conhecida: `HUNTING` → (6 pontos sem achar) `INVESTIGATING`, ainda agressivo. `STAGGERED` ao levar tiro na perna; `DEAD`.
- **Esconderijo**: amostra pontos da malha de navegação a 4–10 m da última posição conhecida do jogador, descarta os visíveis a partir dos olhos dele e escolhe o mais próximo de si.
- **Caça**: amostra pontos em volta da última posição conhecida; descarta os já visitados (raio de 3 m) e prefere os fora da sua vista atual (atrás de obstáculos).
- **Olhar**: ao parar, escolhe pontos de superfícies ao redor (raio a partir do olho) e gira o corpo para encará-los.
- **Regiões**: a criatura identifica as pernas pelo nome da hitbox (prefixo `Leg`). Ao receber um tiro na perna, cambaleia e fica lenta; o sistema genérico de hitbox não conhece anatomia.
- **Ataque**: preparação (abaixa e encara), bote que corrige a direção (3 rad/s) para acompanhar o jogador; ao chegar a 1.4 m, aplica dano no `HealthComponent` do jogador e ansiedade.
- **Morte**: o `AnimationPlayer` é pausado e o próprio script anima o corpo. Em 0.3 s (começo rápido, fim lento), `Visuals` tomba para trás: gira 180° em torno do centro do olho (eixo lateral), recua 0.45 m e dá um pequeno pulo, até ficar de pernas para cima. Ao mesmo tempo, os ossos de cada perna (`LEG_CHAINS`: quadril → coxa → canela → pé) se dobram para o centro do corpo, via `Skeleton3D.set_bone_pose_rotation`. Em seguida, 1 s de espasmos: senoides por perna, com frequência e fase aleatórias e amplitude decrescente. Depois disso, o script para de mexer nos ossos.
- **Navegação**: o VaelKor só começa a agir quando o mapa de navegação está sincronizado e tem malha sob seus pés.

## Wrapper (terceira criatura)

```text
Wrapper (CharacterBody3D) — wrapper.gd
├── CollisionShape3D (cápsula 0.3 x 1.65)
├── EyePoint (Marker3D) — origem da visão
│   └── BreathAudio (AudioStreamPlayer3D, loop)
├── Visuals (wrapper.glb, girado 180°; filhos editáveis)
│   └── Armature/Skeleton3D
│       ├── HitReaction (SkeletonModifier3D) — WrapperHitReaction
│       ├── DeathPose (SkeletonModifier3D) — WrapperDeathPose
│       ├── HeadAttachment / HeadHitbox (dano x2, crítica, jorro de sangue)
│       ├── TorsoAttachment / TorsoHitbox (dano x1)
│       └── 4 x Leg*Hitbox (coxa e canela; dano x0.5)
├── NavigationAgent3D
├── HealthComponent (100)
└── DetectionArea (esfera 14 m, sem camada)
```

- Estados: `WANDERING` ↔ `PAUSED` → (vê ou ouve) `APPROACHING` → (≤ 1.7 m) `ATTACKING` → `APPROACHING`. `DOWNED` ao levar tiro na perna em `APPROACHING`; `DEAD`.
- **Porta como alvo** (`target_door`, opcional): em `WANDERING`, vai até ela e passa a `BATTERING`, com uma cabeçada a cada 3 s. Ver o jogador ou levar um tiro o tira de lá; ao desistir da busca, volta. Sem alvo, age como antes.
- O fim de `ATTACKING` e `DOWNED` vem do fim do clipe de animação.
- **Ritmo da caminhada**: o clipe foi animado para 0.4 m/s; `speed_scale` acompanha a velocidade real para os pés não deslizarem.
- **Reação a tiros** (`wrapper_hit_reaction.gd`): dobra os ossos da região atingida por cima da animação, no sentido do tiro, com torção e inclinação para um lado (dobrar só para trás quase não aparece de frente). O `wrapper.gd` acrescenta o empurrão e a parada de 0.45 s.
- **Recentralização**: nos clipes de caminhada e repouso o corpo fica 0.3 m atrás da origem; no do bote, não. `Visuals` é deslocado durante o bote, senão a criatura atravessaria a câmera.
- **Morte**: sem animação própria. O `wrapper.gd` tomba `Visuals` em torno dos pés, para longe do jogador, e avisa o `WrapperDeathPose` (`collapse` no início, `land` na batida). Este aponta cada osso para uma pose esparramada (`LIMP_POSE`): a cabeça bate no chão e quica, vêm os espasmos (até ~1.6 s depois da batida) e a cabeça tomba para o lado.
- Ossos com ponto no nome (`thigh.L`): um `bone_name` errado no `BoneAttachment3D` não gera erro, e a hitbox fica parada na origem.

## Fantasma da meia-noite (MidnightGhost)

- `scenes/anomalies/midnight_ghost/`. Máquina de estados: `ABSENT`, `WANDERING`, `PAUSED`, `CHASING`, `ATTACKING`, `RECOVERING`.
- **Aparição**: ligado a `GameClock.hour_changed` e `day_started`. À meia-noite, surge no `Marker3D` do grupo `ghost_spawn_points` mais longe da câmera. Se a cena carregar de madrugada, surge logo. Some quando o dia começa.
- **Percepção**: `DetectionArea` (20 m), ângulo de visão e raio até o jogador; `NoiseEmitter` pelo grupo `noise_listeners`. Ignora quem está na `HomeArea`.
- **Sem colisão com jogador e tiros**: camada 0 e nenhuma `Hitbox`. A máscara é só o cenário.
- **Portas**: ignora a colisão dos `OpenablePanel` (grupo `openable_panels`), mas eles ainda bloqueiam a visão. Vagando, sorteia destinos até achar um no andar do jogador.
- **Não entra em casa** porque a malha de navegação não inclui o apartamento. Ele vaga pelo mapa de navegação inteiro: malhas novas não devem cobrir o apartamento do protagonista.
- **Modelo provisório**: malhas simples com um material preto sem luz. Os braços giram no nó `Arms`.

## Prédio

- `building.tscn` empilha o lobby (andar 0) e quatro andares (1º ao 4º), a cada 3.9 m. A origem é a porta do protagonista, no 4º, com o corredor em -Z. Guarda o que muda entre andares: placa, apartamentos, bloqueio da escada no 4º e pontos de aparição do fantasma.
- `floor_corridor.tscn` é igual em todo andar: hall dos elevadores (6.1 x 2.2 m, teto a 3.7 m) e um braço de cada lado (1.65 m de largura, teto a 3.0 m), com as portas trancadas que se repetem, os vãos das portas dos vizinhos e uma instância de `floor_stairs.tscn`. No hall, quem fecha o lado sul é o apartamento de lá, com um revestimento branco por cima.
- **Luzes**: o Compatibility limita as luzes por objeto. Por isso hall e braços são objetos separados, e `max_lights_per_object` subiu de 8 para 24 (medido: até 22 luzes alcançam um trecho). Passando do limite, uma parede fica sem luz.
- **Materiais**: em `assets/materials/building/` e `assets/materials/floors/` (`hall_tiles`, `granilite`). As texturas de `assets/textures/building/` foram recortadas das fotos do prédio real, que ficam em `midia-do-predio-real/`, fora do Git e da importação do Godot.
- As portas, placas e apartamentos de cada andar são instanciados em `building.tscn`. Vão sem apartamento recebe `locked_door.tscn`.
- `floor_stairs.tscn` leva do seu andar ao de cima: sai do lado esquerdo dos elevadores, passa por trás deles e chega ao lado direito do andar seguinte. Os degraus são só visuais; a colisão são rampas com a superfície `stairs`.
- **Elevadores**: `elevator_door.tscn`, um `Interactable` com `PlayerThought`, sem script próprio.
- **Navegação**: uma malha escrita à mão em `building.tscn` cobre os quatro andares, as escadas e o piso do lobby, contornando a guarita, o sofá e os extintores. Mudar corredor ou escada exige ajustá-la.
- Os apartamentos 301 e 402 têm malha própria, ligada ao corredor por um `NavigationLink3D` na porta. O do protagonista e o 403 não têm: o fantasma não entra neles.
- As cenas `apartment_501.tscn` e `apartment_502.tscn` continuam no projeto, sem uso, desde a remoção do 5º andar.
- **Lobby**: `lobby.tscn` tem a mesma largura e a mesma posição de elevadores e escada do hall dos andares, e usa a própria instância de `floor_stairs.tscn` (primeiro lance com degraus de mármore). Sofá e extintores têm colisão.
- `sealed_apartment_front.tscn` fecha o lado sul do hall onde não há apartamento construído (101 e 201).
- **Novo andar**: instanciar o corredor 3.9 m acima ou abaixo, mover o bloqueio da escada e estender a malha.

## Apartamentos dos vizinhos

Cada apartamento é uma cena em `scenes/apartments/neighbor_apartments/`, sem script próprio.

- O 301 e o 501 usam a origem do apartamento do protagonista, a 3.9 m de altura dele. Mover um exige mover os outros.
- Nos demais, a origem é o meio da porta, com o interior em -Z.

## Coração (AnxietyAudio)

- Recebe o nível pelo sinal `anxiety_changed` e o segue aos poucos (0.5/s). O `AnxietyComponent` não o conhece.
- Dispara cada batida separadamente, no ritmo do nível atual, em vez de acelerar uma gravação. Ritmos e volumes são constantes no topo do script.

## Ruído (NoiseEmitter)

- Componente do jogador. Tiro (30 m) pelo sinal `weapon_fired`; corrida (9 m) pela velocidade do corpo. Andar é silencioso. Paredes não abafam.
- Quem escuta entra no grupo `noise_listeners` e implementa `hear_noise(noise_position)`. Só o Wrapper escuta por enquanto.

## Estática (StaticFeedback)

- A criatura chama `add_interference(0..1, pés, cabeça)` a cada quadro de física, se não houver obstáculo até o jogador. Vale a fonte mais forte; sem chamadas, o efeito some sozinho.
- O `StaticFeedback` multiplica a força pelo olhar: total até 12° do centro da visão, nenhuma a partir de 38°.
- Fica antes do `PsxScreen` (recebe a pixelização) e abaixo do HUD. Opacidade máxima de 30%, para a criatura e a mira continuarem visíveis.

## Jorro de sangue (BloodSpurt)

- `blood_spurt.tscn` (fatal): cinco pulsos, 0.32 s entre eles. `blood_hit.tscn` (acerto comum): cena herdada, um pulso, sem pedaços de carne nem poça.
- **No impacto**: nuvem (`Cloud`), som (nó `Sound`, ainda sem `stream` nas duas cenas), pedaços de carne e a saída do tiro (`exit_drops`), no sentido contrário ao do jato.
- **Jato**: gotas contínuas na direção -Z do nó, que segue a posição e a rotação da hitbox. Quanto mais o corpo gira desde o impacto, mais o jato é desviado para cima; senão ele ficaria escondido atrás do corpo. O ferimento não atravessa paredes.
- **Gotas** simuladas pelo script e desenhadas num `MultiMeshInstance3D`. Cada uma faz um raio por quadro de física e, ao atingir uma superfície, vira mancha (`QuadMesh` com textura). Manchas maiores em paredes soltam um filete que escorre. Corpos `CharacterBody3D` não recebem manchas.
- **Poça** (`pool_size`): cresce por 5 s no chão sob o ferimento, depois do último pulso.
- `amount_multiplier` multiplica gotas, pedaços, nuvem e a área da poça.
- **Recorte em quinas**: antes de criar a mancha ou a poça, raios verificam se há superfície sob uma grade de pontos. Se faltar apoio em algum, a malha é cortada na borda. O filete para onde a superfície termina. Só conta a camada 1; o que é só visual, como o batente, não serve de apoio.
- **Sem `Decal`**: o renderer Compatibility não suporta decals.
- No máximo 450 manchas, pedaços e poças na cena (lista estática); as mais antigas são removidas. O jorro se remove sozinho ao terminar; as manchas ficam.

## Crítico fatal

- `Hitbox.receive_hit()` devolve `true` num acerto crítico fatal. O `Firearm` emite `critical_kill`, repassado como `WeaponInventory.weapon_critical_kill` ao `CameraEffects` (avanço do FOV e tremor).

## Impacto de tiro (BulletImpact)

- O `Firearm` procura a superfície atingida com `SurfaceData.find()` e cria a cena em `SurfaceData.bullet_impact`. Sem superfície, ou com o campo vazio (concreto, pedra, cascalho), vale `bullet_impact.tscn`.
- Cada impacto tem clarão com luz (0.05 s), poeira, lascas, faíscas, som 3D e a marca. As variações são cenas herdadas que mudam cores, quantidades, sons e a textura da marca. Um efeito que não se aplica fica invisível na cena (ex.: faíscas na madeira).
- O som sai 0.06 s depois do disparo, que o encobriria.
- Depois de cerca de 2 s os efeitos são removidos e fica só a marca. No máximo 60 na cena (lista estática); as mais antigas são removidas.
- Num `AnimatableBody3D` (porta), a marca é filha do corpo e o acompanha. As manchas do `BloodSpurt` seguem a mesma regra.
- Poeira e lascas recebem a luz da cena. As cores são escuras de propósito: perto da lanterna, tons claros estouram e somem contra a parede.
- **Superfície nova**: criar uma cena herdada de `bullet_impact.tscn` e ligá-la no `SurfaceData`.

## Lanterna

```text
Flashlight (Node3D)
├── Arms — FirstPersonArms (mão esquerda com a lanterna; a lente acende com a luz)
├── LightPivot — segue o olhar com leve atraso
│   ├── CoreBeam (SpotLight3D, 16°, sombras) — núcleo concentrado
│   └── SpillBeam (SpotLight3D, 42°, sombras) — halo largo e fraco
├── BounceLight (OmniLight3D, top_level, sem sombras) — luz rebatida
└── ToggleAudio
```

- **Guardar e sacar**: `toggle_stowed()`. `is_stowed` é a escolha do jogador; `is_lowered` é a mão ocupada pela recarga. A lanterna só volta à tela sem nenhum dos dois. Um gesto em curso bloqueia o próximo F.
- **Instabilidade**: `set_instability(0..1)`, ligado a `anxiety_changed`. O mesmo ruído move os braços e o feixe, somado depois do atraso do olhar, que o suavizaria. O multiplicador da luz vale para os feixes, a luz rebatida e a lente.
- **Luz rebatida simulada**: o renderer Compatibility não tem iluminação global. A cada quadro, 9 raios (centro + anel a 60% do ângulo do halo) amostram a área do feixe. A `BounceLight` (alcance 9 m, atenuação 0.3) fica na frente da média ponderada dos pontos atingidos, recuada até 1.5 m em direção à lanterna, sem passar da metade da distância. O peso de cada amostra é a luz que chega (queda linear a partir de 2 m) vezes a luminância da superfície; a intensidade é a média dos pesos. A cor é o tom médio das superfícies atingidas, aplicado só parcialmente (30%) sobre a luz neutra. Posição, cor e intensidade são atualizadas de forma instantânea, a cada quadro: suavizá-las fazia a luz "viajar" pelo espaço ao trocar de alvo.
- **Cor da superfície**: estimada pelo `albedo_color` do material do colisor (CSG ou primeira `MeshInstance3D` filha), com cache por colisor. Texturas são ignoradas; sem material, usa um cinza neutro.
- **Escurecimento perto de superfícies**: abaixo de 3 m, a intensidade dos feixes cai com o quadrado da distância (mínimo de 8%), compensando o aumento natural da luz.
- Os modelos da pistola não projetam sombra, para que a luz ao lado da arma não gere sombras grandes dela no cenário.

## Comunicação entre componentes

| Origem | Sinal | Destino |
|---|---|---|
| `ItemInventory` | `item_added`, `ammo_added` | `PickupAudio.play` (o do `ItemInventory` e o do `WeaponInventory`) |
| `ItemInventory` | `contents_changed` | `WeaponInventory` (munição de cada arma) |
| `Firearm` | `reserve_spent(amount)` | `WeaponInventory` (tira da grade) |
| `WeaponInventory` | `pickup_received` | `WeaponInventory/PickupAudio.play` |
| `InteractionRay` | `target_changed(target)` | `HUD` |
| `Interactable` | `interacted(interactor)` | Script do objeto |
| `Interactable` | `interacted(interactor)` | `PlayerThought` (chama `Subtitles.say`) |
| `Firearm` | `fired`, `aim_changed` | `WeaponInventory` (repassa como `weapon_fired`, `weapon_aim_changed`) |
| `WeaponInventory` | `weapon_fired(view_kick, view_shake)` | `CameraEffects.add_recoil` |
| `WeaponInventory` | `weapon_fired` | `NoiseEmitter.emit_gunshot` (unbinds=2) |
| `WeaponInventory` | `weapon_aim_changed(is_aiming, aim_fov)` | `CameraEffects.set_zoom`, `PlayerController.set_aiming` (unbinds=1) |
| `WeaponInventory` | `weapon_changed(weapon)` | `HUD` (troca as conexões abaixo para a nova arma) |
| `Firearm` (equipada) | `ammo_changed`, `reload_started`, `aim_changed` | `HUD` |
| `Firearm` | `target_hit(collider, position, normal, damage)` | Ainda sem receptor |
| `AnxietyComponent` | `anxiety_changed(level)` | `WeaponInventory.set_aim_instability`, `HUD` |
| `AnxietyComponent` | `anxiety_changed(level)` | `Flashlight.set_instability` |
| `HungerComponent` | `weakness_changed(weakness)` | `HealthComponent.set_weakness` |
| `WatchedComponent` | `watched_changed(is_watched)` | `WatchedFeedback.set_watched` |
| `HealthComponent` | `died` | Criatura dona (ex.: `Vael._die`); no jogador, `PlayerController.die` (provisório) |
| `HealthComponent` (jogador) | `damaged(amount, direction)` | `CameraEffects.add_hit` (impacto conforme o dano e a direção) |
| `Hitbox` | `hit_received(...)` | Criatura dona (ex.: `Vael._on_hit_received`) |

- O HUD lê `current_spread_degrees` da arma equipada e o FOV da câmera a cada quadro (valores contínuos) para desenhar o `SpreadReticle` no tamanho angular exato.
- As conexões do jogador ficam em `player.tscn`. O HUD recebe referências por `@export`, atribuídas na cena que instancia jogador e HUD. Sem referência, o elemento correspondente fica oculto.
- As armas não conhecem a ansiedade: recebe apenas uma "instabilidade" de 0 a 1.
- `AnxietyZone` não tem camada de colisão (só máscara), para não bloquear raios de interação ou de tiro.

## Legendas do protagonista (PlayerThought e Subtitles)

- `PlayerThought` guarda as frases (`lines`) e fica ao lado do `Interactable`, no mesmo objeto. Ao ser utilizado, acha a legenda do jogador com `Subtitles.find_on(interactor)` e chama `say(lines, self)`.
- `Subtitles` exibe as frases em sequência. O tempo de cada uma depende do tamanho (`minimum_duration`, `seconds_per_character`) e para durante a pausa. O fundo (preto, 50%) é o estilo `normal` do Label e acompanha o tamanho do texto, até `max_text_width`.
- Usar o mesmo objeto durante a fala passa para a próxima frase; usar outro objeto com fala substitui a atual.
- **Objeto que só se observa**: um `StaticBody3D` com `CollisionShape3D`, `Interactable` e `PlayerThought`, sem script próprio. **Objeto que já faz algo** (item, porta): basta adicionar o `PlayerThought`. Exemplos em `test_map.tscn`, em `MovementRoom` (`Examinable` e `FirstAidKit`).

## Fonte e tema

- `ui/game_theme.tres` é o tema do projeto (`gui/theme/custom`): toda interface usa a Gravewire sem configurar nada na cena.
- A fonte é desenhada numa grade de 11 px: usar só tamanhos 22, 33, 44...

## Inventário (InventoryScreen)

- Fica em `player.tscn`, então funciona em qualquer cena com o jogador. Mostra o conteúdo do `ItemInventory` e pede a ele as mudanças; não guarda itens.
- **Modos**: navegar, janela de opções (`ItemMenu`), organizar e escolher a arma que recebe a munição. A tela sabe só qual item está na mão e onde ficaram os da área de apoio.
- `InventoryGrid` desenha os quadradinhos e converte posições. `DashedArea` é cada área tracejada.
- O cursor é liberado ao abrir e, se estava capturado, volta a ser capturado ao fechar.
- Abrir pausa a árvore (`get_tree().paused`). **Timers de gameplay devem usar `create_timer(tempo, false)`**, ou continuam correndo durante a pausa (como fazia a recarga do `Firearm`).
- `ItemSlot` desenha o modelo num `SubViewport` próprio, com metade da resolução do espaço, e o ajusta à proporção do item. Girar o item gira a câmera do ícone. Só o selecionado é redesenhado a cada quadro. Não conhece armas nem itens.
- **Ícones**: `icon_model` e `icon_angle_degrees` no `ItemData`. O da pistola é `pistol_icon.tscn`, o modelo em primeira pessoa com os braços ocultos.
- **Sons**: ficam em `assets/audio/sfx/ui/`. Os do menu são exportados pelo `InventoryScreen` e tocam no nó `Audio`, que funciona com o jogo pausado. Os de pegar tocam no jogador, porque o item some ao ser pego.
- `HeartMonitor` recebe só a fração de vida (`set_health_ratio`) e escolhe cor, ritmo e altura do traçado.
- Trocar o retrato: substituir `assets/textures/ui/protagonist_portrait.png` (proporção 4:5).

## Autoloads

- `GameClock` (`scripts/systems/time/game_clock.gd`): dia e hora. É global porque o tempo vale para o prédio inteiro e continua entre cenas.
- `_mcp_game_helper`: pertence ao plugin de editor `addons/godot_ai`.

## Configuração do projeto

- Renderer: **Compatibility** (`gl_compatibility`).
- Física 3D: Jolt Physics.
- Camadas de física 3D (definidas nas cenas, ainda sem nome em `project.godot`):

  | Camada | Bit | Quem está nela |
  |---|---|---|
  | 1 `world` | 1 | Cenário, objetos interativos, hitboxes (padrão do Godot) |
  | 2 `player` | 2 | Corpo do jogador |
  | 3 `creatures` | 4 | Corpos das criaturas vivas |

  - Jogador: camada 2, máscara 1 + 3 (`5`). Criaturas: camada 3, máscara 1 + 2 + 3 (`7`). Cadáver: sem camada, máscara 1.
  - Áreas que procuram o jogador (`DetectionArea`, `AnxietyZone` na cena de teste) usam máscara 2. Uma nova área desse tipo precisa da máscara 2, ou não vai detectar o jogador.
  - Consultas de raio por código usam a máscara padrão (todas as camadas), exceto os projéteis do `Firearm`, que ignoram `creatures`.
- Ações: `move_forward`, `move_back`, `move_left`, `move_right`, `run`, `interact`, `fire`, `aim`, `reload`, `flashlight`, `weapon_slot_1`, `weapon_slot_2`, `weapon_slot_3`, `weapon_next`, `weapon_previous`, `inventory`. `ui_cancel` (padrão) libera o cursor ou fecha o inventário.

## Apartamento do protagonista (blockout)

- `scenes/apartments/player_apartment/player_apartment.tscn`: móveis, luzes, cama e porta de entrada. Paredes, pisos, teto e sacadas ficam em `scenes/apartments/apartment_shell.tscn`, usada também pelo 301 e pelo 501, que têm a mesma planta. Não contém jogador.
- Escala: 1 pixel da planta provisória = 1 cm. Pé-direito de 3.2 m, como nos apartamentos dos vizinhos. A laje da `apartment_shell` vai até 3.8 m, para não abrir um vão entre os andares na fachada; vãos de 2.1 m de altura.
- `Walls` é um `CSGCombiner3D`: paredes inteiras, com os vãos recortados por caixas de subtração (`*Opening`). Mover uma porta é mover a caixa do vão. Os recortes devem ficar depois das paredes na árvore.
- Os pisos ficam fora do combinador, uma caixa por cômodo, para que cada um mantenha seu material e o som dos passos.

## Portas, armários e gavetas (OpenablePanel)

```text
Panel (AnimatableBody3D, camada do cenário) — openable_panel.gd; origem na dobradiça
├── CollisionShape3D (uma ou mais caixas), malhas
├── Interactable
└── itens (só em gavetas, para acompanhá-las)
```

- `Interactable.interacted` alterna entre aberto e fechado. O painel gira (`open_angle_degrees`), desliza (`open_offset`), ou os dois. A pose na cena é a fechada.
- **Quem está no caminho**: nos primeiros 0.5 s após o uso (`PASS_THROUGH_TIME`), o painel atravessa o jogador e as criaturas, com a colisão entre eles desligada. Depois fica sólido: quem ainda estiver dentro é afastado pela física, e o painel espera o caminho livre para terminar. É o padrão do projeto para tudo que abre.
- **Porta** (`door.tscn`): origem no centro do vão, no chão. Abre para -Z, que deve apontar para dentro do cômodo. `entrance_door.tscn` herda dela, com madeira escura almofadada, para as entradas dos apartamentos. O batente (`Trim`) é só visual.
- **Móveis** (`furniture/`): origem no centro, no chão, com a frente em -Z. O corpo da geladeira e do gaveteiro é um `StaticBody3D` com malha do pacote e colisão em caixas, com prateleiras; o do armário ainda é CSG. As partes móveis são `OpenablePanel`. As cenas são vazias: quem monta o ambiente coloca os itens.
  - Geladeira e armário: os itens são filhos do móvel, sobre as prateleiras.
  - Gaveteiro: os itens são filhos da gaveta (`TopDrawer`, `MiddleDrawer`, `BottomDrawer`), com "filhos editáveis" ativado na instância.
- Os itens são os mesmos coletáveis do resto do jogo. Fechado, o painel barra o raio de interação; não há regra própria para itens guardados.
- O estado (`is_open`, itens pegos) é local: ainda não persiste entre cenas.

## Modelos dos pacotes de interior e alimentos

- Cada pacote é um único FBX com todos os objetos. Só as peças usadas foram extraídas, cada uma num `ArrayMesh` (`.res`), já em escala real (as originais são cerca de 20% maiores), com a origem no centro da base.
- Móveis têm a frente em -Z, como os que abrem. Alimentos, quadros e livros têm a frente em +Z, a do ícone do inventário.
- Um material `.tres` por textura, com filtro nearest e recorte de transparência só onde a textura precisa.
- Móveis parados são `StaticBody3D` com uma caixa de colisão e o metadado `surface`. Objetos pequenos e presos à parede são só `MeshInstance3D`.

## Olho mágico (Peephole)

- `scenes/interactables/door/peephole.tscn`: filho do painel da porta, com a origem no meio da espessura. -Z é o lado de quem espia; `OuterPoint` marca a câmera, do outro lado. Só a porta de entrada do protagonista tem um.
- A imagem vem de um `SubViewport`, desenhado apenas durante o uso e exibido em tela cheia por `peephole.gdshader` (lente grande-angular). `half_fov_degrees` do shader deve ser metade do `fov` da câmera.
- A câmera do jogador continua sendo a principal, para não afetar quem usa `get_camera_3d()` (fantasma, estática) nem o som.
- Durante o uso, o `_physics_process` do jogador fica desligado, e a entrada é consumida em `_input`. Uma pausa (inventário, desmaio) encerra a espiada.

## Mapa de testes (test_map)

- Um corredor com oito ambientes, cada um atrás de uma porta: VaelKor, Vael, movimento e interação, The Wrapper, estande de tiro (com a zona de ansiedade), passos, lanterna e jorro de sangue.
- Cada ambiente é um nó com a origem na entrada e o interior em -Z; os do lado sul estão girados 180°.
- VaelKor e Wrapper têm cada um a sua malha de navegação (`Geometry` é o `NavigationRegion3D`). Ficam em pontas opostas porque sorteiam pontos no mapa de navegação inteiro: se fossem vizinhos, escolheriam pontos na sala do outro.
- A luz ambiente é quase nula, para a sala da lanterna ficar escura. Os outros ambientes têm lâmpadas com sombra, que impede a luz de atravessar paredes.
- O que está em desenvolvimento fica em cena própria (`door_test`, `player_apartment_test`).

## Passos e superfícies

- `Footsteps` toca um passo a cada 1.5 m andados no chão. Um raio sob os pés encontra o colisor, e `SurfaceData.find()` devolve a superfície.
- A superfície é o metadado `surface`, um `SurfaceData`. Vale primeiro o do colisor (exceções, como a escada) e depois o do material dele. Sem nenhum dos dois, vale `default_surface`.
- **Chão novo**: basta usar um material de `assets/materials/floors/`. Para um material próprio, adicionar nele o metadado `surface`.
- **Limitação**: em malhas com vários materiais, vale o primeiro. Nesse caso, separar o chão ou pôr o metadado no colisor.
- `Footsteps` cuida só do som. O ruído ouvido pelas criaturas continua no `NoiseEmitter` e não depende da superfície.

## Noite de trabalho (night_test)

`scenes/test/night_test.tscn` junta prédio, jogador, morador e turno. Os mapas de teste antigos não a usam.

- **NightShift** (`scripts/systems/night_shift/`): relógio da 0h às 6h. Emite `shift_started`, `time_advanced` e `shift_ended`. Não conhece quem reage.
- **NightEvents**: lê o `NightData` (`resources/nights/`) e dispara as voltas do morador, a falha da câmera e o surgimento do Wrapper. Para o `GameClock` à meia-noite enquanto a cena existe; ele só escurece as janelas.
- **GuardBooth** (`scenes/building/guard_booth/`): instanciada no lobby por `building.tscn`, que também liga câmeras, porta e luz a ela. Entrega as câmeras ao tablet, diz quem está na guarita e envia comandos à porta e à luz.
- **CameraTablet** (`ui/camera_monitor/`): camada de tela cheia, filha da guarita. Cria um botão por câmera. Um `SubViewport` de 480 x 270 renderiza a câmera escolhida, a cada 0.12 s, e só com o tablet erguido. Usa `_input`, porque Espaço e Esc também são teclas da interface.
- **PlayerController.set_controls_enabled()**: o tablet desliga movimento, visão, interação e inventário. Armas e lanterna já param com o cursor livre.
- **BoothPower**: reserva única de energia. Cada controle ligado registra seu consumo. `depleted` desliga tudo.
- **SecurityCamera** (`scenes/security_cameras/`): percebe corpos da camada das criaturas (moradores inclusive) numa caixa. Emite `motion_changed` e `working_changed`. Com defeito, nunca informa movimento.
- **CameraWiringBox**: conserto de uma câmera, separado dela para poder ficar em outro ponto da parede. Confere a cada quadro se a tecla continua apertada e se o jogador olha para a caixa.
- **ApartmentDoor**: porta trancada com resistência. Só a 103 é assim. Atrás dela há um vão escuro, não um apartamento.
- **RemoteLight**: liga e desliga uma luz existente. A do braço oeste do 1º andar começa apagada em qualquer cena com o prédio.
- **Resident** (`scenes/residents/`): boneco provisório de caixas, com rota por `Marker3D`. Em casa, fica invisível e sem camada de colisão.
- **StreetView**: cenário atrás da porta de vidro do lobby.
