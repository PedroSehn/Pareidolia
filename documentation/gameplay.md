# Gameplay

Documento complementar ao `CLAUDE.md`. Descreve apenas mecânicas já implementadas.

## Controles

| Ação | Entrada | Ação no InputMap |
|---|---|---|
| Mover | W / A / S / D | `move_forward`, `move_left`, `move_back`, `move_right` |
| Correr | Shift | `run` |
| Olhar | Mouse | — |
| Interagir | E | `interact` |
| Atirar | Botão esquerdo | `fire` |
| Mirar (segurar) | Botão direito | `aim` |
| Recarregar | R | `reload` |
| Guardar / sacar a lanterna | F | `flashlight` |
| Trocar de arma | 1 / 2 / 3, roda do mouse | `weapon_slot_1..3`, `weapon_next`, `weapon_previous` |
| Abrir / fechar o inventário | Tab (Esc também fecha) | `inventory` |
| Girar item (organizando o inventário) | R | `rotate_item` |
| Liberar o cursor | Esc | `ui_cancel` |
| Capturar o cursor | Clique na janela | — |

O jogo começa com o cursor livre. Ele só é capturado após um clique na janela e é liberado ao perder o foco (Alt+Tab), sem ser recapturado automaticamente.

## Movimentação

- Andar: 2.8 m/s. Correr: 4.6 m/s. Mirando: 1.6 m/s, sem poder correr.
- Aceleração 10 m/s² e desaceleração 14 m/s².
- Passos: o som muda com o chão (madeira, concreto, metal, pedra, cascalho, terra, grama, escada) e é mais alto e frequente correndo, mais baixo mirando. Por enquanto, o tipo de chão não muda o que as criaturas ouvem.
- Inclinação vertical da câmera limitada a ±85°. Mirando, a sensibilidade do mouse cai para 75%.

## Interação

- Alcance de 2 m, mirando no centro da tela. O HUD mostra `[E] <texto do objeto>`.
- Alguns objetos, ao serem utilizados, exibem uma legenda, sobre um fundo preto translúcido, com o que o protagonista pensa ou fala. O jogo não para.
- A legenda some sozinha, após um tempo proporcional ao texto. Apertar E no mesmo objeto passa para a próxima frase ou fecha a última.

### Portas

- E abre e fecha. A porta abre sempre para dentro do cômodo, em 0.7 s, e pode ser revertida no meio do movimento.
- Nos primeiros 0.5 s, ao abrir ou fechar, ela passa por quem estiver no caminho. Depois fica sólida: afasta quem ainda estiver dentro e espera o caminho livre para terminar.
- Marcas de tiro e sangue acompanham a porta.
- As criaturas não abrem portas. Por enquanto, as portas não fazem som e só existem nos mapas de teste.
- **Olho mágico**: na porta de entrada do protagonista, pelo lado de dentro. Mirar nele e usar E mostra o corredor por uma lente redonda. O tempo continua passando, e o jogador fica parado; qualquer tecla ou clique sai.

### Elevadores e escadas

- Em frente à porta do apartamento há dois elevadores. Não funcionam: usá-los mostra a legenda "O elevador não responde."
- As escadas ficam dos dois lados deles. Em todo andar, a da esquerda sobe e a da direita desce.
- Dá para ir do lobby (andar 0) ao 4º andar. Acima dele, a escada está bloqueada por uma porta.
- No 1º e no 2º andar, todas as portas estão trancadas.
- **Lobby**: seco. Dá para andar por todo o saguão e alcançar os dois elevadores. As portas do porão e da rua não abrem. Pela porta de vidro se vê a rua. A guarita fica no lado oeste.
- Uma placa na parede em frente aos elevadores, ao lado da porta do apartamento, mostra o andar.
- A janela dos patamares fica clara de dia e escura à noite.
- Em todo andar há três portas sem número, sempre trancadas: uma de serviço e duas no braço leste do corredor.

### Apartamentos dos vizinhos

- Dá para entrar em três: 301, 402 e 403. O 302 e o 303 ficam trancados.
- **301**: a mesma planta do apartamento do protagonista, quase sem móveis.
- **402** (seu Anselmo): mesa posta para dois, com a comida ainda morna. O interfone está mudo.
- **403**: um cômodo com duas cadeiras diante de uma TV que não liga.
- Há alimentos, cura ou munição em todos os que abrem. Nenhum tem anomalias por enquanto.

### Móveis

- Geladeira (com congelador), armário de duas portas e gaveteiro de três gavetas. E abre e fecha cada parte.
- Os itens aparecem dentro, em 3D, e são pegos um a um com E. Com o móvel fechado, não dá para pegá-los.
- A casa do protagonista tem uma geladeira, na cozinha. O fogão, a pia, os armários de parede, o guarda-roupa e as estantes são só cenário.
- Itens em gavetas se movem com elas. As partes que abrem seguem a mesma regra das portas para quem está no caminho.

## Armas

A pistola é a única arma por enquanto; o jogador já começa com ela. A troca de armas (teclas 1, 2 e 3, roda do mouse) está pronta para as próximas. Não dá para trocar durante a recarga.

### Munição

- Caixas de munição 9mm são pegas com E (+12).
- Munição pega antes da arma correspondente fica guardada e passa para a arma quando ela é obtida.

## Pistola

| Parâmetro | Valor |
|---|---|
| Pente | 12 |
| Reserva inicial | 24 |
| Cadência | 3 disparos/s, semiautomática |
| Recarga | 1.6 s (até 2.8 s em pânico) |
| Área base sem mirar | 1.5° |
| Área base mirando | 0.25° |
| Extra em movimento (máximo, correndo) | +3.5° |
| Extra por ansiedade (máximo, pânico) | +4.0° |
| Penalidades mirando | 40% |
| Dano base | 25 |

- **Área de disparo**: o tiro não sai no centro exato. Cada disparo cai num ponto aleatório, distribuído de forma uniforme, dentro de um círculo. Sem mirar, o círculo fica no centro da tela e aparece no HUD no tamanho real. A área é base + movimento (proporcional à velocidade) + ansiedade, e cresce ou encolhe de forma suave.
- **Mira de ferro**: segurando o botão direito, a arma sobe até os olhos em 0.18 s e a câmera aproxima (FOV 70 para 55). O círculo some e a área, menor e com penalidades reduzidas, passa a ficar centrada no topo da massa de mira.
- **Queima-roupa**: a até 2 m, um tiro num ponto crítico (cabeça do Wrapper, íris do Vael e do VaelKor) causa 200% do dano normal daquela região. Se matar, jorra o dobro de sangue.
- **Crítico fatal**: matar com um tiro num ponto crítico faz a visão avançar de repente sobre o alvo e tremer.
- **Peso do tiro**: estampido grave com cauda, clarão no cano, ferrolho que recua, a arma sobe e recua na mão, a visão sobe cerca de 2° com um pequeno desvio lateral e a câmera treme. A visão volta sozinha, então disparar de novo antes disso exige corrigir a mira.
- **Impacto no cenário**: o tiro solta poeira e lascas, com um som próprio, e deixa um buraco. Concreto e metal também dão um clarão curto e faíscas (muitas no metal). Madeira solta farpas; terra e grama, torrões.
- **Pente vazio**: o ferrolho trava aberto e atirar produz só um clique seco. A recarga com o ferrolho travado inclui o som de soltar o ferrolho.
- **Sons**: tiro, clique seco, sacar, começar a mirar e recarga em três partes, sincronizadas com a mão.
- **Mãos**: a pistola é segurada pela mão direita, com animações de saque, passo, corrida, tiro, clique seco e recarga.
- **Recarga**: a mão esquerda troca o pente, e não é possível mirar durante a recarga. Com o pente vazio, a animação inclui soltar o ferrolho. A duração é a mesma.
- **Recarga sob ansiedade**: a partir de 60% de ansiedade, a recarga demora mais conforme o nível: 1.6 s em 60%, 2.2 s em 80%, 2.8 s em 100%. Vale o nível no momento em que ela começa.
- **Balanço**: a arma atrasa levemente ao girar a câmera e balança ao caminhar (bem menos mirando). Mirando, esse atraso também desvia o tiro, já que a área acompanha as miras.

## Lanterna

- Segurada na mão esquerda: a luz sai um pouco abaixo e à esquerda dos olhos e acompanha o olhar com um leve atraso.
- **Feixe em duas camadas**: um núcleo estreito e forte (alcance de 25 m) e um halo largo e fraco (14 m), com bordas suaves.
- **Luz rebatida**: a superfície iluminada ilumina suavemente o ambiente ao redor, com a cor dela (ex.: uma parede vermelha tinge o cômodo). Fora do cone o ambiente não fica totalmente preto: perto de superfícies, o cômodo ganha luz.
- **Sem estourar de perto**: ao se aproximar de uma superfície, a intensidade é compensada e o ponto iluminado não vira um borrão branco.
- **Guardar e sacar**: F guarda a lanterna (apaga e a mão sai da tela) ou a saca (acende em cerca de 0.3 s). Não existe lanterna na mão apagada. Durante a recarga, F já apaga a luz; para sacar, espera a mão ficar livre.
- **Ansiedade**: a mão treme e o feixe treme junto (até cerca de 2.5°). A luz oscila e, a partir de 35% de ansiedade, tem falhas curtas (até 0.16 s), mais frequentes quanto maior o pânico. Nunca apaga por completo.
- **Recarregar ocupa a mão da lanterna**: ela sai da tela e o feixe aponta para o chão até a recarga terminar. Vale para todas as armas.
- Clique ao ligar e desligar. Ainda sem bateria.

## Criaturas

### Vael (olho gigante)
- Repousa no chão, olhando ao redor. Parado, só enxerga dentro de um cone à frente: dá para se aproximar por trás.
- Ao ver o jogador (ou levar um tiro), levanta voo e passa a se esquivar em volta dele, com deslocamentos rápidos e pausas curtas, sempre encarando-o.
- Enquanto mantém o jogador no campo de visão, a ansiedade aumenta (0.12/s), as bordas da tela ficam vermelhas e pulsam, e um som constante "dentro da cabeça" toca (zumbido, sussurros, coração). Quando ele perde o jogador de vista, o efeito some aos poucos.
- **Um tiro no centro da íris mata na hora.** Tiros no resto do olho causam o dano normal da arma (quatro tiros de pistola matam), o empurram, o fazem piscar e o levam a mudar de posição.
- Ao morrer, fecha o olho e cai.
- O tiro fatal na íris provoca um **jorro de sangue** (ver Sangue).
- Se perder o jogador de vista por 8 s, pousa e volta a repousar.
- Não ataca fisicamente.

### VaelKor (olho com pernas)
- Anda pelo ambiente, para e encara pontos ao redor, como se examinasse detalhes.
- **Primeira vez** que vê o jogador: não persegue. Toca um alerta e corre para um esconderijo fora da vista dele, de onde fica de emboscada. Se o jogador se aproximar (cerca de 4 m), dá um bote.
- **Da segunda vez em diante** (depois de ter se escondido): ataca sem dó. Persegue o jogador e dá botes seguidos (dano 34, um a cada ~1.6 s), sem voltar a se esconder. Também parte para cima se levar um tiro.
- Se perder o jogador de vista, vai à última posição conhecida e vasculha o ambiente, preferindo lugares atrás de obstáculos e ainda não visitados.
- Após cerca de 12 s escondido sem ver o jogador, também sai à caça.
- Enquanto vê o jogador: ansiedade (0.1/s) e aviso de "sendo observado".
- **Tiro na íris mata** (com jorro de sangue): tomba para trás com o impacto, cai de pernas para cima como uma aranha morta, recolhe as pernas e tem espasmos por 1 s antes de ficar imóvel. **Tiro numa perna** o faz cambalear e o deixa mais lento por 4 s. Tiros no resto do olho causam o dano normal da arma (quatro tiros de pistola matam); nas pernas, não há dano.

### The Wrapper (humanoide de braços presos)
- Vaga nervoso perto de onde começou, com paradas curtas.
- **Vê e ouve**: percebe o jogador num cone à frente (14 m), ouve tiros a 30 m e corrida a 9 m. Andar é silencioso.
- Ao notar o jogador, **caminha** até ele (1.3 m/s, mais lento que o jogador andando). Se o perde, vai até o último ponto conhecido, procura por 5 s e volta a vagar.
- **Estática**: enquanto o jogador **olha** para ele, a visão ganha um chuvisco suave, mais intenso quanto mais perto (começa a 11 m, máximo a 1.5 m). Desviar o olhar ou ter uma parede no meio o faz sumir em menos de 1 s.
- De perto (1.7 m), dá um bote com o corpo: dano 25 e ansiedade +0.25. Recuar a tempo evita o golpe.
- Enquanto vê o jogador: ansiedade (0.1/s). Não dispara o aviso de "sendo observado" (bordas vermelhas e som), exclusivo do Vael e do VaelKor.
- **Respiração**: ouvida a até 16 m, vinda da direção dele, mais alta quanto mais perto. Para quando ele morre.
- Todo tiro solta sangue, o empurra cerca de 0.4 m, o faz parar por 0.45 s e dobra a região atingida: a cabeça chicoteia, ou o tronco arqueia e torce.
- Ao morrer, tomba para longe do jogador, a cabeça bate no chão, o corpo tem espasmos por pouco mais de 1 s e fica imóvel.
- **Dano** (100 de vida): 2 tiros na cabeça (1 à queima-roupa) ou 4 no tronco. As pernas recebem metade, mas um tiro nelas enquanto ele se aproxima o derruba por cerca de 2 s.

### Fantasma da meia-noite

- Silhueta preta de um homem de sobretudo e chapéu (modelo provisório). Surge à meia-noite, na ponta do corredor do 4º andar mais longe do jogador, e some quando o dia começa.
- Vaga a 1.0 m/s, com paradas, pelos quatro andares e escadas, até o lobby, preferindo o andar do jogador. Ao ver o jogador (até 20 m, campo de visão de 140°), persegue a 3.2 m/s: mais rápido que andar, mais lento que correr.
- Ouve corrida (9 m) e tiros (30 m) e vai até a origem do som a 2.0 m/s. Andando fora da vista dele, o jogador não é notado. Sem encontrar ninguém, procura por 4 s e volta a vagar.
- **Mata em dois golpes por noite**: o primeiro deixa o jogador com 1 de vida; o segundo mata, mesmo que ele tenha se curado. Depois de golpear, fica 3 s parado.
- Tiros o atravessam, e o jogador também pode passar por ele.
- Ansiedade: +0.15/s enquanto ele enxerga o jogador, +0.5 por golpe.
- Atravessa portas fechadas e entra no 301 e no 402. Uma porta fechada ainda esconde o jogador da vista dele. Não entra no 403.
- Nunca entra no apartamento do protagonista nem ataca quem está nele, mesmo com a porta aberta. Pode parar do lado de fora.
- Teste: em `player_apartment_test.tscn`, adiantar a hora no painel do quarto e sair pela porta de entrada.

### Sangue
- **Todo tiro que fere** solta uma pequena nuvem e gotas para os dois lados. Ainda sem som.
- **Morte por tiro num ponto crítico**: nuvem, pedaços de carne que ficam no chão, sangue que atravessa o corpo e suja o que estiver atrás, e um jato em cinco pulsos que acompanha o corpo caindo. Nas paredes o sangue escorre, e uma poça cresce sob o ferimento.

## Vida do jogador

- Vida 100. O valor nunca aparece na tela: a condição só é vista no inventário, pelo monitor de batimentos ao lado do retrato.
- **Verde** acima de 2/3 da vida; **amarelo** entre 1/3 e 2/3; **vermelho** até 1/3. O pulso também fica mais rápido e fraco conforme piora.
- **Golpe recebido**: a câmera é jogada no sentido do golpe (para trás, para a frente ou tombando para o lado), treme e se recompõe em cerca de 1 s. A força acompanha o dano.
- Ao morrer, a cena reinicia (provisório).
- A vida só é recuperada com itens de cura. A fome reduz a vida máxima (ver Fome).

## Inventário

- Pausa o jogo e mostra uma grade de 10 x 5. Cada item ocupa espaço conforme seu tamanho, com seu modelo 3D. O retrato, o monitor de batimentos, o dia, a hora e o texto de fome ficam no canto superior esquerdo.
- Funciona com o mouse ou com o teclado (W/A/S/D ou setas). O cursor aparece enquanto está aberto.
- Escolher um item (clique ou E) abre uma janela: **Usar** (cura, alimentos e munição), **Mover** e **Soltar**.
- Usar munição põe a caixa na mão: ela sai do lugar e segue o cursor. As armas que a aceitam ficam acesas, e o resto escurece. Apontar para uma mostra quantas balas entram; clicar nela completa o pente na hora, sem animação, só com o som da arma. É recusado com o pente cheio, sem arma do calibre ou durante a recarga. Esc, o botão direito ou clicar no lugar de onde a caixa saiu cancela.
- Com a vida cheia, a cura não é gasta ("Não estou ferido.").
- Há sons para abrir, fechar, mover, usar um item e ter uma ação recusada.

| Item | Tamanho (largura x altura) | Pilha |
|---|---|---|
| Pistola | 3 x 2 | — |
| Kit médico | 2 x 2 | — |
| Frasco de cura | 1 x 2 | — |
| Pão | 2 x 1 | — |
| Feijão enlatado, maçã | 1 x 1 | — |
| Munição 9mm | 2 x 1 | 50 |
| Munição .38 Special | 2 x 1 | 30 |
| Cartuchos 12g | 1 x 2 | 20 |

### Organização

- **Mover** põe o item na mão. Ele acompanha o cursor, sempre encaixado na grade. Clique, E ou Enter coloca.
- R gira o item 90 graus; de novo, volta à posição normal.
- Colocar sobre outro item troca: o que estava lá vai para a mão. Sobre dois ou mais, o item fica vermelho e não pode ser colocado.
- Munição colocada sobre uma pilha igual completa a pilha; o que sobrar continua na mão.
- À esquerda aparecem duas áreas tracejadas: **Apoio**, para deixar itens enquanto organiza, e **Soltar**, para jogá-los no chão.
- Enquanto o modo dura, clicar num item já o pega. Esc ou o botão direito conclui; Tab conclui e fecha.
- Ao concluir, o que estiver na mão ou no apoio volta para a grade. Se algo não couber, o inventário não fecha ("Ainda há itens fora do lugar.").

### Pegar e soltar

- Um item sem espaço continua no mundo ("Não tenho espaço para isso."). De uma caixa de munição, é pego o que couber.
- Itens soltos aparecem no chão, perto do jogador, e podem ser pegos de novo. A pilha é solta inteira. A arma mantém as balas do pente.
- Não dá para soltar uma arma durante a recarga dela. Sem armas, o jogador fica desarmado.

### Alimentos

| Item | Fome reduzida |
|---|---|
| Feijão enlatado | 40 |
| Cereal | 30 |
| Pão | 25 |
| Leite | 20 |
| Biscoitos | 20 |
| Maçã | 15 |

- Pegos com E e comidos pelo inventário. Com fome abaixo de 1, o alimento não é gasto ("Não estou com fome.").

### Itens de cura

| Item | Vida recuperada |
|---|---|
| Frasco de cura (verde) | 35 |
| Kit médico (vermelho) | 100 (toda a vida) |

- Encontrados no mapa e pegos com E, se houver espaço no inventário.

## Fome

- Vai de 0 (saciado) a 100. Sobe sozinha e chega a 100 em 60 minutos reais sem comer, cerca de 2 dias de jogo. Para com o jogo pausado.
- O HUD mostra uma barra no canto inferior esquerdo, que enche conforme a fome aumenta: verde, amarela a partir de 40 e vermelha em 100. O inventário mostra um texto ao lado do monitor. O número não aparece.

| Fome | Texto | Vida máxima |
|---|---|---|
| 0 a 39 | Sem fome | 100 |
| 40 a 69 | Com fome | 85 |
| 70 a 99 | Muita fome | 70 |
| 100 | Fraco de fome | 50 |

- A vida atual acompanha a máxima na mesma proporção: a fome não mata, e comer devolve o que ela tirou.
- Uma noite de sono acrescenta 10.
- Ao morrer, a fome volta a 0 com a cena (provisório).
- Ainda não implementados: efeitos na mira, no saque da arma e da lanterna, na aparência e nos golpes corpo a corpo.

## Tempo e dias

- O jogo começa no dia 1, às 7h. Cada minuto do relógio dura 2 segundos reais; das 7h às 22h são 30 minutos reais. Para com o jogo pausado, inclusive no inventário.
- O dia e a hora aparecem só no inventário.
- **Dormir**: na cama do apartamento, das 22h às 7h. A tela escurece, mostra o novo dia, e o protagonista acorda às 7h com 10 a mais de fome. Antes das 22h, ele diz que ainda é cedo.
- **Desmaio**: às 2h, o protagonista pisca cada vez mais pesado, cai no chão e apaga. O jogador não controla nada durante a sequência, e o mundo fica parado.
  - Em casa (sacadas incluídas): acorda no lugar onde caiu, às 10h, com 25 a mais de fome, e se levanta.
  - Fora de casa: morre. O fantasma ainda não aparece nessa cena.
- Ao morrer, o relógio volta ao dia 1, às 7h (provisório).
- Ainda não implementados: salvar ao dormir, bloqueio da saída e prédio mais escuro a partir da meia-noite, som da queda. Por enquanto, dá para sair do apartamento a qualquer hora.
- Teste: o painel no quarto (`player_apartment_test.tscn`) e o do corredor (`test_map.tscn`, fora de casa) adiantam 1 hora por uso, sem mudar a fome.

## Ansiedade

- Nível de 0 (calmo) a 1 (pânico). Cai sozinho 0.08/s depois de 2 s sem estímulos.
- Fontes implementadas: `AnxietyZone`, área que aumenta 0.15/s enquanto o jogador está dentro; olhar do Vael (0.12/s), do VaelKor e do Wrapper (0.1/s); botes do VaelKor (+0.35) e do Wrapper (+0.25).
- Consequências implementadas: área de disparo maior (até +4°) e tremor da arma (até 3°). Mirando, as miras tremem e o tiro acompanha.
- Recarga mais lenta a partir de 60% (ver Pistola).
- A lanterna também treme e falha (ver Lanterna).
- **Coração**: sempre audível, baixo e calmo (60 bpm). Acelera até 150 bpm e fica mais alto conforme a ansiedade sobe.
- O HUD mostra uma barra de ansiedade **provisória**, apenas para testes.

## Noite de trabalho (protótipo)

Só na cena `night_test`. O turno vai da 0h às 6h em 5 minutos reais. O jogador começa no lobby, junto à porta da rua, com 6 balas e sem reserva.

- **Tablet**: na guarita, Espaço ergue e baixa (Esc também baixa). Cobre a tela inteira: o jogador fica parado e cego para os arredores, mas ouve, e o jogo não para. Levar dano o derruba.
- **Câmeras**: uma no corredor de cada andar, do 1º ao 4º. O mapa, à direita, troca a imagem com um clique. Não há câmera no lobby nem na escada.
- **Mapa**: verde = sem movimento; vermelho piscando = movimento; amarelo = sem sinal. O alerta não diz a causa, e o jogador não o dispara. Todo movimento novo também toca um aviso, ouvido com o tablet baixado.
- **Defeito**: perto da 1h24, a câmera do 1º andar para. Para consertar, segurar E na caixa de fios perto dela por 7 s. Soltar, virar-se ou se afastar interrompe, sem perder o que foi feito. O jogador fica de costas para o corredor.
- **Energia**: 100%, sem recarga. Os botões ficam na parede e não podem ser usados com o tablet erguido. A tranca da porta 103 gasta 1.5 por segundo, e a luz do 1º andar, 0.8. No fim da energia, os dois desligam.
- **Morador do 102**: três voltas até o lobby por noite. É um boneco provisório.
- **The Wrapper**: às 3h, surge no fim do corredor leste do 1º andar e vai até a porta 103. Seis cabeçadas a quebram; com a tranca ligada, cada uma vale 30%. Larga a porta se vir o jogador ou levar um tiro, e depois volta.
- **Porta quebrada**: tomba para dentro e deixa lascas no corredor. Por enquanto só aparece no resultado; ninguém morre.
- **Fim**: às 6h, mostra se a porta foi quebrada. Morrer reinicia a noite.

## Ainda não implementado

Morte definitiva, combinar itens no inventário, gárgula e espantalho, outras fontes e efeitos de ansiedade (respiração, câmera, percepção), bateria da lanterna, ambientes e estética PSX.
