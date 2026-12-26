# Registro de desenvolvimento

## 2026-12-21 — Fase 1: Fundação

### Concluído
- Protótipo anterior (labirinto gerado por código, fora da arquitetura do `CLAUDE.md`) removido.
- Renderer alterado para Compatibility.
- Ações de entrada configuradas: movimento, corrida e interação.
- `PlayerController`: movimentação em primeira pessoa com aceleração, corrida e câmera por mouse.
- Contrato de interação: `Interactable` + `InteractionRay`.
- HUD com mira e indicação de interação.
- Cena de teste `scenes/test/foundation_test.tscn`, com paredes, rampa, plataforma e dois objetos interativos de teste.

### Decisões
- **Interação por componente filho**: um nó `Interactable` filho do colisor, em vez de herança ou grupos. Assim qualquer corpo (porta, gaveta, item) se torna interativo sem mudar sua classe base, e o comportamento fica no próprio objeto, via sinal.
- **HUD desacoplado**: recebe o `InteractionRay` por `@export` e só reage ao sinal `target_changed`.
- **Ações de entrada por `keycode`** (tecla lógica), e não por tecla física.

### Problemas conhecidos
- A troca de renderer só tem efeito depois de reiniciar o editor Godot.
- O texto do HUD usa a dica fixa `[E]`. Se a tecla de interação for remapeada, o texto não acompanha.

## 2026-12-21 — Mudança na ordem do roadmap

### Decisão
- As mecânicas de jogo vêm primeiro. Mapas (incluindo a casa) e estética PSX ficam para depois que as mecânicas estiverem prontas.
- Até lá, as mecânicas são validadas em cenas de teste com geometria simples (`scenes/test/`), sem trabalho visual.
- A Fase 2 do `CLAUDE.md` (primeiro ambiente) está adiada. A próxima etapa é a Fase 3 (sistemas de combate).

### Próximas tarefas (Fase 3 — Sistemas de combate)
- Componente de vida (`HealthComponent`).
- Pistola: disparo, cadência, munição e recarga.
- Hitboxes e dano localizado.

## 2026-12-21 — Pistola e ansiedade

### Concluído
- `WeaponData` (Resource) + `pistol.tres`: dados da arma separados do comportamento.
- Pistola: disparo hitscan, cadência, pente e reserva, recarga com sons sincronizados, ferrolho que trava aberto sem munição, clique seco, marcas de impacto.
- Mira de ferro (botão direito): alça de mira com dois postes e massa de mira com pontos brancos; zoom de FOV; dispersão menor; velocidade e sensibilidade reduzidas.
- Peso do tiro: coice visual do modelo, coice e tremor da câmera (`CameraEffects`), clarão no cano, estampido.
- Balanço da arma com o mouse e com o passo.
- `AnxietyComponent` e `AnxietyZone`. Ansiedade gera tremor na arma.
- HUD: munição, ocultação do ponto central ao mirar, barra provisória de ansiedade.
- Cena de teste `scenes/test/weapon_anxiety_test.tscn`.

### Decisões
- **Tiro a partir dos olhos, na direção do `SwayPivot`**: o pivô gira em torno dos olhos, então o que o jogador vê (tremor, atraso, mira de ferro) é exatamente para onde o tiro vai.
- **Coice em duas camadas**: o coice do modelo é só visual. O coice da câmera muda de fato a mira e volta sozinho. A câmera reage por sinal (`fired`), sem a arma conhecer a câmera.
- **Instabilidade genérica na arma**: `set_aim_instability(0..1)`. A arma não conhece a ansiedade.
- **Sons provisórios gerados por síntese** (script fora do projeto). Devem ser substituídos por sons definitivos.
- **Reserva de munição na arma**, temporariamente, até existir inventário.

### Problemas conhecidos
- A arma atravessa paredes quando o jogador encosta nelas (o modelo é renderizado no mundo). Solução futura: renderizar a arma em camada própria ou recolhê-la perto de paredes.
- Não há animação de recarga com o carregador: apenas uma pose da arma abaixada com sons.
- `target_hit` ainda não tem receptor (falta vida e dano localizado).
- A dica `[E]` no HUD é fixa.

### Próximas tarefas
- Ajuste fino da sensação da arma após testes do usuário.
- `HealthComponent` e dano localizado (hitboxes), consumindo `target_hit`.

## 2026-12-21 — Área de disparo

### Concluído
- O ponto central foi trocado por um círculo (`SpreadReticle`) que representa a área real de disparo.
- Os tiros caem em um ponto aleatório, distribuído de forma uniforme, dentro da área.
- A área cresce com o movimento (proporcional à velocidade) e com a ansiedade. Mirando, a base é menor e as penalidades caem para 40%.
- `WeaponData`: `movement_spread_degrees`, `instability_spread_degrees` e `aim_penalty_multiplier`. A base sem mirar passou de 2.5° para 1.5°.

### Decisões
- **Sem mirar, o centro da área é o centro da tela**, e não para onde o modelo aponta: o círculo mostrado sempre corresponde aos tiros possíveis. Mirando, o centro passa a ser a mira de ferro (que treme com a ansiedade).
- **Círculo escondido durante a mira**, para não cobrir a mira de ferro. Fácil de reverter se for preferível exibi-lo.
- O ponto central simples continua existindo apenas quando não há arma.

## 2026-12-21 — Lanterna

### Concluído
- `Flashlight` (`scenes/equipment/flashlight/`): feixe em duas camadas (núcleo + halo), luz rebatida simulada com cor da superfície, compensação de intensidade perto de superfícies, atraso ao seguir o olhar, clique de liga/desliga.
- `DarkAdaptation`: adaptação dos olhos ao escuro como efeito de tela (ganho, perda de cor e tom azulado).
- Pistola: materiais menos metálicos e modelos sem sombra projetada.
- Cena de teste `scenes/test/flashlight_test.tscn`.

### Decisões
- **Objetivo**: evitar o padrão "tudo preto fora do cone". O ambiente responde à lanterna (luz rebatida) e aos olhos (adaptação).
- **Luz rebatida falsa, com uma única OmniLight sem sombras**: barata e compatível com o renderer Compatibility. A luz fica afastada da superfície, porque colada nela criava um ponto quente estourado (verificado em teste).
- **Queda linear da luz rebatida**: ajuste perceptivo; a queda quadrática a tornava invisível a mais de 4 m.
- **Compensação perto de superfícies com o quadrado da distância**: a compensação linear não evitava o estouro a 2 m (verificado em teste).
- **Adaptação por shader de tela**: a exposição da câmera não funciona no Compatibility (verificado em teste). Ela fica num componente próprio, e não na `CameraEffects`, porque é um efeito de tela e não de câmera.
- **Lanterna na mão esquerda**, sem modelo. Luz deslocada dos olhos para que as sombras deem profundidade.

### Problemas conhecidos
- A luz rebatida não tem sombras: pode vazar por paredes finas se o ponto atingido estiver perto de uma.
- A cor da superfície ignora texturas (usa apenas `albedo_color`).
- A adaptação amplifica a imagem já processada; tons muito escuros podem apresentar faixas (banding).
- Sem bateria (não definida no `CLAUDE.md`).
- A arma fica escura em ambientes sem luz de frente para ela.

## 2026-12-21 — Correções: linhas nas paredes e captura do cursor

### Linhas pretas em paredes distantes
- **Causa**: *shadow acne* do halo da lanterna (`SpillBeam`). Com a luz em ângulo rasante, cada texel do mapa de sombra cobre um trecho grande da parede, que passa a sombrear a si mesma em faixas. O ângulo largo do halo (42°) e o desfoque alto (`shadow_blur = 3.0`) agravavam o problema.
- **Correção**: `shadow_bias` de 0.03 para 0.08, `shadow_normal_bias` de 2.5 para 3.0 e `shadow_blur` de 3.0 para 1.0. Verificado em teste: as faixas sumiram.
- **Regra para futuras luzes**: quanto maior o desfoque da sombra, maior precisa ser o bias.

### Captura do cursor
- O `PlayerController` não captura mais o cursor ao iniciar, só após um clique na janela.
- Ao perder o foco, o cursor é liberado explicitamente, o que impede o Godot de recapturá-lo sozinho.

### Linhas diagonais em superfícies distantes (feixe central)
- **Sintoma**: faixas diagonais a cerca de 14 m, em superfícies de frente para a luz, dentro do círculo do feixe central.
- **Causa**: o atlas de sombras de luzes spot e omni usava profundidade de 16 bits (padrão do Godot). Com alcance de 25 m, a precisão não basta para separar a superfície da própria sombra.
- **Correção**: `rendering/lights_and_shadows/positional_shadow/atlas_16_bits = false` (32 bits). Além disso, no `CoreBeam`, `shadow_bias` de 0.03 para 0.06 e `shadow_blur` de 1.5 para 1.0. Verificado em teste na mesma situação: as faixas sumiram.

### Transição da luz rebatida ao trocar de alvo
- **Sintoma**: ao apontar de uma parede distante para um pilar próximo, a luz atravessava o espaço até o novo alvo.
- **Causa**: a posição, a cor e a intensidade da `BounceLight` eram suavizadas (`lerp`) ao longo de cerca de 0.1 s.
- **Correção**: as três passaram a ser atualizadas de forma instantânea, a cada quadro. O único atraso que restou é o do feixe acompanhando o olhar (`FOLLOW_SPEED`), que simula a mão.

### Luz rebatida amostrando a área do feixe
- **Sintoma**: a luz rebatida parecia um objeto, iluminando uma face de cada vez.
- **Causa**: ela era calculada por um único raio e ficava a 1 m da face atingida, com alcance curto.
- **Correção**: 9 raios amostram a área do feixe. A luz fica na frente da média ponderada dos pontos, recuada até 1.5 m em direção à lanterna, com alcance de 9 m e atenuação de 0.3.
- **Cor**: a tonalidade das superfícies é aplicada só em 30% (`BOUNCE_COLOR_STRENGTH`); com a cor pura, o ambiente ficava tingido demais.

## 2026-12-21 — Vida, dano localizado e primeira criatura (Vael)

### Concluído
- Assets de criaturas reorganizados em `assets/models/characters/` (`vael/`, `vilewing/`, `straw_reaper/`), com nomes em snake_case. Os FBX duplicados ficam em `source/` com `.gdignore` (usamos os GLB).
- `HealthComponent` e `Hitbox` (dano localizado com multiplicador e morte instantânea).
- A pistola passa a detectar hitboxes e repassa o dano. Criaturas não recebem marca de impacto.
- Vael: repouso no chão, visão em cone, decolagem, esquiva evasiva, ansiedade pelo olhar, morte só pela íris, pouso após perder o jogador.
- Cena de teste `scenes/test/vael_test.tscn`.
- Aviso de sombreamento corrigido em `flashlight.gd` (`basis` → `beam_basis`).

### Decisões
- **Vael primeiro** (decisão do usuário), mesmo sem animações de ataque, dano e morte: reação e morte feitas por código.
- **Escala 0.6** (olho com cerca de 1.1 m): no tamanho original (1.84 m), ele não passaria por portas.
- **Íris localizada pelas coordenadas de textura** dos vértices, com o modelo na pose de repouso. A `IrisHitbox` acompanha o osso `Bone.011`, porque as animações movem a íris.
- **"Manter no campo de visão"** foi interpretado como: o Vael tem linha de visão até o jogador.
- **Jogador identificado pelo `AnxietyComponent`**, como na `AnxietyZone`, sem grupos nem referências globais.

### Verificado em teste
- Carrega sem erros, decola ao ver o jogador, encara-o, abre e fecha o olho, esquiva lateralmente e mantém distância. A ansiedade sobe enquanto ele vê o jogador.
- Bug corrigido: o modo de movimento "flutuante" do `CharacterBody3D` nunca detecta o chão (o pouso não terminaria). Trocado para o modo normal.

### Pendente de teste (exige o cursor capturado)
- Tiro na íris (morte) e na pele (empurrão e piscar). Pouso após 8 s sem ver o jogador.

### Problemas conhecidos
- Com o olho fechado (piscando), a íris continua atingível.
- Com esquivas sucessivas, ele pode contornar o jogador e ficar atrás dele.
- O FBX do espantalho referencia texturas de outro modelo do autor (inexistentes) e uma textura fora da pasta `texture/`; isso gera avisos na importação.

## 2026-12-21 — Jorro de sangue

### Concluído
- `BloodSpurt` (`scenes/effects/blood/`): jorro em três pulsos, com névoa e gotas balísticas que deixam manchas nas superfícies atingidas.
- `Hitbox.lethal_hit_effect`: efeito disparado quando o acerto na região mata. A `IrisHitbox` do Vael usa o jorro.
- Texturas `assets/textures/effects/blood_splat_1..4.png`, geradas por script Python (contornos irregulares com gotas satélites).
- Cena de teste `scenes/test/blood_spurt_test.tscn` (câmera fixa, sem entrada do jogador).

### Decisões
- **Manchas em quadrados com textura**, e não em `Decal`: o renderer Compatibility não suporta decals.
- **Gotas simuladas pelo script**, e não por partículas com colisão: só assim cada impacto pode gerar uma mancha no ponto e na orientação certos.
- **O efeito é responsabilidade da hitbox**, que sabe se o acerto foi fatal; a criatura não precisa conhecê-lo, e o efeito serve para qualquer ponto vital.

### Verificado em teste
- Jorros contra a parede, em diagonal e para o alto: manchas no chão e nas duas paredes, sem erros. A névoa precisou de partículas redondas e escuras (antes eram quadrados rosados).

### Pendente de teste
- Disparo pelo tiro fatal na íris do Vael (exige o cursor capturado).

### Problemas conhecidos
- Manchas perto de quinas podem ultrapassar a borda da superfície (o quadrado não é recortado).

## 2026-12-21 — Aviso de "sendo observado"

### Concluído
- `WatchedComponent` (`scripts/components/perception/`): estado de ser observado, com suporte a vários observadores.
- `WatchedFeedback` (no jogador): bordas vermelhas pulsantes com granulado e um som contínuo em loop, com entrada e saída suaves. A pulsação da tela é sincronizada com o coração do áudio.
- O Vael avisa o componente ao ganhar ou perder linha de visão e ao morrer.
- Som provisório `assets/audio/sfx/creatures/watched_loop.wav`, gerado por síntese, com loop sem emenda (componentes periódicos + crossfade). O loop está configurado na importação.

### Decisões
- **Componente separado da ansiedade**: a ansiedade é o estado psicológico; "ser observado" é um fato do mundo que os efeitos comunicam. O `CLAUDE.md` pede que efeitos reajam a estados por sinais, sem que a fonte os controle.
- **Efeito no jogador, e não na criatura**: qualquer criatura futura que observe o jogador ativa o mesmo aviso só chamando `set_watcher`.

### Verificado em teste
- Ao ser visto pelo Vael, as bordas ficam vermelhas e o som toca em loop, sem erros. O alcance das bordas foi reduzido depois do primeiro teste (cobria quase metade da tela).

### Pendente de teste
- A saída suave do efeito ao se esconder atrás de um pilar.

## 2026-12-21 — VaelKor (caçador furtivo) e vida provisória do jogador

### Concluído
- `VaelKor` (`scenes/enemies/vael_kor/`): investiga olhando ao redor, esconde-se ao ver o jogador, embosca com bote, caça vasculhando lugares atrás de obstáculos, aviso de "sendo observado" e ansiedade, morte pela íris (jorro de sangue), cambaleio e lentidão com tiro na perna.
- Hitboxes presas aos ossos com `BoneAttachment3D`: íris, pele e duas por perna.
- Jogador: `HealthComponent` (100). Dano → tranco de câmera, pela conexão de sinal com `add_recoil` e argumentos fixos. Morte → `PlayerController.die()`, que reinicia a cena (provisório, como pedido: "da maneira mais simples possível").
- Cena de teste `scenes/test/vael_kor_test.tscn`, com malha de navegação gerada ao iniciar.

### Decisões
- Comportamento definido pelo usuário: esconder-se ao ver o jogador, atacar quando ele se aproxima, sair à caça depois de um tempo e vasculhar atrás de obstáculos.
- **Arquivo com olho duplicado**: o `vael_kor.glb` traz uma cópia do olho sozinho (`Armature`), sobreposta à do VaelKor. A cópia fica oculta. A animação "blinking" só move a cópia, por isso não é usada.
- **Mesma escala do Vael (0.6)**: cerca de 1.5 m de altura.
- **Malha de navegação gerada em tempo de execução, só nas cenas de teste**: a ferramenta do editor não aceita CSG. A geração lê a geometria visual dos CSG e emite um aviso de desempenho, aceitável em teste.
- Raio do agente e altura de subida em múltiplos da resolução da malha (0.25 m), para evitar avisos de precisão.

### Verificado em teste
- Sem erros. Anda pelo ambiente, vê o jogador e se esconde atrás de uma caixa. Ao ser abordado, dá o bote e recua para outro esconderijo. O aviso vermelho acompanha a linha de visão.
- Corrigido: a consulta à navegação antes da primeira sincronização do mapa gerava erro.

### Pendente de teste
- Tiro na íris e nas pernas (exige o cursor capturado). Posição das hitboxes das pernas durante a animação de andar. Morte do jogador após três botes.

## 2026-12-21 — VaelKor: ataque implacável e íris maior

### Problemas relatados
- **"Não ataca"**: na emboscada, ele só atacava com o jogador a ≤ 4 m e na linha de visão. De mais longe, apenas observava. Depois do bote, voltava a se esconder.
- **"Imortal"**: a hitbox da íris tinha cerca de 10 cm de raio, menor que a íris visível. Num teste com a dispersão real da pistola a 7 m, só cerca de 10% dos tiros mirados na íris a acertavam. Ao fugir para se esconder, ele também vira a íris para longe do jogador. O caminho de dano (pistola → hitbox → morte → sangue) foi verificado por código e funciona.

### Mudanças
- Pedido do usuário: esconde-se só na primeira vez e, a partir da próxima, ataca sem dó. Novo estado `CHASING` e marca `_aggressive`, ativada ao entrar em emboscada.
- O bote corrige a direção durante o avanço, para não errar se o jogador der um passo para o lado.
- Pausa de 1.2 s entre botes. Com 0.5 s, matava o jogador em menos de 3 s de contato.
- Raio da hitbox da íris: 0.105 → 0.16, igual à íris visível.

### Verificado em teste
- Por simulação, com registro de estados: primeiro avistamento → alerta → esconderijo → emboscada; segundo avistamento → perseguição → botes seguidos, com dano a cada ~1.6 s.

## 2026-12-21 — VaelKor: morte de aranha

- Pedido do usuário: ao morrer, virar de pernas para cima como uma aranha e ter espasmos nas pernas por 1 s antes de parar.
- Feito por código (o modelo não tem animação de morte): virada de 0.5 s em torno do centro do olho, com pulo; pernas recolhidas pelos ossos; espasmos que somem em 1 s.
- **Problema encontrado**: a constante `Array[PackedStringArray]` criada a partir de listas literais chegava vazia ao script, e as pernas não se moviam. Uma consulta de teste que a acessava derrubou o jogo (signal 11, no `godot.log` do app_userdata). Trocada por `Array[Array]`, e `PackedFloat32Array` por `Array[float]`. **Evitar constantes tipadas com arrays empacotados.**
- **Verificado em teste**: 16 ossos animados. As pontas das pernas se recolhem para o centro (distância ao eixo do corpo de 0.94 → 0.32–0.55). Nas capturas, ele aparece de pernas para cima com as pernas sobre a barriga, tremendo e depois imóvel. O jogo não cai depois da morte.
- Ajuste pedido pelo usuário: a virada de lado parecia artificial. Agora ele tomba para trás, cedendo ao impacto (recua 0.45 m), e a virada levou de 0.5 s para 0.3 s, começando rápida.

## 2026-12-21 — Cadáveres sem colisão

- Pedido do usuário: ao morrer, o inimigo perde a colisão e desativa todos os gatilhos.
- `CorpseCollision.disable(body)` (`scripts/utilities/`), chamado no `_die` do Vael e do VaelKor. Substitui o código que cada um tinha para desligar só as hitboxes.
- **Decisão**: não desligar a `CollisionShape3D`, senão o cadáver atravessaria o chão (a gravidade continua sendo aplicada).
- **Problema relatado pelo usuário**: o jogador ainda empurrava os cadáveres. Causa: tudo estava na camada 1 e o cadáver manteve a máscara 1. No `move_and_slide` do cadáver, ao ser sobreposto pelo jogador, ele se separava dele, parecendo ser empurrado.
- **Correção — camadas de física**: 1 `world`, 2 `player`, 3 `creatures` (ver `architecture.md`). O cadáver fica com máscara só `world`. `DetectionArea` e a `AnxietyZone` de teste passaram a usar máscara 2; o `collision_layer = 0` das `DetectionArea` saiu dos scripts e foi para as cenas.
- Os nomes das camadas não foram gravados em `project.godot`: o editor recusa mudanças de configuração com o jogo rodando. **Pendente**: nomeá-las.
- **Pendente**: teste em jogo matando as duas criaturas (o editor estava com um jogo em execução, então não rodei).

## 2026-12-21 — Efeito de tela PSX (preset "Horror")

- Pack de shaders PSX (CC0) adicionado pelo usuário em `addons/psx_shader/`. Não é plugin: são só shaders.
- Shaders movidos para `assets/shaders/psx/` (com os `.uid`). `psx_material.tres` e `example/demo.gd` do pack foram atualizados para o novo caminho; a cena de exemplo continua carregando.
- `assets/materials/psx_screen_horror.tres`: preset "Horror fog" do exemplo, só a parte de tela (4 bits por canal, dither, `grain` 0.04, `vignette` 0.5, `screen_pixel_size` 3).
- `Player/PsxScreen` (CanvasLayer, layer 0), último filho do jogador: quantiza a imagem depois de `DarkAdaptation` e `WatchedFeedback`. O HUD (layer 1) fica fora do efeito, para continuar legível.
- **Decisão**: por enquanto só o efeito de tela. O material `psx.gdshader` (neblina por vértice, snapping, affine) não foi aplicado às superfícies: a luz dele é por vértice e precisa ser avaliada com a lanterna em paredes subdivididas.
- **Verificado**: o projeto importa e as cenas `foundation_test` e `example` rodam em modo headless sem erros.
- **Pendente**: avaliação visual em jogo.

## 2026-12-21 — Revólver, espingarda e caixas de munição

- O usuário adicionou três pacotes PSX: revólveres, espingardas e caixas de munição. Os modelos (FBX) e as texturas foram extraídos para `assets/models/weapons/<arma>/` e `assets/models/props/ammo_boxes/<calibre>/`. Ficaram de fora as imagens de divulgação, os OBJ duplicados e as texturas em alta resolução não usadas pelos modelos.
- **Decisões do usuário**: revólver .38 Special e espingarda pump jogáveis; armas pegas no mundo (sem inventário completo); caixas coletáveis de 9mm, .38 e 12g.
- **Decisão — `Pistol` virou `Firearm`** (`scenes/weapons/firearm.gd`): as três armas compartilham o comportamento. Foram generalizados o ferrolho (agora `action_part`, peça de mecanismo configurável) e os sons de recarga (início, inserção e fim). Também foram acrescentados projéteis múltiplos (`pellet_count`, `pellet_spread_degrees`), calibre (`ammo_type`), sacar e guardar (`set_active`) e `add_reserve_ammo`. A pistola manteve o comportamento.
- **Decisão — `WeaponInventory`** (componente do jogador, provisório): instancia as armas, troca a equipada e repassa os sinais dela. Câmera, `PlayerController` e HUD deixaram de se ligar diretamente à pistola. Munição sem arma correspondente fica guardada no inventário.
- `WeaponPickup` e `AmmoPickup`, com cenas para revólver, espingarda e as três caixas. Há uma mesa com esses itens na `weapon_anxiety_test`.
- Novas ações: `weapon_slot_1..3` (1, 2, 3), `weapon_next` e `weapon_previous` (roda do mouse).
- As armas na mão não projetam mais sombra.
- Cartuchos soltos e o segundo tambor dos arquivos de modelo foram removidos na importação (`_subresources` no `.import`).
- **Verificado em teste**: teste por script na `weapon_anxiety_test`, com 18 verificações, todas aprovadas. Os itens são pegos; a munição .38 fica guardada até o revólver ser pego; a troca e o HUD acompanham a arma; não se atira enquanto a arma é sacada; 8 projéteis com 8 marcas na parede; o pump se move; a recarga da espingarda é 5/4; o revólver esvazia em 6 tiros. Capturas de tela da posição baixa e da mira das três armas foram conferidas, e as posições de mira foram afastadas do rosto depois da primeira captura.
- **Problemas conhecidos**: os sons do revólver e da espingarda são os da pistola em tom mais grave.
- **Próximo**: aprofundar as mecânicas de armas (recarga bala a bala do revólver e da espingarda, giro do tambor, sons próprios etc.).

## 2026-12-21 — Limpeza dos pacotes e estande de tiro

- A pedido do usuário, foram apagados os zips e os modelos não usados: os outros revólveres e espingardas, as versões de cano serrado e as caixas 50AE, automática, grande, rifle e 12g verde. Ficaram duas texturas pequenas (`shotgunShellTexture.jpg`, `revolverAmmo.jpg`) que os FBX em uso ainda referenciam, para a importação não acusar falta.
- `scenes/test/weapons_range_test.tscn`: estande de tiro. Duas mesas com os itens (esquerda: revólver, 4 caixas .38 e 3 de 9mm; direita: espingarda e 5 caixas 12g), uma linha de tiro e alvos a 5, 10, 20 e 30 m. Há também um painel de 2 × 2 m a 6 m para ver o espalhamento da espingarda. As placas de texto (`Label3D`) usam letras grandes para continuarem legíveis com a pixelização PSX.
- **Verificado**: a cena carrega sem erros; capturas da visão inicial e das mesas conferidas.

## 2026-12-21 — Armas maiores na mão e nos itens

- **Problema relatado pelo usuário**: as armas pareciam pequenas demais, pouco parecidas com armas de verdade, tanto na mão quanto nas mesas.
- **Na mão**: o nó `Model` de cada arma foi aumentado (pistola 1.3×, revólver 1.4×, espingarda 1.25×), com a altura da mira (`aim_position.y`) escalada junto. As armas ficaram mais altas e mais à direita.
- Novo `Firearm.hip_rotation_degrees`: com a arma baixa, ela gira alguns graus para o centro e mostra a lateral; mirando, a rotação volta a zero. Antes, o revólver e a espingarda apareciam quase de trás, como uma linha fina.
- **Itens no mundo**: revólver e caixas 1.6×, espingarda 1.35×, com as caixas de colisão acompanhando. A espingarda fica deitada ao longo da mesa nos dois mapas.
- **Verificado**: capturas na mão e nas mesas; o teste por script continua sem falhas.

## 2026-12-21 — Braços em primeira pessoa (tentativa desfeita)

- Houve uma tentativa de usar o pacote WRAD ARMS (CC0, sem animações). As mãos eram levadas por IK (`TwoBoneIK3D`) até pontos de pega nas armas e na lanterna, com os dedos fechados por código.
- **Resultado reprovado pelo usuário** ("ficou terrível") e tudo foi removido. Armas, lanterna e player voltaram ao estado anterior; o teste das armas continua passando.
- **Lições para uma próxima tentativa**: sem animações feitas à mão, a pose por IK fica artificial (dedos, polegar e torção do antebraço). As armas aumentadas exigiram braços fora de escala para alcançá-las. A lanterna ficava fora da tela.

## 2026-12-21 — Braços animados LESED (removidos)

- O pacote LESED PSX Survivor Hands (22 animações: lanterna, isqueiro, celular, porta, bilhete, susto, morte) foi importado com um mapa de teste e depois **removido a pedido do usuário**.
- Motivo técnico relevante: o pacote não tem nenhuma animação segurando arma.

## 2026-12-21 — Braços em primeira pessoa (PSX Horror FPS Kit)

- O usuário adicionou o PSX Horror FPS Kit Free Sampler (bitkiln). Ao contrário dos dois pacotes anteriores, ele tem animações segurando arma. Usados só os `.glb` da pistola e da lanterna; scripts, monstros, cenários e demonstração do kit ficaram de fora.
- Novo `FirstPersonArms`, usado por `Firearm` (opcional) e `Flashlight`. A pistola de caixas foi substituída pela do kit. Ver `architecture.md`.
- **Decisão**: sem a segunda câmera/SubViewport do kit. Os braços são desenhados pela câmera do jogador e recebem o efeito PSX.
- **Mudança de gameplay**: recarregar abaixa a lanterna, e o feixe vai para o chão.
- Coice do modelo da pistola reduzido (`recoil_kick_degrees` 10 → 3, `recoil_push_back` 0.07 → 0.02), porque o clipe `Fire` já tem coice. O coice da câmera não mudou.
- **Verificado em teste**: por script, numa cópia do projeto: clipes de repouso, passo e corrida; miras centradas; ferrolho travado; as duas recargas; lanterna abaixando e voltando; troca, tiro e recarga das três armas. Capturas conferidas, inclusive no escuro. A mira foi forçada por código, sem capturar o cursor.

## 2026-12-21 — Revólver e espingarda removidos

- Pedido do usuário: ficar só com armas que tenham braços do kit. Ele vai adquirir o kit completo.
- Removidos as cenas, os dados, os modelos e os itens de pegar do revólver .38 e da espingarda pump. As caixas .38 e 12g saíram dos mapas de teste.
- **Mantido para o kit completo** (que tem revólver e espingarda de cano duplo): `WeaponPickup`, os projéteis múltiplos e o mecanismo do `Firearm`, a troca de armas e as cenas das caixas .38 e 12g.
- **Próximo**: integrar as armas do kit completo com `FirstPersonArms`.

## 2026-12-22 — The Wrapper (terceira criatura)

### Concluído
- `Wrapper` (`scenes/enemies/wrapper/`), `NoiseEmitter` e `StaticFeedback` (no jogador) e a cena `scenes/test/wrapper_test.tscn`. Ver `architecture.md`.

### Decisões
- **Do usuário**: vaga nervoso; ao ver o jogador, caminha até ele; estática conforme a proximidade; visão e audição; cabeça com dano crítico.
- **Não definidas pelo usuário, fáceis de mudar**: bote de perto (dano 25); só tiros e corrida fazem ruído; estática através de paredes; estática só visual, sem som.
- **GLB exportado pelo Blender**: o FBX original traz cerca de 30 malhas de controle do rig (`WGT_*`). FBX, `.blend` e textura originais em `source/`.
- Animações do modelo sem uso: `Run_Frantic` e `Scream`.

### Verificado em teste
- Por script, numa cópia do projeto: visão, audição, aproximação, estática, bote, dano por região, queda, morte e retorno a vagar. Capturas conferidas. As outras cenas de teste carregam sem erros novos.
- **Para testes futuros**: com `--fixed-fps` sem janela, a navegação gerada ao iniciar não sincroniza a tempo e as criaturas não andam. Gerar a malha de novo no teste, ou rodar em tempo real.

### Pendente de teste
- Combate com o mouse, para avaliar dificuldade e legibilidade da mira sob a estática.

## 2026-12-22 — Wrapper imortal: correção

- **Problema relatado pelo usuário**: o Wrapper não morria nem reagia aos tiros.
- **Causa**: o raio da pistola batia na cápsula de colisão do corpo, que envolve as hitboxes do tronco e das pernas. O teste anterior não pegou o erro porque seu raio excluía o corpo da criatura.
- **Correção**: os projéteis do `Firearm` ignoram a camada `creatures`. Vale para todas as criaturas.
- Nova reação a qualquer tiro: para por um instante e o corpo cede ao impacto.
- **Verificado em teste** com `Firearm.try_fire`, antes e depois, no Wrapper, no VaelKor e no Vael. **Testes de dano devem usar a arma real.**

## 2026-12-22 — Wrapper: impacto dos tiros

- **Problema relatado pelo usuário**: os tiros davam dano, mas o modelo não parecia reagir. A reação anterior (inclinar o corpo inteiro 12° por 0.3 s) sumia sob a estática.
- `WrapperHitReaction` (ossos da região atingida), empurrão, parada mais longa e sangue em todo acerto (`Hitbox.hit_effect`, `blood_hit.tscn`). Substitui a inclinação anterior.
- O `MultiMesh` do `BloodSpurt` passou a ser próprio de cada instância: compartilhado, dois jorros simultâneos se atrapalhariam.
- **Verificado em teste** com a arma real e por capturas de frente e de lado. **Pendente**: som de impacto no corpo.

## 2026-12-22 — Wrapper: morte com espasmo

- **Problema relatado pelo usuário**: morto, ele ficava com a cabeça erguida. O corpo tombava rígido, na pose curvada de quem está de pé.
- `WrapperDeathPose` amolece o corpo na queda, derruba a cabeça e faz os espasmos.
- **Verificado em teste** medindo a altura da malha até o chão e por capturas, nas quedas de costas, de bruços e a partir do chão (derrubado).
- **Limitação**: a pose supõe chão plano; em escadas ou junto a paredes, o corpo pode atravessar o cenário.

## 2026-12-22 — Lanterna: guardar, tremor e falhas

- Pedido do usuário: F guarda a lanterna; a mão e a luz tremem conforme a ansiedade.
- **Decisão**: F deixou de ligar e desligar. Guardada fica apagada; sacada, acesa. O clipe `Toggle` do kit ficou sem uso.
- **Interpretação**: "tremular" virou duas coisas, o feixe tremer com a mão e a intensidade oscilar, com falhas curtas. As constantes ficam no topo do `flashlight.gd`.
- **Verificado em teste** por script e capturas: guardar, sacar, recarga nos dois sentidos, adaptação ao escuro, tremor e falhas em três níveis de ansiedade.

## 2026-12-22 — Adaptação ao escuro removida

- **Problema relatado pelo usuário**: com a lanterna guardada, a tela ficava esbranquiçada. O efeito clareava a imagem em até 2.6× sem verificar se o lugar já era claro.
- **Decisão do usuário**: remover o efeito, em vez de corrigi-lo. Saíram `DarkAdaptation`, o shader e o sinal `Flashlight.toggled`, que só servia a ele.
- **Consequência**: sem a lanterna, a visão depende só da luz do ambiente. A claridade mínima de cada cenário passa a ser definida na iluminação da cena.

## 2026-12-22 — Estática mais suave e só ao olhar

- Pedido do usuário: a estática estava forte demais e deve aparecer só quando o jogador olha para o Wrapper, crescendo com a proximidade.
- Opacidade máxima de 60% para 30%, menos pontos na tela e crescimento quadrático com a proximidade. Deixou de atravessar paredes (substitui a decisão anterior).

## 2026-12-22 — Sons novos da pistola

- Pacote adicionado pelo usuário: JDSherbert, Firearm FX (Walther P38). Substitui os sons sintetizados da pistola e acrescenta os de sacar e de mirar (`Firearm.draw_sound`, `aim_sound`).
- Usados os WAV de 44.1 kHz. O silêncio inicial de sacar e mirar foi aparado; a recarga (um arquivo só) foi cortada em três para seguir os momentos da animação.
- `ShotAudio` de -3 para +1 dB: o tiro novo é cerca de 7 dB mais baixo que o anterior.
- A pasta original do pacote foi removida a pedido do usuário, por não ser usada. Para refazer os cortes, é preciso baixá-lo de novo.
- **Pendente**: confirmar a licença do pacote (não veio arquivo de licença). O som da lanterna continua provisório.

## 2026-12-22 — Sons de passos por superfície

- Pacotes adicionados pelo usuário: "40 Free PSX Footsteps" e duas pastas de texturas. Arquivos movidos para `assets/audio/sfx/footsteps/`, `assets/textures/wood/` e `assets/textures/industrial/`, com nomes em snake_case.
- `SurfaceData`, `Footsteps`, oito materiais de chão e a cena `scenes/test/footsteps_test.tscn`. Ver `architecture.md`.
- **Decisão**: a superfície fica no material, para que todo chão com aquele material já soe certo.
- Os pacotes não têm texturas de pedra, cascalho, terra e grama. As de `assets/textures/ground/` são **provisórias**, geradas por script.
- Os volumes de cada superfície foram equilibrados pela medição das gravações (metal e cascalho são bem mais baixos).
- A busca do material de um colisor saiu do `Flashlight` para `ColliderMaterial`, usada pelos dois.
- Os mapas de normal vieram nos pacotes, mas não são usados.
- **Verificado em teste** por script: superfície certa nos oito pisos e na escada, ritmo ao andar e correr, silêncio parado e contra a parede.
- Volume geral reduzido em 40% (-4.4 dB) a pedido do usuário, nas constantes `SLOW_VOLUME_DB` e `FAST_VOLUME_DB` do `Footsteps`.
- **Pendente**: ajustar volumes de ouvido; confirmar a licença dos pacotes.

## 2026-12-22 — Impacto dos tiros no cenário

- **Problema relatado pelo usuário**: só um buraquinho na parede não dava retorno suficiente do tiro.
- `BulletImpact` (clarão, poeira, lascas, faíscas, som e marca maior), com variações para metal, madeira e terra ligadas em `SurfaceData.bullet_impact`. A marca saiu do `Firearm`.
- **Verificado em teste** por script e capturas, com a pistola real: efeito certo em concreto, metal, madeira, terra e parede sem superfície; remoção dos efeitos; limite de marcas; recarga da cena.
- **Pendente**: sons provisórios, gerados por script e ainda não avaliados de ouvido.

## 2026-12-22 — Vida do protagonista e tela de inventário

- Pedido do usuário: vida no estilo Silent Hill, sem HP na tela; no inventário, retrato e monitor de batimentos em verde, amarelo e vermelho; impacto na câmera ao ser atingido.
- `InventoryScreen` e `HeartMonitor` (Tab). O tranco fixo da câmera deu lugar a `CameraEffects.add_hit`, que segue a direção e a força do golpe. Novo sinal `HealthComponent.damaged`: `health_changed` também serviria à cura, que não deve sacudir a câmera.
- **Não definido pelo usuário, fácil de mudar**: a tecla Tab, a pausa do jogo e as faixas em terços (com faixas menores, os golpes de 34 do VaelKor pulariam o vermelho).
- **Correção**: a recarga continuaria correndo com o jogo pausado; os timers do `Firearm` agora respeitam a pausa.
- **Verificado em teste** por script, numa cópia do projeto: quatro direções de golpe, golpes reais do Wrapper e do VaelKor, três cores, pausa, recarga interrompida pela pausa e carga das cenas de teste. Capturas conferidas.
- **Pendente**: retrato definitivo (o atual é provisório, gerado por script), itens de cura, som do monitor e do golpe, avaliar a força do impacto jogando.

## 2026-12-22 — Aviso de "sendo observado" só nos olhos

- **Decisão do usuário**: as bordas vermelhas e o som ao ser visto são exclusivos do Vael e do VaelKor. Nenhuma criatura nova deve ter esse efeito.
- Removido do Wrapper, que mantém a ansiedade e a estática.

## 2026-12-22 — Itens de cura

- Pacote adicionado pelo usuário: PSXHealingItems. **Decisão do usuário**: usar só o frasco verde e o kit médico vermelho, encontrados no mapa e usados pelo inventário.
- `HealingItemData`, `ItemInventory`, `HealingPickup`, `HealthComponent.heal()` e seleção de itens no `InventoryScreen`. Itens colocados em `foundation_test`, `wrapper_test` e `vael_kor_test`.
- **Decisão**: `ItemInventory` cuida só dos itens de cura. Chaves e objetos de puzzle ficam para quando existirem.
- **Não definido pelo usuário, fácil de mudar**: frasco cura 35 e kit cura tudo (nos `.tres`), quantidade sem limite, teclas W/S e E.
- **Verificado em teste** por script e capturas, numa cópia do projeto: pegar nas três cenas, empilhar, usar, recusar com vida cheia, limite de vida, seleção ao acabar um item.
- **Pendente**: sons de pegar e de usar; confirmar a licença do pacote (não veio arquivo de licença).

## 2026-12-22 — Coração, respiração ofegante e respiração do Wrapper

- Pedido do usuário, com três gravações dele: coração sempre presente, baixo e calmo, que acelera e aumenta com a ansiedade; respiração ofegante a partir de 70%; respiração do Wrapper.
- `AnxietyAudio` no jogador e `BreathAudio` no Wrapper. Os sons usados são cortes: uma batida, uma puxada de ar e o trecho do Wrapper sem o silêncio das pontas, com o volume ajustado (o do Wrapper era muito baixo, +23 dB).
- As gravações originais foram movidas para `assets/audio/sfx/source/`, ignorada pelo Godot.
- **Verificado em teste** por script, medindo o áudio gravado: 60, 102, 120 e 150 bpm em 0, 50, 70 e 100%; respiração ausente em 69% e presente em 70%; sem saturação; o som do Wrapper para na morte.
- **Pendente**: avaliar volumes e timbre de ouvido. O som de "sendo observado" (Vael e VaelKor) já traz um coração próprio, em ritmo fixo, que se soma ao novo.

## 2026-12-22 — Respiração ofegante removida

- **Decisão do usuário**: o resultado ficou ruim. Era uma única puxada de ar de 0,8 s repetida com tom alternado.
- Saíram o som cortado e o código no `AnxietyAudio`, que agora cuida só do coração. A gravação original continua em `assets/audio/sfx/source/`.

## 2026-12-22 — Recarga mais lenta com ansiedade

- Pedido do usuário: a partir de 60% de ansiedade, o tempo de recarga sobe conforme o nível.
- **Não definido pelo usuário, fácil de mudar**: o máximo de 1.75x (`WeaponData.instability_reload_multiplier`) e valer o nível do início da recarga.
- **Verificado em teste** por script: duração real da recarga em seis níveis, com o pente parcial e vazio.

## 2026-12-22 — Tiro à queima-roupa em pontos críticos

- Pedido do usuário: 200% do dano em lugares críticos à queima-roupa e, se matar, o dobro de sangue.
- **Interpretação**: os 200% valem sobre o dano que a região já recebe. Na cabeça do Wrapper (que já dobrava), 25 vira 100: um tiro mata. A íris já matava com um tiro, então ali só muda o sangue.
- **Não definido pelo usuário, fácil de mudar**: a distância de 2 m (`WeaponData.point_blank_distance`).
- **Verificado em teste** por script, com a pistola real: dano e sangue dentro e fora dos 2 m, na cabeça, no tronco e nas íris.

## 2026-12-22 — Mais gore e retorno no crítico fatal

- **Problema relatado pelo usuário**: faltava gore e retorno ao jogador. O jorro eram poucas gotas soltas.
- `BloodSpurt` refeito: jato contínuo, nuvem, saída do tiro, pedaços de carne, sangue escorrendo, poça e som. Novo `CriticalKillFeedback` (câmera lenta e respingos na tela) e avanço da câmera no `CameraEffects`.
- **Verificado em teste** por script e capturas: Wrapper e VaelKor, perto e colados na parede; tempo restaurado ao fim do efeito, com pausa e com recarga da cena; seis jorros dobrados ao mesmo tempo em 3.8 ms por quadro.
- **Pendente**: sons de carne provisórios, gerados por script e não avaliados de ouvido; sentir a câmera lenta jogando.

## 2026-12-22 — Câmera lenta, sangue na tela e sons de carne removidos

- **Decisão do usuário**: remover os três. Saíram `CriticalKillFeedback`, as texturas `blood_lens_*` e os sons gerados por script. O avanço da câmera e o jorro continuam.
- **Pendente**: o usuário vai trazer um som melhor. Entra no `stream` do nó `Sound` de `blood_spurt.tscn` (fatal) e `blood_hit.tscn` (acerto comum).

## 2026-12-22 — Legendas do protagonista e fonte do jogo

- Pedido do usuário: objetos que, ao serem utilizados, mostram o pensamento ou a fala do personagem, com a fonte fornecida por ele (Gravewire).
- **Decisão**: a fala é um componente à parte (`PlayerThought`), e não um campo do `Interactable`, para que o contrato de interação continue sem conhecer a legenda. A legenda fica no jogador, então funciona em qualquer cena.
- A fonte é o tema padrão do projeto, então vale também para HUD e inventário, cujos tamanhos foram ajustados à grade da fonte.
- **Não definido pelo usuário, fácil de mudar**: a legenda não trava o jogador, some sozinha, e pensamento e fala têm a mesma aparência.
- **Verificado em teste** por script e capturas, numa cópia do projeto: sequência, avanço com E, tempo, pausa, troca de fala, item que some ao ser pego, 1152x648 e 1920x1080.
- **Pendente**: as frases da cena de teste são provisórias. Em escalas não inteiras (como 1920x1080), os pixels da fonte ficam levemente irregulares.

## 2026-12-22 — Dano normal na parte branca do olho

- Pedido do usuário: no Vael e no VaelKor, a parte branca do olho passa a receber o dano normal da arma. Antes, não recebia dano. A íris continua sendo o ponto crítico, com a mesma área.
- A `SkinHitbox` é uma esfera única em volta do olho, então a parte de trás também recebe dano. As pernas do VaelKor continuam sem dano.

## 2026-12-22 — Inventário em grade com modelos 3D

- Pedido do usuário: retrato e monitor de batimentos menores, no canto superior esquerdo; itens como parte principal, no estilo dos jogos de PS1, com o modelo 3D como ícone, girando quando selecionado.
- Novo `ItemSlot`; `InventoryScreen` passou de lista para grade de 4 colunas, e o seletor agora passa também por armas e munição.
- **Não definido pelo usuário, fácil de mudar**: 8 espaços visíveis (não é um limite), velocidade do giro (`ItemSlot.TURNS_PER_SECOND`) e resolução dos ícones (`stretch_shrink` em `item_slot.tscn`).
- **Verificado em teste** por script e capturas, numa cópia do projeto: giro, navegação, usar, recusar com vida cheia, item que acaba, inventário vazio, 1152x648 e 1920x1080.
- **Pendente**: armas e munição são só para consulta; equipar pelo inventário não foi implementado.

## 2026-12-22 — Sons do inventário e de pegar itens

- Pedido do usuário: sons no menu e ao pegar itens, criados no estilo dos Resident Evil antigos.
- Sete sons originais, gerados por síntese (script fora do projeto): 22 kHz, mono, com reverberação curta. Nenhum trecho dos jogos foi usado.
- `ItemInventory.item_added` e `WeaponInventory.pickup_received` acionam os sons de pegar. As armas iniciais não emitem o sinal, para não soar ao carregar a cena.
- **Verificado em teste** por script, numa cópia do projeto: cada ação toca o som certo, inclusive com o jogo pausado, e nada toca ao iniciar.
- **Pendente**: timbre e volume ainda não avaliados de ouvido.
- **Ajuste pedido pelo usuário**: som de mover o seletor mais grave, próximo da vogal "U" (ressonâncias em cerca de 300 e 700 Hz).

## 2026-12-22 — Novo conceito do jogo

- Pedido do usuário: o jogo passa a acontecer em um prédio residencial vazio, com uma cidade silenciosa e coberta de água negra. A casa, o trajeto pela rua, a estação de trem e a dimensão surreal separada saem do conceito. `CLAUDE.md` reescrito.
- **Decidido pelo usuário**: só o prédio é explorável; Vael, VaelKor e The Wrapper permanecem; o jogador começa desarmado e encontra a pistola no prédio; a ansiedade vira sistema de apoio, sem expansão prioritária.
- **Novos no conceito, ainda não implementados**: fome, safe point com armazenamento e salvamento, estado persistente do mundo e anomalias.
- **Pendente**: no código, o jogador ainda começa com a pistola (`starting_weapons` em `player.tscn`). As decisões de design em aberto estão listadas na seção 1 do `CLAUDE.md`.
- **Próxima etapa**: Fase 2 do novo roadmap (apartamento do protagonista, corredor e um apartamento vizinho).

## 2026-12-22 — Decisões de design do novo conceito

- **Decidido pelo usuário**:
  - Fome ignorada reduz a vida máxima e enfraquece o protagonista (mira, saque da arma e da lanterna, dano corpo a corpo).
  - Salvar só no apartamento.
  - Inventário limitado, parecido com o de Resident Evil 4.
  - O dia começa às 7h, e dá para dormir a partir das 22h.
  - A água negra nunca toca o jogador; serve de barreira e de estranheza.
  - O objetivo é sobreviver, entender o que acontece e buscar uma forma de escapar.
  - O prédio tem inicialmente 7 andares, terraço e elevador, e se baseia em um lugar de Porto Alegre.
- **Impacto no que existe**: o inventário atual não tem limite e usa espaços iguais, então precisará ser adaptado. Ainda não há ataque corpo a corpo.
- Nada disso foi implementado. As dúvidas restantes estão em "Decisões em aberto", no `CLAUDE.md`.

## 2026-12-22 — Prédio, dias, salvamento e fome

- **Decidido pelo usuário**:
  - Cerca de 3 apartamentos por andar; o protagonista mora no 4º. Não há garagem, e o lobby está inundado.
  - Salvar só ao dormir, uma vez por dia. À noite a atmosfera fica mais densa.
  - Depois da meia-noite, o jogador é impedido de sair do apartamento, com uma legenda.
  - A fome reduz a vida máxima até 50%, e comer recupera tudo.
  - Haverá uma arma corpo a corpo, ainda não definida (referência: o cano de Silent Hill 2).
- **Valor inicial para testes**: 1 minuto de jogo a cada 2 segundos reais, com o tempo parado nos menus.
- Nada disso foi implementado.

## 2026-12-22 — Madrugada

- **Decidido pelo usuário**: a partir da meia-noite, o prédio fica mais escuro e uma entidade busca o jogador, que ainda pode voltar ao apartamento. Às 2h, o protagonista desmaia de sono. O lobby fica abaixo dos 7 andares.
- Nada disso foi implementado. As consequências do desmaio e os detalhes da entidade estão em aberto no `CLAUDE.md`.

## 2026-12-22 — Fantasma da meia-noite e desmaio

- **Decidido pelo usuário**:
  - A entidade da meia-noite é uma criatura nova: um fantasma, silhueta preta de um homem de sobretudo e chapéu. Ele não entra no apartamento.
  - O apartamento é seguro na maior parte do tempo; só eventos roteirizados quebram essa segurança.
  - Desmaiar às 2h em casa: acorda mais tarde, com mais fome e sem salvar. Fora de casa: a entidade o alcança e ele morre.
- Nada disso foi implementado.

## 2026-12-22 — Blockout do prédio adiado

- **Decidido pelo usuário**: o blockout espera as fotos e a planta do lugar real. Até lá, o trabalho segue nas mecânicas que não dependem do prédio, em cenas de teste.

## 2026-12-23 — Blockout do apartamento do protagonista

- Pedido do usuário: gerar em 3D a planta provisória (`planta apartamento-jogo.png`).
- Novas cenas: `player_apartment.tscn` e `player_apartment_test.tscn`.
- **Interpretação, fácil de mudar**: 1 pixel = 1 cm; os retângulos vermelhos são portas, e a do lado norte do corredor é a entrada; o bloco preto da sala é uma meia parede de 1.2 m com um tampo de 4 cm, que serve de bancada (definido pelo usuário).
- **Diferenças do desenho**: portas padronizadas em 0.9 m (banheiro 0.8 m), centradas onde foram desenhadas. Sacadas com 1 m de profundidade, porque a do banheiro não comportaria o jogador.
- **Verificado em teste** por script e capturas, numa cópia do projeto: chão em todos os cômodos, passagem por todos os vãos, bloqueio na entrada, na parede e no parapeito testados.
- **Pendente**: portas que abrem, vista da rua com a água negra, móveis da cozinha (fica no canto da sacada da sala, atrás da bancada; definido pelo usuário), janelas e demais móveis.

## 2026-12-23 — Direção do áudio 3D mais forte

- Pedido do usuário: a respiração do Wrapper parecia mudar só de volume, sem direção.
- `audio/general/3d_panning_strength` de 0.5 (padrão do Godot) para 0.8, em `project.godot`. Vale para todos os sons 3D: Wrapper, impactos de bala e sangue.
- **Limitação**: frente e trás continuam soando iguais, porque o Godot não tem HRTF nativo.
- **Pendente**: confirmar de ouvido, com fones, na sala do Wrapper em `test_map.tscn`.

## 2026-12-23 — Portas

- Pedido do usuário: portas simples, que abrem com E, e um mapa para testar.
- Novas cenas: `door.tscn` e `door_test.tscn`.
- **Decisões, fáceis de mudar**: a porta abre para longe do jogador; E também fecha; ela espera quem estiver no caminho.
- **Verificado em teste** por script, numa cópia do projeto: abrir pelos dois lados, atravessar, fechar, reverter no meio e esperar o jogador no vão.
- **Limitações**: marcas de tiro ficam paradas no ar quando a porta se move; as criaturas não abrem portas, e a navegação não reage a elas.
- **Pendente**: teste do usuário, som, colocar no apartamento (os vãos do banheiro, 0.8 m, e da sala, 0.96 m, precisam ir para 0.9 m), portas trancadas e persistência.

## 2026-12-23 — Mapa único de testes

- Pedido do usuário: juntar as cenas de teste num mapa só, com cada criatura em um ambiente separado, menos o que está em desenvolvimento.
- `test_map.tscn` substitui nove cenas, removidas: `foundation_test`, `weapon_anxiety_test`, `weapons_range_test`, `footsteps_test`, `flashlight_test`, `blood_spurt_test`, `vael_test`, `vael_kor_test` e `wrapper_test`. É a nova cena principal. Continuam separadas `door_test` e `player_apartment_test`.
- Removido também o `_preview_vael_kor.tscn`, solto na raiz e sem uso.
- **Mudanças**: salas de movimento, tiro e Vael menores; os alvos da `weapon_anxiety_test` saíram, por repetirem os do estande; o jorro de sangue sai ao apertar um botão, e não mais sozinho; lâmpadas no lugar da luz do sol.
- **Verificado em teste** por script e capturas, numa cópia do projeto: entrada em todos os ambientes, rampa, escada, botão, zona de ansiedade e as três criaturas, que não percebem o jogador no corredor e reagem dentro da sala.
- **Limitação**: tiros são ouvidos a 30 m através das paredes, então o Wrapper reage a tiros dados em salas próximas.

## 2026-12-23 — Portas abrem só para dentro; marcas presas à porta

- **Decidido pelo usuário**: cada porta tem uma única direção de abertura, sempre para dentro do apartamento. Substitui a abertura para longe do jogador.
- **Corrigido**: marcas de tiro ficavam no ar quando a porta se movia. Agora são filhas da porta. O mesmo foi feito com as manchas de sangue.
- O limite de 60 marcas usava a ordem na cena para achar as mais antigas; passou a usar uma lista por ordem de criação.

## 2026-12-23 — Manchas de sangue recortadas em quinas

- Pedido do usuário: ao cair em quinas, a mancha ficava reta, com uma parte no ar.
- Manchas, filetes e poça agora terminam no limite da superfície e não atravessam paredes. A parte que sobra é cortada, não dobrada para a outra face.

## 2026-12-23 — Geladeira, armário e gaveteiro

- Pedido do usuário: compartimentos com os modelos 3D dos itens dentro, testados com munição e cura.
- Novas cenas em `scenes/interactables/furniture/`, com geometria simples e provisória. Estão na sala grande da `door_test.tscn`.
- **Decisão de arquitetura**: o `door.gd` virou o componente `OpenablePanel`, usado por portas, portas de armário e gavetas, para não repetir a lógica.
- **Decisão, fácil de mudar**: portas de passagem esperam quem está no caminho; as de móveis passam por ele. Esperando, a da geladeira travava a cerca de 1 m, a distância normal de uso.
- **Verificado em teste** por script e capturas, numa cópia do projeto: 13 itens inacessíveis com o móvel fechado e pegos com ele aberto; gavetas levam os itens.
- **Pendente**: sons, modelos definitivos, alimentos e persistência do que já foi pego.

## 2026-12-23 — Portas passam por quem está no caminho

- **Decidido pelo usuário**: tudo que abre passa pelo jogador, sem empurrar nem parar. É o padrão do projeto, e substitui a espera das portas.
- A opção `waits_for_blockers` foi removida. Os itens de uma gaveta também deixam de colidir com quem ela atravessa.
- **Verificado em teste** por script, numa cópia do projeto: jogador colado a portas e móveis não é deslocado; no vão, a porta fecha por cima dele e volta a barrar pelos dois lados depois que ele sai.

## 2026-12-23 — Porta atravessável só por 0.5 s

- **Decidido pelo usuário**: a porta ficava intangível por tempo demais. Agora só atravessa alguém nos primeiros 0.5 s; antes, durava até a pessoa se afastar.
- Vale para abrir e fechar, e para portas e móveis.
- **Limitação**: quem ainda estiver dentro aos 0.5 s é afastado de uma vez, em um quadro. Nos testes, até cerca de 20 cm em portas e 37 cm numa gaveta.

## 2026-12-23 — Fome e alimentos

- **Decidido pelo usuário**: fome de 0 a 100, cada alimento reduz um valor; 0 a 100 em cerca de 2 dias de jogo (60 minutos reais); efeitos por faixas; por enquanto, só a redução da vida máxima.
- **Decisões, fáceis de mudar**: faixas em 40, 70 e 100, com vida máxima de 85, 70 e 50; a vida atual acompanha a máxima na mesma proporção; fome mostrada como texto no inventário; feijão 40, pão 25, maçã 15.
- **Decisão de arquitetura**: `ItemData` virou a base de `HealingItemData` e `FoodItemData`, e `HealingPickup` virou `ItemPickup`, para os alimentos usarem a mesma coleta e o mesmo inventário.
- Alimentos nos móveis da `door_test.tscn`, com um botão de teste que soma 20 de fome e mostra os números.
- **Verificado em teste** por script e capturas, numa cópia do projeto: ritmo, faixas, vida máxima, comer pelo inventário, recusa sem fome, pausa e coleta nos móveis.
- **Pendente**: outros efeitos da fome, modelos definitivos, som de comer e persistência. O ritmo deve ser revisto com o sistema de tempo.

## 2026-12-23 — Fome no HUD

- Pedido do usuário: faltava indicação de fome durante o jogo. O HUD ganhou uma barra sempre visível; antes, a fome só aparecia no inventário.
- A barra de ansiedade, de testes, subiu para dar lugar a ela.

## 2026-12-23 — Grade do inventário (em andamento)

- **Decidido pelo usuário**: grade de 10 x 5; mouse e teclado; itens giram com R; só munição empilha; sem espaço, o item fica no mundo com um aviso; o jogador pode largar itens no chão.
- Criados o `InventoryGrid`, que desenha a grade, e a `inventory_grid_test.tscn`, que mostra os itens atuais com tamanhos sugeridos.
- **Pendente**: o usuário definir o tamanho de cada item. O inventário do jogo ainda é o anterior, sem limite de espaço.

## 2026-12-23 — Inventário em grade com organização

- **Decidido pelo usuário**: tamanhos dos itens aprovados; janela com Usar, Mover e Soltar; modo de organização com troca de itens, áreas de apoio e de soltar; giro com Q e E (no lugar do R).
- **Decisões, fáceis de mudar**: colocar sobre dois ou mais itens é recusado; ao concluir, o que está fora volta à grade, e o inventário não fecha se algo não couber; pilhas de 50 (9mm), 30 (.38) e 20 (12g).
- **Decisão de arquitetura**: o `ItemInventory` virou o único lugar dos itens carregados. `Firearm.reserve_ammo`, que era provisório, passou a espelhar a grade. `WeaponData` herda de `ItemData`. `ItemPickup` substituiu o `AmmoPickup`.
- Novos: `InventoryEntry`, `ItemDropper`, `ItemMenu`, `DashedArea`, `AmmoItemData` e `pistol_pickup.tscn`. A `inventory_grid_test.tscn` foi removida, pois a grade está no jogo.
- **Verificado em teste** por script e capturas, com eventos de mouse e teclado, numa cópia do projeto.
- **Corrigido**: com a fome quase em 0, o alimento era gasto à toa; agora é recusado abaixo de 1.
- **Pendente**: som próprio para soltar, dividir pilhas, armazenamento do apartamento e persistência.

## 2026-12-23 — Giro de itens com R

- **Decidido pelo usuário**: os itens têm só duas posições, normal e girada, alternadas com R. Substitui os quatro giros com Q e E.
- Com E livre, essa tecla também pega e coloca itens no modo de organização, como o Enter.
- **Corrigido**: com o mouse parado, o item andava pela grade a cada giro, por acúmulo de arredondamento.

## 2026-12-23 — Usar munição pelo inventário

- **Decidido pelo usuário**: munição pode ser usada no inventário se o pente não estiver cheio, sem animação, só com o som da arma.
- **Decisão, fácil de mudar**: gasta só a pilha escolhida e carrega a arma equipada, se for do mesmo calibre; senão, outra que use essa munição.
- **Mudado pelo usuário em seguida**: depois de Usar, o jogador clica na arma que quer carregar. Substitui a escolha automática.
- **Ajustado após teste do usuário**: não ficava claro que a munição estava na mão. A caixa agora segue o cursor, e o texto diz o que fazer e quantas balas entram.

## 2026-12-24 — Tempo e dias: relógio e dormir

- **Decidido pelo usuário**: esta etapa tem só o relógio e a cama; dia e hora no inventário; dormir acrescenta 10 de fome; ao desmaiar às 2h em casa (ainda não implementado), acorda às 10h com 25 a mais de fome.
- **Decisão de arquitetura**: `GameClock` é o primeiro autoload do jogo, porque luzes, portas e eventos de qualquer cena vão depender da hora.
- **Decisões, fáceis de mudar**: a madrugada conta como o dia anterior; sem dormir, o dia vira sozinho às 7h.
- Novos: `game_clock.gd`, `bed.tscn` (modelo provisório) e `clock_test_panel.gd`.
- **Verificado em teste** por script e capturas, numa cópia do projeto: ritmo, virada do dia, pausa no inventário, cama antes e depois das 22h, inventário bloqueado durante a transição, fome e morte.
- **Pendente**: salvar ao dormir (depende do estado persistente) e a madrugada: bloqueio da saída, prédio mais escuro, desmaio e fantasma.

## 2026-12-24 — Desmaio às 2h

- **Pedido do usuário**: desmaiar às 2h, com uma animação em que o protagonista pisca os olhos e cai no chão.
- **Decisões, fáceis de mudar**: o mundo fica parado durante a sequência; em casa, ele acorda onde caiu, e não na cama; fora de casa, a morte vem depois que os olhos se fecham.
- Novos: `player_faint.gd`, `eyelids.gdshader` e a `HomeArea` do apartamento. O painel de hora virou cena (`clock_test_panel.tscn`), usada também no `test_map`.
- **Verificado em teste** por script e capturas, numa cópia do projeto: dentro e fora de casa, hora, fome, câmera e mãos restauradas, morte e reinício.
- **Pendente**: som da queda, e o fantasma na morte fora de casa.

## 2026-12-24 — Fantasma da meia-noite e corredor

- **Decidido pelo usuário**: percebe por visão e ruído; mata em dois golpes, e o primeiro deixa com 1 de vida; tiros o atravessam; a saída do apartamento continua livre depois da meia-noite, por enquanto.
- **Decisões, fáceis de mudar**: velocidades e tempos; curar-se não zera a contagem de golpes, que vale por noite; o jogador pode atravessar o fantasma; ele some quando o dia começa.
- Novos: `midnight_ghost.tscn` (modelo provisório), `floor_corridor.tscn` (blockout provisório, sem planta real) e `home_area.gd`, usado também pelo desmaio. A porta de entrada do apartamento agora abre.
- **Verificado em teste** por script e capturas, numa cópia do projeto: aparição, perseguição, golpes e morte, furtividade, ruído, tiros, segurança do apartamento com a porta aberta e sumiço de manhã.
- **Pendente**: sons do fantasma, modelo definitivo, sua presença no desmaio fora de casa, bloqueio da saída e prédio mais escuro à noite.

## 2026-12-24 — Elevadores e escadas

- **Pedido do usuário**: dois elevadores, sem funcionar, em frente à porta do apartamento, com uma escada de cada lado, uma para cima e outra para baixo.
- **Decisões, fáceis de mudar**: a escada contorna os elevadores, para que todos os andares sejam iguais; existem só o 3º, o 4º e o 5º; o fantasma circula pelos três.
- O hall lateral do corredor, que tinha um elevador e uma escada fictícios, foi removido.
- Novos: `building.tscn` e `floor_stairs.tscn`.
- **Verificado em teste** por script e capturas, numa cópia do projeto: subir e descer andando, bloqueios nas pontas, fantasma mudando de andar e atacando fora do 4º, e os testes anteriores.
- **Pendente**: elevadores funcionando, outros andares, apartamentos dos vizinhos.

## 2026-12-24 — Apartamentos dos vizinhos e primeiras anomalias

- **Pedido do usuário**: criar os apartamentos, com liberdade para ambientes e anomalias.
- Cinco apartamentos abertos (301, 402, 403, 501, 502), cada um com uma anomalia, e uma porta que responde (503). O 302 e o 303 ficam trancados.
- **Decisões, fáceis de mudar**: nenhuma anomalia fere o jogador; o fantasma atravessa portas fechadas, entra em três apartamentos e prefere o andar do jogador; a porta de casa pode ser aberta pelo evento do 402, e nada entra por ela.
- **Sem explicação definida**: origem da água, das pegadas e de quem responde no 503. O nome "seu Anselmo" e os textos são sugestões.
- **Decisão de arquitetura**: a estrutura do apartamento do protagonista virou `apartment_shell.tscn`, reutilizada no 301 e no 501.
- **Verificado em teste** por script e capturas, numa cópia do projeto: cada anomalia, fantasma entrando nos apartamentos e os testes anteriores.
- **Pendente**: persistência das anomalias e dos itens coletados, sons definitivos, balanceamento dos recursos.

## 2026-12-24 — Modelos de interior e alimentos

- **Pedido do usuário**: aplicar os pacotes `Foods` e `Objects_Interior(Village)_Demo`.
- Trocados os modelos provisórios: maçã, pão e feijão; geladeira, gaveteiro, cadeira e cama; mesas, sofás e móveis dos apartamentos 301, 402, 403, 501 e 502.
- Casa do protagonista: cozinha no canto da sacada (geladeira que abre, fogão, pia, armário de parede), cadeiras, criados-mudos, guarda-roupa, estante e objetos.
- **Decisões, fáceis de mudar**: três alimentos novos, com valores e tamanhos sugeridos: leite (20 de fome, 1 x 2), biscoitos (20, 1 x 1) e cereal (30, 2 x 2). Há um de cada no prédio: leite na geladeira do protagonista, com uma maçã; cereal no 301; biscoitos no 501.
- **Decisão técnica**: só as peças usadas foram extraídas dos FBX (ver `architecture.md`). As demais continuam nos `.rar`.
- **Corrigido**: as pernas das cadeiras presas no teto do 301 atravessavam o chão da sala do protagonista.
- **Verificado em teste** por script e capturas, numa cópia do projeto: 35 itens inacessíveis com o móvel fechado e acessíveis com ele aberto, coleta dos alimentos novos, ícones e passagem do jogador pela casa.
- **Pendente**: o armário de duas portas continua provisório (o pacote não tem um equivalente que abra); confirmar a licença dos pacotes (não veio arquivo de licença); confirmar valores e tamanhos dos alimentos novos.

## 2026-12-24 — Olho mágico

- **Pedido do usuário**: ver o outro lado da porta de entrada do apartamento.
- **Decisões, fáceis de mudar**: o jogo não pausa; o jogador fica parado e qualquer tecla sai; o fantasma não percebe quem espia; a visão é fixa.
- Novo: `peephole.tscn`, com script e shader.
- **Verificado em teste** por script e capturas, numa cópia do projeto: abrir, sair, pausa, porta continuar funcionando, e o fantasma visível no corredor.
- **Pendente**: som.

## 2026-12-24 — Anomalias dos apartamentos removidas

- **Decidido pelo usuário**: as anomalias dos apartamentos dos vizinhos ficaram ruins e saíram do jogo: água no teto (301), interfone (402), cadeiras (403), passos e pegadas (501), quarto que recua (502) e batidas na porta (503). O fantasma da meia-noite continua.
- Removidos também os scripts, shaders, sons e textos que só serviam a elas. Os itens coletáveis foram mantidos.
- **Decisões, fáceis de mudar**: o 403 ficou com duas das oito cadeiras e a TV desligada; o corredor do 502 foi encurtado de 14 para 6 m; o 503 virou uma porta trancada comum.
- **Pendente**: mobiliar o 301 e o 501, que ficaram quase vazios, e definir novas anomalias.

## 2026-12-26 — Corredor e escada a partir do prédio real

- O usuário enviou fotos e vídeos do prédio (`midia-do-predio-real/`, fora do Git porque há pessoas neles).
- **Decidido pelo usuário**: o apartamento do protagonista continua em frente aos elevadores.
- Corredor refeito: hall mais alto e dois braços mais estreitos e baixos, ladrilho com faixa de mosaico, rodapé escuro, paredes brancas, viga, eletrodutos, extintor e placas. Elevadores com porta de madeira. Entradas dos apartamentos com porta almofadada. Escada de granilite com fita, corrimão, hidrante e janelas.
- **Decisões, fáceis de mudar**: três portas trancadas sem número por andar, como no prédio real; a placa do andar saiu de cima dos elevadores para a parede oposta; a janela da escada acompanha a hora, mas não ilumina.
- **Medidas estimadas** pelos ladrilhos, supondo 20 cm cada. 
- **Corrigido**: paredes do corredor sem luz, pelo limite de 8 luzes por objeto. Subiu para 24.
- **Verificado em teste** por script e capturas, numa cópia do projeto: caminho a pé do 3º ao 5º andar e aos dois braços, navegação do fantasma, portas e elevadores.
- **Pendente**: saguão inundado, medidas reais e desempenho em computadores fracos com o novo limite de luzes.

## 2026-12-26 — Pé-direito mais alto

- **Pedido do usuário**: o teto do prédio real é mais alto que o normal, no corredor e nos apartamentos.
- Hall a 3.7 m e braços a 3.0 m, estimados pelas fotos com a porta como régua. Andares a cada 3.9 m, antes 2.9. A escada passou a ter 22 degraus (8 + 6 + 8), antes 16.
- **Decisão, fácil de mudar**: apartamentos a 3.2 m, sem foto para medir. As lâmpadas subiram junto.
- **Verificado em teste** por script e capturas, numa cópia do projeto: caminho a pé do 3º ao 5º andar e aos dois braços do 4º, e navegação do fantasma.
- **Pendente**: conferir a altura real dos apartamentos.

## 2026-12-26 — Lobby inundado (andar 0)

- **Pedido do usuário**: lobby como nas imagens do prédio real, no andar 0, ligado ao resto por novos 1º e 2º andares.
- Do vídeo e das fotos: elevadores em mármore escuro, escada à esquerda, porta do porão à direita (trancada), paredes creme com mármore claro e faixa escura, lustre, extintores, quadro de avisos, cano vermelho, sofá e enfeites de Natal.
- 1º e 2º andares repetem o corredor, com todas as portas trancadas. O bloqueio da escada no 3º saiu.
- **Decisões, fáceis de mudar**: água a 27 cm; tábuas acima dela, porque da escada não se veem os elevadores; enfeites de Natal mantidos (nó `ChristmasDecor`); os dois mostradores marcam 7, como no vídeo.
- **Inventado, sem foto**: profundidade do saguão (6.4 m) e a porta da rua, de ferro e vidro.
- **Verificado em teste** por script e capturas, numa cópia do projeto: descida a pé do 4º andar às tábuas e subida ao 1º, limites das tábuas, interação com o elevador e o fantasma chegando até elas.
- **Desempenho**: os andares novos custam de 1 a 2 ms por quadro no 4º andar (RTX 5060, 1080p).
- **Pendente**: medidas reais, parte sul do saguão, som da água e a escada acima do 5º.

## 2026-12-26 — Lobby seco

- **Pedido do usuário**: remover a água negra do saguão, que saiu do design na mudança de direção.
- Saíram a água, as tábuas, a barreira invisível e o material `black_water`, que nada mais usava. Continuam no histórico do Git.
- O saguão inteiro ficou acessível. Por isso o sofá e os extintores ganharam colisão, e a malha de navegação cobre o piso.
- **Consequência**: o fantasma da versão anterior, ainda no projeto, agora pode andar por todo o saguão.
- **Verificado em teste** por script e capturas: ida e volta a pé entre o 1º andar e o saguão, volta pelo saguão, colisão do sofá e caminhos de navegação.
- **Pendente**: guarita de frente para o portão, medidas reais e tempo de trajeto.

## 2026-12-26 — Guarita e protótipo da noite (Fases 2 e 3)

- **Definido pelo usuário**: 4 andares; guarita no lado oeste; piso do lobby como está.
- O 5º andar saiu do prédio. O sofá foi para o lado leste, a porta da rua ganhou vidro transparente e há um cenário de rua.
- Guarita de 2 x 2.4 m, com monitores na parede oposta à janela do portão. **Tamanho estimado.**
- Turno, câmeras, defeito e conserto, energia, morador, porta que quebra e fim da noite: ver `gameplay.md`.
- **Decisões provisórias, fáceis de mudar**: o jogador começa com 6 balas; o defeito tem hora marcada e não exige peças; o progresso do conserto não se perde; a luz só melhora a imagem, sem efeito na criatura; um tiro ou ver o jogador atrai The Wrapper, como antes.
- **Trajeto medido**: cerca de 12 s andando, da guarita à caixa de fios do 1º andar.
- **Verificado em teste** por script e capturas, numa cópia do projeto: noite inteira, conserto e interrupção, energia, tranca, porta quebrada e porta salva, The Wrapper e morador nas escadas, cenas antigas.
- **Limitações**: nenhuma criatura abre ou quebra a porta da guarita, que por isso é segura demais se fechada; sons provisórios, reaproveitados dos existentes; as mãos do jogador cobrem parte do painel.
- **Pendente**: o usuário jogar a noite e dizer se hesitou antes de sair. A Fase 4 depende disso.

## 2026-12-26 — Tablet das câmeras

- **Pedido do usuário**: uma câmera em cada corredor e interface como a de Five Nights at Freddy's 1, com um tablet que deixa o jogador cego para os arredores.
- As câmeras do lobby e da escada saíram; há uma por andar, do 1º ao 4º, cada uma com sua caixa de fios. O monitor da parede deu lugar ao tablet.
- **Decisões, fáceis de mudar**: tecla Espaço; só na guarita; jogador parado com ele erguido; dano o derruba; porta e luz continuam na parede; o tablet não gasta energia.
- **Consequência**: The Wrapper pode descer a escada e chegar ao lobby sem aparecer em câmera nenhuma.
- **Verificado em teste** por script e capturas, numa cópia do projeto: erguer, baixar, bloqueios, falta de sinal, queda por dano, alcance das quatro caixas de fios e noite inteira.
- **Não testado**: captura do cursor do mouse ao erguer e baixar, que exige jogar.
